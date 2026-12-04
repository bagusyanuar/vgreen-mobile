import 'package:material_ui/material_ui.dart';

/// Visual style variants for [GBadge].
enum GBadgeVariant { tonal, solid, outlined }

/// Semantic color tones for [GBadge].
enum GBadgeTone { primary, neutral, success, warning, error }

/// Size presets for [GBadge].
enum GBadgeSize { small, medium, large }

/// Semi-headless status/tag badge following the Clean White + Bento Grid
/// design system.
///
/// Supports [GBadgeVariant], [GBadgeTone], [GBadgeSize], an optional status dot
/// ([showDot]), slot-based [leading]/[trailing]/[child] composition, and
/// custom color/radius overrides.
class GBadge extends StatelessWidget {
  const GBadge({
    this.label,
    this.child,
    this.leading,
    this.trailing,
    this.variant = GBadgeVariant.tonal,
    this.tone = GBadgeTone.primary,
    this.size = GBadgeSize.medium,
    this.showDot = false,
    this.borderRadius = 999.0,
    this.backgroundColor,
    this.foregroundColor,
    this.borderColor,
    this.padding,
    this.onTap,
    super.key,
  }) : assert(
         label != null || child != null,
         'Either label or child must be provided to GBadge.',
       );

  final String? label;
  final Widget? child;
  final Widget? leading;
  final Widget? trailing;
  final GBadgeVariant variant;
  final GBadgeTone tone;
  final GBadgeSize size;
  final bool showDot;
  final double borderRadius;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final Color? borderColor;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;

  EdgeInsetsGeometry get _resolvedPadding =>
      padding ??
      switch (size) {
        GBadgeSize.small => const EdgeInsets.symmetric(
          horizontal: 6,
          vertical: 2,
        ),
        GBadgeSize.medium => const EdgeInsets.symmetric(
          horizontal: 8,
          vertical: 4,
        ),
        GBadgeSize.large => const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 6,
        ),
      };

  (Color accent, Color onSolid) _resolveToneColors(ColorScheme colorScheme) {
    return switch (tone) {
      GBadgeTone.primary => (colorScheme.primary, colorScheme.onPrimary),
      GBadgeTone.neutral => (
        colorScheme.onSurfaceVariant,
        colorScheme.inverseSurface,
      ),
      GBadgeTone.success => (const Color(0xFF16A34A), Colors.white),
      GBadgeTone.warning => (const Color(0xFFD97706), Colors.white),
      GBadgeTone.error => (colorScheme.error, colorScheme.onError),
    };
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final (accent, onSolid) = _resolveToneColors(colorScheme);

    final resolvedBg =
        backgroundColor ??
        switch (variant) {
          GBadgeVariant.tonal => accent.withValues(alpha: 0.12),
          GBadgeVariant.solid => accent,
          GBadgeVariant.outlined => colorScheme.surface,
        };

    final resolvedFg =
        foregroundColor ??
        switch (variant) {
          GBadgeVariant.tonal || GBadgeVariant.outlined => accent,
          GBadgeVariant.solid => onSolid,
        };

    final resolvedBorder =
        borderColor ??
        switch (variant) {
          GBadgeVariant.outlined => accent.withValues(alpha: 0.45),
          GBadgeVariant.tonal || GBadgeVariant.solid => Colors.transparent,
        };

    final textStyle = switch (size) {
      GBadgeSize.small => textTheme.labelSmall,
      GBadgeSize.medium => textTheme.labelMedium,
      GBadgeSize.large => textTheme.labelLarge,
    }?.copyWith(color: resolvedFg, fontWeight: FontWeight.w600);

    final dotSize = switch (size) {
      GBadgeSize.small => 5.0,
      GBadgeSize.medium => 6.0,
      GBadgeSize.large => 7.0,
    };

    final radius = BorderRadius.circular(borderRadius);

    final content = Padding(
      padding: _resolvedPadding,
      child: DefaultTextStyle.merge(
        style: textStyle,
        child: IconTheme.merge(
          data: IconThemeData(color: resolvedFg, size: 14),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (showDot) ...[
                Container(
                  width: dotSize,
                  height: dotSize,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: resolvedFg,
                  ),
                ),
                const SizedBox(width: 6),
              ],
              if (leading != null) ...[leading!, const SizedBox(width: 4)],
              child ?? Text(label!),
              if (trailing != null) ...[const SizedBox(width: 4), trailing!],
            ],
          ),
        ),
      ),
    );

    return Material(
      color: resolvedBg,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: resolvedBorder, width: 1.0),
      ),
      child: onTap != null
          ? InkWell(borderRadius: radius, onTap: onTap, child: content)
          : content,
    );
  }
}
