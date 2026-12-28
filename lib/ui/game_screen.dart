import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../engine/math_engine.dart';
import '../state/game_controller.dart';
import '../theme/app_theme.dart';
import 'level_selector_screen.dart';
import 'modes_screen.dart';
import 'settings_sheet.dart';

enum _DragKind { digit, trayOp, placedOp, openParen, closeParen }

class _PieceDrag {
  final _DragKind kind;
  final int? index; // digit index (0..3) or slot index (0..2)
  final MathOp? op;

  const _PieceDrag.digit(int this.index)
      : kind = _DragKind.digit,
        op = null;
  const _PieceDrag.trayOp(MathOp this.op)
      : kind = _DragKind.trayOp,
        index = null;
  const _PieceDrag.placedOp(int this.index, MathOp this.op)
      : kind = _DragKind.placedOp;
  const _PieceDrag.openParen()
      : kind = _DragKind.openParen,
        index = null,
        op = null;
  const _PieceDrag.closeParen()
      : kind = _DragKind.closeParen,
        index = null,
        op = null;

  bool get isOperator =>
      kind == _DragKind.trayOp || kind == _DragKind.placedOp;
}

class GameScreen extends StatefulWidget {
  final GameController controller;

  const GameScreen({super.key, required this.controller});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shakeController;
  int _lastWrongTick = 0;

