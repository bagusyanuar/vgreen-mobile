import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:vgreen_mobile/core/theme/bento_tokens.dart';
import 'package:vgreen_mobile/shared/widgets/bento_card.dart';
import 'package:vgreen_mobile/shared/widgets/g_button.dart';
import 'package:vgreen_mobile/shared/widgets/g_password_field.dart';
import 'package:vgreen_mobile/shared/widgets/g_text_field.dart';

/// Email/password login form using Genosys UI Kit (`G*`) inside a BentoCard.
class LoginFormSection extends StatefulWidget {
  const LoginFormSection({required this.onSubmit, super.key});

  final void Function(String email, String password) onSubmit;

  @override
  State<LoginFormSection> createState() => _LoginFormSectionState();
}

class _LoginFormSectionState extends State<LoginFormSection> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleSubmit() {
    final formState = _formKey.currentState;
    if (formState == null || !formState.validate()) return;

    widget.onSubmit(_emailController.text.trim(), _passwordController.text);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return BentoCard(
      backgroundColor: colorScheme.surfaceContainerLow,
      padding: const EdgeInsets.all(20),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Masuk Akun Petugas',
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: colorScheme.onSurface,
                  ),
                ),
                Icon(
                  LucideIcons.shieldCheck,
                  size: 18,
                  color: colorScheme.primary,
                ),
              ],
            ),
            const SizedBox(height: 16),
            GTextField(
              label: 'Email',
              hint: 'petugas@vgreen.id',
              prefixIcon: const Icon(LucideIcons.mail, size: 18),
              controller: _emailController,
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
            const SizedBox(height: BentoTokens.gridGap),
            GPasswordField(
              label: 'Kata Sandi',
              hint: 'Masukkan kata sandi',
              controller: _passwordController,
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
            const SizedBox(height: 20),
            GButton(label: 'Masuk', onPressed: _handleSubmit),
          ],
        ),
      ),
    );
  }
}
