import 'package:material_ui/material_ui.dart';
import 'package:vgreen_mobile/core/theme/bento_tokens.dart';
import 'package:vgreen_mobile/shared/widgets/bento_card.dart';
import 'package:vgreen_mobile/shared/widgets/g_badge.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../helpers/story_preview.dart';

final bentoCardComponent = WidgetbookComponent(
  name: 'BentoCard',
  useCases: [
    WidgetbookUseCase(
      name: 'Interactive & Slots',
      builder: (context) {
        final variant = context.knobs.object.dropdown(
          label: 'Variant',
          options: BentoCardVariant.values,
          initialOption: BentoCardVariant.tonal,
          labelBuilder: (value) => value.name,
        );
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

        return StoryCenteredPadding(
          child: SizedBox(
            width: 240,
            child: BentoCard(
              variant: variant,
              onTap: tappable ? () {} : null,
              header: showHeader
                  ? Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelLarge,
                    )
                  : null,
              footer: showFooter
                  ? Text(
                      '+12% vs last week',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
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
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Benchmark Variants & Metadata',
      builder: (context) {
        final theme = Theme.of(context);
        final colorScheme = theme.colorScheme;
        final dividerColor = colorScheme.outlineVariant.withValues(alpha: 0.5);

        return SingleChildScrollView(
          padding: const EdgeInsets.all(BentoTokens.screenPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              BentoCard(
                variant: BentoCardVariant.elevated,
                borderRadius: 16,
                onTap: () {},
                child: Row(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        Icons.ev_station_rounded,
                        color: colorScheme.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'SPKLU Sudirman Hub',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const GBadge(
                            label: 'Aktif',
                            tone: GBadgeTone.success,
                            size: GBadgeSize.small,
                            showDot: true,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '120 kW • Jakarta Pusat',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: BentoTokens.gridGap),
              BentoCard(
                variant: BentoCardVariant.tonal,
                borderRadius: 16,
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _MetadataCell(label: 'Power', value: '120 kW'),
                        ),
                        Container(width: 1, height: 36, color: dividerColor),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _MetadataCell(label: 'PIC', value: 'Budi S.'),
                        ),
                      ],
                    ),
                    Divider(height: 20, color: dividerColor),
                    Row(
                      children: [
                        Expanded(
                          child: _MetadataCell(
                            label: 'Schedule',
                            value: '12 Des',
                          ),
                        ),
                        Container(width: 1, height: 36, color: dividerColor),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Status'),
                              SizedBox(height: 4),
                              GBadge(
                                label: 'Konstruksi',
                                tone: GBadgeTone.warning,
                                size: GBadgeSize.small,
                                showDot: true,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    ),
  ],
);

class _MetadataCell extends StatelessWidget {
  const _MetadataCell({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
