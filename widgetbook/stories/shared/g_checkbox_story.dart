import 'package:material_ui/material_ui.dart';
import 'package:vgreen_mobile/shared/widgets/g_checkbox.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../helpers/story_preview.dart';

final gCheckboxComponent = WidgetbookComponent(
  name: 'GCheckbox',
  useCases: [
    WidgetbookUseCase(
      name: 'Interactive',
      builder: (context) {
        final label = context.knobs.string(
          label: 'Label',
          initialValue: 'Ingat perangkat ini',
        );
        final subtitle = context.knobs.string(
          label: 'Subtitle',
          initialValue: 'Sesi petugas tetap aktif selama 7 hari',
        );
        final showSubtitle = context.knobs.boolean(
          label: 'Show Subtitle',
          initialValue: true,
        );
        final tristate = context.knobs.boolean(
          label: 'Tristate',
          initialValue: false,
        );
        final disabled = context.knobs.boolean(
          label: 'Disabled',
          initialValue: false,
        );

        bool? checked = false;
        return StatefulBuilder(
          builder: (context, setState) {
            return StoryCenteredPadding(
              child: GCheckbox(
                value: checked,
                tristate: tristate,
                label: label,
                subtitle: showSubtitle ? subtitle : null,
                onChanged: disabled
                    ? null
                    : (value) => setState(() => checked = value),
              ),
            );
          },
        );
      },
    ),
  ],
);
