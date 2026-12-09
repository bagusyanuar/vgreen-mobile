import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:vgreen_mobile/core/theme/bento_tokens.dart';
import 'package:vgreen_mobile/features/stations/data/datasources/stations_mock_data.dart';
import 'package:vgreen_mobile/features/stations/domain/entities/station.dart';
import 'package:vgreen_mobile/features/stations/presentation/widgets/station_list_card.dart';
import 'package:vgreen_mobile/features/stations/presentation/widgets/stations_filter_header.dart';
import 'package:vgreen_mobile/features/stations/presentation/widgets/stations_fleet_filter_sheet.dart';
import 'package:vgreen_mobile/features/stations/presentation/widgets/stations_top_bar.dart';
import 'package:vgreen_mobile/shared/widgets/g_button.dart';

/// Full-screen stations directory page with centered title, back button,
/// search input, Live/In Progress/Survei chips, and fleet type filter.
class StationsPage extends StatefulWidget {
  const StationsPage({this.stations, this.initialStatus, super.key});

  final List<Station>? stations;
  final StationStatus? initialStatus;

  @override
  State<StationsPage> createState() => _StationsPageState();
}

class _StationsPageState extends State<StationsPage> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  StationStatus? _selectedStatus;
  StationFleetType? _selectedFleet;
  StationLandOwnership? _selectedOwnership;

  @override
  void initState() {
    super.initState();
    _selectedStatus = widget.initialStatus;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Station> _applyAttributeFilters(List<Station> source) {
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
          if (normalizedQuery.isEmpty) return true;
          return station.name.toLowerCase().contains(normalizedQuery) ||
              station.code.toLowerCase().contains(normalizedQuery) ||
              station.address.toLowerCase().contains(normalizedQuery);
        })
        .toList(growable: false);
  }

  List<Station> _applyAllFilters(List<Station> baseFiltered) {
    if (_selectedStatus == null) return baseFiltered;
    return baseFiltered
        .where((station) => station.status == _selectedStatus)
        .toList(growable: false);
  }

  void _resetAllFilters() {
    _searchController.clear();
    setState(() {
      _searchQuery = '';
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

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final sourceStations = widget.stations ?? StationsMockData.stations;
    final baseFiltered = _applyAttributeFilters(sourceStations);
    final visibleStations = _applyAllFilters(baseFiltered);

    final liveCount = baseFiltered
        .where((s) => s.status == StationStatus.live)
        .length;
    final inProgressCount = baseFiltered
        .where((s) => s.status == StationStatus.inProgress)
        .length;
    final surveyCount = baseFiltered
        .where((s) => s.status == StationStatus.survey)
        .length;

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
              onSearchChanged: (value) => setState(() => _searchQuery = value),
              onClearSearch: () {
                _searchController.clear();
                setState(() => _searchQuery = '');
              },
              selectedStatus: _selectedStatus,
              onStatusSelected: (status) =>
                  setState(() => _selectedStatus = status),
              selectedFleet: _selectedFleet,
              onClearFleet: () => setState(() => _selectedFleet = null),
              selectedOwnership: _selectedOwnership,
              onClearOwnership: () => setState(() => _selectedOwnership = null),
              onOpenFleetFilter: _openAdvancedFilter,
              totalCount: baseFiltered.length,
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
              child: visibleStations.isEmpty
                  ? _EmptyStationsState(onReset: _resetAllFilters)
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(
                        BentoTokens.screenPadding,
                        2,
                        BentoTokens.screenPadding,
                        24,
                      ),
                      itemCount: visibleStations.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final station = visibleStations[index];
                        return StationListCard(
                          station: station,
                          onTap: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Membuka detail ${station.name}.',
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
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
