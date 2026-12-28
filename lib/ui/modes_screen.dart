import 'package:material_ui/material_ui.dart';

import '../data/levels_data.dart';
import '../state/game_controller.dart';
import '../theme/app_theme.dart';

class ModesScreen extends StatelessWidget {
  final GameController controller;
  final AppPalette palette;

  const ModesScreen({
    super.key,
    required this.controller,
    required this.palette,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final s = controller.s;
        return Scaffold(
          backgroundColor: palette.bg,
          body: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top bar with crisp back arrow
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 8, 16, 4),
                  child: Row(
                    children: [
                      IconButton(
                        icon: Icon(
                          Icons.arrow_back,
                          color: palette.textPrimary,
                          size: 24,
                        ),
                        onPressed: () {
                          controller.playButtonFeedback();
                          Navigator.of(context).pop();
                        },
                      ),
                      const SizedBox(width: 4),
                      Text(
                        s.extraModesTitle,
                        style: TextStyle(
                          color: palette.textPrimary,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),

                // Scrollable mode cards matching the 4=10 dark minimalist aesthetic
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                    children: [
                      Text(
                        s.modesScreenHeader,
                        style: TextStyle(
                          color: palette.textSecondary,
                          fontSize: 12.5,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 18),

                      // All 6 game modes: 4=20 (main) + 4=24, 4=12, 4=100, 4=18, 4=4
                      for (int i = 0; i < kAllGameModes.length; i++) ...[
                        _ModeCard(
                          mode: kAllGameModes[i],
                          isActive: !controller.isRandomPractice &&
                              controller.currentModeIndex == i,
                          completed:
                              controller.completedCountFor(kAllGameModes[i].id),
                          palette: palette,
                          difficultyLabel: s.difficulty,
                          playedLabel: s.played(
                            controller.completedCountFor(kAllGameModes[i].id),
                            kAllGameModes[i].levelCount,
                          ),
                          mainBadge: kAllGameModes[i].isMain
                              ? s.mainModeBadge
                              : null,
                          onTap: () {
                            controller.selectMode(i);
                            Navigator.of(context).pop();
                          },
                        ),
                        const SizedBox(height: 14),
                      ],

                      const SizedBox(height: 6),
                      Text(
                        s.modesFooter,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: palette.textMuted,
                          fontSize: 11.5,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 22),

                      // Outlined minimalist button for Endless Random Practice (matching screenshot button style)
                      Center(
                        child: OutlinedButton(
                          onPressed: () {
                            controller.startRandomPractice();
                            Navigator.of(context).pop();
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: palette.textPrimary,
                            side: BorderSide(
                              color: palette.textPrimary.withValues(alpha: 0.78),
                              width: 1.3,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(5),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 22,
                              vertical: 12,
                            ),
                          ),
                          child: Text(
                            '${s.randomModeTitle} (${controller.currentMode.title})',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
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
        );
      },
    );
  }
}

class _ModeCard extends StatelessWidget {
  final GameModeSpec mode;
  final bool isActive;
  final int completed;
  final AppPalette palette;
  final String difficultyLabel;
  final String playedLabel;
  final String? mainBadge;
  final VoidCallback onTap;

  const _ModeCard({
    required this.mode,
    required this.isActive,
    required this.completed,
    required this.palette,
    required this.difficultyLabel,
    required this.playedLabel,
    required this.mainBadge,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final progress =
        mode.levelCount == 0 ? 0.0 : (completed / mode.levelCount).clamp(0.0, 1.0);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(5),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(5),
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                palette.cardGradStart,
                palette.cardGradEnd,
              ],
            ),
            border: Border.all(
              color: isActive
                  ? palette.textPrimary.withValues(alpha: 0.85)
                  : palette.tileBorder.withValues(alpha: 0.45),
              width: isActive ? 1.4 : 0.8,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          mode.title,
                          textDirection: TextDirection.ltr,
                          style: TextStyle(
                            color: palette.textPrimary,
                            fontSize: 22,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 1.0,
                          ),
                        ),
                        const SizedBox(width: 10),
                        if (mainBadge != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(3),
                              border: Border.all(
                                color: palette.accent.withValues(alpha: 0.7),
                                width: 1,
                              ),
                            ),
                            child: Text(
                              mainBadge!,
                              style: TextStyle(
                                color: palette.accent,
                                fontSize: 9.5,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ),
                        const Spacer(),
                        if (completed == mode.levelCount)
                          Icon(
                            Icons.check_circle_outline,
                            size: 18,
                            color: palette.success,
                          )
                        else if (isActive)
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: palette.accent,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Text(
                          difficultyLabel,
                          style: TextStyle(
                            color: palette.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: List.generate(4, (idx) {
                            final filled = idx < mode.difficultyStars;
                            return Padding(
                              padding: const EdgeInsets.only(right: 2),
                              child: Icon(
                                filled ? Icons.star : Icons.star_border,
                                size: 13.5,
                                color: filled
                                    ? palette.textPrimary
                                    : palette.textSecondary,
                              ),
                            );
                          }),
                        ),
                        const SizedBox(width: 14),
                        Text(
                          playedLabel,
                          style: TextStyle(
                            color: palette.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Subtle completion hairline at bottom of card
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(4),
                ),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 2.5,
                  backgroundColor: Colors.transparent,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    progress >= 1.0 ? palette.success : palette.accent,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
