import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:vgreen_mobile/core/error/failures.dart';
import 'package:vgreen_mobile/core/theme/bento_tokens.dart';
import 'package:vgreen_mobile/core/utils/map_launcher.dart';
import 'package:vgreen_mobile/features/monitoring/presentation/providers/monitoring_providers.dart';
import 'package:vgreen_mobile/features/stations/domain/entities/station_detail.dart';
import 'package:vgreen_mobile/shared/widgets/bento_card.dart';
import 'package:vgreen_mobile/shared/widgets/g_badge.dart';
import 'package:vgreen_mobile/shared/widgets/g_button.dart';

/// Opens the reusable station detail bottom sheet.
///
/// Pass [initialDetail] when already loaded (e.g. from `MonitoringDetailPage`)
/// to render immediately, or omit it to fetch `GET /api/v1/stations/{id}` on
/// demand (e.g. from `StationsPage`).
Future<void> showStationDetailSheet(
  BuildContext context, {
  required String stationId,
  StationDetailInfo? initialDetail,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => FractionallySizedBox(
      heightFactor: 0.85,
      child: StationDetailBottomSheet(
        stationId: stationId,
        initialDetail: initialDetail,
      ),
    ),
  );
}

/// Reusable bottom sheet presenting station metadata, technical specs,
/// landlord info, and active charger machines (`GET /api/v1/stations/{id}`).
class StationDetailBottomSheet extends ConsumerWidget {
  const StationDetailBottomSheet({
    required this.stationId,
    this.initialDetail,
    super.key,
  });

  final String stationId;
  final StationDetailInfo? initialDetail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = initialDetail;
    if (detail != null) {
      return _StationDetailContent(detail: detail);
    }

    final detailAsync = ref.watch(stationDetailProvider(stationId));
    return detailAsync.when(
      skipLoadingOnRefresh: false,
      loading: () => const _StationDetailSkeleton(),
      error: (error, _) => _StationDetailError(
        message: error is Failure
            ? error.message
            : 'Gagal memuat detail stasiun.',
        onRetry: () => ref.invalidate(stationDetailProvider(stationId)),
      ),
      data: (loaded) => _StationDetailContent(detail: loaded),
    );
  }
}

class _StationDetailContent extends ConsumerStatefulWidget {
  const _StationDetailContent({required this.detail});

  final StationDetailInfo detail;

  @override
  ConsumerState<_StationDetailContent> createState() =>
      _StationDetailContentState();
}

class _StationDetailContentState extends ConsumerState<_StationDetailContent> {
  bool _isOpeningRoute = false;

  GBadgeTone _statusTone(String statusId) {
    return switch (statusId.toUpperCase()) {
      'OPERATIONAL' => GBadgeTone.success,
      'ONSITE' => GBadgeTone.primary,
      'CONSTRUCTION' => GBadgeTone.primary,
      'ON_HOLD' => GBadgeTone.warning,
      _ => GBadgeTone.neutral,
    };
  }

  GBadgeTone _machineStatusTone(String status) {
    return switch (status.toUpperCase()) {
      'OPERATIONAL' => GBadgeTone.success,
      'ONSITE' => GBadgeTone.primary,
      'OFFLINE' => GBadgeTone.warning,
      'MAINTENANCE' => GBadgeTone.primary,
      'FAULT' || 'BROKEN' => GBadgeTone.error,
      _ => GBadgeTone.neutral,
    };
  }

  String _machineStatusLabel(String status) {
    return switch (status.toUpperCase()) {
      'OPERATIONAL' => 'Go Live',
      'ONSITE' => 'On Site',
      'OFFLINE' => 'Offline',
      'MAINTENANCE' => 'Maintenance',
      'FAULT' || 'BROKEN' => 'Gangguan',
      _ => status,
    };
  }

