import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:halal_reminders/app/providers.dart';
import 'package:halal_reminders/app/router.dart';
import 'package:halal_reminders/core/services/prayer_time_api_service.dart';
import 'package:halal_reminders/data/local/app_database.dart';
import 'package:halal_reminders/theme/noor_theme_barrel.dart';

void main() {
  testWidgets('router redirects Splash -> Onboarding -> 4-tab Shell', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        prayerTimeApiServiceProvider.overrideWithValue(
          PrayerTimeApiService(database: db, gpsLookup: () async => null),
        ),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: Consumer(
          builder: (context, ref, _) {
            final router = ref.watch(goRouterProvider);
            return MaterialApp.router(
              theme: NoorTheme.light,
              routerConfig: router,
            );
          },
        ),
      ),
    );

    // Initially on Splash.
    await tester.pump();
    expect(find.text('HALAL REMINDERS'), findsOneWidget);

    // Wait for non-blocking Splash timer to advance to Onboarding.
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    expect(find.text('Track prayers gently'), findsOneWidget);

    // Completing onboarding redirects to Home inside the 5-tab shell.
    container.read(onboardingCompletedProvider.notifier).state = true;
    await tester.pumpAndSettle();
    expect(find.text('FORGOTTEN SUNNAH'), findsOneWidget);

    // Switch tabs via the floating pill bar.
    await tester.tap(find.text('Sunnah'));
    await tester.pumpAndSettle();
    expect(find.text('Prophetic Habits'), findsOneWidget);

    await tester.tap(find.text('Reports'));
    await tester.pumpAndSettle();
    expect(find.text('Your reports'), findsOneWidget);

    await tester.tap(find.text('Cards'));
    await tester.pumpAndSettle();
    expect(find.text('Small steps. Lasting inspiration.'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Your profile'), findsOneWidget);
  });
}
