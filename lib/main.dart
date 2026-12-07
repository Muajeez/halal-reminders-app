/// Halal Reminders application entry point wired with Riverpod, GoRouter, and NoorTheme.
library;

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/providers.dart';
import 'app/router.dart';
import 'core/services/notification_service.dart';
import 'theme/noor_theme_barrel.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp();
  } catch (e) {
    debugPrint('Firebase initialization skipped (offline/unconfigured): $e');
  }
  runApp(const ProviderScope(child: HalalRemindersApp()));
}

class HalalRemindersApp extends ConsumerWidget {
  const HalalRemindersApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(goRouterProvider);
    ref.read(notificationServiceProvider).setOnNotificationTap((payload) {
      final dayKey = NotificationService.parseQuickDayKeyFromPayload(payload);
      if (dayKey != null) {
        router.go('${AppRoutes.quickDay}?day=$dayKey');
        return;
      }
      final sunnahId = NotificationService.parseSunnahIdFromPayload(payload);
      if (sunnahId != null) {
        router.go('${AppRoutes.journey}?habit=$sunnahId');
      }
    });
    return MaterialApp.router(
      title: 'Halal Reminders',
      theme: NoorTheme.light,
      routerConfig: router,
      debugShowCheckedModeBanner: false,
    );
  }
}
