import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../l10n/chart_strings.dart';
import '../models/report.dart';
import '../themes/report_palette.dart';
import 'format.dart';
import 'presentation.dart';
import 'motion.dart';
import 'series_colors.dart';

/// Donut with a value list. At most 6 segments: the rest fold into "Other" in the donut,
/// while the list keeps every row. Hovering a segment or a list row moves the segment out,
/// dims the others and shows its value and share in the center. The donut sweeps in.
class DonutChart extends StatefulWidget {
  final DatasetPage page;
  final FieldInfo label;
  final FieldInfo value;
  final FieldInfo? share;
  /// Available card body height for a compact chart and scrollable legend.
  final double? availableHeight;

  /// Largest height of the value list (full view); the list scrolls inside it.
  final double? listMaxHeight;

  const DonutChart({
    super.key,
    required this.page,
    required this.label,
    required this.value,
    this.share,
    this.listMaxHeight,
    this.availableHeight,
  });

  /// Largest number of segments in the donut.
  static const int maxSegments = 6;

  @override
  State<DonutChart> createState() => _DonutChartState();
}

class _DonutChartState extends State<DonutChart> {
  String? _hover;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final presentation = ChartPresentationScope.of(context);
    final numberLanguage = numberLanguageFor(context);
    final rows = widget.page.rows;
    final label = widget.label, value = widget.value;
    final colors = SeriesColorScope.of(context);
    final keys = [for (final r in rows) '${r[label.name]}'];
    final totals = <String, double>{
      for (final r in rows)
        '${r[label.name]}': ?measureValue(r[value.name], value),
    };
    final total = totals.values.fold<double>(0, (a, b) => a + b);
    final segments = foldCategories(keys, totals, DonutChart.maxSegments - 1, domain: colors.domain(label.name));
    final kept = segments.where((k) => k != otherKey).toSet();
    double segValue(String k) => k == otherKey ? keys.where((x) => !kept.contains(x)).fold<double>(0, (s, x) => s + totals[x]!) : totals[k]!;
    Color colorOf(String k) => k == otherKey ? p.other : colors.color(p, label.name, k, keys.indexOf(k));
    String nameOf(String k) => k == otherKey ? context.tr('other') : valueText(rows[keys.indexOf(k)][label.name], label, language: numberLanguage);
    String rowValueText(Map<String, dynamic> row, FieldInfo measure, double sum, String lang) {
      final main = valueText(row[measure.name], measure, language: lang);
      // A percent-valued main measure already is the share; deriving a second
      // share from the same values repeats the identical percentage per row.
      final share = widget.share != null
          ? valueText(row[widget.share!.name], widget.share, language: lang)
          : measure.type == 'percent' || sum <= 0
              ? ''
              : '${numberText((measureValue(row[measure.name], measure) ?? 0) / sum * 100, 1, language: lang)}%';
      return share.isEmpty ? main : '$main  $share';
    }
    // A list row of a folded category highlights the Other segment.
    String segmentOf(String k) => kept.contains(k) ? k : otherKey;
    final hoverSeg = _hover == null ? null : segmentOf(_hover!);
    final center = hoverSeg == null
        ? (valueText(total, value, language: numberLanguage), value.type == 'percent' ? '' : value.unit ?? '', '')
        : (valueText(segValue(hoverSeg), value, language: numberLanguage), nameOf(hoverSeg), value.type != 'percent' && total > 0 ? '${numberText(segValue(hoverSeg) / total * 100, 1, language: numberLanguage)}%' : '');

