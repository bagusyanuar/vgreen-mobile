import 'package:vgreen_mobile/shared/widgets/g_password_field.dart';
import 'package:vgreen_mobile/shared/widgets/g_text_field.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../helpers/story_preview.dart';

final gPasswordFieldComponent = WidgetbookComponent(
  name: 'GPasswordField',
  useCases: [
    WidgetbookUseCase(
      name: 'Interactive',
      builder: (context) {
        final label = context.knobs.string(
          label: 'Label',
          initialValue: 'Kata Sandi',
        );
        final hint = context.knobs.string(
          label: 'Hint',
          initialValue: 'Masukkan kata sandi',
        );
        final size = context.knobs.object.dropdown(
          label: 'Size',
          options: GTextFieldSize.values,
          initialOption: GTextFieldSize.medium,
          labelBuilder: (value) => value.name,
        );
        final enabled = context.knobs.boolean(
          label: 'Enabled',
          initialValue: true,
        );

        return StoryCenteredPadding(
          child: GPasswordField(
            label: label,
            hint: hint,
            size: size,
            enabled: enabled,
          ),
        );
      },
    ),
  ],
);
