import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:vgreen_mobile/core/error/failures.dart';
import 'package:vgreen_mobile/core/theme/bento_tokens.dart';
import 'package:vgreen_mobile/features/stations/domain/entities/station.dart';
import 'package:vgreen_mobile/features/stations/presentation/providers/stations_providers.dart';
import 'package:vgreen_mobile/features/stations/presentation/widgets/station_detail_bottom_sheet.dart';
import 'package:vgreen_mobile/features/stations/presentation/widgets/station_list_card.dart';
import 'package:vgreen_mobile/features/stations/presentation/widgets/stations_filter_header.dart';
import 'package:vgreen_mobile/features/stations/presentation/widgets/stations_fleet_filter_sheet.dart';
import 'package:vgreen_mobile/features/stations/presentation/widgets/stations_top_bar.dart';
import 'package:vgreen_mobile/shared/widgets/bento_card.dart';
import 'package:vgreen_mobile/shared/widgets/g_button.dart';

/// Full-screen stations directory page with centered title, back button,
/// search input, Live/In Progress/Survei chips, and fleet type filter.
class StationsPage extends ConsumerStatefulWidget {
  const StationsPage({this.stations, this.initialStatus, super.key});

  final List<Station>? stations;
  final StationStatus? initialStatus;

  @override
  ConsumerState<StationsPage> createState() => _StationsPageState();
}

class _StationsPageState extends ConsumerState<StationsPage> {
  static const Duration _searchDebounceDuration = Duration(milliseconds: 350);

  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  Timer? _searchDebounce;

  String _searchQuery = '';
  String _debouncedSearch = '';
  StationStatus? _selectedStatus;
  StationFleetType? _selectedFleet;
  StationLandOwnership? _selectedOwnership;

  StationsQuery get _currentQuery =>
      StationsQuery(search: _debouncedSearch, status: _selectedStatus);

