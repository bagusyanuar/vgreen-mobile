import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Visual style variants for [GChip].
enum GChipVariant { tonal, outlined, solid }

/// Semantic color tones for [GChip] aligned with EV field-survey accents.
enum GChipTone { primary, neutral, success, warning, error }

/// Size presets for [GChip].
enum GChipSize { small, medium, large }

/// Semi-headless interactive chip for filters, selectable options, and
/// removable tags.
///
/// Uses layered Material 3 tonal surfaces, `180` ms animated state transitions,
/// and slot-based composition ([leading], [child]/[label], [count], [trailing],
/// and [onDeleted]) without generic Material `FilterChip` layout jumps.
class GChip extends StatelessWidget {
  const GChip({
    this.label,
    this.child,
    this.leading,
    this.trailing,
    this.count,
    this.selected = false,
    this.showCheckmark = false,
    this.showDot = false,
    this.enabled = true,
    this.variant = GChipVariant.tonal,
    this.tone = GChipTone.primary,
    this.size = GChipSize.medium,
    this.borderRadius = 999.0,
    this.onTap,
    this.onSelected,
    this.onDeleted,
    this.deleteTooltip = 'Hapus',
    this.backgroundColor,
    this.selectedBackgroundColor,
    this.foregroundColor,
    this.borderColor,
    this.padding,
    super.key,
  }) : assert(
         label != null || child != null,
         'Either label or child must be provided to GChip.',
       );

  final String? label;
  final Widget? child;
  final Widget? leading;
  final Widget? trailing;

  /// Optional compact counter displayed inside the chip (e.g. filter count).
  final int? count;

  final bool selected;
  final bool showCheckmark;
  final bool showDot;
  final bool enabled;
  final GChipVariant variant;
  final GChipTone tone;
  final GChipSize size;
  final double borderRadius;
  final VoidCallback? onTap;
  final ValueChanged<bool>? onSelected;
  final VoidCallback? onDeleted;
  final String deleteTooltip;
  final Color? backgroundColor;
  final Color? selectedBackgroundColor;
  final Color? foregroundColor;
  final Color? borderColor;
  final EdgeInsetsGeometry? padding;

  bool get _isInteractive =>
      enabled && (onTap != null || onSelected != null || onDeleted != null);

