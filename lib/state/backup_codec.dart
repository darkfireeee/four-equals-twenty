import 'dart:convert';
import 'dart:io';

import '../data/levels_data.dart';
import '../l10n/strings.dart';

class BackupPayload {
  final int version;
  final int timestampSec;
  final String activeModeId;
  final int totalHintsSeen;
  final int randomSolvedCount;
  final Map<String, int> currentLevelByMode;
  final Map<String, Set<int>> completedByMode;
  final Map<String, String> lastSolutions;
  final bool isDark;
  final bool showLiveResult;
  final bool hapticsEnabled;
  final bool sfxEnabled;
  final bool musicEnabled;
  final AppLang lang;

  const BackupPayload({
    this.version = 1,
    required this.timestampSec,
    required this.activeModeId,
    required this.totalHintsSeen,
    required this.randomSolvedCount,
    required this.currentLevelByMode,
    required this.completedByMode,
    required this.lastSolutions,
    required this.isDark,
    required this.showLiveResult,
    required this.hapticsEnabled,
    required this.sfxEnabled,
    required this.musicEnabled,
    required this.lang,
  });

  int get totalCompletedLevels =>
      completedByMode.values.fold<int>(0, (sum, s) => sum + s.length);
}

class BackupCodec {
  static const String prefix = '4E20:';

  /// Encodes all progress across all 6 modes into a compact, transferable text code
  /// (`4E20:<base64url-zlib>`) safe for WhatsApp, Notes, Email, or `.4e20` backup files.
  static String encode(BackupPayload payload) {
    final doneEncoded = <String, String>{};
    for (final mode in kAllGameModes) {
      final set = payload.completedByMode[mode.id];
      if (set != null && set.isNotEmpty) {
        doneEncoded[mode.id] = _encodeBitset(set, mode.levelCount);
      }
    }

    final map = <String, dynamic>{
      'v': payload.version,
      'ts': payload.timestampSec,
      'mode': payload.activeModeId,
      'hints': payload.totalHintsSeen,
      'rand': payload.randomSolvedCount,
      'cur': payload.currentLevelByMode,
      'done': doneEncoded,
      'sols': payload.lastSolutions,
      'prefs': {
        'dark': payload.isDark,
        'live': payload.showLiveResult,
        'haptics': payload.hapticsEnabled,
        'sfx': payload.sfxEnabled,
        'music': payload.musicEnabled,
        'lang': payload.lang == AppLang.en ? 'en' : 'fr',
      },
    };

    final jsonBytes = utf8.encode(jsonEncode(map));
    final compressed = zlib.encode(jsonBytes);
    final b64 = base64UrlEncode(compressed);
    return '$prefix$b64';
  }

  /// Decodes either a compact `4E20:...` backup code (ignoring whitespace/newlines)
  /// or a raw JSON backup file. Returns null if invalid or corrupted.
  static BackupPayload? decode(String rawInput) {
    try {
      final trimmed = rawInput.trim();
      if (trimmed.isEmpty) return null;

      Map<String, dynamic> map;
      // Extract `4E20:...` token even if user pasted surrounding message text
      final idx = trimmed.indexOf(prefix);
      if (idx >= 0) {
        final token = trimmed
            .substring(idx + prefix.length)
            .replaceAll(RegExp(r'\s+'), '');
        final normalized = base64Url.normalize(token);
        final compressed = base64Url.decode(normalized);
        final jsonBytes = zlib.decode(compressed);
        final decoded = jsonDecode(utf8.decode(jsonBytes));
        if (decoded is! Map<String, dynamic>) return null;
        map = decoded;
      } else if (trimmed.startsWith('{')) {
        final decoded = jsonDecode(trimmed);
        if (decoded is! Map<String, dynamic>) return null;
        map = decoded;
      } else {
        return null;
      }

      final v = map['v'];
      if (v is! int || v < 1 || v > 10) return null;

      final modeIds = {for (final m in kAllGameModes) m.id: m.levelCount};
      final rawMode = map['mode'] as String? ?? 'm20';
      final activeMode = modeIds.containsKey(rawMode) ? rawMode : 'm20';

      final curOut = <String, int>{};
      final rawCur = map['cur'];
      if (rawCur is Map) {
        for (final entry in rawCur.entries) {
          final id = entry.key.toString();
          final maxCount = modeIds[id];
          if (maxCount != null && entry.value is int) {
            curOut[id] = (entry.value as int).clamp(0, maxCount - 1);
          }
        }
      }

      final doneOut = <String, Set<int>>{};
      final rawDone = map['done'];
      if (rawDone is Map) {
        for (final entry in rawDone.entries) {
          final id = entry.key.toString();
          final maxCount = modeIds[id];
          if (maxCount == null) continue;
          if (entry.value is String) {
            doneOut[id] = _decodeBitset(entry.value as String, maxCount);
          } else if (entry.value is List) {
            doneOut[id] = (entry.value as List)
                .whereType<int>()
                .where((i) => i >= 0 && i < maxCount)
                .toSet();
          }
        }
      }

      final solsOut = <String, String>{};
      final rawSols = map['sols'];
      if (rawSols is Map) {
        for (final entry in rawSols.entries) {
          if (entry.value is String) {
            solsOut[entry.key.toString()] = entry.value as String;
          }
        }
      }

      final prefs = map['prefs'] is Map ? map['prefs'] as Map : const {};
      return BackupPayload(
        version: v,
        timestampSec: map['ts'] is int ? map['ts'] as int : 0,
        activeModeId: activeMode,
        totalHintsSeen: map['hints'] is int ? (map['hints'] as int).clamp(0, 999999) : 0,
        randomSolvedCount: map['rand'] is int ? (map['rand'] as int).clamp(0, 999999) : 0,
        currentLevelByMode: curOut,
        completedByMode: doneOut,
        lastSolutions: solsOut,
        isDark: prefs['dark'] is bool ? prefs['dark'] as bool : true,
        showLiveResult: prefs['live'] is bool ? prefs['live'] as bool : true,
        hapticsEnabled: prefs['haptics'] is bool ? prefs['haptics'] as bool : true,
        sfxEnabled: prefs['sfx'] is bool ? prefs['sfx'] as bool : true,
        musicEnabled: prefs['music'] is bool ? prefs['music'] as bool : true,
        lang: prefs['lang'] == 'en' ? AppLang.en : AppLang.fr,
      );
    } catch (_) {
      return null;
    }
  }

  static String _encodeBitset(Set<int> indices, int maxLen) {
    final byteLen = (maxLen + 7) ~/ 8;
    final bytes = List<int>.filled(byteLen, 0);
    for (final idx in indices) {
      if (idx >= 0 && idx < maxLen) {
        bytes[idx >> 3] |= (1 << (idx & 7));
      }
    }
    // Trim trailing zero bytes for maximum compactness
    int end = byteLen;
    while (end > 0 && bytes[end - 1] == 0) {
      end--;
    }
    return base64UrlEncode(bytes.sublist(0, end));
  }

  static Set<int> _decodeBitset(String b64, int maxLen) {
    final result = <int>{};
    if (b64.isEmpty) return result;
    final bytes = base64Url.decode(base64Url.normalize(b64));
    for (int byteIdx = 0; byteIdx < bytes.length; byteIdx++) {
      final b = bytes[byteIdx];
      if (b == 0) continue;
      for (int bit = 0; bit < 8; bit++) {
        if ((b & (1 << bit)) != 0) {
          final levelIdx = (byteIdx << 3) | bit;
          if (levelIdx < maxLen) {
            result.add(levelIdx);
          }
        }
      }
    }
    return result;
  }
}
