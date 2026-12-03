import 'package:material_ui/material_ui.dart';
import 'package:vgreen_mobile/shared/widgets/g_switch.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../helpers/story_preview.dart';

final gSwitchComponent = WidgetbookComponent(
  name: 'GSwitch',
  useCases: [
    WidgetbookUseCase(
      name: 'Interactive',
      builder: (context) {
        final label = context.knobs.string(
          label: 'Label',
          initialValue: 'Notifikasi Pengisian',
        );
        final subtitle = context.knobs.string(
          label: 'Subtitle',
          initialValue: 'Kirim alert saat pengisian selesai',
        );
        final showSubtitle = context.knobs.boolean(
          label: 'Show Subtitle',
          initialValue: true,
        );
        final size = context.knobs.object.dropdown(
          label: 'Size',
          options: GSwitchSize.values,
          initialOption: GSwitchSize.medium,
          labelBuilder: (value) => value.name,
        );
        final disabled = context.knobs.boolean(
          label: 'Disabled',
          initialValue: false,
        );

        var enabled = true;
        return StatefulBuilder(
          builder: (context, setState) {
            return StoryCenteredPadding(
              child: GSwitch(
                value: enabled,
                size: size,
                label: label,
                subtitle: showSubtitle ? subtitle : null,
                onChanged: disabled
                    ? null
                    : (value) => setState(() => enabled = value),
              ),
            );
          },
        );
      },
    ),
  ],
);
