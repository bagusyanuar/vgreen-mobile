import 'package:material_ui/material_ui.dart';

/// Size presets for [GSwitch].
enum GSwitchSize { small, medium, large }

/// Semi-headless toggle switch following the Clean White + Bento Grid design system.
///
/// Renders a pill track (`1.2` px resting border) with a smoothly sliding
/// circular thumb and optional [label]/[subtitle] slots.
class GSwitch extends StatelessWidget {
  const GSwitch({
    required this.value,
    required this.onChanged,
    this.label,
    this.labelWidget,
    this.subtitle,
    this.subtitleWidget,
    this.size = GSwitchSize.medium,
    this.activeColor,
    this.inactiveColor,
    this.thumbColor,
    this.borderColor,
    this.animationDuration = const Duration(milliseconds: 180),
    super.key,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? label;
  final Widget? labelWidget;
  final String? subtitle;
  final Widget? subtitleWidget;
  final GSwitchSize size;
  final Color? activeColor;
  final Color? inactiveColor;
  final Color? thumbColor;
  final Color? borderColor;
  final Duration animationDuration;

  bool get _isEnabled => onChanged != null;

  (double width, double height, double thumbSize) get _dimensions =>
      switch (size) {
        GSwitchSize.small => (36.0, 20.0, 14.0),
        GSwitchSize.medium => (44.0, 24.0, 18.0),
        GSwitchSize.large => (52.0, 28.0, 22.0),
      };

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final (trackWidth, trackHeight, thumbSize) = _dimensions;

    final resolvedActiveColor = activeColor ?? colorScheme.primary;
    final resolvedInactiveColor =
        inactiveColor ?? colorScheme.surfaceContainerHighest;
    final resolvedBorderColor = value
        ? resolvedActiveColor
        : (borderColor ?? colorScheme.outlineVariant);

    final effectiveTrackColor = value
        ? (_isEnabled
              ? resolvedActiveColor
              : resolvedActiveColor.withValues(alpha: 0.45))
        : (_isEnabled
              ? resolvedInactiveColor
              : resolvedInactiveColor.withValues(alpha: 0.45));
    final effectiveBorderColor = _isEnabled
        ? resolvedBorderColor
        : resolvedBorderColor.withValues(alpha: 0.45);
    final effectiveThumbColor =
        thumbColor ??
        (value ? colorScheme.onPrimary : colorScheme.surfaceContainerLowest);

    final track = AnimatedContainer(
      duration: animationDuration,
      curve: Curves.easeOutCubic,
      width: trackWidth,
      height: trackHeight,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(trackHeight / 2),
        color: effectiveTrackColor,
        border: Border.all(color: effectiveBorderColor, width: 1.2),
      ),
      child: AnimatedAlign(
        duration: animationDuration,
        curve: Curves.easeOutCubic,
        alignment: value ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          width: thumbSize,
          height: thumbSize,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: effectiveThumbColor,
            boxShadow: [
              BoxShadow(
                color: colorScheme.shadow.withValues(alpha: 0.14),
                blurRadius: 2,
                offset: const Offset(0, 1),
              ),
            ],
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
      toggled: value,
      enabled: _isEnabled,
      child: InkWell(
        onTap: _isEnabled ? () => onChanged!(!value) : null,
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
                  child: track,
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
