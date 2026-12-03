import 'dart:math' as math;

import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:vgreen_mobile/core/theme/bento_tokens.dart';
import 'package:vgreen_mobile/shared/widgets/g_button.dart';
import 'package:vgreen_mobile/shared/widgets/g_text_field.dart';

/// How [GDateField] presents its calendar picker.
enum GDatePickerPresentation { popover, bottomSheet }

/// Custom async picker callback for [GDateField] when overriding the default
/// calendar picker.
typedef GDatePickerBuilder = Future<DateTime?> Function(
  BuildContext context,
  DateTime? currentValue,
);

/// Custom trigger widget builder for [GDateField] when rendering a non-input
/// trigger (such as a Bento chip or card) while retaining [FormField] and
/// picker behavior.
typedef GDateTriggerBuilder = Widget Function(
  BuildContext context,
  String displayText,
  VoidCallback? onTap,
  String? errorText,
);

/// Semi-headless date picker field following the Genosys UI Kit benchmark.
///
/// By default, renders a [GTextField] trigger (`1` px border, `8` dp radius,
/// external top label) and opens an anchored calendar popover styled by the
/// active [ThemeData] (`AppTheme.light` / `AppTheme.dark`).
///
/// Provide [presentation], [dateFormatter], [pickerBuilder], or
/// [triggerBuilder] to customize presentation, formatting, or trigger UI
/// without duplicating form state and validation logic.
class GDateField extends StatefulWidget {
  const GDateField({
    required this.value,
    required this.onChanged,
    this.presentation = GDatePickerPresentation.popover,
    this.firstDate,
    this.lastDate,
    this.initialDate,
    this.selectableDayPredicate,
    this.dateFormatter,
    this.pickerBuilder,
    this.triggerBuilder,
    this.label,
    this.labelWidget,
    this.labelStyle,
    this.labelSpacing = 6.0,
    this.hint = 'Pilih tanggal',
    this.todayText = 'Hari Ini',
    this.confirmText = 'Pilih',
    this.cancelText = 'Batal',
    this.isClearable = true,
    this.enabled = true,
    this.size = GTextFieldSize.medium,
    this.prefixIcon,
    this.validator,
    this.autovalidateMode,
    this.fillColor,
    this.borderColor,
    this.focusedBorderColor,
    this.borderRadius = 8.0,
    super.key,
  });

  final DateTime? value;
  final ValueChanged<DateTime?>? onChanged;
  final GDatePickerPresentation presentation;
  final DateTime? firstDate;
  final DateTime? lastDate;
  final DateTime? initialDate;
  final SelectableDayPredicate? selectableDayPredicate;
  final String Function(DateTime date)? dateFormatter;
  final GDatePickerBuilder? pickerBuilder;
  final GDateTriggerBuilder? triggerBuilder;
  final String? label;
  final Widget? labelWidget;
  final TextStyle? labelStyle;
  final double labelSpacing;
  final String? hint;
  final String todayText;
  final String confirmText;
  final String cancelText;
  final bool isClearable;
  final bool enabled;
  final GTextFieldSize size;
  final Widget? prefixIcon;
  final FormFieldValidator<DateTime>? validator;
  final AutovalidateMode? autovalidateMode;
  final Color? fillColor;
  final Color? borderColor;
  final Color? focusedBorderColor;
  final double borderRadius;

  static const List<String> _shortMonths = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  static const List<String> _fullMonths = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  /// Default Indonesian short-month formatter (e.g. `03 Des 2026`).
  static String formatIndonesianDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = _shortMonths[date.month - 1];
    return '$day $month ${date.year}';
  }

  /// Full Indonesian month + year formatter (e.g. `Desember 2026`).
  static String formatIndonesianMonthYear(DateTime date) {
    final month = _fullMonths[date.month - 1];
    return '$month ${date.year}';
  }

  @override
  State<GDateField> createState() => _GDateFieldState();
}

class _GDateFieldState extends State<GDateField> {
  final GlobalKey _triggerKey = GlobalKey();
  late final TextEditingController _displayController;
  OverlayEntry? _popoverEntry;

  bool get _isEnabled => widget.enabled && widget.onChanged != null;

  DateTime get _resolvedFirstDate =>
      _dateOnly(widget.firstDate ?? DateTime(1900));

  DateTime get _resolvedLastDate =>
      _dateOnly(widget.lastDate ?? DateTime(2100, 12, 31));

  String get _resolvedText {
    final current = widget.value;
    if (current == null) return '';
    return widget.dateFormatter?.call(current) ??
        GDateField.formatIndonesianDate(current);
  }

