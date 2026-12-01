# Android UI, Responsiveness & UX

- **Overflow Prevention**: Use `SafeArea`, `Expanded` / `Flexible`, and scrollable widgets (`ListView`, `SingleChildScrollView`) so layouts remain safe across Android screen sizes and when the soft keyboard opens.
- **Theming**: Use `Theme.of(context)`, `ColorScheme`, and `TextTheme` (Material 3) with the brand seed/primary color `#145DFB` (`Color(0xFF145DFB)`) instead of hardcoding colors or text styles repeatedly.
- **Async UI States**: Every async flow must explicitly handle **loading**, **empty**, and **error** states.
- **Mobile Ergonomics**: Ensure a minimum touch target size of `48x48` dp, configure `TextInputAction` on forms, and handle Android back navigation properly.

## Bento Grid Design System
- **Consistent Tokens**: Centralize Bento grid spacing/gaps, card border radii, and internal padding in `lib/core/theme/` instead of using magic numbers per screen.
- **Material 3 Surfaces**: Style Bento tiles using `ColorScheme` surface roles (`surfaceContainerLow`, `surfaceContainer`, `outlineVariant`) so Light and Dark modes stay cohesive.
- **Reusable Card Primitive**: Build Bento tiles on a shared `BentoCard` widget in `lib/shared/widgets/` using `Material` + `InkWell(borderRadius: ...)` so Android ripple effects clip cleanly to rounded corners.
- **Tile Text Safety**: Always guard compact tiles (e.g., 1x1) with `maxLines` and `TextOverflow.ellipsis` (or responsive wrapping) to prevent overflow on small Android screens or large system font scales.

## Semi-Headless Reusable Components (`lib/shared/widgets/`)
- **Slot-Based Composition**: Prefer `Widget` slots (`child`, `header`, `footer`, `leading`, `trailing`) over rigid primitive-only parameters (`String`, `IconData`) so pages can customize or enhance layouts freely.
- **Sensible Defaults + Optional Overrides**: Provide Material 3 / token-based defaults (`backgroundColor`, `padding`, `borderRadius`, `border`), while exposing optional parameters to override styling or behavior at the page level.
- **Built-in Interaction & Accessibility**: Encapsulate shared interaction details (clipped `InkWell` ripples, `48x48` dp touch targets, disabled states) inside the shared primitive.
- **Zero Feature Coupling**: Shared components must remain pure UI — never import `features/` or Riverpod providers inside `lib/shared/widgets/`.
