import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/icons.dart';
import 'core/screenshot_mode.dart';
import 'data/providers.dart';
import 'data/repository.dart';
import 'services/analytics.dart';
import 'services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  registerIconLicences();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
  ));

  final repo = await Repository.open();
  final data = kScreenshotMode ? buildScreenshotData() : await repo.load();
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
