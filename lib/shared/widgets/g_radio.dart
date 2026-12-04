import 'package:material_ui/material_ui.dart';

/// Semi-headless radio button following the Clean White + Bento Grid design system.
///
/// Renders a crisp circular control (`1` px resting border) that smoothly
/// animates to the brand primary color when [value] matches [groupValue],
/// with optional [label] and [subtitle] slots.
class GRadio<T> extends StatelessWidget {
  const GRadio({
    required this.value,
    required this.groupValue,
    required this.onChanged,
    this.label,
    this.labelWidget,
    this.subtitle,
    this.subtitleWidget,
    this.size = 20.0,
    this.activeColor,
    this.borderColor,
    this.animationDuration = const Duration(milliseconds: 180),
    super.key,
  });

  final T value;
  final T? groupValue;
  final ValueChanged<T?>? onChanged;
  final String? label;
  final Widget? labelWidget;
  final String? subtitle;
  final Widget? subtitleWidget;
  final double size;
  final Color? activeColor;
  final Color? borderColor;
  final Duration animationDuration;

  bool get _isSelected => value == groupValue;
  bool get _isEnabled => onChanged != null;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final resolvedActiveColor = activeColor ?? colorScheme.primary;
    final resolvedBorderColor = _isSelected
        ? resolvedActiveColor
        : (borderColor ?? colorScheme.outlineVariant);

    final effectiveBorderColor = _isEnabled
        ? resolvedBorderColor
        : resolvedBorderColor.withValues(alpha: 0.45);
    final effectiveDotColor = _isEnabled
        ? resolvedActiveColor
        : resolvedActiveColor.withValues(alpha: 0.45);

    final radioCircle = AnimatedContainer(
      duration: animationDuration,
      curve: Curves.easeOutCubic,
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: colorScheme.surface,
        border: Border.all(
          color: effectiveBorderColor,
          width: _isSelected ? 1.5 : 1.2,
        ),
      ),
      child: Center(
        child: AnimatedScale(
          duration: animationDuration,
          curve: Curves.easeOutBack,
          scale: _isSelected ? 1.0 : 0.0,
          child: Container(
            width: size * 0.5,
            height: size * 0.5,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: effectiveDotColor,
            ),
          ),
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
      inMutuallyExclusiveGroup: true,
      selected: _isSelected,
      enabled: _isEnabled,
      child: InkWell(
        onTap: _isEnabled ? () => onChanged!(value) : null,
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
                  child: radioCircle,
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