  @override
  void initState() {
    super.initState();
    _selectedStatus = widget.initialStatus;
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (widget.stations != null) return;
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 240) {
      ref.read(stationsFeedProvider(_currentQuery).notifier).loadMore();
    }
  }

  void _onSearchChanged(String value) {
    setState(() => _searchQuery = value);
    _searchDebounce?.cancel();
    if (widget.stations != null) {
      setState(() => _debouncedSearch = value.trim());
      return;
    }
    _searchDebounce = Timer(_searchDebounceDuration, () {
      if (!mounted) return;
      setState(() => _debouncedSearch = value.trim());
    });
  }

  void _clearSearch() {
    _searchDebounce?.cancel();
    _searchController.clear();
    setState(() {
      _searchQuery = '';
      _debouncedSearch = '';
    });
  }

  List<Station> _applyAttributeFilters(
    List<Station> source, {
    required bool applySearchAndStatus,
  }) {
    final normalizedQuery = _searchQuery.trim().toLowerCase();

    return source
        .where((station) {
          if (_selectedFleet != null &&
              !station.matchesFleet(_selectedFleet!)) {
            return false;
          }
          if (_selectedOwnership != null &&
              station.landOwnership != _selectedOwnership) {
            return false;
          }
          if (!applySearchAndStatus) return true;
          if (_selectedStatus != null && station.status != _selectedStatus) {
            return false;
          }
          if (normalizedQuery.isEmpty) return true;
          return station.name.toLowerCase().contains(normalizedQuery) ||
              station.code.toLowerCase().contains(normalizedQuery) ||
              station.address.toLowerCase().contains(normalizedQuery);
        })
        .toList(growable: false);
  }

  void _resetAllFilters() {
    _searchDebounce?.cancel();
    _searchController.clear();
    setState(() {
      _searchQuery = '';
      _debouncedSearch = '';
      _selectedStatus = null;
      _selectedFleet = null;
      _selectedOwnership = null;
    });
  }

  Future<void> _openAdvancedFilter() async {
    final result = await showStationsFleetFilterSheet(
      context: context,
      initialFleet: _selectedFleet,
      initialOwnership: _selectedOwnership,
    );
    if (!mounted || result == null) return;
    setState(() {
      _selectedFleet = result.fleet;
      _selectedOwnership = result.ownership;
    });
  }

  Future<void> _refreshFeed() async {
    final query = _currentQuery;
    ref.invalidate(stationsFeedProvider(query));
    ref.invalidate(stationStatusSummaryProvider);
    try {
      await ref.read(stationsFeedProvider(query).future);
    } catch (_) {
      // AsyncValue error state renders the retry banner.
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final localStations = widget.stations;
    final feedAsync = localStations == null
        ? ref.watch(stationsFeedProvider(_currentQuery))
        : null;
    final feedState = feedAsync?.asData?.value;

    final visibleStations = localStations != null
        ? _applyAttributeFilters(localStations, applySearchAndStatus: true)
        : _applyAttributeFilters(
            feedState?.stations ?? const <Station>[],
            applySearchAndStatus: false,
          );

    final (
      totalCount,
      liveCount,
      inProgressCount,
      surveyCount,
    ) = localStations != null
        ? _localCounts(localStations)
        : (
            feedState?.statusCounts.total ?? 0,
            feedState?.statusCounts.live ?? 0,
            feedState?.statusCounts.inProgress ?? 0,
            feedState?.statusCounts.onHold ?? 0,
          );

    final activeCriteria = <String>[
      if (_selectedFleet != null)
        switch (_selectedFleet!) {
          StationFleetType.car => 'Armada Mobil',
          StationFleetType.motor => 'Armada Motor',
          StationFleetType.hybrid => 'Armada Mobil & Motor',
        },
      if (_selectedOwnership != null)
        switch (_selectedOwnership!) {
          StationLandOwnership.private => 'Lahan Swasta',
          StationLandOwnership.government => 'Lahan Pemerintah',
        },
    ];
    final criteriaSummary = activeCriteria.isEmpty
        ? 'Semua armada & lahan'
        : activeCriteria.join(' · ');

    final isInitialLoading =
        feedAsync != null && feedAsync.isLoading && feedState == null;
    final initialError = feedAsync != null && feedState == null
        ? feedAsync.error
        : null;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: SafeArea(
        child: Column(
          children: [
            StationsTopBar(
              title: 'Titik EV Charger',
              onBack: () => Navigator.of(context).pop(),
            ),
            StationsFilterHeader(
              searchController: _searchController,
              searchQuery: _searchQuery,
              onSearchChanged: _onSearchChanged,
              onClearSearch: _clearSearch,
              selectedStatus: _selectedStatus,
              onStatusSelected: (status) =>
                  setState(() => _selectedStatus = status),
              selectedFleet: _selectedFleet,
              onClearFleet: () => setState(() => _selectedFleet = null),
              selectedOwnership: _selectedOwnership,
              onClearOwnership: () => setState(() => _selectedOwnership = null),
              onOpenFleetFilter: _openAdvancedFilter,
              totalCount: totalCount,
              liveCount: liveCount,
              inProgressCount: inProgressCount,
              surveyCount: surveyCount,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                BentoTokens.screenPadding,
                4,
                BentoTokens.screenPadding,
                10,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${visibleStations.length} stasiun · $criteriaSummary',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.labelMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: _buildBody(
                isInitialLoading: isInitialLoading,
                initialError: initialError,
                visibleStations: visibleStations,
                feedState: feedState,
              ),
            ),
          ],
        ),
      ),
    );
  }

  (int, int, int, int) _localCounts(List<Station> source) {
    final normalizedQuery = _searchQuery.trim().toLowerCase();
    final baseFiltered = source
        .where((station) {
          if (_selectedFleet != null &&
              !station.matchesFleet(_selectedFleet!)) {
            return false;
          }
          if (_selectedOwnership != null &&
              station.landOwnership != _selectedOwnership) {
            return false;
          }
          if (normalizedQuery.isEmpty) return true;
          return station.name.toLowerCase().contains(normalizedQuery) ||
              station.code.toLowerCase().contains(normalizedQuery) ||
              station.address.toLowerCase().contains(normalizedQuery);
        })
        .toList(growable: false);

    return (
      baseFiltered.length,
      baseFiltered.where((s) => s.status == StationStatus.live).length,
      baseFiltered.where((s) => s.status == StationStatus.inProgress).length,
      baseFiltered.where((s) => s.status == StationStatus.survey).length,
    );
  }

  Widget _buildBody({
    required bool isInitialLoading,
    required Object? initialError,
    required List<Station> visibleStations,
    required StationsFeedState? feedState,
  }) {
    if (isInitialLoading) {
      return const _StationsLoadingSkeleton();
    }

    if (initialError != null) {
      final message = initialError is Failure
          ? initialError.message
          : 'Gagal memuat daftar stasiun.';
      return _StationsErrorState(
        message: message,
        onRetry: () => ref.invalidate(stationsFeedProvider(_currentQuery)),
      );
    }

    if (visibleStations.isEmpty) {
      return _EmptyStationsState(onReset: _resetAllFilters);
    }

    final hasFooter =
        feedState != null &&
        (feedState.isLoadingMore || feedState.loadMoreError != null);
    final itemCount = visibleStations.length + (hasFooter ? 1 : 0);

    final listView = ListView.separated(
      controller: _scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        BentoTokens.screenPadding,
        2,
        BentoTokens.screenPadding,
        24,
      ),
      itemCount: itemCount,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        if (index >= visibleStations.length) {
          return _LoadMoreFooter(
            isLoading: feedState!.isLoadingMore,
            error: feedState.loadMoreError,
            onRetry: () => ref
                .read(stationsFeedProvider(_currentQuery).notifier)
                .loadMore(),
          );
        }

        final station = visibleStations[index];
        return StationListCard(
          station: station,
          onTap: () => showStationDetailSheet(context, stationId: station.id),
        );
      },
    );

    if (widget.stations != null) {
      return listView;
    }

    return RefreshIndicator(onRefresh: _refreshFeed, child: listView);
  }
}

