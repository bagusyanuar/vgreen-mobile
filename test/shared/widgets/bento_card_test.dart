import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vgreen_mobile/shared/widgets/bento_card.dart';

void main() {
  group('BentoCard', () {
    testWidgets('renders tonal, elevated, and outlined variants and taps', (
      tester,
    ) async {
      var tapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                BentoCard(
                  variant: BentoCardVariant.tonal,
                  header: const Text('Tonal Header'),
                  footer: const Text('Tonal Footer'),
                  onTap: () => tapped = true,
                  child: const Text('Tonal Body'),
                ),
                const BentoCard(
                  variant: BentoCardVariant.elevated,
                  child: Text('Elevated Body'),
                ),
                const BentoCard(
                  variant: BentoCardVariant.outlined,
                  child: Text('Outlined Body'),
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Tonal Header'), findsOneWidget);
      expect(find.text('Tonal Body'), findsOneWidget);
      expect(find.text('Tonal Footer'), findsOneWidget);
      expect(find.text('Elevated Body'), findsOneWidget);
      expect(find.text('Outlined Body'), findsOneWidget);

      await tester.tap(find.text('Tonal Body'));
      expect(tapped, isTrue);
    });
  });
}
