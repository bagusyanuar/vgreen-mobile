import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:vgreen_mobile/features/dashboard/domain/entities/station_task.dart';
import 'package:vgreen_mobile/shared/widgets/bento_card.dart';
import 'package:vgreen_mobile/shared/widgets/g_badge.dart';
import 'package:vgreen_mobile/shared/widgets/g_button.dart';

/// Editorial field-assignment hero card displaying survey completion progress,
/// nearest admin-assigned station, and quick survey/map actions.
class DashboardHeroSection extends StatelessWidget {
  const DashboardHeroSection({
    required this.summary,
    required this.onStartSurvey,
    required this.onOpenMap,
    super.key,
  });

  final DashboardSummary summary;
  final VoidCallback onStartSurvey;
  final VoidCallback onOpenMap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final isDark = theme.brightness == Brightness.dark;
    final progress = summary.totalAssignedCount > 0
        ? (summary.completedCount / summary.totalAssignedCount).clamp(0.0, 1.0)
        : 0.0;

    return BentoCard(
      variant: BentoCardVariant.elevated,
      backgroundColor: isDark
          ? colorScheme.surfaceContainer
          : colorScheme.surface,
      borderSide: BorderSide.none,
      shadows: [
        BoxShadow(
          color: Colors.black.withValues(alpha: isDark ? 0.26 : 0.06),
          blurRadius: 22,
          offset: const Offset(0, 6),
        ),
      ],
      padding: EdgeInsets.zero,
      child: Stack(
        children: [
          Positioned(
            top: 0,
            right: 0,
            bottom: 0,
            width: 170,
            child: IgnorePointer(
              child: CustomPaint(
                painter: _CoordinateGridPainter(color: colorScheme.primary),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'PENUGASAN AKTIF',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.labelSmall?.copyWith(
                          letterSpacing: 0.9,
                          fontWeight: FontWeight.w600,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    GBadge(
                      label: '${summary.newFromAdminCount} Baru dari Admin',
                      size: GBadgeSize.small,
                      tone: GBadgeTone.primary,
                      showDot: true,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      '${summary.completedCount}',
                      style: textTheme.displaySmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: -1.2,
                        color: colorScheme.onSurface,
                        height: 1.0,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        '/ ${summary.totalAssignedCount} stasiun selesai disurvei',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 6,
                    backgroundColor: colorScheme.surfaceContainerHighest,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      colorScheme.primary,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Divider(
                  height: 1,
                  color: colorScheme.outlineVariant.withValues(alpha: 0.35),
                ),
                const SizedBox(height: 14),
                Text(
                  'Prioritas terdekat',
                  style: textTheme.labelSmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${summary.priorityStation.name} · ${summary.priorityStation.distanceLabel}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: GButton(
                        label: 'Mulai Survey',
                        size: GButtonSize.medium,
                        leading: const Icon(LucideIcons.camera, size: 17),
                        onPressed: onStartSurvey,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: GButton(
                        label: 'Peta',
                        variant: GButtonVariant.outlined,
                        size: GButtonSize.medium,
                        leading: const Icon(LucideIcons.mapPin, size: 17),
                        onPressed: onOpenMap,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CoordinateGridPainter extends CustomPainter {
  const _CoordinateGridPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = color.withValues(alpha: 0.055)
      ..strokeWidth = 1;

    const step = 22.0;
    for (double x = step; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height * 0.72), gridPaint);
    }
    for (double y = step; y < size.height * 0.72; y += step) {
      canvas.drawLine(Offset(20, y), Offset(size.width, y), gridPaint);
    }

    final center = Offset(size.width - 36, 46);
    final ringPaint = Paint()
      ..color = color.withValues(alpha: 0.09)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    canvas.drawCircle(center, 16, ringPaint);
    canvas.drawCircle(center, 28, ringPaint);
    canvas.drawCircle(
      center,
      4,
      Paint()..color = color.withValues(alpha: 0.14),
    );
  }

  @override
  bool shouldRepaint(covariant _CoordinateGridPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
