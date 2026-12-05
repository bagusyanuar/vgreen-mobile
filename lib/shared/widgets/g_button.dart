import 'package:material_ui/material_ui.dart';

/// Visual hierarchy variants for [GButton].
enum GButtonVariant { primary, tonal, outlined, text }

/// Size presets for [GButton].
enum GButtonSize { small, medium, large }

/// Reusable button following the Clean White + Bento Grid design system.
///
/// Supports [GButtonVariant] hierarchy, [GButtonSize] presets, built-in
/// [isLoading] and [disabled] states, slot-based [child]/[leading] composition,
/// an icon-only [GButton.icon] constructor, and [ButtonStyle] overrides.
class GButton extends StatelessWidget {
  const GButton({
    required this.onPressed,
    this.label,
    this.child,
    this.leading,
    this.variant = GButtonVariant.primary,
    this.size = GButtonSize.medium,
    this.isLoading = false,
    this.disabled = false,
    this.isFullWidth = true,
    this.borderRadius,
    this.tooltip,
    this.style,
    super.key,
  }) : icon = null,
       _isIconOnly = false,
       assert(
         label != null || child != null,
         'Either label or child must be provided to GButton.',
       );

  /// Creates a square icon-only button sharing [GButton] variants and sizes.
  const GButton.icon({
    required Widget this.icon,
    required this.onPressed,
    this.variant = GButtonVariant.primary,
    this.size = GButtonSize.medium,
    this.isLoading = false,
    this.disabled = false,
    this.borderRadius,
    this.tooltip,
    this.style,
    super.key,
  }) : label = null,
       child = null,
       leading = null,
       isFullWidth = false,
       _isIconOnly = true;

  final VoidCallback? onPressed;
  final String? label;
  final Widget? child;
  final Widget? leading;
  final Widget? icon;
  final GButtonVariant variant;
  final GButtonSize size;
  final bool isLoading;
  final bool disabled;
  final bool isFullWidth;
  final double? borderRadius;
  final String? tooltip;
  final bool _isIconOnly;

  /// Optional [ButtonStyle] merged on top of the variant's default style.
  final ButtonStyle? style;

  double get _resolvedBorderRadius =>
      borderRadius ??
      switch (size) {
        GButtonSize.small => 8.0,
        GButtonSize.medium => 10.0,
        GButtonSize.large => 12.0,
      };

  double get _height => switch (size) {
    GButtonSize.small => 40.0,
    GButtonSize.medium => 48.0,
    GButtonSize.large => 56.0,
  };

  EdgeInsetsGeometry get _padding => _isIconOnly
      ? EdgeInsets.zero
      : switch (size) {
          GButtonSize.small => const EdgeInsets.symmetric(horizontal: 14),
          GButtonSize.medium => const EdgeInsets.symmetric(horizontal: 20),
          GButtonSize.large => const EdgeInsets.symmetric(horizontal: 24),
        };

  ButtonStyle _buildBaseStyle(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(_resolvedBorderRadius),
    );
    final minimumSize = _isIconOnly
        ? Size(_height, _height)
        : (isFullWidth ? Size.fromHeight(_height) : Size(48, _height));
    final fixedSize = _isIconOnly ? Size(_height, _height) : null;

    return switch (variant) {
      GButtonVariant.primary => FilledButton.styleFrom(
        minimumSize: minimumSize,
        fixedSize: fixedSize,
        padding: _padding,
        shape: shape,
        disabledBackgroundColor: colorScheme.primary.withValues(alpha: 0.32),
        disabledForegroundColor: colorScheme.onPrimary.withValues(alpha: 0.85),
      ),
      GButtonVariant.tonal => FilledButton.styleFrom(
        minimumSize: minimumSize,
        fixedSize: fixedSize,
        padding: _padding,
        shape: shape,
      ),
      GButtonVariant.outlined => OutlinedButton.styleFrom(
        minimumSize: minimumSize,
        fixedSize: fixedSize,
        padding: _padding,
        shape: shape,
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
      GButtonVariant.text => TextButton.styleFrom(
        minimumSize: minimumSize,
        fixedSize: fixedSize,
        padding: _padding,
        shape: shape,
      ),
    };
  }

  Widget _buildContent(BuildContext context) {
    if (isLoading) {
      final colorScheme = Theme.of(context).colorScheme;
      final indicatorColor = switch (variant) {
        GButtonVariant.primary => colorScheme.onPrimary,
        GButtonVariant.tonal => colorScheme.onSecondaryContainer,
        GButtonVariant.outlined || GButtonVariant.text => colorScheme.primary,
      };

      return SizedBox(
        width: 18,
        height: 18,
        child: CircularProgressIndicator(strokeWidth: 2, color: indicatorColor),
      );
    }

    if (_isIconOnly) return icon!;

    final content =
        child ?? Text(label!, maxLines: 1, overflow: TextOverflow.ellipsis);
    if (leading == null) return content;

    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        leading!,
        const SizedBox(width: 8),
        Flexible(child: content),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final effectiveOnPressed = (isLoading || disabled) ? null : onPressed;
    final baseStyle = _buildBaseStyle(context);
    final mergedStyle = style?.merge(baseStyle) ?? baseStyle;
    final content = _buildContent(context);

    final button = switch (variant) {
      GButtonVariant.primary => FilledButton(
        onPressed: effectiveOnPressed,
        style: mergedStyle,
        child: content,
      ),
      GButtonVariant.tonal => FilledButton.tonal(
        onPressed: effectiveOnPressed,
        style: mergedStyle,
        child: content,
      ),
      GButtonVariant.outlined => OutlinedButton(
        onPressed: effectiveOnPressed,
        style: mergedStyle,
        child: content,
      ),
      GButtonVariant.text => TextButton(
        onPressed: effectiveOnPressed,
        style: mergedStyle,
        child: content,
      ),
    };

    if (tooltip != null && tooltip!.isNotEmpty) {
      return Tooltip(message: tooltip!, child: button);
    }
    return button;
  }
}
