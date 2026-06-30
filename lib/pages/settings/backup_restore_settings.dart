import 'package:daily_you/utils/backup_restore_utils.dart';
import 'package:daily_you/utils/import_utils.dart';
import 'package:daily_you/utils/export_utils.dart';
import 'package:daily_you/utils/google_drive_backup_service.dart';
import 'package:daily_you/widgets/settings_icon_action.dart';
import 'package:flutter/material.dart';
import 'package:daily_you/l10n/generated/app_localizations.dart';

class BackupRestoreSettings extends StatefulWidget {
  const BackupRestoreSettings({super.key});

  @override
  State<BackupRestoreSettings> createState() => _BackupRestoreSettingsState();
}

class _BackupRestoreSettingsState extends State<BackupRestoreSettings> {
  @override
  void initState() {
    super.initState();
  }

  Future<void> _showImportSelectionPopup() async {
    ImportFormat chosenFormat = ImportFormat.none;
    await showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(AppLocalizations.of(context)!.logFormatTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(AppLocalizations.of(context)!.logFormatDescription),
              Divider(),
              ListTile(
                  title: Text(AppLocalizations.of(context)!.formatDailyYouJson),
                  onTap: () {
                    chosenFormat = ImportFormat.dailyYouJson;
                    Navigator.of(context).pop();
                  }),
              ListTile(
                  title: Text(AppLocalizations.of(context)!.formatDaybook),
                  onTap: () {
                    chosenFormat = ImportFormat.daybook;
                    Navigator.of(context).pop();
                  }),
              ListTile(
                  title: Text(AppLocalizations.of(context)!.formatDaylio),
                  onTap: () {
                    chosenFormat = ImportFormat.daylio;
                    Navigator.of(context).pop();
                  }),
              ListTile(
                  title: Text(AppLocalizations.of(context)!.formatDiarium),
                  onTap: () {
                    chosenFormat = ImportFormat.diarium;
                    Navigator.of(context).pop();
                  }),
              ListTile(
                  title: Text(AppLocalizations.of(context)!.formatDiaro),
                  onTap: () {
                    chosenFormat = ImportFormat.diaro;
                    Navigator.of(context).pop();
                  }),
              ListTile(
                  title: Text(AppLocalizations.of(context)!.formatMyBrain),
                  onTap: () {
                    chosenFormat = ImportFormat.myBrain;
                    Navigator.of(context).pop();
                  }),
              ListTile(
                  title: Text(AppLocalizations.of(context)!.formatOneShot),
                  onTap: () {
                    chosenFormat = ImportFormat.oneShot;
                    Navigator.of(context).pop();
                  }),
              ListTile(
                  title: Text(AppLocalizations.of(context)!.formatPixels),
                  onTap: () {
                    chosenFormat = ImportFormat.pixels;
                    Navigator.of(context).pop();
                  }),
            ],
          ),
        );
      },
    );

    if (chosenFormat != ImportFormat.none) {
      ValueNotifier<String> statusNotifier = ValueNotifier<String>("");

      BackupRestoreUtils.showLoadingStatus(context, statusNotifier);

      if (chosenFormat == ImportFormat.dailyYouJson) {
        await ImportUtils.importFromJson((status) {
          statusNotifier.value = status;
        });
      } else if (chosenFormat == ImportFormat.daybook) {
        await ImportUtils.importFromDaybook(context, (status) {
          statusNotifier.value = status;
        });
      } else if (chosenFormat == ImportFormat.daylio) {
        await ImportUtils.importFromDaylio(context, (status) {
          statusNotifier.value = status;
        });
      } else if (chosenFormat == ImportFormat.diarium) {
        await ImportUtils.importFromDiarium(context, (status) {
          statusNotifier.value = status;
        });
      } else if (chosenFormat == ImportFormat.diaro) {
        await ImportUtils.importFromDiaro(context, (status) {
          statusNotifier.value = status;
        });
      } else if (chosenFormat == ImportFormat.myBrain) {
        await ImportUtils.importFromMyBrain((status) {
          statusNotifier.value = status;
        });
      } else if (chosenFormat == ImportFormat.oneShot) {
        await ImportUtils.importFromOneShot((status) {
          statusNotifier.value = status;
        });
      } else if (chosenFormat == ImportFormat.pixels) {
        await ImportUtils.importFromPixels((status) {
          statusNotifier.value = status;
        });
      }

      Navigator.of(context).pop();
    }
  }

  Future<void> _showExportSelectionPopup() async {
    ExportFormat chosenFormat = ExportFormat.none;
    await showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(AppLocalizations.of(context)!.logFormatTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(AppLocalizations.of(context)!
                  .settingsExportFormatDescription),
              Divider(),
              ListTile(
                  title: Text(AppLocalizations.of(context)!.formatMarkdown),
                  onTap: () {
                    chosenFormat = ExportFormat.markdown;
                    Navigator.of(context).pop();
                  }),
            ],
          ),
        );
      },
    );

    if (chosenFormat != ExportFormat.none) {
      ValueNotifier<String> statusNotifier = ValueNotifier<String>("");

      BackupRestoreUtils.showLoadingStatus(context, statusNotifier);

      if (chosenFormat == ExportFormat.markdown) {
        await ExportUtils.exportToMarkdown(context, (status) {
          statusNotifier.value = status;
        });
      }

      Navigator.of(context).pop();
    }
  }

  Future<void> _backupData(BuildContext context) async {
    ValueNotifier<String> statusNotifier = ValueNotifier<String>("");

    BackupRestoreUtils.showLoadingStatus(context, statusNotifier);

    bool success = await BackupRestoreUtils.backupToZip(context, (status) {
      statusNotifier.value = status;
    });

    Navigator.of(context).pop();

    if (!success) {
      await showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
                title: Text(AppLocalizations.of(context)!.errorTitle),
                actions: [
                  TextButton(
                    child:
                        Text(MaterialLocalizations.of(context).okButtonLabel),
                    onPressed: () async {
                      Navigator.pop(context);
                    },
                  ),
                ],
                content:
                    Text(AppLocalizations.of(context)!.backupErrorDescription));
          });
    }
  }

  Future<void> _cloudBackupData(BuildContext context) async {
    ValueNotifier<String> statusNotifier = ValueNotifier<String>("");

    BackupRestoreUtils.showLoadingStatus(context, statusNotifier);

    bool success = await BackupRestoreUtils.shareBackupZip(context, (status) {
      statusNotifier.value = status;
    });

    if (context.mounted) Navigator.of(context).pop();

    if (!success && context.mounted) {
      await showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
                title: Text(AppLocalizations.of(context)!.errorTitle),
                actions: [
                  TextButton(
                    child:
                        Text(MaterialLocalizations.of(context).okButtonLabel),
                    onPressed: () async {
                      Navigator.pop(context);
                    },
                  ),
                ],
                content:
                    Text(AppLocalizations.of(context)!.backupErrorDescription));
          });
    }
  }

  Future<void> _googleSignIn(BuildContext context) async {
    try {
      final email = await GoogleDriveBackupService.instance.signIn();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Signed in as $email')),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Google sign-in failed: $e')),
      );
    }
  }

  Future<void> _googleDriveBackup(BuildContext context) async {
    ValueNotifier<String> statusNotifier = ValueNotifier<String>("");

    BackupRestoreUtils.showLoadingStatus(context, statusNotifier);

    bool success = false;
    try {
      success = await GoogleDriveBackupService.instance.uploadBackup(
        context,
        (status) => statusNotifier.value = status,
      );
    } catch (e) {
      statusNotifier.value = '$e';
      await Future.delayed(const Duration(seconds: 4));
    }

    if (context.mounted) Navigator.of(context).pop();

    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(success
            ? 'Backup uploaded to Google Drive.'
            : 'Google Drive backup failed.'),
      ),
    );
  }

  Future<void> _googleSignOut(BuildContext context) async {
    await GoogleDriveBackupService.instance.signOut();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Signed out of Google.')),
    );
  }

  Future<void> _restoreData(BuildContext context) async {
    ValueNotifier<String> statusNotifier = ValueNotifier<String>("");

    BackupRestoreUtils.showLoadingStatus(context, statusNotifier);

    bool success = await BackupRestoreUtils.restoreFromZip(context, (status) {
      statusNotifier.value = status;
    });

    Navigator.of(context).pop();

    if (!success) {
      await showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
                title: Text(AppLocalizations.of(context)!.errorTitle),
                actions: [
                  TextButton(
                    child:
                        Text(MaterialLocalizations.of(context).okButtonLabel),
                    onPressed: () async {
                      Navigator.pop(context);
                    },
                  ),
                ],
                content: Text(
                    AppLocalizations.of(context)!.restoreErrorDescription));
          });
    }
  }

  Future<void> _showRestoreWarning() async {
    bool confirmed = false;
    await showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(AppLocalizations.of(context)!.warningTitle),
          content: Text(
              AppLocalizations.of(context)!.settingsRestorePromptDescription),
          actions: [
            TextButton(
              child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
              onPressed: () async {
                Navigator.pop(context);
              },
            ),
            TextButton(
              child: Text(MaterialLocalizations.of(context).okButtonLabel),
              onPressed: () async {
                confirmed = true;
                Navigator.pop(context);
              },
            ),
          ],
        );
      },
    );
    if (confirmed) {
      await _restoreData(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.settingsBackupRestoreTitle),
        centerTitle: true,
      ),
      body: ListView(
        children: [
          SettingsIconAction(
              title: AppLocalizations.of(context)!.settingsBackup,
              icon: Icon(Icons.backup_rounded),
              onPressed: () async {
                await _backupData(context);
              }),
          SettingsIconAction(
              title: 'Cloud Backup',
              icon: Icon(Icons.cloud_upload_rounded),
              onPressed: () async {
                await _cloudBackupData(context);
              }),
          SettingsIconAction(
              title: 'Sign in to Google',
              icon: Icon(Icons.login_rounded),
              onPressed: () async {
                await _googleSignIn(context);
              }),
          SettingsIconAction(
              title: 'Upload Backup to Google Drive',
              icon: Icon(Icons.cloud_done_rounded),
              onPressed: () async {
                await _googleDriveBackup(context);
              }),
          SettingsIconAction(
              title: 'Sign out of Google',
              icon: Icon(Icons.logout_rounded),
              onPressed: () async {
                await _googleSignOut(context);
              }),
          SettingsIconAction(
              title: AppLocalizations.of(context)!.settingsRestore,
              icon: Icon(Icons.restore_rounded),
              onPressed: () async {
                await _showRestoreWarning();
              }),
          Padding(
            padding: const EdgeInsets.only(left: 8.0, right: 8.0),
            child: Divider(),
          ),
          SettingsIconAction(
              title: AppLocalizations.of(context)!.settingsImportFromAnotherApp,
              icon: Icon(Icons.download_rounded),
              onPressed: () async {
                await _showImportSelectionPopup();
              }),
          SettingsIconAction(
              title:
                  AppLocalizations.of(context)!.settingsExportToAnotherFormat,
              icon: Icon(Icons.upload_rounded),
              onPressed: () async {
                await _showExportSelectionPopup();
              }),
        ],
      ),
    );
  }
}
