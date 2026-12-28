import 'package:material_ui/material_ui.dart';

import '../l10n/strings.dart';
import '../state/backup_codec.dart';
import '../state/game_controller.dart';
import '../theme/app_theme.dart';

void showRulesDialog(
  BuildContext context,
  GameController controller,
  AppPalette palette,
) {
  final s = controller.s;
  final target = controller.target;

  showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: palette.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: palette.tileBorder, width: 1),
      ),
      title: Text(
        '${controller.currentMode.title} · ${s.howToPlay}',
        style: TextStyle(
          color: palette.textPrimary,
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
      ),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            _RuleLine(number: '1', text: s.ruleObjective(target), palette: palette),
            const SizedBox(height: 10),
            _RuleLine(number: '2', text: s.ruleOrder, palette: palette),
            const SizedBox(height: 10),
            _RuleLine(number: '3', text: s.ruleOps, palette: palette),
            const SizedBox(height: 10),
            _RuleLine(number: '4', text: s.ruleParens, palette: palette),
            const SizedBox(height: 10),
            _RuleLine(number: '5', text: s.ruleRestricted, palette: palette),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: palette.bg,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: palette.tileBorder),
              ),
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: Text(
                  'Ex:  5 + 5 + 5 + 5 = 20\n     (8 − 3) × 4 × 1 = 20',
                  style: TextStyle(
                    color: palette.accent,
                    fontSize: 12.5,
                    height: 1.6,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            controller.playButtonFeedback();
            Navigator.of(ctx).pop();
          },
          child: Text(
            s.close,
            style: TextStyle(color: palette.textPrimary),
          ),
        ),
      ],
    ),
  );
}

class _RuleLine extends StatelessWidget {
  final String number;
  final String text;
  final AppPalette palette;

  const _RuleLine({
    required this.number,
    required this.text,
    required this.palette,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 20,
          height: 20,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: palette.tileBorder),
          ),
          child: Text(
            number,
            style: TextStyle(
              color: palette.accent,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              color: palette.textSecondary,
              fontSize: 12.5,
              height: 1.45,
            ),
          ),
        ),
      ],
    );
  }
}

void showBackupSheet(
  BuildContext context,
  GameController controller,
) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _BackupModalBody(controller: controller),
  );
}

class _BackupModalBody extends StatefulWidget {
  final GameController controller;
  const _BackupModalBody({required this.controller});

  @override
  State<_BackupModalBody> createState() => _BackupModalBodyState();
}

class _BackupModalBodyState extends State<_BackupModalBody> {
  bool _merge = true;
  String? _statusMessage;
  bool _statusIsError = false;

  void _setStatus(String msg, {bool isError = false}) {
    setState(() {
      _statusMessage = msg;
      _statusIsError = isError;
    });
  }

  String _defaultBackupFilename() {
    final now = DateTime.now();
    final stamp =
        '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}';
    return '4-equals-20_$stamp${BackupCodec.fileExtension}';
  }

  Future<void> _saveFile() async {
    widget.controller.playButtonFeedback();
    final bytes = widget.controller.exportBackupBytes();
    final ok = await widget.controller.backupChannel.saveBackupFile(
      _defaultBackupFilename(),
      bytes,
    );
    if (ok) {
      _setStatus(widget.controller.s.backupSavedFileMsg);
    }
  }

  Future<void> _shareFile() async {
    widget.controller.playButtonFeedback();
    final bytes = widget.controller.exportBackupBytes();
    final ok = await widget.controller.backupChannel.shareBackupFile(
      _defaultBackupFilename(),
      bytes,
      title: '4=20 Backup',
    );
    if (ok) {
      _setStatus(widget.controller.s.backupSharedFileMsg);
    }
  }

