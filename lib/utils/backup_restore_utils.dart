import 'dart:io';

import 'package:daily_you/database/app_database.dart';
import 'package:daily_you/database/image_storage.dart';
import 'package:daily_you/utils/file_layer.dart';
import 'package:daily_you/utils/zip_utils.dart';
import 'package:flutter/material.dart';
import 'package:daily_you/l10n/generated/app_localizations.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:sqflite/sqflite.dart';

class BackupRestoreUtils {
  static Future<bool> _validateSqliteDatabase(String path) async {
    try {
      final db = await openDatabase(path, readOnly: true);
      final result = await db.rawQuery("PRAGMA integrity_check;");
      await db.close();

      return result.isNotEmpty && result.first.values.first == "ok";
    } catch (_) {
      return false;
    }
  }

  static Future<void> _copyRestoredImages(
    Directory restoredImages,
    String internalImagePath,
  ) async {
    await for (final fileEntity in restoredImages.list(recursive: true)) {
      if (fileEntity is! File) continue;
      await File(join(internalImagePath, basename(fileEntity.path)))
          .writeAsBytes(await fileEntity.readAsBytes());
    }
  }

  static Future<String?> createBackupZip(
      BuildContext context, void Function(String) updateStatus) async {
    final l10n = AppLocalizations.of(context)!;
    return _createBackupZip(l10n, updateStatus);
  }

  static Future<String?> _createBackupZip(
      AppLocalizations l10n, void Function(String) updateStatus) async {
    var tempDir = await getTemporaryDirectory();
    final exportedZipName =
        "daily_you_backup_${DateTime.now().toIso8601String().replaceAll(':', '-')}.zip";
    final tempExportZipFile = File(join(tempDir.path, exportedZipName));

    updateStatus(l10n.creatingBackupStatus("0"));
    await ZipUtils.compress(tempExportZipFile.path, [
      await AppDatabase.instance.getInternalPath()
    ], [
      await ImageStorage.instance.getInternalFolder()
    ], onProgress: (percent) {
      updateStatus(l10n.creatingBackupStatus("${percent.round()}"));
    });

    return tempExportZipFile.path;
  }

  static Future<bool> backupToZip(
      BuildContext context, void Function(String) updateStatus) async {
    final l10n = AppLocalizations.of(context)!;
    bool exportSuccessful = true;
    File? tempExportZipFile;

    try {
      final savePath = await FileLayer.pickDirectory();
      if (savePath == null) return false;

      // Create archive
      final zipPath = await _createBackupZip(l10n, updateStatus);
      if (zipPath == null) return false;
      tempExportZipFile = File(zipPath);
      final exportedZipName = basename(zipPath);

      // Save archive
      updateStatus(l10n.tranferStatus("0"));
      await FileLayer.copyToExternalLocation(
          tempExportZipFile.path, savePath, exportedZipName,
          onProgress: (percent) {
        updateStatus(l10n.tranferStatus("${percent.round()}"));
      });
    } catch (e) {
      updateStatus("$e");
      await Future.delayed(Duration(seconds: 5));
      exportSuccessful = false;
    }

    // Delete temp files
    updateStatus(l10n.cleanUpStatus);
    if (tempExportZipFile != null && await tempExportZipFile.exists()) {
      await tempExportZipFile.delete();
    }

    return exportSuccessful;
  }

  static Future<bool> shareBackupZip(
      BuildContext context, void Function(String) updateStatus) async {
    final l10n = AppLocalizations.of(context)!;
    try {
      final backupPath = await _createBackupZip(l10n, updateStatus);
      if (backupPath == null) return false;

      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(backupPath, mimeType: 'application/zip')],
          subject: 'Daily You Backup',
          text: 'Daily You backup zip',
        ),
      );
      return true;
    } catch (e) {
      updateStatus("$e");
      await Future.delayed(const Duration(seconds: 5));
      return false;
    }
  }

  static Future<bool> restoreFromZip(
      BuildContext context, void Function(String) updateStatus) async {
    final l10n = AppLocalizations.of(context)!;
    var importSuccessful = true;
    var tempDir = await getTemporaryDirectory();
    final tempZipName = "temp_backup.zip";
    final tempZipFile = File(join(tempDir.path, tempZipName));
    final restoreFolder = Directory(join(tempDir.path, "Restore"));

    try {
      String? archive = await FileLayer.pickFile(
          allowedExtensions: ['zip'], mimeTypes: ['application/zip']);

      if (archive == null) return false;

      if (await tempZipFile.exists()) {
        await tempZipFile.delete();
      }
      if (await restoreFolder.exists()) {
        await restoreFolder.delete(recursive: true);
      }

      // Import archive
      updateStatus(l10n.tranferStatus("0"));
      final copied = await FileLayer.copyFromExternalLocation(
          archive, tempDir.path, tempZipName, onProgress: (percent) {
        updateStatus(l10n.tranferStatus("${percent.round()}"));
      });
      if (!copied || !await tempZipFile.exists()) {
        importSuccessful = false;
      }

      if (importSuccessful) {
        // Restore archive
        updateStatus(l10n.restoringBackupStatus("0"));
        await restoreFolder.create(recursive: true);

        await ZipUtils.extract(tempZipFile.path, restoreFolder.path,
            onProgress: (percent) {
          updateStatus(l10n.restoringBackupStatus("${percent.round()}"));
        });
      }

      final tempDb = File(join(restoreFolder.path, 'daily_you.db'));
      if (importSuccessful && await tempDb.exists()) {
        if (!await _validateSqliteDatabase(tempDb.path)) {
          importSuccessful = false;
        }

        if (importSuccessful) {
          // Import database
          await AppDatabase.instance.close();
          await File(await AppDatabase.instance.getInternalPath())
              .writeAsBytes(await tempDb.readAsBytes());
          await AppDatabase.instance.open();
          await AppDatabase.instance.updateExternalDatabase();

          // Import images. These will be garbage collected after import
          if (await Directory(join(restoreFolder.path, "Images")).exists()) {
            // Also show cleanup status here since images may take awhile
            updateStatus(l10n.cleanUpStatus);
            final internalImagePath =
                await ImageStorage.instance.getInternalFolder();
            await _copyRestoredImages(
              Directory(join(restoreFolder.path, "Images")),
              internalImagePath,
            );
            if (ImageStorage.instance.usingExternalLocation()) {
              await ImageStorage.instance.syncImageFolder(true);
            }
          }
        }
      } else if (importSuccessful) {
        importSuccessful = false;
      }
    } catch (e) {
      updateStatus("$e");
      await Future.delayed(Duration(seconds: 5));
      importSuccessful = false;
    }

    // Delete temp files
    updateStatus(l10n.cleanUpStatus);
    if (await tempZipFile.exists()) {
      await tempZipFile.delete();
    }
    if (await restoreFolder.exists()) {
      await restoreFolder.delete(recursive: true);
    }

    return importSuccessful;
  }

  static void showLoadingStatus(
      BuildContext context, ValueNotifier<String> statusNotifier) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return PopScope(
          canPop: false,
          child: Dialog(
            child: Container(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  const SizedBox(height: 20),
                  ValueListenableBuilder<String>(
                    valueListenable: statusNotifier,
                    builder: (context, message, child) {
                      return Text(message, textAlign: TextAlign.center);
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
