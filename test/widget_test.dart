import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:vgreen_mobile/main.dart';

void main() {
  testWidgets('VGreenApp renders bootstrap page inside ProviderScope', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: VGreenApp()));

    expect(find.text('vgreen_mobile'), findsOneWidget);
    expect(find.text('EV Charging Survey'), findsOneWidget);
  });
}
