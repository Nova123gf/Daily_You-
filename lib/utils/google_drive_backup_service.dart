import 'dart:io';

import 'package:daily_you/utils/backup_restore_utils.dart';
import 'package:extension_google_sign_in_as_googleapis_auth/extension_google_sign_in_as_googleapis_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:path/path.dart';

class GoogleDriveBackupService {
  static final GoogleDriveBackupService instance =
      GoogleDriveBackupService._init();

  GoogleDriveBackupService._init();

  static const _scopes = [drive.DriveApi.driveAppdataScope];
  bool _initialized = false;
  GoogleSignInAccount? _account;

  Future<void> _initialize() async {
    if (_initialized) return;
    await GoogleSignIn.instance.initialize();
    _initialized = true;
  }

  Future<String?> signedInEmail() async {
    await _initialize();
    _account ??=
        await GoogleSignIn.instance.attemptLightweightAuthentication();
    return _account?.email;
  }

  Future<String> signIn() async {
    await _initialize();
    _account = await GoogleSignIn.instance.authenticate(scopeHint: _scopes);
    return _account!.email;
  }

  Future<void> signOut() async {
    await _initialize();
    await GoogleSignIn.instance.signOut();
    _account = null;
  }

  Future<bool> uploadBackup(
    BuildContext context,
    void Function(String) updateStatus,
  ) async {
    await _initialize();
    _account ??= await GoogleSignIn.instance.authenticate(scopeHint: _scopes);
    final account = _account!;

    final authorization =
        await account.authorizationClient.authorizationForScopes(_scopes) ??
            await account.authorizationClient.authorizeScopes(_scopes);
    final authClient = authorization.authClient(scopes: _scopes);

    String? backupPath;
    try {
      backupPath = await BackupRestoreUtils.createBackupZip(
        context,
        updateStatus,
      );
      if (backupPath == null) return false;

      updateStatus('Uploading to Google Drive...');
      final file = File(backupPath);
      final driveApi = drive.DriveApi(authClient);
      await driveApi.files.create(
        drive.File()
          ..name = basename(backupPath)
          ..parents = ['appDataFolder'],
        uploadMedia: drive.Media(
          file.openRead(),
          await file.length(),
          contentType: 'application/zip',
        ),
        $fields: 'id,name',
      );
      return true;
    } finally {
      authClient.close();
      if (backupPath != null) {
        final file = File(backupPath);
        if (await file.exists()) {
          await file.delete();
        }
      }
    }
  }
}