  EdgeInsetsGeometry get _resolvedPadding =>
      padding ??
      switch (size) {
        GChipSize.small => const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 6,
        ),
        GChipSize.medium => const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 8,
        ),
        GChipSize.large => const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 10,
        ),
      };

  (Color accent, Color onSolid) _resolveToneColors(ColorScheme colorScheme) {
    return switch (tone) {
      GChipTone.primary => (colorScheme.primary, colorScheme.onPrimary),
      GChipTone.neutral => (
        colorScheme.onSurfaceVariant,
        colorScheme.inverseSurface,
      ),
      GChipTone.success => (const Color(0xFF10B981), Colors.white),
      GChipTone.warning => (const Color(0xFFD97706), Colors.white),
      GChipTone.error => (const Color(0xFFEF4444), Colors.white),
    };
  }

  void _handleTap() {
    if (!enabled) return;
    onSelected?.call(!selected);
    onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final (accent, onSolid) = _resolveToneColors(colorScheme);

    final Color resolvedBg = selected
        ? (selectedBackgroundColor ??
              switch (variant) {
                GChipVariant.tonal => accent.withValues(alpha: 0.14),
                GChipVariant.outlined => accent.withValues(alpha: 0.10),
                GChipVariant.solid => accent,
              })
        : (backgroundColor ??
              switch (variant) {
                GChipVariant.tonal => colorScheme.surfaceContainerLow,
                GChipVariant.outlined => colorScheme.surface,
                GChipVariant.solid => colorScheme.surfaceContainerHighest,
              });

    final Color resolvedFg =
        foregroundColor ??
        (selected
            ? switch (variant) {
                GChipVariant.solid => onSolid,
                GChipVariant.tonal || GChipVariant.outlined =>
                  tone == GChipTone.neutral ? colorScheme.onSurface : accent,
              }
            : colorScheme.onSurfaceVariant);

    final Color resolvedBorder =
        borderColor ??
        (selected
            ? switch (variant) {
                GChipVariant.solid => Colors.transparent,
                GChipVariant.tonal ||
                GChipVariant.outlined => accent.withValues(
                  alpha: tone == GChipTone.neutral ? 0.55 : 0.75,
                ),
              }
            : switch (variant) {
                GChipVariant.tonal => colorScheme.outlineVariant.withValues(
                  alpha: 0.45,
                ),
                GChipVariant.outlined => colorScheme.outlineVariant.withValues(
                  alpha: 0.85,
                ),
                GChipVariant.solid => Colors.transparent,
              });

    final textStyle = switch (size) {
      GChipSize.small => theme.textTheme.labelSmall,
      GChipSize.medium => theme.textTheme.labelMedium,
      GChipSize.large => theme.textTheme.labelLarge,
    }?.copyWith(color: resolvedFg, fontWeight: FontWeight.w600);

    final iconSize = switch (size) {
      GChipSize.small => 13.0,
      GChipSize.medium => 15.0,
      GChipSize.large => 16.0,
    };

    final dotSize = switch (size) {
      GChipSize.small => 6.0,
      GChipSize.medium => 7.0,
      GChipSize.large => 8.0,
    };

    final dotColor = (selected && variant == GChipVariant.solid)
        ? onSolid
        : accent;

    final radius = BorderRadius.circular(borderRadius);
    final hasTapAction = enabled && (onTap != null || onSelected != null);

    return Opacity(
      opacity: enabled ? 1.0 : 0.48,
      child: Material(
        color: Colors.transparent,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            color: resolvedBg,
            borderRadius: radius,
            border: Border.all(color: resolvedBorder, width: 1.0),
          ),
          child: InkWell(
            onTap: hasTapAction ? _handleTap : null,
            borderRadius: radius,
            splashColor: _isInteractive ? accent.withValues(alpha: 0.12) : null,
            child: Padding(
              padding: _resolvedPadding,
              child: DefaultTextStyle.merge(
                style: textStyle,
                child: IconTheme.merge(
                  data: IconThemeData(color: resolvedFg, size: iconSize),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (showCheckmark && selected) ...[
                        Icon(LucideIcons.check, size: iconSize),
                        const SizedBox(width: 6),
                      ] else if (showDot) ...[
                        Container(
                          width: dotSize,
                          height: dotSize,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: dotColor,
                          ),
                        ),
                        const SizedBox(width: 6),
                      ] else if (leading != null) ...[
                        leading!,
                        const SizedBox(width: 6),
                      ],
                      Flexible(
                        child:
                            child ??
                            Text(
                              label!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                      ),
                      if (count != null) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: selected && variant == GChipVariant.solid
                                ? onSolid.withValues(alpha: 0.2)
                                : resolvedFg.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            '$count',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: resolvedFg,
                              fontWeight: FontWeight.w700,
                              fontSize: size == GChipSize.small ? 10 : 11,
                            ),
                          ),
                        ),
                      ],
                      if (trailing != null) ...[
                        const SizedBox(width: 6),
                        trailing!,
                      ],
                      if (onDeleted != null) ...[
                        const SizedBox(width: 4),
                        InkWell(
                          onTap: enabled ? onDeleted : null,
                          borderRadius: BorderRadius.circular(999),
                          child: Semantics(
                            button: true,
                            label: deleteTooltip,
                            child: Padding(
                              padding: const EdgeInsets.all(2),
                              child: Icon(
                                LucideIcons.x,
                                size: iconSize - 1,
                                color: resolvedFg.withValues(alpha: 0.8),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
