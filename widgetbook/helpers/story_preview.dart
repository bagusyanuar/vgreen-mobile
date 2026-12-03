import 'package:material_ui/material_ui.dart';
import 'package:vgreen_mobile/core/theme/bento_tokens.dart';

/// Centers [child] with standard Bento screen padding for Widgetbook previews.
class StoryCenteredPadding extends StatelessWidget {
  const StoryCenteredPadding({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(BentoTokens.screenPadding),
        child: child,
      ),
    );
  }
}
