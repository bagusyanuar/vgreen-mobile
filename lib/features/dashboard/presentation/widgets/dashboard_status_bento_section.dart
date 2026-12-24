import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:vgreen_mobile/core/theme/bento_tokens.dart';
import 'package:vgreen_mobile/features/dashboard/domain/entities/station_task.dart';
import 'package:vgreen_mobile/shared/widgets/bento_card.dart';

/// Station population Bento section: 1 full-width Total Stasiun card with a
/// proportional 3-status bar, plus 3 compact tiles for Live, In Progress,
/// and On Hold.
class DashboardStatusBentoSection extends StatelessWidget {
  const DashboardStatusBentoSection({
    required this.summary,
    required this.onTotalStationsTap,
    required this.onLiveTap,
    required this.onInProgressTap,
    required this.onSurveyTap,
    super.key,
  });

  final DashboardSummary summary;
  final VoidCallback onTotalStationsTap;
  final VoidCallback onLiveTap;
  final VoidCallback onInProgressTap;
  final VoidCallback onSurveyTap;

  static const Color _liveColor = Color(0xFF10B981);
  static const Color _inProgressColor = Color(0xFFD97706);

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _TotalStationsTile(
          totalCount: summary.totalStationsCount,
          liveCount: summary.liveStationsCount,
          inProgressCount: summary.inProgressStationsCount,
          surveyCount: summary.surveyStationsCount,
          liveColor: _liveColor,
          inProgressColor: _inProgressColor,
          surveyColor: colorScheme.error,
          onTap: onTotalStationsTap,
        ),
        const SizedBox(height: BentoTokens.gridGap),
        Row(
          children: [
            Expanded(
              child: _StatusCountTile(
                label: 'Go Live',
                count: summary.liveStationsCount,
                dotColor: _liveColor,
                onTap: onLiveTap,
              ),
            ),
            const SizedBox(width: BentoTokens.gridGap),
            Expanded(
              child: _StatusCountTile(
                label: 'On Progress',
                count: summary.inProgressStationsCount,
                dotColor: _inProgressColor,
                onTap: onInProgressTap,
              ),
            ),
            const SizedBox(width: BentoTokens.gridGap),
            Expanded(
              child: _StatusCountTile(
                label: 'On Hold',
                count: summary.surveyStationsCount,
                dotColor: colorScheme.error,
                onTap: onSurveyTap,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _TotalStationsTile extends StatelessWidget {
  const _TotalStationsTile({
    required this.totalCount,
    required this.liveCount,
    required this.inProgressCount,
    required this.surveyCount,
    required this.liveColor,
    required this.inProgressColor,
    required this.surveyColor,
    required this.onTap,
  });

  final int totalCount;
  final int liveCount;
  final int inProgressCount;
  final int surveyCount;
  final Color liveColor;
  final Color inProgressColor;
  final Color surveyColor;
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
      padding: const EdgeInsets.all(16),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: colorScheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: Icon(
                  LucideIcons.zap,
                  size: 19,
                  color: colorScheme.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Total Stasiun',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Rekap seluruh titik charging terdaftar',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '$totalCount',
                style: textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -1.0,
                  color: colorScheme.primary,
                  height: 1.0,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _SegmentedStatusBar(
            liveCount: liveCount,
            inProgressCount: inProgressCount,
            surveyCount: surveyCount,
            liveColor: liveColor,
            inProgressColor: inProgressColor,
            surveyColor: surveyColor,
          ),
        ],
      ),
    );
  }
}

class _SegmentedStatusBar extends StatelessWidget {
  const _SegmentedStatusBar({
    required this.liveCount,
    required this.inProgressCount,
    required this.surveyCount,
    required this.liveColor,
    required this.inProgressColor,
    required this.surveyColor,
  });

  final int liveCount;
  final int inProgressCount;
  final int surveyCount;
  final Color liveColor;
  final Color inProgressColor;
  final Color surveyColor;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final total = liveCount + inProgressCount + surveyCount;

    if (total <= 0) {
      return Container(
        height: 6,
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(999),
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: SizedBox(
        height: 6,
        child: Row(
          children: [
            if (liveCount > 0)
              Expanded(
                flex: liveCount,
                child: ColoredBox(
                  color: liveColor,
                  child: const SizedBox.expand(),
                ),
              ),
            if (inProgressCount > 0)
              Expanded(
                flex: inProgressCount,
                child: ColoredBox(
                  color: inProgressColor,
                  child: const SizedBox.expand(),
                ),
              ),
            if (surveyCount > 0)
              Expanded(
                flex: surveyCount,
                child: ColoredBox(
                  color: surveyColor,
                  child: const SizedBox.expand(),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _StatusCountTile extends StatelessWidget {
  const _StatusCountTile({
    required this.label,
    required this.count,
    required this.dotColor,
    required this.onTap,
  });

  final String label;
  final int count;
  final Color dotColor;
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
      padding: EdgeInsets.zero,
      onTap: onTap,
      child: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.transparent,
                      dotColor.withValues(alpha: isDark ? 0.12 : 0.07),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            right: -14,
            bottom: -16,
            child: IgnorePointer(
              child: Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: dotColor.withValues(alpha: isDark ? 0.22 : 0.14),
                    width: 1.5,
                  ),
                ),
                alignment: Alignment.center,
                child: Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: dotColor.withValues(alpha: isDark ? 0.16 : 0.1),
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    _PulsingStatusDot(color: dotColor),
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
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  '$count',
                  style: textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.6,
                    color: colorScheme.onSurface,
                    height: 1.0,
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

class _PulsingStatusDot extends StatefulWidget {
  const _PulsingStatusDot({required this.color});

  final Color color;

  @override
  State<_PulsingStatusDot> createState() => _PulsingStatusDotState();
}

class _PulsingStatusDotState extends State<_PulsingStatusDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;
  late final Animation<double> _opacity;

  static bool get _isTestEnvironment =>
      WidgetsBinding.instance.runtimeType.toString().contains('Test');

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );
    _scale = Tween<double>(
      begin: 1.0,
      end: 2.1,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    _opacity = Tween<double>(
      begin: 0.45,
      end: 0.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    if (!_isTestEnvironment) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 14,
      height: 14,
      child: Stack(
        alignment: Alignment.center,
        children: [
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return Transform.scale(
                scale: _scale.value,
                child: Opacity(opacity: _opacity.value, child: child),
              );
            },
            child: Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: widget.color,
                shape: BoxShape.circle,
              ),
            ),
          ),
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: widget.color,
              shape: BoxShape.circle,
            ),
          ),
        ],
      ),
    );
  }
}
