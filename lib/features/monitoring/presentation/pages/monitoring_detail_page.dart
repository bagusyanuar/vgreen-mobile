import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:vgreen_mobile/core/theme/bento_tokens.dart';
import 'package:vgreen_mobile/features/dashboard/domain/entities/station_task.dart';
import 'package:vgreen_mobile/features/monitoring/data/services/monitoring_photo_service.dart';
import 'package:vgreen_mobile/features/monitoring/domain/entities/monitoring_report.dart';
import 'package:vgreen_mobile/features/monitoring/presentation/providers/monitoring_providers.dart';
import 'package:vgreen_mobile/features/stations/presentation/widgets/stations_top_bar.dart';
import 'package:vgreen_mobile/shared/widgets/bento_card.dart';
import 'package:vgreen_mobile/shared/widgets/g_badge.dart';
import 'package:vgreen_mobile/shared/widgets/g_button.dart';
import 'package:vgreen_mobile/shared/widgets/g_radio.dart';
import 'package:vgreen_mobile/shared/widgets/g_text_field.dart';

/// Full-screen monitoring detail and field report submission page without
/// bottom navigation bar.
class MonitoringDetailPage extends ConsumerStatefulWidget {
  const MonitoringDetailPage({required this.station, super.key});

  final StationTask station;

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
  late List<MonitoringPhotoSlot> _photoSlots;
  late final String _draftId;
  String? _processingSlotId;
  bool _isSubmitting = false;

  bool get _isEditable =>
      widget.station.status == StationSurveyStatus.needsSurvey ||
      widget.station.status == StationSurveyStatus.needsRevision;

  int get _filledPhotoCount => _photoSlots.where((s) => s.isFilled).length;

