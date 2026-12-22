import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:vgreen_mobile/core/error/failures.dart';
import 'package:vgreen_mobile/core/error/result.dart';
import 'package:vgreen_mobile/core/network/dio_client.dart';
import 'package:vgreen_mobile/core/theme/bento_tokens.dart';
import 'package:vgreen_mobile/core/utils/map_launcher.dart';
import 'package:vgreen_mobile/features/dashboard/domain/entities/station_task.dart';
import 'package:vgreen_mobile/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:vgreen_mobile/features/monitoring/data/services/monitoring_photo_service.dart';
import 'package:vgreen_mobile/features/monitoring/domain/entities/monitoring_report.dart';
import 'package:vgreen_mobile/features/monitoring/domain/entities/monitoring_submission.dart';
import 'package:vgreen_mobile/features/monitoring/presentation/providers/monitoring_providers.dart';
import 'package:vgreen_mobile/features/stations/domain/entities/station_detail.dart';
import 'package:vgreen_mobile/features/stations/presentation/widgets/station_detail_bottom_sheet.dart';
import 'package:vgreen_mobile/features/stations/presentation/widgets/stations_top_bar.dart';
import 'package:vgreen_mobile/shared/widgets/bento_card.dart';
import 'package:vgreen_mobile/shared/widgets/g_badge.dart';
import 'package:vgreen_mobile/shared/widgets/g_button.dart';
import 'package:vgreen_mobile/shared/widgets/g_chip.dart';
import 'package:vgreen_mobile/shared/widgets/g_radio.dart';
import 'package:vgreen_mobile/shared/widgets/g_text_field.dart';

/// Full-screen monitoring detail and field report submission page without
/// bottom navigation bar.
class MonitoringDetailPage extends ConsumerStatefulWidget {
  const MonitoringDetailPage({required this.station, this.machines, super.key});

  final StationTask station;

  /// Optional list of charger machines for per-machine assessment.
  /// Defaults to temporary preview machines until `GET /stations/{id}` is wired.
  final List<StationMachine>? machines;

  @override
  ConsumerState<MonitoringDetailPage> createState() =>
      _MonitoringDetailPageState();
}

class _MonitoringDetailPageState extends ConsumerState<MonitoringDetailPage> {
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

  late MonitoringFieldStage _selectedStage;
  late PhysicalCondition _selectedCondition;
  late final TextEditingController _notesController;
  late List<MachineConditionEntry> _machineEntries;
  late final Map<String, TextEditingController> _machineNoteControllers;
  late List<MonitoringPhotoSlot> _photoSlots;
  late final String _draftId;
  late final bool _shouldBootstrap;
  late final MonitoringBootstrapKey _bootstrapKey;
  bool _isBootstrapped = false;
  StationDetailInfo? _loadedStationDetail;
  String? _loadedRejectionReason;
  String? _processingSlotId;
  bool _isSubmitting = false;
  bool _isOpeningMap = false;

  bool get _hasReportId =>
      widget.station.reportId != null &&
      widget.station.reportId!.trim().isNotEmpty;

  bool get _isEditable =>
      widget.station.status == StationSurveyStatus.needsSurvey ||
      widget.station.status == StationSurveyStatus.needsRevision;

  bool get _isFormReady => !_shouldBootstrap || _isBootstrapped;

  bool get _isFormInteractive => _isEditable && _isFormReady && !_isSubmitting;

  int get _filledPhotoCount => _photoSlots.where((s) => s.isFilled).length;

  int get _ratedMachineCount => _machineEntries.where((e) => e.isRated).length;

  bool get _allMachinesRated =>
      _machineEntries.isEmpty || _ratedMachineCount == _machineEntries.length;

  bool get _canSubmit =>
      _isFormReady &&
      _photoSlots.isNotEmpty &&
      _filledPhotoCount == _photoSlots.length &&
      _allMachinesRated &&
      _processingSlotId == null &&
      !_isSubmitting;

  @override
  void initState() {
    super.initState();
    _draftId = generateClientRefUuid();
    _selectedStage = MonitoringFieldStage.initialMonitoring;
    _selectedCondition = PhysicalCondition.prime;
    _notesController = TextEditingController(
      text: _isEditable
          ? ''
          : 'Akses masuk lancar, pondasi beton kokoh, dan area parkir bersih.',
    );
    _bootstrapKey = MonitoringBootstrapKey(
      stationId: widget.station.id,
      reportId: _hasReportId ? widget.station.reportId!.trim() : null,
    );
    _shouldBootstrap = widget.machines == null && (_isEditable || _hasReportId);
    if (_shouldBootstrap) {
      _machineEntries = <MachineConditionEntry>[];
      _machineNoteControllers = <String, TextEditingController>{};
      _photoSlots = <MonitoringPhotoSlot>[];
    } else {
      final seedMachines = widget.machines ?? createSampleStationMachines();
      _machineEntries = _buildMachineEntries(seedMachines);
      _machineNoteControllers = {
        for (final entry in _machineEntries)
          entry.machine.id: TextEditingController(text: entry.notes),
      };
      _photoSlots = createDefaultPhotoSlots(prefillAll: !_isEditable);
    }
  }

  List<MachineConditionEntry> _buildMachineEntries(
    List<StationMachine> machines, {
    Map<String, SavedMachineCondition>? savedById,
  }) {
    return machines.map((machine) {
      final saved = savedById?[machine.id];
      if (saved != null) {
        return MachineConditionEntry(
          machine: machine,
          condition: saved.condition,
          notes: saved.notes,
        );
      }
      return MachineConditionEntry(
        machine: machine,
        condition: _isEditable ? null : PhysicalCondition.prime,
        notes: _isEditable
            ? ''
            : (machine.status.toUpperCase() == 'OFFLINE'
                  ? 'Unit dalam status offline saat monitoring.'
                  : 'Berfungsi normal tanpa kendala fisik.'),
      );
    }).toList();
  }

