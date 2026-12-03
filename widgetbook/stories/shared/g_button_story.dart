import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vgreen_mobile/core/theme/bento_tokens.dart';
import 'package:vgreen_mobile/shared/widgets/g_button.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../helpers/story_preview.dart';

final gButtonComponent = WidgetbookComponent(
  name: 'GButton',
  useCases: [
    WidgetbookUseCase(
      name: 'Interactive',
      builder: (context) {
        final label = context.knobs.string(
          label: 'Label',
          initialValue: 'Simpan Data',
        );
        final variant = context.knobs.object.dropdown(
          label: 'Variant',
          options: GButtonVariant.values,
          labelBuilder: (value) => value.name,
        );
        final size = context.knobs.object.dropdown(
          label: 'Size',
          options: GButtonSize.values,
          labelBuilder: (value) => value.name,
        );
        final isLoading = context.knobs.boolean(
          label: 'Loading',
          initialValue: false,
        );
        final isFullWidth = context.knobs.boolean(
          label: 'Full Width',
          initialValue: true,
        );
        final disabled = context.knobs.boolean(
          label: 'Disabled',
          initialValue: false,
        );
        final showLeading = context.knobs.boolean(
          label: 'Leading Icon',
          initialValue: false,
        );

        return StoryCenteredPadding(
          child: GButton(
            label: label,
            variant: variant,
            size: size,
            isLoading: isLoading,
            disabled: disabled,
            isFullWidth: isFullWidth,
            leading: showLeading ? const Icon(LucideIcons.zap, size: 18) : null,
            onPressed: () {},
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
                GButton(
                  label: 'Primary',
                  variant: GButtonVariant.primary,
                  onPressed: () {},
                ),
                const SizedBox(height: BentoTokens.gridGap),
                const GButton(
                  label: 'Primary Disabled',
                  variant: GButtonVariant.primary,
                  disabled: true,
                  onPressed: null,
                ),
                const SizedBox(height: BentoTokens.gridGap),
                GButton(
                  label: 'Tonal',
                  variant: GButtonVariant.tonal,
                  onPressed: () {},
                ),
                const SizedBox(height: BentoTokens.gridGap),
                GButton(
                  label: 'Outlined',
                  variant: GButtonVariant.outlined,
                  onPressed: () {},
                ),
                const SizedBox(height: BentoTokens.gridGap),
                GButton(
                  label: 'Text / Cancel',
                  variant: GButtonVariant.text,
                  onPressed: () {},
                ),
              ],
            ),
          ),
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Icon Only',
      builder: (context) {
        final size = context.knobs.object.dropdown(
          label: 'Size',
          options: GButtonSize.values,
          initialOption: GButtonSize.medium,
          labelBuilder: (value) => value.name,
        );
        final isLoading = context.knobs.boolean(
          label: 'Loading',
          initialValue: false,
        );
        final disabled = context.knobs.boolean(
          label: 'Disabled',
          initialValue: false,
        );

        return Center(
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              GButton.icon(
                icon: const Icon(LucideIcons.plus, size: 18),
                variant: GButtonVariant.primary,
                size: size,
                isLoading: isLoading,
                disabled: disabled,
                tooltip: 'Tambah',
                onPressed: () {},
              ),
              GButton.icon(
                icon: const Icon(LucideIcons.slidersHorizontal, size: 18),
                variant: GButtonVariant.tonal,
                size: size,
                isLoading: isLoading,
                disabled: disabled,
                tooltip: 'Filter',
                onPressed: () {},
              ),
              GButton.icon(
                icon: const Icon(LucideIcons.pencil, size: 18),
                variant: GButtonVariant.outlined,
                size: size,
                isLoading: isLoading,
                disabled: disabled,
                tooltip: 'Ubah',
                onPressed: () {},
              ),
              GButton.icon(
                icon: const Icon(LucideIcons.trash2, size: 18),
                variant: GButtonVariant.text,
                size: size,
                isLoading: isLoading,
                disabled: disabled,
                tooltip: 'Hapus',
                onPressed: () {},
              ),
            ],
          ),
        );
      },
    ),
  ],
);
