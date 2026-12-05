import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:vgreen_mobile/core/theme/bento_tokens.dart';
import 'package:vgreen_mobile/features/dashboard/domain/entities/station_task.dart';
import 'package:vgreen_mobile/shared/widgets/bento_card.dart';

/// Asymmetric 1x2 + 1x1 Bento mosaic summarizing station pipeline counts:
/// Needs Survey, Needs Revision, and Pending Admin Review.
class DashboardStatusBentoSection extends StatelessWidget {
  const DashboardStatusBentoSection({
    required this.summary,
    required this.onNeedsSurveyTap,
    required this.onNeedsRevisionTap,
    required this.onPendingReviewTap,
    super.key,
  });

  final DashboardSummary summary;
  final VoidCallback onNeedsSurveyTap;
  final VoidCallback onNeedsRevisionTap;
  final VoidCallback onPendingReviewTap;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _NeedsSurveyTile(
              count: summary.needsSurveyCount,
              newTodayCount: summary.newFromAdminCount,
              upcomingCodes: summary.upcomingStationCodes,
              onTap: onNeedsSurveyTap,
            ),
          ),
          const SizedBox(width: BentoTokens.gridGap),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _CompactMetricTile(
                    label: 'Perlu Revisi',
                    count: summary.needsRevisionCount,
                    caption: 'butuh foto ulang',
                    dotColor: Theme.of(context).colorScheme.error,
                    countColor: Theme.of(context).colorScheme.error,
                    onTap: onNeedsRevisionTap,
                  ),
                ),
                const SizedBox(height: BentoTokens.gridGap),
                Expanded(
                  child: _CompactMetricTile(
                    label: 'Review Admin',
                    count: summary.pendingReviewCount,
                    caption: 'sudah disubmit',
                    dotColor: const Color(0xFFD97706),
                    countColor: Theme.of(context).colorScheme.onSurface,
                    onTap: onPendingReviewTap,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NeedsSurveyTile extends StatelessWidget {
  const _NeedsSurveyTile({
    required this.count,
    required this.newTodayCount,
    required this.upcomingCodes,
    required this.onTap,
  });

  final int count;
  final int newTodayCount;
  final List<String> upcomingCodes;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final isDark = theme.brightness == Brightness.dark;

    return BentoCard(
      variant: BentoCardVariant.elevated,
      backgroundColor: isDark
          ? colorScheme.surfaceContainer
          : colorScheme.surfaceContainerLow,
      borderSide: BorderSide.none,
      shadows: [
        BoxShadow(
          color: Colors.black.withValues(alpha: isDark ? 0.24 : 0.05),
          blurRadius: 18,
          offset: const Offset(0, 6),
        ),
      ],
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                width: 24,
                height: 4,
                decoration: BoxDecoration(
                  color: colorScheme.primary,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              const Spacer(),
              Icon(
                LucideIcons.arrowUpRight,
                size: 16,
                color: colorScheme.onSurfaceVariant,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            '$count',
            style: textTheme.displaySmall?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: -1.4,
              color: colorScheme.primary,
              height: 1.0,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Perlu Survey',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '$newTodayCount baru dari Admin',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          if (upcomingCodes.isNotEmpty) ...[
            const SizedBox(height: 14),
            ...upcomingCodes
                .take(2)
                .map(
                  (code) => Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: colorScheme.surface,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        code,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.labelSmall?.copyWith(
                          color: colorScheme.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
          ],
        ],
      ),
    );
  }
}

class _CompactMetricTile extends StatelessWidget {
  const _CompactMetricTile({
    required this.label,
    required this.count,
    required this.caption,
    required this.dotColor,
    required this.countColor,
    required this.onTap,
  });

  final String label;
  final int count;
  final String caption;
  final Color dotColor;
  final Color countColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final isDark = theme.brightness == Brightness.dark;

    return BentoCard(
      variant: BentoCardVariant.elevated,
      backgroundColor: isDark
          ? colorScheme.surfaceContainer
          : colorScheme.surface,
      borderSide: BorderSide.none,
      shadows: [
        BoxShadow(
          color: Colors.black.withValues(alpha: isDark ? 0.24 : 0.05),
          blurRadius: 18,
          offset: const Offset(0, 6),
        ),
      ],
      padding: const EdgeInsets.all(14),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.labelMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Icon(
                LucideIcons.chevronRight,
                size: 15,
                color: colorScheme.onSurfaceVariant,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                '$count',
                style: textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.6,
                  color: countColor,
                  height: 1.0,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  caption,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