  // Live drag tracking so subtle drop slots illuminate cleanly while dragging (like 4=10!)
  _DragKind? _activeDragKind;
  bool _showHelpOverlay = false;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    );
    _lastWrongTick = widget.controller.wrongAttemptTick;
    widget.controller.addListener(_onControllerChanged);
  }

  void _onControllerChanged() {
    if (widget.controller.wrongAttemptTick != _lastWrongTick) {
      _lastWrongTick = widget.controller.wrongAttemptTick;
      _shakeController.forward(from: 0);
    }
    if (widget.controller.isSolved && _showHelpOverlay) {
      setState(() => _showHelpOverlay = false);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerChanged);
    _shakeController.dispose();
    super.dispose();
  }

  void _startDrag(_DragKind kind) {
    widget.controller.playPickupFeedback();
    setState(() => _activeDragKind = kind);
  }

  void _endDrag() {
    if (_activeDragKind != null) {
      setState(() => _activeDragKind = null);
    }
  }

  void _openModes(AppPalette p) {
    widget.controller.playButtonFeedback();
    setState(() => _showHelpOverlay = false);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ModesScreen(controller: widget.controller, palette: p),
      ),
    );
  }

  void _openLevels(AppPalette p) {
    widget.controller.playButtonFeedback();
    setState(() => _showHelpOverlay = false);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            LevelSelectorScreen(controller: widget.controller, palette: p),
      ),
    );
  }

  void _toggleHelpOverlay() {
    widget.controller.playButtonFeedback();
    if (!_showHelpOverlay) {
      widget.controller.ensureSolution();
    }
    setState(() => _showHelpOverlay = !_showHelpOverlay);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final c = widget.controller;
        final p = c.isDark ? AppPalette.dark : AppPalette.light;
        final s = c.s;
        final mode = c.currentMode;
        final def = c.currentLevelDef;

        final isDraggingOp = _activeDragKind == _DragKind.trayOp ||
            _activeDragKind == _DragKind.placedOp;
        final isDraggingOpenParen = _activeDragKind == _DragKind.openParen ||
            c.holdingPiece == HoldingPiece.openParen;
        final isDraggingCloseParen = _activeDragKind == _DragKind.closeParen ||
            c.holdingPiece == HoldingPiece.closeParen;

        return Scaffold(
          backgroundColor: p.bg,
          body: Stack(
            children: [
              Column(
                children: [
                  // ---- Top Starry Night Sky + Layered Mountain Horizon (4=10 style) ----
                  Expanded(
                    flex: 46,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        CustomPaint(
                          painter: _SkyScenePainter(
                            isDark: c.isDark,
                            sceneIndex: c.activeSceneIndex,
                          ),
                        ),
                        SafeArea(
                          bottom: false,
                          child: Column(
                            children: [
                              // Top navigation bar inside the starry sky
                              Padding(
                                padding:
                                    const EdgeInsets.fromLTRB(8, 6, 14, 0),
                                child: Row(
                                  children: [
                                    IconButton(
                                      key: const Key('menu_button'),
                                      icon: Icon(
                                        Icons.menu,
                                        color: c.isDark
                                            ? Colors.white
                                            : p.textPrimary,
                                        size: 26,
                                      ),
                                      onPressed: () {
                                        c.playButtonFeedback();
                                        showSettingsSheet(
                                          context,
                                          c,
                                          onOpenModes: () => _openModes(p),
                                          onOpenLevels: () => _openLevels(p),
                                        );
                                      },
                                    ),
                                    const SizedBox(width: 2),
                                    // Direct 1-tap mode switcher badge (4=20 / 4=24 / ...)
                                    InkWell(
                                      key: const Key('modes_button'),
                                      onTap: () => _openModes(p),
                                      borderRadius: BorderRadius.circular(4),
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 5,
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              mode.title,
                                              textDirection: TextDirection.ltr,
                                              style: TextStyle(
                                                color: (c.isDark
                                                        ? Colors.white
                                                        : p.textPrimary)
                                                    .withValues(alpha: 0.92),
                                                fontSize: 15,
                                                fontWeight: FontWeight.w600,
                                                letterSpacing: 0.8,
                                              ),
                                            ),
                                            const SizedBox(width: 2),
                                            Icon(
                                              Icons.keyboard_arrow_down,
                                              size: 16,
                                              color: (c.isDark
                                                      ? Colors.white
                                                      : p.textPrimary)
                                                  .withValues(alpha: 0.72),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    const Spacer(),
                                    // Quick 1-tap ambient music mute/unmute icon
                                    IconButton(
                                      key: const Key('music_toggle_btn'),
                                      tooltip: s.musicAmbient,
                                      icon: Icon(
                                        c.musicEnabled
                                            ? Icons.music_note_rounded
                                            : Icons.music_off_rounded,
                                        color: (c.isDark
                                                ? Colors.white
                                                : p.textPrimary)
                                            .withValues(
                                                alpha:
                                                    c.musicEnabled ? 0.85 : 0.42),
                                        size: 20,
                                      ),
                                      onPressed: () =>
                                          c.setMusicEnabled(!c.musicEnabled),
                                      visualDensity: VisualDensity.compact,
                                    ),
                                    const SizedBox(width: 4),
                                    // Crisp bordered rectangular level counter [ 1 / 500 ]
                                    if (!c.isRandomPractice)
                                      InkWell(
                                        key:
                                            const Key('level_selector_trigger'),
                                        onTap: () => _openLevels(p),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 3.5,
                                          ),
                                          decoration: BoxDecoration(
                                            border: Border.all(
                                              color: (c.isDark
                                                      ? Colors.white
                                                      : p.textPrimary)
                                                  .withValues(alpha: 0.85),
                                              width: 1.4,
                                            ),
                                            borderRadius:
                                                BorderRadius.circular(2),
                                          ),
                                          child: Text(
                                            s.levelLabel(
                                              c.currentLevelNumber,
                                              mode.levelCount,
                                            ),
                                            textDirection: TextDirection.ltr,
                                            style: TextStyle(
                                              color: c.isDark
                                                  ? Colors.white
                                                  : p.textPrimary,
                                              fontSize: 12.5,
                                              fontWeight: FontWeight.w500,
                                              letterSpacing: 0.5,
                                            ),
                                          ),
                                        ),
                                      )
                                    else
                                      InkWell(
                                        onTap: c.exitRandomPractice,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 3.5,
                                          ),
                                          decoration: BoxDecoration(
                                            border: Border.all(
                                              color: (c.isDark
                                                      ? Colors.white
                                                      : p.textPrimary)
                                                  .withValues(alpha: 0.85),
                                              width: 1.4,
                                            ),
                                            borderRadius:
                                                BorderRadius.circular(2),
                                          ),
                                          child: Text(
                                            '∞ · ${c.randomSolvedCount}',
                                            textDirection: TextDirection.ltr,
                                            style: TextStyle(
                                              color: c.isDark
                                                  ? Colors.white
                                                  : p.textPrimary,
                                              fontSize: 12.5,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),

                              // Center giant "?" or evaluated result floating in the sky
                              Expanded(
                                child: GestureDetector(
                                  behavior: HitTestBehavior.translucent,
                                  onTap: c.isSolved ? c.nextLevel : null,
                                  child: Center(
                                    child: Padding(
                                      padding:
                                          const EdgeInsets.only(bottom: 34),
                                      child: Directionality(
                                        textDirection: TextDirection.ltr,
                                        child: _SkyResultReadout(
                                          controller: c,
                                          palette: p,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // ---- Lower Midnight Playfield (Action icons + Free Equation + Free Symbol Row) ----
                  Expanded(
                    flex: 54,
                    child: SafeArea(
                      top: false,
                      child: Column(
                        children: [
                          // (?) Help button left, Next Level CTA center (when solved), Reset button right
                          Padding(
                            padding: const EdgeInsets.fromLTRB(12, 0, 12, 0),
                            child: Row(
                              children: [
                                IconButton(
                                  key: const Key('hint_button'),
                                  tooltip: s.hint,
                                  icon: Icon(
                                    Icons.help_outline,
                                    color: p.textPrimary.withValues(alpha: 0.85),
                                    size: 25,
                                  ),
                                  onPressed: _toggleHelpOverlay,
                                ),
                                Expanded(
                                  child: Center(
                                    child: AnimatedSwitcher(
                                      duration:
                                          const Duration(milliseconds: 220),
                                      child: c.isSolved
                                          ? OutlinedButton.icon(
                                              key: const Key(
                                                  'next_level_button'),
                                              onPressed: c.nextLevel,
                                              icon: Icon(
                                                Icons.arrow_forward,
                                                size: 16,
                                                color: p.success,
                                              ),
                                              iconAlignment: IconAlignment.end,
                                              label: Text(
                                                c.isRandomPractice
                                                    ? s.newRandomPuzzle
                                                    : s.nextLevel,
                                                style: TextStyle(
                                                  color: p.success,
                                                  fontSize: 13.5,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                              style: OutlinedButton.styleFrom(
                                                backgroundColor: p.success
                                                    .withValues(alpha: 0.10),
                                                side: BorderSide(
                                                  color: p.success,
                                                  width: 1.3,
                                                ),
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(5),
                                                ),
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 18,
                                                  vertical: 9,
                                                ),
                                              ),
                                            )
                                          : const SizedBox.shrink(),
                                    ),
                                  ),
                                ),
                                IconButton(
                                  key: const Key('reset_button'),
                                  tooltip: s.resetLevel,
                                  icon: Icon(
                                    Icons.refresh,
                                    color: p.textPrimary.withValues(alpha: 0.85),
                                    size: 25,
                                  ),
                                  onPressed: c.resetOrderAndClear,
                                ),
                              ],
                            ),
                          ),

                          // ---- Free-Floating Interactive Equation Row ----
                          Expanded(
                            child: Center(
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 14),
                                child: AnimatedBuilder(
                                  animation: _shakeController,
                                  builder: (context, child) {
                                    final t = _shakeController.value;
                                    final dx = math.sin(t * math.pi * 4) *
                                        (1 - t) *
                                        8.0;
                                    return Transform.translate(
                                      offset: Offset(dx, 0),
                                      child: child,
                                    );
                                  },
                                  child: AnimatedScale(
                                    scale: c.isSolved ? 1.05 : 1.0,
                                    duration:
                                        const Duration(milliseconds: 220),
                                    curve: Curves.easeOutBack,
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Directionality(
                                        textDirection: TextDirection.ltr,
                                        child: _FreeEquationRow(
                                          controller: c,
                                          palette: p,
                                          isDraggingOp: isDraggingOp,
                                          showOpenParenTargets:
                                              isDraggingOpenParen,
                                          showCloseParenTargets:
                                              isDraggingCloseParen,
                                          onStartDrag: _startDrag,
                                          onEndDrag: _endDrag,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),

                          // Gentle subtle helper prompt when holding a bracket or on Level 1
                          SizedBox(
                            height: 28,
                            child: Center(
                              child: _buildSubtleHintLine(c, p),
                            ),
                          ),

                          // ---- Bottom Single-Row Free-Floating Symbols: (  +  −  ×  ÷  ) ----
                          // ZERO squares or boxes around symbols — freely draggable AND tappable!
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 4, 16, 26),
                            child: Directionality(
                              textDirection: TextDirection.ltr,
                              child: _FreeSymbolTrayRow(
                                controller: c,
                                def: def,
                                palette: p,
                                onStartDrag: _startDrag,
                                onEndDrag: _endDrag,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              // ---- 4=10-Style Help / Advance Overlay (matching reference screenshot 2!) ----
              if (_showHelpOverlay)
                _HelpOverlay(
                  controller: c,
                  palette: p,
                  onClose: _toggleHelpOverlay,
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSubtleHintLine(GameController c, AppPalette p) {
    final s = c.s;
    if (c.holdingPiece == HoldingPiece.openParen) {
      return Text(
        s.pickOpenParenTip,
        style: TextStyle(color: p.accent, fontSize: 12),
      );
    }
    if (c.holdingPiece == HoldingPiece.closeParen) {
      return Text(
        s.pickCloseParenTip,
        style: TextStyle(color: p.accent, fontSize: 12),
      );
    }
    if (c.hasUnbalancedParen && c.allSlotsFilled) {
      return Text(
        s.openParenIncomplete,
        style: TextStyle(color: p.warning, fontSize: 12),
      );
    }
    if (c.lastDivisionByZero) {
      return Text(
        s.divisionByZero,
        style: TextStyle(color: p.error, fontSize: 12.5),
      );
    }
    if (!c.isRandomPractice &&
        c.currentModeIndex == 0 &&
        c.currentLevelIndex == 0 &&
        !c.isSolved) {
      return Text(
        s.tapHintOnboarding,
        style: TextStyle(color: p.textMuted, fontSize: 11.5),
      );
    }
    return const SizedBox.shrink();
  }
}

/// 5 distinct serene minimalist skyline backgrounds that vary across levels & modes:
/// 0: Arctic Mountains, 1: Twilight Desert Dunes, 2: Moonlit Ocean,
/// 3: Aurora Pine Forest, 4: Misty Dusk Hills.
class _SkyScenePainter extends CustomPainter {
  final bool isDark;
  final int sceneIndex;

  const _SkyScenePainter({
    required this.isDark,
    required this.sceneIndex,
  });

  static const List<List<double>> _stars = [
    [0.14, 0.04, 1.2, 0.70],
    [0.17, 0.06, 0.9, 0.45],
    [0.10, 0.24, 1.1, 0.55],
    [0.24, 0.28, 0.8, 0.35],
    [0.34, 0.14, 1.0, 0.40],
    [0.46, 0.19, 1.2, 0.65],
    [0.52, 0.08, 0.9, 0.40],
    [0.64, 0.12, 1.1, 0.50],
    [0.72, 0.29, 0.9, 0.38],
    [0.77, 0.52, 1.0, 0.42],
    [0.83, 0.65, 1.3, 0.72],
    [0.88, 0.42, 0.9, 0.40],
    [0.92, 0.18, 1.0, 0.50],
    [0.23, 0.72, 1.0, 0.45],
    [0.68, 0.48, 0.85, 0.35],
    [0.39, 0.42, 0.8, 0.30],
    [0.59, 0.34, 1.0, 0.45],
    [0.06, 0.55, 0.9, 0.35],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final groundColor = isDark ? AppPalette.dark.bg : AppPalette.light.bg;
    final scene = sceneIndex % 5;

    // 1. Sky gradient per scene
    final List<Color> skyColors;
    if (isDark) {
      switch (scene) {
        case 1: // Twilight Desert Dunes (deep indigo -> plum -> warm dusk amber)
          skyColors = const [
            Color(0xFF100C22),
            Color(0xFF2D1E42),
            Color(0xFF6B3E5A),
            Color(0xFFB46B5C),
          ];
        case 2: // Moonlit Ocean (midnight marine -> calm teal)
          skyColors = const [
            Color(0xFF061124),
            Color(0xFF0D2847),
            Color(0xFF184B6E),
            Color(0xFF286C8C),
          ];
        case 3: // Aurora Pine Forest (deep pine night -> northern emerald glow)
          skyColors = const [
            Color(0xFF07171B),
            Color(0xFF0F3138),
            Color(0xFF1D5858),
            Color(0xFF2F7E6F),
          ];
        case 4: // Misty Dusk Hills (slate twilight -> soft lavender)
          skyColors = const [
            Color(0xFF121329),
            Color(0xFF262A52),
            Color(0xFF474C7D),
            Color(0xFF726E9C),
          ];
        default: // 0: Arctic Mountains (classic serene 4=10 sky)
          skyColors = const [
            Color(0xFF0A1B2A),
            Color(0xFF173D57),
            Color(0xFF2D6C90),
            Color(0xFF4284A6),
          ];
      }
    } else {
      switch (scene) {
        case 1:
          skyColors = const [
            Color(0xFFEBD9D0),
            Color(0xFFF3E4D7),
            Color(0xFFF7EFE6),
            Color(0xFFF6F5F0),
          ];
        case 2:
          skyColors = const [
            Color(0xFFC2DDF0),
            Color(0xFFD7E9F5),
            Color(0xFFEAF3F7),
            Color(0xFFF6F5F0),
          ];
        case 3:
          skyColors = const [
            Color(0xFFC9E3DE),
            Color(0xFFDDEEE9),
            Color(0xFFEDF5F1),
            Color(0xFFF6F5F0),
          ];
        case 4:
          skyColors = const [
            Color(0xFFD8D7EC),
            Color(0xFFE6E5F3),
            Color(0xFFF1F0F6),
            Color(0xFFF6F5F0),
          ];
        default:
          skyColors = const [
            Color(0xFFC5DCEE),
            Color(0xFFDCEAF5),
            Color(0xFFEDF3F7),
            Color(0xFFF6F5F0),
          ];
      }
    }

    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: skyColors,
          stops: const [0.0, 0.35, 0.72, 1.0],
        ).createShader(rect),
    );

    // 2. Subtle starry dots (dark mode)
    if (isDark) {
      for (final st in _stars) {
        canvas.drawCircle(
          Offset(size.width * st[0], size.height * st[1]),
          st[2],
          Paint()..color = Colors.white.withValues(alpha: st[3]),
        );
      }
    }

    // 3. Scene-specific celestial elements & foreground horizons
    switch (scene) {
      case 1:
        _paintDesertDunes(canvas, size, groundColor);
      case 2:
        _paintMoonlitOcean(canvas, size, groundColor);
      case 3:
        _paintAuroraForest(canvas, size, groundColor);
      case 4:
        _paintMistyHills(canvas, size, groundColor);
      default:
        _paintMountains(canvas, size, groundColor);
    }
  }

  void _paintMountains(Canvas canvas, Size size, Color groundColor) {
    final backRidge = Path()
      ..moveTo(0, size.height)
      ..lineTo(0, size.height * 0.86)
      ..lineTo(size.width * 0.21, size.height * 0.80)
      ..lineTo(size.width * 0.74, size.height * 0.79)
      ..lineTo(size.width * 0.84, size.height * 0.90)
      ..lineTo(size.width, size.height * 0.86)
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(
      backRidge,
      Paint()
        ..color = isDark ? const Color(0xFF203A52) : const Color(0xFFD3DFEA),
    );

    final frontPeaks = Path()
      ..moveTo(0, size.height)
      ..lineTo(0, size.height * 0.96)
      ..lineTo(size.width * 0.055, size.height * 0.82)
      ..lineTo(size.width * 0.125, size.height * 0.78)
      ..lineTo(size.width * 0.275, size.height * 0.955)
      ..lineTo(size.width * 0.39, size.height * 0.95)
      ..lineTo(size.width * 1.0, size.height * 0.75)
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(frontPeaks, Paint()..color = groundColor);
  }

  void _paintDesertDunes(Canvas canvas, Size size, Color groundColor) {
    // Subtle crescent moon in upper right sky
    final moonCenter = Offset(size.width * 0.78, size.height * 0.28);
    if (isDark) {
      canvas.drawCircle(
        moonCenter,
        14,
        Paint()..color = const Color(0xFFFDF0D5).withValues(alpha: 0.78),
      );
      canvas.drawCircle(
        moonCenter.translate(5.5, -3.0),
        12.5,
        Paint()..color = const Color(0xFF251A38),
      );
    }

    // Back dune curve
    final backDune = Path()
      ..moveTo(0, size.height)
      ..lineTo(0, size.height * 0.83)
      ..quadraticBezierTo(
        size.width * 0.32,
        size.height * 0.72,
        size.width * 0.62,
        size.height * 0.84,
      )
      ..quadraticBezierTo(
        size.width * 0.84,
        size.height * 0.91,
        size.width,
        size.height * 0.79,
      )
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(
      backDune,
      Paint()
        ..color = isDark ? const Color(0xFF3E263B) : const Color(0xFFE0CFC4),
    );

    // Front flowing dune sweeping cleanly into playfield
    final frontDune = Path()
      ..moveTo(0, size.height)
      ..lineTo(0, size.height * 0.90)
      ..quadraticBezierTo(
        size.width * 0.24,
        size.height * 0.98,
        size.width * 0.55,
        size.height * 0.86,
      )
      ..quadraticBezierTo(
        size.width * 0.80,
        size.height * 0.76,
        size.width,
        size.height * 0.86,
      )
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(frontDune, Paint()..color = groundColor);
  }

  void _paintMoonlitOcean(Canvas canvas, Size size, Color groundColor) {
    // Glowing full moon
    final moonPos = Offset(size.width * 0.76, size.height * 0.30);
    if (isDark) {
      canvas.drawCircle(
        moonPos,
        28,
        Paint()..color = const Color(0xFF9CD4F5).withValues(alpha: 0.14),
      );
      canvas.drawCircle(
        moonPos,
        15,
        Paint()..color = const Color(0xFFEBF6FF).withValues(alpha: 0.88),
      );
    }

    // Calm distant ocean horizon wave
    final wave1 = Path()
      ..moveTo(0, size.height)
      ..lineTo(0, size.height * 0.82)
      ..cubicTo(
        size.width * 0.25,
        size.height * 0.79,
        size.width * 0.45,
        size.height * 0.86,
        size.width * 0.72,
        size.height * 0.81,
      )
      ..quadraticBezierTo(
        size.width * 0.88,
        size.height * 0.78,
        size.width,
        size.height * 0.83,
      )
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(
      wave1,
      Paint()
        ..color = isDark ? const Color(0xFF123654) : const Color(0xFFC5DCEB),
    );

    // Subtle moonlight shimmer bars on water
    if (isDark) {
      final shimmerPaint = Paint()
        ..color = const Color(0xFFEBF6FF).withValues(alpha: 0.22)
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round;
      for (int i = 0; i < 3; i++) {
        final y = size.height * (0.835 + i * 0.025);
        final halfW = 16.0 - i * 4.0;
        canvas.drawLine(
          Offset(moonPos.dx - halfW, y),
          Offset(moonPos.dx + halfW, y),
          shimmerPaint,
        );
      }
    }

    // Foreground dark swell merging cleanly into playfield
    final wave2 = Path()
      ..moveTo(0, size.height)
      ..lineTo(0, size.height * 0.89)
      ..cubicTo(
        size.width * 0.30,
        size.height * 0.84,
        size.width * 0.60,
        size.height * 0.96,
        size.width,
        size.height * 0.87,
      )
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(wave2, Paint()..color = groundColor);
  }

  void _paintAuroraForest(Canvas canvas, Size size, Color groundColor) {
    // Soft translucent northern aurora veil
    if (isDark) {
      final aurora = Path()
        ..moveTo(0, size.height * 0.38)
        ..cubicTo(
          size.width * 0.28,
          size.height * 0.24,
          size.width * 0.62,
          size.height * 0.48,
          size.width,
          size.height * 0.28,
        )
        ..lineTo(size.width, size.height * 0.54)
        ..cubicTo(
          size.width * 0.62,
          size.height * 0.68,
          size.width * 0.28,
          size.height * 0.44,
          0,
          size.height * 0.56,
        )
        ..close();
      canvas.drawPath(
        aurora,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color(0xFF4ADE80).withValues(alpha: 0.0),
              const Color(0xFF4ADE80).withValues(alpha: 0.14),
              const Color(0xFF38BDF8).withValues(alpha: 0.06),
              const Color(0xFF38BDF8).withValues(alpha: 0.0),
            ],
          ).createShader(Offset.zero & size),
      );
    }

    // Distant forest ridge
    final backHill = Path()
      ..moveTo(0, size.height)
      ..lineTo(0, size.height * 0.84)
      ..quadraticBezierTo(
        size.width * 0.50,
        size.height * 0.76,
        size.width,
        size.height * 0.85,
      )
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(
      backHill,
      Paint()
        ..color = isDark ? const Color(0xFF133638) : const Color(0xFFC9DFD8),
    );

    // Foreground ground hill + minimalist pine tree silhouettes
    final frontHill = Path()
      ..moveTo(0, size.height)
      ..lineTo(0, size.height * 0.90)
      ..quadraticBezierTo(
        size.width * 0.35,
        size.height * 0.96,
        size.width * 0.70,
        size.height * 0.87,
      )
      ..quadraticBezierTo(
        size.width * 0.88,
        size.height * 0.83,
        size.width,
        size.height * 0.88,
      )
      ..lineTo(size.width, size.height)
      ..close();
    final fgPaint = Paint()..color = groundColor;
    canvas.drawPath(frontHill, fgPaint);

    // Minimalist geometric pine triangles on the left & right edges
    const pines = [
      [0.08, 0.91, 14.0, 34.0],
      [0.14, 0.93, 11.0, 26.0],
      [0.82, 0.86, 15.0, 38.0],
      [0.89, 0.86, 12.0, 30.0],
      [0.95, 0.88, 13.0, 32.0],
    ];
    for (final tr in pines) {
      final cx = size.width * tr[0];
      final baseY = size.height * tr[1];
      final hw = tr[2];
      final h = tr[3];
      final tree = Path()
        ..moveTo(cx, baseY - h)
        ..lineTo(cx - hw, baseY + 8)
        ..lineTo(cx + hw, baseY + 8)
        ..close();
      canvas.drawPath(tree, fgPaint);
    }
  }

  void _paintMistyHills(Canvas canvas, Size size, Color groundColor) {
    // Distant misty hill 1
    final hill1 = Path()
      ..moveTo(0, size.height)
      ..lineTo(0, size.height * 0.80)
      ..cubicTo(
        size.width * 0.25,
        size.height * 0.70,
        size.width * 0.55,
        size.height * 0.84,
        size.width,
        size.height * 0.75,
      )
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(
      hill1,
      Paint()
        ..color = isDark ? const Color(0xFF333663) : const Color(0xFFD9D8EC),
    );

    // Mid hill 2
    final hill2 = Path()
      ..moveTo(0, size.height)
      ..lineTo(0, size.height * 0.88)
      ..cubicTo(
        size.width * 0.32,
        size.height * 0.79,
        size.width * 0.68,
        size.height * 0.92,
        size.width,
        size.height * 0.82,
      )
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(
      hill2,
      Paint()
        ..color = isDark ? const Color(0xFF1F2242) : const Color(0xFFE7E6F2),
    );

    // Foreground smooth ridge merging into playfield
    final hill3 = Path()
      ..moveTo(0, size.height)
      ..lineTo(0, size.height * 0.93)
      ..quadraticBezierTo(
        size.width * 0.42,
        size.height * 0.86,
        size.width,
        size.height * 0.94,
      )
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(hill3, Paint()..color = groundColor);
  }

  @override
  bool shouldRepaint(covariant _SkyScenePainter oldDelegate) =>
      oldDelegate.isDark != isDark || oldDelegate.sceneIndex != sceneIndex;
}

class _SkyResultReadout extends StatelessWidget {
  final GameController controller;
  final AppPalette palette;

  const _SkyResultReadout({
    required this.controller,
    required this.palette,
  });

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final fg = c.isDark ? const Color(0xFFEAF2FA) : palette.textPrimary;

    if (c.isSolved) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${c.target}',
                style: TextStyle(
                  color: palette.success,
                  fontSize: 64,
                  fontWeight: FontWeight.w600,
                  height: 1.0,
                ),
              ),
              const SizedBox(width: 10),
              Icon(Icons.check_circle_outline, color: palette.success, size: 34),
            ],
          ),
        ],
      );
    }

    final hasWrong = c.allSlotsFilled && !c.hasUnbalancedParen && !c.isSolved;
    if (hasWrong && c.showLiveResult && c.lastResult != null) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            c.lastResult!.format(),
            style: TextStyle(
              color: fg.withValues(alpha: 0.92),
              fontSize: 56,
              fontWeight: FontWeight.w500,
              height: 1.0,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '≠ ${c.target}',
            style: TextStyle(
              color: palette.error.withValues(alpha: 0.95),
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      );
    }

    if (hasWrong) {
      return Text(
        '≠ ${c.target}',
        style: TextStyle(
          color: palette.error.withValues(alpha: 0.92),
          fontSize: 48,
          fontWeight: FontWeight.w500,
        ),
      );
    }

    // Default serene giant "?" in the starry sky (matching 4=10!)
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '?',
          style: TextStyle(
            color: fg.withValues(alpha: 0.88),
            fontSize: 62,
            fontWeight: FontWeight.w500,
            height: 1.0,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          '= ${c.target}',
          style: TextStyle(
            color: fg.withValues(alpha: 0.45),
            fontSize: 14,
            fontWeight: FontWeight.w500,
            letterSpacing: 1.0,
          ),
        ),
      ],
    );
  }
}

class _FreeEquationRow extends StatelessWidget {
  final GameController controller;
  final AppPalette palette;
  final bool isDraggingOp;
  final bool showOpenParenTargets;
  final bool showCloseParenTargets;
  final ValueChanged<_DragKind> onStartDrag;
  final VoidCallback onEndDrag;

  const _FreeEquationRow({
    required this.controller,
    required this.palette,
    required this.isDraggingOp,
    required this.showOpenParenTargets,
    required this.showCloseParenTargets,
    required this.onStartDrag,
    required this.onEndDrag,
  });

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final p = palette;
    final children = <Widget>[];

    for (int i = 0; i < 4; i++) {
      // Optional `(` slot BEFORE digit i (valid for i = 0, 1, 2)
      if (i <= 2) {
        final hasOpenHere = c.openParenIndex == i;
        final canAcceptOpen = c.canPlaceOpenParenAt(i);
        if (hasOpenHere || (showOpenParenTargets && canAcceptOpen)) {
          children.add(
            _ParenDropAnchor(
              isOpen: true,
              digitIndex: i,
              placed: hasOpenHere,
              canAccept: canAcceptOpen,
              isSolved: c.isSolved,
              palette: p,
              onPlace: () => c.placeOpenParen(i),
              onRemove: c.removeOpenParen,
              onStartDrag: () => onStartDrag(_DragKind.openParen),
              onEndDrag: onEndDrag,
            ),
          );
        }
      }

      // Free-floating draggable Digit i (ZERO box border!)
      children.add(
        _FreeDigitPiece(
          index: i,
          digit: c.digits[i],
          controller: c,
          palette: p,
          onStartDrag: () => onStartDrag(_DragKind.digit),
          onEndDrag: onEndDrag,
        ),
      );

      // Optional `)` slot AFTER digit i (valid for i = 1, 2, 3)
      if (i >= 1) {
        final hasCloseHere = c.closeParenIndex == i;
        final canAcceptClose = c.canPlaceCloseParenAt(i);
        if (hasCloseHere || (showCloseParenTargets && canAcceptClose)) {
          children.add(
            _ParenDropAnchor(
              isOpen: false,
              digitIndex: i,
              placed: hasCloseHere,
              canAccept: canAcceptClose,
              isSolved: c.isSolved,
              palette: p,
              onPlace: () => c.placeCloseParen(i),
              onRemove: c.removeCloseParen,
              onStartDrag: () => onStartDrag(_DragKind.closeParen),
              onEndDrag: onEndDrag,
            ),
          );
        }
      }

      // Operator Drop Zone between digit i and digit i+1 (0, 1, 2)
      if (i < 3) {
        children.add(
          _FreeOperatorSlot(
            slotIndex: i,
            op: c.ops[i],
            isDraggingOp: isDraggingOp,
            isSelected: c.selectedSlotIndex == i && !c.isSolved,
            isSolved: c.isSolved,
            palette: p,
            onTap: () => c.tapSlot(i),
            onDropFromTray: (op) => c.placeOperator(i, op),
            onMoveFromSlot: (from) => c.moveOperator(from, i),
            onDragOffRemove: () => c.clearSlot(i),
            onStartDrag: () => onStartDrag(_DragKind.placedOp),
            onEndDrag: onEndDrag,
          ),
        );
      }
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: children,
    );
  }
}

class _FreeDigitPiece extends StatelessWidget {
  final int index;
  final int digit;
  final GameController controller;
  final AppPalette palette;
  final VoidCallback onStartDrag;
  final VoidCallback onEndDrag;

  const _FreeDigitPiece({
    required this.index,
    required this.digit,
    required this.controller,
    required this.palette,
    required this.onStartDrag,
    required this.onEndDrag,
  });

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final p = palette;
    final isSelected = c.selectedDigitIndex == index;

    Widget buildDigit({bool hovered = false, bool feedback = false}) {
      return AnimatedContainer(
        duration: const Duration(milliseconds: 130),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        decoration: BoxDecoration(
          color: (hovered || isSelected) && !feedback
              ? p.accent.withValues(alpha: 0.16)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          '$digit',
          style: TextStyle(
            color: c.isSolved
                ? p.success
                : (hovered || isSelected || feedback)
                    ? p.accent
                    : p.textPrimary,
            fontSize: feedback ? 50 : 46,
            fontWeight: FontWeight.w500,
            height: 1.05,
          ),
        ),
      );
    }

    return DragTarget<_PieceDrag>(
      onWillAcceptWithDetails: (details) {
        if (c.isSolved) return false;
        if (details.data.kind == _DragKind.digit) {
          return details.data.index != index;
        }
        if (details.data.kind == _DragKind.openParen) {
          return c.canPlaceOpenParenAt(index);
        }
        if (details.data.kind == _DragKind.closeParen) {
          return c.canPlaceCloseParenAt(index);
        }
        return false;
      },
      onAcceptWithDetails: (details) {
        if (details.data.kind == _DragKind.digit) {
          c.swapDigits(details.data.index!, index);
        } else if (details.data.kind == _DragKind.openParen) {
          c.placeOpenParen(index);
        } else if (details.data.kind == _DragKind.closeParen) {
          c.placeCloseParen(index);
        }
      },
      builder: (context, candidates, rejected) {
        final hovered = candidates.isNotEmpty;
        final tappable = GestureDetector(
          key: Key('digit_tile_$index'),
          behavior: HitTestBehavior.opaque,
          onTap: () => c.tapDigit(index),
          child: buildDigit(hovered: hovered),
        );

        if (c.isSolved) return tappable;

        return Draggable<_PieceDrag>(
          data: _PieceDrag.digit(index),
          onDragStarted: onStartDrag,
          onDragEnd: (_) => onEndDrag(),
          feedback: Material(
            color: Colors.transparent,
            child: buildDigit(feedback: true),
          ),
          childWhenDragging: Opacity(opacity: 0.22, child: buildDigit()),
          child: tappable,
        );
      },
    );
  }
}

class _FreeOperatorSlot extends StatelessWidget {
  final int slotIndex;
  final MathOp? op;
  final bool isDraggingOp;
  final bool isSelected;
  final bool isSolved;
  final AppPalette palette;
  final VoidCallback onTap;
  final ValueChanged<MathOp> onDropFromTray;
  final ValueChanged<int> onMoveFromSlot;
  final VoidCallback onDragOffRemove;
  final VoidCallback onStartDrag;
  final VoidCallback onEndDrag;

  const _FreeOperatorSlot({
    required this.slotIndex,
    required this.op,
    required this.isDraggingOp,
    required this.isSelected,
    required this.isSolved,
    required this.palette,
    required this.onTap,
    required this.onDropFromTray,
    required this.onMoveFromSlot,
    required this.onDragOffRemove,
    required this.onStartDrag,
    required this.onEndDrag,
  });

  @override
  Widget build(BuildContext context) {
    final p = palette;

    return DragTarget<_PieceDrag>(
      onWillAcceptWithDetails: (details) =>
          !isSolved &&
          details.data.isOperator &&
          !(details.data.kind == _DragKind.placedOp &&
              details.data.index == slotIndex),
      onAcceptWithDetails: (details) {
        if (details.data.kind == _DragKind.placedOp) {
          onMoveFromSlot(details.data.index!);
        } else if (details.data.op != null) {
          onDropFromTray(details.data.op!);
        }
      },
      builder: (context, candidates, rejected) {
        final hovering = candidates.isNotEmpty;
        final filled = op != null;

        // Clean slate drop rectangle appears when dragging an operator (just like 4=10!)
        // When idle & placed, operator floats completely free with ZERO box around it!
        final showDropRect = !isSolved && (isDraggingOp || hovering || isSelected);

        final Color bgColor;
        if (hovering) {
          bgColor = p.accent.withValues(alpha: 0.30);
        } else if (isDraggingOp) {
          bgColor = p.isDarkSlateDrop;
        } else if (isSelected) {
          bgColor = p.accent.withValues(alpha: 0.16);
        } else {
          bgColor = Colors.transparent;
        }

        Widget slotVisual({bool draggingFeedback = false}) {
          return AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            margin: const EdgeInsets.symmetric(horizontal: 4),
            width: 42,
            height: 54,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: draggingFeedback ? Colors.transparent : bgColor,
              borderRadius: BorderRadius.circular(5),
              border: !draggingFeedback && hovering
                  ? Border.all(color: p.accent, width: 1.4)
                  : null,
            ),
            child: filled
                ? Text(
                    op!.symbol,
                    style: TextStyle(
                      color: isSolved
                          ? p.success
                          : draggingFeedback
                              ? p.accent
                              : p.textPrimary,
                      fontSize: draggingFeedback ? 38 : 34,
                      fontWeight: FontWeight.w600,
                      height: 1.0,
                    ),
                  )
                : (!showDropRect && !isSolved)
                    ? Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: p.textMuted.withValues(alpha: 0.35),
                        ),
                      )
                    : null,
          );
        }

        final tappable = GestureDetector(
          key: Key('op_slot_$slotIndex'),
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: slotVisual(),
        );

        if (!filled || isSolved) return tappable;

        // Placed operators are freely draggable to another slot OR off-board to remove!
        return Draggable<_PieceDrag>(
          data: _PieceDrag.placedOp(slotIndex, op!),
          onDragStarted: onStartDrag,
          onDraggableCanceled: (_, _) {
            onEndDrag();
            onDragOffRemove();
          },
          onDragCompleted: onEndDrag,
          feedback: Material(
            color: Colors.transparent,
            child: slotVisual(draggingFeedback: true),
          ),
          childWhenDragging: Opacity(opacity: 0.18, child: slotVisual()),
          child: tappable,
        );
      },
    );
  }
}

class _ParenDropAnchor extends StatelessWidget {
  final bool isOpen;
  final int digitIndex;
  final bool placed;
  final bool canAccept;
  final bool isSolved;
  final AppPalette palette;
  final VoidCallback onPlace;
  final VoidCallback onRemove;
  final VoidCallback onStartDrag;
  final VoidCallback onEndDrag;

  const _ParenDropAnchor({
    required this.isOpen,
    required this.digitIndex,
    required this.placed,
    required this.canAccept,
    required this.isSolved,
    required this.palette,
    required this.onPlace,
    required this.onRemove,
    required this.onStartDrag,
    required this.onEndDrag,
  });

  @override
  Widget build(BuildContext context) {
    final p = palette;
    final glyph = isOpen ? '(' : ')';
    final expectedKind = isOpen ? _DragKind.openParen : _DragKind.closeParen;

    return DragTarget<_PieceDrag>(
      onWillAcceptWithDetails: (details) =>
          !isSolved && canAccept && details.data.kind == expectedKind,
      onAcceptWithDetails: (_) => onPlace(),
      builder: (context, candidates, rejected) {
        final hovering = candidates.isNotEmpty;

        Widget buildVisual({bool feedback = false}) {
          if (placed && !feedback) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 1),
              child: Text(
                glyph,
                style: TextStyle(
                  color: isSolved ? p.success : p.textPrimary,
                  fontSize: 48,
                  fontWeight: FontWeight.w400,
                  height: 1.0,
                ),
              ),
            );
          }
          if (feedback) {
            return Text(
              glyph,
              style: TextStyle(
                color: p.accent,
                fontSize: 52,
                fontWeight: FontWeight.w500,
                height: 1.0,
              ),
            );
          }

          // Visible soft translucent drop zone while dragging or holding `(` / `)`
          return AnimatedContainer(
            duration: const Duration(milliseconds: 130),
            width: 28,
            height: 54,
            margin: const EdgeInsets.symmetric(horizontal: 2),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: hovering
                  ? p.accent.withValues(alpha: 0.30)
                  : p.isDarkSlateDrop,
              borderRadius: BorderRadius.circular(5),
              border: Border.all(
                color: hovering
                    ? p.accent
                    : p.accent.withValues(alpha: 0.45),
                width: hovering ? 1.5 : 1.0,
              ),
            ),
            child: Text(
              glyph,
              style: TextStyle(
                color: hovering
                    ? p.textPrimary
                    : p.accent.withValues(alpha: 0.85),
                fontSize: 28,
                fontWeight: FontWeight.w400,
              ),
            ),
          );
        }

        final widgetKey = Key(
          isOpen ? 'open_paren_anchor_$digitIndex' : 'close_paren_anchor_$digitIndex',
        );

        final interactive = GestureDetector(
          key: widgetKey,
          behavior: HitTestBehavior.opaque,
          onTap: isSolved
              ? null
              : (placed ? onRemove : (canAccept ? onPlace : null)),
          child: buildVisual(),
        );

        if (!placed || isSolved) return interactive;

        return Draggable<_PieceDrag>(
          data: isOpen
              ? const _PieceDrag.openParen()
              : const _PieceDrag.closeParen(),
          onDragStarted: onStartDrag,
          onDraggableCanceled: (_, _) {
            onEndDrag();
            onRemove();
          },
          onDragCompleted: onEndDrag,
          feedback: Material(
            color: Colors.transparent,
            child: buildVisual(feedback: true),
          ),
          childWhenDragging: Opacity(opacity: 0.18, child: buildVisual()),
          child: interactive,
        );
      },
    );
  }
}

/// Single clean horizontal row of free-floating symbols: (   +   −   ×   ÷   )
/// ZERO squares or card borders around them — freely draggable AND tappable!
class _FreeSymbolTrayRow extends StatelessWidget {
  final GameController controller;
  final LevelDef def;
  final AppPalette palette;
  final ValueChanged<_DragKind> onStartDrag;
  final VoidCallback onEndDrag;

  const _FreeSymbolTrayRow({
    required this.controller,
    required this.def,
    required this.palette,
    required this.onStartDrag,
    required this.onEndDrag,
  });

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final p = palette;
    final parenAllowed = def.isParenAllowed && !c.isSolved;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        // Free-floating '('
        _FreeTrayGlyph(
          key: const Key('tray_open_paren'),
          symbol: '(',
          fontSize: 40,
          enabled: parenAllowed,
          permanentlyDisabled: !def.isParenAllowed,
          highlighted: c.holdingPiece == HoldingPiece.openParen,
          dragData: const _PieceDrag.openParen(),
          palette: p,
          onTap: c.tapOpenParenTray,
          onStartDrag: () => onStartDrag(_DragKind.openParen),
          onEndDrag: onEndDrag,
        ),

        // Free-floating +, −, ×, ÷
        for (final op in MathOp.values)
          _FreeTrayGlyph(
            key: Key('tray_op_${op.name}'),
            symbol: op.symbol,
            fontSize: 34,
            enabled: def.isOpAllowed(op) && !c.isSolved,
            permanentlyDisabled: !def.isOpAllowed(op),
            highlighted: false,
            dragData: _PieceDrag.trayOp(op),
            palette: p,
            onTap: () => c.tapOperator(op),
            onStartDrag: () => onStartDrag(_DragKind.trayOp),
            onEndDrag: onEndDrag,
          ),

        // Free-floating ')'
        _FreeTrayGlyph(
          key: const Key('tray_close_paren'),
          symbol: ')',
          fontSize: 40,
          enabled: parenAllowed,
          permanentlyDisabled: !def.isParenAllowed,
          highlighted: c.holdingPiece == HoldingPiece.closeParen,
          dragData: const _PieceDrag.closeParen(),
          palette: p,
          onTap: c.tapCloseParenTray,
          onStartDrag: () => onStartDrag(_DragKind.closeParen),
          onEndDrag: onEndDrag,
        ),
      ],
    );
  }
}

class _FreeTrayGlyph extends StatelessWidget {
  final String symbol;
  final double fontSize;
  final bool enabled;
  final bool permanentlyDisabled;
  final bool highlighted;
  final _PieceDrag dragData;
  final AppPalette palette;
  final VoidCallback onTap;
  final VoidCallback onStartDrag;
  final VoidCallback onEndDrag;

  const _FreeTrayGlyph({
    super.key,
    required this.symbol,
    required this.fontSize,
    required this.enabled,
    required this.permanentlyDisabled,
    required this.highlighted,
    required this.dragData,
    required this.palette,
    required this.onTap,
    required this.onStartDrag,
    required this.onEndDrag,
  });

  @override
  Widget build(BuildContext context) {
    final p = palette;

    Widget buildGlyph({bool feedback = false}) {
      final Color color;
      if (permanentlyDisabled) {
        color = p.textPrimary.withValues(alpha: 0.16);
      } else if (highlighted || feedback) {
        color = p.accent;
      } else {
        color = p.textPrimary;
      }

      return Container(
        width: 50,
        height: 62,
        alignment: Alignment.center,
        child: Text(
          symbol,
          style: TextStyle(
            color: color,
            fontSize: feedback ? fontSize + 6 : fontSize,
            fontWeight: FontWeight.w500,
            height: 1.0,
          ),
        ),
      );
    }

    final tappable = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: enabled ? onTap : null,
      child: buildGlyph(),
    );

    if (!enabled) return tappable;

    return Draggable<_PieceDrag>(
      data: dragData,
      onDragStarted: onStartDrag,
      onDragEnd: (_) => onEndDrag(),
      feedback: Material(
        color: Colors.transparent,
        child: buildGlyph(feedback: true),
      ),
      childWhenDragging: Opacity(opacity: 0.25, child: buildGlyph()),
      child: tappable,
    );
  }
}

/// Sleek 4=10-style Help Overlay with a strict 1-solution-per-day limit.
class _HelpOverlay extends StatelessWidget {
  final GameController controller;
  final AppPalette palette;
  final VoidCallback onClose;

  const _HelpOverlay({
    required this.controller,
    required this.palette,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final p = palette;
    final s = c.s;
    final rawNums = c.originalDigits.join();
    final sortedNums = (List<int>.from(c.originalDigits)..sort()).join();
    final lastSol = c.lastSolutionForCurrentLevel;
    final sol = c.cachedSolution;

    final isRevealedHere = c.isSolutionRevealedForCurrent && sol != null;
    final isDailyLocked = c.hasUsedDailySolutionToday && !isRevealedHere;
    final untilTomorrow = c.timeUntilNextDailySolution;
    final totalMins = math.max(1, untilTomorrow.inMinutes);
    final hoursLeft = totalMins ~/ 60;
    final minsLeft = totalMins % 60;

    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      height: MediaQuery.of(context).size.height * 0.56,
      child: Material(
        color: p.bg,
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
            child: Column(
              children: [
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: IconButton(
                    key: const Key('help_close_btn'),
                    icon: Icon(Icons.close, color: p.textPrimary, size: 28),
                    onPressed: onClose,
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            c.isRandomPractice
                                ? '${c.currentMode.title} · ∞'
                                : s.levelShort(c.currentLevelNumber),
                            style: TextStyle(
                              color: p.textPrimary,
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            s.numbersLine(rawNums, sortedNums),
                            style: TextStyle(
                              color: p.textSecondary,
                              fontSize: 12.5,
                            ),
                          ),
                          if (lastSol != null) ...[
                            const SizedBox(height: 5),
                            Text(
                              s.lastSolutionLine(lastSol),
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: p.success.withValues(alpha: 0.9),
                                fontSize: 12.5,
                              ),
                            ),
                          ],
                          const SizedBox(height: 22),
                          Text(
                            s.solutionTitle,
                            style: TextStyle(
                              color: p.textPrimary,
                              fontSize: 15.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            s.solutionsSeenCount(c.totalHintsSeen),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: p.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 14),

                          // Strict 1-solution-per-day UI states
                          if (isRevealedHere) ...[
                            Directionality(
                              textDirection: TextDirection.ltr,
                              child: Text(
                                '${sol.format()} = ${c.target}',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: p.success,
                                  fontSize: 19,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.8,
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            if (!c.isSolved)
                              OutlinedButton(
                                key: const Key('help_apply_btn'),
                                onPressed: () {
                                  onClose();
                                  c.applyRevealedSolution();
                                },
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: p.success,
                                  side: BorderSide(
                                    color: p.success,
                                    width: 1.3,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 22,
                                    vertical: 10,
                                  ),
                                ),
                                child: Text(
                                  s.hintApplyBtn,
                                  style: const TextStyle(fontSize: 13.5),
                                ),
                              ),
                          ] else if (isDailyLocked) ...[
                            Text(
                              s.dailyLimitReachedTitle,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: p.warning,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              s.dailyLimitCountdown(hoursLeft, minsLeft),
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: p.textSecondary,
                                fontSize: 12,
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 16),
                            OutlinedButton.icon(
                              key: const Key('help_locked_btn'),
                              onPressed: null,
                              icon: Icon(
                                Icons.lock_outline,
                                size: 15,
                                color: p.textMuted.withValues(alpha: 0.7),
                              ),
                              label: Text(
                                s.dailyLimitTomorrowBtn,
                                style: TextStyle(
                                  color: p.textMuted.withValues(alpha: 0.8),
                                  fontSize: 13,
                                ),
                              ),
                              style: OutlinedButton.styleFrom(
                                disabledForegroundColor:
                                    p.textMuted.withValues(alpha: 0.7),
                                side: BorderSide(
                                  color: p.tileBorder.withValues(alpha: 0.65),
                                  width: 1.2,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(5),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 18,
                                  vertical: 10,
                                ),
                              ),
                            ),
                          ] else ...[
                            Text(
                              s.dailyLimitQuestion,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: p.textSecondary,
                                fontSize: 12.5,
                                height: 1.45,
                              ),
                            ),
                            const SizedBox(height: 16),
                            OutlinedButton(
                              key: const Key('help_reveal_btn'),
                              onPressed: c.revealDailySolution,
                              style: OutlinedButton.styleFrom(
                                foregroundColor: p.textPrimary,
                                side: BorderSide(
                                  color: p.textPrimary.withValues(alpha: 0.88),
                                  width: 1.3,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(5),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 22,
                                  vertical: 10,
                                ),
                              ),
                              child: Text(
                                s.hintRevealBtn,
                                style: const TextStyle(fontSize: 13.5),
                              ),
                            ),
                          ],

                          const SizedBox(height: 12),
                          // Subtle skip link so players are never permanently blocked
                          if (!c.isRandomPractice &&
                              c.currentLevelIndex <
                                  c.currentMode.levelCount - 1)
                            TextButton(
                              key: const Key('help_skip_btn'),
                              onPressed: () {
                                onClose();
                                c.nextLevel();
                              },
                              child: Text(
                                s.skipLevel,
                                style: TextStyle(
                                  color: p.textMuted,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

extension on AppPalette {
  Color get isDarkSlateDrop => brightness == Brightness.dark
      ? const Color(0xFF474E5A).withValues(alpha: 0.72)
      : const Color(0xFFD5D1C5).withValues(alpha: 0.75);
}
