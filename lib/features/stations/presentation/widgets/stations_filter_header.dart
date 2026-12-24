import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:vgreen_mobile/core/theme/bento_tokens.dart';
import 'package:vgreen_mobile/features/stations/domain/entities/station.dart';
import 'package:vgreen_mobile/shared/widgets/g_chip.dart';
import 'package:vgreen_mobile/shared/widgets/g_text_field.dart';

/// Search bar, advanced fleet filter trigger, and horizontal status filter chips.
class StationsFilterHeader extends StatelessWidget {
  const StationsFilterHeader({
    required this.searchController,
    required this.searchQuery,
    required this.onSearchChanged,
    required this.onClearSearch,
    required this.selectedStatus,
    required this.onStatusSelected,
    required this.selectedFleet,
    required this.onClearFleet,
    required this.selectedOwnership,
    required this.onClearOwnership,
    required this.onOpenFleetFilter,
    required this.totalCount,
    required this.liveCount,
    required this.inProgressCount,
    required this.surveyCount,
    super.key,
  });

  final TextEditingController searchController;
  final String searchQuery;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearSearch;
  final StationStatus? selectedStatus;
  final ValueChanged<StationStatus?> onStatusSelected;
  final StationFleetType? selectedFleet;
  final VoidCallback onClearFleet;
  final StationLandOwnership? selectedOwnership;
  final VoidCallback onClearOwnership;
  final VoidCallback onOpenFleetFilter;
  final int totalCount;
  final int liveCount;
  final int inProgressCount;
  final int surveyCount;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final hasAdvancedFilter =
        selectedFleet != null || selectedOwnership != null;

    return ColoredBox(
      color: colorScheme.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              BentoTokens.screenPadding,
              6,
              BentoTokens.screenPadding,
              12,
            ),
            child: Row(
              children: [
                Expanded(
                  child: GTextField(
                    controller: searchController,
                    hint: 'Cari nama, kode ST, atau lokasi...',
                    variant: GTextFieldVariant.tonal,
                    size: GTextFieldSize.medium,
                    borderColor: Colors.transparent,
                    borderRadius: 12,
                    textInputAction: TextInputAction.search,
                    prefixIcon: const Icon(LucideIcons.search),
                    suffixIcon: searchQuery.isNotEmpty
                        ? IconButton(
                            tooltip: 'Hapus pencarian',
                            onPressed: onClearSearch,
                            icon: const Icon(LucideIcons.x, size: 18),
                          )
                        : null,
                    onChanged: onSearchChanged,
                  ),
                ),
                const SizedBox(width: 10),
                _AdvancedFilterButton(
                  hasActiveFilter: hasAdvancedFilter,
                  onTap: onOpenFleetFilter,
                ),
              ],
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(
              BentoTokens.screenPadding,
              0,
              BentoTokens.screenPadding,
              10,
            ),
            child: Row(
              children: [
                GChip(
                  label: 'Semua',
                  count: totalCount,
                  variant: GChipVariant.solid,
                  tone: GChipTone.primary,
                  backgroundColor: colorScheme.surfaceContainerLow,
                  selected: selectedStatus == null,
                  onSelected: (_) => onStatusSelected(null),
                ),
                const SizedBox(width: 8),
                GChip(
                  label: 'Go Live',
                  count: liveCount,
                  showDot: true,
                  variant: GChipVariant.solid,
                  tone: GChipTone.success,
                  backgroundColor: colorScheme.surfaceContainerLow,
                  selected: selectedStatus == StationStatus.live,
                  onSelected: (_) => onStatusSelected(
                    selectedStatus == StationStatus.live
                        ? null
                        : StationStatus.live,
                  ),
                ),
                const SizedBox(width: 8),
                GChip(
                  label: 'On Progress',
                  count: inProgressCount,
                  showDot: true,
                  variant: GChipVariant.solid,
                  tone: GChipTone.warning,
                  backgroundColor: colorScheme.surfaceContainerLow,
                  selected: selectedStatus == StationStatus.inProgress,
                  onSelected: (_) => onStatusSelected(
                    selectedStatus == StationStatus.inProgress
                        ? null
                        : StationStatus.inProgress,
                  ),
                ),
                const SizedBox(width: 8),
                GChip(
                  label: 'On Hold',
                  count: surveyCount,
                  showDot: true,
                  variant: GChipVariant.solid,
                  tone: GChipTone.primary,
                  backgroundColor: colorScheme.surfaceContainerLow,
                  selected: selectedStatus == StationStatus.survey,
                  onSelected: (_) => onStatusSelected(
                    selectedStatus == StationStatus.survey
                        ? null
                        : StationStatus.survey,
                  ),
                ),
                if (selectedFleet != null) ...[
                  const SizedBox(width: 8),
                  GChip(
                    label: switch (selectedFleet!) {
                      StationFleetType.car => 'Armada: Mobil',
                      StationFleetType.motor => 'Armada: Motor',
                      StationFleetType.hybrid => 'Armada: Mobil & Motor',
                    },
                    leading: Icon(switch (selectedFleet!) {
                      StationFleetType.car => LucideIcons.car,
                      StationFleetType.motor => LucideIcons.bike,
                      StationFleetType.hybrid => LucideIcons.zap,
                    }),
                    variant: GChipVariant.tonal,
                    tone: GChipTone.primary,
                    selected: true,
                    onDeleted: onClearFleet,
                  ),
                ],
                if (selectedOwnership != null) ...[
                  const SizedBox(width: 8),
                  GChip(
                    label: switch (selectedOwnership!) {
                      StationLandOwnership.private => 'Lahan: Swasta',
                      StationLandOwnership.government => 'Lahan: Pemerintah',
                    },
                    leading: Icon(switch (selectedOwnership!) {
                      StationLandOwnership.private => LucideIcons.building2,
                      StationLandOwnership.government => LucideIcons.landmark,
                    }),
                    variant: GChipVariant.solid,
                    tone: GChipTone.primary,
                    selectedBackgroundColor: switch (selectedOwnership!) {
                      StationLandOwnership.private => const Color(0xFF0F766E),
                      StationLandOwnership.government => const Color(
                        0xFF3730A3,
                      ),
                    },
                    foregroundColor: Colors.white,
                    selected: true,
                    onDeleted: onClearOwnership,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AdvancedFilterButton extends StatelessWidget {
  const _AdvancedFilterButton({
    required this.hasActiveFilter,
    required this.onTap,
  });

  final bool hasActiveFilter;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Tooltip(
      message: 'Filter lanjutan',
      child: Material(
        color: hasActiveFilter
            ? colorScheme.primary.withValues(alpha: 0.12)
            : colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(
            width: 48,
            height: 48,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(
                  LucideIcons.slidersHorizontal,
                  size: 19,
                  color: hasActiveFilter
                      ? colorScheme.primary
                      : colorScheme.onSurface,
                ),
                if (hasActiveFilter)
                  Positioned(
                    top: 10,
                    right: 10,
                    child: Container(
                      key: const Key('fleet_filter_active_dot'),
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: colorScheme.primary,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: colorScheme.surface,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
