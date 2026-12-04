import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Visual surface variants for [GTextField].
enum GTextFieldVariant { outlined, tonal }

/// Size presets for [GTextField] and [GPasswordField].
enum GTextFieldSize { small, medium, large }

/// Semi-headless text form field following the Clean White + Bento Grid
/// design system.
///
/// Renders an optional external top label above a clean input box
/// (`8/10/12` dp soft-rounded radius for `small/medium/large`, `1` px resting
/// border) with [GTextFieldVariant.outlined] (`surface`) or
/// [GTextFieldVariant.tonal] (`surfaceContainerLow`) styling, smoothly animating
/// its border and prefix icon to the brand primary color when focused.
class GTextField extends StatefulWidget {
  const GTextField({
    this.label,
    this.labelWidget,
    this.labelStyle,
    this.labelSpacing = 6.0,
    this.hint,
    this.helperText,
    this.isRequired = false,
    this.prefixIcon,
    this.suffixIcon,
    this.controller,
    this.focusNode,
    this.initialValue,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.inputFormatters,
    this.autofillHints,
    this.validator,
    this.autovalidateMode,
    this.onChanged,
    this.onFieldSubmitted,
    this.onTap,
    this.obscureText = false,
    this.readOnly = false,
    this.enabled,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.size = GTextFieldSize.medium,
    this.variant = GTextFieldVariant.outlined,
    this.style,
    this.fillColor,
    this.borderColor,
    this.focusedBorderColor,
    this.borderWidth = 1.0,
    this.borderRadius,
    this.focusAnimationDuration = const Duration(milliseconds: 220),
    this.contentPadding,
    this.decoration,
    super.key,
  });

  final String? label;
  final Widget? labelWidget;
  final TextStyle? labelStyle;
  final double labelSpacing;
  final String? hint;
  final String? helperText;
  final bool isRequired;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? initialValue;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final List<TextInputFormatter>? inputFormatters;
  final Iterable<String>? autofillHints;
  final FormFieldValidator<String>? validator;
  final AutovalidateMode? autovalidateMode;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onFieldSubmitted;
  final VoidCallback? onTap;
  final bool obscureText;
  final bool readOnly;
  final bool? enabled;
  final int? maxLines;
  final int? minLines;
  final int? maxLength;
  final GTextFieldSize size;
  final GTextFieldVariant variant;
  final TextStyle? style;
  final Color? fillColor;
  final Color? borderColor;
  final Color? focusedBorderColor;
  final double borderWidth;
  final double? borderRadius;
  final Duration focusAnimationDuration;
  final EdgeInsetsGeometry? contentPadding;

  /// Optional full [InputDecoration] override when custom decoration is needed.
  final InputDecoration? decoration;

  @override
  State<GTextField> createState() => _GTextFieldState();
}

class _GTextFieldState extends State<GTextField> {
  bool _isFocused = false;

  double get _resolvedBorderRadius =>
      widget.borderRadius ??
      switch (widget.size) {
        GTextFieldSize.small => 8.0,
        GTextFieldSize.medium => 10.0,
        GTextFieldSize.large => 12.0,
      };

  double get _iconSize => switch (widget.size) {
    GTextFieldSize.small => 16.0,
    GTextFieldSize.medium => 18.0,
    GTextFieldSize.large => 20.0,
  };

  double get _horizontalPadding => switch (widget.size) {
    GTextFieldSize.small => 12.0,
    GTextFieldSize.medium => 14.0,
    GTextFieldSize.large => 16.0,
  };

  double get _iconTextGap => switch (widget.size) {
    GTextFieldSize.small => 6.0,
    GTextFieldSize.medium => 8.0,
    GTextFieldSize.large => 10.0,
  };

