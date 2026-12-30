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

/// Full-screen target monitoring workspace without bottom navigation bar.
///
/// Displays prioritized target queue items across four non-overlapping status
/// tabs (`Belum dimonitor`, `Belum direview`, `Revisi`, `Disetujui`) with
/// server-side search and pagination.
class MonitoringPage extends ConsumerStatefulWidget {
  const MonitoringPage({
    this.stations,
    this.initialMonth,
    this.initialStatus,
    super.key,
  });

  final List<StationTask>? stations;

  /// Legacy optional parameter kept for backwards compatibility; no longer
  /// filters targets by month.
  final DateTime? initialMonth;
  final StationSurveyStatus? initialStatus;

  @override
  ConsumerState<MonitoringPage> createState() => _MonitoringPageState();
}

class _MonitoringPageState extends ConsumerState<MonitoringPage> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  Timer? _searchDebounce;
  String _searchQuery = '';
  StationSurveyStatus? _selectedStatus;
  ScheduleSessionsQuery? _activeSessionQuery;

  @override
  void initState() {
    super.initState();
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

  void _resetFilters() {
    _searchController.clear();
    setState(() {
      _searchQuery = '';
      _selectedStatus = null;
    });
  }

  void _openStationPreview(StationTask station) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MonitoringDetailPage(station: station),
      ),
    );
  }

  List<StationTask> _filterBySearch(List<StationTask> source) {
    final normalizedQuery = _searchQuery.trim().toLowerCase();
    if (normalizedQuery.isEmpty) return source;
    return source
        .where(
          (task) =>
              task.name.toLowerCase().contains(normalizedQuery) ||
              task.code.toLowerCase().contains(normalizedQuery) ||
              task.address.toLowerCase().contains(normalizedQuery),
        )
        .toList(growable: false);
  }

  List<StationTask> _filterByStatus(List<StationTask> source) {
    if (_selectedStatus == null) return source;
    return source
        .where((task) => task.status == _selectedStatus)
        .toList(growable: false);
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
    final sessionQuery = ScheduleSessionsQuery(
      status: _mapToSessionStatus(_selectedStatus),
      search: _searchQuery.trim(),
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
              title: 'Target Monitoring',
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

    final previewSearched = previewStations != null
        ? _filterBySearch(previewStations)
        : const <StationTask>[];
    final filteredTasks = previewStations != null
        ? _filterByStatus(previewSearched)
        : (sessionPage?.items
                  .map((item) => item.task)
                  .toList(growable: false) ??
              const <StationTask>[]);

    final allCount = previewStations != null
        ? previewSearched.length
        : sessionPage?.counts.all;
    final needsSurveyCount = previewStations != null
        ? previewSearched
              .where((s) => s.status == StationSurveyStatus.needsSurvey)
              .length
        : sessionPage?.counts.waiting;
    final pendingCount = previewStations != null
        ? previewSearched
              .where((s) => s.status == StationSurveyStatus.pendingReview)
              .length
        : sessionPage?.counts.pendingReview;
    final revisionCount = previewStations != null
        ? previewSearched
              .where((s) => s.status == StationSurveyStatus.needsRevision)
              .length
        : sessionPage?.counts.revisionRequired;
    final approvedCount = previewStations != null
        ? previewSearched
              .where((s) => s.status == StationSurveyStatus.approved)
              .length
        : sessionPage?.counts.approved;

    final hasSearchOrStatusFilter =
        _searchQuery.trim().isNotEmpty || _selectedStatus != null;

    Future<void> onRefresh() async {
      if (widget.stations != null) return;
      ref.invalidate(scheduleSessionsFeedProvider(sessionQuery));
      await ref.read(scheduleSessionsFeedProvider(sessionQuery).future);
    }

    final totalDisplayCount = previewStations != null
        ? filteredTasks.length
        : (sessionPage?.total ?? filteredTasks.length);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            BentoTokens.screenPadding,
            4,
            BentoTokens.screenPadding,
            10,
          ),
          child: GTextField(
            controller: _searchController,
            hint: 'Cari kode, nama stasiun, atau alamat...',
            prefixIcon: const Icon(LucideIcons.search, size: 18),
            suffixIcon: _searchQuery.isNotEmpty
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
              _searchDebounce = Timer(const Duration(milliseconds: 350), () {
                if (mounted) setState(() => _searchQuery = value);
              });
            },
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
        if (hasData)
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
                  child: Text(
                    _selectedStatus == StationSurveyStatus.needsSurvey
                        ? 'Antrian Target (Prioritas Tenggat)'
                        : 'Daftar Target',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                GBadge(
                  label: '$totalDisplayCount Titik',
                  size: GBadgeSize.small,
                  tone: totalDisplayCount == 0
                      ? GBadgeTone.neutral
                      : GBadgeTone.primary,
                ),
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
              child: filteredTasks.isEmpty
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
                          hasActiveFilters: hasSearchOrStatusFilter,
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
                          filteredTasks.length +
                          ((feedState?.isLoadingMore == true ||
                                  feedState?.loadMoreError != null)
                              ? 1
                              : 0),
                      itemBuilder: (context, index) {
                        if (index >= filteredTasks.length) {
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
                        final task = filteredTasks[index];
                        return Padding(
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

class _MonitoringEmptyState extends StatelessWidget {
  const _MonitoringEmptyState({
    required this.hasActiveFilters,
    required this.onReset,
  });

  final bool hasActiveFilters;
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
                  LucideIcons.clipboardList,
                  size: 22,
                  color: colorScheme.primary,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Tidak ada target monitoring',
                textAlign: TextAlign.center,
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                hasActiveFilters
                    ? 'Tidak ditemukan target yang sesuai dengan pencarian atau filter.'
                    : 'Belum ada target monitoring yang tersedia saat ini.',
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
