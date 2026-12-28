import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'state/game_controller.dart';
import 'theme/app_theme.dart';
import 'ui/game_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final controller = GameController();
  await controller.init();
  runApp(FourEqualsTwentyApp(controller: controller));
}

class FourEqualsTwentyApp extends StatelessWidget {
  final GameController controller;

  const FourEqualsTwentyApp({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final palette = controller.isDark ? AppPalette.dark : AppPalette.light;
        SystemChrome.setSystemUIOverlayStyle(
          SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness:
                controller.isDark ? Brightness.light : Brightness.dark,
            systemNavigationBarColor: palette.bg,
            systemNavigationBarIconBrightness:
                controller.isDark ? Brightness.light : Brightness.dark,
          ),
        );

        return MaterialApp(
          title: '4=20',
          debugShowCheckedModeBanner: false,
          theme: buildAppTheme(palette),
          builder: (context, child) {
            return Directionality(
              textDirection: controller.lang.isRtl
                  ? TextDirection.rtl
                  : TextDirection.ltr,
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: GameScreen(controller: controller),
        );
      },
    );
  }
}
