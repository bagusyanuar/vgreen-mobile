# Visual Craft & Anti-AI-Slop Standards

Guidelines to keep `vgreen_mobile` UI distinct, purposeful, and free from generic "AI template" layouts.

## 1. Anti-Slop Principles (What to Avoid)
- **No Repetitive Template Slides/Cards**: Never repeat the exact same visual skeleton across multiple carousel slides, onboarding screens, or dashboard sections (e.g., "pastel rounded box + 1 centered Material icon + 1 bottom pill"). Each slide or section must have a distinct composition tailored to its message.
- **No Plain Single-Card Form Screens**: Authentication and form screens must include intentional visual hierarchy (editorial hero/brand context, tonal surface layering, and structured spacing), not just a lone white card floating on an empty background.
- **No Default Unstyled Outlined Boxes**: Avoid generic `OutlineInputBorder` + `CircularProgressIndicator` defaults when a tonal filled input or domain-themed indicator fits better.

## 2. Composition & Bento Variety
- **Asymmetric Bento Mosaics**: Mix `2x1` hero tiles, `1x1` compact metric tiles, and `1x2` status/timeline cards instead of uniform stacked rectangles.
- **Visual Storytelling via `CustomPainter`**: Use lightweight `CustomPainter` backgrounds (map coordinate grids, subtle topographic lines, EV power curves, pulse rings) instead of relying solely on bare `Icons.*` widgets.
- **Surface Depth**: Layer Material 3 surface roles (`surface`, `surfaceContainerLowest`, `surfaceContainerLow`, `surfaceContainer`, `surfaceContainerHighest`) so cards and inner badges have crisp contrast in both Light and Dark modes.

## 3. EV Field-Survey Domain Palette & Typography
- **Semantic EV Accents** (paired with primary `#145DFB`):
  - Active / Ready / Operational: Emerald (`Color(0xFF10B981)` / `Color(0xFF059669)`)
  - Construction / Pending Survey: Amber (`Color(0xFFF59E0B)` / `Color(0xFFD97706)`)
  - Alert / Maintenance Needed: Coral Red (`Color(0xFFEF4444)`)
- **Typography Contrast**:
  - Use `Plus Jakarta Sans` (`display*`, `headline*`, `title*`) with tight letter-spacing (`-0.5` to `-0.3`) and bold weights for titles and key metrics (`120 kW`, `98%`).
  - Use `IBM Plex Sans` (`body*`, `label*`) for readable field labels, coordinates, and descriptions.
- **Modern Tonal Inputs**: Prefer `filled: true` (`surfaceContainerHighest` at subtle alpha), generous corner radius (`14`–`16`), and clean borderless rest state with a crisp `primary` focus ring.
