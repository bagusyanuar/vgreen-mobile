import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:vgreen_mobile/shared/widgets/g_badge.dart';
import 'package:vgreen_mobile/shared/widgets/g_button.dart';
import 'package:vgreen_mobile/shared/widgets/g_checkbox.dart';
import 'package:vgreen_mobile/shared/widgets/g_chip.dart';
import 'package:vgreen_mobile/shared/widgets/g_combobox.dart';
import 'package:vgreen_mobile/shared/widgets/g_date_field.dart';
import 'package:vgreen_mobile/shared/widgets/g_password_field.dart';
import 'package:vgreen_mobile/shared/widgets/g_radio.dart';
import 'package:vgreen_mobile/shared/widgets/g_switch.dart';
import 'package:vgreen_mobile/shared/widgets/g_text_field.dart';

Widget _wrapWithApp(Widget child) {
  return MaterialApp(
    home: Scaffold(
      body: Padding(padding: const EdgeInsets.all(16), child: child),
    ),
  );
}

void main() {
  group('GTextField', () {
    testWidgets('renders external top label, hint, and validates input', (
      tester,
    ) async {
      final formKey = GlobalKey<FormState>();
      final controller = TextEditingController();
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        _wrapWithApp(
          Form(
            key: formKey,
            child: GTextField(
              label: 'Nama Lengkap',
              hint: 'Masukkan nama',
              controller: controller,
              validator: (v) => (v == null || v.isEmpty) ? 'Wajib diisi' : null,
            ),
          ),
        ),
      );

      expect(find.text('Nama Lengkap'), findsOneWidget);
      expect(find.text('Masukkan nama'), findsOneWidget);

      expect(formKey.currentState!.validate(), isFalse);
      await tester.pump();
      expect(find.text('Wajib diisi'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField), 'Budi Santoso');
      expect(formKey.currentState!.validate(), isTrue);
    });

    testWidgets('supports custom labelWidget slot', (tester) async {
      await tester.pumpWidget(
        _wrapWithApp(
          const GTextField(
            labelWidget: Row(
              children: [Text('Custom Label'), Icon(Icons.info_outline)],
            ),
          ),
        ),
      );

      expect(find.text('Custom Label'), findsOneWidget);
      expect(find.byIcon(Icons.info_outline), findsOneWidget);
    });

    testWidgets('renders 1px border and animates to primary color on focus', (
      tester,
    ) async {
      const primaryColor = Color(0xFF145DFB);
      const outlineColor = Color(0xFFCCCCCC);

      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(
            useMaterial3: true,
            colorScheme: const ColorScheme.light(
              primary: primaryColor,
              outlineVariant: outlineColor,
            ),
          ),
          home: const Scaffold(
            body: Padding(
              padding: EdgeInsets.all(16),
              child: GTextField(label: 'Email'),
            ),
          ),
        ),
      );

      InputDecorator decorator() =>
          tester.widget<InputDecorator>(find.byType(InputDecorator));

      final restingBorder =
          decorator().decoration.enabledBorder! as OutlineInputBorder;
      expect(restingBorder.borderSide.width, 1.0);
      expect(restingBorder.borderSide.color, outlineColor);

      await tester.tap(find.byType(TextFormField));
      await tester.pumpAndSettle();

      final focusedBorder =
          decorator().decoration.focusedBorder! as OutlineInputBorder;
      expect(focusedBorder.borderSide.width, 1.0);
      expect(focusedBorder.borderSide.color, primaryColor);
    });

    testWidgets(
      'supports tonal variant, 10dp medium radius, helperText, and isRequired',
      (tester) async {
        const surfaceLow = Color(0xFFF3F4F6);
        const outlineColor = Color(0xFFCCCCCC);

        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData(
              useMaterial3: true,
              colorScheme: const ColorScheme.light(
                surfaceContainerLow: surfaceLow,
                outlineVariant: outlineColor,
              ),
            ),
            home: const Scaffold(
              body: Padding(
                padding: EdgeInsets.all(16),
                child: GTextField(
                  label: 'Kode Unit',
                  helperText: 'Format: SPKLU-XXX',
                  isRequired: true,
                  variant: GTextFieldVariant.tonal,
                ),
              ),
            ),
          ),
        );

        expect(find.text('Kode Unit *', findRichText: true), findsOneWidget);
        expect(find.text('Format: SPKLU-XXX'), findsOneWidget);

        final decorator = tester.widget<InputDecorator>(
          find.byType(InputDecorator),
        );
        expect(decorator.decoration.fillColor, surfaceLow);

        final restingBorder =
            decorator.decoration.enabledBorder! as OutlineInputBorder;
        expect(restingBorder.borderRadius, BorderRadius.circular(10.0));
        expect(
          restingBorder.borderSide.color,
          outlineColor.withValues(alpha: 0.45),
        );
      },
    );

    testWidgets('balances left and right gap around prefixIcon', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrapWithApp(
          const GTextField(
            label: 'Lokasi',
            hint: 'SPKLU Sudirman',
            prefixIcon: Icon(LucideIcons.mapPin, size: 18),
          ),
        ),
      );

      final boxRect = tester.getRect(find.byType(InputDecorator));
      final iconRect = tester.getRect(find.byIcon(LucideIcons.mapPin));
      final textRect = tester.getRect(find.byType(EditableText));

      final leftGap = iconRect.left - boxRect.left;
      final rightGap = textRect.left - iconRect.right;

      expect(leftGap, 14.0);
      expect(rightGap, 12.0);
    });

    testWidgets(
      'scales height proportionally across small, medium, and large',
      (tester) async {
        await tester.pumpWidget(
          _wrapWithApp(
            const Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                GTextField(
                  hint: 'Small',
                  size: GTextFieldSize.small,
                  prefixIcon: Icon(LucideIcons.mail),
                ),
                SizedBox(height: 8),
                GTextField(
                  hint: 'Medium',
                  size: GTextFieldSize.medium,
                  prefixIcon: Icon(LucideIcons.mail),
                ),
                SizedBox(height: 8),
                GTextField(
                  hint: 'Large',
                  size: GTextFieldSize.large,
                  prefixIcon: Icon(LucideIcons.mail),
                ),
              ],
            ),
          ),
        );

        final decorators = tester
            .widgetList<InputDecorator>(find.byType(InputDecorator))
            .toList();
        expect(decorators, hasLength(3));

        final smallHeight = tester.getRect(find.byWidget(decorators[0])).height;
        final mediumHeight = tester
            .getRect(find.byWidget(decorators[1]))
            .height;
        final largeHeight = tester.getRect(find.byWidget(decorators[2])).height;

        expect(smallHeight, lessThan(mediumHeight));
        expect(mediumHeight, lessThan(largeHeight));
      },
    );

    testWidgets(
      'scales height proportionally across small, medium, and large',
      (tester) async {
        await tester.pumpWidget(
          _wrapWithApp(
            const Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                GTextField(
                  hint: 'Small',
                  size: GTextFieldSize.small,
                  prefixIcon: Icon(LucideIcons.mail),
                ),
                SizedBox(height: 8),
                GTextField(
                  hint: 'Medium',
                  size: GTextFieldSize.medium,
                  prefixIcon: Icon(LucideIcons.mail),
                ),
                SizedBox(height: 8),
                GTextField(
                  hint: 'Large',
                  size: GTextFieldSize.large,
                  prefixIcon: Icon(LucideIcons.mail),
                ),
              ],
            ),
          ),
        );

        final decorators = tester
            .widgetList<InputDecorator>(find.byType(InputDecorator))
            .toList();
        expect(decorators, hasLength(3));

        final smallHeight = tester.getRect(find.byWidget(decorators[0])).height;
        final mediumHeight = tester
            .getRect(find.byWidget(decorators[1]))
            .height;
        final largeHeight = tester.getRect(find.byWidget(decorators[2])).height;

        expect(smallHeight, lessThan(mediumHeight));
        expect(mediumHeight, lessThan(largeHeight));

        final smallBorder =
            decorators[0].decoration.enabledBorder! as OutlineInputBorder;
        final mediumBorder =
            decorators[1].decoration.enabledBorder! as OutlineInputBorder;
        final largeBorder =
            decorators[2].decoration.enabledBorder! as OutlineInputBorder;

        expect(smallBorder.borderRadius, BorderRadius.circular(8.0));
        expect(mediumBorder.borderRadius, BorderRadius.circular(10.0));
        expect(largeBorder.borderRadius, BorderRadius.circular(12.0));
      },
    );
  });

  group('GPasswordField', () {
    testWidgets('toggles obscureText when visibility icon is tapped', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrapWithApp(const GPasswordField(label: 'Kata Sandi')),
      );

      expect(find.text('Kata sandi'), findsNothing);
      expect(find.text('Kata Sandi'), findsOneWidget);

      final textFieldFinder = find.byType(TextField);
      expect(tester.widget<TextField>(textFieldFinder).obscureText, isTrue);

      await tester.tap(find.byIcon(LucideIcons.eye));
      await tester.pump();

      expect(tester.widget<TextField>(textFieldFinder).obscureText, isFalse);
      expect(find.byIcon(LucideIcons.eyeOff), findsOneWidget);
    });

    testWidgets('balances prefix and suffix icon edge gaps symmetrically', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrapWithApp(const GPasswordField(label: 'Kata Sandi')),
      );

      final boxRect = tester.getRect(find.byType(InputDecorator));
      final lockRect = tester.getRect(find.byIcon(LucideIcons.lock));
      final eyeRect = tester.getRect(find.byIcon(LucideIcons.eye));

      final leftEdgeGap = lockRect.left - boxRect.left;
      final rightEdgeGap = boxRect.right - eyeRect.right;

      expect(leftEdgeGap, 14.0);
      expect(rightEdgeGap, 14.0);
    });
  });

  group('GButton', () {
    testWidgets('renders variants and handles tap', (tester) async {
      var tapped = false;

      await tester.pumpWidget(
        _wrapWithApp(
          Column(
            children: [
              GButton(label: 'Simpan', onPressed: () => tapped = true),
              GButton(
                label: 'Tonal',
                variant: GButtonVariant.tonal,
                onPressed: () {},
              ),
              GButton(
                label: 'Outlined',
                variant: GButtonVariant.outlined,
                onPressed: () {},
              ),
              GButton(
                label: 'Batal',
                variant: GButtonVariant.text,
                onPressed: () {},
              ),
            ],
          ),
        ),
      );

      expect(find.text('Simpan'), findsOneWidget);
      expect(find.text('Tonal'), findsOneWidget);
      expect(find.text('Outlined'), findsOneWidget);
      expect(find.text('Batal'), findsOneWidget);

      await tester.tap(find.text('Simpan'));
      expect(tapped, isTrue);
    });

    testWidgets('shows loading indicator and disables tap when isLoading', (
      tester,
    ) async {
      var tapped = false;

      await tester.pumpWidget(
        _wrapWithApp(
          GButton(
            label: 'Masuk',
            isLoading: true,
            onPressed: () => tapped = true,
          ),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Masuk'), findsNothing);

      await tester.tap(find.byType(GButton));
      expect(tapped, isFalse);
    });

    testWidgets('supports small, medium, and large size presets', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrapWithApp(
          Column(
            children: [
              GTextField(label: 'Small', size: GTextFieldSize.small),
              GTextField(label: 'Large', size: GTextFieldSize.large),
              GButton(
                label: 'Small Btn',
                size: GButtonSize.small,
                onPressed: () {},
              ),
              GButton(
                label: 'Large Btn',
                size: GButtonSize.large,
                onPressed: () {},
              ),
            ],
          ),
        ),
      );

      expect(find.text('Small'), findsOneWidget);
      expect(find.text('Large'), findsOneWidget);
      expect(find.text('Small Btn'), findsOneWidget);
      expect(find.text('Large Btn'), findsOneWidget);
    });

    testWidgets('supports disabled flag and GButton.icon constructor', (
      tester,
    ) async {
      var disabledTapped = false;
      var iconTapped = false;

      await tester.pumpWidget(
        _wrapWithApp(
          Column(
            children: [
              GButton(
                label: 'Disabled',
                disabled: true,
                onPressed: () => disabledTapped = true,
              ),
              GButton.icon(
                icon: const Icon(LucideIcons.plus),
                variant: GButtonVariant.outlined,
                tooltip: 'Tambah',
                onPressed: () => iconTapped = true,
              ),
            ],
          ),
        ),
      );

      await tester.tap(find.text('Disabled'));
      expect(disabledTapped, isFalse);

      await tester.tap(find.byIcon(LucideIcons.plus));
      expect(iconTapped, isTrue);
    });
  });

  group('GCheckbox', () {
    testWidgets('toggles checked state and supports tristate', (tester) async {
      bool? checked = false;

      await tester.pumpWidget(
        _wrapWithApp(
          StatefulBuilder(
            builder: (context, setState) {
              return GCheckbox(
                value: checked,
                tristate: true,
                label: 'Setuju',
                subtitle: 'Syarat dan ketentuan',
                onChanged: (value) => setState(() => checked = value),
              );
            },
          ),
        ),
      );

      expect(find.text('Setuju'), findsOneWidget);
      expect(find.text('Syarat dan ketentuan'), findsOneWidget);

      await tester.tap(find.byType(GCheckbox));
      await tester.pumpAndSettle();
      expect(checked, isTrue);
      expect(find.byIcon(LucideIcons.check), findsOneWidget);

      await tester.tap(find.byType(GCheckbox));
      await tester.pumpAndSettle();
      expect(checked, isNull);
      expect(find.byIcon(LucideIcons.minus), findsOneWidget);

      await tester.tap(find.byType(GCheckbox));
      await tester.pumpAndSettle();
      expect(checked, isFalse);
    });
  });

  group('GRadio', () {
    testWidgets('updates selected value when tapped', (tester) async {
      String? selected = 'monthly';

      await tester.pumpWidget(
        _wrapWithApp(
          StatefulBuilder(
            builder: (context, setState) {
              return Row(
                children: [
                  GRadio<String>(
                    value: 'annually',
                    groupValue: selected,
                    label: 'Tahunan',
                    onChanged: (value) => setState(() => selected = value),
                  ),
                  GRadio<String>(
                    value: 'monthly',
                    groupValue: selected,
                    label: 'Bulanan',
                    onChanged: (value) => setState(() => selected = value),
                  ),
                ],
              );
            },
          ),
        ),
      );

      expect(selected, 'monthly');

      await tester.tap(find.text('Tahunan'));
      await tester.pumpAndSettle();
      expect(selected, 'annually');
    });
  });

  group('GSwitch', () {
    testWidgets('toggles value when tapped and supports size presets', (
      tester,
    ) async {
      var active = false;

      await tester.pumpWidget(
        _wrapWithApp(
          StatefulBuilder(
            builder: (context, setState) {
              return Column(
                children: [
                  GSwitch(
                    value: active,
                    size: GSwitchSize.small,
                    label: 'Auto Sync',
                    subtitle: 'Sinkronisasi otomatis',
                    onChanged: (value) => setState(() => active = value),
                  ),
                  GSwitch(
                    value: true,
                    size: GSwitchSize.large,
                    onChanged: (_) {},
                  ),
                ],
              );
            },
          ),
        ),
      );

      expect(find.text('Auto Sync'), findsOneWidget);
      expect(find.text('Sinkronisasi otomatis'), findsOneWidget);

      await tester.tap(find.text('Auto Sync'));
      await tester.pumpAndSettle();
      expect(active, isTrue);
    });
  });

  group('GCombobox', () {
    testWidgets(
      'static mode opens bottom sheet, filters, selects, and clears',
      (tester) async {
        String? selected;

        await tester.pumpWidget(
          _wrapWithApp(
            StatefulBuilder(
              builder: (context, setState) {
                return GCombobox<String>(
                  label: 'Kota',
                  hint: 'Pilih kota',
                  value: selected,
                  items: const ['Jakarta', 'Bandung', 'Surabaya'],
                  itemLabel: (item) => item,
                  onChanged: (value) => setState(() => selected = value),
                );
              },
            ),
          ),
        );

        await tester.tap(find.byType(TextFormField));
        await tester.pumpAndSettle();

        expect(find.text('Jakarta'), findsOneWidget);
        expect(find.text('Bandung'), findsOneWidget);

        await tester.enterText(find.byType(TextFormField).last, 'band');
        await tester.pump();
        expect(find.text('Bandung'), findsOneWidget);
        expect(find.text('Jakarta'), findsNothing);

        await tester.tap(find.text('Bandung'));
        await tester.pumpAndSettle();
        expect(selected, 'Bandung');
        expect(find.text('Bandung'), findsOneWidget);

        await tester.tap(find.byIcon(LucideIcons.circleX));
        await tester.pumpAndSettle();
        expect(selected, isNull);
      },
    );

    testWidgets('async mode fetches pages and loads next page on scroll', (
      tester,
    ) async {
      String? selected;
      final fetchedPages = <int>[];

      await tester.pumpWidget(
        _wrapWithApp(
          StatefulBuilder(
            builder: (context, setState) {
              return GCombobox<String>(
                label: 'Unit',
                value: selected,
                itemLabel: (item) => item,
                debounceDuration: const Duration(milliseconds: 50),
                onFetch: (query, page) async {
                  fetchedPages.add(page);
                  if (page == 1) {
                    return GComboboxPage(
                      items: List.generate(15, (i) => 'Unit ${i + 1}'),
                      hasMore: true,
                    );
                  }
                  return const GComboboxPage(
                    items: ['Unit 16', 'Unit 17'],
                    hasMore: false,
                  );
                },
                onChanged: (value) => setState(() => selected = value),
              );
            },
          ),
        ),
      );

      await tester.tap(find.byType(TextFormField));
      await tester.pumpAndSettle();

      expect(fetchedPages, [1]);
      expect(find.text('Unit 1'), findsOneWidget);

      await tester.drag(find.byType(ListView), const Offset(0, -800));
      await tester.pumpAndSettle();

      expect(fetchedPages, [1, 2]);
      await tester.ensureVisible(find.text('Unit 16'));
      await tester.pumpAndSettle();
      expect(find.text('Unit 16'), findsOneWidget);

      await tester.tap(find.text('Unit 16'));
      await tester.pumpAndSettle();
      expect(selected, 'Unit 16');
    });
  });

  group('GBadge', () {
    testWidgets('renders tones, variants, dot, and handles tap', (
      tester,
    ) async {
      var tapped = false;

      await tester.pumpWidget(
        _wrapWithApp(
          Column(
            children: [
              const GBadge(
                label: 'Aktif',
                tone: GBadgeTone.success,
                showDot: true,
              ),
              GBadge(
                label: 'Filter',
                variant: GBadgeVariant.outlined,
                onTap: () => tapped = true,
              ),
            ],
          ),
        ),
      );

      expect(find.text('Aktif'), findsOneWidget);
      expect(find.text('Filter'), findsOneWidget);

      await tester.tap(find.text('Filter'));
      expect(tapped, isTrue);
    });
  });

  group('GDateField', () {
    testWidgets('opens anchored popover calendar, confirms date, and clears', (
      tester,
    ) async {
      DateTime? selected = DateTime(2026, 12, 3);

      await tester.pumpWidget(
        _wrapWithApp(
          StatefulBuilder(
            builder: (context, setState) {
              return GDateField(
                label: 'Tanggal Inspeksi',
                value: selected,
                onChanged: (value) => setState(() => selected = value),
              );
            },
          ),
        ),
      );

      expect(find.text('Tanggal Inspeksi'), findsOneWidget);
      expect(find.text('03 Des 2026'), findsOneWidget);

      await tester.tap(find.byType(TextFormField));
      await tester.pumpAndSettle();

      expect(find.text('Desember 2026'), findsOneWidget);
      expect(find.text('Hari Ini'), findsOneWidget);

      await tester.tap(find.text('15'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Pilih'));
      await tester.pumpAndSettle();

      expect(selected, DateTime(2026, 12, 15));
      expect(find.text('15 Des 2026'), findsOneWidget);

      await tester.tap(find.byIcon(LucideIcons.circleX));
      await tester.pumpAndSettle();

      expect(selected, isNull);
    });

    testWidgets('supports bottomSheet presentation', (tester) async {
      DateTime? selected = DateTime(2026, 12, 3);

      await tester.pumpWidget(
        _wrapWithApp(
          StatefulBuilder(
            builder: (context, setState) {
              return GDateField(
                label: 'Tanggal Sheet',
                value: selected,
                presentation: GDatePickerPresentation.bottomSheet,
                onChanged: (value) => setState(() => selected = value),
              );
            },
          ),
        ),
      );

      await tester.tap(find.byType(TextFormField));
      await tester.pumpAndSettle();

      expect(find.text('Desember 2026'), findsOneWidget);
      await tester.tap(find.text('20'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Pilih'));
      await tester.pumpAndSettle();

      expect(selected, DateTime(2026, 12, 20));
    });

    testWidgets(
      'supports headless triggerBuilder, pickerBuilder, and validation',
      (tester) async {
        final formKey = GlobalKey<FormState>();
        DateTime? selected;

        await tester.pumpWidget(
          _wrapWithApp(
            Form(
              key: formKey,
              child: StatefulBuilder(
                builder: (context, setState) {
                  return GDateField(
                    value: selected,
                    validator: (value) =>
                        value == null ? 'Tanggal wajib' : null,
                    onChanged: (value) => setState(() => selected = value),
                    pickerBuilder: (context, current) async =>
                        DateTime(2026, 12, 20),
                    triggerBuilder: (context, displayText, onTap, errorText) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          InkWell(
                            onTap: onTap,
                            child: Text(
                              displayText.isEmpty
                                  ? 'Pilih Custom'
                                  : displayText,
                            ),
                          ),
                          if (errorText != null) Text(errorText),
                        ],
                      );
                    },
                  );
                },
              ),
            ),
          ),
        );

        expect(formKey.currentState!.validate(), isFalse);
        await tester.pump();
        expect(find.text('Tanggal wajib'), findsOneWidget);

        await tester.tap(find.text('Pilih Custom'));
        await tester.pumpAndSettle();

        expect(selected, DateTime(2026, 12, 20));
        expect(find.text('20 Des 2026'), findsOneWidget);
        expect(formKey.currentState!.validate(), isTrue);
      },
    );
  });

  group('GChip', () {
    testWidgets('toggles selection, renders count, and handles delete', (
      tester,
    ) async {
      var selected = false;
      var deleted = false;

      await tester.pumpWidget(
        _wrapWithApp(
          StatefulBuilder(
            builder: (context, setState) {
              return GChip(
                label: 'Operasional',
                tone: GChipTone.success,
                count: 12,
                selected: selected,
                showCheckmark: true,
                onSelected: (value) => setState(() => selected = value),
                onDeleted: () => deleted = true,
              );
            },
          ),
        ),
      );

      expect(find.text('Operasional'), findsOneWidget);
      expect(find.text('12'), findsOneWidget);
      expect(find.byIcon(LucideIcons.check), findsNothing);

      await tester.tap(find.text('Operasional'));
      await tester.pumpAndSettle();

      expect(selected, isTrue);
      expect(find.byIcon(LucideIcons.check), findsOneWidget);

      await tester.tap(find.byIcon(LucideIcons.x));
      await tester.pumpAndSettle();

      expect(deleted, isTrue);
    });

    testWidgets('ignores taps when disabled', (tester) async {
      var tapped = false;

      await tester.pumpWidget(
        _wrapWithApp(
          GChip(
            label: 'Disabled Chip',
            enabled: false,
            onTap: () => tapped = true,
          ),
        ),
      );

      await tester.tap(find.text('Disabled Chip'));
      expect(tapped, isFalse);
    });

    testWidgets('renders semantic status dot when showDot is true', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrapWithApp(
          const GChip(label: 'Aktif', tone: GChipTone.success, showDot: true),
        ),
      );

      expect(find.text('Aktif'), findsOneWidget);
      final dotFinder = find.byWidgetPredicate(
        (widget) =>
            widget is Container &&
            widget.decoration is BoxDecoration &&
            (widget.decoration! as BoxDecoration).shape == BoxShape.circle,
      );
      expect(dotFinder, findsOneWidget);
    });
  });
}
