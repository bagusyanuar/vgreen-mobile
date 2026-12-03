import 'dart:async';

import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:vgreen_mobile/shared/widgets/g_button.dart';
import 'package:vgreen_mobile/shared/widgets/g_text_field.dart';

/// Paginated result page returned by [GComboboxFetcher].
class GComboboxPage<T> {
  const GComboboxPage({required this.items, this.hasMore = false});

  final List<T> items;
  final bool hasMore;
}

/// Async data loader for [GCombobox] supporting search [query] and 1-based [page].
typedef GComboboxFetcher<T> = Future<GComboboxPage<T>> Function(
  String query,
  int page,
);

/// Semi-headless single-select combobox following the Genosys UI Kit benchmark.
///
/// Renders a trigger field matching [GTextField] (`1` px border, `8` dp radius,
/// external top label) and opens a mobile-friendly bottom sheet picker with
/// optional search, clear button, and either static [items] or paginated async
/// [onFetch] loading.
class GCombobox<T> extends StatefulWidget {
  const GCombobox({
    required this.value,
    required this.onChanged,
    required this.itemLabel,
    this.items,
    this.onFetch,
    this.label,
    this.labelWidget,
    this.labelStyle,
    this.labelSpacing = 6.0,
    this.hint = 'Pilih...',
    this.sheetTitle,
    this.searchHint = 'Cari...',
    this.searchable = true,
    this.isClearable = true,
    this.enabled = true,
    this.size = GTextFieldSize.medium,
    this.prefixIcon,
    this.itemBuilder,
    this.itemEquals,
    this.filterFn,
    this.validator,
    this.autovalidateMode,
    this.emptyText = 'Data tidak ditemukan',
    this.errorText = 'Gagal memuat data',
    this.debounceDuration = const Duration(milliseconds: 350),
    this.fillColor,
    this.borderColor,
    this.focusedBorderColor,
    this.borderRadius = 8.0,
    super.key,
  }) : assert(
         (items != null) != (onFetch != null),
         'Provide either items (static mode) or onFetch (async mode).',
       );

  final T? value;
  final ValueChanged<T?>? onChanged;
  final String Function(T item) itemLabel;
  final List<T>? items;
  final GComboboxFetcher<T>? onFetch;
  final String? label;
  final Widget? labelWidget;
  final TextStyle? labelStyle;
  final double labelSpacing;
  final String? hint;
  final String? sheetTitle;
  final String searchHint;
  final bool searchable;
  final bool isClearable;
  final bool enabled;
  final GTextFieldSize size;
  final Widget? prefixIcon;
  final Widget Function(BuildContext context, T item, bool isSelected)?
  itemBuilder;
  final bool Function(T a, T b)? itemEquals;
  final bool Function(T item, String query)? filterFn;
  final FormFieldValidator<T>? validator;
  final AutovalidateMode? autovalidateMode;
  final String emptyText;
  final String errorText;
  final Duration debounceDuration;
  final Color? fillColor;
  final Color? borderColor;
  final Color? focusedBorderColor;
  final double borderRadius;

  @override
  State<GCombobox<T>> createState() => _GComboboxState<T>();
}

class _GComboboxState<T> extends State<GCombobox<T>> {
  late final TextEditingController _displayController;

  bool get _isEnabled => widget.enabled && widget.onChanged != null;

  @override
  void initState() {
    super.initState();
    _displayController = TextEditingController(text: _resolvedText);
  }

  @override
  void didUpdateWidget(covariant GCombobox<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    final nextText = _resolvedText;
    if (_displayController.text != nextText) {
      _displayController.text = nextText;
    }
  }

  @override
  void dispose() {
    _displayController.dispose();
    super.dispose();
  }

  String get _resolvedText {
    final current = widget.value;
    return current == null ? '' : widget.itemLabel(current);
  }