  Future<void> _openFile() async {
    widget.controller.playButtonFeedback();
    final bytes = await widget.controller.backupChannel.openBackupFile();
    if (bytes == null || bytes.isEmpty) return;
    final res = await widget.controller.importBackupBytes(
      bytes,
      merge: _merge,
    );
    if (res == null) {
      _setStatus(widget.controller.s.backupInvalidMsg, isError: true);
    } else {
      _setStatus(
        widget.controller.s.backupRestoredMsg(
          widget.controller.totalCompletedAllModes,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final c = widget.controller;
        final p = c.isDark ? AppPalette.dark : AppPalette.light;
        final s = c.s;

        return Container(
          decoration: BoxDecoration(
            color: p.surface,
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(16)),
            border: Border(top: BorderSide(color: p.tileBorder, width: 1)),
          ),
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 36,
                      height: 4,
                      decoration: BoxDecoration(
                        color: p.tileBorder,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Icon(
                        Icons.verified_user_outlined,
                        color: p.accent,
                        size: 21,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          s.backupTitle,
                          style: TextStyle(
                            color: p.textPrimary,
                            fontSize: 16.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.close, color: p.textSecondary, size: 20),
                        onPressed: () {
                          c.playButtonFeedback();
                          Navigator.of(context).pop();
                        },
                      ),
                    ],
                  ),
                  Text(
                    s.backupSubtitle,
                    style: TextStyle(
                      color: p.textSecondary,
                      fontSize: 12,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: p.bg,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: p.tileBorder),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.backupProgressSummary(
                            c.totalCompletedAllModes,
                            c.totalLevelsAllModes,
                          ),
                          style: TextStyle(
                            color: p.accent,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(top: 1.5),
                              child: Icon(
                                Icons.lock_outline,
                                size: 13.5,
                                color: p.textMuted,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                s.backupSecurityBadge,
                                style: TextStyle(
                                  color: p.textMuted,
                                  fontSize: 11,
                                  height: 1.35,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  if (_statusMessage != null) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: (_statusIsError ? p.error : p.success)
                            .withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: (_statusIsError ? p.error : p.success)
                              .withValues(alpha: 0.55),
                        ),
                      ),
                      child: Text(
                        _statusMessage!,
                        style: TextStyle(
                          color: _statusIsError ? p.error : p.success,
                          fontSize: 12,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],

                  const SizedBox(height: 18),
                  Text(
                    s.backupExportHeading,
                    style: TextStyle(
                      color: p.textPrimary,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          key: const Key('backup_save_file_btn'),
                          onPressed: _saveFile,
                          icon: Icon(Icons.save_alt,
                              size: 16, color: p.accent),
                          label: Text(
                            s.backupSaveFile,
                            style: TextStyle(
                              color: p.accent,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(
                              color: p.accent.withValues(alpha: 0.78),
                              width: 1.2,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 12,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          key: const Key('backup_share_file_btn'),
                          onPressed: _shareFile,
                          icon: Icon(Icons.share_outlined,
                              size: 16, color: p.textPrimary),
                          label: Text(
                            s.backupShareFile,
                            style: TextStyle(
                              color: p.textPrimary,
                              fontSize: 12.5,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: p.tileBorder),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 12,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 18),
                  Divider(
                    color: p.tileBorder.withValues(alpha: 0.5),
                    height: 1,
                  ),
                  const SizedBox(height: 14),

                  Text(
                    s.backupImportHeading,
                    style: TextStyle(
                      color: p.textPrimary,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          s.backupMergeToggle,
                          style: TextStyle(
                            color: p.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      Switch(
                        key: const Key('backup_merge_switch'),
                        value: _merge,
                        onChanged: (v) {
                          c.playButtonFeedback();
                          setState(() => _merge = v);
                        },
                        activeThumbColor: p.bg,
                        activeTrackColor: p.accent,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  OutlinedButton.icon(
                    key: const Key('backup_open_file_btn'),
                    onPressed: _openFile,
                    icon: Icon(Icons.folder_open_outlined,
                        size: 17, color: p.success),
                    label: Text(
                      s.backupOpenFile,
                      style: TextStyle(
                        color: p.success,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: p.success, width: 1.3),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),

                  const SizedBox(height: 16),
                  Text(
                    s.backupAutoNote,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: p.textMuted,
                      fontSize: 11,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

void showSettingsSheet(
  BuildContext context,
  GameController controller, {
  VoidCallback? onOpenModes,
  VoidCallback? onOpenLevels,
}) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) {
      return AnimatedBuilder(
        animation: controller,
        builder: (context, _) {
          final p = controller.isDark ? AppPalette.dark : AppPalette.light;
          final s = controller.s;

          return Container(
            decoration: BoxDecoration(
              color: p.surface,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(16)),
              border: Border(top: BorderSide(color: p.tileBorder, width: 1)),
            ),
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            child: SafeArea(
              top: false,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 36,
                        height: 4,
                        decoration: BoxDecoration(
                          color: p.tileBorder,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Text(
                          '${controller.currentMode.title} · ${s.settings}',
                          style: TextStyle(
                            color: p.textPrimary,
                            fontSize: 16.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          icon:
                              Icon(Icons.close, color: p.textSecondary, size: 20),
                          onPressed: () => Navigator.of(ctx).pop(),
                        ),
                      ],
                    ),

                    // Quick navigation row for Modes & Levels
                    if (onOpenModes != null || onOpenLevels != null) ...[
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          if (onOpenModes != null)
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () {
                                  Navigator.of(ctx).pop();
                                  onOpenModes();
                                },
                                icon: Icon(Icons.apps, size: 16, color: p.accent),
                                label: Text(
                                  s.extraModesTitle,
                                  style: TextStyle(
                                    color: p.textPrimary,
                                    fontSize: 12.5,
                                  ),
                                ),
                                style: OutlinedButton.styleFrom(
                                  side: BorderSide(color: p.tileBorder),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 10),
                                ),
                              ),
                            ),
                          if (onOpenModes != null && onOpenLevels != null)
                            const SizedBox(width: 10),
                          if (onOpenLevels != null)
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () {
                                  Navigator.of(ctx).pop();
                                  onOpenLevels();
                                },
                                icon: Icon(Icons.grid_view,
                                    size: 16, color: p.accent),
                                label: Text(
                                  s.selectLevel,
                                  style: TextStyle(
                                    color: p.textPrimary,
                                    fontSize: 12.5,
                                  ),
                                ),
                                style: OutlinedButton.styleFrom(
                                  side: BorderSide(color: p.tileBorder),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 10),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                    ],

                    // Prominent Cross-device Backup & Transfer button
                    OutlinedButton.icon(
                      key: const Key('open_backup_btn'),
                      onPressed: () {
                        controller.playButtonFeedback();
                        Navigator.of(ctx).pop();
                        showBackupSheet(context, controller);
                      },
                      icon: Icon(
                        Icons.cloud_sync_outlined,
                        size: 17,
                        color: p.success,
                      ),
                      label: Text(
                        '${s.backupTitle} (${controller.totalCompletedAllModes}/${controller.totalLevelsAllModes})',
                        style: TextStyle(
                          color: p.textPrimary,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(
                          color: p.success.withValues(alpha: 0.6),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                      ),
                    ),

                    const SizedBox(height: 12),
                    Divider(
                      color: p.tileBorder.withValues(alpha: 0.5),
                      height: 1,
                    ),
                    const SizedBox(height: 6),

                    // Calm ambient music toggle
                    _SettingSwitchRow(
                      key: const Key('switch_music'),
                      title: s.musicAmbient,
                      subtitle: s.musicAmbientDesc,
                      value: controller.musicEnabled,
                      palette: p,
                      onChanged: controller.setMusicEnabled,
                    ),

                    // Piece & victory SFX toggle
                    _SettingSwitchRow(
                      key: const Key('switch_sfx'),
                      title: s.soundEffects,
                      subtitle: s.soundEffectsDesc,
                      value: controller.sfxEnabled,
                      palette: p,
                      onChanged: controller.setSfxEnabled,
                    ),

                    // Soft haptics toggle
                    _SettingSwitchRow(
                      title: s.haptics,
                      value: controller.hapticsEnabled,
                      palette: p,
                      onChanged: controller.setHapticsEnabled,
                    ),

                    // Live result toggle
                    _SettingSwitchRow(
                      title: s.showLiveValue,
                      subtitle: s.showLiveValueDesc,
                      value: controller.showLiveResult,
                      palette: p,
                      onChanged: controller.setShowLiveResult,
                    ),

                    // Dark / Light theme toggle
                    _SettingSwitchRow(
                      title: controller.isDark ? s.themeDark : s.themeLight,
                      value: controller.isDark,
                      palette: p,
                      onChanged: controller.setDark,
                    ),

                    const SizedBox(height: 8),

                    // Varied background landscape selector
                    Text(
                      s.backgroundStyle,
                      style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 13.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 7,
                      runSpacing: 7,
                      children: List.generate(s.sceneNames.length, (idx) {
                        final selected = controller.sceneStyle == idx;
                        return GestureDetector(
                          key: Key('scene_chip_$idx'),
                          onTap: () => controller.setSceneStyle(idx),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 11,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: selected
                                  ? p.accent.withValues(alpha: 0.18)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(5),
                              border: Border.all(
                                color: selected ? p.accent : p.tileBorder,
                              ),
                            ),
                            child: Text(
                              s.sceneNames[idx],
                              style: TextStyle(
                                color:
                                    selected ? p.accent : p.textSecondary,
                                fontSize: 11.5,
                                fontWeight: selected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            ),
                          ),
                        );
                      }),
                    ),

                    const SizedBox(height: 14),

                    // Language selector (8 languages)
                    Text(
                      s.language,
                      style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 13.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 7,
                      runSpacing: 7,
                      children: [
                        for (final l in AppLang.values)
                          _LangChip(
                            key: Key('lang_chip_${l.code}'),
                            label: l.nativeName,
                            selected: controller.lang == l,
                            palette: p,
                            onTap: () => controller.setLanguage(l),
                          ),
                      ],
                    ),

                    const SizedBox(height: 16),
                    Divider(
                      color: p.tileBorder.withValues(alpha: 0.6),
                      height: 1,
                    ),
                    const SizedBox(height: 14),

                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              controller.playButtonFeedback();
                              Navigator.of(ctx).pop();
                              showRulesDialog(context, controller, p);
                            },
                            style: OutlinedButton.styleFrom(
                              foregroundColor: p.textPrimary,
                              side: BorderSide(color: p.tileBorder),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(6),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 11),
                            ),
                            child: Text(
                              s.howToPlay,
                              style: const TextStyle(fontSize: 12.5),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              controller.playButtonFeedback();
                              showDialog<void>(
                                context: ctx,
                                builder: (dCtx) => AlertDialog(
                                  backgroundColor: p.surface,
                                  title: Text(
                                    s.resetConfirmTitle,
                                    style: TextStyle(
                                      color: p.textPrimary,
                                      fontSize: 15,
                                    ),
                                  ),
                                  content: Text(
                                    s.resetConfirmBody(
                                      controller.currentMode.title,
                                    ),
                                    style: TextStyle(
                                      color: p.textSecondary,
                                      fontSize: 13,
                                    ),
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () {
                                        controller.playButtonFeedback();
                                        Navigator.of(dCtx).pop();
                                      },
                                      child: Text(
                                        s.cancel,
                                        style:
                                            TextStyle(color: p.textSecondary),
                                      ),
                                    ),
                                    TextButton(
                                      onPressed: () {
                                        controller.resetCurrentModeProgress();
                                        Navigator.of(dCtx).pop();
                                        Navigator.of(ctx).pop();
                                      },
                                      child: Text(
                                        s.reset,
                                        style: TextStyle(color: p.error),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                            style: OutlinedButton.styleFrom(
                              foregroundColor: p.error,
                              side: BorderSide(
                                color: p.error.withValues(alpha: 0.5),
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(6),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 11),
                            ),
                            child: Text(
                              s.resetModeProgress,
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    },
  );
}

class _SettingSwitchRow extends StatelessWidget {
  final String title;
  final String? subtitle;
  final bool value;
  final AppPalette palette;
  final ValueChanged<bool> onChanged;

  const _SettingSwitchRow({
    super.key,
    required this.title,
    this.subtitle,
    required this.value,
    required this.palette,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: palette.textPrimary,
                    fontSize: 13.5,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: TextStyle(
                      color: palette.textMuted,
                      fontSize: 11,
                    ),
                  ),
                ],
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: palette.bg,
            activeTrackColor: palette.accent,
          ),
        ],
      ),
    );
  }
}

class _LangChip extends StatelessWidget {
  final String label;
  final bool selected;
  final AppPalette palette;
  final VoidCallback onTap;

  const _LangChip({
    super.key,
    required this.label,
    required this.selected,
    required this.palette,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? palette.textPrimary : Colors.transparent,
          borderRadius: BorderRadius.circular(5),
          border: Border.all(
            color: selected ? palette.textPrimary : palette.tileBorder,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? palette.bg : palette.textSecondary,
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
