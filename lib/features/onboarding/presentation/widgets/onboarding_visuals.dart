import 'package:material_ui/material_ui.dart';

import 'package:vgreen_mobile/core/theme/bento_tokens.dart';
import 'package:vgreen_mobile/shared/widgets/bento_card.dart';

const Color _evEmerald = Color(0xFF10B981);
const Color _evAmber = Color(0xFFF59E0B);

/// Slide 1 visual: Custom-painted coordinate map grid with EV station pins.
class OnboardingMappingVisual extends StatelessWidget {
  const OnboardingMappingVisual({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return BentoCard(
      backgroundColor: colorScheme.surfaceContainerLow,
      padding: EdgeInsets.zero,
      child: SizedBox(
        height: 256,
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _MapGridPainter(
                  gridColor: colorScheme.outlineVariant.withValues(alpha: 0.45),
                  routeColor: colorScheme.primary.withValues(alpha: 0.35),
                ),
              ),
            ),
            const Positioned(
              top: 28,
              left: 24,
              child: _MapPinChip(
                icon: Icons.bolt_rounded,
                label: 'SPKLU 120 kW',
                accent: _evEmerald,
              ),
            ),
            Positioned(
              top: 88,
              right: 22,
              child: _MapPinChip(
                icon: Icons.ev_station_rounded,
                label: 'Swap Station',
                accent: colorScheme.primary,
              ),
            ),
            const Positioned(
              bottom: 66,
              left: 56,
              child: _MapPinChip(
                icon: Icons.construction_rounded,
                label: 'Konstruksi',
                accent: _evAmber,
              ),
            ),
            Positioned(
              left: 14,
              right: 14,
              bottom: 14,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: colorScheme.surface.withValues(alpha: 0.94),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: colorScheme.outlineVariant),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.my_location_rounded,
                      size: 16,
                      color: colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '-6.2088° S, 106.8456° E',
                        style: textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: colorScheme.onSurface,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: _evEmerald.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        'GPS Akurat',
                        style: textTheme.labelSmall?.copyWith(
                          color: _evEmerald,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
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

/// Slide 2 visual: 3-stage Bento lifecycle pipeline from construction to active.
class OnboardingLifecycleVisual extends StatelessWidget {
  const OnboardingLifecycleVisual({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return BentoCard(
      backgroundColor: colorScheme.surfaceContainerLow,
      padding: const EdgeInsets.all(14),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _LifecycleStageTile(
            step: '01',
            title: 'Survei & Konstruksi',
            status: 'Progres 65%',
            accent: _evAmber,
            progress: 0.65,
          ),
          const SizedBox(height: 10),
          _LifecycleStageTile(
            step: '02',
            title: 'Operasional Aktif',
            status: '99.2% Uptime',
            accent: _evEmerald,
            progress: 0.99,
          ),
          const SizedBox(height: 10),
          _LifecycleStageTile(
            step: '03',
            title: 'Maintenance Terjadwal',
            status: 'Siap Inspeksi',
            accent: colorScheme.primary,
            progress: 0.45,
          ),
        ],
      ),
    );
  }
}

/// Slide 3 visual: Asymmetric Bento mosaic previewing field survey metrics.
class OnboardingBentoMosaicVisual extends StatelessWidget {
  const OnboardingBentoMosaicVisual({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        BentoCard(
          backgroundColor: colorScheme.primary,
          borderSide: BorderSide.none,
          padding: const EdgeInsets.all(18),
          child: SizedBox(
            height: 108,
            child: Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: _EnergyWavePainter(
                      color: colorScheme.onPrimary.withValues(alpha: 0.16),
                    ),
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Kapasitas Terpasang',
                          style: textTheme.labelMedium?.copyWith(
                            color: colorScheme.onPrimary.withValues(
                              alpha: 0.85,
                            ),
                          ),
                        ),
                        Icon(
                          Icons.electric_bolt_rounded,
                          size: 18,
                          color: colorScheme.onPrimary,
                        ),
                      ],
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          '120',
                          style: textTheme.displaySmall?.copyWith(
                            color: colorScheme.onPrimary,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -1.0,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'kW DC Fast',
                          style: textTheme.titleSmall?.copyWith(
                            color: colorScheme.onPrimary.withValues(alpha: 0.9),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: BentoTokens.gridGap),
        Row(
          children: [
            Expanded(
              child: BentoCard(
                backgroundColor: colorScheme.surfaceContainerLow,
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: _evEmerald.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        'ONLINE',
                        style: textTheme.labelSmall?.copyWith(
                          color: _evEmerald,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '2 / 2 Port',
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colorScheme.onSurface,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      'CCS2 • Type 2',
                      style: textTheme.labelSmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: BentoTokens.gridGap),
            Expanded(
              child: BentoCard(
                backgroundColor: colorScheme.surfaceContainer,
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.photo_camera_outlined,
                      size: 20,
                      color: colorScheme.primary,
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Audit Lapangan',
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colorScheme.onSurface,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      'Foto & Catatan',
                      style: textTheme.labelSmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _MapPinChip extends StatelessWidget {
  const _MapPinChip({
    required this.icon,
    required this.label,
    required this.accent,
  });

  final IconData icon;
  final String label;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: accent.withValues(alpha: 0.4)),
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(7),
            ),
            child: Icon(icon, size: 13, color: accent),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}

class _LifecycleStageTile extends StatelessWidget {
  const _LifecycleStageTile({
    required this.step,
    required this.title,
    required this.status,
    required this.accent,
    required this.progress,
  });

  final String step;
  final String title;
  final String status;
  final Color accent;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  step,
                  style: textTheme.labelSmall?.copyWith(
                    color: accent,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colorScheme.onSurface,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                status,
                style: textTheme.labelSmall?.copyWith(
                  color: accent,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 5,
              backgroundColor: colorScheme.surfaceContainerHighest,
              valueColor: AlwaysStoppedAnimation<Color>(accent),
            ),
          ),
        ],
      ),
    );
  }
}

class _MapGridPainter extends CustomPainter {
  const _MapGridPainter({required this.gridColor, required this.routeColor});

  final Color gridColor;
  final Color routeColor;

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;

    const step = 28.0;
    for (double x = 0; x <= size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 0; y <= size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final routePaint = Paint()
      ..color = routeColor
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final path = Path()
      ..moveTo(42, 48)
      ..quadraticBezierTo(size.width * 0.55, 42, size.width * 0.72, 104)
      ..quadraticBezierTo(size.width * 0.62, 168, 92, 174);

    canvas.drawPath(path, routePaint);
  }

  @override
  bool shouldRepaint(covariant _MapGridPainter oldDelegate) {
    return oldDelegate.gridColor != gridColor ||
        oldDelegate.routeColor != routeColor;
  }
}

class _EnergyWavePainter extends CustomPainter {
  const _EnergyWavePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final path = Path()
      ..moveTo(0, size.height * 0.78)
      ..cubicTo(
        size.width * 0.25,
        size.height * 0.42,
        size.width * 0.55,
        size.height * 0.95,
        size.width,
        size.height * 0.35,
      );

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _EnergyWavePainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
