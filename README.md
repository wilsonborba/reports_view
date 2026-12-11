# reports_view

Pure Flutter rendering package for analytical charts, diagrams, KPI tiles, and data tables.

The host application supplies the data (`DatasetPage`), theme tokens (`ReportPalette`), and optional open-in-Reports destination builder (`ReportsLinkBuilder`). The package contains no HTTP client, authentication, or application-specific hosts.

## Template-only rendering

Consumer apps (such as Certifications stats and Cortex telemetry) can render backend aggregates directly against a published `VisualTemplate` without creating any Reports dataset, report, or catalog row:

`VisualChooser.build(page, slot)` returns chart body content for host-owned card layouts. When `page.visual` is present, the host must also load `page.visualTemplate` for the exact bound template ID and version. Missing or invalid binding metadata renders a localized error body; it never falls back to automatic visual selection. `VisualChooser.buildTemplate(...)` is the standalone option and returns one `ChartFrame` around the configured body.

```dart
VisualChooser.buildTemplate(
  page: aggregatePage,
  template: publishedTemplate,
  binding: binding,
)
```

`VisualChooser.buildTemplate` runs `TemplateValidator.validate` before drawing:
- Verifies template ID and version match the binding.
- Rejects unknown slot names.
- Enforces `minCount` (when `isRequired`), `maxCount`, field existence, and `acceptedTypes` per slot.
- Renders `ChartFrameState.error` with the validation message when any check fails.

### Template presentation options

A published template can opt into presentation settings by declaring the corresponding options. Bindings retain their exact template ID/version; undeclared options and invalid enum or scalar values fail validation before rendering. Existing templates without these options retain their rendering defaults.

| Option | Meaning |
| --- | --- |
| `show_legend` | Show the series/category legend. Hiding a line legend restores all series so no series remains hidden without a control. |
| `x_axis_title`, `y_axis_title` | Override visible axis captions for Cartesian charts. |
| `value_labels` | Show bounded persistent labels; dense charts thin labels while retaining the underlying data. Circular charts show shares. |
| `value_format` | `auto`, `decimal`, `percent` (25 → 25%), `percent_fraction` (0.25 → 25%), or `compact`. |
| `value_decimals` | `auto` or 0–6 decimal places. |
| `series_color_1` … `series_color_8` | `auto` or a zero-based host theme series slot. Category colors apply to pie/donut; stacked charts use their series order. |

These settings project a renderer-only descriptor and host palette. Source rows, field types, units, permissions, sort order and numeric geometry are unchanged. Legends retain text labels; colors are never the sole identification. Responsive legends remain within the chart frame, and configured axis labels use the host number locale. The package still performs no network or storage operations.

### Limits
- Card preview limits: `hbar` 10 rows, `table` 8 rows, `map` 8 list items; full view table page size is 50 rows.
- Geographic boundaries (`lib/src/geo/natural_earth_boundaries.dart`, 169,864 bytes / ~165.9 KiB) bundle simplified Natural Earth 1:110m admin-0 (174 countries) and 1:10m admin-1 (77 Thailand provinces, 27 Brazil states) polygons joined by ISO 3166-1/3166-2 codes. Source: Natural Earth (Public Domain).
- Published template versions are immutable (`409 Conflict` on overwrite).
