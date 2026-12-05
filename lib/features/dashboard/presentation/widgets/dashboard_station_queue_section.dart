import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:vgreen_mobile/features/dashboard/domain/entities/station_task.dart';
import 'package:vgreen_mobile/shared/widgets/bento_card.dart';
import 'package:vgreen_mobile/shared/widgets/g_badge.dart';

/// Prioritized list of admin-assigned stations awaiting survey, photo
/// documentation, or revision from review.
class DashboardStationQueueSection extends StatelessWidget {
  const DashboardStationQueueSection({
    required this.stations,
    required this.onStationTap,
    required this.onSeeAllTap,
    super.key,
  });

  final List<StationTask> stations;
  final ValueChanged<StationTask> onStationTap;
  final VoidCallback onSeeAllTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Antrean Stasiun',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                  color: colorScheme.onSurface,
                ),
              ),
            ),
            TextButton(
              onPressed: onSeeAllTap,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                minimumSize: const Size(48, 40),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                'Lihat semua',
                style: textTheme.labelLarge?.copyWith(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ...stations.map(
          (station) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _StationTaskCard(
              station: station,
              onTap: () => onStationTap(station),
            ),
          ),
        ),
      ],
    );
  }
}

class _StationTaskCard extends StatelessWidget {
  const _StationTaskCard({
    required this.station,
    required this.onTap,
  });

  final StationTask station;
  final VoidCallback onTap;

  String _vehicleLabel(StationVehicleType type) {
    return switch (type) {
      StationVehicleType.car => 'Mobil EV',
      StationVehicleType.motor => 'Motor EV',
      StationVehicleType.hybrid => 'Mobil & Motor EV',
    };
  }

  (String label, GBadgeTone tone) _statusMeta(StationSurveyStatus status) {
    return switch (status) {
      StationSurveyStatus.needsSurvey => ('Perlu Survey', GBadgeTone.primary),
      StationSurveyStatus.needsRevision => ('Perlu Revisi', GBadgeTone.error),
      StationSurveyStatus.pendingReview => (
        'Menunggu Review',
        GBadgeTone.warning,
      ),
      StationSurveyStatus.approved => ('Disetujui', GBadgeTone.success),
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final isDark = theme.brightness == Brightness.dark;
    final (statusLabel, statusTone) = _statusMeta(station.status);

    final hasRevisionNote =
        station.reviewNote != null && station.reviewNote!.isNotEmpty;

    return BentoCard(
      variant: BentoCardVariant.elevated,
      backgroundColor: isDark
          ? colorScheme.surfaceContainer
          : colorScheme.surface,
      padding: const EdgeInsets.all(14),
      borderSide: BorderSide.none,
      shadows: [
        BoxShadow(
          color: Colors.black.withValues(alpha: isDark ? 0.24 : 0.055),
          blurRadius: 18,
          offset: const Offset(0, 6),
        ),
      ],
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${station.code} · ${_vehicleLabel(station.vehicleType)}',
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
              ),
            ],
          ),
          const SizedBox(height: 6),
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
                  '${station.address} · ${station.distanceLabel}',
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
                hasRevisionNote
                    ? LucideIcons.circleAlert
                    : (station.hasPhotoDocumentation
                          ? LucideIcons.clock
                          : LucideIcons.camera),
                size: 14,
                color: hasRevisionNote
                    ? colorScheme.error
                    : (station.hasPhotoDocumentation
                          ? colorScheme.onSurfaceVariant
                          : colorScheme.primary),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  hasRevisionNote
                      ? station.reviewNote!
                      : (station.hasPhotoDocumentation
                            ? 'Foto lokasi terkirim · menunggu review'
                            : 'Butuh survey & dokumentasi foto lokasi'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(
                    color: hasRevisionNote
                        ? colorScheme.error
                        : colorScheme.onSurfaceVariant,
                    fontWeight: hasRevisionNote
                        ? FontWeight.w600
                        : FontWeight.w400,
                  ),
                ),
              ),
              const SizedBox(width: 8),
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
