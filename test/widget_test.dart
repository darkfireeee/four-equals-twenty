import 'dart:convert';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:four_equals_twenty/data/levels_data.dart';
import 'package:four_equals_twenty/engine/math_engine.dart';
import 'package:four_equals_twenty/l10n/strings.dart';
import 'package:four_equals_twenty/main.dart';
import 'package:four_equals_twenty/state/backup_codec.dart';
import 'package:four_equals_twenty/state/game_controller.dart';
import 'package:four_equals_twenty/ui/modes_screen.dart';

Future<void> _loadRealFonts() async {
  final loader = FontLoader('JetBrainsMono');
  for (final file in [
    'assets/fonts/JetBrainsMono-Regular.ttf',
    'assets/fonts/JetBrainsMono-Medium.ttf',
    'assets/fonts/JetBrainsMono-Bold.ttf',
  ]) {
    final bytes = File(file).readAsBytesSync();
    loader.addFont(Future.value(ByteData.sublistView(bytes)));
  }
  await loader.load();

  final matIconsFile = File(
    '/opt/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  );
  if (matIconsFile.existsSync()) {
    final iconLoader = FontLoader('MaterialIcons');
    iconLoader.addFont(
      Future.value(ByteData.sublistView(matIconsFile.readAsBytesSync())),
    );
    await iconLoader.load();
  }
}

void main() {
  group('MathEngine, Daily Limit, Localization & Encrypted .420sav Vault', () {
    test('handles exact rational arithmetic and fractions cleanly', () {
      final res = MathEvaluator.evaluate(
        [4, 1, 4, 5],
        [MathOp.div, MathOp.sub, MathOp.div],
        const ParenSpan(1, 3),
      );
      expect(res, isNotNull);
      expect(res!.equalsInt(20), isTrue);

      final res24 = MathEvaluator.evaluate(
        [8, 3, 8, 3],
        [MathOp.div, MathOp.sub, MathOp.div],
        const ParenSpan(1, 3),
      );
      expect(res24, isNotNull);
      expect(res24!.equalsInt(24), isTrue);
    });

    test('enforces standard PEMDAS order of operations & div-by-zero', () {
      final res = MathEvaluator.evaluate(
        [2, 3, 4, 6],
        [MathOp.add, MathOp.mul, MathOp.add],
        null,
      );
      expect(res!.equalsInt(20), isTrue);

      final resDivZero = MathEvaluator.evaluate(
        [5, 5, 0, 2],
        [MathOp.add, MathOp.div, MathOp.mul],
        null,
      );
      expect(resDivZero, isNull);
    });

    test('validates all 6 modes specs and level counts', () {
      expect(kAllGameModes.length, 6);
      expect(kAllGameModes[0].levelCount, 500);
      expect(kAllGameModes[1].levelCount, 400);
      expect(kAllGameModes[2].levelCount, 100);
      expect(kAllGameModes[3].levelCount, 75);
      expect(kAllGameModes[4].levelCount, 400);
      expect(kAllGameModes[5].levelCount, 44);
    });

    test('supports all 8 languages with complete strings and Arabic RTL', () {
      expect(AppLang.values.length, 8);
      expect(AppLang.fromCode('fr_FR'), AppLang.fr);
      expect(AppLang.fromCode('es-MX'), AppLang.es);
      expect(AppLang.fromCode('de'), AppLang.de);
      expect(AppLang.fromCode('pt_BR'), AppLang.pt);
      expect(AppLang.fromCode('it'), AppLang.it);
      expect(AppLang.fromCode('ja_JP'), AppLang.ja);
      expect(AppLang.fromCode('ar-SA'), AppLang.ar);
      expect(AppLang.fromCode('unknown'), AppLang.en);

      for (final lang in AppLang.values) {
        final s = AppStrings(lang);
        expect(lang.nativeName.isNotEmpty, isTrue);
        expect(s.modesScreenHeader.isNotEmpty, isTrue);
        expect(s.dailyLimitQuestion.isNotEmpty, isTrue);
        expect(s.dailyLimitReachedTitle.isNotEmpty, isTrue);
        expect(s.dailyLimitCountdown(5, 30).isNotEmpty, isTrue);
        expect(s.dailyLimitTomorrowBtn.isNotEmpty, isTrue);
        expect(s.backupTitle.isNotEmpty, isTrue);
        expect(s.backupSecurityBadge.isNotEmpty, isTrue);
        expect(s.backupSaveFile.isNotEmpty, isTrue);
        expect(s.backupShareFile.isNotEmpty, isTrue);
        expect(s.backupOpenFile.isNotEmpty, isTrue);
        expect(s.sceneNames.length, 6);
        expect(lang.isRtl, lang == AppLang.ar);
      }
    });

    test('enforces strict 1-solution-per-day quota and resets next day',
        () async {
      SharedPreferences.setMockInitialValues({});
      var fakeNow = DateTime(2026, 12, 28, 10, 0);
      final controller = GameController(clock: () => fakeNow);
      await controller.init();

      expect(controller.hasUsedDailySolutionToday, isFalse);
      expect(controller.canRevealDailySolutionNow, isTrue);

      // First reveal on Day 1 succeeds
      expect(controller.revealDailySolution(), isTrue);
      expect(controller.hasUsedDailySolutionToday, isTrue);
      expect(controller.isSolutionRevealedForCurrent, isTrue);
      expect(controller.totalHintsSeen, 1);

      // Re-opening same level on Day 1 still shows its revealed solution without double counting
      expect(controller.revealDailySolution(), isTrue);
      expect(controller.totalHintsSeen, 1);

      controller.applyRevealedSolution();
      expect(controller.isSolved, isTrue);

      // Moving to Level 2 on the SAME day is strictly locked!
      controller.selectLevel(1);
      expect(controller.hasUsedDailySolutionToday, isTrue);
      expect(controller.isSolutionRevealedForCurrent, isFalse);
      expect(controller.canRevealDailySolutionNow, isFalse);
      expect(controller.revealDailySolution(), isFalse);
      controller.applyRevealedSolution();
      expect(controller.isSolved, isFalse);

      // Advancing clock to next calendar day restores the daily quota
      fakeNow = DateTime(2026, 12, 29, 0, 5);
      controller.setClock(() => fakeNow);
      expect(controller.hasUsedDailySolutionToday, isFalse);
      expect(controller.canRevealDailySolutionNow, isTrue);
      expect(controller.revealDailySolution(), isTrue);
      expect(controller.totalHintsSeen, 2);
      controller.applyRevealedSolution();
      expect(controller.isSolved, isTrue);
    });

    test(
        'Encrypted .420sav vault round-trips, resists tampering, rejects text/JSON, and blocks daily-limit save-scumming',
        () async {
      SharedPreferences.setMockInitialValues({});
      var fakeNow = DateTime(2026, 12, 28, 14, 0);
      final phoneA = GameController(clock: () => fakeNow);
      await phoneA.init();
      phoneA.setLanguage(AppLang.ja);
      phoneA.setSceneStyle(3);

      // Snapshot BEFORE using Day 1 daily solution (to test anti-save-scum later)
      final preHintBackup = phoneA.exportBackupBytes();

      // Solve Level 1 in 4=20 using Day 1 daily solution
      expect(phoneA.revealDailySolution(), isTrue);
      phoneA.applyRevealedSolution();
      expect(phoneA.completedCountFor('m20'), 1);

      // Anti-save-scum: re-importing an earlier backup on the same day MUST NOT reset today's daily limit!
      final scumImport =
          await phoneA.importBackupBytes(preHintBackup, merge: false);
      expect(scumImport, isNotNull);
      expect(phoneA.hasUsedDailySolutionToday, isTrue);

      // Advance to Day 2, solve Level 1 in 4=20 manually (Wait: Day 2 lets us solve Level 1 in 4=4)
      fakeNow = DateTime(2026, 12, 29, 9, 0);
      phoneA.setClock(() => fakeNow);
      phoneA.selectMode(5); // 4=4
      expect(phoneA.revealDailySolution(), isTrue);
      phoneA.applyRevealedSolution();
      expect(phoneA.completedCountFor('m4'), 1);

      // Two consecutive exports must produce distinct ciphertexts (fresh random salt + nonce)
      final bytes1 = phoneA.exportBackupBytes();
      final bytes2 = phoneA.exportBackupBytes();
      expect(bytes1.length, greaterThan(70));
      expect(bytes1, isNot(equals(bytes2)));

      // Raw binary must start with non-ASCII magic 0x89 '4' 0x14 'V' and contain zero readable JSON
      expect(bytes1.sublist(0, 4), equals([0x89, 0x34, 0x14, 0x56]));
      final latin1View = latin1.decode(bytes1);
      expect(latin1View.contains('m20'), isFalse);
      expect(latin1View.contains('4E20'), isFalse);
      expect(latin1View.contains('prefs'), isFalse);

      // Flipping ANY single bit anywhere (header, salt, nonce, ciphertext, MAC) MUST fail authentication
      for (final idx in [0, 4, 6, 22, 40, bytes1.length - 1, bytes1.length - 16]) {
        final tampered = Uint8List.fromList(bytes1);
        tampered[idx] ^= 0x01;
        expect(BackupCodec.decodeBytes(tampered), isNull);
      }

      // Truncated bytes and plain text / JSON / XML / legacy 4E20 text MUST be rejected
      expect(BackupCodec.decodeBytes(bytes1.sublist(0, bytes1.length - 1)), isNull);
      expect(BackupCodec.decodeBytes(Uint8List.fromList(utf8.encode('4E20:eJzLSM3JyQcAAscBQA=='))), isNull);
      expect(BackupCodec.decodeBytes(Uint8List.fromList(utf8.encode('{"v":1,"done":{}}'))), isNull);
      expect(BackupCodec.decodeBytes(Uint8List.fromList(utf8.encode('<save><level>500</level></save>'))), isNull);

      // Fresh Phone B on Day 2 restores cleanly from binary bytes
      SharedPreferences.setMockInitialValues({});
      final phoneB = GameController(clock: () => fakeNow);
      await phoneB.init();
      expect(phoneB.totalCompletedAllModes, 0);

      final imported = await phoneB.importBackupBytes(bytes1, merge: true);
      expect(imported, isNotNull);
      expect(imported!.lang, AppLang.ja);
      expect(phoneB.completedCountFor('m4'), 1);
      expect(phoneB.sceneStyle, 3);
      expect(phoneB.hasUsedDailySolutionToday, isTrue);
    });
  });

  group('UI v1.2 Free Pieces, 8 Languages, Daily Limit & File-Only Backup', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    testWidgets(
        'full gameplay, independent parens, 1/day help overlay, 8 languages, RTL & file-only .420sav sheet',
        (tester) async {
      await _loadRealFonts();
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 2.75;
      addTearDown(tester.view.reset);

      final fixedNow = DateTime(2026, 12, 28, 10, 30);
      final controller = GameController(clock: () => fixedNow);
      await controller.init();
      controller.setLanguage(AppLang.en);

      await tester.pumpWidget(FourEqualsTwentyApp(controller: controller));
      await tester.pumpAndSettle();

      expect(find.text('?'), findsOneWidget);
      expect(find.text('1 / 500'), findsOneWidget);

      // Level 56 (all operators + parentheses unlocked) -> Twilight Desert Dunes scene
      controller.selectLevel(55);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('tray_op_mul')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('tray_open_paren')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('open_paren_anchor_1')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('tray_close_paren')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('close_paren_anchor_3')));
      await tester.pumpAndSettle();
      expect(controller.paren, const ParenSpan(1, 3));

      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/01_game_dunes.png'),
      );

      // Open 4=10-style Help Overlay via (?) -> verify strict 1-per-day confirmation
      await tester.tap(find.byKey(const Key('hint_button')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('help_reveal_btn')), findsOneWidget);
      expect(find.byKey(const Key('help_locked_btn')), findsNothing);
      expect(find.textContaining('one per day'), findsOneWidget);

      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/02_help_overlay.png'),
      );

      // Reveal & apply today's 1/day solution via Help Overlay
      await tester.tap(find.byKey(const Key('help_reveal_btn')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('help_apply_btn')), findsOneWidget);
      await tester.tap(find.byKey(const Key('help_apply_btn')));
      await tester.pumpAndSettle();
      expect(controller.isSolved, isTrue);

      // Aurora Forest scene for Victory screenshot
      controller.setSceneStyle(4);
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/03_game_solved_aurora.png'),
      );

      // Move to Level 57 on the SAME day -> Help Overlay must lock daily solution!
      controller.selectLevel(56);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('hint_button')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('help_locked_btn')), findsOneWidget);
      expect(find.byKey(const Key('help_reveal_btn')), findsNothing);
      await tester.tap(find.byKey(const Key('help_close_btn')));
      await tester.pumpAndSettle();

      // Moonlit Ocean scene
      controller.setSceneStyle(3);
      controller.selectLevel(10);
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/04_game_ocean.png'),
      );

      // Open Settings sheet -> verify all 8 language chips & Arabic RTL layout safety
      await tester.tap(find.byKey(const Key('menu_button')));
      await tester.pumpAndSettle();
      for (final l in AppLang.values) {
        expect(find.byKey(Key('lang_chip_${l.code}')), findsOneWidget);
      }
      await tester.ensureVisible(find.byKey(const Key('lang_chip_ar')));
      await tester.tap(find.byKey(const Key('lang_chip_ar')));
      await tester.pumpAndSettle();
      expect(controller.lang, AppLang.ar);

      // Switch back to EN and open File-Only Encrypted Backup & Transfer modal
      await tester.ensureVisible(find.byKey(const Key('lang_chip_en')));
      await tester.tap(find.byKey(const Key('lang_chip_en')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('open_backup_btn')));
      await tester.tap(find.byKey(const Key('open_backup_btn')));
      await tester.pumpAndSettle();

      // Verify strictly file-only controls (NO text box, NO copy/paste text code)
      expect(find.byKey(const Key('backup_save_file_btn')), findsOneWidget);
      expect(find.byKey(const Key('backup_share_file_btn')), findsOneWidget);
      expect(find.byKey(const Key('backup_open_file_btn')), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
      expect(find.byKey(const Key('backup_copy_btn')), findsNothing);

      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/05_backup_sheet.png'),
      );
      Navigator.of(tester.element(find.byKey(const Key('backup_save_file_btn'))))
          .pop();
      await tester.pumpAndSettle();

      // Modes screen (4≠20)
      await tester.tap(find.byKey(const Key('modes_button')));
      await tester.pumpAndSettle();
      expect(find.byType(ModesScreen), findsOneWidget);
      await expectLater(
        find.byType(ModesScreen),
        matchesGoldenFile('goldens/06_modes_screen.png'),
      );
    });
  });
}
