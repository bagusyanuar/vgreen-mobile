import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:vgreen_mobile/features/auth/domain/entities/auth_session.dart';
import 'package:vgreen_mobile/features/auth/presentation/pages/login_page.dart';
import 'package:vgreen_mobile/features/auth/presentation/providers/auth_providers.dart';
import 'package:vgreen_mobile/features/dashboard/presentation/widgets/dashboard_floating_navbar.dart';
import 'package:vgreen_mobile/features/dashboard/presentation/widgets/dashboard_top_navbar.dart';
import 'package:vgreen_mobile/shared/widgets/g_button.dart';

/// Main shell page hosting the top navbar, 4 tab placeholders, and the
/// floating bottom navigation dock.
class DashboardPage extends ConsumerStatefulWidget {
  const DashboardPage({super.key});

  @override
  ConsumerState<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends ConsumerState<DashboardPage> {
  int _currentIndex = 0;

  Future<void> _handleLogout() async {
    await ref.read(authProvider.notifier).logout();
    if (!mounted) return;

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final authState = ref.watch(authProvider);
    final user = switch (authState) {
      AsyncData<AuthSession?>(:final value) => value?.user,
      _ => null,
    };

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: Stack(
        children: [
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                DashboardTopNavbar(
                  user: user,
                  onNotificationTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Belum ada notifikasi baru.'),
                      ),
                    );
                  },
                ),
                Expanded(
                  child: IndexedStack(
                    index: _currentIndex,
                    children: [
                      const _TabPlaceholder(title: 'Halaman Dashboard'),
                      const _TabPlaceholder(title: 'Halaman Peta'),
                      const _TabPlaceholder(title: 'Halaman Survey'),
                      _ProfileTabPlaceholder(onLogout: _handleLogout),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: DashboardFloatingNavbar(
              currentIndex: _currentIndex,
              onTap: (index) => setState(() => _currentIndex = index),
            ),
          ),
        ],
      ),
    );
  }
}

class _TabPlaceholder extends StatelessWidget {
  const _TabPlaceholder({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 88),
      child: Center(
        child: Text(
          title,
          style: textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: colorScheme.onSurface,
          ),
        ),
      ),
    );
  }
}

class _ProfileTabPlaceholder extends StatelessWidget {
  const _ProfileTabPlaceholder({required this.onLogout});

  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 112),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Halaman Profile',
              style: textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 16),
            GButton(
              label: 'Keluar',
              variant: GButtonVariant.outlined,
              size: GButtonSize.medium,
              isFullWidth: false,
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
              onPressed: onLogout,
            ),
          ],
        ),
      ),
    );
  }
}
