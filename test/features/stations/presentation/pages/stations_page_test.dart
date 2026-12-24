import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:vgreen_mobile/core/error/failures.dart';
import 'package:vgreen_mobile/core/error/result.dart';
import 'package:vgreen_mobile/features/stations/data/datasources/stations_mock_data.dart';
import 'package:vgreen_mobile/features/stations/data/datasources/stations_mock_datasource.dart';
import 'package:vgreen_mobile/features/stations/domain/entities/station.dart';
import 'package:vgreen_mobile/features/stations/domain/entities/station_assignments.dart';
import 'package:vgreen_mobile/features/stations/domain/repositories/stations_repository.dart';
import 'package:vgreen_mobile/features/stations/presentation/pages/stations_page.dart';
import 'package:vgreen_mobile/features/stations/presentation/providers/stations_providers.dart';

class _FakeStationsRepository implements StationsRepository {
  _FakeStationsRepository(this._handler);

  final Future<Result<AssignmentsResult>> Function({
    String? search,
    StationStatus? status,
    int page,
    int perPage,
  })
  _handler;

  @override
  Future<Result<AssignmentsResult>> fetchAssignments({
    String? search,
    StationStatus? status,
    int page = 1,
    int perPage = 20,
  }) {
    return _handler(
      search: search,
      status: status,
      page: page,
      perPage: perPage,
    );
  }
}

void main() {
  Widget buildSubject({StationsRepository? repository}) {
    return ProviderScope(
      overrides: [
        stationsRemoteDataSourceProvider.overrideWithValue(
          const StationsMockDataSourceImpl(),
        ),
        if (repository != null)
          stationsRepositoryProvider.overrideWithValue(repository),
      ],
      child: const MaterialApp(home: StationsPage()),
    );
  }

  testWidgets(
    'StationsPage renders back button, Stasiun title, search, and chips without bottom navbar',
    (WidgetTester tester) async {
      await tester.pumpWidget(buildSubject());
      await tester.pumpAndSettle();

      expect(find.text('Titik EV Charger'), findsOneWidget);
      expect(find.byIcon(LucideIcons.chevronLeft), findsOneWidget);
      expect(find.byIcon(LucideIcons.search), findsOneWidget);
      expect(find.byIcon(LucideIcons.slidersHorizontal), findsOneWidget);

      expect(find.text('Semua'), findsOneWidget);
      expect(find.text('Go Live'), findsAtLeastNWidgets(1));
      expect(find.text('On Progress'), findsAtLeastNWidgets(1));
      expect(find.text('On Hold'), findsAtLeastNWidgets(1));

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
    'StationsPage filters by status, fleet type, land ownership, and debounced search',
    (WidgetTester tester) async {
      await tester.pumpWidget(buildSubject());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Go Live').first);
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
      await tester.pump(const Duration(milliseconds: 400));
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

  testWidgets('StationsPage shows error state and recovers on retry', (
    WidgetTester tester,
  ) async {
    var shouldFail = true;
    final repo = _FakeStationsRepository(({
      search,
      status,
      page = 1,
      perPage = 20,
    }) async {
      if (shouldFail) {
        return const Err(NetworkFailure(message: 'Koneksi terputus'));
      }
      return Success(
        AssignmentsResult(
          stations: StationsMockData.stations.take(2).toList(),
          statusCounts: const StationStatusCounts(
            total: 2,
            live: 2,
            inProgress: 0,
            onHold: 0,
          ),
          currentPage: 1,
          lastPage: 1,
        ),
      );
    });

    await tester.pumpWidget(buildSubject(repository: repo));
    await tester.pumpAndSettle();

    expect(find.text('Gagal memuat stasiun'), findsOneWidget);
    expect(find.text('Koneksi terputus'), findsOneWidget);

    shouldFail = false;
    await tester.tap(find.text('Coba Lagi'));
    await tester.pumpAndSettle();

    expect(find.text('SPKLU Kemang Raya Selatan'), findsOneWidget);
  });

  testWidgets('StationsPage paginates when scrolling near bottom', (
    WidgetTester tester,
  ) async {
    final allStations = StationsMockData.stations;
    final requestedPages = <int>[];
    final repo = _FakeStationsRepository(({
      search,
      status,
      page = 1,
      perPage = 20,
    }) async {
      requestedPages.add(page);
      final chunk = page == 1
          ? allStations.take(5).toList()
          : allStations.skip(5).toList();
      return Success(
        AssignmentsResult(
          stations: chunk,
          statusCounts: StationStatusCounts(
            total: allStations.length,
            live: allStations
                .where((s) => s.status == StationStatus.live)
                .length,
            inProgress: allStations
                .where((s) => s.status == StationStatus.inProgress)
                .length,
            onHold: allStations
                .where((s) => s.status == StationStatus.survey)
                .length,
          ),
          currentPage: page,
          lastPage: 2,
        ),
      );
    });

    await tester.pumpWidget(buildSubject(repository: repo));
    await tester.pumpAndSettle();

    expect(requestedPages, [1]);
    final listScrollable = find.descendant(
      of: find.byType(ListView),
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(
      find.text(allStations.last.name),
      300,
      scrollable: listScrollable,
    );
    await tester.pumpAndSettle();

    expect(requestedPages, [1, 2]);
    expect(find.text(allStations.last.name), findsOneWidget);
  });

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
