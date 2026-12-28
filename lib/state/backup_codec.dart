import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

import '../data/levels_data.dart';
import '../l10n/strings.dart';

class BackupPayload {
  final int version;
  final int timestampSec;
  final String activeModeId;
  final int totalHintsSeen;
  final int randomSolvedCount;
  final String? lastDailySolutionDate;
  final String? lastDailySolutionKey;
  final Map<String, int> currentLevelByMode;
  final Map<String, Set<int>> completedByMode;
  final Map<String, String> lastSolutions;
  final bool isDark;
  final bool showLiveResult;
  final bool hapticsEnabled;
  final bool sfxEnabled;
  final bool musicEnabled;
  final int sceneStyle;
  final AppLang lang;

  const BackupPayload({
    this.version = 2,
    required this.timestampSec,
    required this.activeModeId,
    required this.totalHintsSeen,
    required this.randomSolvedCount,
    this.lastDailySolutionDate,
    this.lastDailySolutionKey,
    required this.currentLevelByMode,
    required this.completedByMode,
    required this.lastSolutions,
    required this.isDark,
    required this.showLiveResult,
    required this.hapticsEnabled,
    required this.sfxEnabled,
    required this.musicEnabled,
    this.sceneStyle = 0,
    required this.lang,
  });

  int get totalCompletedLevels =>
      completedByMode.values.fold<int>(0, (sum, s) => sum + s.length);
}

/// Tamper-resistant encrypted binary vault format for `.420sav` files.
///
/// Envelope layout (raw binary, NOT text/JSON/XML):
///   [0..3]   Magic bytes: 0x89, 0x34, 0x14, 0x56
///   [4]      Envelope format version: 0x02
///   [5]      Flags: 0x01 (zlib + HMAC-SHA256-CTR + Encrypt-then-MAC)
///   [6..21]  Random 16-byte per-file salt
///   [22..37] Random 16-byte per-file nonce
///   [38..N-33] Ciphertext (compressed binary bitfield payload XOR keystream)
///   [N-32..N-1] 32-byte HMAC-SHA256 authentication tag over bytes [0..N-33]
///
/// Official release builds inject a private 256-bit secret via
/// `--dart-define=VAULT_PEPPER=...` compiled into AOT native machine code.
class BackupCodec {
  static const String fileExtension = '.420sav';

  static const List<int> _magic = [0x89, 0x34, 0x14, 0x56];
  static const int _formatVersion = 2;
  static const int _flags = 1;
  static const int _saltLen = 16;
  static const int _nonceLen = 16;
  static const int _tagLen = 32;
  static const int _headerLen = 4 + 1 + 1 + _saltLen + _nonceLen; // 38 bytes
  static const int _maxPayloadBytes = 512 * 1024;
  static const int _kdfRounds = 64;

  static const String _buildPepper = String.fromEnvironment(
    'VAULT_PEPPER',
    defaultValue: '4e20-oss-local-vault-seed-v2',
  );

  static const List<int> _domainSalt = [
    0xA7, 0x4E, 0x20, 0x91, 0xC3, 0x5B, 0xE8, 0x12,
    0x6F, 0xD4, 0x39, 0x8A, 0x0D, 0x77, 0xF1, 0x2C,
  ];

  /// Encodes [payload] into a freshly salted, encrypted, HMAC-authenticated binary blob.
  static Uint8List encodeBytes(
    BackupPayload payload, {
    math.Random? random,
  }) {
    final rng = random ?? math.Random.secure();
    final salt = Uint8List.fromList(
      List<int>.generate(_saltLen, (_) => rng.nextInt(256)),
    );
    final nonce = Uint8List.fromList(
      List<int>.generate(_nonceLen, (_) => rng.nextInt(256)),
    );

    final plainBinary = _packBinaryPayload(payload);
    final compressed = Uint8List.fromList(zlib.encode(plainBinary));

    final keys = _deriveKeys(salt);
    final ciphertext = _ctrXor(keys.encKey, nonce, compressed);

    final envelopeLen = _headerLen + ciphertext.length + _tagLen;
    final out = Uint8List(envelopeLen);
    out.setRange(0, 4, _magic);
    out[4] = _formatVersion;
    out[5] = _flags;
    out.setRange(6, 6 + _saltLen, salt);
    out.setRange(6 + _saltLen, _headerLen, nonce);
    out.setRange(_headerLen, _headerLen + ciphertext.length, ciphertext);

    final tag = _computeMac(keys.macKey, out.sublist(0, envelopeLen - _tagLen));
    out.setRange(envelopeLen - _tagLen, envelopeLen, tag);
    return out;
  }

