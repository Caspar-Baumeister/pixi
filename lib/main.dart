import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/icons.dart';
import 'core/screenshot_mode.dart';
import 'core/theme.dart';
import 'data/providers.dart';
import 'data/repository.dart';
import 'services/analytics.dart';
import 'services/notification_service.dart';
import 'services/plan_links.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // before the app, so a pixi:// link never reaches the Navigator as a route
  PlanLinks.instance.attach();
  registerIconLicences();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  final repo = await Repository.open();
  final data = kScreenshotMode ? buildScreenshotData() : await repo.load();
  PixiColors.dark = pixiDark(data.settings.look, WidgetsBinding.instance.platformDispatcher.platformBrightness);
  SystemChrome.setSystemUIOverlayStyle(pixiOverlay());
  if (!kScreenshotMode) await NotificationService.instance.init();
  if (!kScreenshotMode) await Analytics.instance.init();

  runApp(
    ProviderScope(
      overrides: [
        repositoryProvider.overrideWithValue(repo),
        initialDataProvider.overrideWithValue(data),
      ],
      child: const PixiApp(),
    ),
  );
}
