import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:four_equals_twenty/data/levels_data.dart';
import 'package:four_equals_twenty/engine/math_engine.dart';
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
  group('MathEngine & BackupCodec', () {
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

    test('BackupCodec encodes, compresses, and restores all 6 modes cleanly',
        () async {
      SharedPreferences.setMockInitialValues({});
      final phoneA = GameController();
      await phoneA.init();

      // Solve Level 1 in 4=20 and Level 1 in 4=4 on Phone A
      phoneA.applySolution();
      expect(phoneA.completedCountFor('m20'), 1);
      phoneA.selectMode(5); // 4=4
      phoneA.applySolution();
      expect(phoneA.completedCountFor('m4'), 1);

      final code = phoneA.exportBackupCode();
      expect(code.startsWith('4E20:'), isTrue);

      // Fresh Phone B with empty preferences
      SharedPreferences.setMockInitialValues({});
      final phoneB = GameController();
      await phoneB.init();
      expect(phoneB.totalCompletedAllModes, 0);

      // Simulate WhatsApp wrapping with spaces/newlines & surrounding text
      final messyPaste = 'Ma sauvegarde:\n  ${code.substring(0, 20)}\n${code.substring(20)}  ';
      final imported = await phoneB.importBackupCode(messyPaste, merge: true);
      expect(imported, isNotNull);
      expect(phoneB.completedCountFor('m20'), 1);
      expect(phoneB.completedCountFor('m4'), 1);
      expect(phoneB.totalCompletedAllModes, 2);

      // Invalid code safely returns null
      expect(BackupCodec.decode('not-a-valid-backup'), isNull);
    });
  });

  group('UI v1.1 Free Pieces, Varied Landscapes, Help Overlay & Backup Sheet',
      () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    testWidgets('full gameplay, independent parens, varied scenes, help & backup UI',
        (tester) async {
      await _loadRealFonts();
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 2.75;
      addTearDown(tester.view.reset);

      final controller = GameController();
      await controller.init();

      await tester.pumpWidget(FourEqualsTwentyApp(controller: controller));
      await tester.pumpAndSettle();

      expect(find.text('?'), findsOneWidget);
      expect(find.text('1 / 500'), findsOneWidget);

      // Level 56 (all operators + parentheses unlocked) -> automatically uses Desert Dunes scene (55~/5=11, 11%5=1!)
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

      // Screenshot 1: Twilight Desert Dunes + free borderless pieces & independent ( )!
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/01_game_dunes.png'),
      );

      // Open 4=10-style Help Overlay via (?)
      await tester.tap(find.byKey(const Key('hint_button')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('help_reveal_btn')), findsOneWidget);
      expect(find.byKey(const Key('help_step_btn')), findsOneWidget);

      // Screenshot 2: Help Overlay leaving free equation visible below
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/02_help_overlay.png'),
      );

      // Reveal & apply solution via Help Overlay
      await tester.tap(find.byKey(const Key('help_reveal_btn')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('help_apply_btn')));
      await tester.pumpAndSettle();
      expect(controller.isSolved, isTrue);

      // Switch to Aurora Forest scene (style = 4) for Victory screenshot
      controller.setSceneStyle(4);
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/03_game_solved_aurora.png'),
      );

      // Switch to Moonlit Ocean scene (style = 3) and reset to showcase Ocean horizon
      controller.setSceneStyle(3);
      controller.selectLevel(10);
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/04_game_ocean.png'),
      );

      // Open Menu -> Backup & Transfer modal
      await tester.tap(find.byKey(const Key('menu_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('open_backup_btn')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('backup_copy_btn')), findsOneWidget);
      expect(find.byKey(const Key('backup_save_file_btn')), findsOneWidget);
      expect(find.byKey(const Key('backup_open_file_btn')), findsOneWidget);

      // Screenshot 5: Cross-device Backup & Transfer modal
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/05_backup_sheet.png'),
      );
      Navigator.of(tester.element(find.byKey(const Key('backup_copy_btn')))).pop();
      await tester.pumpAndSettle();

      // Open Modes screen
      await tester.tap(find.byKey(const Key('modes_button')));
      await tester.pumpAndSettle();
      expect(find.byType(ModesScreen), findsOneWidget);
    });
  });
}
