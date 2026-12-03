import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:vgreen_mobile/shared/widgets/g_text_field.dart';

/// Password input built on [GTextField] with a built-in visibility toggle.
class GPasswordField extends StatefulWidget {
  const GPasswordField({
    this.label,
    this.labelWidget,
    this.labelStyle,
    this.labelSpacing = 6.0,
    this.hint,
    this.prefixIcon = const Icon(LucideIcons.lock, size: 18),
    this.controller,
    this.focusNode,
    this.textInputAction,
    this.autofillHints = const [AutofillHints.password],
    this.validator,
    this.autovalidateMode,
    this.onChanged,
    this.onFieldSubmitted,
    this.enabled,
    this.size = GTextFieldSize.medium,
    this.fillColor,
    this.borderRadius = 8.0,
    this.contentPadding,
    super.key,
  });

  final String? label;
  final Widget? labelWidget;
  final TextStyle? labelStyle;
  final double labelSpacing;
  final String? hint;
  final Widget? prefixIcon;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final FormFieldValidator<String>? validator;
  final AutovalidateMode? autovalidateMode;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onFieldSubmitted;
  final bool? enabled;
  final GTextFieldSize size;
  final Color? fillColor;
  final double borderRadius;
  final EdgeInsetsGeometry? contentPadding;

  @override
  State<GPasswordField> createState() => _GPasswordFieldState();
}

class _GPasswordFieldState extends State<GPasswordField> {
  bool _obscureText = true;

  @override
  Widget build(BuildContext context) {
    return GTextField(
      label: widget.label,
      labelWidget: widget.labelWidget,
      labelStyle: widget.labelStyle,
      labelSpacing: widget.labelSpacing,
      hint: widget.hint,
      prefixIcon: widget.prefixIcon,
      controller: widget.controller,
      focusNode: widget.focusNode,
      textInputAction: widget.textInputAction,
      autofillHints: widget.autofillHints,
      validator: widget.validator,
      autovalidateMode: widget.autovalidateMode,
      onChanged: widget.onChanged,
      onFieldSubmitted: widget.onFieldSubmitted,
      enabled: widget.enabled,
      size: widget.size,
      fillColor: widget.fillColor,
      borderRadius: widget.borderRadius,
      contentPadding: widget.contentPadding,
      obscureText: _obscureText,
      suffixIcon: Padding(
        padding: const EdgeInsets.only(right: 6),
        child: IconButton(
          onPressed: () => setState(() => _obscureText = !_obscureText),
          constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
          padding: EdgeInsets.zero,
          style: IconButton.styleFrom(
            tapTargetSize: MaterialTapTargetSize.padded,
          ),
          tooltip: _obscureText
              ? 'Tampilkan kata sandi'
              : 'Sembunyikan kata sandi',
          icon: Icon(
            _obscureText ? LucideIcons.eye : LucideIcons.eyeOff,
            size: 18,
          ),
        ),
      ),
    );
  }
}
