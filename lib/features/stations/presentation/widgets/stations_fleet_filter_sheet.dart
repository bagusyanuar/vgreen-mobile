import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:vgreen_mobile/core/theme/bento_tokens.dart';
import 'package:vgreen_mobile/features/stations/domain/entities/station.dart';
import 'package:vgreen_mobile/shared/widgets/g_button.dart';
import 'package:vgreen_mobile/shared/widgets/g_chip.dart';

/// Opens a modal bottom sheet allowing users to filter stations by fleet type
/// (`Semua Armada`, `Mobil`, `Motor`, `Mobil & Motor`) and land ownership
/// (`Semua Lahan`, `Swasta`, `Pemerintah`).
///
/// Returns `null` when dismissed without applying, or a record containing the
/// selected filters (`null` field means all values for that category).
Future<({StationFleetType? fleet, StationLandOwnership? ownership})?>
showStationsFleetFilterSheet({
  required BuildContext context,
  required StationFleetType? initialFleet,
  StationLandOwnership? initialOwnership,
}) {
  return showModalBottomSheet<
    ({StationFleetType? fleet, StationLandOwnership? ownership})
  >(
    context: context,
    isScrollControlled: true,
    backgroundColor: Theme.of(context).colorScheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(BentoTokens.cardRadius + 4),
      ),
    ),
    builder: (_) => _StationsFleetFilterSheet(
      initialFleet: initialFleet,
      initialOwnership: initialOwnership,
    ),
  );
}

class _StationsFleetFilterSheet extends StatefulWidget {
  const _StationsFleetFilterSheet({
    required this.initialFleet,
    required this.initialOwnership,
  });

  final StationFleetType? initialFleet;
  final StationLandOwnership? initialOwnership;

  @override
  State<_StationsFleetFilterSheet> createState() =>
      _StationsFleetFilterSheetState();
}

class _StationsFleetFilterSheetState extends State<_StationsFleetFilterSheet> {
  static const Color _privateLandColor = Color(0xFF0F766E);
  static const Color _governmentLandColor = Color(0xFF3730A3);

  late StationFleetType? _selectedFleet;
  late StationLandOwnership? _selectedOwnership;

  @override
  void initState() {
    super.initState();
    _selectedFleet = widget.initialFleet;
    _selectedOwnership = widget.initialOwnership;
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: colorScheme.outlineVariant.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Filter Lanjutan',
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Pilih tipe armada kendaraan listrik dan kepemilikan lahan stasiun.',
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Tipe Armada',
              style: textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                GChip(
                  label: 'Semua Armada',
                  size: GChipSize.large,
                  variant: GChipVariant.solid,
                  tone: GChipTone.primary,
                  backgroundColor: colorScheme.surfaceContainerLow,
                  selected: _selectedFleet == null,
                  onSelected: (_) => setState(() => _selectedFleet = null),
                ),
                GChip(
                  label: 'Mobil',
                  leading: const Icon(LucideIcons.car),
                  size: GChipSize.large,
                  variant: GChipVariant.solid,
                  tone: GChipTone.primary,
                  backgroundColor: colorScheme.surfaceContainerLow,
                  selected: _selectedFleet == StationFleetType.car,
                  onSelected: (_) =>
                      setState(() => _selectedFleet = StationFleetType.car),
                ),
                GChip(
                  label: 'Motor',
                  leading: const Icon(LucideIcons.bike),
                  size: GChipSize.large,
                  variant: GChipVariant.solid,
                  tone: GChipTone.success,
                  backgroundColor: colorScheme.surfaceContainerLow,
                  selected: _selectedFleet == StationFleetType.motor,
                  onSelected: (_) =>
                      setState(() => _selectedFleet = StationFleetType.motor),
                ),
                GChip(
                  label: 'Mobil & Motor',
                  leading: const Icon(LucideIcons.zap),
                  size: GChipSize.large,
                  variant: GChipVariant.solid,
                  tone: GChipTone.primary,
                  backgroundColor: colorScheme.surfaceContainerLow,
                  selected: _selectedFleet == StationFleetType.hybrid,
                  onSelected: (_) =>
                      setState(() => _selectedFleet = StationFleetType.hybrid),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              'Kepemilikan Lahan',
              style: textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                GChip(
                  label: 'Semua Lahan',
                  size: GChipSize.large,
                  variant: GChipVariant.solid,
                  tone: GChipTone.primary,
                  backgroundColor: colorScheme.surfaceContainerLow,
                  selected: _selectedOwnership == null,
                  onSelected: (_) => setState(() => _selectedOwnership = null),
                ),
                GChip(
                  label: 'Swasta',
                  leading: const Icon(LucideIcons.building2),
                  size: GChipSize.large,
                  variant: GChipVariant.solid,
                  tone: GChipTone.primary,
                  backgroundColor: colorScheme.surfaceContainerLow,
                  selectedBackgroundColor: _privateLandColor,
                  foregroundColor:
                      _selectedOwnership == StationLandOwnership.private
                      ? Colors.white
                      : null,
                  selected: _selectedOwnership == StationLandOwnership.private,
                  onSelected: (_) => setState(
                    () => _selectedOwnership = StationLandOwnership.private,
                  ),
                ),
                GChip(
                  label: 'Pemerintah',
                  leading: const Icon(LucideIcons.landmark),
                  size: GChipSize.large,
                  variant: GChipVariant.solid,
                  tone: GChipTone.primary,
                  backgroundColor: colorScheme.surfaceContainerLow,
                  selectedBackgroundColor: _governmentLandColor,
                  foregroundColor:
                      _selectedOwnership == StationLandOwnership.government
                      ? Colors.white
                      : null,
                  selected:
                      _selectedOwnership == StationLandOwnership.government,
                  onSelected: (_) => setState(
                    () => _selectedOwnership = StationLandOwnership.government,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: GButton(
                    label: 'Reset',
                    variant: GButtonVariant.outlined,
                    size: GButtonSize.medium,
                    onPressed: () =>
                        Navigator.of(context)
                            .pop((fleet: null, ownership: null)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: GButton(
                    label: 'Terapkan',
                    size: GButtonSize.medium,
                    onPressed: () => Navigator.of(context).pop((
                      fleet: _selectedFleet,
                      ownership: _selectedOwnership,
                    )),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
