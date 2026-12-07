import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:halal_reminders/theme/noor_theme_barrel.dart';

void main() {
  test('NoorTheme exposes expected Noor DS color, typography, and spacing tokens', () {
    final theme = NoorTheme.light;

    expect(theme.scaffoldBackgroundColor, NoorColors.surfaceCanvas);
    expect(theme.colorScheme.primary, NoorColors.accentPrimary);
    expect(theme.colorScheme.secondary, NoorColors.statusSuccess);
    expect(theme.colorScheme.error, NoorColors.statusError);
    expect(theme.colorScheme.surface, NoorColors.surfaceCard);
    expect(theme.colorScheme.onSurface, NoorColors.textPrimary);

    expect(NoorTypography.fontFamily, 'Sora');
    expect(theme.textTheme.headlineMedium?.fontFamily, NoorTypography.fontFamily);
    expect(
      theme.textTheme.headlineMedium?.fontSize,
      NoorTypography.headingHero.fontSize,
    );
    expect(
      theme.textTheme.headlineMedium?.fontWeight,
      NoorTypography.headingHero.fontWeight,
    );
    expect(
      theme.textTheme.bodyLarge?.fontSize,
      NoorTypography.bodyStory.fontSize,
    );

    expect(NoorSpacing.s4, 4.0);
    expect(NoorSpacing.s24, 24.0);
    expect(NoorRadii.r15, 15.0);
    expect(NoorRadii.r22, 22.0);
    expect(NoorRadii.r999, 999.0);
  });

  testWidgets('NoorTheme.light builds cleanly inside MaterialApp', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: NoorTheme.light,
        home: Builder(
          builder: (context) {
            final theme = Theme.of(context);
            return Scaffold(
              body: Padding(
                padding: NoorSpacing.cardPadding,
                child: Card(
                  child: Text(
                    'Noor DS Smoke Test',
                    style: theme.textTheme.headlineMedium,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );

    expect(find.text('Noor DS Smoke Test'), findsOneWidget);
    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
    expect(scaffold.backgroundColor, isNull); // Uses ThemeData.scaffoldBackgroundColor
  });
}