  @override
  void initState() {
    super.initState();
    _draftId = generateClientRefUuid();
    _selectedStage = MonitoringFieldStage.initialMonitoring;
    _selectedCondition = PhysicalCondition.prime;
    _notesController = TextEditingController(
      text: _isEditable ? '' : 'Kondisi fisik pondasi beton kokoh, grounding terukur 1.8 ohm, panel siap energize PLN.',
    );
    _photoSlots = createDefaultPhotoSlots(prefillAll: !_isEditable);
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  String _formatScheduleDate(DateTime date) {
    final weekday = _fullWeekdayNames[date.weekday - 1];
    final month = _shortMonthNames[date.month - 1];
    return '$weekday, ${date.day} $month ${date.year}';
  }

  Future<void> _handleSlotTap(MonitoringPhotoSlot slot) async {
    if (_processingSlotId != null) return;

    if (slot.hasLocalFile) {
      await _openPhotoPreview(slot);
      return;
    }

    if (_isEditable) {
      await _openSourcePicker(slot);
    }
  }

  Future<void> _openSourcePicker(MonitoringPhotoSlot slot) async {
    if (!_isEditable || _processingSlotId != null) return;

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

  Future<void> _openPhotoPreview(MonitoringPhotoSlot slot) async {
    final action = await Navigator.of(context).push<_PreviewAction>(
      MaterialPageRoute<_PreviewAction>(
        fullscreenDialog: true,
        builder: (_) => _PhotoPreviewPage(slot: slot, isEditable: _isEditable),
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
    if (!_isEditable) return;
    final confirmed = await _showDeletePhotoConfirmDialog(
      context,
      slotTitle: slot.title,
    );
    if (!mounted || !confirmed) return;
    await _clearPhoto(slot);
  }

  Future<void> _clearPhoto(MonitoringPhotoSlot slot) async {
    if (!_isEditable) return;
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

  Future<void> _handleSubmit() async {
    if (_filledPhotoCount < _photoSlots.length || _isSubmitting) return;
    setState(() => _isSubmitting = true);
    await Future<void>.delayed(const Duration(milliseconds: 400));
    if (!mounted) return;
    setState(() => _isSubmitting = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Laporan monitoring ${widget.station.code} berhasil dikirim.',
        ),
      ),
    );
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final isRevision =
        widget.station.status == StationSurveyStatus.needsRevision;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: SafeArea(
        bottom: _isEditable,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            StationsTopBar(
              title: 'Form Monitoring',
              onBack: () => Navigator.of(context).pop(),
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
                  ),
                  if (_shouldShowStatusBanner(widget.station)) ...[
                    const SizedBox(height: 12),
                    _StatusFeedbackBanner(station: widget.station),
                  ],
                  const SizedBox(height: 20),
                  _SectionLabel(
                    title: '1. TAHAPAN SESI LAPANGAN',
                    isRequired: _isEditable,
                  ),
                  const SizedBox(height: 10),
                  _RadioOptionList<MonitoringFieldStage>(
                    items: MonitoringFieldStage.values,
                    selected: _selectedStage,
                    enabled: _isEditable,
                    labelBuilder: (s) => s.label,
                    subtitleBuilder: (s) => s.subtitle,
                    accentColorBuilder: (_) => colorScheme.primary,
                    onSelected: (stage) =>
                        setState(() => _selectedStage = stage),
                  ),
                  const SizedBox(height: 20),
                  const _SectionLabel(
                    title: '2. PENILAIAN KONDISI FISIK & KELISTRIKAN',
                  ),
                  const SizedBox(height: 10),
                  _RadioOptionList<PhysicalCondition>(
                    items: PhysicalCondition.values,
                    selected: _selectedCondition,
                    enabled: _isEditable,
                    showToneDot: true,
                    labelBuilder: (c) => c.label,
                    subtitleBuilder: (c) => c.subtitle,
                    accentColorBuilder: (c) => switch (c) {
                      PhysicalCondition.prime => const Color(0xFF16A34A),
                      PhysicalCondition.fair => const Color(0xFF145DFB),
                      PhysicalCondition.minorDamage => const Color(0xFFD97706),
                      PhysicalCondition.majorDamage => colorScheme.error,
                    },
                    onSelected: (condition) =>
                        setState(() => _selectedCondition = condition),
                  ),
                  const SizedBox(height: 20),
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
                    enabled: _isEditable,
                    maxLines: 4,
                    minLines: 3,
                    hint: 'Contoh: Kondisi fisik pondasi beton kokoh, grounding terukur 1.8 ohm, panel siap energize PLN...',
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
                              title: '3. CHECKLIST FOTO LAPANGAN 7 SUDUT',
                              isRequired: _isEditable,
                              icon: LucideIcons.camera,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Wajib memuat 7 sudut standar (Lahan, Mesin, dan Panel Tiang).',
                              style: textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      GBadge(
                        label: '$_filledPhotoCount/${_photoSlots.length} foto',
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
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(left: 2, bottom: 8),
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
                                  '· ${category.countLabel}',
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
                                isEditable: _isEditable,
                                isProcessing: _processingSlotId == slot.id,
                                onTap: () => _handleSlotTap(slot),
                                onClear: () => _confirmAndClearPhoto(slot),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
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
                      color: colorScheme.outlineVariant.withValues(alpha: 0.3),
                    ),
                  ),
                ),
                child: GButton(
                  label: isRevision
                      ? 'Kirim Ulang Revisi ($_filledPhotoCount/${_photoSlots.length})'
                      : 'Kirim Hasil Monitoring ($_filledPhotoCount/${_photoSlots.length})',
                  isLoading: _isSubmitting,
                  disabled: _filledPhotoCount < _photoSlots.length,
                  onPressed: _handleSubmit,
                ),
              ),
          ],
        ),
      ),
    );
  }

  bool _shouldShowStatusBanner(StationTask station) {
    if (station.status == StationSurveyStatus.needsRevision &&
        station.reviewNote != null &&
        station.reviewNote!.isNotEmpty) {
      return true;
    }
    return station.status == StationSurveyStatus.approved ||
        station.status == StationSurveyStatus.pendingReview;
  }
}

class _StationHeaderCard extends StatelessWidget {
  const _StationHeaderCard({
    required this.station,
    required this.formattedDate,
  });

  final StationTask station;
  final String formattedDate;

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
  const _StatusFeedbackBanner({required this.station});

  final StationTask station;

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
        station.reviewNote ?? 'Mohon periksa kembali hasil monitoring Anda.',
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
    required this.onTap,
    required this.onClear,
  });

  final MonitoringPhotoSlot slot;
  final bool isEditable;
  final bool isProcessing;
  final VoidCallback onTap;
  final VoidCallback onClear;

  String _subtitleText() {
    if (isProcessing) return 'Memproses watermark & kompresi…';
    if (!slot.isFilled) return slot.angleLabel;
    final bytes = slot.fileSizeBytes;
    if (bytes != null && bytes > 0) {
      final kb = (bytes / 1024).round();
      return '${slot.angleLabel} · $kb KB · Ketuk untuk preview';
    }
    return '${slot.angleLabel} · Terunggah';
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
      onTap: (isEditable || slot.hasLocalFile) && !isProcessing ? onTap : null,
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
  const _PhotoPreviewPage({required this.slot, required this.isEditable});

  final MonitoringPhotoSlot slot;
  final bool isEditable;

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
                  child: Image.file(File(slot.localPath!), fit: BoxFit.contain),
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
