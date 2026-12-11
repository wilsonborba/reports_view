## [Unreleased]

## [0.3.3] - 2026-12-11

- Render declared template presentation settings for legend, axis captions, theme series colors, persistent value labels and locale-aware value formatting.
- Validate configured option names, scalar types and allowed values before rendering; retain legacy template defaults and immutable source data.
- Keep configured legends and combination charts bounded at narrow widths, and restore hidden line series when the legend is turned off.

## [0.3.0] - 2026-12-04

### 🚀 Features

- *(catalog)* Add flow, process, and structure diagram templates (items 74 to 89) (#60)
- *(catalog)* Add sets templates (items 90 to 92: venn, euler, upset) (#61)
- *(geo)* Add geographic catalog visuals bubble_map, choropleth, geo_heatmap, flow_map, hex_tile_map (#62)
- *(catalog)* Add indicators and tables visuals kpi_sparkline, heat_table, status_scorecard, word_cloud (#63)
- *(catalog)* Add science, AI, and assessment catalog visuals (items 105 to 114) (#64)

### 🐛 Bug Fixes

- Keep compact donut labels readable without repeating percentage values.

- *(templates)* Honor bound category dimensions and preserve explicit chart frame state
- *(charts)* Bind chart axes, units, and semantic ranges to selected template fields (#65)
- *(diagrams,sets)* Apply ReportPalette fontFamily + Thai fallback and realistic diagram fixtures (#60)
- *(sets)* Non-overlapping Venn/Euler outer labels, Euler disjointness, UpSet intersections (#61)
- *(catalog)* Compute science curves, fix KPI regression, add Natural Earth maps
- *(charts)* Equirectangular map projection, region names, and exact science assertions (#62, #64)
- *(charts)* Ensure C12 map label contrast, single-class ROC unavailability, and C8 missing-data omission (#62, #64)
- *(table)* Align header columns with scaled rows
- Wrap chart headers when localized content needs room
- *(charts)* Integrate responsive report headers
- *(charts)* Fit category labels to available slots
- *(charts)* Apply label thinning once
- *(charts)* Integrate available category label widths (#3)
- Format embedded chart numbers by host locale
- *(charts)* Propagate host locale through catalog labels and repaint
- *(charts)* Integrate reviewed host locale formatting and repaint (#4)
- Bundle font license copies in package archive
- *(reports_view)* Preserve configured visual bindings
- *(reports_view)* Preserve host chart body contracts

### 📚 Documentation

- *(changelog)* Record table column alignment fix
- *(changelog)* Record responsive chart header correction
- *(changelog)* Record category label correction
- *(changelog)* Record reviewed embedded locale fixes
- *(changelog)* Record reviewed package release preparation
- *(reports_view)* Record mapped frame metadata

### 🎨 Styling

- *(charts)* Format touched chart files
- *(charts)* Brace guarded returns

### 🧪 Testing

- Settle donut entry animations before locale golden captures.

- Refresh table geometry goldens
- *(goldens)* Update category label layouts

### ⚙️ Miscellaneous Tasks

- *(release)* Prepare reports_view 0.3.0 metadata
- *(package)* Prepare reviewed 0.3 metadata and font notices (#65)
## [0.2.0] - 2026-11-20

### 🚀 Features

- *(charts)* Add ChartFrame with source, period, update, tier and states (#46)
- *(a11y)* Add Semantics summary, built-in table toggle and keyboard legend (#49)
- *(templates)* Validate template slot mappings before rendering (#53)
- *(catalog)* Add comparison templates (catalog items 1 to 23) (#55)
- *(catalog)* Add change over time templates (catalog items 24 to 43) (#56)
- *(catalog)* Add part of a whole templates (catalog items 44 to 54) (#57)
- *(catalog)* Add distribution templates (catalog items 55 to 64) (#58)
- *(catalog)* Add relation and correlation templates (catalog items 65 to 73) (#59)

### 🐛 Bug Fixes

- *(charts)* Apply null, zero, negative and missing_means rules (#47)
- *(charts)* Add nice ticks, long-label horizontal fallback, contrast and EN/pt-BR/TH matrix (#50)
- *(catalog)* Add golden tests in EN/pt-BR/TH, size-limit checks, and true horizon/streamgraph/hierarchy layouts (#55, #56, #57)
- *(distribution)* Compute theoretical normal quantiles in qqPlot (#58)
- *(goldens)* Load Ubuntu Sans and IBM Plex Sans Thai fonts and regenerate 192 goldens (#55, #56, #57, #58)
- *(reports_view#68)* Localize ChartFrame labels via context.tr and remove em dash
- *(reports_view#68)* Apply Localizations.override in golden tests so pt-BR and TH ChartFrame labels render
- Real data renderers for relation charts, data sensitivity tests, and .pubignore (#59)
- *(ternary)* Avoid repeating corner label with two measures and prep v0.2.0

### ⚙️ Miscellaneous Tasks

- *(release)* Prepare reports_view 0.2.0
## [0.1.0] - 2026-11-19

### ⚙️ Miscellaneous Tasks

- *(release)* Prepare v0.1.0
