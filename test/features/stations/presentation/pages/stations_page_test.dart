import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:vgreen_mobile/features/stations/presentation/pages/stations_page.dart';

void main() {
  Widget buildSubject() {
    return const MaterialApp(home: StationsPage());
  }

  testWidgets(
    'StationsPage renders back button, Stasiun title, search, and chips without bottom navbar',
    (WidgetTester tester) async {
      await tester.pumpWidget(buildSubject());

      expect(find.text('Titik EV Charger'), findsOneWidget);
      expect(find.byIcon(LucideIcons.chevronLeft), findsOneWidget);
      expect(find.byIcon(LucideIcons.search), findsOneWidget);
      expect(find.byIcon(LucideIcons.slidersHorizontal), findsOneWidget);

      expect(find.text('Semua'), findsOneWidget);
      expect(find.text('Live'), findsAtLeastNWidgets(1));
      expect(find.text('In Progress'), findsAtLeastNWidgets(1));
      expect(find.text('Survei'), findsAtLeastNWidgets(1));

      final listScrollable = find.descendant(
        of: find.byType(ListView),
        matching: find.byType(Scrollable),
      );
      expect(find.text('SPKLU Kemang Raya Selatan'), findsOneWidget);
      expect(find.text('Swasta'), findsAtLeastNWidgets(1));
      await tester.scrollUntilVisible(
        find.text('Pemerintah'),
        200,
        scrollable: listScrollable,
      );
      expect(find.text('Pemerintah'), findsAtLeastNWidgets(1));
      expect(find.text('Dashboard'), findsNothing);
      expect(find.text('Profile'), findsNothing);
    },
  );

  testWidgets(
    'StationsPage filters by status, fleet type, land ownership, and search',
    (WidgetTester tester) async {
      await tester.pumpWidget(buildSubject());

      await tester.tap(find.text('Live').first);
      await tester.pumpAndSettle();

      final listScrollable = find.descendant(
        of: find.byType(ListView),
        matching: find.byType(Scrollable),
      );
      expect(find.text('SPKLU Kemang Raya Selatan'), findsOneWidget);
      expect(find.text('VGreen Hub Plaza Senayan'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('SPKLU Pondok Indah Mall 3'),
        200,
        scrollable: listScrollable,
      );
      expect(find.text('SPKLU Pondok Indah Mall 3'), findsOneWidget);
      expect(find.text('VGreen Hub Senopati #04'), findsNothing);

      await tester.tap(find.byIcon(LucideIcons.slidersHorizontal));
      await tester.pumpAndSettle();

      expect(find.text('Tipe Armada'), findsOneWidget);
      expect(find.text('Kepemilikan Lahan'), findsOneWidget);
      expect(find.text('Mobil & Motor'), findsAtLeastNWidgets(1));
      await tester.tap(find.text('Motor').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Terapkan'));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('fleet_filter_active_dot')), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('VGreen Swap Blok M Square'),
        -200,
        scrollable: listScrollable,
      );
      expect(find.text('VGreen Swap Blok M Square'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('SPKLU Pondok Indah Mall 3'),
        200,
        scrollable: listScrollable,
      );
      expect(find.text('SPKLU Pondok Indah Mall 3'), findsOneWidget);
      expect(find.text('SPKLU Kemang Raya Selatan'), findsNothing);

      await tester.tap(find.byIcon(LucideIcons.slidersHorizontal));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Pemerintah').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Terapkan'));
      await tester.pumpAndSettle();

      expect(find.text('Lahan: Pemerintah'), findsOneWidget);
      expect(find.text('VGreen Point Tebet Eco Park'), findsOneWidget);
      expect(find.text('VGreen Swap Blok M Square'), findsNothing);

      await tester.enterText(find.byType(TextFormField), 'tidak-ada-stasiun');
      await tester.pumpAndSettle();

      expect(find.text('Stasiun tidak ditemukan'), findsOneWidget);
      await tester.tap(find.text('Reset Filter'));
      await tester.pumpAndSettle();

      expect(find.text('SPKLU Kemang Raya Selatan'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('VGreen Hub Senopati #04'),
        200,
        scrollable: listScrollable,
      );
      expect(find.text('VGreen Hub Senopati #04'), findsOneWidget);
    },
  );

  testWidgets(
    'StationsPage renders cleanly without overflow on narrow Android screens',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(buildSubject());
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    },
  );
}
