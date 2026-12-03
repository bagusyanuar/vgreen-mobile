import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vgreen_mobile/core/theme/bento_tokens.dart';
import 'package:vgreen_mobile/shared/widgets/bento_card.dart';
import 'package:vgreen_mobile/shared/widgets/g_text_field.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../helpers/story_preview.dart';

final gTextFieldComponent = WidgetbookComponent(
  name: 'GTextField',
  useCases: [
    WidgetbookUseCase(
      name: 'Interactive',
      builder: (context) {
        final label = context.knobs.string(
          label: 'Label',
          initialValue: 'Email Petugas',
        );
        final hint = context.knobs.string(
          label: 'Hint',
          initialValue: 'petugas@vgreen.id',
        );
        final size = context.knobs.object.dropdown(
          label: 'Size',
          options: GTextFieldSize.values,
          initialOption: GTextFieldSize.medium,
          labelBuilder: (value) => value.name,
        );
        final showPrefix = context.knobs.boolean(
          label: 'Show Prefix Icon',
          initialValue: true,
        );
        final enabled = context.knobs.boolean(
          label: 'Enabled',
          initialValue: true,
        );
        final readOnly = context.knobs.boolean(
          label: 'Read Only',
          initialValue: false,
        );

        return StoryCenteredPadding(
          child: GTextField(
            label: label,
            hint: hint,
            size: size,
            enabled: enabled,
            readOnly: readOnly,
            prefixIcon: showPrefix
                ? const Icon(LucideIcons.mail, size: 18)
                : null,
          ),
        );
      },
    ),
    WidgetbookUseCase(
      name: '2-Column Bento Form',
      builder: (context) {
        return Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(BentoTokens.screenPadding),
            child: BentoCard(
              backgroundColor: Theme.of(context)
                  .colorScheme
                  .surfaceContainerLow,
              padding: const EdgeInsets.all(20),
              child: const Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GTextField(label: 'Nama', hint: 'Good Store Official'),
                  SizedBox(height: BentoTokens.gridGap),
                  Row(
                    children: [
                      Expanded(
                        child: GTextField(
                          label: 'Tanggal Berlaku',
                          hint: 'MM/YYYY',
                        ),
                      ),
                      SizedBox(width: BentoTokens.gridGap),
                      Expanded(
                        child: GTextField(
                          label: 'Kode Unit',
                          hint: '123456',
                          suffixIcon: Icon(LucideIcons.qrCode, size: 18),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    ),
  ],
);
