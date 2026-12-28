import 'package:flutter/services.dart';

class BackupChannelService {
  static const MethodChannel _channel =
      MethodChannel('app.fourequalstwenty/backup');

  /// Opens Android native Storage Access Framework "Save file" dialog
  /// to write an encrypted binary `.420sav` file (MIME: application/octet-stream).
  Future<bool> saveBackupFile(String fileName, Uint8List bytes) async {
    try {
      final res = await _channel.invokeMethod<bool>('saveBackupFile', {
        'fileName': fileName,
        'bytes': bytes,
      });
      return res ?? false;
    } on MissingPluginException {
      return false;
    } catch (_) {
      return false;
    }
  }

  /// Shares the encrypted binary `.420sav` file via Android FileProvider
  /// (WhatsApp, Drive, Telegram, Email, Bluetooth, etc.) without exposing text.
  Future<bool> shareBackupFile(
    String fileName,
    Uint8List bytes, {
    String title = '4=20 Backup',
  }) async {
    try {
      final res = await _channel.invokeMethod<bool>('shareBackupFile', {
        'fileName': fileName,
        'bytes': bytes,
        'title': title,
      });
      return res ?? false;
    } on MissingPluginException {
      return false;
    } catch (_) {
      return false;
    }
  }

  /// Opens Android native file picker to read raw bytes of a `.420sav` backup file.
  Future<Uint8List?> openBackupFile() async {
    try {
      return await _channel.invokeMethod<Uint8List?>('openBackupFile');
    } on MissingPluginException {
      return null;
    } catch (_) {
      return null;
    }
  }
}
