import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Size presets for [GTextField] and [GPasswordField].
enum GTextFieldSize { small, medium, large }

/// Semi-headless tonal text form field following the Genosys UI Kit benchmark.
///
/// Renders an optional external top label above a clean input box
/// (`8` dp radius, `1` px resting border) that smoothly animates its border
/// color to the brand primary color when focused.
class GTextField extends StatefulWidget {
  const GTextField({
    this.label,
    this.labelWidget,
    this.labelStyle,
    this.labelSpacing = 6.0,
    this.hint,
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
    this.style,
    this.fillColor,
    this.borderColor,
    this.focusedBorderColor,
    this.borderWidth = 1.0,
    this.borderRadius = 8.0,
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
  final TextStyle? style;
  final Color? fillColor;
  final Color? borderColor;
  final Color? focusedBorderColor;
  final double borderWidth;
  final double borderRadius;
  final Duration focusAnimationDuration;
  final EdgeInsetsGeometry? contentPadding;

  /// Optional full [InputDecoration] override when custom decoration is needed.
  final InputDecoration? decoration;

  @override
  State<GTextField> createState() => _GTextFieldState();
}

class _GTextFieldState extends State<GTextField> {
  bool _isFocused = false;

  EdgeInsetsGeometry get _resolvedPadding =>
      widget.contentPadding ??
      switch (widget.size) {
        GTextFieldSize.small => const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 10,
        ),
        GTextFieldSize.medium => const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        GTextFieldSize.large => const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 18,
        ),
      };

  bool get _isDense => widget.size == GTextFieldSize.small;

  InputDecoration _buildDecoration(
    BuildContext context,
    Color animatedBorderColor,
  ) {
    if (widget.decoration != null) return widget.decoration!;

    final colorScheme = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(widget.borderRadius);
    final activeSide = BorderSide(
      color: animatedBorderColor,
      width: widget.borderWidth,
    );

    return InputDecoration(
      hintText: widget.hint,
      hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
        color: colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
      ),
      isDense: _isDense,
      filled: true,
      fillColor: widget.fillColor ?? colorScheme.surface,
      prefixIcon: widget.prefixIcon,
      suffixIcon: widget.suffixIcon,
      prefixIconConstraints: const BoxConstraints(minWidth: 42, minHeight: 36),
      suffixIconConstraints: const BoxConstraints(minWidth: 40, minHeight: 36),
      border: OutlineInputBorder(borderRadius: radius, borderSide: activeSide),
      enabledBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: activeSide,
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(
          color: (widget.borderColor ?? colorScheme.outlineVariant).withValues(
            alpha: 0.45,
          ),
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

    final resolvedLabel =
        widget.labelWidget ??
        (widget.label != null
            ? Text(
                widget.label!,
                style:
                    widget.labelStyle ??
                    textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colorScheme.onSurface,
                    ),
              )
            : null);

    final resolvedTextStyle =
        widget.style ??
        switch (widget.size) {
          GTextFieldSize.small => textTheme.bodyMedium,
          GTextFieldSize.medium || GTextFieldSize.large => textTheme.bodyLarge,
        };

    final targetBorderColor = _isFocused
        ? (widget.focusedBorderColor ?? colorScheme.primary)
        : (widget.borderColor ?? colorScheme.outlineVariant);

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
