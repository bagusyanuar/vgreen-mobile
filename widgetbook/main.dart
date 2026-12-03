import 'package:material_ui/material_ui.dart';
import 'package:vgreen_mobile/core/theme/app_theme.dart';
import 'package:widgetbook/widgetbook.dart';

import 'stories/shared/shared_stories.dart';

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
      directories: [sharedWidgetsFolder],
    );
  }
}
