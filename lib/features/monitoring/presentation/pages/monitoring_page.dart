import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:vgreen_mobile/core/theme/bento_tokens.dart';
import 'package:vgreen_mobile/features/dashboard/domain/entities/schedule_session.dart';
import 'package:vgreen_mobile/features/dashboard/domain/entities/station_task.dart';
import 'package:vgreen_mobile/features/dashboard/presentation/widgets/dashboard_loading_skeleton.dart';
import 'package:vgreen_mobile/features/dashboard/presentation/widgets/station_task_card.dart';
import 'package:vgreen_mobile/features/monitoring/presentation/pages/monitoring_detail_page.dart';
import 'package:vgreen_mobile/features/monitoring/presentation/providers/monitoring_providers.dart';
import 'package:vgreen_mobile/features/stations/presentation/widgets/stations_top_bar.dart';
import 'package:vgreen_mobile/shared/widgets/bento_card.dart';
import 'package:vgreen_mobile/shared/widgets/g_badge.dart';
import 'package:vgreen_mobile/shared/widgets/g_button.dart';
import 'package:vgreen_mobile/shared/widgets/g_chip.dart';
import 'package:vgreen_mobile/shared/widgets/g_text_field.dart';

/// Full-screen monitoring schedule workspace without bottom navigation bar.
///
/// Supports search, status filtering (`Belum dimonitor`, `Menunggu`, `Revisi`,
/// `Disetujui`), cross-month navigation, and date-grouped schedule cards.
class MonitoringPage extends ConsumerStatefulWidget {
  const MonitoringPage({
    this.stations,
    this.initialMonth,
    this.initialStatus,
    super.key,
  });

  final List<StationTask>? stations;
  final DateTime? initialMonth;
  final StationSurveyStatus? initialStatus;

  @override
  ConsumerState<MonitoringPage> createState() => _MonitoringPageState();
}

class _MonitoringPageState extends ConsumerState<MonitoringPage> {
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

  static const List<String> _shortWeekdayNames = [
    'Sen',
    'Sel',
    'Rab',
    'Kam',
    'Jum',
    'Sab',
    'Min',
  ];

  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  Timer? _searchDebounce;
  String _searchQuery = '';
  StationSurveyStatus? _selectedStatus;
  late DateTime _selectedMonth;
  DateTimeRange? _selectedDateRange;
  ScheduleSessionsQuery? _activeSessionQuery;

  @override
  void initState() {
    super.initState();
    final seed = widget.initialMonth ?? DateTime.now();
    _selectedMonth = DateTime(seed.year, seed.month);
    _selectedStatus = widget.initialStatus;
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    final query = _activeSessionQuery;
    if (widget.stations != null ||
        query == null ||
        !_scrollController.hasClients) {
      return;
    }
    if (_scrollController.position.extentAfter < 300) {
      unawaited(
        ref.read(scheduleSessionsFeedProvider(query).notifier).loadMore(),
      );
    }
  }

  void _changeMonth(int delta) {
    setState(() {
      _selectedMonth = DateTime(
        _selectedMonth.year,
        _selectedMonth.month + delta,
      );
    });
  }

  ScheduleDateRange get _activeRange {
    final range = _selectedDateRange;
    if (range != null) {
      return ScheduleDateRange(from: range.start, to: range.end);
    }
    return ScheduleDateRange.forMonth(_selectedMonth);
  }

  void _resetFilters() {
    _searchController.clear();
    setState(() {
      _searchQuery = '';
      _selectedStatus = null;
      _selectedDateRange = null;
    });
  }

  DateTime _dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  String _formatShortDate(DateTime date) =>
      '${date.day} ${_shortMonthNames[date.month - 1]}';

  String _formatRangeLabel(DateTimeRange range) {
    final start = _dateOnly(range.start);
    final end = _dateOnly(range.end);
    if (start == end) {
      return '${_formatShortDate(start)} ${start.year}';
    }
    if (start.year == end.year && start.month == end.month) {
      return '${start.day}–${end.day} ${_shortMonthNames[end.month - 1]} ${end.year}';
    }
    return '${_formatShortDate(start)} – ${_formatShortDate(end)}';
  }