  /// Verifies envelope magic, version, and constant-time HMAC-SHA256 before
  /// decrypting, inflating, and strictly parsing the binary payload.
  /// Returns `null` on any tampering, truncation, text/JSON input, or schema violation.
  static BackupPayload? decodeBytes(Uint8List rawBytes) {
    try {
      if (rawBytes.length < _headerLen + _tagLen + 2 ||
          rawBytes.length > _maxPayloadBytes) {
        return null;
      }

      for (int i = 0; i < 4; i++) {
        if (rawBytes[i] != _magic[i]) return null;
      }
      if (rawBytes[4] != _formatVersion || rawBytes[5] != _flags) {
        return null;
      }

      final salt = rawBytes.sublist(6, 6 + _saltLen);
      final nonce = rawBytes.sublist(6 + _saltLen, _headerLen);
      final dataEnd = rawBytes.length - _tagLen;
      final ciphertext = rawBytes.sublist(_headerLen, dataEnd);
      final providedTag = rawBytes.sublist(dataEnd);

      final keys = _deriveKeys(salt);
      final expectedTag = _computeMac(keys.macKey, rawBytes.sublist(0, dataEnd));
      if (!_constantTimeEquals(expectedTag, providedTag)) {
        return null;
      }

      final compressed = _ctrXor(keys.encKey, nonce, ciphertext);
      final plainBinary = Uint8List.fromList(zlib.decode(compressed));
      return _unpackBinaryPayload(plainBinary);
    } catch (_) {
      return null;
    }
  }

  static ({List<int> encKey, List<int> macKey}) _deriveKeys(List<int> salt) {
    final rootMaterial = sha256.convert([
      ..._domainSalt,
      ...utf8.encode(_buildPepper),
      ..._magic,
    ]).bytes;

    // Iterated HMAC-SHA256 key stretching bound to the per-file random salt
    List<int> stretched = Hmac(sha256, rootMaterial).convert(salt).bytes;
    final prf = Hmac(sha256, stretched);
    for (int round = 0; round < _kdfRounds; round++) {
      stretched = prf.convert([
        ...stretched,
        ...salt,
        round & 0xFF,
      ]).bytes;
    }

    final splitter = Hmac(sha256, stretched);
    final encKey = splitter.convert(utf8.encode('4=20:vault:v2:enc')).bytes;
    final macKey = splitter.convert(utf8.encode('4=20:vault:v2:mac')).bytes;
    return (encKey: encKey, macKey: macKey);
  }

  static Uint8List _ctrXor(
    List<int> encKey,
    List<int> nonce,
    Uint8List input,
  ) {
    final out = Uint8List(input.length);
    final hmac = Hmac(sha256, encKey);
    final counterBlock = Uint8List(nonce.length + 4);
    counterBlock.setRange(0, nonce.length, nonce);

    int offset = 0;
    int blockIndex = 1;
    while (offset < input.length) {
      counterBlock[nonce.length] = (blockIndex >>> 24) & 0xFF;
      counterBlock[nonce.length + 1] = (blockIndex >>> 16) & 0xFF;
      counterBlock[nonce.length + 2] = (blockIndex >>> 8) & 0xFF;
      counterBlock[nonce.length + 3] = blockIndex & 0xFF;

      final streamBlock = hmac.convert(counterBlock).bytes;
      final chunkLen = math.min(streamBlock.length, input.length - offset);
      for (int i = 0; i < chunkLen; i++) {
        out[offset + i] = input[offset + i] ^ streamBlock[i];
      }
      offset += chunkLen;
      blockIndex++;
    }
    return out;
  }