  Future<void> _openRoute() async {
    if (_isOpeningRoute) return;
    final detail = widget.detail;
    if (!MapLauncher.hasValidCoordinates(detail.latitude, detail.longitude)) {
      return;
    }

    setState(() => _isOpeningRoute = true);
    try {
      final origin = await ref
          .read(monitoringPhotoServiceProvider)
          .tryGetCurrentCoordinates();
      final opened = await MapLauncher.openRouteToCoordinates(
        destinationLatitude: detail.latitude!,
        destinationLongitude: detail.longitude!,
        originLatitude: origin?.latitude,
        originLongitude: origin?.longitude,
        destinationLabel: detail.code.isNotEmpty
            ? '${detail.code} - ${detail.name}'
            : detail.name,
      );
      if (!mounted || opened) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tidak dapat membuka aplikasi peta.')),
      );
    } finally {
      if (mounted) {
        setState(() => _isOpeningRoute = false);
      }
    }
  }

  Future<void> _callLandlord(String phone) async {
    final sanitized = phone.replaceAll(RegExp(r'[^0-9+]'), '');
    if (sanitized.isEmpty) return;
    final uri = Uri(scheme: 'tel', path: sanitized);
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!mounted || opened) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Tidak dapat membuka aplikasi telepon.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final detail = widget.detail;
    final hasCoords = MapLauncher.hasValidCoordinates(
      detail.latitude,
      detail.longitude,
    );
    final region = detail.regionSummary;
    final hasLandlord =
        detail.landlordTypeName != null ||
        detail.landlordName != null ||
        detail.landlordPhone != null;

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        BentoTokens.screenPadding,
        4,
        BentoTokens.screenPadding,
        28,
      ),
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (detail.code.isNotEmpty)
              GBadge(
                label: detail.code,
                size: GBadgeSize.small,
                tone: GBadgeTone.neutral,
              ),
            if (detail.facilityTypeName != null)
              GBadge(
                label: detail.facilityTypeName!,
                size: GBadgeSize.small,
                tone: GBadgeTone.primary,
              ),
            GBadge(
              label: detail.statusName,
              size: GBadgeSize.small,
              tone: _statusTone(detail.statusId),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          detail.name,
          style: textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
            color: colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 14),
        _DetailSectionCard(
          title: 'Lokasi Stasiun',
          icon: LucideIcons.mapPin,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                detail.address ?? '-',
                style: textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurface,
                  height: 1.4,
                ),
              ),
              if (region.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  region,
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
              if (hasCoords) ...[
                const SizedBox(height: 12),
                GButton(
                  label: _isOpeningRoute ? 'Memuat rute...' : 'Buka Rute',
                  variant: GButtonVariant.tonal,
                  size: GButtonSize.small,
                  leading: const Icon(LucideIcons.navigation, size: 15),
                  isLoading: _isOpeningRoute,
                  onPressed: _openRoute,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        _DetailSectionCard(
          title: 'Spesifikasi Teknis',
          icon: LucideIcons.zap,
          child: Column(
            children: [
              _InfoRow(
                label: 'Kapasitas Daya',
                value: detail.powerCapacityKw != null
                    ? '${detail.powerCapacityKw} kW'
                    : '-',
              ),
              const SizedBox(height: 8),
              _InfoRow(label: 'Tipe Socket', value: detail.socketTypes ?? '-'),
              const SizedBox(height: 8),
              _InfoRow(
                label: 'Jumlah Slot / Gun',
                value: detail.slotCount != null ? '${detail.slotCount}' : '-',
              ),
            ],
          ),
        ),
        if (hasLandlord) ...[
          const SizedBox(height: 12),
          _DetailSectionCard(
            title: 'Informasi Lahan',
            icon: LucideIcons.building2,
            child: Column(
              children: [
                if (detail.landlordTypeName != null) ...[
                  _InfoRow(
                    label: 'Tipe Lahan',
                    value: detail.landlordTypeName!,
                  ),
                  const SizedBox(height: 8),
                ],
                if (detail.landlordName != null) ...[
                  _InfoRow(label: 'Pemilik / PIC', value: detail.landlordName!),
                  const SizedBox(height: 8),
                ],
                if (detail.landlordPhone != null)
                  Row(
                    children: [
                      Expanded(
                        child: _InfoRow(
                          label: 'Kontak',
                          value: detail.landlordPhone!,
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filledTonal(
                        tooltip: 'Hubungi pemilik lahan',
                        onPressed: () => _callLandlord(detail.landlordPhone!),
                        icon: const Icon(LucideIcons.phone, size: 16),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 12),
        _DetailSectionCard(
          title: 'Daftar Mesin (${detail.machines.length})',
          icon: LucideIcons.cpu,
          child: detail.machines.isEmpty
              ? Text(
                  'Belum ada mesin terdaftar di stasiun ini.',
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                )
              : Column(
                  children: [
                    for (var i = 0; i < detail.machines.length; i++) ...[
                      if (i > 0)
                        Divider(
                          height: 16,
                          color: colorScheme.outlineVariant.withValues(
                            alpha: 0.35,
                          ),
                        ),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  detail.machines[i].name,
                                  style: textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: colorScheme.onSurface,
                                  ),
                                ),
                                if (detail.machines[i].specSummary.isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 2),
                                    child: Text(
                                      detail.machines[i].specSummary,
                                      style: textTheme.bodySmall?.copyWith(
                                        color: colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                                if (detail.machines[i].serialNumber != null)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 2),
                                    child: Text(
                                      'SN: ${detail.machines[i].serialNumber}',
                                      style: textTheme.labelSmall?.copyWith(
                                        color: colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          GBadge(
                            label: _machineStatusLabel(
                              detail.machines[i].status,
                            ),
                            size: GBadgeSize.small,
                            tone: _machineStatusTone(detail.machines[i].status),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
        ),
      ],
    );
  }
}

class _DetailSectionCard extends StatelessWidget {
  const _DetailSectionCard({
    required this.title,
    required this.icon,
    required this.child,
  });

  final String title;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return BentoCard(
      variant: BentoCardVariant.tonal,
      backgroundColor: colorScheme.surfaceContainerLow,
      padding: const EdgeInsets.all(14),
      borderSide: BorderSide(
        color: colorScheme.outlineVariant.withValues(alpha: 0.3),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(icon, size: 15, color: colorScheme.primary),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: colorScheme.onSurface,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: Text(
            label,
            style: textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 3,
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _StationDetailSkeleton extends StatelessWidget {
  const _StationDetailSkeleton();

  @override
  Widget build(BuildContext context) {
    final boneColor = Theme.of(context).colorScheme.surfaceContainerHighest;

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        BentoTokens.screenPadding,
        8,
        BentoTokens.screenPadding,
        28,
      ),
      children: [
        Container(
          height: 26,
          width: 180,
          decoration: BoxDecoration(
            color: boneColor,
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        const SizedBox(height: 14),
        for (var i = 0; i < 3; i++) ...[
          if (i > 0) const SizedBox(height: 12),
          Container(
            height: 112,
            decoration: BoxDecoration(
              color: boneColor,
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ],
      ],
    );
  }
}

class _StationDetailError extends StatelessWidget {
  const _StationDetailError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.all(BentoTokens.screenPadding),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(LucideIcons.cloudOff, size: 32, color: colorScheme.error),
            const SizedBox(height: 10),
            Text(
              message,
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(LucideIcons.refreshCw, size: 16),
              label: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }
}