  Future<void> _openDateFilterSheet() async {
    final now = DateTime.now();
    final today = _dateOnly(now);

    final action = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        final colorScheme = Theme.of(sheetContext).colorScheme;
        final textTheme = Theme.of(sheetContext).textTheme;

        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Filter Rentang Tanggal',
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Pilih rentang cepat atau tentukan tanggal custom.',
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 14),
                ListTile(
                  leading: Icon(
                    LucideIcons.calendarCheck,
                    color: colorScheme.primary,
                  ),
                  title: const Text('Hari Ini'),
                  subtitle: Text(_formatShortDate(today)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  onTap: () => Navigator.of(sheetContext).pop('today'),
                ),
                ListTile(
                  leading: Icon(
                    LucideIcons.calendarDays,
                    color: colorScheme.primary,
                  ),
                  title: const Text('7 Hari ke Depan'),
                  subtitle: Text(
                    '${_formatShortDate(today)} – ${_formatShortDate(today.add(const Duration(days: 6)))}',
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  onTap: () => Navigator.of(sheetContext).pop('next7'),
                ),
                ListTile(
                  leading: Icon(
                    LucideIcons.calendar,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  title: const Text('Bulan Ini (Semua Tanggal)'),
                  subtitle: Text(
                    '${_monthNames[today.month - 1]} ${today.year}',
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  onTap: () => Navigator.of(sheetContext).pop('thisMonth'),
                ),
                const Divider(height: 16),
                GButton(
                  label: 'Pilih Rentang Tanggal',
                  leading: const Icon(LucideIcons.calendarRange, size: 18),
                  onPressed: () => Navigator.of(sheetContext).pop('custom'),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (!mounted || action == null) return;

    if (action == 'today') {
      setState(() {
        _selectedDateRange = DateTimeRange(start: today, end: today);
      });
      return;
    }

    if (action == 'next7') {
      setState(() {
        _selectedDateRange = DateTimeRange(
          start: today,
          end: today.add(const Duration(days: 6)),
        );
      });
      return;
    }

    if (action == 'thisMonth') {
      setState(() {
        _selectedDateRange = null;
        _selectedMonth = DateTime(today.year, today.month);
      });
      return;
    }

    if (action == 'custom') {
      final picked = await showDateRangePicker(
        context: context,
        firstDate: DateTime(today.year - 1),
        lastDate: DateTime(today.year + 2),
        initialDateRange: _selectedDateRange,
        helpText: 'Pilih Rentang Tanggal',
        saveText: 'Terapkan',
        cancelText: 'Batal',
      );
      if (!mounted || picked == null) return;
      final candidate = ScheduleDateRange(from: picked.start, to: picked.end);
      if (candidate.exceedsMaxDays) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Rentang tanggal maksimal ${ScheduleDateRange.maxDays} hari.',
            ),
          ),
        );
        return;
      }
      setState(() {
        _selectedDateRange = DateTimeRange(
          start: candidate.from,
          end: candidate.to,
        );
      });
    }
  }

