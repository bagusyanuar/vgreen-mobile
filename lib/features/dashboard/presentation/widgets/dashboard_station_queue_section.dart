import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:vgreen_mobile/features/dashboard/domain/entities/station_task.dart';
import 'package:vgreen_mobile/shared/widgets/bento_card.dart';
import 'package:vgreen_mobile/shared/widgets/g_badge.dart';

/// Admin-assigned monitoring schedule section with a 1-month horizontal date
/// slider, filtered task cards for the selected date, and an empty state when
/// no assignments exist on that day.
class DashboardStationQueueSection extends StatefulWidget {
  const DashboardStationQueueSection({
    required this.stations,
    required this.onStationTap,
    required this.onSeeAllTap,
    this.initialDate,
    super.key,
  });

  final List<StationTask> stations;
  final ValueChanged<StationTask> onStationTap;
  final VoidCallback onSeeAllTap;
  final DateTime? initialDate;

  @override
  State<DashboardStationQueueSection> createState() =>
      _DashboardStationQueueSectionState();
}

class _DashboardStationQueueSectionState
    extends State<DashboardStationQueueSection> {
  static const double _dateTileWidth = 54;
  static const double _dateTileGap = 8;

  static const List<String> _monthNames = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  static const List<String> _weekdayNames = [
    'Sen',
    'Sel',
    'Rab',
    'Kam',
    'Jum',
    'Sab',
    'Min',
  ];

  static const List<String> _fullWeekdayNames = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu',
  ];

  static const List<String> _shortMonthNames = [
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

  late DateTime _selectedDate;
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    final now = widget.initialDate ?? DateTime.now();
    _selectedDate = DateTime(now.year, now.month, now.day);
    _scrollController = ScrollController();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToSelectedDate(animate: false);
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToSelectedDate({bool animate = true}) {
    if (!_scrollController.hasClients) return;
    final itemExtent = _dateTileWidth + _dateTileGap;
    final targetOffset = ((_selectedDate.day - 1) * itemExtent - itemExtent)
        .clamp(0.0, _scrollController.position.maxScrollExtent);

    if (animate) {
      _scrollController.animateTo(
        targetOffset,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
      );
    } else {
      _scrollController.jumpTo(targetOffset);
    }
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final daysInMonth = DateTime(
      _selectedDate.year,
      _selectedDate.month + 1,
      0,
    ).day;
    final monthLabel =
        '${_monthNames[_selectedDate.month - 1]} ${_selectedDate.year}';

    final filteredStations = widget.stations
        .where((station) => _isSameDay(station.scheduledDate, _selectedDate))
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Jadwal Monitoring',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.3,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    monthLabel,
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
              onPressed: widget.onSeeAllTap,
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
        SizedBox(
          height: 90,
          child: ListView.separated(
            controller: _scrollController,
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            padding: const EdgeInsets.symmetric(vertical: 4),
            itemCount: daysInMonth,
            separatorBuilder: (_, _) => const SizedBox(width: _dateTileGap),
            itemBuilder: (context, index) {
              final date = DateTime(
                _selectedDate.year,
                _selectedDate.month,
                index + 1,
              );
              final isSelected = _isSameDay(date, _selectedDate);
              final hasTasks = widget.stations.any(
                (station) => _isSameDay(station.scheduledDate, date),
              );

              return _DateSliderTile(
                width: _dateTileWidth,
                dayNumber: '${date.day}',
                weekdayLabel: _weekdayNames[date.weekday - 1],
                isSelected: isSelected,
                hasTasks: hasTasks,
                onTap: () {
                  setState(() => _selectedDate = date);
                  _scrollToSelectedDate();
                },
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  '${_fullWeekdayNames[_selectedDate.weekday - 1]}, ${_selectedDate.day} ${_shortMonthNames[_selectedDate.month - 1]}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              GBadge(
                label: '${filteredStations.length} Titik',
                size: GBadgeSize.small,
                tone: filteredStations.isEmpty
                    ? GBadgeTone.neutral
                    : GBadgeTone.primary,
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 240),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          transitionBuilder: (child, animation) {
            final slideAnimation = Tween<Offset>(
              begin: const Offset(0, 0.04),
              end: Offset.zero,
            ).animate(animation);
            return FadeTransition(
              opacity: animation,
              child: SlideTransition(position: slideAnimation, child: child),
            );
          },
          child: filteredStations.isEmpty
              ? _EmptyScheduleCard(key: ValueKey('empty-$_selectedDate'))
              : Column(
                  key: ValueKey('list-$_selectedDate'),
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: filteredStations
                      .map(
                        (station) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _StationTaskCard(
                            station: station,
                            onTap: () => widget.onStationTap(station),
                          ),
                        ),
                      )
                      .toList(),
                ),
        ),
      ],
    );
  }
}