  void _hydrateFromBootstrap(MonitoringFormBootstrap bootstrap) {
    if (_isBootstrapped) return;
    _isBootstrapped = true;
    _loadedStationDetail = bootstrap.stationDetail;

    final report = bootstrap.existingReport;
    Map<String, SavedMachineCondition>? savedMachineMap;
    Map<String, SavedInspectionPhoto>? savedPhotoMap;

    if (report != null) {
      _selectedStage = report.stage;
      _selectedCondition = report.overallCondition;
      _notesController.text = report.notes;
      _loadedRejectionReason = report.rejectionReason;
      savedMachineMap = {
        for (final item in report.machineConditions) item.machineId: item,
      };
      savedPhotoMap = {for (final photo in report.photos) photo.slotId: photo};
    }

    _machineEntries = _buildMachineEntries(
      bootstrap.machines,
      savedById: savedMachineMap,
    );
    for (final controller in _machineNoteControllers.values) {
      controller.dispose();
    }
    _machineNoteControllers.clear();
    for (final entry in _machineEntries) {
      _machineNoteControllers[entry.machine.id] = TextEditingController(
        text: entry.notes,
      );
    }

    final baseSlots = bootstrap.slots.isNotEmpty
        ? bootstrap.slots
        : createDefaultPhotoSlots();
    _photoSlots = baseSlots.map((slot) {
      final savedPhoto = savedPhotoMap?[slot.id.trim().toUpperCase()];
      if (savedPhoto == null) return slot;
      return slot.copyWith(
        remoteUrl: _resolvePhotoUrl(savedPhoto.photoUrl),
        latitude: savedPhoto.latitude,
        longitude: savedPhoto.longitude,
        takenAtUtc: savedPhoto.takenAtUtc,
      );
    }).toList();
  }

