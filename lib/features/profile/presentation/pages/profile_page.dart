import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:vgreen_mobile/core/theme/bento_tokens.dart';
import 'package:vgreen_mobile/core/theme/theme_mode_provider.dart';
import 'package:vgreen_mobile/features/auth/domain/entities/auth_session.dart';
import 'package:vgreen_mobile/features/auth/domain/entities/user.dart';
import 'package:vgreen_mobile/features/auth/presentation/pages/login_page.dart';
import 'package:vgreen_mobile/features/auth/presentation/providers/auth_providers.dart';
import 'package:vgreen_mobile/shared/widgets/bento_card.dart';
import 'package:vgreen_mobile/shared/widgets/g_button.dart';
import 'package:vgreen_mobile/shared/widgets/g_switch.dart';

/// Full-screen profile page with a back-button top bar, user identity card,
/// light/dark theme toggle, app version info, and logout action.
class ProfilePage extends ConsumerWidget {
  const ProfilePage({this.appVersion = defaultAppVersion, super.key});

  /// Matches `version` in `pubspec.yaml`.
  static const String defaultAppVersion = 'v1.0.0+1';

  final String appVersion;

  Future<void> _handleLogout(BuildContext context, WidgetRef ref) async {
    await ref.read(authProvider.notifier).logout();
    if (!context.mounted) return;

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    final authState = ref.watch(authProvider);
    final user = switch (authState) {
      AsyncData<AuthSession?>(:final value) => value?.user,
      _ => null,
    };
    final themeMode = ref.watch(themeModeProvider);
    final isDarkMode = themeMode == ThemeMode.dark;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: SafeArea(
        child: Column(
          children: [
            _ProfileTopBar(onBack: () => Navigator.of(context).pop()),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  BentoTokens.screenPadding,
                  12,
                  BentoTokens.screenPadding,
                  24,
                ),
                children: [
                  _ProfileIdentityCard(user: user),
                  const SizedBox(height: BentoTokens.gridGap + 4),
                  _ProfilePreferencesCard(
                    isDarkMode: isDarkMode,
                    appVersion: appVersion,
                    onThemeToggled: (isDark) {
                      ref
                          .read(themeModeProvider.notifier)
                          .toggle(isDark: isDark);
                    },
                  ),
                  const SizedBox(height: 24),
                  GButton(
                    label: 'Keluar',
                    variant: GButtonVariant.outlined,
                    size: GButtonSize.large,
                    leading: Icon(
                      LucideIcons.logOut,
                      size: 18,
                      color: colorScheme.error,
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: colorScheme.error,
                      side: BorderSide(
                        color: colorScheme.error.withValues(alpha: 0.35),
                      ),
                    ),
                    onPressed: () => _handleLogout(context, ref),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileTopBar extends StatelessWidget {
  const _ProfileTopBar({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return ColoredBox(
      color: colorScheme.surface,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: BentoTokens.screenPadding - 4,
          vertical: 6,
        ),
        child: Row(
          children: [
            Tooltip(
              message: 'Kembali',
              child: Material(
                type: MaterialType.transparency,
                child: InkResponse(
                  onTap: onBack,
                  radius: 22,
                  child: SizedBox(
                    width: 48,
                    height: 48,
                    child: Icon(
                      LucideIcons.chevronLeft,
                      size: 22,
                      color: colorScheme.onSurface,
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: Text(
                'Profil',
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.4,
                  color: colorScheme.onSurface,
                ),
              ),
            ),
            const SizedBox(width: 48, height: 48),
          ],
        ),
      ),
    );
  }
}

class _ProfileIdentityCard extends StatelessWidget {
  const _ProfileIdentityCard({required this.user});

  final User? user;

  String _initials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'VG';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final displayName = user?.name ?? 'Petugas Lapangan';
    final displayEmail = user?.email ?? 'petugas@vgreen.id';
    final displayRole = user?.role ?? 'Field Surveyor';

    return BentoCard(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: colorScheme.primaryContainer,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              _initials(displayName),
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: colorScheme.onPrimaryContainer,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  displayEmail,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    displayRole,
                    style: textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colorScheme.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfilePreferencesCard extends StatelessWidget {
  const _ProfilePreferencesCard({
    required this.isDarkMode,
    required this.appVersion,
    required this.onThemeToggled,
  });

  final bool isDarkMode;
  final String appVersion;
  final ValueChanged<bool> onThemeToggled;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return BentoCard(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      child: Column(
        children: [
          Row(
            children: [
              _LeadingIconBadge(
                icon: isDarkMode ? LucideIcons.moon : LucideIcons.sun,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Mode Gelap',
                      style: textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isDarkMode
                          ? 'Aktif (Dark Mode)'
                          : 'Nonaktif (Light Mode)',
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              GSwitch(value: isDarkMode, onChanged: onThemeToggled),
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Divider(
              height: 1,
              color: colorScheme.outlineVariant.withValues(alpha: 0.35),
            ),
          ),
          Row(
            children: [
              const _LeadingIconBadge(icon: LucideIcons.info),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  'Versi Aplikasi',
                  style: textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colorScheme.onSurface,
                  ),
                ),
              ),
              Text(
                appVersion,
                style: textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LeadingIconBadge extends StatelessWidget {
  const _LeadingIconBadge({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
      ),
      alignment: Alignment.center,
      child: Icon(icon, size: 19, color: colorScheme.onSurfaceVariant),
    );
  }
}