  static List<int> _computeMac(List<int> macKey, List<int> data) {
    return Hmac(sha256, macKey).convert(data).bytes;
  }

  static bool _constantTimeEquals(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    int diff = 0;
    for (int i = 0; i < a.length; i++) {
      diff |= a[i] ^ b[i];
    }
    return diff == 0;
  }

  // ---- Pure binary payload serialization (zero JSON / XML / TXT) ----

  static Uint8List _packBinaryPayload(BackupPayload p) {
    final b = BytesBuilder(copy: false);

    void writeU8(int v) => b.addByte(v & 0xFF);
    void writeU16(int v) {
      b.addByte((v >>> 8) & 0xFF);
      b.addByte(v & 0xFF);
    }

    void writeU32(int v) {
      b.addByte((v >>> 24) & 0xFF);
      b.addByte((v >>> 16) & 0xFF);
      b.addByte((v >>> 8) & 0xFF);
      b.addByte(v & 0xFF);
    }

    void writeShortStr(String? s) {
      if (s == null || s.isEmpty) {
        writeU8(0);
        return;
      }
      final bytes = utf8.encode(s);
      final clipped = bytes.length > 120 ? bytes.sublist(0, 120) : bytes;
      writeU8(clipped.length);
      b.add(clipped);
    }

    writeU8(_formatVersion);
    writeU32(p.timestampSec < 0 ? 0 : p.timestampSec);

    final activeIdx = kAllGameModes.indexWhere((m) => m.id == p.activeModeId);
    writeU8(activeIdx >= 0 ? activeIdx : 0);
    writeU32(p.totalHintsSeen.clamp(0, 999999));
    writeU32(p.randomSolvedCount.clamp(0, 999999));

    int prefBits = 0;
    if (p.isDark) prefBits |= 1 << 0;
    if (p.showLiveResult) prefBits |= 1 << 1;
    if (p.hapticsEnabled) prefBits |= 1 << 2;
    if (p.sfxEnabled) prefBits |= 1 << 3;
    if (p.musicEnabled) prefBits |= 1 << 4;
    writeU8(prefBits);

    writeU8(p.lang.index);
    writeU8(p.sceneStyle.clamp(0, 5));

    writeShortStr(p.lastDailySolutionDate);
    writeShortStr(p.lastDailySolutionKey);

    writeU8(kAllGameModes.length);
    for (final mode in kAllGameModes) {
      final cur = (p.currentLevelByMode[mode.id] ?? 0)
          .clamp(0, mode.levelCount - 1);
      writeU16(cur);
      final doneBytes =
          _encodeBitsetBytes(p.completedByMode[mode.id] ?? const {}, mode.levelCount);
      writeU16(doneBytes.length);
      b.add(doneBytes);
    }

    final validSols = p.lastSolutions.entries
        .where((e) => e.key.isNotEmpty && e.value.isNotEmpty)
        .take(2000)
        .toList();
    writeU16(validSols.length);
    for (final entry in validSols) {
      writeShortStr(entry.key);
      writeShortStr(entry.value);
    }

    return b.toBytes();
  }

