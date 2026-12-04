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
        final variant = context.knobs.object.dropdown(
          label: 'Variant',
          options: GTextFieldVariant.values,
          initialOption: GTextFieldVariant.tonal,
          labelBuilder: (value) => value.name,
        );
        final isRequired = context.knobs.boolean(
          label: 'Required',
          initialValue: true,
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
            helperText: 'Gunakan email resmi tim survey VGreen',
            isRequired: isRequired,
            size: size,
            variant: variant,
            enabled: enabled,
            readOnly: readOnly,
            prefixIcon: showPrefix ? const Icon(LucideIcons.mail) : null,
          ),
        );
      },
    ),
    WidgetbookUseCase(
      name: 'All Variants',
      builder: (context) {
        return Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(BentoTokens.screenPadding),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const GTextField(
                  label: 'Outlined (Inside Bento Card)',
                  hint: 'SPKLU Sudirman Hub',
                  variant: GTextFieldVariant.outlined,
                  prefixIcon: Icon(LucideIcons.mapPin, size: 18),
                ),
                const SizedBox(height: BentoTokens.gridGap),
                const GTextField(
                  label: 'Tonal Surface',
                  hint: '120 kW DC Fast',
                  variant: GTextFieldVariant.tonal,
                  isRequired: true,
                  helperText: 'Menggunakan surfaceContainerLow',
                  prefixIcon: Icon(LucideIcons.zap, size: 18),
                ),
                const SizedBox(height: BentoTokens.gridGap),
                const GTextField(
                  label: 'Pill Search Bar',
                  hint: 'Cari lokasi SPKLU atau kode unit...',
                  variant: GTextFieldVariant.tonal,
                  borderRadius: 999,
                  prefixIcon: Icon(LucideIcons.search, size: 18),
                ),
                const SizedBox(height: BentoTokens.gridGap),
                const GTextField(
                  label: 'Disabled',
                  hint: 'Unit #SPKLU-042',
                  variant: GTextFieldVariant.tonal,
                  enabled: false,
                  prefixIcon: Icon(LucideIcons.lock, size: 18),
                ),
              ],
            ),
          ),
        );
      },
    ),
    WidgetbookUseCase(
      name: 'VGreen Field Survey Bento Form',
      builder: (context) {
        return Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(BentoTokens.screenPadding),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const GTextField(
                  hint: 'Cari lokasi SPKLU atau kode unit...',
                  variant: GTextFieldVariant.tonal,
                  borderRadius: 999,
                  prefixIcon: Icon(LucideIcons.search, size: 18),
                ),
                const SizedBox(height: BentoTokens.gridGap),
                BentoCard(
                  variant: BentoCardVariant.tonal,
                  padding: const EdgeInsets.all(20),
                  child: const Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      GTextField(
                        label: 'Nama Lokasi SPKLU',
                        hint: 'SPKLU Sudirman Hub',
                        isRequired: true,
                        prefixIcon: Icon(LucideIcons.mapPin, size: 18),
                      ),
                      SizedBox(height: BentoTokens.gridGap),
                      Row(
                        children: [
                          Expanded(
                            child: GTextField(
                              label: 'Kapasitas (kW)',
                              hint: '120 kW',
                              keyboardType: TextInputType.number,
                            ),
                          ),
                          SizedBox(width: BentoTokens.gridGap),
                          Expanded(
                            child: GTextField(
                              label: 'Kode Unit',
                              hint: 'SPKLU-042',
                              suffixIcon: Icon(LucideIcons.qrCode, size: 18),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ),
  ],
);