class _DateSliderTile extends StatelessWidget {
  const _DateSliderTile({
    required this.width,
    required this.dayNumber,
    required this.weekdayLabel,
    required this.isSelected,
    required this.hasTasks,
    required this.onTap,
  });

  final double width;
  final String dayNumber;
  final String weekdayLabel;
  final bool isSelected;
  final bool hasTasks;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final isDark = theme.brightness == Brightness.dark;
    const tileRadius = 16.0;

    final backgroundColor = isSelected
        ? colorScheme.primary
        : (isDark ? colorScheme.surfaceContainer : colorScheme.surface);
    final dayColor = isSelected ? colorScheme.onPrimary : colorScheme.onSurface;
    final weekdayColor = isSelected
        ? colorScheme.onPrimary.withValues(alpha: 0.85)
        : colorScheme.onSurfaceVariant;
    final dotColor = isSelected ? colorScheme.onPrimary : colorScheme.primary;

    return SizedBox(
      width: width,
      child: AnimatedScale(
        scale: isSelected ? 1.03 : 1.0,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutBack,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(tileRadius),
            boxShadow: [
              BoxShadow(
                color: isSelected
                    ? colorScheme.primary.withValues(
                        alpha: isDark ? 0.36 : 0.24,
                      )
                    : Colors.black.withValues(alpha: isDark ? 0.24 : 0.055),
                blurRadius: isSelected ? 14 : 12,
                offset: Offset(0, isSelected ? 5 : 4),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(tileRadius),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(tileRadius),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 10,
                  horizontal: 4,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 200),
                      curve: Curves.easeOutCubic,
                      style: (textTheme.titleMedium ?? const TextStyle())
                          .copyWith(
                            fontWeight: FontWeight.w700,
                            color: dayColor,
                            height: 1.1,
                          ),
                      child: Text(dayNumber, maxLines: 1),
                    ),
                    const SizedBox(height: 4),
                    AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 200),
                      curve: Curves.easeOutCubic,
                      style: (textTheme.labelSmall ?? const TextStyle())
                          .copyWith(
                            fontWeight: isSelected
                                ? FontWeight.w600
                                : FontWeight.w500,
                            color: weekdayColor,
                          ),
                      child: Text(weekdayLabel, maxLines: 1),
                    ),
                    const SizedBox(height: 5),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 5,
                      height: 5,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: hasTasks ? dotColor : Colors.transparent,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyScheduleCard extends StatelessWidget {
  const _EmptyScheduleCard({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final isDark = theme.brightness == Brightness.dark;

    return SizedBox(
      width: double.infinity,
      child: BentoCard(
        variant: BentoCardVariant.elevated,
        backgroundColor: isDark
            ? colorScheme.surfaceContainer
            : colorScheme.surface,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        borderSide: BorderSide.none,
        shadows: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.24 : 0.04),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: colorScheme.primary.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Icon(
                  LucideIcons.calendarOff,
                  size: 22,
                  color: colorScheme.primary,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Tidak ada jadwal monitoring',
                textAlign: TextAlign.center,
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Belum ada penugasan survey untuk tanggal ini.',
                textAlign: TextAlign.center,
                style: textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StationTaskCard extends StatelessWidget {
  const _StationTaskCard({required this.station, required this.onTap});

  final StationTask station;
  final VoidCallback onTap;

  static const Color _carFleetColor = Color(0xFF145DFB);
  static const Color _motorFleetColor = Color(0xFF059669);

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
                        color: colorScheme.outlineVariant.withValues(
                          alpha: 0.3,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Icon(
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