  @override
  void initState() {
    super.initState();
    _displayController = TextEditingController(text: _resolvedText);
  }

  @override
  void didUpdateWidget(covariant GDateField oldWidget) {
    super.didUpdateWidget(oldWidget);
    final nextText = _resolvedText;
    if (_displayController.text != nextText) {
      _displayController.text = nextText;
    }
  }

  @override
  void dispose() {
    _removePopover();
    _displayController.dispose();
    super.dispose();
  }

  static DateTime _dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  DateTime _clampDate(DateTime date, DateTime min, DateTime max) {
    if (date.isBefore(min)) return min;
    if (date.isAfter(max)) return max;
    return date;
  }

  void _removePopover() {
    _popoverEntry?.remove();
    _popoverEntry = null;
  }

  Future<void> _openPicker(FormFieldState<DateTime> field) async {
    if (!_isEnabled) return;

    if (widget.pickerBuilder != null) {
      final picked = await widget.pickerBuilder!(context, widget.value);
      if (!mounted || picked == null) return;
      widget.onChanged?.call(picked);
      field.didChange(picked);
      return;
    }

    final firstDate = _resolvedFirstDate;
    final lastDate = _resolvedLastDate;
    final candidate = _dateOnly(
      widget.value ?? widget.initialDate ?? DateTime.now(),
    );
    final initialDate = _clampDate(candidate, firstDate, lastDate);

    if (widget.presentation == GDatePickerPresentation.bottomSheet) {
      final picked = await showModalBottomSheet<DateTime>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        backgroundColor: Theme.of(context).colorScheme.surface,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(BentoTokens.cardRadius),
          ),
        ),
        builder: (sheetContext) {
          final bottomInset = MediaQuery.viewInsetsOf(sheetContext).bottom;
          return SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              BentoTokens.screenPadding,
              12,
              BentoTokens.screenPadding,
              BentoTokens.screenPadding + bottomInset,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Theme.of(sheetContext).colorScheme.outlineVariant,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                const SizedBox(height: 12),
                _GDateCalendarCard(
                  initialDate: initialDate,
                  firstDate: firstDate,
                  lastDate: lastDate,
                  selectableDayPredicate: widget.selectableDayPredicate,
                  todayText: widget.todayText,
                  confirmText: widget.confirmText,
                  cancelText: widget.cancelText,
                  showCardDecoration: false,
                  onCancel: () => Navigator.of(sheetContext).pop(),
                  onConfirm: (date) => Navigator.of(sheetContext).pop(date),
                ),
              ],
            ),
          );
        },
      );

      if (!mounted || picked == null) return;
      widget.onChanged?.call(picked);
      field.didChange(picked);
      return;
    }

    _showAnchoredPopover(
      field: field,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
    );
  }

  void _showAnchoredPopover({
    required FormFieldState<DateTime> field,
    required DateTime initialDate,
    required DateTime firstDate,
    required DateTime lastDate,
  }) {
    _removePopover();

    final overlay = Overlay.of(context, rootOverlay: true);
    final renderBox =
        _triggerKey.currentContext?.findRenderObject() as RenderBox?;
    final mediaQuery = MediaQuery.of(context);
    final screenSize = mediaQuery.size;
    final padding = mediaQuery.padding;

    final targetRect = renderBox != null
        ? renderBox.localToGlobal(Offset.zero) & renderBox.size
        : Rect.fromCenter(
            center: screenSize.center(Offset.zero),
            width: 300,
            height: 48,
          );

    const horizontalMargin = BentoTokens.screenPadding;
    final popoverWidth = math.min(
      340.0,
      screenSize.width - (horizontalMargin * 2),
    );
    const estimatedPopoverHeight = 384.0;
    const verticalGap = 8.0;

    final spaceBelow =
        screenSize.height - padding.bottom - targetRect.bottom - verticalGap;
    final spaceAbove = targetRect.top - padding.top - verticalGap;
    final openBelow =
        spaceBelow >= estimatedPopoverHeight || spaceBelow >= spaceAbove;

    final double left = targetRect.left.clamp(
      horizontalMargin,
      math.max(
        horizontalMargin,
        screenSize.width - popoverWidth - horizontalMargin,
      ),
    );

    final double? top = openBelow ? targetRect.bottom + verticalGap : null;
    final double? bottom = openBelow
        ? null
        : screenSize.height - targetRect.top + verticalGap;

    _popoverEntry = OverlayEntry(
      builder: (overlayContext) {
        return Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: _removePopover,
                child: const SizedBox.expand(),
              ),
            ),
            Positioned(
              left: left,
              top: top,
              bottom: bottom,
              width: popoverWidth,
              child: Material(
                color: Colors.transparent,
                child: _GDateCalendarCard(
                  initialDate: initialDate,
                  firstDate: firstDate,
                  lastDate: lastDate,
                  selectableDayPredicate: widget.selectableDayPredicate,
                  todayText: widget.todayText,
                  confirmText: widget.confirmText,
                  cancelText: widget.cancelText,
                  showCardDecoration: true,
                  onCancel: _removePopover,
                  onConfirm: (date) {
                    _removePopover();
                    if (!mounted) return;
                    widget.onChanged?.call(date);
                    field.didChange(date);
                  },
                ),
              ),
            ),
          ],
        );
      },
    );

    overlay.insert(_popoverEntry!);
  }

  void _handleClear(FormFieldState<DateTime> field) {
    if (!_isEnabled) return;
    _removePopover();
    widget.onChanged?.call(null);
    field.didChange(null);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final showClear = widget.isClearable && widget.value != null && _isEnabled;

    return FormField<DateTime>(
      initialValue: widget.value,
      validator: widget.validator != null
          ? (_) => widget.validator!(widget.value)
          : null,
      autovalidateMode: widget.autovalidateMode,
      builder: (field) {
        final Widget trigger;
        if (widget.triggerBuilder != null) {
          trigger = widget.triggerBuilder!(
            context,
            _resolvedText,
            _isEnabled ? () => _openPicker(field) : null,
            field.errorText,
          );
        } else {
          trigger = GTextField(
            label: widget.label,
            labelWidget: widget.labelWidget,
            labelStyle: widget.labelStyle,
            labelSpacing: widget.labelSpacing,
            hint: widget.hint,
            controller: _displayController,
            readOnly: true,
            enabled: _isEnabled,
            size: widget.size,
            prefixIcon: widget.prefixIcon,
            fillColor: widget.fillColor,
            borderColor: widget.borderColor,
            focusedBorderColor: widget.focusedBorderColor,
            borderRadius: widget.borderRadius,
            validator: (_) => field.errorText,
            onTap: _isEnabled ? () => _openPicker(field) : null,
            suffixIcon: Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (showClear)
                    IconButton(
                      onPressed: () => _handleClear(field),
                      constraints: const BoxConstraints(
                        minWidth: 32,
                        minHeight: 32,
                      ),
                      padding: EdgeInsets.zero,
                      tooltip: 'Hapus tanggal',
                      icon: Icon(
                        LucideIcons.x,
                        size: 16,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  Icon(
                    LucideIcons.calendar,
                    size: 18,
                    color: _isEnabled
                        ? colorScheme.onSurfaceVariant
                        : colorScheme.onSurfaceVariant.withValues(alpha: 0.45),
                  ),
                ],
              ),
            ),
          );
        }

        return KeyedSubtree(key: _triggerKey, child: trigger);
      },
    );
  }
}

