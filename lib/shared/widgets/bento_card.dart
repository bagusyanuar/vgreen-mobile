import 'package:material_ui/material_ui.dart';

import 'package:vgreen_mobile/core/theme/bento_tokens.dart';

/// Semi-headless Bento Grid card primitive with Material 3 surface defaults,
/// clipped Android tap ripples, and optional slot/style overrides.
class BentoCard extends StatelessWidget {
  const BentoCard({
    super.key,
    required this.child,
    this.header,
    this.footer,
    this.onTap,
    this.backgroundColor,
    this.padding,
    this.borderRadius,
    this.borderSide,
    this.headerSpacing = 8.0,
    this.footerSpacing = 8.0,
  });

  final Widget child;
  final Widget? header;
  final Widget? footer;
  final VoidCallback? onTap;
  final Color? backgroundColor;
  final EdgeInsetsGeometry? padding;
  final double? borderRadius;
  final BorderSide? borderSide;
  final double headerSpacing;
  final double footerSpacing;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(
      borderRadius ?? BentoTokens.cardRadius,
    );
    final resolvedBackground =
        backgroundColor ?? colorScheme.surfaceContainerLow;
    final resolvedBorder =
        borderSide ?? BorderSide(color: colorScheme.outlineVariant);

    final content = Padding(
      padding: padding ?? const EdgeInsets.all(BentoTokens.cardPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (header != null) ...[header!, SizedBox(height: headerSpacing)],
          child,
          if (footer != null) ...[SizedBox(height: footerSpacing), footer!],
        ],
      ),
    );

    return Material(
      color: resolvedBackground,
      shape: RoundedRectangleBorder(borderRadius: radius, side: resolvedBorder),
      clipBehavior: Clip.antiAlias,
      child: onTap != null
          ? InkWell(onTap: onTap, borderRadius: radius, child: content)
          : content,
    );
  }
}
