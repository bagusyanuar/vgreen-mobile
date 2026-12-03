import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vgreen_mobile/core/theme/app_theme.dart';
import 'package:vgreen_mobile/core/theme/bento_tokens.dart';
import 'package:vgreen_mobile/shared/widgets/bento_card.dart';
import 'package:vgreen_mobile/shared/widgets/g_badge.dart';
import 'package:vgreen_mobile/shared/widgets/g_button.dart';
import 'package:vgreen_mobile/shared/widgets/g_checkbox.dart';
import 'package:vgreen_mobile/shared/widgets/g_combobox.dart';
import 'package:vgreen_mobile/shared/widgets/g_password_field.dart';
import 'package:vgreen_mobile/shared/widgets/g_radio.dart';
import 'package:vgreen_mobile/shared/widgets/g_switch.dart';
import 'package:vgreen_mobile/shared/widgets/g_text_field.dart';
import 'package:widgetbook/widgetbook.dart';

void main() {
  runApp(const WidgetbookApp());
}

class WidgetbookApp extends StatelessWidget {
  const WidgetbookApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Widgetbook(
      appBuilder: (context, child) =>
          ColoredBox(color: Colors.transparent, child: child),
      addons: [
        ThemeAddon<ThemeData>(
          themes: [
            WidgetbookTheme(name: 'Light', data: AppTheme.light),
            WidgetbookTheme(name: 'Dark', data: AppTheme.dark),
          ],
          themeBuilder: (context, theme, child) => MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: theme,
            home: Scaffold(body: child),
          ),
        ),
        TextScaleAddon(),
      ],
      directories: [
        WidgetbookFolder(
          name: 'Shared Widgets',
          children: [
            WidgetbookComponent(
              name: 'BentoCard',
              useCases: [
                WidgetbookUseCase(
                  name: 'Interactive & Slots',
                  builder: (context) {
                    final showHeader = context.knobs.boolean(
                      label: 'Show Header',
                      initialValue: true,
                    );
                    final showFooter = context.knobs.boolean(
                      label: 'Show Footer',
                      initialValue: true,
                    );
                    final tappable = context.knobs.boolean(
                      label: 'Tappable',
                      initialValue: true,
                    );
                    final title = context.knobs.string(
                      label: 'Title',
                      initialValue: 'Energy Saved',
                    );
                    final value = context.knobs.string(
                      label: 'Value',
                      initialValue: '128 kWh',
                    );

                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(
                          BentoTokens.screenPadding,
                        ),
                        child: SizedBox(
                          width: 220,
                          child: BentoCard(
                            onTap: tappable ? () {} : null,
                            header: showHeader
                                ? Text(
                                    title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelLarge,
                                  )
                                : null,
                            footer: showFooter
                                ? Text(
                                    '+12% vs last week',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context).textTheme.bodySmall
                                        ?.copyWith(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .primary,
                                        ),
                                  )
                                : null,
                            child: Text(
                              value,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.headlineMedium,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
                WidgetbookUseCase(
                  name: 'Bento Grid Sample',
                  builder: (context) {
                    return SingleChildScrollView(
                      padding: const EdgeInsets.all(BentoTokens.screenPadding),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: BentoCard(
                                  onTap: () {},
                                  header: const Text('Today'),
                                  child: Text(
                                    '42 pts',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge,
                                  ),
                                ),
                              ),
                              const SizedBox(width: BentoTokens.gridGap),
                              Expanded(
                                child: BentoCard(
                                  onTap: () {},
                                  backgroundColor: Theme.of(context)
                                      .colorScheme
                                      .primaryContainer,
                                  header: const Text('Streak'),
                                  child: Text(
                                    '7 days',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: BentoTokens.gridGap),
                          SizedBox(
                            width: double.infinity,
                            child: BentoCard(
                              onTap: () {},
                              header: const Text('Weekly Summary'),
                              footer: const Text('Tap to view details'),
                              child: Text(
                                'Your eco impact is up 18% this week.',
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
            WidgetbookComponent(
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

                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(
                          BentoTokens.screenPadding,
                        ),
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
                      ),
                    );
                  },
                ),
                WidgetbookUseCase(
                  name: '2-Column Bento Form',
                  builder: (context) {
                    return Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(
                          BentoTokens.screenPadding,
                        ),
                        child: BentoCard(
                          backgroundColor: Theme.of(context)
                              .colorScheme
                              .surfaceContainerLow,
                          padding: const EdgeInsets.all(20),
                          child: const Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              GTextField(
                                label: 'Nama',
                                hint: 'Good Store Official',
                              ),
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
                                      suffixIcon: Icon(
                                        LucideIcons.qrCode,
                                        size: 18,
                                      ),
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
            ),
            WidgetbookComponent(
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

                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(
                          BentoTokens.screenPadding,
                        ),
                        child: GPasswordField(
                          label: label,
                          hint: hint,
                          size: size,
                          enabled: enabled,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
            WidgetbookComponent(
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

                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(
                          BentoTokens.screenPadding,
                        ),
                        child: GButton(
                          label: label,
                          variant: variant,
                          size: size,
                          isLoading: isLoading,
                          disabled: disabled,
                          isFullWidth: isFullWidth,
                          leading: showLeading
                              ? const Icon(LucideIcons.zap, size: 18)
                              : null,
                          onPressed: () {},
                        ),
                      ),
                    );
                  },
                ),
                WidgetbookUseCase(
                  name: 'All Variants',
                  builder: (context) {
                    return Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(
                          BentoTokens.screenPadding,
                        ),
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
                            icon: const Icon(
                              LucideIcons.slidersHorizontal,
                              size: 18,
                            ),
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
            ),
            WidgetbookComponent(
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
                        return Center(
                          child: Padding(
                            padding: const EdgeInsets.all(
                              BentoTokens.screenPadding,
                            ),
                            child: GCheckbox(
                              value: checked,
                              tristate: tristate,
                              label: label,
                              subtitle: showSubtitle ? subtitle : null,
                              onChanged: disabled
                                  ? null
                                  : (value) => setState(() => checked = value),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ],
            ),
            WidgetbookComponent(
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
                        return Center(
                          child: Padding(
                            padding: const EdgeInsets.all(
                              BentoTokens.screenPadding,
                            ),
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
                                      : (value) =>
                                            setState(() => selected = value),
                                ),
                                GRadio<String>(
                                  value: 'monthly',
                                  groupValue: selected,
                                  label: 'Bulanan',
                                  onChanged: disabled
                                      ? null
                                      : (value) =>
                                            setState(() => selected = value),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ],
            ),
            WidgetbookComponent(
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
                        return Center(
                          child: Padding(
                            padding: const EdgeInsets.all(
                              BentoTokens.screenPadding,
                            ),
                            child: GSwitch(
                              value: enabled,
                              size: size,
                              label: label,
                              subtitle: showSubtitle ? subtitle : null,
                              onChanged: disabled
                                  ? null
                                  : (value) => setState(() => enabled = value),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'GCombobox',
              useCases: [
                WidgetbookUseCase(
                  name: 'Static & Searchable',
                  builder: (context) {
                    final searchable = context.knobs.boolean(
                      label: 'Searchable',
                      initialValue: true,
                    );
                    final isClearable = context.knobs.boolean(
                      label: 'Clearable',
                      initialValue: true,
                    );
                    final size = context.knobs.object.dropdown(
                      label: 'Size',
                      options: GTextFieldSize.values,
                      initialOption: GTextFieldSize.medium,
                      labelBuilder: (value) => value.name,
                    );
                    final disabled = context.knobs.boolean(
                      label: 'Disabled',
                      initialValue: false,
                    );

                    const cities = [
                      'Jakarta Pusat',
                      'Jakarta Selatan',
                      'Bandung',
                      'Surabaya',
                      'Semarang',
                      'Yogyakarta',
                      'Denpasar',
                    ];

                    String? selected = 'Jakarta Pusat';
                    return StatefulBuilder(
                      builder: (context, setState) {
                        return Center(
                          child: Padding(
                            padding: const EdgeInsets.all(
                              BentoTokens.screenPadding,
                            ),
                            child: GCombobox<String>(
                              label: 'Lokasi Stasiun',
                              hint: 'Pilih lokasi',
                              value: selected,
                              items: cities,
                              itemLabel: (item) => item,
                              searchable: searchable,
                              isClearable: isClearable,
                              size: size,
                              enabled: !disabled,
                              prefixIcon: const Icon(
                                LucideIcons.mapPin,
                                size: 18,
                              ),
                              onChanged: (value) =>
                                  setState(() => selected = value),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
                WidgetbookUseCase(
                  name: 'Async + Pagination',
                  builder: (context) {
                    final allStations = List.generate(
                      35,
                      (index) => 'SPKLU Unit #${index + 1}',
                    );

                    String? selected;
                    return StatefulBuilder(
                      builder: (context, setState) {
                        return Center(
                          child: Padding(
                            padding: const EdgeInsets.all(
                              BentoTokens.screenPadding,
                            ),
                            child: GCombobox<String>(
                              label: 'Unit SPKLU (Async)',
                              hint: 'Cari atau pilih unit...',
                              value: selected,
                              itemLabel: (item) => item,
                              prefixIcon: const Icon(LucideIcons.zap, size: 18),
                              onFetch: (query, page) async {
                                await Future<void>.delayed(
                                  const Duration(milliseconds: 450),
                                );
                                const pageSize = 10;
                                final filtered = query.isEmpty
                                    ? allStations
                                    : allStations
                                          .where(
                                            (s) => s.toLowerCase().contains(
                                              query.toLowerCase(),
                                            ),
                                          )
                                          .toList();
                                final start = (page - 1) * pageSize;
                                if (start >= filtered.length) {
                                  return const GComboboxPage(items: []);
                                }
                                final end = (start + pageSize).clamp(
                                  0,
                                  filtered.length,
                                );
                                return GComboboxPage(
                                  items: filtered.sublist(start, end),
                                  hasMore: end < filtered.length,
                                );
                              },
                              onChanged: (value) =>
                                  setState(() => selected = value),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ],
            ),
            WidgetbookComponent(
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
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(BentoTokens.screenPadding),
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
                                GBadge(
                                  label: 'Draft',
                                  tone: GBadgeTone.neutral,
                                ),
                              ],
                            ),
                            SizedBox(height: BentoTokens.gridGap),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                GBadge(
                                  label: 'Solid',
                                  variant: GBadgeVariant.solid,
                                ),
                                GBadge(
                                  label: 'Outlined',
                                  variant: GBadgeVariant.outlined,
                                ),
                                GBadge(
                                  label: 'Pill Tag',
                                  borderRadius: 999,
                                  tone: GBadgeTone.success,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