  static BackupPayload? _unpackBinaryPayload(Uint8List data) {
    int pos = 0;

    int readU8() {
      if (pos + 1 > data.length) throw const FormatException('EOF u8');
      return data[pos++];
    }

    int readU16() {
      if (pos + 2 > data.length) throw const FormatException('EOF u16');
      final v = (data[pos] << 8) | data[pos + 1];
      pos += 2;
      return v;
    }

    int readU32() {
      if (pos + 4 > data.length) throw const FormatException('EOF u32');
      final v = (data[pos] << 24) |
          (data[pos + 1] << 16) |
          (data[pos + 2] << 8) |
          data[pos + 3];
      pos += 4;
      return v;
    }

    String? readShortStr() {
      final len = readU8();
      if (len == 0) return null;
      if (len > 120 || pos + len > data.length) {
        throw const FormatException('Bad string length');
      }
      final s = utf8.decode(data.sublist(pos, pos + len));
      pos += len;
      return s;
    }

    final schemaVersion = readU8();
    if (schemaVersion != _formatVersion) return null;

    final timestampSec = readU32();
    final activeIdx = readU8();
    if (activeIdx >= kAllGameModes.length) return null;
    final activeModeId = kAllGameModes[activeIdx].id;

    final totalHintsSeen = readU32().clamp(0, 999999);
    final randomSolvedCount = readU32().clamp(0, 999999);

    final prefBits = readU8();
    final isDark = (prefBits & (1 << 0)) != 0;
    final showLiveResult = (prefBits & (1 << 1)) != 0;
    final hapticsEnabled = (prefBits & (1 << 2)) != 0;
    final sfxEnabled = (prefBits & (1 << 3)) != 0;
    final musicEnabled = (prefBits & (1 << 4)) != 0;

    final langIdx = readU8();
    final lang = (langIdx < AppLang.values.length)
        ? AppLang.values[langIdx]
        : AppLang.en;

    final sceneStyle = readU8().clamp(0, 5);

    final lastDailySolutionDate = readShortStr();
    final lastDailySolutionKey = readShortStr();

    final modeCount = readU8();
    if (modeCount != kAllGameModes.length) return null;

    final curOut = <String, int>{};
    final doneOut = <String, Set<int>>{};
    for (int i = 0; i < modeCount; i++) {
      final mode = kAllGameModes[i];
      final cur = readU16();
      if (cur >= mode.levelCount) return null;
      curOut[mode.id] = cur;

      final bitsetLen = readU16();
      final maxBytes = (mode.levelCount + 7) ~/ 8;
      if (bitsetLen > maxBytes || pos + bitsetLen > data.length) return null;
      final bitsetSlice = data.sublist(pos, pos + bitsetLen);
      pos += bitsetLen;
      doneOut[mode.id] = _decodeBitsetBytes(bitsetSlice, mode.levelCount);
    }

    final solsCount = readU16();
    if (solsCount > 2000) return null;
    final solsOut = <String, String>{};
    for (int i = 0; i < solsCount; i++) {
      final k = readShortStr();
      final v = readShortStr();
      if (k != null && v != null) {
        solsOut[k] = v;
      }
    }

    // Reject trailing unparsed bytes
    if (pos != data.length) return null;

    return BackupPayload(
      version: schemaVersion,
      timestampSec: timestampSec,
      activeModeId: activeModeId,
      totalHintsSeen: totalHintsSeen,
      randomSolvedCount: randomSolvedCount,
      lastDailySolutionDate: lastDailySolutionDate,
      lastDailySolutionKey: lastDailySolutionKey,
      currentLevelByMode: curOut,
      completedByMode: doneOut,
      lastSolutions: solsOut,
      isDark: isDark,
      showLiveResult: showLiveResult,
      hapticsEnabled: hapticsEnabled,
      sfxEnabled: sfxEnabled,
      musicEnabled: musicEnabled,
      sceneStyle: sceneStyle,
      lang: lang,
    );
  }

  static Uint8List _encodeBitsetBytes(Set<int> indices, int maxLen) {
    final byteLen = (maxLen + 7) ~/ 8;
    final bytes = Uint8List(byteLen);
    for (final idx in indices) {
      if (idx >= 0 && idx < maxLen) {
        bytes[idx >> 3] |= (1 << (idx & 7));
      }
    }
    int end = byteLen;
    while (end > 0 && bytes[end - 1] == 0) {
      end--;
    }
    return bytes.sublist(0, end);
  }

  static Set<int> _decodeBitsetBytes(Uint8List bytes, int maxLen) {
    final result = <int>{};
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
