import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:vgreen_mobile/core/theme/bento_tokens.dart';
import 'package:vgreen_mobile/shared/widgets/bento_card.dart';

/// Pulsing skeleton placeholder matching the dashboard Bento status grid,
/// 1-month date slider, and monitoring schedule cards.
class DashboardLoadingSkeleton extends StatefulWidget {
  const DashboardLoadingSkeleton({super.key});

  @override
  State<DashboardLoadingSkeleton> createState() =>
      _DashboardLoadingSkeletonState();
}

class _DashboardLoadingSkeletonState extends State<DashboardLoadingSkeleton>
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
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final cardBackground = isDark
        ? colorScheme.surfaceContainer
        : colorScheme.surfaceContainerLow;
    final boneColor = colorScheme.surfaceContainerHighest;

    return AnimatedBuilder(
      animation: _opacity,
      builder: (context, child) =>
          Opacity(opacity: _opacity.value, child: child),
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          BentoTokens.screenPadding,
          8,
          BentoTokens.screenPadding,
          108,
        ),
        children: [
          // Total Stasiun Bento skeleton
          BentoCard(
            variant: BentoCardVariant.elevated,
            backgroundColor: cardBackground,
            borderSide: BorderSide.none,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    _SkeletonBox(
                      width: 40,
                      height: 40,
                      radius: 12,
                      color: boneColor,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _SkeletonBox(
                            width: 108,
                            height: 14,
                            radius: 6,
                            color: boneColor,
                          ),
                          const SizedBox(height: 6),
                          _SkeletonBox(
                            width: 170,
                            height: 11,
                            radius: 6,
                            color: boneColor,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    _SkeletonBox(
                      width: 36,
                      height: 28,
                      radius: 8,
                      color: boneColor,
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                _SkeletonBox(
                  width: double.infinity,
                  height: 6,
                  radius: 999,
                  color: boneColor,
                ),
              ],
            ),
          ),
          const SizedBox(height: BentoTokens.gridGap),
          // 3 Status Count tiles skeleton
          Row(
            children: [
              Expanded(
                child: _StatusTileSkeleton(
                  cardColor: cardBackground,
                  boneColor: boneColor,
                ),
              ),
              const SizedBox(width: BentoTokens.gridGap),
              Expanded(
                child: _StatusTileSkeleton(
                  cardColor: cardBackground,
                  boneColor: boneColor,
                ),
              ),
              const SizedBox(width: BentoTokens.gridGap),
              Expanded(
                child: _StatusTileSkeleton(
                  cardColor: cardBackground,
                  boneColor: boneColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          // Jadwal Monitoring header skeleton
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _SkeletonBox(
                      width: 148,
                      height: 16,
                      radius: 6,
                      color: boneColor,
                    ),
                    const SizedBox(height: 6),
                    _SkeletonBox(
                      width: 96,
                      height: 11,
                      radius: 6,
                      color: boneColor,
                    ),
                  ],
                ),
              ),
              _SkeletonBox(width: 72, height: 14, radius: 6, color: boneColor),
            ],
          ),
          const SizedBox(height: 12),
          // Horizontal date slider skeleton
          SizedBox(
            height: 82,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: 7,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, _) => _SkeletonBox(
                width: 54,
                height: 82,
                radius: 16,
                color: cardBackground,
              ),
            ),
          ),
          const SizedBox(height: 14),
          // Schedule task cards skeleton
          _TaskCardSkeleton(
            cardColor: isDark
                ? colorScheme.surfaceContainer
                : colorScheme.surface,
            boneColor: boneColor,
          ),
          const SizedBox(height: 10),
          _TaskCardSkeleton(
            cardColor: isDark
                ? colorScheme.surfaceContainer
                : colorScheme.surface,
            boneColor: boneColor,
          ),
        ],
      ),
    );
  }
}

class _StatusTileSkeleton extends StatelessWidget {
  const _StatusTileSkeleton({required this.cardColor, required this.boneColor});

  final Color cardColor;
  final Color boneColor;

  @override
  Widget build(BuildContext context) {
    return BentoCard(
      variant: BentoCardVariant.elevated,
      backgroundColor: cardColor,
      borderSide: BorderSide.none,
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SkeletonBox(width: 56, height: 11, radius: 6, color: boneColor),
          const SizedBox(height: 10),
          _SkeletonBox(width: 32, height: 22, radius: 6, color: boneColor),
        ],
      ),
    );
  }
}

class _TaskCardSkeleton extends StatelessWidget {
  const _TaskCardSkeleton({required this.cardColor, required this.boneColor});

  final Color cardColor;
  final Color boneColor;

  @override
  Widget build(BuildContext context) {
    return BentoCard(
      variant: BentoCardVariant.elevated,
      backgroundColor: cardColor,
      borderSide: BorderSide.none,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _SkeletonBox(width: 110, height: 11, radius: 6, color: boneColor),
              const Spacer(),
              _SkeletonBox(
                width: 68,
                height: 18,
                radius: 999,
                color: boneColor,
              ),
            ],
          ),
          const SizedBox(height: 10),
          _SkeletonBox(width: 190, height: 15, radius: 6, color: boneColor),
          const SizedBox(height: 8),
          _SkeletonBox(width: 230, height: 12, radius: 6, color: boneColor),
          const SizedBox(height: 14),
          _SkeletonBox(
            width: double.infinity,
            height: 1,
            radius: 1,
            color: boneColor,
          ),
          const SizedBox(height: 10),
          _SkeletonBox(width: 170, height: 12, radius: 6, color: boneColor),
        ],
      ),
    );
  }
}

class _SkeletonBox extends StatelessWidget {
  const _SkeletonBox({
    required this.width,
    required this.height,
    required this.radius,
    required this.color,
  });

  final double width;
  final double height;
  final double radius;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

/// Error view shown when dashboard data fails to load, with a retry action.
class DashboardErrorView extends StatelessWidget {
  const DashboardErrorView({required this.onRetry, super.key});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        BentoTokens.screenPadding,
        24,
        BentoTokens.screenPadding,
        108,
      ),
      child: Center(
        child: BentoCard(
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
                'Gagal memuat dashboard',
                textAlign: TextAlign.center,
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Periksa koneksi internet Anda lalu coba lagi.',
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
        ),
      ),
    );
  }
}