  EdgeInsetsGeometry get _resolvedPadding =>
      widget.contentPadding ??
      switch (widget.size) {
        GTextFieldSize.small => const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 10,
        ),
        GTextFieldSize.medium => const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        GTextFieldSize.large => const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
      };

  bool get _isDense => true;

  Color _resolveFillColor(ColorScheme colorScheme) {
    if (widget.fillColor != null) return widget.fillColor!;
    return switch (widget.variant) {
      GTextFieldVariant.outlined => colorScheme.surface,
      GTextFieldVariant.tonal => colorScheme.surfaceContainerLow,
    };
  }

  Color _resolveRestingBorderColor(ColorScheme colorScheme) {
    if (widget.borderColor != null) return widget.borderColor!;
    return switch (widget.variant) {
      GTextFieldVariant.outlined => colorScheme.outlineVariant,
      GTextFieldVariant.tonal => colorScheme.outlineVariant.withValues(
        alpha: 0.45,
      ),
    };
  }

  TextStyle? _resolveTextStyle(BuildContext context) {
    if (widget.style != null) return widget.style;
    final textTheme = Theme.of(context).textTheme;
    return switch (widget.size) {
      GTextFieldSize.small => textTheme.bodyMedium,
      GTextFieldSize.medium => textTheme.bodyLarge,
      GTextFieldSize.large => textTheme.bodyLarge?.copyWith(fontSize: 17),
    };
  }

  InputDecoration _buildDecoration(
    BuildContext context,
    Color animatedBorderColor,
  ) {
    if (widget.decoration != null) return widget.decoration!;

    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final resolvedTextStyle = _resolveTextStyle(context);
    final radius = BorderRadius.circular(_resolvedBorderRadius);
    final isEnabled = widget.enabled ?? true;
    final activeSide = BorderSide(
      color: animatedBorderColor,
      width: widget.borderWidth,
    );
    final iconColor = !isEnabled
        ? colorScheme.onSurfaceVariant.withValues(alpha: 0.45)
        : (_isFocused
              ? (widget.focusedBorderColor ?? colorScheme.primary)
              : colorScheme.onSurfaceVariant);

    return InputDecoration(
      hintText: widget.hint,
      hintStyle: resolvedTextStyle?.copyWith(
        color: colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
      ),
      helperText: widget.helperText,
      helperStyle: textTheme.bodySmall?.copyWith(
        color: colorScheme.onSurfaceVariant,
      ),
      isDense: _isDense,
      filled: true,
      fillColor: _resolveFillColor(colorScheme),
      prefixIcon: widget.prefixIcon != null
          ? IconTheme.merge(
              data: IconThemeData(size: _iconSize),
              child: Padding(
                padding: EdgeInsetsDirectional.only(
                  start: _horizontalPadding,
                  end: _iconTextGap,
                ),
                child: widget.prefixIcon,
              ),
            )
          : null,
      suffixIcon: widget.suffixIcon != null
          ? IconTheme.merge(
              data: IconThemeData(size: _iconSize),
              child: Padding(
                padding: EdgeInsetsDirectional.only(
                  start: 8,
                  end: _horizontalPadding,
                ),
                child: widget.suffixIcon,
              ),
            )
          : null,
      prefixIconColor: iconColor,
      suffixIconColor: colorScheme.onSurfaceVariant,
      prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
      suffixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
      border: OutlineInputBorder(borderRadius: radius, borderSide: activeSide),
      enabledBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: activeSide,
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(
          color: _resolveRestingBorderColor(colorScheme)
              .withValues(alpha: 0.45),
          width: widget.borderWidth,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: activeSide,
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(
          color: colorScheme.error,
          width: widget.borderWidth,
        ),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(
          color: colorScheme.error,
          width: widget.borderWidth,
        ),
      ),
      contentPadding: _resolvedPadding,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final resolvedLabelStyle =
        widget.labelStyle ??
        textTheme.labelLarge?.copyWith(
          fontWeight: FontWeight.w600,
          color: colorScheme.onSurface,
        );

    final resolvedLabel =
        widget.labelWidget ??
        (widget.label != null
            ? (widget.isRequired
                  ? Text.rich(
                      TextSpan(
                        text: widget.label!,
                        style: resolvedLabelStyle,
                        children: [
                          TextSpan(
                            text: ' *',
                            style: resolvedLabelStyle?.copyWith(
                              color: colorScheme.error,
                            ),
                          ),
                        ],
                      ),
                    )
                  : Text(widget.label!, style: resolvedLabelStyle))
            : null);

    final resolvedTextStyle = _resolveTextStyle(context);

    final targetBorderColor = _isFocused
        ? (widget.focusedBorderColor ?? colorScheme.primary)
        : _resolveRestingBorderColor(colorScheme);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (resolvedLabel != null) ...[
          resolvedLabel,
          SizedBox(height: widget.labelSpacing),
        ],
        Focus(
          onFocusChange: (focused) {
            if (_isFocused != focused) {
              setState(() => _isFocused = focused);
            }
          },
          child: TweenAnimationBuilder<Color?>(
            tween: ColorTween(end: targetBorderColor),
            duration: widget.focusAnimationDuration,
            curve: Curves.easeOutCubic,
            builder: (context, animatedColor, _) {
              return TextFormField(
                controller: widget.controller,
                focusNode: widget.focusNode,
                initialValue: widget.initialValue,
                keyboardType: widget.keyboardType,
                textInputAction: widget.textInputAction,
                textCapitalization: widget.textCapitalization,
                inputFormatters: widget.inputFormatters,
                autofillHints: widget.autofillHints,
                validator: widget.validator,
                autovalidateMode: widget.autovalidateMode,
                onChanged: widget.onChanged,
                onFieldSubmitted: widget.onFieldSubmitted,
                onTap: widget.onTap,
                obscureText: widget.obscureText,
                readOnly: widget.readOnly,
                enabled: widget.enabled,
                maxLines: widget.obscureText ? 1 : widget.maxLines,
                minLines: widget.minLines,
                maxLength: widget.maxLength,
                style: resolvedTextStyle,
                decoration: _buildDecoration(
                  context,
                  animatedColor ?? targetBorderColor,
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// Hoverable icon action for [GTextField] suffixes without a circular
/// `IconButton` overlay; shifts icon color smoothly on hover.
class GFieldIconAction extends StatefulWidget {
  const GFieldIconAction({
    required this.icon,
    required this.onTap,
    this.tooltip,
    this.enabled = true,
    this.color,
    this.hoverColor,
    super.key,
  });

  final Widget icon;
  final VoidCallback? onTap;
  final String? tooltip;
  final bool enabled;
  final Color? color;
  final Color? hoverColor;

  @override
  State<GFieldIconAction> createState() => _GFieldIconActionState();
}

class _GFieldIconActionState extends State<GFieldIconAction> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final resolvedColor = !widget.enabled
        ? colorScheme.onSurfaceVariant.withValues(alpha: 0.45)
        : (_isHovered
              ? (widget.hoverColor ?? colorScheme.primary)
              : (widget.color ?? colorScheme.onSurfaceVariant));

    final interactive = Semantics(
      button: true,
      enabled: widget.enabled,
      label: widget.tooltip,
      child: MouseRegion(
        cursor: widget.enabled
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        onEnter: widget.enabled
            ? (_) => setState(() => _isHovered = true)
            : null,
        onExit: widget.enabled
            ? (_) => setState(() => _isHovered = false)
            : null,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.enabled ? widget.onTap : null,
          child: IconTheme.merge(
            data: IconThemeData(color: resolvedColor),
            child: widget.icon,
          ),
        ),
      ),
    );

    if (widget.tooltip == null) return interactive;
    return Tooltip(message: widget.tooltip, child: interactive);
  }
}
