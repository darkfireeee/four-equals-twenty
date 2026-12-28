import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../audio/backup_channel.dart';
import '../audio/sound_service.dart';
import '../data/levels_data.dart';
import '../engine/math_engine.dart';
import '../l10n/strings.dart';
import 'backup_codec.dart';

enum HoldingPiece { none, openParen, closeParen }

class GameController extends ChangeNotifier {
  final SoundService audio;
  final BackupChannelService backupChannel;
  DateTime Function() _now;

  GameController({
    SoundService? audio,
    BackupChannelService? backupChannel,
    DateTime Function()? clock,
  })  : audio = audio ?? SoundService(),
        backupChannel = backupChannel ?? BackupChannelService(),
        _now = clock ?? DateTime.now;

  /// Test hook to simulate day rollover cleanly.
  @visibleForTesting
  void setClock(DateTime Function() clock) {
    _now = clock;
    notifyListeners();
  }

  SharedPreferences? _prefs;
  bool _initialized = false;

  // Settings
  bool _isDark = true;
  bool _showLiveResult = true;
  bool _hapticsEnabled = true;
  bool _sfxEnabled = true;
  bool _musicEnabled = true;
  int _sceneStyle = 0; // 0 = Auto (varied), 1..5 = specific landscape
  AppLang _lang = AppLang.en;

  // Mode & progress state
  int _modeIndex = 0; // 0 = 4=20 (main mode)
  final Map<String, Set<int>> _completedByMode = {};
  final Map<String, int> _currentLevelByMode = {};
  final Map<String, String> _lastSolutionByKey = {};
  int _totalHintsSeen = 0;

  // Strict 1-solution-per-day limit (like 4=10!)
  String? _lastDailySolutionDate; // "YYYY-MM-DD"
  String? _lastDailySolutionKey; // "${modeId}_${levelIndex}"

  // Endless random practice mode
  bool _isRandomPractice = false;
  int _randomSolvedCount = 0;
  LevelDef? _randomLevel;
  final math.Random _rng = math.Random();

  // Active board state
  List<int> _originalDigits = [5, 5, 5, 5];
  List<int> _digits = [5, 5, 5, 5];
  final List<MathOp?> _ops = [null, null, null];
  int? _openParenIndex; // 0, 1, or 2 (placed before digit)
  int? _closeParenIndex; // 1, 2, or 3 (placed after digit)

  // Interaction state
  int? _selectedDigitIndex;
  int? _selectedSlotIndex;
  HoldingPiece _holdingPiece = HoldingPiece.none;

  // Evaluation & feedback state
  bool _isSolved = false;
  Rational? _lastResult;
  bool _lastDivisionByZero = false;
  int _wrongAttemptTick = 0;

  // Help overlay state
  SolvedExpression? _cachedSolution;

  // Getters
  bool get initialized => _initialized;
  bool get isDark => _isDark;
  bool get showLiveResult => _showLiveResult;
  bool get hapticsEnabled => _hapticsEnabled;
  bool get sfxEnabled => _sfxEnabled;
  bool get musicEnabled => _musicEnabled;
  int get sceneStyle => _sceneStyle;
  AppLang get lang => _lang;
  AppStrings get s => AppStrings(_lang);

  /// Resolved landscape index (0..4):
  /// 0 = Mountains, 1 = Desert Dunes, 2 = Moonlit Ocean, 3 = Aurora Forest, 4 = Misty Hills.
  int get activeSceneIndex {
    if (_sceneStyle >= 1 && _sceneStyle <= 5) {
      return _sceneStyle - 1;
    }
    final lvlBucket =
        _isRandomPractice ? _randomSolvedCount : (currentLevelIndex ~/ 5);
    return (_modeIndex + lvlBucket) % 5;
  }

  GameModeSpec get currentMode => kAllGameModes[_modeIndex];
  int get currentModeIndex => _modeIndex;
  int get target => currentMode.target;
  bool get isRandomPractice => _isRandomPractice;
  int get randomSolvedCount => _randomSolvedCount;
  int get totalHintsSeen => _totalHintsSeen;

