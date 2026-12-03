import 'package:material_ui/material_ui.dart';
import 'package:vgreen_mobile/core/theme/bento_tokens.dart';
import 'package:vgreen_mobile/shared/widgets/g_badge.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../helpers/story_preview.dart';

final gBadgeComponent = WidgetbookComponent(
  name: 'GBadge',
  useCases: [
    WidgetbookUseCase(
      name: 'Interactive',
      builder: (context) {
        final label = context.knobs.string(
          label: 'Label',
          initialValue: 'Hemat hingga 24%',
        );
        final variant = context.knobs.object.dropdown(
          label: 'Variant',
          options: GBadgeVariant.values,
          initialOption: GBadgeVariant.tonal,
          labelBuilder: (value) => value.name,
        );
        final tone = context.knobs.object.dropdown(
          label: 'Tone',
          options: GBadgeTone.values,
          initialOption: GBadgeTone.primary,
          labelBuilder: (value) => value.name,
        );
        final size = context.knobs.object.dropdown(
          label: 'Size',
          options: GBadgeSize.values,
          initialOption: GBadgeSize.medium,
          labelBuilder: (value) => value.name,
        );
        final showDot = context.knobs.boolean(
          label: 'Show Dot',
          initialValue: true,
        );

        return Center(
          child: GBadge(
            label: label,
            variant: variant,
            tone: tone,
            size: size,
            showDot: showDot,
          ),
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Tones & Variants',
      builder: (context) {
        return const StoryCenteredPadding(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  GBadge(label: 'Primary', showDot: true),
                  GBadge(
                    label: 'Aktif',
                    tone: GBadgeTone.success,
                    showDot: true,
                  ),
                  GBadge(
                    label: 'Charging',
                    tone: GBadgeTone.warning,
                    showDot: true,
                  ),
                  GBadge(
                    label: 'Offline',
                    tone: GBadgeTone.error,
                    showDot: true,
                  ),
                  GBadge(label: 'Draft', tone: GBadgeTone.neutral),
                ],
              ),
              SizedBox(height: BentoTokens.gridGap),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  GBadge(label: 'Solid', variant: GBadgeVariant.solid),
                  GBadge(label: 'Outlined', variant: GBadgeVariant.outlined),
                  GBadge(
                    label: 'Pill Tag',
                    borderRadius: 999,
                    tone: GBadgeTone.success,
                  ),
                ],
              ),
            ],
          ),
        );
      },
    ),
  ],
);