  @override
  void dispose() {
    _notesController.dispose();
    for (final controller in _machineNoteControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  String _formatScheduleDate(DateTime date) {
    final weekday = _fullWeekdayNames[date.weekday - 1];
    final month = _shortMonthNames[date.month - 1];
    return '$weekday, ${date.day} $month ${date.year}';
  }

  Future<void> _handleSlotTap(
    MonitoringPhotoSlot slot, {
    String? authToken,
  }) async {
    if (_processingSlotId != null || _isSubmitting) return;

    if (slot.hasLocalFile || slot.hasRemoteUrl) {
      await _openPhotoPreview(slot, authToken: authToken);
      return;
    }

    if (_isFormInteractive) {
      await _openSourcePicker(slot);
    }
  }

  Future<void> _openSourcePicker(MonitoringPhotoSlot slot) async {
    if (!_isFormInteractive || _processingSlotId != null) return;

    final source = await showModalBottomSheet<PhotoCaptureSource>(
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
                  slot.title,
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${slot.angleLabel} · Foto otomatis diberi watermark & dikompres',
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 14),
                ListTile(
                  leading: Icon(LucideIcons.camera, color: colorScheme.primary),
                  title: const Text('Ambil Foto Kamera'),
                  subtitle: const Text('Tangkap langsung dari kamera lapangan'),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  onTap: () =>
                      Navigator.of(sheetContext).pop(PhotoCaptureSource.camera),
                ),
                ListTile(
                  leading: Icon(
                    LucideIcons.image,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  title: const Text('Pilih dari Galeri'),
                  subtitle: const Text(
                    'Pilih foto yang tersimpan di perangkat',
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  onTap: () =>
                      Navigator.of(sheetContext)
                          .pop(PhotoCaptureSource.gallery),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (!mounted || source == null) return;

    setState(() => _processingSlotId = slot.id);
    try {
      final result = await ref
          .read(monitoringPhotoServiceProvider)
          .captureAndProcess(
            source: source,
            draftId: _draftId,
            slotId: slot.id,
            stationCode: widget.station.code,
            stationName: widget.station.name,
            slotTitle: slot.title,
          );
      if (!mounted || result == null) return;

      setState(() {
        _photoSlots = _photoSlots
            .map(
              (item) => item.id == slot.id
                  ? item.copyWith(
                      localPath: result.localPath,
                      latitude: result.latitude,
                      longitude: result.longitude,
                      takenAtUtc: result.takenAtUtc,
                      fileSizeBytes: result.fileSizeBytes,
                    )
                  : item,
            )
            .toList();
      });
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Gagal memproses foto. Pastikan izin kamera aktif lalu coba lagi.',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _processingSlotId = null);
      }
    }
  }

  Future<void> _openPhotoPreview(
    MonitoringPhotoSlot slot, {
    String? authToken,
  }) async {
    final action = await Navigator.of(context).push<_PreviewAction>(
      MaterialPageRoute<_PreviewAction>(
        fullscreenDialog: true,
        builder: (_) => _PhotoPreviewPage(
          slot: slot,
          isEditable: _isFormInteractive,
          authToken: authToken,
        ),
      ),
    );
    if (!mounted || action == null) return;

    switch (action) {
      case _PreviewAction.retake:
        await _openSourcePicker(slot);
      case _PreviewAction.delete:
        await _clearPhoto(slot);
    }
  }

  Future<void> _confirmAndClearPhoto(MonitoringPhotoSlot slot) async {
    if (!_isFormInteractive || _processingSlotId != null) return;
    final confirmed = await _showDeletePhotoConfirmDialog(
      context,
      slotTitle: slot.title,
    );
    if (!mounted || !confirmed || _isSubmitting) return;
    await _clearPhoto(slot);
  }

  Future<void> _clearPhoto(MonitoringPhotoSlot slot) async {
    if (!_isFormInteractive) return;
    final previousPath = slot.localPath;
    setState(() {
      _photoSlots = _photoSlots
          .map(
            (item) =>
                item.id == slot.id ? item.copyWith(clearPhoto: true) : item,
          )
          .toList();
    });
    await ref
        .read(monitoringPhotoServiceProvider)
        .deleteDraftPhoto(previousPath);
  }

  void _updateMachineCondition(String machineId, PhysicalCondition condition) {
    if (!_isFormInteractive) return;
    setState(() {
      _machineEntries = _machineEntries
          .map(
            (entry) => entry.machine.id == machineId
                ? entry.copyWith(condition: condition)
                : entry,
          )
          .toList();
    });
  }

  void _updateMachineNotes(String machineId, String notes) {
    if (!_isFormInteractive) return;
    _machineEntries = _machineEntries
        .map(
          (entry) => entry.machine.id == machineId
              ? entry.copyWith(notes: notes)
              : entry,
        )
        .toList();
  }

  Future<void> _handleSubmit() async {
    if (!_canSubmit) return;

    final isRevision =
        widget.station.status == StationSurveyStatus.needsRevision;
    if (isRevision && !_hasReportId) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'ID laporan revisi tidak ditemukan. Muat ulang jadwal.',
          ),
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    final photoService = ref.read(monitoringPhotoServiceProvider);
    final liveCoords = await photoService.tryGetCurrentCoordinates();
    double? submitLat = liveCoords?.latitude;
    double? submitLng = liveCoords?.longitude;
    if (submitLat == null || submitLng == null) {
      for (final slot in _photoSlots.reversed) {
        if (slot.latitude != null && slot.longitude != null) {
          submitLat = slot.latitude;
          submitLng = slot.longitude;
          break;
        }
      }
    }

    final params = InspectionSubmitParams(
      stationId: widget.station.id,
      clientRef: _draftId,
      scheduleId: widget.station.scheduleId,
      stage: _selectedStage,
      overallCondition: _selectedCondition,
      notes: _notesController.text,
      latitude: submitLat,
      longitude: submitLng,
      machineEntries: _machineEntries,
      photoSlots: _photoSlots,
    );

    final repository = ref.read(monitoringRepositoryProvider);
    final result = isRevision
        ? await repository.resubmitInspection(
            reportId: widget.station.reportId!.trim(),
            params: params,
          )
        : await repository.submitInspection(params);

    if (!mounted) return;

    switch (result) {
      case Success<SubmittedInspection>(:final value):
        try {
          await photoService.clearDraftDirectory(_draftId);
        } catch (_) {
          // Best-effort cleanup after server accepted the report.
        }
        ref.invalidate(dashboardSchedulesProvider);
        ref.invalidate(monitoringSchedulesProvider);
        ref.invalidate(scheduleSessionsProvider);
        ref.invalidate(scheduleSessionsFeedProvider);
        if (_shouldBootstrap) {
          ref.invalidate(monitoringFormBootstrapProvider(_bootstrapKey));
        }
        if (!mounted) return;
        setState(() => _isSubmitting = false);
        final message = isRevision
            ? 'Revisi laporan monitoring ${widget.station.code} berhasil dikirim ulang.'
            : (value.alreadySubmitted
                  ? 'Laporan monitoring ${widget.station.code} sudah pernah diterima.'
                  : 'Laporan monitoring ${widget.station.code} berhasil dikirim.');
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(message)));
        Navigator.of(context).pop(true);
      case Err<SubmittedInspection>(:final failure):
        if (failure is ValidationFailure &&
            failure.code == 'report_already_approved') {
          ref.invalidate(dashboardSchedulesProvider);
          ref.invalidate(monitoringSchedulesProvider);
          ref.invalidate(scheduleSessionsProvider);
          ref.invalidate(scheduleSessionsFeedProvider);
          if (_shouldBootstrap) {
            ref.invalidate(monitoringFormBootstrapProvider(_bootstrapKey));
          }
        }
        setState(() => _isSubmitting = false);
        final detailMessage =
            failure is ValidationFailure && failure.details.isNotEmpty
            ? ' (${failure.details.first.message})'
            : '';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Theme.of(context).colorScheme.error,
            content: Text('${failure.message}$detailMessage'),
          ),
        );
    }
  }

  Future<void> _openStationMap() async {
    if (_isOpeningMap) return;
    final lat = widget.station.latitude;
    final lng = widget.station.longitude;
    if (!MapLauncher.hasValidCoordinates(lat, lng)) return;

    setState(() => _isOpeningMap = true);
    try {
      final origin = await ref
          .read(monitoringPhotoServiceProvider)
          .tryGetCurrentCoordinates();
      final opened = await MapLauncher.openRouteToCoordinates(
        destinationLatitude: lat!,
        destinationLongitude: lng!,
        originLatitude: origin?.latitude,
        originLongitude: origin?.longitude,
        destinationLabel: widget.station.code.trim().isNotEmpty
            ? '${widget.station.code.trim()} - ${widget.station.name.trim()}'
            : widget.station.name.trim(),
      );
      if (!mounted || opened) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tidak dapat membuka aplikasi peta.')),
      );
    } finally {
      if (mounted) {
        setState(() => _isOpeningMap = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final isRevision =
        widget.station.status == StationSurveyStatus.needsRevision;

    final AsyncValue<MonitoringFormBootstrap>? bootstrapAsync = _shouldBootstrap
        ? ref.watch(monitoringFormBootstrapProvider(_bootstrapKey))
        : null;
    final authToken = _hasReportId
        ? ref.watch(monitoringAuthTokenProvider).asData?.value
        : null;

    if (bootstrapAsync != null) {
      final loaded = bootstrapAsync.asData?.value;
      if (loaded != null && !_isBootstrapped) {
        _hydrateFromBootstrap(loaded);
      }
    }

    final isBootstrapping =
        _shouldBootstrap && !_isBootstrapped && bootstrapAsync!.isLoading;
    final hasBootstrapError =
        _shouldBootstrap && !_isBootstrapped && bootstrapAsync!.hasError;

    return PopScope(
      canPop: !_isSubmitting,
      child: Scaffold(
        backgroundColor: colorScheme.surface,
        body: SafeArea(
          bottom: _isEditable,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              StationsTopBar(
                title: 'Form Monitoring',
                onBack: () {
                  if (!_isSubmitting) {
                    Navigator.of(context).pop();
                  }
                },
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(
                    BentoTokens.screenPadding,
                    8,
                    BentoTokens.screenPadding,
                    28,
                  ),
                  children: [
                    _StationHeaderCard(
                      station: widget.station,
                      formattedDate: _formatScheduleDate(
                        widget.station.scheduledDate,
                      ),
                      isOpeningMap: _isOpeningMap,
                      onOpenDetail: () => showStationDetailSheet(
                        context,
                        stationId: widget.station.id,
                        initialDetail: _loadedStationDetail,
                      ),
                      onOpenMap:
                          MapLauncher.hasValidCoordinates(
                            widget.station.latitude,
                            widget.station.longitude,
                          )
                          ? _openStationMap
                          : null,
                    ),
                    if (_shouldShowStatusBanner(widget.station)) ...[
                      const SizedBox(height: 12),
                      _StatusFeedbackBanner(
                        station: widget.station,
                        overrideReviewNote: _loadedRejectionReason,
                      ),
                    ],
                    if (isBootstrapping) ...[
                      const SizedBox(height: 20),
                      const _MonitoringFormSkeleton(),
                    ] else if (hasBootstrapError) ...[
                      const SizedBox(height: 20),
                      _FormBootstrapErrorCard(
                        message: bootstrapAsync.error is Failure
                            ? (bootstrapAsync.error as Failure).message
                            : 'Gagal memuat detail stasiun & slot foto.',
                        onRetry: () => ref.invalidate(
                          monitoringFormBootstrapProvider(_bootstrapKey),
                        ),
                      ),
                    ] else ...[
                      const SizedBox(height: 20),
                      _SectionLabel(
                        title: '1. TAHAPAN SESI LAPANGAN',
                        isRequired: _isEditable,
                      ),
                      const SizedBox(height: 10),
                      _RadioOptionList<MonitoringFieldStage>(
                        items: MonitoringFieldStage.values,
                        selected: _selectedStage,
                        enabled: _isFormInteractive,
                        labelBuilder: (s) => s.label,
                        subtitleBuilder: (s) => s.subtitle,
                        accentColorBuilder: (_) => colorScheme.primary,
                        onSelected: (stage) =>
                            setState(() => _selectedStage = stage),
                      ),
                      const SizedBox(height: 20),
                      const _SectionLabel(title: '2. KONDISI UMUM LOKASI'),
                      const SizedBox(height: 10),
                      _RadioOptionList<PhysicalCondition>(
                        items: PhysicalCondition.values,
                        selected: _selectedCondition,
                        enabled: _isFormInteractive,
                        showToneDot: true,
                        labelBuilder: (c) => c.label,
                        subtitleBuilder: (c) => c.subtitle,
                        accentColorBuilder: (c) =>
                            _conditionAccentColor(c, colorScheme),
                        onSelected: (condition) =>
                            setState(() => _selectedCondition = condition),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Catatan Temuan Lapangan & Rekomendasi Teknis',
                        style: textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 8),
                      GTextField(
                        controller: _notesController,
                        enabled: _isFormInteractive,
                        maxLines: 4,
                        minLines: 3,
                        hint: 'Contoh: Akses masuk lancar, pondasi beton aman, area parkir bersih...',
                        variant: GTextFieldVariant.outlined,
                        borderRadius: 12,
                      ),
                      const SizedBox(height: 22),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _SectionLabel(
                                  title: '3. KONDISI PER MESIN',
                                  isRequired:
                                      _isEditable && _machineEntries.isNotEmpty,
                                  icon: LucideIcons.cpu,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Wajib menilai setiap mesin aktif (termasuk yang berstatus OFFLINE).',
                                  style: textTheme.bodySmall?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (_machineEntries.isNotEmpty) ...[
                            const SizedBox(width: 8),
                            GBadge(
                              label:
                                  '$_ratedMachineCount/${_machineEntries.length} mesin',
                              size: GBadgeSize.small,
                              tone: _allMachinesRated
                                  ? GBadgeTone.success
                                  : GBadgeTone.warning,
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (_machineEntries.isEmpty)
                        const _EmptyMachinesCard()
                      else
                        ..._machineEntries.map(
                          (entry) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: _MachineConditionCard(
                              entry: entry,
                              isEditable: _isFormInteractive,
                              notesController:
                                  _machineNoteControllers[entry.machine.id]!,
                              onConditionSelected: (condition) =>
                                  _updateMachineCondition(
                                    entry.machine.id,
                                    condition,
                                  ),
                              onNotesChanged: (notes) =>
                                  _updateMachineNotes(entry.machine.id, notes),
                            ),
                          ),
                        ),
                      const SizedBox(height: 12),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _SectionLabel(
                                  title: '4. CHECKLIST FOTO LAPANGAN 7 SUDUT',
                                  isRequired: _isEditable,
                                  icon: LucideIcons.camera,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Wajib memuat ${_photoSlots.length} sudut standar (Lahan, Mesin, dan Panel Tiang).',
                                  style: textTheme.bodySmall?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          GBadge(
                            label:
                                '$_filledPhotoCount/${_photoSlots.length} foto',
                            size: GBadgeSize.small,
                            tone: _filledPhotoCount == _photoSlots.length
                                ? GBadgeTone.success
                                : GBadgeTone.warning,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ...PhotoCategory.values.map((category) {
                        final categorySlots = _photoSlots
                            .where((slot) => slot.category == category)
                            .toList(growable: false);
                        if (categorySlots.isEmpty) {
                          return const SizedBox.shrink();
                        }
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(
                                  left: 2,
                                  bottom: 8,
                                ),
                                child: Row(
                                  children: [
                                    Text(
                                      category.label,
                                      style: textTheme.labelLarge?.copyWith(
                                        fontWeight: FontWeight.w700,
                                        color: colorScheme.onSurface,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      '· ${categorySlots.length} foto',
                                      style: textTheme.labelMedium?.copyWith(
                                        color: colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              ...categorySlots.map(
                                (slot) => Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: _PhotoChecklistRow(
                                    slot: slot,
                                    isEditable: _isFormInteractive,
                                    isProcessing: _processingSlotId == slot.id,
                                    authToken: authToken,
                                    onTap: () => _handleSlotTap(
                                      slot,
                                      authToken: authToken,
                                    ),
                                    onClear: () => _confirmAndClearPhoto(slot),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ],
                ),
              ),
              if (_isEditable)
                Container(
                  padding: const EdgeInsets.fromLTRB(
                    BentoTokens.screenPadding,
                    10,
                    BentoTokens.screenPadding,
                    12,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.surface,
                    border: Border(
                      top: BorderSide(
                        color: colorScheme.outlineVariant.withValues(
                          alpha: 0.3,
                        ),
                      ),
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (_isFormReady &&
                          !_allMachinesRated &&
                          _filledPhotoCount == _photoSlots.length)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Text(
                            'Lengkapi penilaian kondisi mesin ($_ratedMachineCount/${_machineEntries.length}) sebelum mengirim.',
                            textAlign: TextAlign.center,
                            style: textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      GButton(
                        label: isBootstrapping
                            ? 'Memuat data form...'
                            : (isRevision
                                  ? 'Kirim Ulang Revisi ($_filledPhotoCount/${_photoSlots.length})'
                                  : 'Kirim Hasil Monitoring ($_filledPhotoCount/${_photoSlots.length})'),
                        isLoading: _isSubmitting || isBootstrapping,
                        disabled: !_canSubmit,
                        onPressed: _handleSubmit,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  bool _shouldShowStatusBanner(StationTask station) {
    final effectiveNote = _loadedRejectionReason ?? station.reviewNote;
    if (station.status == StationSurveyStatus.needsRevision &&
        effectiveNote != null &&
        effectiveNote.isNotEmpty) {
      return true;
    }
    return station.status == StationSurveyStatus.approved ||
        station.status == StationSurveyStatus.pendingReview;
  }

  String _resolvePhotoUrl(String rawUrl) {
    final trimmed = rawUrl.trim();
    if (trimmed.isEmpty ||
        trimmed.startsWith('http://') ||
        trimmed.startsWith('https://')) {
      return trimmed;
    }
    final baseUri = Uri.tryParse(AppNetworkConfig.baseUrl);
    if (baseUri == null || !baseUri.hasScheme || !baseUri.hasAuthority) {
      return trimmed;
    }
    final origin = '${baseUri.scheme}://${baseUri.authority}';
    return trimmed.startsWith('/') ? '$origin$trimmed' : '$origin/$trimmed';
  }
}

class _StationHeaderCard extends StatelessWidget {
  const _StationHeaderCard({
    required this.station,
    required this.formattedDate,
    this.isOpeningMap = false,
    this.onOpenDetail,
    this.onOpenMap,
  });

  final StationTask station;
  final String formattedDate;
  final bool isOpeningMap;
  final VoidCallback? onOpenDetail;
  final VoidCallback? onOpenMap;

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

    return BentoCard(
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
                          _MiniFleetBadge(
                            icon: LucideIcons.car,
                            color: _carFleetColor,
                          ),
                        if (supportsCar && supportsMotor)
                          const SizedBox(width: 4),
                        if (supportsMotor)
                          _MiniFleetBadge(
                            icon: LucideIcons.bike,
                            color: _motorFleetColor,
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
                    const SizedBox(height: 8),
                    Text(
                      station.name,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Icon(
                            LucideIcons.mapPin,
                            size: 13,
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            station.address,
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
                          LucideIcons.calendar,
                          size: 13,
                          color: colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            'Jadwal: $formattedDate',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (onOpenDetail != null ||
                        (onOpenMap != null &&
                            MapLauncher.hasValidCoordinates(
                              station.latitude,
                              station.longitude,
                            ))) ...[
                      const SizedBox(height: 10),
                      Divider(
                        height: 1,
                        color: colorScheme.outlineVariant.withValues(
                          alpha: 0.35,
                        ),
                      ),
                      const SizedBox(height: 10),
                      if (onOpenMap != null &&
                          MapLauncher.hasValidCoordinates(
                            station.latitude,
                            station.longitude,
                          )) ...[
                        Row(
                          children: [
                            Icon(
                              LucideIcons.crosshair,
                              size: 13,
                              color: colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 5),
                            Expanded(
                              child: Text(
                                '${station.latitude!.toStringAsFixed(5)}, ${station.longitude!.toStringAsFixed(5)}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.labelSmall?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                      ],
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          if (onOpenDetail != null)
                            _HeaderActionPill(
                              icon: LucideIcons.info,
                              label: 'Detail Stasiun',
                              backgroundColor: colorScheme.surfaceContainerLow,
                              foregroundColor: colorScheme.onSurface,
                              onTap: onOpenDetail,
                            ),
                          if (onOpenMap != null &&
                              MapLauncher.hasValidCoordinates(
                                station.latitude,
                                station.longitude,
                              ))
                            _HeaderActionPill(
                              icon: LucideIcons.navigation,
                              label: isOpeningMap ? 'Memuat...' : 'Buka Rute',
                              isLoading: isOpeningMap,
                              backgroundColor: colorScheme.primary.withValues(
                                alpha: 0.1,
                              ),
                              foregroundColor: colorScheme.primary,
                              onTap: isOpeningMap ? null : onOpenMap,
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderActionPill extends StatelessWidget {
  const _HeaderActionPill({
    required this.icon,
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
    this.isLoading = false,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final Color backgroundColor;
  final Color foregroundColor;
  final bool isLoading;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Material(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(999),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isLoading)
                SizedBox(
                  width: 13,
                  height: 13,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: foregroundColor,
                  ),
                )
              else
                Icon(icon, size: 13, color: foregroundColor),
              const SizedBox(width: 5),
              Text(
                label,
                style: textTheme.labelSmall?.copyWith(
                  color: foregroundColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniFleetBadge extends StatelessWidget {
  const _MiniFleetBadge({required this.icon, required this.color});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(6),
      ),
      alignment: Alignment.center,
      child: Icon(icon, size: 12, color: Colors.white),
    );
  }
}

class _StatusFeedbackBanner extends StatelessWidget {
  const _StatusFeedbackBanner({required this.station, this.overrideReviewNote});

  final StationTask station;
  final String? overrideReviewNote;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final (
      Color accent,
      IconData icon,
      String title,
      String message,
    ) = switch (station.status) {
      StationSurveyStatus.needsRevision => (
        colorScheme.error,
        LucideIcons.circleAlert,
        'Catatan Revisi Admin',
        (overrideReviewNote != null && overrideReviewNote!.trim().isNotEmpty)
            ? overrideReviewNote!.trim()
            : (station.reviewNote ??
                  'Mohon periksa kembali hasil monitoring Anda.'),
      ),
      StationSurveyStatus.approved => (
        const Color(0xFF16A34A),
        LucideIcons.circleCheck,
        'Disetujui Admin',
        'Laporan monitoring dan 7 foto dokumentasi telah diverifikasi.',
      ),
      StationSurveyStatus.pendingReview => (
        const Color(0xFFD97706),
        LucideIcons.clock,
        'Menunggu Review Admin',
        'Laporan monitoring sudah terkirim dan menunggu verifikasi.',
      ),
      StationSurveyStatus.needsSurvey => (
        colorScheme.primary,
        LucideIcons.info,
        '',
        '',
      ),
    };

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accent.withValues(alpha: 0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(icon, size: 18, color: accent),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: accent,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  message,
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurface,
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

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({
    required this.title,
    this.isRequired = false,
    this.icon,
  });

  final String title;
  final bool isRequired;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      children: [
        if (icon != null) ...[
          Icon(icon, size: 15, color: colorScheme.primary),
          const SizedBox(width: 6),
        ],
        Flexible(
          child: Text(
            title,
            style: textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w700,
              letterSpacing: 0.4,
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        if (isRequired) ...[
          const SizedBox(width: 3),
          Text(
            '*',
            style: textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: colorScheme.error,
            ),
          ),
        ],
      ],
    );
  }
}

class _RadioOptionList<T> extends StatelessWidget {
  const _RadioOptionList({
    required this.items,
    required this.selected,
    required this.enabled,
    required this.labelBuilder,
    required this.subtitleBuilder,
    required this.accentColorBuilder,
    required this.onSelected,
    this.showToneDot = false,
  });

  final List<T> items;
  final T selected;
  final bool enabled;
  final String Function(T item) labelBuilder;
  final String Function(T item) subtitleBuilder;
  final Color Function(T item) accentColorBuilder;
  final ValueChanged<T> onSelected;
  final bool showToneDot;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final isDark = theme.brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: items
          .asMap()
          .entries
          .map((entry) {
            final index = entry.key;
            final item = entry.value;
            final isSelected = item == selected;
            final accent = accentColorBuilder(item);

            return Padding(
              padding: EdgeInsets.only(
                bottom: index == items.length - 1 ? 0 : 8,
              ),
              child: BentoCard(
                variant: BentoCardVariant.elevated,
                backgroundColor: isSelected
                    ? (isDark
                          ? accent.withValues(alpha: 0.14)
                          : colorScheme.surface)
                    : (isDark
                          ? colorScheme.surfaceContainer
                          : colorScheme.surface),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                borderSide: isSelected
                    ? BorderSide(color: accent, width: 1.4)
                    : BorderSide.none,
                shadows: [
                  BoxShadow(
                    color: isSelected
                        ? accent.withValues(alpha: isDark ? 0.16 : 0.08)
                        : Colors.black.withValues(alpha: isDark ? 0.16 : 0.03),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
                onTap: enabled ? () => onSelected(item) : null,
                child: Row(
                  children: [
                    GRadio<T>(
                      value: item,
                      groupValue: selected,
                      activeColor: accent,
                      onChanged: enabled ? (_) => onSelected(item) : null,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            labelBuilder(item),
                            style: textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: isSelected
                                  ? accent
                                  : colorScheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            subtitleBuilder(item),
                            style: textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (showToneDot) ...[
                      const SizedBox(width: 8),
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: accent,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
          })
          .toList(growable: false),
    );
  }
}

class _PhotoChecklistRow extends StatelessWidget {
  const _PhotoChecklistRow({
    required this.slot,
    required this.isEditable,
    this.isProcessing = false,
    this.authToken,
    required this.onTap,
    required this.onClear,
  });

  final MonitoringPhotoSlot slot;
  final bool isEditable;
  final bool isProcessing;
  final String? authToken;
  final VoidCallback onTap;
  final VoidCallback onClear;

  String _subtitleText() {
    if (isProcessing) return 'Memproses watermark & kompresi…';
    if (!slot.isFilled) return slot.angleLabel;
    if (slot.hasLocalFile) {
      final bytes = slot.fileSizeBytes;
      if (bytes != null && bytes > 0) {
        final kb = (bytes / 1024).round();
        return '${slot.angleLabel} · $kb KB · Ketuk untuk preview';
      }
      return '${slot.angleLabel} · Foto baru · Ketuk untuk preview';
    }
    if (slot.hasRemoteUrl) {
      return '${slot.angleLabel} · Terunggah · Ketuk untuk preview';
    }
    return '${slot.angleLabel} · Terunggah';
  }

  Map<String, String>? _authHeaders() {
    final token = authToken?.trim();
    if (token == null || token.isEmpty) return null;
    return <String, String>{'Authorization': 'Bearer $token'};
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final isDark = theme.brightness == Brightness.dark;
    final isFilled = slot.isFilled;
    final hasLocalFile =
        slot.hasLocalFile && File(slot.localPath!).existsSync();
    final hasRemotePhoto = !hasLocalFile && slot.hasRemoteUrl;
    const successGreen = Color(0xFF16A34A);

    return BentoCard(
      variant: BentoCardVariant.elevated,
      backgroundColor: isDark
          ? colorScheme.surfaceContainer
          : colorScheme.surface,
      padding: const EdgeInsets.all(12),
      borderSide: BorderSide(
        color: isFilled
            ? successGreen.withValues(alpha: 0.4)
            : colorScheme.outlineVariant.withValues(alpha: 0.35),
      ),
      shadows: [
        BoxShadow(
          color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ],
      onTap:
          (isEditable || slot.hasLocalFile || slot.hasRemoteUrl) &&
              !isProcessing
          ? onTap
          : null,
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: isFilled
                  ? successGreen.withValues(alpha: 0.1)
                  : colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isFilled
                    ? successGreen.withValues(alpha: 0.35)
                    : colorScheme.outlineVariant.withValues(alpha: 0.5),
              ),
            ),
            clipBehavior: Clip.antiAlias,
            alignment: Alignment.center,
            child: isProcessing
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : hasLocalFile
                ? Image.file(
                    File(slot.localPath!),
                    width: 52,
                    height: 52,
                    fit: BoxFit.cover,
                    cacheWidth: 160,
                  )
                : hasRemotePhoto
                ? Image.network(
                    slot.remoteUrl!,
                    headers: _authHeaders(),
                    width: 52,
                    height: 52,
                    fit: BoxFit.cover,
                    cacheWidth: 160,
                    errorBuilder: (_, _, _) => const Icon(
                      LucideIcons.imageOff,
                      size: 20,
                      color: successGreen,
                    ),
                    loadingBuilder: (_, child, progress) => progress == null
                        ? child
                        : const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                  )
                : Icon(
                    isFilled ? LucideIcons.circleCheck : LucideIcons.camera,
                    size: 20,
                    color: isFilled
                        ? successGreen
                        : colorScheme.onSurfaceVariant,
                  ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  slot.title,
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _subtitleText(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(
                    color: isFilled
                        ? successGreen
                        : colorScheme.onSurfaceVariant,
                    fontWeight: isFilled ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (isEditable)
            isFilled
                ? IconButton(
                    tooltip: 'Hapus foto ${slot.title}',
                    onPressed: isProcessing ? null : onClear,
                    icon: Icon(
                      LucideIcons.trash2,
                      size: 18,
                      color: colorScheme.error,
                    ),
                  )
                : Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      'Pilih',
                      style: textTheme.labelSmall?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  )
          else
            Icon(
              LucideIcons.circleCheck,
              size: 18,
              color: isFilled ? successGreen : colorScheme.onSurfaceVariant,
            ),
        ],
      ),
    );
  }
}

enum _PreviewAction { retake, delete }

class _PhotoPreviewPage extends StatelessWidget {
  const _PhotoPreviewPage({
    required this.slot,
    required this.isEditable,
    this.authToken,
  });

  final MonitoringPhotoSlot slot;
  final bool isEditable;
  final String? authToken;

  Map<String, String>? _authHeaders() {
    final token = authToken?.trim();
    if (token == null || token.isEmpty) return null;
    return <String, String>{'Authorization': 'Bearer $token'};
  }

  String _formatMetadata() {
    final parts = <String>[slot.angleLabel];
    final takenAt = slot.takenAtUtc;
    if (takenAt != null) {
      final wib = takenAt.toUtc().add(const Duration(hours: 7));
      final hh = wib.hour.toString().padLeft(2, '0');
      final mm = wib.minute.toString().padLeft(2, '0');
      parts.add('$hh:$mm WIB');
    }
    final bytes = slot.fileSizeBytes;
    if (bytes != null && bytes > 0) {
      parts.add('${(bytes / 1024).round()} KB');
    }
    if (slot.latitude != null && slot.longitude != null) {
      parts.add(
        '${slot.latitude!.toStringAsFixed(5)}, ${slot.longitude!.toStringAsFixed(5)}',
      );
    }
    return parts.join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: [
                  IconButton(
                    tooltip: 'Tutup preview',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(LucideIcons.x, color: Colors.white),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          slot.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          _formatMetadata(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodySmall?.copyWith(
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: InteractiveViewer(
                minScale: 1.0,
                maxScale: 4.0,
                child: Center(
                  child: slot.hasLocalFile
                      ? Image.file(File(slot.localPath!), fit: BoxFit.contain)
                      : Image.network(
                          slot.remoteUrl!,
                          headers: _authHeaders(),
                          fit: BoxFit.contain,
                          loadingBuilder: (_, child, progress) =>
                              progress == null
                              ? child
                              : const CircularProgressIndicator(
                                  color: Colors.white,
                                ),
                          errorBuilder: (_, _, _) => const Icon(
                            LucideIcons.imageOff,
                            size: 48,
                            color: Colors.white70,
                          ),
                        ),
                ),
              ),
            ),
            if (isEditable)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: colorScheme.error,
                          side: BorderSide(color: colorScheme.error),
                          minimumSize: const Size.fromHeight(48),
                        ),
                        onPressed: () async {
                          final confirmed = await _showDeletePhotoConfirmDialog(
                            context,
                            slotTitle: slot.title,
                          );
                          if (!context.mounted || !confirmed) return;
                          Navigator.of(context).pop(_PreviewAction.delete);
                        },
                        icon: const Icon(LucideIcons.trash2, size: 18),
                        label: const Text('Hapus'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                        ),
                        onPressed: () =>
                            Navigator.of(context).pop(_PreviewAction.retake),
                        icon: const Icon(LucideIcons.camera, size: 18),
                        label: const Text('Ambil Ulang'),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

Color _conditionAccentColor(
  PhysicalCondition condition,
  ColorScheme colorScheme,
) {
  return switch (condition) {
    PhysicalCondition.prime => const Color(0xFF16A34A),
    PhysicalCondition.fair => const Color(0xFF145DFB),
    PhysicalCondition.minorDamage => const Color(0xFFD97706),
    PhysicalCondition.majorDamage => colorScheme.error,
  };
}

GChipTone _conditionChipTone(PhysicalCondition condition) {
  return switch (condition) {
    PhysicalCondition.prime => GChipTone.success,
    PhysicalCondition.fair => GChipTone.primary,
    PhysicalCondition.minorDamage => GChipTone.warning,
    PhysicalCondition.majorDamage => GChipTone.error,
  };
}

class _MonitoringFormSkeleton extends StatefulWidget {
  const _MonitoringFormSkeleton();

  @override
  State<_MonitoringFormSkeleton> createState() =>
      _MonitoringFormSkeletonState();
}

class _MonitoringFormSkeletonState extends State<_MonitoringFormSkeleton>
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
    final boneColor = Theme.of(context).colorScheme.surfaceContainerHighest;

    return AnimatedBuilder(
      animation: _opacity,
      builder: (context, child) =>
          Opacity(opacity: _opacity.value, child: child),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: 16,
            width: 180,
            decoration: BoxDecoration(
              color: boneColor,
              borderRadius: BorderRadius.circular(6),
            ),
          ),
          const SizedBox(height: 10),
          Container(
            height: 132,
            decoration: BoxDecoration(
              color: boneColor,
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          const SizedBox(height: 18),
          Container(
            height: 112,
            decoration: BoxDecoration(
              color: boneColor,
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          const SizedBox(height: 18),
          for (var i = 0; i < 3; i++) ...[
            if (i > 0) const SizedBox(height: 10),
            Container(
              height: 68,
              decoration: BoxDecoration(
                color: boneColor,
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _FormBootstrapErrorCard extends StatelessWidget {
  const _FormBootstrapErrorCard({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return BentoCard(
      variant: BentoCardVariant.elevated,
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: colorScheme.error.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Icon(
              LucideIcons.cloudOff,
              size: 22,
              color: colorScheme.error,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Gagal memuat form monitoring',
            textAlign: TextAlign.center,
            style: textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: onRetry,
            icon: const Icon(LucideIcons.refreshCw, size: 16),
            label: const Text('Coba Lagi'),
          ),
        ],
      ),
    );
  }
}

class _EmptyMachinesCard extends StatelessWidget {
  const _EmptyMachinesCard();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return BentoCard(
      variant: BentoCardVariant.tonal,
      padding: const EdgeInsets.all(14),
      borderSide: BorderSide(
        color: colorScheme.outlineVariant.withValues(alpha: 0.35),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(LucideIcons.info, size: 18, color: colorScheme.onSurfaceVariant),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Belum ada mesin terdaftar di stasiun ini. Penilaian kondisi per mesin dapat dilewati.',
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MachineConditionCard extends StatelessWidget {
  const _MachineConditionCard({
    required this.entry,
    required this.isEditable,
    required this.notesController,
    required this.onConditionSelected,
    required this.onNotesChanged,
  });

  final MachineConditionEntry entry;
  final bool isEditable;
  final TextEditingController notesController;
  final ValueChanged<PhysicalCondition> onConditionSelected;
  final ValueChanged<String> onNotesChanged;

  (String label, GBadgeTone tone) _statusMeta(String rawStatus) {
    return switch (rawStatus.toUpperCase()) {
      'OPERATIONAL' => ('Aktif', GBadgeTone.success),
      'OFFLINE' => ('Offline', GBadgeTone.warning),
      'MAINTENANCE' => ('Perawatan', GBadgeTone.primary),
      'FAULT' || 'BROKEN' => ('Gangguan', GBadgeTone.error),
      _ => (rawStatus, GBadgeTone.neutral),
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final isDark = theme.brightness == Brightness.dark;
    final machine = entry.machine;
    final (statusLabel, statusTone) = _statusMeta(machine.status);
    final selectedCondition = entry.condition;
    final specSummary = machine.specSummary;
    final borderColor = selectedCondition != null
        ? _conditionAccentColor(
            selectedCondition,
            colorScheme,
          ).withValues(alpha: 0.35)
        : colorScheme.outlineVariant.withValues(alpha: 0.45);

    return BentoCard(
      variant: BentoCardVariant.elevated,
      backgroundColor: isDark
          ? colorScheme.surfaceContainer
          : colorScheme.surface,
      padding: const EdgeInsets.all(14),
      borderSide: BorderSide(color: borderColor),
      shadows: [
        BoxShadow(
          color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.03),
          blurRadius: 12,
          offset: const Offset(0, 3),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: colorScheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: Icon(
                  LucideIcons.zap,
                  size: 18,
                  color: colorScheme.primary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      machine.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    if (specSummary.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        specSummary,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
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
          if (machine.serialNumber != null &&
              machine.serialNumber!.trim().isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              'SN: ${machine.serialNumber}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.labelSmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Text(
                'Kondisi Mesin',
                style: textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colorScheme.onSurface,
                ),
              ),
              if (isEditable) ...[
                const SizedBox(width: 4),
                Text(
                  '*',
                  style: textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: colorScheme.error,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: PhysicalCondition.values
                .map((condition) {
                  final isSelected = selectedCondition == condition;
                  return GChip(
                    label: condition.label,
                    size: GChipSize.small,
                    variant: GChipVariant.solid,
                    tone: _conditionChipTone(condition),
                    showDot: true,
                    selected: isSelected,
                    enabled: isEditable,
                    backgroundColor: colorScheme.surfaceContainerLow,
                    onSelected: isEditable
                        ? (_) => onConditionSelected(condition)
                        : null,
                  );
                })
                .toList(growable: false),
          ),
          const SizedBox(height: 12),
          GTextField(
            controller: notesController,
            enabled: isEditable,
            minLines: 1,
            maxLines: 2,
            hint: 'Catatan kondisi mesin (opsional)...',
            variant: GTextFieldVariant.outlined,
            size: GTextFieldSize.small,
            borderRadius: 10,
            onChanged: onNotesChanged,
          ),
        ],
      ),
    );
  }
}

Future<bool> _showDeletePhotoConfirmDialog(
  BuildContext context, {
  required String slotTitle,
}) async {
  final colorScheme = Theme.of(context).colorScheme;
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Hapus Foto?'),
      content: Text(
        'Foto "$slotTitle" yang sudah diambil akan dihapus dari draf lokal.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('Batal'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: colorScheme.error,
            foregroundColor: colorScheme.onError,
          ),
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: const Text('Hapus'),
        ),
      ],
    ),
  );
  return result ?? false;
}