    Widget donut(double size) {
      final scale = size / 200;
      return SizedBox(
      width: size,
      height: size,
      child: Stack(alignment: Alignment.center, children: [
        EntryAnimation(
          duration: const Duration(milliseconds: 700),
          builder: (context, t) => PieChart(
            duration: Duration.zero,
            PieChartData(
              sectionsSpace: 1.5,
              centerSpaceRadius: 58 * scale,
              startDegreeOffset: -90,
              pieTouchData: PieTouchData(
                touchCallback: (event, response) {
                  final i = event.isInterestedForInteractions ? response?.touchedSection?.touchedSectionIndex : null;
                  final k = i == null || i < 0 || i >= segments.length ? null : segments[i];
                  if (k != _hover) setState(() => _hover = k);
                },
              ),
              sections: [
                for (final k in segments)
                  PieChartSectionData(
                    value: segValue(k) * t,
                    color: colorOf(k).withValues(alpha: dimmed(hoverSeg != null, hoverSeg == k)),
                    radius: (hoverSeg == k ? 40 : 36) * scale,
                    showTitle: presentation.valueLabels,
                    title: '${numberText(segValue(k) / total * 100, 1, language: numberLanguage)}%',
                    titleStyle: TextStyle(color: p.textPrimary, fontSize: 11),
                  ),
                // The rest of the circle stays empty until the sweep ends.
                if (t < 1) PieChartSectionData(value: total * (1 - t), color: Colors.transparent, radius: 36 * scale, showTitle: false),
              ],
            ),
          ),
        ),
        IgnorePointer(
          child: SizedBox(
            width: 104 * scale,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(center.$1, key: const Key('donut_center_value'), textAlign: TextAlign.center, maxLines: 1,
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: p.textPrimary)),
              if (center.$2.isNotEmpty)
                Text(center.$2, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 10.5, color: p.textMuted)),
              if (center.$3.isNotEmpty) Text(center.$3, style: TextStyle(fontSize: 10.5, color: p.textMuted)),
            ]),
          ),
        ),
      ]),
      );
    }
    final maxRow = totals.values.fold<double>(0, (a, b) => a > b ? a : b);
    final longestValue = rows.fold<int>(
      0,
      (longest, row) => rowValueText(row, value, total, numberLanguage).length > longest
          ? rowValueText(row, value, total, numberLanguage).length
          : longest,
    );
    final valueColumnWidth = (longestValue * 7.2 + 8).clamp(48.0, 130.0).toDouble();
    return LayoutBuilder(builder: (context, c) {
      final beside = c.maxWidth >= 360;
      final size = c.maxWidth >= 640
          ? 200.0
          : widget.availableHeight == null
              ? 148.0
              : (widget.availableHeight! * (beside ? 0.65 : 0.42)).clamp(96.0, 160.0).toDouble();
      final labelStyle = DefaultTextStyle.of(context).style.merge(
        TextStyle(fontSize: 12.5, color: p.textPrimary),
      );
      final direction = Directionality.of(context);
      final scaler = MediaQuery.textScalerOf(context);
      final locale = Localizations.maybeLocaleOf(context);
      final requiredLabelWidth = rows.fold<double>(0, (widest, row) {
        final painter = TextPainter(
          text: TextSpan(text: valueText(row[label.name], label, language: numberLanguage), style: labelStyle),
          textDirection: direction,
          textScaler: scaler,
          locale: locale,
          maxLines: 1,
        )..layout();
        final width = painter.width;
        painter.dispose();
        return width > widest ? width : widest;
      });
      final listWidth = beside ? (c.maxWidth - size - 16).clamp(0.0, c.maxWidth).toDouble() : c.maxWidth;
      // In compact embeds the bar is redundant with the donut and can starve long
      // legend labels. Keep it only when the measured label width still fits.
      final flexWidth = listWidth - (26 + valueColumnWidth);
      final labelFlexWidth = flexWidth * 5 / 8;
      final barFlexWidth = flexWidth * 3 / 8;
      final showBars = labelFlexWidth >= requiredLabelWidth && barFlexWidth >= 28;
      final rowsList = Column(children: [
        for (var i = 0; i < rows.length; i++)
          MouseRegion(
            key: Key('donut_row_$i'),
            onEnter: (_) => setState(() => _hover = keys[i]),
            onExit: (_) => setState(() => _hover = null),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => setState(() => _hover = _hover == keys[i] ? null : keys[i]),
              child: Opacity(
                opacity: dimmed(hoverSeg != null, hoverSeg == segmentOf(keys[i])),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3.5),
                  child: Row(children: [
                    Container(width: 10, height: 10, decoration: BoxDecoration(color: colorOf(segmentOf(keys[i])), borderRadius: BorderRadius.circular(2))),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: showBars ? 5 : 1,
                      child: Text(valueText(rows[i][label.name], label, language: numberLanguage),
                          maxLines: 1, overflow: TextOverflow.ellipsis, style: labelStyle),
                    ),
                    if (showBars)
                      Expanded(
                        flex: 3,
                        child: LayoutBuilder(builder: (context, c) {
                          final v = totals[keys[i]]!;
                          return Align(
                            alignment: Alignment.centerLeft,
                            child: Container(
                              key: Key('donut_row_bar_$i'),
                              height: 8,
                              width: maxRow <= 0 ? 0 : c.maxWidth * (v / maxRow).clamp(0.0, 1.0),
                              decoration: BoxDecoration(color: colorOf(segmentOf(keys[i])), borderRadius: BorderRadius.circular(4)),
                            ),
                          );
                        }),
                      ),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: valueColumnWidth,
                      child: Text(
                        rowValueText(rows[i], value, total, numberLanguage),
                        textAlign: TextAlign.right,
                        style: TextStyle(fontSize: 12, fontFeatures: const [FontFeature.tabularFigures()], color: p.textPrimary),
                      ),
                    ),
                  ]),
                ),
              ),
            ),
          ),
      ]);
      final listHeight = widget.listMaxHeight ?? (widget.availableHeight == null
          ? null
          : beside ? widget.availableHeight! : (widget.availableHeight! - size - 16).clamp(0.0, widget.availableHeight!).toDouble());
      final list = listHeight == null
          ? rowsList
          : ConstrainedBox(
              key: const Key('donut_list_frame'),
              constraints: BoxConstraints(maxHeight: listHeight),
              child: SingleChildScrollView(child: rowsList),
            );
      if (!presentation.legend) return Center(child: donut(size));
      if (beside) {
        return Row(crossAxisAlignment: CrossAxisAlignment.center, children: [donut(size), const SizedBox(width: 16), Expanded(child: list)]);
      }
      return Column(children: [donut(size), const SizedBox(height: 16), list]);
    });
  }
}
