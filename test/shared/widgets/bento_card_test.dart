import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:vgreen_mobile/core/theme/app_theme.dart';
import 'package:vgreen_mobile/shared/widgets/bento_card.dart';

void main() {
  Widget buildTestApp(Widget child) {
    return MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(body: Center(child: child)),
    );
  }

  testWidgets('renders child, optional header, and footer slots', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(
        const BentoCard(
          header: Text('Header'),
          footer: Text('Footer'),
          child: Text('Body'),
        ),
      ),
    );

    expect(find.text('Header'), findsOneWidget);
    expect(find.text('Body'), findsOneWidget);
    expect(find.text('Footer'), findsOneWidget);
  });

  testWidgets('triggers onTap when provided', (tester) async {
    var tapped = false;

    await tester.pumpWidget(
      buildTestApp(
        BentoCard(onTap: () => tapped = true, child: const Text('Tap me')),
      ),
    );

    await tester.tap(find.text('Tap me'));
    await tester.pumpAndSettle();

    expect(tapped, isTrue);
  });
}
