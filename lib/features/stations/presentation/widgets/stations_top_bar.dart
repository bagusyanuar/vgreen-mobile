import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:vgreen_mobile/core/theme/bento_tokens.dart';

/// Clean white top app bar with a left back button and centered title.
class StationsTopBar extends StatelessWidget {
  const StationsTopBar({
    required this.onBack,
    this.title = 'Stasiun',
    super.key,
  });

  final VoidCallback onBack;
  final String title;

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
                title,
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
