import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:vgreen_mobile/core/theme/bento_tokens.dart';
import 'package:vgreen_mobile/shared/widgets/g_button.dart';
import 'package:vgreen_mobile/shared/widgets/g_checkbox.dart';
import 'package:vgreen_mobile/shared/widgets/g_password_field.dart';
import 'package:vgreen_mobile/shared/widgets/g_text_field.dart';

/// Clean tonal email/password login form following the Clean White + Bento Grid
/// design system.
class LoginFormSection extends StatefulWidget {
  const LoginFormSection({
    required this.onSubmit,
    this.onForgotPassword,
    this.isLoading = false,
    this.errorMessage,
    super.key,
  });

  final void Function(String email, String password, {required bool rememberMe})
  onSubmit;
  final VoidCallback? onForgotPassword;
  final bool isLoading;
  final String? errorMessage;

  @override
  State<LoginFormSection> createState() => _LoginFormSectionState();
}

class _LoginFormSectionState extends State<LoginFormSection> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _rememberMe = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleSubmit() {
    if (widget.isLoading) return;
    final formState = _formKey.currentState;
    if (formState == null || !formState.validate()) return;

    FocusScope.of(context).unfocus();
    widget.onSubmit(
      _emailController.text.trim(),
      _passwordController.text,
      rememberMe: _rememberMe,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final hasError =
        widget.errorMessage != null && widget.errorMessage!.isNotEmpty;

    return AutofillGroup(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (hasError) ...[
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: colorScheme.errorContainer,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: colorScheme.error.withValues(alpha: 0.25),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 1),
                      child: Icon(
                        LucideIcons.circleAlert,
                        size: 18,
                        color: colorScheme.onErrorContainer,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        widget.errorMessage!,
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onErrorContainer,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: BentoTokens.gridGap + 4),
            ],
            GTextField(
              label: 'Email',
              hint: 'petugas@vgreen.id',
              isRequired: true,
              variant: GTextFieldVariant.tonal,
              controller: _emailController,
              enabled: !widget.isLoading,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.email],
              validator: (value) {
                final trimmed = value?.trim() ?? '';
                if (trimmed.isEmpty) return 'Email wajib diisi';
                if (!trimmed.contains('@')) return 'Format email tidak valid';
                return null;
              },
            ),
            const SizedBox(height: BentoTokens.gridGap + 4),
            GPasswordField(
              label: 'Kata Sandi',
              hint: 'Masukkan kata sandi',
              isRequired: true,
              variant: GTextFieldVariant.tonal,
              prefixIcon: null,
              controller: _passwordController,
              enabled: !widget.isLoading,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _handleSubmit(),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Kata sandi wajib diisi';
                }
                if (value.length < 6) {
                  return 'Kata sandi minimal 6 karakter';
                }
                return null;
              },
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: GCheckbox(
                    value: _rememberMe,
                    label: 'Ingat saya',
                    onChanged: widget.isLoading
                        ? null
                        : (value) =>
                              setState(() => _rememberMe = value ?? false),
                  ),
                ),
                TextButton(
                  onPressed: widget.isLoading ? null : widget.onForgotPassword,
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    minimumSize: const Size(0, 40),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    'Lupa kata sandi?',
                    style: textTheme.labelLarge?.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            GButton(
              label: 'Masuk',
              size: GButtonSize.large,
              isLoading: widget.isLoading,
              onPressed: _handleSubmit,
            ),
          ],
        ),
      ),
    );
  }
}
