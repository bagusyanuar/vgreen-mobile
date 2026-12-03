import 'package:widgetbook/widgetbook.dart';

import 'bento_card_story.dart';
import 'g_badge_story.dart';
import 'g_button_story.dart';
import 'g_checkbox_story.dart';
import 'g_chip_story.dart';
import 'g_combobox_story.dart';
import 'g_date_field_story.dart';
import 'g_password_field_story.dart';
import 'g_radio_story.dart';
import 'g_switch_story.dart';
import 'g_text_field_story.dart';

/// Widgetbook folder containing all shared UI component stories.
final sharedWidgetsFolder = WidgetbookFolder(
  name: 'Shared Widgets',
  children: [
    bentoCardComponent,
    gTextFieldComponent,
    gPasswordFieldComponent,
    gButtonComponent,
    gCheckboxComponent,
    gChipComponent,
    gRadioComponent,
    gSwitchComponent,
    gComboboxComponent,
    gDateFieldComponent,
    gBadgeComponent,
  ],
);
