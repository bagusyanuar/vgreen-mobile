import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:vgreen_mobile/features/stations/domain/entities/station.dart';
import 'package:vgreen_mobile/shared/widgets/bento_card.dart';
import 'package:vgreen_mobile/shared/widgets/g_badge.dart';

/// Borderless shadow-only station directory card displaying solid-colored
/// fleet icon badges (car, motor, or combined), status badge, address, and specs.
class StationListCard extends StatelessWidget {
  const StationListCard({
    required this.station,
    required this.onTap,
    super.key,
  });

  final Station station;
  final VoidCallback onTap;

  static const Color _carFleetColor = Color(0xFF145DFB);
  static const Color _motorFleetColor = Color(0xFF059669);
  static const Color _privateLandColor = Color(0xFF0F766E);
  static const Color _governmentLandColor = Color(0xFF3730A3);

  String _fleetLabel(StationFleetType fleet) {
    return switch (fleet) {
      StationFleetType.car => 'Mobil',
      StationFleetType.motor => 'Motor',
      StationFleetType.hybrid => 'Mobil & Motor',
    };
  }

  (String label, GBadgeTone tone) _statusMeta(StationStatus status) {
    return switch (status) {
      StationStatus.live => ('Go Live', GBadgeTone.success),
      StationStatus.inProgress => ('On Progress', GBadgeTone.warning),
      StationStatus.survey => ('On Hold', GBadgeTone.primary),
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final isDark = theme.brightness == Brightness.dark;
    final (statusLabel, statusTone) = _statusMeta(station.status);

    final specText = station.progressPercent != null
        ? '${station.powerSpec} · Progres ${station.progressPercent}%'
        : '${station.powerSpec} · ${station.connectorInfo}';

    final supportsCar =
        station.fleetType == StationFleetType.car ||
        station.fleetType == StationFleetType.hybrid;
    final supportsMotor =
        station.fleetType == StationFleetType.motor ||
        station.fleetType == StationFleetType.hybrid;

    return BentoCard(
      variant: BentoCardVariant.elevated,
      backgroundColor: isDark
          ? colorScheme.surfaceContainer
          : colorScheme.surface,
      borderSide: BorderSide.none,
      shadows: [
        BoxShadow(
          color: Colors.black.withValues(alpha: isDark ? 0.24 : 0.055),
          blurRadius: 18,
          offset: const Offset(0, 6),
        ),
      ],
      padding: const EdgeInsets.all(15),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (supportsCar)
                const _SolidFleetIcon(
                  icon: LucideIcons.car,
                  backgroundColor: _carFleetColor,
                ),
              if (supportsCar && supportsMotor) const SizedBox(width: 4),
              if (supportsMotor)
                const _SolidFleetIcon(
                  icon: LucideIcons.bike,
                  backgroundColor: _motorFleetColor,
                ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${station.code} · ${_fleetLabel(station.fleetType)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.labelSmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              GBadge(
                label: statusLabel,
                size: GBadgeSize.small,
                tone: statusTone,
                showDot: true,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            station.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(
                LucideIcons.mapPin,
                size: 13,
                color: colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  station.distanceKm > 0
                      ? '${station.address} · ${station.distanceLabel}'
                      : station.address,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Divider(
            height: 1,
            color: colorScheme.outlineVariant.withValues(alpha: 0.3),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(
                station.fleetType == StationFleetType.motor
                    ? LucideIcons.batteryCharging
                    : LucideIcons.zap,
                size: 14,
                color: station.fleetType == StationFleetType.motor
                    ? _motorFleetColor
                    : _carFleetColor,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  specText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              _LandOwnershipPill(
                ownership: station.landOwnership,
                privateColor: _privateLandColor,
                governmentColor: _governmentLandColor,
              ),
              const SizedBox(width: 6),
              Icon(
                LucideIcons.chevronRight,
                size: 16,
                color: colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LandOwnershipPill extends StatelessWidget {
  const _LandOwnershipPill({
    required this.ownership,
    required this.privateColor,
    required this.governmentColor,
  });

  final StationLandOwnership ownership;
  final Color privateColor;
  final Color governmentColor;

  @override
  Widget build(BuildContext context) {
    final (label, icon, backgroundColor) = switch (ownership) {
      StationLandOwnership.private => (
        'Swasta',
        LucideIcons.building2,
        privateColor,
      ),
      StationLandOwnership.government => (
        'Pemerintah',
        LucideIcons.landmark,
        governmentColor,
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: Colors.white),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              color: Colors.white,
              height: 1.1,
            ),
          ),
        ],
      ),
    );
  }
}

class _SolidFleetIcon extends StatelessWidget {
  const _SolidFleetIcon({required this.icon, required this.backgroundColor});

  final IconData icon;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(7),
      ),
      alignment: Alignment.center,
      child: Icon(icon, size: 13, color: Colors.white),
    );
  }
}