class _StationsLoadingSkeleton extends StatelessWidget {
  const _StationsLoadingSkeleton();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(
        BentoTokens.screenPadding,
        2,
        BentoTokens.screenPadding,
        24,
      ),
      itemCount: 4,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (_, _) => BentoCard(
        variant: BentoCardVariant.tonal,
        backgroundColor: colorScheme.surfaceContainerLow,
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(7),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  width: 120,
                  height: 12,
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              width: 200,
              height: 16,
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(6),
              ),
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              height: 12,
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(6),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StationsErrorState extends StatelessWidget {
  const _StationsErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(LucideIcons.wifiOff, size: 36, color: colorScheme.error),
            const SizedBox(height: 12),
            Text(
              'Gagal memuat stasiun',
              textAlign: TextAlign.center,
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            GButton(
              label: 'Coba Lagi',
              variant: GButtonVariant.tonal,
              size: GButtonSize.medium,
              isFullWidth: false,
              onPressed: onRetry,
            ),
          ],
        ),
      ),
    );
  }
}

class _LoadMoreFooter extends StatelessWidget {
  const _LoadMoreFooter({
    required this.isLoading,
    required this.error,
    required this.onRetry,
  });

  final bool isLoading;
  final Failure? error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    if (isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(strokeWidth: 2.5),
          ),
        ),
      );
    }

    if (error != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          children: [
            Text(
              error!.message,
              textAlign: TextAlign.center,
              style: textTheme.bodySmall?.copyWith(color: colorScheme.error),
            ),
            const SizedBox(height: 8),
            GButton(
              label: 'Muat Ulang',
              variant: GButtonVariant.tonal,
              size: GButtonSize.small,
              isFullWidth: false,
              onPressed: onRetry,
            ),
          ],
        ),
      );
    }

    return const SizedBox.shrink();
  }
}

class _EmptyStationsState extends StatelessWidget {
  const _EmptyStationsState({required this.onReset});

  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              LucideIcons.searchX,
              size: 36,
              color: colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 12),
            Text(
              'Stasiun tidak ditemukan',
              textAlign: TextAlign.center,
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Coba ubah kata kunci atau reset filter status dan armada.',
              textAlign: TextAlign.center,
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            GButton(
              label: 'Reset Filter',
              variant: GButtonVariant.tonal,
              size: GButtonSize.medium,
              isFullWidth: false,
              onPressed: onReset,
            ),
          ],
        ),
      ),
    );
  }
}
