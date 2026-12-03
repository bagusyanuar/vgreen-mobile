import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vgreen_mobile/shared/widgets/g_combobox.dart';
import 'package:vgreen_mobile/shared/widgets/g_text_field.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../helpers/story_preview.dart';

final gComboboxComponent = WidgetbookComponent(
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
            return StoryCenteredPadding(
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
                prefixIcon: const Icon(LucideIcons.mapPin, size: 18),
                onChanged: (value) => setState(() => selected = value),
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
            return StoryCenteredPadding(
              child: GCombobox<String>(
                label: 'Unit SPKLU (Async)',
                hint: 'Cari atau pilih unit...',
                value: selected,
                itemLabel: (item) => item,
                prefixIcon: const Icon(LucideIcons.zap, size: 18),
                onFetch: (query, page) async {
                  await Future<void>.delayed(const Duration(milliseconds: 450));
                  const pageSize = 10;
                  final filtered = query.isEmpty
                      ? allStations
                      : allStations
                            .where(
                              (s) =>
                                  s.toLowerCase().contains(query.toLowerCase()),
                            )
                            .toList();
                  final start = (page - 1) * pageSize;
                  if (start >= filtered.length) {
                    return const GComboboxPage(items: []);
                  }
                  final end = (start + pageSize).clamp(0, filtered.length);
                  return GComboboxPage(
                    items: filtered.sublist(start, end),
                    hasMore: end < filtered.length,
                  );
                },
                onChanged: (value) => setState(() => selected = value),
              ),
            );
          },
        );
      },
    ),
  ],
);