class _GDateCalendarCard extends StatefulWidget {
  const _GDateCalendarCard({
    required this.initialDate,
    required this.firstDate,
    required this.lastDate,
    required this.todayText,
    required this.confirmText,
    required this.cancelText,
    required this.showCardDecoration,
    required this.onCancel,
    required this.onConfirm,
    this.selectableDayPredicate,
  });

  final DateTime initialDate;
  final DateTime firstDate;
  final DateTime lastDate;
  final SelectableDayPredicate? selectableDayPredicate;
  final String todayText;
  final String confirmText;
  final String cancelText;
  final bool showCardDecoration;
  final VoidCallback onCancel;
  final ValueChanged<DateTime> onConfirm;

  @override
  State<_GDateCalendarCard> createState() => _GDateCalendarCardState();
}

class _GDateCalendarCardState extends State<_GDateCalendarCard> {
  static const List<String> _weekdays = [
    'Sen',
    'Sel',
    'Rab',
    'Kam',
    'Jum',
    'Sab',
    'Min',
  ];

  late DateTime _selectedDate;
  late DateTime _displayedMonth;
  bool _isMonthPickerOpen = false;

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.initialDate;
    _displayedMonth = DateTime(
      widget.initialDate.year,
      widget.initialDate.month,
    );
  }

  DateTime get _today {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  bool _isDateSelectable(DateTime date) {
    if (date.isBefore(widget.firstDate) || date.isAfter(widget.lastDate)) {
      return false;
    }
    return widget.selectableDayPredicate?.call(date) ?? true;
  }

  bool get _canGoPrevMonth {
    final prevMonthEnd = DateTime(
      _displayedMonth.year,
      _displayedMonth.month,
      0,
    );
    return !prevMonthEnd.isBefore(widget.firstDate);
  }

  bool get _canGoNextMonth {
    final nextMonthStart = DateTime(
      _displayedMonth.year,
      _displayedMonth.month + 1,
      1,
    );
    return !nextMonthStart.isAfter(widget.lastDate);
  }

  void _goToPreviousMonth() {
    if (!_canGoPrevMonth) return;
    setState(() {
      _displayedMonth = DateTime(
        _displayedMonth.year,
        _displayedMonth.month - 1,
      );
    });
  }

  void _goToNextMonth() {
    if (!_canGoNextMonth) return;
    setState(() {
      _displayedMonth = DateTime(
        _displayedMonth.year,
        _displayedMonth.month + 1,
      );
    });
  }

  void _selectToday() {
    final today = _today;
    if (!_isDateSelectable(today)) return;
    setState(() {
      _selectedDate = today;
      _displayedMonth = DateTime(today.year, today.month);
      _isMonthPickerOpen = false;
    });
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  List<DateTime> _buildCalendarDays() {
    final firstOfMonth = DateTime(
      _displayedMonth.year,
      _displayedMonth.month,
      1,
    );
    final leadingDays = firstOfMonth.weekday - DateTime.monday;
    final gridStart = firstOfMonth.subtract(Duration(days: leadingDays));
    return List.generate(42, (index) => gridStart.add(Duration(days: index)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final canSelectToday = _isDateSelectable(_today);

    final content = Padding(
      padding: EdgeInsets.all(widget.showCardDecoration ? 16 : 0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildHeader(theme, colorScheme, canSelectToday),
          const SizedBox(height: 12),
          if (_isMonthPickerOpen)
            _buildMonthYearGrid(theme, colorScheme)
          else ...[
            _buildWeekdayRow(theme, colorScheme),
            const SizedBox(height: 6),
            _buildDaysGrid(theme, colorScheme),
          ],
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: GButton(
                  label: widget.cancelText,
                  variant: GButtonVariant.tonal,
                  size: GButtonSize.small,
                  onPressed: widget.onCancel,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: GButton(
                  label: widget.confirmText,
                  variant: GButtonVariant.primary,
                  size: GButtonSize.small,
                  onPressed: () => widget.onConfirm(_selectedDate),
                ),
              ),
            ],
          ),
        ],
      ),
    );

    if (!widget.showCardDecoration) return content;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: colorScheme.outlineVariant.withValues(alpha: 0.75),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: content,
    );
  }

  Widget _buildHeader(
    ThemeData theme,
    ColorScheme colorScheme,
    bool canSelectToday,
  ) {
    return Row(
      children: [
        InkWell(
          onTap: canSelectToday ? _selectToday : null,
          borderRadius: BorderRadius.circular(6),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            child: Text(
              widget.todayText,
              style: theme.textTheme.labelMedium?.copyWith(
                color: canSelectToday
                    ? colorScheme.primary
                    : colorScheme.onSurfaceVariant.withValues(alpha: 0.4),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        Expanded(
          child: Center(
            child: InkWell(
              onTap: () =>
                  setState(() => _isMonthPickerOpen = !_isMonthPickerOpen),
              borderRadius: BorderRadius.circular(6),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        GDateField.formatIndonesianMonthYear(_displayedMonth),
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        _isMonthPickerOpen
                            ? LucideIcons.chevronUp
                            : LucideIcons.chevronDown,
                        size: 14,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        _NavIconButton(
          icon: LucideIcons.chevronLeft,
          enabled: !_isMonthPickerOpen && _canGoPrevMonth,
          onTap: _goToPreviousMonth,
        ),
        const SizedBox(width: 2),
        _NavIconButton(
          icon: LucideIcons.chevronRight,
          enabled: !_isMonthPickerOpen && _canGoNextMonth,
          onTap: _goToNextMonth,
        ),
      ],
    );
  }

  Widget _buildWeekdayRow(ThemeData theme, ColorScheme colorScheme) {
    return Row(
      children: _weekdays.map((day) {
        return Expanded(
          child: Center(
            child: Text(
              day,
              style: theme.textTheme.labelSmall?.copyWith(
                color: colorScheme.onSurfaceVariant.withValues(alpha: 0.75),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildDaysGrid(ThemeData theme, ColorScheme colorScheme) {
    final days = _buildCalendarDays();
    final today = _today;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(6, (rowIndex) {
        final rowDays = days.sublist(rowIndex * 7, (rowIndex + 1) * 7);
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(
            children: rowDays.map((date) {
              final isCurrentMonth = date.month == _displayedMonth.month;
              final isSelected = _isSameDay(date, _selectedDate);
              final isToday = _isSameDay(date, today);
              final isSelectable = _isDateSelectable(date);

              Color textColor;
              if (isSelected) {
                textColor = colorScheme.onPrimary;
              } else if (!isSelectable) {
                textColor = colorScheme.onSurfaceVariant.withValues(
                  alpha: 0.25,
                );
              } else if (!isCurrentMonth) {
                textColor = colorScheme.onSurfaceVariant.withValues(
                  alpha: 0.42,
                );
              } else if (isToday) {
                textColor = colorScheme.primary;
              } else {
                textColor = colorScheme.onSurface;
              }

              return Expanded(
                child: SizedBox(
                  height: 38,
                  child: Center(
                    child: InkWell(
                      onTap: isSelectable
                          ? () {
                              setState(() {
                                _selectedDate = date;
                                if (!isCurrentMonth) {
                                  _displayedMonth = DateTime(
                                    date.year,
                                    date.month,
                                  );
                                }
                              });
                            }
                          : null,
                      customBorder: const CircleBorder(),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isSelected
                              ? colorScheme.primary
                              : isToday
                              ? colorScheme.primaryContainer.withValues(
                                  alpha: 0.35,
                                )
                              : Colors.transparent,
                          border: isToday && !isSelected
                              ? Border.all(
                                  color: colorScheme.primary.withValues(
                                    alpha: 0.6,
                                  ),
                                )
                              : null,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          '${date.day}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: textColor,
                            fontWeight: isSelected || isToday
                                ? FontWeight.w600
                                : FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        );
      }),
    );
  }

  Widget _buildMonthYearGrid(ThemeData theme, ColorScheme colorScheme) {
    final canPrevYear = _displayedMonth.year > widget.firstDate.year;
    final canNextYear = _displayedMonth.year < widget.lastDate.year;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _NavIconButton(
              icon: LucideIcons.chevronLeft,
              enabled: canPrevYear,
              onTap: () => setState(() {
                _displayedMonth = DateTime(
                  _displayedMonth.year - 1,
                  _displayedMonth.month,
                );
              }),
            ),
            const SizedBox(width: 12),
            Text(
              '${_displayedMonth.year}',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 12),
            _NavIconButton(
              icon: LucideIcons.chevronRight,
              enabled: canNextYear,
              onTap: () => setState(() {
                _displayedMonth = DateTime(
                  _displayedMonth.year + 1,
                  _displayedMonth.month,
                );
              }),
            ),
          ],
        ),
        const SizedBox(height: 10),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 3,
          mainAxisSpacing: 6,
          crossAxisSpacing: 6,
          childAspectRatio: 2.3,
          children: List.generate(12, (index) {
            final month = index + 1;
            final isSelected = month == _displayedMonth.month;
            final monthStart = DateTime(_displayedMonth.year, month, 1);
            final monthEnd = DateTime(_displayedMonth.year, month + 1, 0);
            final isAllowed =
                !monthEnd.isBefore(widget.firstDate) &&
                !monthStart.isAfter(widget.lastDate);

            return InkWell(
              onTap: isAllowed
                  ? () => setState(() {
                      _displayedMonth = DateTime(_displayedMonth.year, month);
                      _isMonthPickerOpen = false;
                    })
                  : null,
              borderRadius: BorderRadius.circular(8),
              child: Container(
                decoration: BoxDecoration(
                  color: isSelected
                      ? colorScheme.primary
                      : colorScheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(8),
                ),
                alignment: Alignment.center,
                child: Text(
                  GDateField._shortMonths[index],
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: !isAllowed
                        ? colorScheme.onSurfaceVariant.withValues(alpha: 0.3)
                        : isSelected
                        ? colorScheme.onPrimary
                        : colorScheme.onSurface,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}

class _NavIconButton extends StatelessWidget {
  const _NavIconButton({
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Icon(
          icon,
          size: 16,
          color: enabled
              ? colorScheme.onSurfaceVariant
              : colorScheme.onSurfaceVariant.withValues(alpha: 0.3),
        ),
      ),
    );
  }
}
