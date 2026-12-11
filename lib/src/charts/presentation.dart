import 'package:flutter/material.dart';

import '../models/report.dart';
import '../themes/report_palette.dart';

/// Opt-in presentation of a validated template binding. These values never
/// change source rows, source types, sorting or numeric scale baselines.
@immutable
class ChartPresentation {
  final bool configured;
  final bool legend;
  final bool valueLabels;
  final String xTitle;
  final String yTitle;
  final String valueFormat;
  final int? decimals;
  final List<int?> series;

  const ChartPresentation({
    this.configured = false,
    this.legend = true,
    this.valueLabels = false,
    this.xTitle = '',
    this.yTitle = '',
    this.valueFormat = 'auto',
    this.decimals,
    this.series = const [],
  });

  factory ChartPresentation.fromOptions(Map<String, String> options) =>
      ChartPresentation(
        configured: options.keys.any(
          (key) =>
              key.startsWith('series_color_') ||
              const {
                'show_legend',
                'value_labels',
                'x_axis_title',
                'y_axis_title',
                'value_format',
                'value_decimals',
              }.contains(key),
        ),
        legend: options['show_legend'] != 'false',
        valueLabels: options['value_labels'] == 'true',
        xTitle: (options['x_axis_title'] ?? '').trim(),
        yTitle: (options['y_axis_title'] ?? '').trim(),
        valueFormat: options['value_format'] ?? 'auto',
        decimals: int.tryParse(options['value_decimals'] ?? '')?.clamp(0, 6),
        series: [
          for (var i = 1; i <= 8; i++)
            int.tryParse(options['series_color_$i'] ?? ''),
        ],
      );

  ReportPalette palette(ReportPalette base) {
    final explicit = series
        .whereType<int>()
        .where((index) => index >= 0 && index < ReportPalette.slots)
        .toSet();
    final assigned = <int>{};
    final colors = <Color>[];
    for (var i = 0; i < ReportPalette.slots; i++) {
      final chosen = i < series.length ? series[i] : null;
      final int index;
      if (chosen != null && chosen >= 0 && chosen < ReportPalette.slots) {
        index = chosen;
      } else if (!explicit.contains(i) && !assigned.contains(i)) {
        index = i;
      } else {
        index = List.generate(ReportPalette.slots, (slot) => slot).firstWhere(
          (slot) => !explicit.contains(slot) && !assigned.contains(slot),
          orElse: () => i,
        );
      }
      assigned.add(index);
      colors.add(base.seriesAt(index));
    }
    return base.copyWith(series: colors);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ChartPresentation &&
          configured == other.configured &&
          legend == other.legend &&
          valueLabels == other.valueLabels &&
          xTitle == other.xTitle &&
          yTitle == other.yTitle &&
          valueFormat == other.valueFormat &&
          decimals == other.decimals &&
          series.length == other.series.length &&
          Iterable.generate(
            series.length,
          ).every((i) => series[i] == other.series[i]);

  @override
  int get hashCode => Object.hash(
    configured,
    legend,
    valueLabels,
    xTitle,
    yTitle,
    valueFormat,
    decimals,
    Object.hashAll(series),
  );

  /// A renderer-only descriptor copy, preserving role/type/unit and raw data.
  DatasetDescriptor descriptor(DatasetDescriptor source) => DatasetDescriptor(
    datasetId: source.datasetId,
    title: source.title,
    description: source.description,
    equation: source.equation,
    filters: source.filters,
    dataTier: source.dataTier,
    canView: source.canView,
    visibility: source.visibility,
    meta: source.meta,
    fields: [
      for (final field in source.fields)
        if (!field.isDimension && field.isNumeric)
          FieldInfo(
            name: field.name,
            label: field.label,
            type: field.type,
            role: field.role,
            unit: field.unit,
            decimals: decimals ?? field.decimals,
            denominatorField: field.denominatorField,
            denominatorText: field.denominatorText,
            missingMeans: field.missingMeans,
            presentationFormat: valueFormat == 'auto' && decimals != null
                ? (field.type == 'percent' ? 'percent' : 'decimal')
                : valueFormat,
          )
        else
          field,
    ],
  );
}

class ChartPresentationScope extends InheritedWidget {
  final ChartPresentation value;
  const ChartPresentationScope({
    super.key,
    required this.value,
    required super.child,
  });
  static ChartPresentation of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<ChartPresentationScope>()
          ?.value ??
      const ChartPresentation();
  @override
  bool updateShouldNotify(ChartPresentationScope oldWidget) =>
      oldWidget.value != value;
}
