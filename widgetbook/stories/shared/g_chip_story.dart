import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vgreen_mobile/core/theme/bento_tokens.dart';
import 'package:vgreen_mobile/shared/widgets/g_chip.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../helpers/story_preview.dart';

final gChipComponent = WidgetbookComponent(
  name: 'GChip',
  useCases: [
    WidgetbookUseCase(
      name: 'Interactive',
      builder: (context) {
        final label = context.knobs.string(
          label: 'Label',
          initialValue: 'Fast Charging 120 kW',
        );
        final variant = context.knobs.object.dropdown(
          label: 'Variant',
          options: GChipVariant.values,
          initialOption: GChipVariant.tonal,
          labelBuilder: (value) => value.name,
        );
        final tone = context.knobs.object.dropdown(
          label: 'Tone',
          options: GChipTone.values,
          initialOption: GChipTone.primary,
          labelBuilder: (value) => value.name,
        );
        final size = context.knobs.object.dropdown(
          label: 'Size',
          options: GChipSize.values,
          initialOption: GChipSize.medium,
          labelBuilder: (value) => value.name,
        );
        final showCheckmark = context.knobs.boolean(
          label: 'Show Checkmark',
          initialValue: false,
        );
        final showDot = context.knobs.boolean(
          label: 'Show Dot',
          initialValue: true,
        );
        final showCount = context.knobs.boolean(
          label: 'Show Count',
          initialValue: true,
        );
        final disabled = context.knobs.boolean(
          label: 'Disabled',
          initialValue: false,
        );

        var selected = true;
        return StatefulBuilder(
          builder: (context, setState) {
            return StoryCenteredPadding(
              child: GChip(
                label: label,
                variant: variant,
                tone: tone,
                size: size,
                selected: selected,
                showCheckmark: showCheckmark,
                showDot: showDot,
                count: showCount ? 14 : null,
                enabled: !disabled,
                leading: const Icon(LucideIcons.zap),
                onSelected: (value) => setState(() => selected = value),
              ),
            );
          },
        );
      },
    ),
    WidgetbookUseCase(
      name: 'EV Filter Bar',
      builder: (context) {
        final filters = [
          ('Semua', GChipTone.primary, null),
          ('Aktif', GChipTone.success, 31),
          ('Survey', GChipTone.warning, 12),
          ('Maintenance', GChipTone.error, 5),
        ];

        var activeIndex = 0;
        return StatefulBuilder(
          builder: (context, setState) {
            return StoryCenteredPadding(
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: List.generate(filters.length, (index) {
                  final (label, tone, count) = filters[index];
                  final isSelected = activeIndex == index;
                  return GChip(
                    label: label,
                    tone: tone,
                    count: count,
                    showDot: true,
                    variant: isSelected
                        ? GChipVariant.solid
                        : GChipVariant.outlined,
                    selected: isSelected,
                    onSelected: (_) => setState(() => activeIndex = index),
                  );
                }),
              ),
            );
          },
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Removable Tags',
      builder: (context) {
        final tags = ['Jakarta Selatan', 'CCS2', '120 kW', '24 Jam'];
        return StatefulBuilder(
          builder: (context, setState) {
            return StoryCenteredPadding(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: tags
                        .map(
                          (tag) => GChip(
                            label: tag,
                            variant: GChipVariant.outlined,
                            borderRadius: 999,
                            selected: true,
                            onDeleted: () => setState(() => tags.remove(tag)),
                          ),
                        )
                        .toList(),
                  ),
                  if (tags.isEmpty) ...[
                    const SizedBox(height: BentoTokens.gridGap),
                    GChip(
                      label: 'Reset Filter',
                      leading: const Icon(LucideIcons.rotateCcw),
                      onTap: () => setState(() {
                        tags.addAll([
                          'Jakarta Selatan',
                          'CCS2',
                          '120 kW',
                          '24 Jam',
                        ]);
                      }),
                    ),
                  ],
                ],
              ),
            );
          },
        );
      },
    ),
  ],
);
