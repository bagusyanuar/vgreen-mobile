import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:vgreen_mobile/features/dashboard/domain/entities/station_task.dart';
import 'package:vgreen_mobile/shared/widgets/bento_card.dart';
import 'package:vgreen_mobile/shared/widgets/g_badge.dart';

/// Card displaying a monitoring/survey station assignment with fleet icons,
/// a left service-type accent border, status badge, and review/action footer.
class StationTaskCard extends StatelessWidget {
  const StationTaskCard({
    required this.station,
    required this.onTap,
    this.expandRevisionNote = false,
    super.key,
  });

  final StationTask station;
  final VoidCallback onTap;
  final bool expandRevisionNote;

  static const Color _carFleetColor = Color(0xFF145DFB);
  static const Color _motorFleetColor = Color(0xFF059669);
  static const List<String> _shortMonths = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  String _formatShortDate(DateTime date) =>
      '${date.day} ${_shortMonths[date.month - 1]}';

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  String _buildPeriodLabel() {
    final start = station.startDate;
    final end = station.endDate ?? station.scheduledDate;
    if (start != null && !_isSameDay(start, end)) {
      return 'Periode ${_formatShortDate(start)} – ${_formatShortDate(end)}';
    }
    return 'Tenggat ${_formatShortDate(end)}';
  }

  ({String label, Color color, Color backgroundColor})? _buildUrgencyMeta(
    ColorScheme colorScheme,
    bool isDark,
  ) {
    if (station.status != StationSurveyStatus.needsSurvey) return null;
    final overdue = station.daysOverdue;
    if (overdue != null && overdue > 0) {
      return (
        label: 'Terlambat $overdue hari',
        color: colorScheme.error,
        backgroundColor: colorScheme.error.withValues(
          alpha: isDark ? 0.22 : 0.10,
        ),
      );
    }

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final end = station.endDate ?? station.scheduledDate;
    final endOnly = DateTime(end.year, end.month, end.day);
    final remaining = endOnly.difference(today).inDays;

    if (overdue == 0 || remaining >= 0) {
      final label = remaining > 0
          ? 'Sisa $remaining hari'
          : (remaining == 0 ? 'Tenggat hari ini' : 'Berjalan');
      return (
        label: label,
        color: remaining == 0 ? const Color(0xFFD97706) : colorScheme.primary,
        backgroundColor:
            (remaining == 0 ? const Color(0xFFD97706) : colorScheme.primary)
                .withValues(alpha: isDark ? 0.20 : 0.10),
      );
    }

    return null;
  }

  String _vehicleLabel(StationVehicleType type) {
    return switch (type) {
      StationVehicleType.car => 'Mobil EV',
      StationVehicleType.motor => 'Motor EV',
      StationVehicleType.hybrid => 'Mobil & Motor EV',
    };
  }

  (String label, GBadgeTone tone, IconData icon) _statusMeta(
    StationSurveyStatus status,
  ) {
    return switch (status) {
      StationSurveyStatus.needsSurvey => (
        'Belum dimonitor',
        GBadgeTone.neutral,
        LucideIcons.circleDashed,
      ),
      StationSurveyStatus.needsRevision => (
        'Revisi',
        GBadgeTone.error,
        LucideIcons.rotateCcw,
      ),
      StationSurveyStatus.pendingReview => (
        'Menunggu',
        GBadgeTone.warning,
        LucideIcons.clock,
      ),
      StationSurveyStatus.approved => (
        'Disetujui',
        GBadgeTone.success,
        LucideIcons.circleCheck,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final isDark = theme.brightness == Brightness.dark;
    final (statusLabel, statusTone, statusIcon) = _statusMeta(station.status);

    final hasRevisionNote =
        station.reviewNote != null && station.reviewNote!.isNotEmpty;
    final isApproved = station.status == StationSurveyStatus.approved;
    final urgencyMeta = _buildUrgencyMeta(colorScheme, isDark);
    final periodLabel = _buildPeriodLabel();
    final supportsCar =
        station.vehicleType == StationVehicleType.car ||
        station.vehicleType == StationVehicleType.hybrid;
    final supportsMotor =
        station.vehicleType == StationVehicleType.motor ||
        station.vehicleType == StationVehicleType.hybrid;

    final sideAccentDecoration = switch (station.vehicleType) {
      StationVehicleType.car => const BoxDecoration(color: _carFleetColor),
      StationVehicleType.motor => const BoxDecoration(color: _motorFleetColor),
      StationVehicleType.hybrid => const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_carFleetColor, _motorFleetColor],
        ),
      ),
    };

    return SizedBox(
      width: double.infinity,
      child: BentoCard(
        variant: BentoCardVariant.elevated,
        backgroundColor: isDark
            ? colorScheme.surfaceContainer
            : colorScheme.surface,
        padding: EdgeInsets.zero,
        borderSide: BorderSide.none,
        shadows: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.24 : 0.055),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
        onTap: onTap,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(width: 4, decoration: sideAccentDecoration),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(14),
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
                          if (supportsCar && supportsMotor)
                            const SizedBox(width: 4),
                          if (supportsMotor)
                            const _SolidFleetIcon(
                              icon: LucideIcons.bike,
                              backgroundColor: _motorFleetColor,
                            ),
                          const SizedBox(width: 8),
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
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 165),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerRight,
                              child: GBadge(
                                label: statusLabel,
                                size: GBadgeSize.small,
                                tone: statusTone,
                                leading: Icon(statusIcon, size: 12),
                              ),
                            ),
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
                              station.address,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(
                            LucideIcons.calendarClock,
                            size: 13,
                            color: colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              periodLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.labelSmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          if (urgencyMeta != null) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: urgencyMeta.backgroundColor,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                urgencyMeta.label,
                                style: textTheme.labelSmall?.copyWith(
                                  color: urgencyMeta.color,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 10.5,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 12),
                      Divider(
                        height: 1,
                        color: colorScheme.outlineVariant.withValues(
                          alpha: 0.3,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        crossAxisAlignment: expandRevisionNote
                            ? CrossAxisAlignment.start
                            : CrossAxisAlignment.center,
                        children: [
                          Padding(
                            padding: EdgeInsets.only(
                              top: expandRevisionNote ? 2 : 0,
                            ),
                            child: Icon(
                              hasRevisionNote
                                  ? LucideIcons.circleAlert
                                  : isApproved
                                  ? LucideIcons.circleCheck
                                  : (station.hasPhotoDocumentation
                                        ? LucideIcons.clock
                                        : LucideIcons.camera),
                              size: 14,
                              color: hasRevisionNote
                                  ? colorScheme.error
                                  : isApproved
                                  ? const Color(0xFF16A34A)
                                  : (station.hasPhotoDocumentation
                                        ? colorScheme.onSurfaceVariant
                                        : colorScheme.primary),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              hasRevisionNote
                                  ? station.reviewNote!
                                  : isApproved
                                  ? 'Monitoring selesai · disetujui admin'
                                  : (station.hasPhotoDocumentation
                                        ? 'Foto lokasi terkirim · menunggu review'
                                        : 'Butuh survey & dokumentasi foto lokasi'),
                              maxLines: expandRevisionNote ? 3 : 1,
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
                ),
              ),
            ],
          ),
        ),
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
