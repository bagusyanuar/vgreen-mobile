import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:vgreen_mobile/core/theme/app_theme.dart';
import 'package:vgreen_mobile/core/theme/bento_tokens.dart';
import 'package:vgreen_mobile/shared/widgets/bento_card.dart';

void main() {
  runApp(const ProviderScope(child: VGreenApp()));
}

/// Root application widget configured with Material 3 Light/Dark themes.
class VGreenApp extends ConsumerWidget {
  const VGreenApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      title: 'vgreen_mobile',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: const _AppBootstrapPage(),
    );
  }
}

class _AppBootstrapPage extends StatelessWidget {
  const _AppBootstrapPage();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('vgreen_mobile')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(BentoTokens.screenPadding),
          children: [
            BentoCard(
              header: Text(
                'EV Charging Survey',
                style: textTheme.labelLarge?.copyWith(
                  color: colorScheme.primary,
                ),
              ),
              child: Text(
                'Siap untuk memetakan dan memonitoring stasiun charging kendaraan listrik.',
                style: textTheme.bodyMedium,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
