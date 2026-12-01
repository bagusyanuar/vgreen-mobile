import 'package:material_ui/material_ui.dart';
import 'package:vgreen_mobile/core/theme/app_theme.dart';
import 'package:vgreen_mobile/core/theme/bento_tokens.dart';
import 'package:vgreen_mobile/shared/widgets/bento_card.dart';
import 'package:widgetbook/widgetbook.dart';

void main() {
  runApp(const WidgetbookApp());
}

class WidgetbookApp extends StatelessWidget {
  const WidgetbookApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Widgetbook(
      appBuilder: (context, child) =>
          ColoredBox(color: Colors.transparent, child: child),
      addons: [
        ThemeAddon<ThemeData>(
          themes: [
            WidgetbookTheme(name: 'Light', data: AppTheme.light),
            WidgetbookTheme(name: 'Dark', data: AppTheme.dark),
          ],
          themeBuilder: (context, theme, child) => MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: theme,
            home: Scaffold(body: child),
          ),
        ),
        TextScaleAddon(),
      ],
      directories: [
        WidgetbookFolder(
          name: 'Shared Widgets',
          children: [
            WidgetbookComponent(
              name: 'BentoCard',
              useCases: [
                WidgetbookUseCase(
                  name: 'Interactive & Slots',
                  builder: (context) {
                    final showHeader = context.knobs.boolean(
                      label: 'Show Header',
                      initialValue: true,
                    );
                    final showFooter = context.knobs.boolean(
                      label: 'Show Footer',
                      initialValue: true,
                    );
                    final tappable = context.knobs.boolean(
                      label: 'Tappable',
                      initialValue: true,
                    );
                    final title = context.knobs.string(
                      label: 'Title',
                      initialValue: 'Energy Saved',
                    );
                    final value = context.knobs.string(
                      label: 'Value',
                      initialValue: '128 kWh',
                    );

                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(
                          BentoTokens.screenPadding,
                        ),
                        child: SizedBox(
                          width: 220,
                          child: BentoCard(
                            onTap: tappable ? () {} : null,
                            header: showHeader
                                ? Text(
                                    title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelLarge,
                                  )
                                : null,
                            footer: showFooter
                                ? Text(
                                    '+12% vs last week',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context).textTheme.bodySmall
                                        ?.copyWith(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .primary,
                                        ),
                                  )
                                : null,
                            child: Text(
                              value,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.headlineMedium,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
                WidgetbookUseCase(
                  name: 'Bento Grid Sample',
                  builder: (context) {
                    return SingleChildScrollView(
                      padding: const EdgeInsets.all(BentoTokens.screenPadding),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: BentoCard(
                                  onTap: () {},
                                  header: const Text('Today'),
                                  child: Text(
                                    '42 pts',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge,
                                  ),
                                ),
                              ),
                              const SizedBox(width: BentoTokens.gridGap),
                              Expanded(
                                child: BentoCard(
                                  onTap: () {},
                                  backgroundColor: Theme.of(context)
                                      .colorScheme
                                      .primaryContainer,
                                  header: const Text('Streak'),
                                  child: Text(
                                    '7 days',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: BentoTokens.gridGap),
                          SizedBox(
                            width: double.infinity,
                            child: BentoCard(
                              onTap: () {},
                              header: const Text('Weekly Summary'),
                              footer: const Text('Tap to view details'),
                              child: Text(
                                'Your eco impact is up 18% this week.',
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
