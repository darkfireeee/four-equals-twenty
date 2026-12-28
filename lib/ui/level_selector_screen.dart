import 'package:material_ui/material_ui.dart';

import '../engine/math_engine.dart';
import '../state/game_controller.dart';
import '../theme/app_theme.dart';

class LevelSelectorScreen extends StatefulWidget {
  final GameController controller;
  final AppPalette palette;

  const LevelSelectorScreen({
    super.key,
    required this.controller,
    required this.palette,
  });

  @override
  State<LevelSelectorScreen> createState() => _LevelSelectorScreenState();
}

class _LevelSelectorScreenState extends State<LevelSelectorScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final row = widget.controller.currentLevelIndex ~/ 5;
      final offset = (row * 68.0 - 140.0).clamp(0.0, double.infinity);
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(
          offset.clamp(0.0, _scrollController.position.maxScrollExtent),
        );
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final p = widget.palette;
    final s = c.s;
    final mode = c.currentMode;
    final completed = c.completedLevelsFor(mode.id);

    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 16, 8),
              child: Row(
                children: [
                  IconButton(
                    icon: Icon(Icons.arrow_back, color: p.textPrimary),
                    onPressed: () {
                      c.playButtonFeedback();
                      Navigator.of(context).pop();
                    },
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${mode.title}  ·  ${s.selectLevel}',
                    style: TextStyle(
                      color: p.textPrimary,
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${completed.length}/${mode.levelCount}',
                    textDirection: TextDirection.ltr,
                    style: TextStyle(
                      color: p.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            LinearProgressIndicator(
              value: mode.levelCount == 0
                  ? 0
                  : completed.length / mode.levelCount,
              minHeight: 2,
              backgroundColor: p.surfaceElevated,
              valueColor: AlwaysStoppedAnimation<Color>(p.accent),
            ),
            Expanded(
              child: GridView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.all(16),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 5,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 1.05,
                ),
                itemCount: mode.levelCount,
                itemBuilder: (context, index) {
                  final isDone = completed.contains(index);
                  final isCurrent =
                      !c.isRandomPractice && c.currentLevelIndex == index;
                  final def = LevelDef.unpack(mode.packedLevels[index]);
                  final hasRestriction = def.allowedMask != kAllSymbolsMask;

                  return Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(6),
                      onTap: () {
                        c.selectLevel(index);
                        Navigator.of(context).pop();
                      },
                      child: Ink(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(6),
                          color: isDone
                              ? p.success.withValues(alpha: 0.13)
                              : isCurrent
                                  ? p.tileSelectedBg
                                  : p.tileBg,
                          border: Border.all(
                            color: isCurrent
                                ? p.textPrimary
                                : isDone
                                    ? p.success.withValues(alpha: 0.5)
                                    : p.tileBorder,
                            width: isCurrent ? 1.6 : 1.0,
                          ),
                        ),
                        child: Stack(
                          children: [
                            Center(
                              child: Text(
                                '${index + 1}',
                                style: TextStyle(
                                  color: isDone
                                      ? p.success
                                      : isCurrent
                                          ? p.textPrimary
                                          : p.textSecondary,
                                  fontSize: 15,
                                  fontWeight: isCurrent || isDone
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                ),
                              ),
                            ),
                            if (hasRestriction && !isDone)
                              Positioned(
                                right: 5,
                                top: 5,
                                child: Container(
                                  width: 5,
                                  height: 5,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: p.warning.withValues(alpha: 0.7),
                                  ),
                                ),
                              ),
                            if (isDone)
                              Positioned(
                                right: 4,
                                top: 4,
                                child: Icon(
                                  Icons.check,
                                  size: 11,
                                  color: p.success,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