  int get currentLevelIndex => _currentLevelByMode[currentMode.id] ?? 0;
  int get currentLevelNumber => currentLevelIndex + 1;

  int get totalCompletedAllModes =>
      _completedByMode.values.fold<int>(0, (sum, set) => sum + set.length);

  int get totalLevelsAllModes =>
      kAllGameModes.fold<int>(0, (sum, m) => sum + m.levelCount);

  LevelDef get currentLevelDef {
    if (_isRandomPractice && _randomLevel != null) {
      return _randomLevel!;
    }
    return LevelDef.unpack(currentMode.packedLevels[currentLevelIndex]);
  }

  String get _currentPuzzleKey => _isRandomPractice
      ? 'rand_${currentMode.id}_${_originalDigits.join()}'
      : '${currentMode.id}_$currentLevelIndex';

  String _todayDateKey() {
    final now = _now();
    final y = now.year.toString().padLeft(4, '0');
    final m = now.month.toString().padLeft(2, '0');
    final d = now.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  bool get hasUsedDailySolutionToday =>
      _lastDailySolutionDate == _todayDateKey();

  /// True when the player spent today's solution on THIS exact puzzle (so they can view it again today).
  bool get isSolutionRevealedForCurrent =>
      hasUsedDailySolutionToday && _lastDailySolutionKey == _currentPuzzleKey;

  bool get canRevealDailySolutionNow =>
      !hasUsedDailySolutionToday || isSolutionRevealedForCurrent;

  Duration get timeUntilNextDailySolution {
    final now = _now();
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    final diff = tomorrow.difference(now);
    return diff.isNegative ? Duration.zero : diff;
  }

  String? get lastSolutionForCurrentLevel {
    if (_isRandomPractice) return null;
    return _lastSolutionByKey['${currentMode.id}_$currentLevelIndex'];
  }

  List<int> get digits => List.unmodifiable(_digits);
  List<int> get originalDigits => List.unmodifiable(_originalDigits);
  List<MathOp?> get ops => List.unmodifiable(_ops);
  int? get openParenIndex => _openParenIndex;
  int? get closeParenIndex => _closeParenIndex;

  ParenSpan? get paren {
    if (_openParenIndex == null || _closeParenIndex == null) return null;
    final span = ParenSpan(_openParenIndex!, _closeParenIndex!);
    return span.isValid ? span : null;
  }

  bool get hasUnbalancedParen =>
      (_openParenIndex != null) != (_closeParenIndex != null);

  int? get selectedDigitIndex => _selectedDigitIndex;
  int? get selectedSlotIndex => _selectedSlotIndex;
  HoldingPiece get holdingPiece => _holdingPiece;

  bool get isSolved => _isSolved;
  Rational? get lastResult => _lastResult;
  bool get lastDivisionByZero => _lastDivisionByZero;
  int get wrongAttemptTick => _wrongAttemptTick;
  bool get allSlotsFilled => _ops.every((op) => op != null);

  SolvedExpression? get cachedSolution => _cachedSolution;

  Set<int> completedLevelsFor(String modeId) =>
      _completedByMode[modeId] ?? const {};

  int completedCountFor(String modeId) => completedLevelsFor(modeId).length;

  bool isLevelCompleted(String modeId, int levelIndex) =>
      completedLevelsFor(modeId).contains(levelIndex);

  Future<void> init({SharedPreferences? prefsOverride}) async {
    _prefs = prefsOverride ?? await SharedPreferences.getInstance();
    _isDark = _prefs?.getBool('pref_dark') ?? true;
    _showLiveResult = _prefs?.getBool('pref_live_result') ?? true;
    _hapticsEnabled = _prefs?.getBool('pref_haptics') ?? true;
    _sfxEnabled = _prefs?.getBool('pref_sfx') ?? true;
    _musicEnabled = _prefs?.getBool('pref_music') ?? true;
    _sceneStyle = (_prefs?.getInt('pref_scene_style') ?? 0).clamp(0, 5);
    _totalHintsSeen = _prefs?.getInt('pref_hints_seen') ?? 0;
    _lastDailySolutionDate = _prefs?.getString('pref_daily_sol_date');
    _lastDailySolutionKey = _prefs?.getString('pref_daily_sol_key');

    final savedLang = _prefs?.getString('pref_lang');
    if (savedLang != null) {
      _lang = AppLang.fromCode(savedLang);
    } else {
      final sysLang = PlatformDispatcher.instance.locale.languageCode;
      _lang = AppLang.fromCode(sysLang);
    }

    final savedModeId = _prefs?.getString('pref_mode_id') ?? 'm20';
    final idx = kAllGameModes.indexWhere((m) => m.id == savedModeId);
    _modeIndex = idx >= 0 ? idx : 0;

    for (final mode in kAllGameModes) {
      final rawCompleted = _prefs?.getStringList('completed_${mode.id}') ?? [];
      _completedByMode[mode.id] =
          rawCompleted.map((e) => int.tryParse(e)).whereType<int>().toSet();
      final savedLvl = _prefs?.getInt('current_${mode.id}') ?? 0;
      _currentLevelByMode[mode.id] = savedLvl.clamp(0, mode.levelCount - 1);
    }

    final keys = _prefs?.getKeys() ?? const <String>{};
    for (final k in keys) {
      if (k.startsWith('sol_')) {
        final v = _prefs?.getString(k);
        if (v != null) _lastSolutionByKey[k.substring(4)] = v;
      }
    }

    _randomSolvedCount = _prefs?.getInt('random_solved') ?? 0;
    _initialized = true;
    _loadBoardForCurrentLevel();

    unawaited(
      audio.configure(
        sfxEnabled: _sfxEnabled,
        musicEnabled: _musicEnabled,
      ),
    );
    notifyListeners();
  }

  void _loadBoardForCurrentLevel() {
    final def = currentLevelDef;
    _originalDigits = List<int>.from(def.digits);
    _digits = List<int>.from(def.digits);
    _ops[0] = null;
    _ops[1] = null;
    _ops[2] = null;
    _openParenIndex = null;
    _closeParenIndex = null;
    _selectedDigitIndex = null;
    _selectedSlotIndex = null;
    _holdingPiece = HoldingPiece.none;
    _isSolved = false;
    _lastResult = null;
    _lastDivisionByZero = false;
    _cachedSolution = null;
  }

  void _hapticLight() {
    if (_hapticsEnabled) HapticFeedback.selectionClick();
  }

  void _hapticMedium() {
    if (_hapticsEnabled) HapticFeedback.mediumImpact();
  }

  void _hapticError() {
    if (_hapticsEnabled) HapticFeedback.lightImpact();
  }

  /// Crisp glass micro-tick for UI buttons (menu, toggles, tabs, selectors).
  void playButtonFeedback() {
    _hapticLight();
    if (_sfxEnabled) unawaited(audio.playSfx(SoundEffect.button));
  }

  /// Soft matte-tile lift for picking up / dragging puzzle pieces.
  void playPickupFeedback() {
    _hapticLight();
    if (_sfxEnabled) unawaited(audio.playSfx(SoundEffect.pickup));
  }

  void _playDropFeedback() {
    _hapticLight();
    if (_sfxEnabled) unawaited(audio.playSfx(SoundEffect.drop));
  }

  void _playRemoveFeedback() {
    _hapticLight();
    if (_sfxEnabled) unawaited(audio.playSfx(SoundEffect.remove));
  }

  // ---- Cross-device Encrypted Binary Backup & Restore (.420sav) ----

  Uint8List exportBackupBytes() {
    final payload = BackupPayload(
      timestampSec: _now().millisecondsSinceEpoch ~/ 1000,
      activeModeId: currentMode.id,
      totalHintsSeen: _totalHintsSeen,
      randomSolvedCount: _randomSolvedCount,
      lastDailySolutionDate: _lastDailySolutionDate,
      lastDailySolutionKey: _lastDailySolutionKey,
      currentLevelByMode: Map<String, int>.from(_currentLevelByMode),
      completedByMode: {
        for (final entry in _completedByMode.entries)
          entry.key: Set<int>.from(entry.value),
      },
      lastSolutions: Map<String, String>.from(_lastSolutionByKey),
      isDark: _isDark,
      showLiveResult: _showLiveResult,
      hapticsEnabled: _hapticsEnabled,
      sfxEnabled: _sfxEnabled,
      musicEnabled: _musicEnabled,
      sceneStyle: _sceneStyle,
      lang: _lang,
    );
    return BackupCodec.encodeBytes(payload);
  }

  Future<BackupPayload?> importBackupBytes(
    Uint8List rawBytes, {
    bool merge = true,
  }) async {
    final payload = BackupCodec.decodeBytes(rawBytes);
    if (payload == null) return null;

    if (!merge) {
      for (final mode in kAllGameModes) {
        _completedByMode[mode.id] = <int>{};
        _currentLevelByMode[mode.id] = 0;
        await _prefs?.remove('completed_${mode.id}');
      }
      for (final k in _lastSolutionByKey.keys.toList()) {
        await _prefs?.remove('sol_$k');
      }
      _lastSolutionByKey.clear();
    }

    for (final mode in kAllGameModes) {
      final incomingSet = payload.completedByMode[mode.id] ?? const <int>{};
      final targetSet = _completedByMode.putIfAbsent(mode.id, () => <int>{});
      targetSet.addAll(incomingSet);
      await _prefs?.setStringList(
        'completed_${mode.id}',
        targetSet.map((e) => e.toString()).toList(),
      );

      final incomingCur = payload.currentLevelByMode[mode.id] ?? 0;
      final existingCur = _currentLevelByMode[mode.id] ?? 0;
      final nextCur = merge ? math.max(existingCur, incomingCur) : incomingCur;
      _currentLevelByMode[mode.id] = nextCur.clamp(0, mode.levelCount - 1);
      await _prefs?.setInt('current_${mode.id}', _currentLevelByMode[mode.id]!);
    }

    for (final entry in payload.lastSolutions.entries) {
      _lastSolutionByKey[entry.key] = entry.value;
      await _prefs?.setString('sol_${entry.key}', entry.value);
    }

    _totalHintsSeen = math.max(_totalHintsSeen, payload.totalHintsSeen);
    _randomSolvedCount = merge
        ? math.max(_randomSolvedCount, payload.randomSolvedCount)
        : payload.randomSolvedCount;
    await _prefs?.setInt('pref_hints_seen', _totalHintsSeen);
    await _prefs?.setInt('random_solved', _randomSolvedCount);

    // Anti-save-scum: NEVER clear today's daily-solution lock by re-importing an older save.
    // Conversely, if the backup used today's solution on another device, carry the lock over.
    final today = _todayDateKey();
    final localUsedToday = _lastDailySolutionDate == today;
    final backupUsedToday = payload.lastDailySolutionDate == today;
    if (!localUsedToday && backupUsedToday) {
      _lastDailySolutionDate = payload.lastDailySolutionDate;
      _lastDailySolutionKey = payload.lastDailySolutionKey;
      await _prefs?.setString(
        'pref_daily_sol_date',
        _lastDailySolutionDate!,
      );
      if (_lastDailySolutionKey != null) {
        await _prefs?.setString(
          'pref_daily_sol_key',
          _lastDailySolutionKey!,
        );
      }
    }

    final idx = kAllGameModes.indexWhere((m) => m.id == payload.activeModeId);
    if (idx >= 0) {
      _modeIndex = idx;
      await _prefs?.setString('pref_mode_id', currentMode.id);
    }

    _sceneStyle = payload.sceneStyle.clamp(0, 5);
    await _prefs?.setInt('pref_scene_style', _sceneStyle);

    _isRandomPractice = false;
    _loadBoardForCurrentLevel();
    _hapticMedium();
    if (_sfxEnabled) unawaited(audio.playSfx(SoundEffect.win));
    notifyListeners();
    return payload;
  }

  // ---- Mode & Level navigation ----

  void selectMode(int index) {
    if (index < 0 || index >= kAllGameModes.length) return;
    _modeIndex = index;
    _isRandomPractice = false;
    _prefs?.setString('pref_mode_id', currentMode.id);
    _loadBoardForCurrentLevel();
    playButtonFeedback();
    notifyListeners();
  }

  void selectLevel(int levelIndex) {
    if (levelIndex < 0 || levelIndex >= currentMode.levelCount) return;
    _isRandomPractice = false;
    _currentLevelByMode[currentMode.id] = levelIndex;
    _prefs?.setInt('current_${currentMode.id}', levelIndex);
    _loadBoardForCurrentLevel();
    playButtonFeedback();
    notifyListeners();
  }

  void startRandomPractice() {
    _isRandomPractice = true;
    _randomLevel = PuzzleSolver.generateRandomLevel(target, _rng);
    _loadBoardForCurrentLevel();
    playButtonFeedback();
    notifyListeners();
  }

  void exitRandomPractice() {
    _isRandomPractice = false;
    _loadBoardForCurrentLevel();
    playButtonFeedback();
    notifyListeners();
  }

  void nextLevel() {
    if (_isRandomPractice) {
      _randomLevel = PuzzleSolver.generateRandomLevel(target, _rng);
      _loadBoardForCurrentLevel();
      playButtonFeedback();
      notifyListeners();
      return;
    }
    final completed = _completedByMode[currentMode.id] ?? {};
    int next = currentLevelIndex + 1;
    if (next >= currentMode.levelCount) {
      final firstMissing = List.generate(currentMode.levelCount, (i) => i)
          .firstWhere((i) => !completed.contains(i), orElse: () => 0);
      next = firstMissing;
    }
    selectLevel(next);
  }

  void previousLevel() {
    if (_isRandomPractice) return;
    if (currentLevelIndex > 0) {
      selectLevel(currentLevelIndex - 1);
    }
  }

  // ---- Free Parentheses Placement (`(` and `)` independently!) ----

  bool canPlaceOpenParenAt(int digitIndex) {
    if (!currentLevelDef.isParenAllowed || _isSolved) return false;
    if (digitIndex < 0 || digitIndex > 2) return false;
    if (_closeParenIndex != null) {
      if (digitIndex >= _closeParenIndex!) return false;
      if (digitIndex == 0 && _closeParenIndex == 3) return false;
    }
    return true;
  }

  bool canPlaceCloseParenAt(int digitIndex) {
    if (!currentLevelDef.isParenAllowed || _isSolved) return false;
    if (digitIndex < 1 || digitIndex > 3) return false;
    if (_openParenIndex != null) {
      if (digitIndex <= _openParenIndex!) return false;
      if (_openParenIndex == 0 && digitIndex == 3) return false;
    }
    return true;
  }

  void placeOpenParen(int digitIndex) {
    if (_isSolved || !currentLevelDef.isParenAllowed) return;
    if (digitIndex < 0 || digitIndex > 2) return;
    if (_closeParenIndex != null &&
        (digitIndex >= _closeParenIndex! ||
            (digitIndex == 0 && _closeParenIndex == 3))) {
      _closeParenIndex = null;
    }
    _openParenIndex = digitIndex;
    _holdingPiece = HoldingPiece.none;
    _selectedDigitIndex = null;
    _playDropFeedback();
    _evaluateIfReady();
    notifyListeners();
  }

  void placeCloseParen(int digitIndex) {
    if (_isSolved || !currentLevelDef.isParenAllowed) return;
    if (digitIndex < 1 || digitIndex > 3) return;
    if (_openParenIndex != null &&
        (digitIndex <= _openParenIndex! ||
            (_openParenIndex == 0 && digitIndex == 3))) {
      _openParenIndex = null;
    }
    _closeParenIndex = digitIndex;
    _holdingPiece = HoldingPiece.none;
    _selectedDigitIndex = null;
    _playDropFeedback();
    _evaluateIfReady();
    notifyListeners();
  }

  void removeOpenParen() {
    if (_isSolved || _openParenIndex == null) return;
    _openParenIndex = null;
    _holdingPiece = HoldingPiece.none;
    _playRemoveFeedback();
    _evaluateIfReady();
    notifyListeners();
  }

  void removeCloseParen() {
    if (_isSolved || _closeParenIndex == null) return;
    _closeParenIndex = null;
    _holdingPiece = HoldingPiece.none;
    _playRemoveFeedback();
    _evaluateIfReady();
    notifyListeners();
  }

  void tapOpenParenTray() {
    if (_isSolved || !currentLevelDef.isParenAllowed) return;
    _selectedDigitIndex = null;
    if (_holdingPiece == HoldingPiece.openParen) {
      _holdingPiece = HoldingPiece.none;
      _playRemoveFeedback();
    } else {
      _holdingPiece = HoldingPiece.openParen;
      playPickupFeedback();
    }
    notifyListeners();
  }

  void tapCloseParenTray() {
    if (_isSolved || !currentLevelDef.isParenAllowed) return;
    _selectedDigitIndex = null;
    if (_holdingPiece == HoldingPiece.closeParen) {
      _holdingPiece = HoldingPiece.none;
      _playRemoveFeedback();
    } else {
      _holdingPiece = HoldingPiece.closeParen;
      playPickupFeedback();
    }
    notifyListeners();
  }

  // ---- Digits & Operators ----

  void tapDigit(int index) {
    if (_isSolved) return;

    if (_holdingPiece == HoldingPiece.openParen) {
      if (canPlaceOpenParenAt(index)) {
        placeOpenParen(index);
      }
      return;
    }
    if (_holdingPiece == HoldingPiece.closeParen) {
      if (canPlaceCloseParenAt(index)) {
        placeCloseParen(index);
      }
      return;
    }

    if (_selectedDigitIndex == null) {
      _selectedDigitIndex = index;
      playPickupFeedback();
    } else if (_selectedDigitIndex == index) {
      _selectedDigitIndex = null;
      _playRemoveFeedback();
    } else {
      swapDigits(_selectedDigitIndex!, index);
      _selectedDigitIndex = null;
      return;
    }
    notifyListeners();
  }

  void swapDigits(int fromIndex, int toIndex) {
    if (_isSolved || fromIndex == toIndex) return;
    if (fromIndex < 0 || fromIndex > 3 || toIndex < 0 || toIndex > 3) return;
    final tmp = _digits[fromIndex];
    _digits[fromIndex] = _digits[toIndex];
    _digits[toIndex] = tmp;
    _selectedDigitIndex = null;
    _holdingPiece = HoldingPiece.none;
    _playDropFeedback();
    _evaluateIfReady();
    notifyListeners();
  }

  void tapSlot(int slotIndex) {
    if (_isSolved) return;
    _holdingPiece = HoldingPiece.none;
    _selectedDigitIndex = null;

    if (_ops[slotIndex] != null) {
      _ops[slotIndex] = null;
      _selectedSlotIndex = slotIndex;
      _lastResult = null;
      _lastDivisionByZero = false;
      _playRemoveFeedback();
    } else {
      _selectedSlotIndex = slotIndex;
      playPickupFeedback();
    }
    notifyListeners();
  }

  void clearSlot(int slotIndex) {
    if (_isSolved || slotIndex < 0 || slotIndex > 2) return;
    if (_ops[slotIndex] != null) {
      _ops[slotIndex] = null;
      _lastResult = null;
      _lastDivisionByZero = false;
      _playRemoveFeedback();
      notifyListeners();
    }
  }

  void moveOperator(int fromSlot, int toSlot) {
    if (_isSolved || fromSlot == toSlot) return;
    if (fromSlot < 0 || fromSlot > 2 || toSlot < 0 || toSlot > 2) return;
    final op = _ops[fromSlot];
    if (op == null) return;
    final destOp = _ops[toSlot];
    _ops[toSlot] = op;
    _ops[fromSlot] = destOp;
    _selectedSlotIndex = null;
    _playDropFeedback();
    _evaluateIfReady();
    notifyListeners();
  }

  void tapOperator(MathOp op) {
    if (_isSolved || !currentLevelDef.isOpAllowed(op)) return;
    _holdingPiece = HoldingPiece.none;
    _selectedDigitIndex = null;

    int targetSlot;
    if (_selectedSlotIndex != null && _ops[_selectedSlotIndex!] == null) {
      targetSlot = _selectedSlotIndex!;
    } else {
      final firstEmpty = _ops.indexWhere((e) => e == null);
      targetSlot = firstEmpty >= 0 ? firstEmpty : (_selectedSlotIndex ?? 2);
    }
    placeOperator(targetSlot, op);
  }

  void placeOperator(int slotIndex, MathOp op) {
    if (_isSolved || !currentLevelDef.isOpAllowed(op)) return;
    if (slotIndex < 0 || slotIndex > 2) return;

    _holdingPiece = HoldingPiece.none;
    _selectedDigitIndex = null;
    _ops[slotIndex] = op;
    _playDropFeedback();

    final nextEmpty = _ops.indexWhere((e) => e == null);
    _selectedSlotIndex = nextEmpty >= 0 ? nextEmpty : null;

    _evaluateIfReady();
    notifyListeners();
  }

  void resetOrderAndClear() {
    _digits = List<int>.from(_originalDigits);
    _ops[0] = null;
    _ops[1] = null;
    _ops[2] = null;
    _openParenIndex = null;
    _closeParenIndex = null;
    _selectedDigitIndex = null;
    _selectedSlotIndex = null;
    _holdingPiece = HoldingPiece.none;
    _isSolved = false;
    _lastResult = null;
    _lastDivisionByZero = false;
    _playRemoveFeedback();
    notifyListeners();
  }

  void _evaluateIfReady() {
    if (!allSlotsFilled || hasUnbalancedParen) {
      _lastResult = null;
      _lastDivisionByZero = false;
      return;
    }

    final filledOps = [for (final o in _ops) o!];
    final result = MathEvaluator.evaluate(_digits, filledOps, paren);

    if (result == null) {
      _lastResult = null;
      _lastDivisionByZero = true;
      _wrongAttemptTick++;
      _hapticError();
      if (_sfxEnabled) unawaited(audio.playSfx(SoundEffect.wrong));
      return;
    }

    _lastResult = result;
    _lastDivisionByZero = false;

    if (result.equalsInt(target)) {
      _isSolved = true;
      _selectedSlotIndex = null;
      _selectedDigitIndex = null;
      _holdingPiece = HoldingPiece.none;
      _hapticMedium();
      if (_sfxEnabled) unawaited(audio.playSfx(SoundEffect.win));
      final solvedExpr = SolvedExpression(
        digits: List<int>.from(_digits),
        ops: filledOps,
        paren: paren,
      ).format();
      _recordSolved(solvedExpr);
    } else {
      _wrongAttemptTick++;
      _hapticError();
      if (_sfxEnabled) unawaited(audio.playSfx(SoundEffect.wrong));
    }
  }

  void _recordSolved(String formattedExpr) {
    if (_isRandomPractice) {
      _randomSolvedCount++;
      _prefs?.setInt('random_solved', _randomSolvedCount);
      return;
    }
    final modeId = currentMode.id;
    final key = '${modeId}_$currentLevelIndex';
    _lastSolutionByKey[key] = formattedExpr;
    _prefs?.setString('sol_$key', formattedExpr);

    final set = _completedByMode.putIfAbsent(modeId, () => <int>{});
    if (set.add(currentLevelIndex)) {
      _prefs?.setStringList(
        'completed_$modeId',
        set.map((e) => e.toString()).toList(),
      );
    }
  }

  // ---- Daily Solution (strictly 1 per calendar day!) ----

  SolvedExpression? ensureSolution() {
    _cachedSolution ??= PuzzleSolver.solve(
      currentLevelDef.digits,
      target,
      currentLevelDef.allowedMask,
    );
    return _cachedSolution;
  }

  /// Reveals the solution if today's 1-per-day quota is available (or already spent on this level).
  /// Returns `true` if revealed, `false` if today's solution was already used on another level.
  bool revealDailySolution() {
    ensureSolution();
    if (isSolutionRevealedForCurrent) {
      playButtonFeedback();
      notifyListeners();
      return true;
    }
    if (hasUsedDailySolutionToday) {
      _hapticError();
      if (_sfxEnabled) unawaited(audio.playSfx(SoundEffect.wrong));
      notifyListeners();
      return false;
    }

    final today = _todayDateKey();
    final key = _currentPuzzleKey;
    _lastDailySolutionDate = today;
    _lastDailySolutionKey = key;
    _totalHintsSeen++;
    _prefs?.setString('pref_daily_sol_date', today);
    _prefs?.setString('pref_daily_sol_key', key);
    _prefs?.setInt('pref_hints_seen', _totalHintsSeen);
    playButtonFeedback();
    notifyListeners();
    return true;
  }

  /// Applies the solution only if it has already been unlocked/revealed for this level today.
  void applyRevealedSolution() {
    if (!isSolutionRevealedForCurrent) return;
    final sol = ensureSolution();
    if (sol == null) return;
    _digits = List<int>.from(sol.digits);
    _ops[0] = sol.ops[0];
    _ops[1] = sol.ops[1];
    _ops[2] = sol.ops[2];
    _openParenIndex = sol.paren?.start;
    _closeParenIndex = sol.paren?.end;
    _holdingPiece = HoldingPiece.none;
    _selectedDigitIndex = null;
    _selectedSlotIndex = null;
    _evaluateIfReady();
    notifyListeners();
  }

  // ---- Settings ----

  void setDark(bool dark) {
    _isDark = dark;
    _prefs?.setBool('pref_dark', dark);
    playButtonFeedback();
    notifyListeners();
  }

  void setSceneStyle(int style) {
    _sceneStyle = style.clamp(0, 5);
    _prefs?.setInt('pref_scene_style', _sceneStyle);
    playButtonFeedback();
    notifyListeners();
  }

  void setShowLiveResult(bool show) {
    _showLiveResult = show;
    _prefs?.setBool('pref_live_result', show);
    playButtonFeedback();
    notifyListeners();
  }

  void setHapticsEnabled(bool enabled) {
    _hapticsEnabled = enabled;
    _prefs?.setBool('pref_haptics', enabled);
    if (enabled) HapticFeedback.selectionClick();
    notifyListeners();
  }

  void setSfxEnabled(bool enabled) {
    _sfxEnabled = enabled;
    _prefs?.setBool('pref_sfx', enabled);
    unawaited(audio.setSfxEnabled(enabled));
    if (enabled) unawaited(audio.playSfx(SoundEffect.button));
    notifyListeners();
  }

  void setMusicEnabled(bool enabled) {
    _musicEnabled = enabled;
    _prefs?.setBool('pref_music', enabled);
    unawaited(audio.setMusicEnabled(enabled));
    if (_sfxEnabled) unawaited(audio.playSfx(SoundEffect.button));
    notifyListeners();
  }

  void setLanguage(AppLang lang) {
    _lang = lang;
    _prefs?.setString('pref_lang', lang.code);
    playButtonFeedback();
    notifyListeners();
  }

  void resetCurrentModeProgress() {
    final modeId = currentMode.id;
    _completedByMode[modeId] = <int>{};
    _currentLevelByMode[modeId] = 0;
    _prefs?.remove('completed_$modeId');
    _prefs?.setInt('current_$modeId', 0);
    _isRandomPractice = false;
    _loadBoardForCurrentLevel();
    _hapticMedium();
    notifyListeners();
  }
}
