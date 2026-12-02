import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:vgreen_mobile/features/splash/presentation/pages/splash_page.dart';

void main() {
  testWidgets('SplashPage renders brand content and navigates after duration', (
    WidgetTester tester,
  ) async {
    const nextPageKey = Key('next-page');

    await tester.pumpWidget(
      MaterialApp(
        home: SplashPage(
          duration: const Duration(milliseconds: 500),
          nextPageBuilder: (_) =>
              const Scaffold(key: nextPageKey, body: Text('Home')),
        ),
      ),
    );

    expect(find.byIcon(Icons.ev_station_rounded), findsOneWidget);
    expect(find.text('vgreen'), findsOneWidget);
    expect(find.text('EV Charging Survey'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(find.text('Menyiapkan aplikasi...'), findsOneWidget);
    expect(find.byKey(nextPageKey), findsNothing);

    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    expect(find.byKey(nextPageKey), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
  });
}
