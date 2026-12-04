import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Semi-headless checkbox following the Clean White + Bento Grid design system.
///
/// Renders a crisp `1` px bordered box (`6` dp radius) that smoothly animates
/// to the brand primary color when checked, with optional [label]/[subtitle]
/// slots and support for [tristate].
class GCheckbox extends StatelessWidget {
  const GCheckbox({
    required this.value,
    required this.onChanged,
    this.label,
    this.labelWidget,
    this.subtitle,
    this.subtitleWidget,
    this.tristate = false,
    this.size = 20.0,
    this.borderRadius = 6.0,
    this.activeColor,
    this.checkColor,
    this.borderColor,
    this.animationDuration = const Duration(milliseconds: 180),
    super.key,
  });

  final bool? value;
  final ValueChanged<bool?>? onChanged;
  final String? label;
  final Widget? labelWidget;
  final String? subtitle;
  final Widget? subtitleWidget;
  final bool tristate;
  final double size;
  final double borderRadius;
  final Color? activeColor;
  final Color? checkColor;
  final Color? borderColor;
  final Duration animationDuration;

  bool get _isSelected => value == true || value == null;
  bool get _isEnabled => onChanged != null;

  void _handleTap() {
    if (!_isEnabled) return;
    if (tristate) {
      final next = switch (value) {
        false => true,
        true => null,
        null => false,
      };
      onChanged!(next);
    } else {
      onChanged!(!(value ?? false));
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final resolvedActiveColor = activeColor ?? colorScheme.primary;
    final resolvedCheckColor = checkColor ?? colorScheme.onPrimary;
    final resolvedBorderColor = _isSelected
        ? resolvedActiveColor
        : (borderColor ?? colorScheme.outlineVariant);

    final box = AnimatedContainer(
      duration: animationDuration,
      curve: Curves.easeOutCubic,
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: _isSelected ? resolvedActiveColor : colorScheme.surface,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: _isEnabled
              ? resolvedBorderColor
              : resolvedBorderColor.withValues(alpha: 0.45),
          width: 1.2,
        ),
      ),
      child: Center(
        child: AnimatedSwitcher(
          duration: animationDuration,
          child: switch (value) {
            true => Icon(
              LucideIcons.check,
              key: const ValueKey('checked'),
              size: size * 0.7,
              color: resolvedCheckColor,
            ),
            null => Icon(
              LucideIcons.minus,
              key: const ValueKey('indeterminate'),
              size: size * 0.7,
              color: resolvedCheckColor,
            ),
            false => const SizedBox.shrink(key: ValueKey('unchecked')),
          },
        ),
      ),
    );

    final resolvedLabel =
        labelWidget ??
        (label != null
            ? Text(
                label!,
                style: textTheme.bodyMedium?.copyWith(
                  color: _isEnabled
                      ? colorScheme.onSurface
                      : colorScheme.onSurface.withValues(alpha: 0.45),
                  fontWeight: FontWeight.w500,
                ),
              )
            : null);

    final resolvedSubtitle =
        subtitleWidget ??
        (subtitle != null
            ? Text(
                subtitle!,
                style: textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              )
            : null);

    return Semantics(
      checked: value == true,
      mixed: value == null,
      enabled: _isEnabled,
      child: InkWell(
        onTap: _isEnabled ? _handleTap : null,
        borderRadius: BorderRadius.circular(8),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 40, minWidth: 40),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: resolvedSubtitle != null
                  ? CrossAxisAlignment.start
                  : CrossAxisAlignment.center,
              children: [
                Padding(
                  padding: EdgeInsets.only(
                    top: resolvedSubtitle != null ? 2 : 0,
                  ),
                  child: box,
                ),
                if (resolvedLabel != null || resolvedSubtitle != null) ...[
                  const SizedBox(width: 10),
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ?resolvedLabel,
                        if (resolvedSubtitle != null) ...[
                          const SizedBox(height: 2),
                          resolvedSubtitle,
                        ],
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