  void _openStationPreview(StationTask station) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MonitoringDetailPage(station: station),
      ),
    );
  }

  List<StationTask> _filterByPeriodAndSearch(List<StationTask> source) {
    final normalizedQuery = _searchQuery.trim().toLowerCase();
    return source
        .where((task) {
          if (_selectedDateRange != null) {
            final taskDate = _dateOnly(task.scheduledDate);
            final start = _dateOnly(_selectedDateRange!.start);
            final end = _dateOnly(_selectedDateRange!.end);
            if (taskDate.isBefore(start) || taskDate.isAfter(end)) {
              return false;
            }
          } else if (task.scheduledDate.year != _selectedMonth.year ||
              task.scheduledDate.month != _selectedMonth.month) {
            return false;
          }
          if (normalizedQuery.isEmpty) return true;
          return task.name.toLowerCase().contains(normalizedQuery) ||
              task.code.toLowerCase().contains(normalizedQuery) ||
              task.address.toLowerCase().contains(normalizedQuery);
        })
        .toList(growable: false);
  }

  List<StationTask> _filterByStatus(List<StationTask> source) {
    if (_selectedStatus == null) return source;
    return source
        .where((task) => task.status == _selectedStatus)
        .toList(growable: false);
  }

  List<({DateTime date, List<StationTask> tasks})> _groupByDate(
    List<StationTask> tasks,
  ) {
    final grouped = <DateTime, List<StationTask>>{};
    for (final task in tasks) {
      final dateKey = DateTime(
        task.scheduledDate.year,
        task.scheduledDate.month,
        task.scheduledDate.day,
      );
      grouped.putIfAbsent(dateKey, () => []).add(task);
    }

    final sortedKeys = grouped.keys.toList()..sort();
    return sortedKeys
        .map((date) => (date: date, tasks: grouped[date]!))
        .toList(growable: false);
  }

  String _formatGroupHeader(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final diffDays = date.difference(today).inDays;

    final shortDate =
        '${_shortWeekdayNames[date.weekday - 1]}, ${date.day} ${_shortMonthNames[date.month - 1]}';
    if (diffDays == 0) return 'Hari Ini · $shortDate';
    if (diffDays == 1) return 'Besok · $shortDate';
    if (diffDays == -1) return 'Kemarin · $shortDate';
    return shortDate;
  }

  ScheduleSessionStatus? _mapToSessionStatus(StationSurveyStatus? status) {
    return switch (status) {
      null => null,
      StationSurveyStatus.needsSurvey => ScheduleSessionStatus.waiting,
      StationSurveyStatus.pendingReview => ScheduleSessionStatus.pendingReview,
      StationSurveyStatus.needsRevision =>
        ScheduleSessionStatus.revisionRequired,
      StationSurveyStatus.approved => ScheduleSessionStatus.approved,
    };
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final activeRange = _activeRange;
    final sessionQuery = ScheduleSessionsQuery(
      status: _mapToSessionStatus(_selectedStatus),
      search: _searchQuery.trim(),
      from: activeRange.from,
      to: activeRange.to,
      perPage: 20,
    );
    _activeSessionQuery = sessionQuery;
    final AsyncValue<ScheduleSessionPage?> sessionsState =
        widget.stations != null
        ? const AsyncData<ScheduleSessionPage?>(null)
        : ref
              .watch(scheduleSessionsFeedProvider(sessionQuery))
              .whenData(
                (feed) => ScheduleSessionPage(
                  items: feed.items,
                  counts: feed.counts,
                  page: feed.currentPage,
                  totalPages: feed.totalPages,
                  total: feed.total,
                ),
              );
    final feedState = widget.stations != null
        ? null
        : ref.watch(scheduleSessionsFeedProvider(sessionQuery)).asData?.value;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            StationsTopBar(
              title: 'Jadwal Monitoring',
              onBack: () => Navigator.of(context).pop(),
            ),
            Expanded(
              child: _buildBody(
                context,
                sessionsState: sessionsState,
                feedState: feedState,
                sessionQuery: sessionQuery,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context, {
    required AsyncValue<ScheduleSessionPage?> sessionsState,
    required ScheduleSessionsFeedState? feedState,
    required ScheduleSessionsQuery sessionQuery,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final previewStations = widget.stations;
    final sessionPage = sessionsState.asData?.value;
    final hasData = previewStations != null || sessionPage != null;

    final previewPeriodAndSearch = previewStations != null
        ? _filterByPeriodAndSearch(previewStations)
        : const <StationTask>[];
    final filteredTasks = previewStations != null
        ? _filterByStatus(previewPeriodAndSearch)
        : (sessionPage?.items
                  .map((item) => item.task)
                  .toList(growable: false) ??
              const <StationTask>[]);
    final groupedTasks = hasData
        ? _groupByDate(filteredTasks)
        : const <({DateTime date, List<StationTask> tasks})>[];

    final allCount = previewStations != null
        ? previewPeriodAndSearch.length
        : sessionPage?.counts.all;
    final needsSurveyCount = previewStations != null
        ? previewPeriodAndSearch
              .where((s) => s.status == StationSurveyStatus.needsSurvey)
              .length
        : sessionPage?.counts.waiting;
    final pendingCount = previewStations != null
        ? previewPeriodAndSearch
              .where((s) => s.status == StationSurveyStatus.pendingReview)
              .length
        : sessionPage?.counts.pendingReview;
    final revisionCount = previewStations != null
        ? previewPeriodAndSearch
              .where((s) => s.status == StationSurveyStatus.needsRevision)
              .length
        : sessionPage?.counts.revisionRequired;
    final approvedCount = previewStations != null
        ? previewPeriodAndSearch
              .where((s) => s.status == StationSurveyStatus.approved)
              .length
        : sessionPage?.counts.approved;

    final monthLabel =
        '${_monthNames[_selectedMonth.month - 1]} ${_selectedMonth.year}';
    final hasSearchOrStatusFilter =
        _searchQuery.trim().isNotEmpty || _selectedStatus != null;
    final hasActiveFilters =
        hasSearchOrStatusFilter || _selectedDateRange != null;

    Future<void> onRefresh() async {
      if (widget.stations == null) {
        ref.invalidate(scheduleSessionsFeedProvider(sessionQuery));
        await ref.read(scheduleSessionsFeedProvider(sessionQuery).future);
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            BentoTokens.screenPadding,
            6,
            BentoTokens.screenPadding,
            10,
          ),
          child: Row(
            children: [
              Expanded(
                child: GTextField(
                  controller: _searchController,
                  hint: 'Cari nama, kode ST, atau lokasi...',
                  variant: GTextFieldVariant.tonal,
                  size: GTextFieldSize.medium,
                  borderColor: Colors.transparent,
                  borderRadius: 12,
                  textInputAction: TextInputAction.search,
                  prefixIcon: const Icon(LucideIcons.search),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          tooltip: 'Hapus pencarian',
                          onPressed: () {
                            _searchDebounce?.cancel();
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                          },
                          icon: const Icon(LucideIcons.x, size: 18),
                        )
                      : null,
                  onChanged: (value) {
                    _searchDebounce?.cancel();
                    if (widget.stations != null) {
                      setState(() => _searchQuery = value);
                      return;
                    }
                    _searchDebounce = Timer(
                      const Duration(milliseconds: 350),
                      () {
                        if (mounted) setState(() => _searchQuery = value);
                      },
                    );
                  },
                ),
              ),
              const SizedBox(width: 10),
              _DateFilterButton(
                hasActiveRange: _selectedDateRange != null,
                onTap: _openDateFilterSheet,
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
                count: allCount,
                variant: GChipVariant.solid,
                tone: GChipTone.primary,
                backgroundColor: colorScheme.surfaceContainerLow,
                selected: _selectedStatus == null,
                onSelected: (_) => setState(() => _selectedStatus = null),
              ),
              const SizedBox(width: 8),
              GChip(
                label: 'Belum dimonitor',
                count: needsSurveyCount,
                showDot: true,
                variant: GChipVariant.solid,
                tone: GChipTone.primary,
                backgroundColor: colorScheme.surfaceContainerLow,
                selected: _selectedStatus == StationSurveyStatus.needsSurvey,
                onSelected: (_) => setState(() {
                  _selectedStatus =
                      _selectedStatus == StationSurveyStatus.needsSurvey
                      ? null
                      : StationSurveyStatus.needsSurvey;
                }),
              ),
              const SizedBox(width: 8),
              GChip(
                label: 'Belum direview',
                count: pendingCount,
                showDot: true,
                variant: GChipVariant.solid,
                tone: GChipTone.warning,
                backgroundColor: colorScheme.surfaceContainerLow,
                selected: _selectedStatus == StationSurveyStatus.pendingReview,
                onSelected: (_) => setState(() {
                  _selectedStatus =
                      _selectedStatus == StationSurveyStatus.pendingReview
                      ? null
                      : StationSurveyStatus.pendingReview;
                }),
              ),
              const SizedBox(width: 8),
              GChip(
                label: 'Revisi',
                count: revisionCount,
                showDot: true,
                variant: GChipVariant.solid,
                tone: GChipTone.error,
                backgroundColor: colorScheme.surfaceContainerLow,
                selected: _selectedStatus == StationSurveyStatus.needsRevision,
                onSelected: (_) => setState(() {
                  _selectedStatus =
                      _selectedStatus == StationSurveyStatus.needsRevision
                      ? null
                      : StationSurveyStatus.needsRevision;
                }),
              ),
              const SizedBox(width: 8),
              GChip(
                label: 'Disetujui',
                count: approvedCount,
                showDot: true,
                variant: GChipVariant.solid,
                tone: GChipTone.success,
                backgroundColor: colorScheme.surfaceContainerLow,
                selected: _selectedStatus == StationSurveyStatus.approved,
                onSelected: (_) => setState(() {
                  _selectedStatus =
                      _selectedStatus == StationSurveyStatus.approved
                      ? null
                      : StationSurveyStatus.approved;
                }),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            BentoTokens.screenPadding,
            2,
            BentoTokens.screenPadding,
            10,
          ),
          child: Row(
            children: [
              Expanded(
                child: _selectedDateRange != null
                    ? Align(
                        alignment: Alignment.centerLeft,
                        child: GChip(
                          label: _formatRangeLabel(_selectedDateRange!),
                          variant: GChipVariant.tonal,
                          tone: GChipTone.primary,
                          size: GChipSize.small,
                          selected: true,
                          showCheckmark: false,
                          deleteTooltip: 'Hapus filter tanggal',
                          onDeleted: () =>
                              setState(() => _selectedDateRange = null),
                          onTap: _openDateFilterSheet,
                        ),
                      )
                    : Row(
                        children: [
                          _MonthNavButton(
                            icon: LucideIcons.chevronLeft,
                            tooltip: 'Bulan sebelumnya',
                            onTap: () => _changeMonth(-1),
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              monthLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: colorScheme.onSurface,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          _MonthNavButton(
                            icon: LucideIcons.chevronRight,
                            tooltip: 'Bulan berikutnya',
                            onTap: () => _changeMonth(1),
                          ),
                        ],
                      ),
              ),
              if (hasData) ...[
                const SizedBox(width: 8),
                GBadge(
                  label: '${filteredTasks.length} Titik',
                  size: GBadgeSize.small,
                  tone: filteredTasks.isEmpty
                      ? GBadgeTone.neutral
                      : GBadgeTone.primary,
                ),
              ],
            ],
          ),
        ),
        Expanded(
          child: sessionsState.when(
            skipLoadingOnRefresh: false,
            loading: () => const _MonitoringListSkeleton(),
            error: (_, _) => RefreshIndicator(
              onRefresh: onRefresh,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(
                  BentoTokens.screenPadding,
                  12,
                  BentoTokens.screenPadding,
                  32,
                ),
                children: [
                  DashboardErrorView(
                    onRetry: () => ref.invalidate(
                      scheduleSessionsFeedProvider(sessionQuery),
                    ),
                  ),
                ],
              ),
            ),
            data: (_) => RefreshIndicator(
              onRefresh: onRefresh,
              child: groupedTasks.isEmpty
                  ? ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(
                        BentoTokens.screenPadding,
                        12,
                        BentoTokens.screenPadding,
                        32,
                      ),
                      children: [
                        _MonitoringEmptyState(
                          hasActiveFilters: hasActiveFilters,
                          hasSearchOrStatusFilter: hasSearchOrStatusFilter,
                          hasCustomRange: _selectedDateRange != null,
                          onReset: _resetFilters,
                        ),
                      ],
                    )
                  : ListView.builder(
                      controller: _scrollController,
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(
                        BentoTokens.screenPadding,
                        4,
                        BentoTokens.screenPadding,
                        32,
                      ),
                      itemCount:
                          groupedTasks.length +
                          ((feedState?.isLoadingMore == true ||
                                  feedState?.loadMoreError != null)
                              ? 1
                              : 0),
                      itemBuilder: (context, index) {
                        if (index >= groupedTasks.length) {
                          if (feedState?.loadMoreError != null) {
                            return Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Center(
                                child: TextButton.icon(
                                  onPressed: () => unawaited(
                                    ref
                                        .read(
                                          scheduleSessionsFeedProvider(
                                            sessionQuery,
                                          ).notifier,
                                        )
                                        .loadMore(),
                                  ),
                                  icon: const Icon(
                                    LucideIcons.refreshCw,
                                    size: 16,
                                  ),
                                  label: const Text('Muat halaman berikutnya'),
                                ),
                              ),
                            );
                          }
                          return const Padding(
                            padding: EdgeInsets.symmetric(vertical: 16),
                            child: Center(
                              child: SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.2,
                                ),
                              ),
                            ),
                          );
                        }
                        final group = groupedTasks[index];
                        return Padding(
                          padding: EdgeInsets.only(
                            bottom: index == groupedTasks.length - 1 ? 0 : 16,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(
                                  left: 2,
                                  right: 2,
                                  bottom: 10,
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        _formatGroupHeader(group.date),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: textTheme.labelLarge?.copyWith(
                                          fontWeight: FontWeight.w700,
                                          color: colorScheme.onSurfaceVariant,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      '${group.tasks.length} Titik',
                                      style: textTheme.labelSmall?.copyWith(
                                        fontWeight: FontWeight.w600,
                                        color: colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              ...group.tasks.map(
                                (task) => Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: StationTaskCard(
                                    key: ValueKey(
                                      task.scheduleId != null
                                          ? '${task.scheduleId}:${task.id}'
                                          : task.id,
                                    ),
                                    station: task,
                                    expandRevisionNote: true,
                                    onTap: () => _openStationPreview(task),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ),
        ),
      ],
    );
  }
}

class _MonthNavButton extends StatelessWidget {
  const _MonthNavButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Tooltip(
      message: tooltip,
      child: Material(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(10),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            width: 34,
            height: 34,
            child: Icon(icon, size: 17, color: colorScheme.onSurface),
          ),
        ),
      ),
    );
  }
}

class _MonitoringEmptyState extends StatelessWidget {
  const _MonitoringEmptyState({
    required this.hasActiveFilters,
    required this.hasSearchOrStatusFilter,
    required this.hasCustomRange,
    required this.onReset,
  });

  final bool hasActiveFilters;
  final bool hasSearchOrStatusFilter;
  final bool hasCustomRange;
  final VoidCallback onReset;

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
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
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
                hasSearchOrStatusFilter
                    ? 'Tidak ditemukan jadwal yang sesuai dengan pencarian atau filter.'
                    : (hasCustomRange
                          ? 'Belum ada penugasan monitoring pada rentang tanggal ini.'
                          : 'Belum ada penugasan monitoring pada bulan ini.'),
                textAlign: TextAlign.center,
                style: textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              if (hasActiveFilters) ...[
                const SizedBox(height: 14),
                GButton(
                  label: 'Reset Filter',
                  variant: GButtonVariant.tonal,
                  size: GButtonSize.small,
                  onPressed: onReset,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _MonitoringListSkeleton extends StatefulWidget {
  const _MonitoringListSkeleton();

  @override
  State<_MonitoringListSkeleton> createState() =>
      _MonitoringListSkeletonState();
}

class _MonitoringListSkeletonState extends State<_MonitoringListSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _opacity = Tween<double>(
      begin: 0.45,
      end: 0.95,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final boneColor = colorScheme.surfaceContainerHighest;

    return AnimatedBuilder(
      animation: _opacity,
      builder: (context, child) =>
          Opacity(opacity: _opacity.value, child: child),
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          BentoTokens.screenPadding,
          6,
          BentoTokens.screenPadding,
          32,
        ),
        children: [
          for (var i = 0; i < 3; i++) ...[
            if (i > 0) const SizedBox(height: 12),
            Container(
              height: 112,
              decoration: BoxDecoration(
                color: boneColor,
                borderRadius: BorderRadius.circular(18),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DateFilterButton extends StatelessWidget {
  const _DateFilterButton({required this.hasActiveRange, required this.onTap});

  final bool hasActiveRange;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Tooltip(
      message: 'Filter rentang tanggal',
      child: Material(
        color: hasActiveRange
            ? colorScheme.primary.withValues(alpha: 0.12)
            : colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            width: 48,
            height: 48,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(
                  LucideIcons.calendarRange,
                  size: 20,
                  color: hasActiveRange
                      ? colorScheme.primary
                      : colorScheme.onSurfaceVariant,
                ),
                if (hasActiveRange)
                  Positioned(
                    top: 9,
                    right: 9,
                    child: Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: colorScheme.primary,
                        shape: BoxShape.circle,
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
