# VGreen Mobile — UI Design Benchmark

Unified visual reference for **vgreen_mobile** (EV Charging Station & Field Surveyor Monitoring across Indonesia), combining a **Map-First + Bento Gallery** layout with **Field-Ops Progress Stepper & QR Scanner** workflows.

![VGreen Mobile UI Benchmark](./vgreen_ui_benchmark.jpg)

## Core Screen Patterns

1. **Map Explorer & Monitoring (Left)**
   - Full-bleed Indonesia map canvas with station cluster pins (`Aktif`, `Survey`, `Konstruksi`).
   - Floating top action bar + horizontal status filter `GChip` pills (`Semua`, `Aktif`, `Survey`).
   - Draggable rounded bottom sheet (`20` dp top radius) listing nearby stations/surveys with thumbnail, status `GBadge`, and capacity/location summary.

2. **Station & Survey Detail (Center)**
   - Top `2x2` Bento photo collage (`08+` gallery badge) for field documentation.
   - Station title, verified badge, and street/coordinate subtitle.
   - Horizontal 4-step progress stepper (`Survey → Build → Test → Active`) using semantic EV accents (Emerald `#10B981`, Primary `#145DFB`).
   - 2-column tonal Bento metadata card (`Power`, `PIC`, `Schedule`, `Status`) and sticky bottom action bar (`Navigate` outlined + `Update Report` primary `#145DFB`).

3. **Field QR Scanner & Quick Inspection (Right)**
   - Fullscreen camera viewfinder with `#145DFB` scan corner brackets.
   - Floating Bento confirmation card (`Unit #SPKLU-042`, charger type/capacity) with primary `Start Inspection` CTA and tonal `Cancel` action.

## Component & Surface Conventions (`lib/shared/widgets/`)

- **External Top Labels**: Form inputs (`GTextField`, `GPasswordField`, `GCombobox`, `GDateField`) place labels above the box (`6–8` dp gap) to keep multi-column Bento form rows aligned.
- **Clean Surfaces & Nested Radii**: `ColorScheme.surface` / `surfaceContainerLow` fills with `1` px `outlineVariant` borders (`8–10` dp radius on inputs/chips inside `16–20` dp `BentoCard` containers).
- **Semantic EV Palette**: Primary `#145DFB`, Operational/Active Emerald `#10B981`, Survey/Construction Amber `#F59E0B`, Alert/Maintenance Coral `#EF4444`.
