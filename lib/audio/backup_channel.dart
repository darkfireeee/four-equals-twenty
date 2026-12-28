import 'package:flutter/services.dart';

class BackupChannelService {
  static const MethodChannel _channel =
      MethodChannel('app.fourequalstwenty/backup');

  /// Opens Android native Share Sheet to send backup text via WhatsApp, Email, Notes, etc.
  Future<bool> shareText(String text, {String title = '4=20 Sauvegarde'}) async {
    try {
      final res = await _channel.invokeMethod<bool>('shareText', {
        'text': text,
        'title': title,
      });
      return res ?? false;
    } on MissingPluginException {
      return false;
    } catch (_) {
      return false;
    }
  }

  /// Opens Android native Storage Access Framework "Save file" dialog (Downloads / Google Drive / Files).
  Future<bool> saveBackupFile(String fileName, String content) async {
    try {
      final res = await _channel.invokeMethod<bool>('saveBackupFile', {
        'fileName': fileName,
        'content': content,
      });
      return res ?? false;
    } on MissingPluginException {
      return false;
    } catch (_) {
      return false;
    }
  }

  /// Opens Android native file picker to load a `.4e20` or `.txt`/`.json` backup file.
  Future<String?> openBackupFile() async {
    try {
      return await _channel.invokeMethod<String?>('openBackupFile');
    } on MissingPluginException {
      return null;
    } catch (_) {
      return null;
    }
  }
}
