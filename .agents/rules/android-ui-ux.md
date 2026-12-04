# Android UI, Responsiveness & UX

- **Overflow Prevention**: Use `SafeArea`, `Expanded` / `Flexible`, and scrollable widgets (`ListView`, `SingleChildScrollView`) so layouts remain safe across Android screen sizes and when the soft keyboard opens.
- **Theming**: Use `Theme.of(context)`, `ColorScheme`, and `TextTheme` (Material 3) with the brand seed/primary color `#145DFB` (`Color(0xFF145DFB)`) instead of hardcoding colors or text styles repeatedly.
- **Async UI States**: Every async flow must explicitly handle **loading**, **empty**, and **error** states.
- **Mobile Ergonomics**: Ensure a minimum touch target size of `48x48` dp, configure `TextInputAction` on forms, and handle Android back navigation properly.

## Bento Grid Design System
- **Consistent Tokens**: Centralize Bento grid spacing/gaps, card border radii, and internal padding in `lib/core/theme/` (`BentoTokens`: `cardRadius = 20.0`, `gridGap = 12.0`, `cardPadding = 16.0`) instead of using magic numbers per screen.
- **Clean White Canvas & Surface Layering**: Use `ColorScheme.surface` (clean white in Light mode) as the page background, and default `BentoCard` to `BentoCardVariant.tonal` (`surfaceContainerLow` with subtle `outlineVariant` border) so Bento tiles stay crisp without heavy drop shadows.
- **Shape & Radius Hierarchy**:
  - **Cards & Sheets (`BentoCard`)**: `20` dp (`BentoTokens.cardRadius`).
  - **Form Inputs & Buttons (`GTextField`, `GPasswordField`, `GCombobox`, `GDateField`, `GButton`)**: Scaled soft-rounded radius (`8` dp `small`, `10` dp `medium`, `12` dp `large`) so every size avoids drifting into a pill. Use `outlined` (`surface` fill + `1` px `outlineVariant` border) when nested inside a tonal `BentoCard`, or `tonal` (`surfaceContainerLow` fill) when placed directly on `surface`.
  - **Micro-Elements & Map Overlays (`GChip`, `GBadge`, floating search bar)**: `999` dp pill.
- **Semantic EV Palette**: Primary `#145DFB`, Operational/Active Emerald `#10B981`, Survey/Construction Amber `#F59E0B`, Alert/Maintenance Coral `#EF4444`.
- **Reusable Card Primitive**: Build Bento tiles on a shared `BentoCard` widget in `lib/shared/widgets/` using `Material` + `InkWell(borderRadius: ...)` so Android ripple effects clip cleanly to rounded corners.
- **Tile Text Safety**: Always guard compact tiles (e.g., 1x1) with `maxLines` and `TextOverflow.ellipsis` (or responsive wrapping) to prevent overflow on small Android screens or large system font scales.

## Semi-Headless Reusable Components (`lib/shared/widgets/`)
- **Control Density & Height Parity**: Keep `GTextField` and `GButton` aligned across `small` (`40` dp), `medium` (`48` dp), and `large` (`56` dp) presets so inputs and buttons pair cleanly on the same row. Use balanced optical icon spacing (`14` dp outer padding, `10` dp icon-to-text gap for `medium`).
- **External Top Labels**: Form inputs (`GTextField`, `GPasswordField`, `GCombobox`, `GDateField`) place labels above the box (`6–8` dp gap) so multi-column Bento form rows stay aligned.
- **Icons**: Prefer `lucide_icons_flutter` (`LucideIcons.*`, e.g., `18` dp) for crisp, consistent UI icons across forms, buttons, and Bento cards.
- **Genosys UI Kit (`G` Prefix)**: Name general-purpose shared UI components with the `G` prefix (`GTextField`, `GPasswordField`, `GButton`, `GChip`, etc.) in `lib/shared/widgets/` (`g_<name>.dart`), and prefer them over ad-hoc styled `TextFormField` or `FilledButton` instances in feature pages/sections.
- **Slot-Based Composition**: Prefer `Widget` slots (`child`, `header`, `footer`, `leading`, `trailing`) over rigid primitive-only parameters (`String`, `IconData`) so pages can customize or enhance layouts freely.
- **Sensible Defaults + Optional Overrides**: Provide Material 3 / token-based defaults (`backgroundColor`, `padding`, `borderRadius`, `border`), while exposing optional parameters to override styling or behavior at the page level.
- **Built-in Interaction & Accessibility**: Encapsulate shared interaction details (clipped `InkWell` ripples, `48x48` dp touch targets, disabled states) inside the shared primitive.
- **Zero Feature Coupling**: Shared components must remain pure UI — never import `features/` or Riverpod providers inside `lib/shared/widgets/`.
