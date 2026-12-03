import 'package:material_ui/material_ui.dart';
import 'package:vgreen_mobile/shared/widgets/g_radio.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../helpers/story_preview.dart';

final gRadioComponent = WidgetbookComponent(
  name: 'GRadio',
  useCases: [
    WidgetbookUseCase(
      name: 'Interactive Group',
      builder: (context) {
        final disabled = context.knobs.boolean(
          label: 'Disabled',
          initialValue: false,
        );

        String? selected = 'monthly';
        return StatefulBuilder(
          builder: (context, setState) {
            return StoryCenteredPadding(
              child: Wrap(
                spacing: 24,
                runSpacing: 8,
                children: [
                  GRadio<String>(
                    value: 'annually',
                    groupValue: selected,
                    label: 'Tahunan',
                    subtitle: 'Hemat hingga 24%',
                    onChanged: disabled
                        ? null
                        : (value) => setState(() => selected = value),
                  ),
                  GRadio<String>(
                    value: 'monthly',
                    groupValue: selected,
                    label: 'Bulanan',
                    onChanged: disabled
                        ? null
                        : (value) => setState(() => selected = value),
                  ),
                ],
              ),
            );
          },
        );
      },
    ),
  ],
);
