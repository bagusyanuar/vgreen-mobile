import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:vgreen_mobile/features/dashboard/domain/entities/station_task.dart';
import 'package:vgreen_mobile/features/dashboard/presentation/widgets/station_task_card.dart';
import 'package:vgreen_mobile/shared/widgets/bento_card.dart';
import 'package:vgreen_mobile/shared/widgets/g_badge.dart';

/// Priority target queue section on the field dashboard displaying pending
/// monitoring targets ordered by urgency (`days_overdue` descending, then
/// nearest deadline).
class DashboardStationQueueSection extends StatelessWidget {
  const DashboardStationQueueSection({
    required this.stations,
    required this.onStationTap,
    required this.onSeeAllTap,
    this.totalCount,
    this.initialDate,
    super.key,
  });

  final List<StationTask> stations;
  final ValueChanged<StationTask> onStationTap;
  final VoidCallback onSeeAllTap;
  final int? totalCount;

  /// Legacy optional parameter kept for backwards compatibility; no longer used
  /// since targets are displayed as a priority queue.
  final DateTime? initialDate;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final badgeCount = totalCount ?? stations.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          'Antrian Target',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.3,
                            color: colorScheme.onSurface,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      GBadge(
                        label: '$badgeCount Titik',
                        size: GBadgeSize.small,
                        tone: badgeCount == 0
                            ? GBadgeTone.neutral
                            : GBadgeTone.primary,
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Prioritas target yang belum dilaporkan',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.labelMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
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
        const SizedBox(height: 12),
        if (stations.isEmpty)
          const _EmptyQueueCard()
        else
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: stations
                .map(
                  (station) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: StationTaskCard(
                      station: station,
                      onTap: () => onStationTap(station),
                    ),
                  ),
                )
                .toList(),
          ),
      ],
    );
  }
}

class _EmptyQueueCard extends StatelessWidget {
  const _EmptyQueueCard();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BentoCard(
      variant: BentoCardVariant.outlined,
      backgroundColor: isDark
          ? colorScheme.surfaceContainerLow
          : colorScheme.surface,
      borderSide: BorderSide(
        color: colorScheme.outlineVariant.withValues(alpha: 0.45),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
      child: Column(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: colorScheme.primaryContainer.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              LucideIcons.circleCheckBig,
              size: 22,
              color: colorScheme.primary,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Semua target sudah dilaporkan',
            textAlign: TextAlign.center,
            style: textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Tidak ada antrian target yang menunggu pelaporan saat ini.',
            textAlign: TextAlign.center,
            style: textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}