  Future<void> _openPicker(FormFieldState<T> field) async {
    if (!_isEnabled) return;

    final selected = await showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return _GComboboxSheet<T>(
          title: widget.sheetTitle ?? widget.label ?? 'Pilih',
          selectedValue: widget.value,
          itemLabel: widget.itemLabel,
          items: widget.items,
          onFetch: widget.onFetch,
          searchable: widget.searchable,
          searchHint: widget.searchHint,
          itemBuilder: widget.itemBuilder,
          itemEquals: widget.itemEquals,
          filterFn: widget.filterFn,
          emptyText: widget.emptyText,
          errorText: widget.errorText,
          debounceDuration: widget.debounceDuration,
        );
      },
    );

    if (!mounted || selected == null) return;
    widget.onChanged?.call(selected);
    field.didChange(selected);
  }

  void _handleClear(FormFieldState<T> field) {
    if (!_isEnabled) return;
    widget.onChanged?.call(null);
    field.didChange(null);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final showClear = widget.isClearable && widget.value != null && _isEnabled;

    return FormField<T>(
      initialValue: widget.value,
      validator: widget.validator != null
          ? (_) => widget.validator!(widget.value)
          : null,
      autovalidateMode: widget.autovalidateMode,
      builder: (field) {
        return GTextField(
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
                    tooltip: 'Hapus pilihan',
                    icon: Icon(
                      LucideIcons.x,
                      size: 16,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                Icon(
                  LucideIcons.chevronDown,
                  size: 18,
                  color: _isEnabled
                      ? colorScheme.onSurfaceVariant
                      : colorScheme.onSurfaceVariant.withValues(alpha: 0.45),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _GComboboxSheet<T> extends StatefulWidget {
  const _GComboboxSheet({
    required this.title,
    required this.selectedValue,
    required this.itemLabel,
    required this.items,
    required this.onFetch,
    required this.searchable,
    required this.searchHint,
    required this.itemBuilder,
    required this.itemEquals,
    required this.filterFn,
    required this.emptyText,
    required this.errorText,
    required this.debounceDuration,
  });

  final String title;
  final T? selectedValue;
  final String Function(T item) itemLabel;
  final List<T>? items;
  final GComboboxFetcher<T>? onFetch;
  final bool searchable;
  final String searchHint;
  final Widget Function(BuildContext context, T item, bool isSelected)?
  itemBuilder;
  final bool Function(T a, T b)? itemEquals;
  final bool Function(T item, String query)? filterFn;
  final String emptyText;
  final String errorText;
  final Duration debounceDuration;

  @override
  State<_GComboboxSheet<T>> createState() => _GComboboxSheetState<T>();
}

class _GComboboxSheetState<T> extends State<_GComboboxSheet<T>> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();

  Timer? _debounceTimer;
  int _requestToken = 0;

  List<T> _visibleItems = const [];
  int _currentPage = 1;
  bool _hasMore = false;
  bool _isLoading = false;
  bool _isLoadingMore = false;
  String? _errorMessage;

  bool get _isAsync => widget.onFetch != null;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    if (_isAsync) {
      _fetchPage(page: 1, reset: true);
    } else {
      _applyStaticFilter('');
    }
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchController.dispose();
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  bool _isSelected(T item) {
    final selected = widget.selectedValue;
    if (selected == null) return false;
    return widget.itemEquals?.call(item, selected) ?? item == selected;
  }

  void _applyStaticFilter(String query) {
    final source = widget.items ?? const [];
    final normalized = query.trim().toLowerCase();

    if (normalized.isEmpty) {
      setState(() => _visibleItems = source);
      return;
    }

    final filtered = source
        .where((item) {
          if (widget.filterFn != null) {
            return widget.filterFn!(item, query.trim());
          }
          return widget.itemLabel(item).toLowerCase().contains(normalized);
        })
        .toList(growable: false);

    setState(() => _visibleItems = filtered);
  }

  void _onSearchChanged(String query) {
    setState(() {});
    if (!_isAsync) {
      _applyStaticFilter(query);
      return;
    }

    _debounceTimer?.cancel();
    _debounceTimer = Timer(widget.debounceDuration, () {
      _fetchPage(page: 1, reset: true);
    });
  }

  void _onScroll() {
    if (!_isAsync || !_hasMore || _isLoading || _isLoadingMore) return;
    if (!_scrollController.hasClients) return;

    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 120) {
      _fetchPage(page: _currentPage + 1, reset: false);
    }
  }

  Future<void> _fetchPage({required int page, required bool reset}) async {
    final fetcher = widget.onFetch;
    if (fetcher == null) return;

    final token = ++_requestToken;
    setState(() {
      _errorMessage = null;
      if (reset) {
        _isLoading = true;
      } else {
        _isLoadingMore = true;
      }
    });

    try {
      final result = await fetcher(_searchController.text.trim(), page);
      if (!mounted || token != _requestToken) return;

      setState(() {
        _currentPage = page;
        _hasMore = result.hasMore;
        _visibleItems = reset
            ? result.items
            : [..._visibleItems, ...result.items];
        _isLoading = false;
        _isLoadingMore = false;
      });
    } catch (_) {
      if (!mounted || token != _requestToken) return;
      setState(() {
        _errorMessage = widget.errorText;
        _isLoading = false;
        _isLoadingMore = false;
      });
    }
  }

  Widget _buildBody(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null && _visibleItems.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(LucideIcons.circleAlert, size: 32, color: colorScheme.error),
              const SizedBox(height: 8),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              GButton(
                label: 'Coba Lagi',
                variant: GButtonVariant.tonal,
                size: GButtonSize.small,
                isFullWidth: false,
                onPressed: () => _fetchPage(page: 1, reset: true),
              ),
            ],
          ),
        ),
      );
    }

    if (_visibleItems.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            widget.emptyText,
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      );
    }

    final itemCount = _visibleItems.length + (_isLoadingMore ? 1 : 0);

    return ListView.separated(
      controller: _scrollController,
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      itemCount: itemCount,
      separatorBuilder: (_, _) => const SizedBox(height: 4),
      itemBuilder: (context, index) {
        if (index >= _visibleItems.length) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Center(
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          );
        }

        final item = _visibleItems[index];
        final isSelected = _isSelected(item);

        return Material(
          color: isSelected
              ? colorScheme.primary.withValues(alpha: 0.08)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          child: InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: () => Navigator.of(context).pop(item),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              child:
                  widget.itemBuilder?.call(context, item, isSelected) ??
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          widget.itemLabel(item),
                          style: textTheme.bodyMedium?.copyWith(
                            fontWeight: isSelected
                                ? FontWeight.w600
                                : FontWeight.w400,
                            color: isSelected
                                ? colorScheme.primary
                                : colorScheme.onSurface,
                          ),
                        ),
                      ),
                      if (isSelected) ...[
                        const SizedBox(width: 8),
                        Icon(
                          LucideIcons.check,
                          size: 18,
                          color: colorScheme.primary,
                        ),
                      ],
                    ],
                  ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;
    final sheetHeight = MediaQuery.sizeOf(context).height * 0.72;

    return Padding(
      padding: EdgeInsets.only(bottom: keyboardInset),
      child: SizedBox(
        height: sheetHeight,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 10),
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: colorScheme.outlineVariant,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 12, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.title,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    tooltip: 'Tutup',
                    icon: const Icon(LucideIcons.x, size: 20),
                  ),
                ],
              ),
            ),
            if (widget.searchable)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: GTextField(
                  controller: _searchController,
                  size: GTextFieldSize.small,
                  hint: widget.searchHint,
                  prefixIcon: const Icon(LucideIcons.search, size: 16),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          onPressed: () {
                            _searchController.clear();
                            _onSearchChanged('');
                          },
                          constraints: const BoxConstraints(
                            minWidth: 32,
                            minHeight: 32,
                          ),
                          padding: EdgeInsets.zero,
                          icon: const Icon(LucideIcons.x, size: 16),
                        )
                      : null,
                  onChanged: _onSearchChanged,
                ),
              ),
            Expanded(child: _buildBody(context)),
          ],
        ),
      ),
    );
  }
}
