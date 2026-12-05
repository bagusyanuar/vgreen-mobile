import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:vgreen_mobile/main.dart';

void main() {
  testWidgets(
    'VGreenApp flows from SplashPage to OnboardingPage then LoginPage',
    (WidgetTester tester) async {
      await tester.pumpWidget(const ProviderScope(child: VGreenApp()));

      expect(find.text('vgreen'), findsOneWidget);
      expect(find.text('EV Charging Survey'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 2200));
      await tester.pumpAndSettle();

      expect(find.text('Pemetaan Lokasi EV'), findsOneWidget);
      expect(find.text('Lewati'), findsOneWidget);

      await tester.tap(find.text('Lewati'));
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Masuk untuk mulai memetakan dan memantau stasiun charging EV.',
        ),
        findsOneWidget,
      );
      expect(find.text('Ingat saya'), findsOneWidget);
      expect(find.text('Daftar'), findsOneWidget);
    },
  );
}
