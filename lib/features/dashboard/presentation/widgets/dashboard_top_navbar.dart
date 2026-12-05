import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:vgreen_mobile/core/theme/bento_tokens.dart';
import 'package:vgreen_mobile/features/auth/domain/entities/user.dart';

/// Clean white top navigation bar for the Dashboard following the
/// Clean White + Bento Grid design system.
///
/// Displays a solid rounded-square officer avatar with a bottom-right online
/// indicator overlay, a casual greeting with the signed-in user's name, and a
/// bare notification icon trigger on the right.
class DashboardTopNavbar extends StatelessWidget {
  const DashboardTopNavbar({
    this.user,
    this.isOnline = true,
    this.hasUnreadNotifications = true,
    this.onNotificationTap,
    this.onAvatarTap,
    super.key,
  });

  final User? user;
  final bool isOnline;
  final bool hasUnreadNotifications;
  final VoidCallback? onNotificationTap;
  final VoidCallback? onAvatarTap;

  static const Color _onlineColor = Color(0xFF10B981);

  String _resolveDisplayName() {
    final name = user?.name.trim() ?? '';
    return name.isNotEmpty ? name : 'Petugas Lapangan';
  }

  String _resolveInitials() {
    final name = user?.name.trim() ?? '';
    if (name.isEmpty) return 'VG';

    final parts = name
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.length == 1) {
      final single = parts.first;
      return single.length >= 2
          ? single.substring(0, 2).toUpperCase()
          : single.toUpperCase();
    }
    return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return ColoredBox(
      color: colorScheme.surface,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: BentoTokens.screenPadding,
          vertical: 10,
        ),
        child: Row(
          children: [
            _NavbarAvatarButton(
              initials: _resolveInitials(),
              isOnline: isOnline,
              onlineColor: _onlineColor,
              onTap: onAvatarTap,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Hai,',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w500,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _resolveDisplayName(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.3,
                      color: colorScheme.onSurface,
                      height: 1.2,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            _NavbarNotificationButton(
              hasUnread: hasUnreadNotifications,
              onTap: onNotificationTap,
            ),
          ],
        ),
      ),
    );
  }
}

class _NavbarNotificationButton extends StatelessWidget {
  const _NavbarNotificationButton({
    required this.hasUnread,
    required this.onTap,
  });

  final bool hasUnread;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Tooltip(
      message: 'Notifikasi',
      child: Material(
        type: MaterialType.transparency,
        child: InkResponse(
          onTap: onTap,
          radius: 22,
          child: SizedBox(
            width: 44,
            height: 44,
            child: Center(
              child: SizedBox(
                width: 24,
                height: 24,
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.center,
                  children: [
                    Icon(
                      LucideIcons.bell,
                      size: 21,
                      color: colorScheme.onSurface,
                    ),
                    if (hasUnread)
                      Positioned(
                        top: 1,
                        right: 1,
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: colorScheme.error,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: colorScheme.surface,
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavbarAvatarButton extends StatelessWidget {
  const _NavbarAvatarButton({
    required this.initials,
    required this.isOnline,
    required this.onlineColor,
    required this.onTap,
  });

  final String initials;
  final bool isOnline;
  final Color onlineColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    const avatarRadius = 12.0;

    return SizedBox(
      width: 40,
      height: 40,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Material(
            color: colorScheme.primary,
            borderRadius: BorderRadius.circular(avatarRadius),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(avatarRadius),
              child: Center(
                child: Text(
                  initials,
                  style: textTheme.labelLarge?.copyWith(
                    color: colorScheme.onPrimary,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
            ),
          ),
          if (isOnline)
            Positioned(
              right: -2,
              bottom: -2,
              child: IgnorePointer(
                child: _OnlineDot(
                  color: onlineColor,
                  ringColor: colorScheme.surface,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _OnlineDot extends StatelessWidget {
  const _OnlineDot({
    required this.color,
    required this.ringColor,
  });

  final Color color;
  final Color ringColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('avatar_online_indicator'),
      width: 12,
      height: 12,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(
          color: ringColor,
          width: 2,
        ),
      ),
    );
  }
}
