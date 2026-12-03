import 'package:material_ui/material_ui.dart';
import 'package:vgreen_mobile/shared/widgets/bento_card.dart';
import 'package:vgreen_mobile/shared/widgets/g_date_field.dart';
import 'package:vgreen_mobile/shared/widgets/g_text_field.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../helpers/story_preview.dart';

final gDateFieldComponent = WidgetbookComponent(
  name: 'GDateField',
  useCases: [
    WidgetbookUseCase(
      name: 'Interactive',
      builder: (context) {
        final label = context.knobs.string(
          label: 'Label',
          initialValue: 'Tanggal Pemeriksaan',
        );
        final hint = context.knobs.string(
          label: 'Hint',
          initialValue: 'Pilih tanggal',
        );
        final presentation = context.knobs.object.dropdown(
          label: 'Presentation',
          options: GDatePickerPresentation.values,
          initialOption: GDatePickerPresentation.popover,
          labelBuilder: (value) => value.name,
        );
        final size = context.knobs.object.dropdown(
          label: 'Size',
          options: GTextFieldSize.values,
          initialOption: GTextFieldSize.medium,
          labelBuilder: (value) => value.name,
        );
        final isClearable = context.knobs.boolean(
          label: 'Clearable',
          initialValue: true,
        );
        final disabled = context.knobs.boolean(
          label: 'Disabled',
          initialValue: false,
        );

        DateTime? selected = DateTime(2026, 12, 3);
        return StatefulBuilder(
          builder: (context, setState) {
            return StoryCenteredPadding(
              child: GDateField(
                label: label,
                hint: hint,
                value: selected,
                presentation: presentation,
                size: size,
                isClearable: isClearable,
                enabled: !disabled,
                onChanged: (value) => setState(() => selected = value),
              ),
            );
          },
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Headless Trigger (Bento Chip)',
      builder: (context) {
        DateTime? selected = DateTime(2026, 12, 3);
        return StatefulBuilder(
          builder: (context, setState) {
            return StoryCenteredPadding(
              child: GDateField(
                value: selected,
                onChanged: (value) => setState(() => selected = value),
                triggerBuilder: (context, displayText, onTap, errorText) {
                  return BentoCard(
                    onTap: onTap,
                    header: const Text('Jadwal Kunjungan'),
                    child: Text(
                      displayText.isEmpty ? 'Belum dipilih' : displayText,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  );
                },
              ),
            );
          },
        );
      },
    ),
  ],
);
