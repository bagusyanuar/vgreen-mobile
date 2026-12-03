import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:vgreen_mobile/features/auth/presentation/pages/login_page.dart';

void main() {
  testWidgets(
    'LoginPage validates empty fields and toggles password visibility',
    (WidgetTester tester) async {
      await tester.pumpWidget(const MaterialApp(home: LoginPage()));

      expect(find.text('Selamat Datang Kembali'), findsOneWidget);
      expect(find.text('Masuk Akun Petugas'), findsOneWidget);

      await tester.tap(find.widgetWithText(FilledButton, 'Masuk'));
      await tester.pump();

      expect(find.text('Email wajib diisi'), findsOneWidget);
      expect(find.text('Kata sandi wajib diisi'), findsOneWidget);

      await tester.tap(find.byIcon(LucideIcons.eye));
      await tester.pump();

      expect(find.byIcon(LucideIcons.eyeOff), findsOneWidget);
    },
  );
}
