# UI Design Benchmark

Visual reference for the **Genosys UI Kit (`G*`)** components in `lib/shared/widgets/`.

![Form and Button Benchmark](./form_and_button_benchmark.jpg)

## Key Design Decisions

1. **External Top Label (No Floating Label)**
   - Form fields (`GTextField`, `GPasswordField`, `GDropdown`, etc.) place a static, medium-weight label **above** the input box (`6–8` dp gap), keeping box heights uniform for multi-column rows (e.g., 2-column Bento form layouts).
2. **Clean Surface Fill, `1` px Border & Nested Radius**
   - Default inputs use a clean `ColorScheme.surface` fill with a `1` px `outlineVariant` resting border, smoothly animating to `primary` on focus (`220` ms) and `error` on validation failure.
   - Input & button corner radius is **`8` dp** (crisp nested radius inside `20` dp `BentoCard` containers).
3. **Button Hierarchy (`GButton`)**
   - **Primary** (`FilledButton`): solid `brandPrimary` (`#145DFB`), muted/softened when disabled.
   - **Tonal** (`FilledButton.tonal`): soft primary tint for secondary/status actions.
   - **Outlined** (`OutlinedButton`): subtle `outlineVariant` border on surface background.
   - **Text / Soft Cancel** (`TextButton`): low-emphasis cancel or skip actions.
   - Sizes: `regular` (full-width form CTA, height `48–52` dp) and `compact` (inline card actions).
4. **Card & Surface Restraint**
   - Clean neutral surfaces with crisp `1` px `outlineVariant` borders or soft tonal tint for active/highlighted cards.
