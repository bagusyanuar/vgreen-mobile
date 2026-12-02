import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:vgreen_mobile/features/onboarding/presentation/pages/onboarding_page.dart';

void main() {
  testWidgets(
    'OnboardingPage advances through all slides and navigates to next page',
    (WidgetTester tester) async {
      const loginKey = Key('login-page');

      await tester.pumpWidget(
        MaterialApp(
          home: OnboardingPage(
            nextPageBuilder: (_) =>
                const Scaffold(key: loginKey, body: Text('Login')),
          ),
        ),
      );

      expect(find.text('Pemetaan Lokasi EV'), findsOneWidget);
      expect(find.text('Lewati'), findsOneWidget);
      expect(find.text('Lanjut'), findsOneWidget);

      await tester.tap(find.text('Lanjut'));
      await tester.pumpAndSettle();
      expect(find.text('Monitoring Siklus Penuh'), findsOneWidget);

      await tester.tap(find.text('Lanjut'));
      await tester.pumpAndSettle();
      expect(find.text('Siap Kerja di Lapangan'), findsOneWidget);
      expect(find.text('Lewati'), findsNothing);
      expect(find.text('Masuk'), findsOneWidget);

      await tester.tap(find.text('Masuk'));
      await tester.pumpAndSettle();
      expect(find.byKey(loginKey), findsOneWidget);
    },
  );

  testWidgets('OnboardingPage Skip button navigates directly to next page', (
    WidgetTester tester,
  ) async {
    const loginKey = Key('login-page');

    await tester.pumpWidget(
      MaterialApp(
        home: OnboardingPage(
          nextPageBuilder: (_) =>
              const Scaffold(key: loginKey, body: Text('Login')),
        ),
      ),
    );

    await tester.tap(find.text('Lewati'));
    await tester.pumpAndSettle();

    expect(find.byKey(loginKey), findsOneWidget);
  });
}
