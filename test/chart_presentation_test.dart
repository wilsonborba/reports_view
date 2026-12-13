import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reports_view/reports_view.dart';

const palette = ReportPalette(
  canvas: Colors.white,
  surface: Color(0xfff4f4f4),
  surfaceAlt: Color(0xffeeeeee),
  border: Color(0xffcccccc),
  textPrimary: Color(0xff161616),
  textMuted: Color(0xff525252),
  accent: Color(0xff0f62fe),
  onAccent: Colors.white,
  positive: Colors.green,
  warning: Colors.amber,
  negative: Colors.red,
  info: Colors.blue,
  caution: Colors.orange,
  series: [
    Color(0xff0f62fe),
    Color(0xff8a3ffc),
    Color(0xff007d79),
    Color(0xffee5396),
  ],
);

VisualTemplate template(String visual, int version) => VisualTemplate(
  templateId: 'annotations-test-$visual',
  version: version,
  kind: 'chart',
  visual: visual,
  title: 'Synthetic',
  slots: [
    const TemplateSlot(
      slotName: 'category',
      role: 'dimension',
      acceptedTypes: ['string'],
    ),
    if (visual == 'stacked_bar')
      const TemplateSlot(
        slotName: 'series',
        role: 'dimension',
        acceptedTypes: ['string'],
      ),
    const TemplateSlot(
      slotName: 'value',
      role: 'measure',
      acceptedTypes: ['float'],
    ),
    if ([
      'line',
      'grouped_bar',
      'combo',
      'scatter',
      'stacked_area',
    ].contains(visual))
      const TemplateSlot(
        slotName: 'second',
        role: 'measure',
        acceptedTypes: ['float'],
      ),
  ],
  options: version == 1
      ? []
      : [
          const TemplateOption(optionName: 'x_axis_title', valueType: 'text'),
          const TemplateOption(optionName: 'y_axis_title', valueType: 'text'),
          const TemplateOption(optionName: 'show_legend', valueType: 'bool'),
          const TemplateOption(optionName: 'value_labels', valueType: 'bool'),
          const TemplateOption(
            optionName: 'value_decimals',
            valueType: 'enum',
            allowedValues: ['auto', '0', '1', '2'],
          ),
          const TemplateOption(
            optionName: 'value_format',
            valueType: 'enum',
            allowedValues: [
              'auto',
              'decimal',
              'percent',
              'percent_fraction',
              'compact',
            ],
          ),
          const TemplateOption(
            optionName: 'series_color_1',
            valueType: 'enum',
            allowedValues: ['auto', '0', '1', '2', '3'],
          ),
        ],
);

final descriptor = DatasetDescriptor(
  datasetId: 'synthetic',
  title: 'Synthetic',
  description: '',
  equation: null,
  filters: const [],
  fields: const [
    FieldInfo(
      name: 'category',
      label: 'Category',
      type: 'string',
      role: 'dimension',
    ),
    FieldInfo(
      name: 'series',
      label: 'Series',
      type: 'string',
      role: 'dimension',
    ),
    FieldInfo(
      name: 'first',
      label: 'First measure',
      type: 'float',
      role: 'measure',
    ),
    FieldInfo(
      name: 'second',
      label: 'Second measure',
      type: 'float',
      role: 'measure',
    ),
  ],
);
final rows = <Map<String, dynamic>>[
  {'category': 'Gamma', 'series': 'A', 'first': .25, 'second': .4},
  {'category': 'Alpha', 'series': 'B', 'first': .5, 'second': .6},
  {'category': 'Beta', 'series': 'A', 'first': .75, 'second': .8},
];
DatasetPage page(
  String visual, {
  Map<String, String> options = const {},
  int version = 2,
}) => DatasetPage(
  descriptor: descriptor,
  rows: rows,
  offset: 0,
  limit: 3,
  totalRows: 3,
  visualTemplate: template(visual, version),
  visual: CardVisualBinding(
    template: 'annotations-test-$visual',
    version: version,
    mapping: {
      'category': ['category'],
      'value': ['first'],
      if (visual == 'stacked_bar') 'series': ['series'],
      if ([
        'line',
        'grouped_bar',
        'combo',
        'scatter',
        'stacked_area',
      ].contains(visual))
        'second': ['second'],
    },
    options: options,
  ),
);

Future<void> show(
  WidgetTester tester,
  DatasetPage data, {
  double width = 640,
  double height = 360,
}) async {
  tester.view.physicalSize = Size(width, 700);
  tester.view.devicePixelRatio = 1;
  await tester.pumpWidget(
    MaterialApp(
      theme: palette.toTheme(Brightness.light),
      home: Scaffold(
        body: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: SizedBox(
            width: width,
            height: height,
            child: VisualChooser.build(
              data,
              const Slot('synthetic'),
              height: height,
              frame: width,
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  test(
    'format and color options are projection only; source types and units stay intact',
    () {
      final before = rows.map((row) => Map<String, dynamic>.from(row)).toList();
      final settings = ChartPresentation.fromOptions({
        'value_format': 'percent_fraction',
        'value_decimals': '2',
        'series_color_1': '1',
      });
      final projected = settings.descriptor(descriptor);
      expect(valueText(.25, projected.field('first')), '25.00%');
      expect(projected.field('first')!.type, 'float');
      expect(descriptor.field('first')!.presentationFormat, 'auto');
      expect(rows, before);
      expect(settings.palette(palette).seriesAt(0), palette.seriesAt(1));
      expect(settings.palette(palette).seriesAt(1), palette.seriesAt(0));
      final points = ChartPresentation.fromOptions({
        'value_format': 'percent',
      }).descriptor(descriptor);
      expect(valueText(25, points.field('first')), '25.0%');
    },
  );
  test('undeclared and invalid options fail before painting', () {
    final t = template('line', 2);
    for (final options in [
      {'unknown': 'true'},
      {'show_legend': 'yes'},
      {'value_decimals': '99'},
    ]) {
      final binding = CardVisualBinding(
        template: t.templateId,
        version: 2,
        mapping: {
          'category': ['category'],
          'value': ['first'],
          'second': ['second'],
        },
        options: options,
      );
      expect(
        TemplateValidator.validate(t, binding, descriptor).isValid,
        isFalse,
      );
    }
  });
  testWidgets(
    'axis titles, color, persistent values and legend visibility affect the actual chart',
    (tester) async {
      addTearDown(tester.view.reset);
      await show(
        tester,
        page(
          'line',
          options: {
            'x_axis_title': 'Observation day',
            'y_axis_title': 'Yield',
            'value_format': 'percent_fraction',
            'value_decimals': '1',
            'series_color_1': '1',
            'value_labels': 'true',
            'show_legend': 'false',
          },
        ),
      );
      expect(find.text('Observation day'), findsOneWidget);
      expect(find.text('Yield'), findsOneWidget);
      final chart = tester.widget<LineChart>(find.byType(LineChart).first);
      expect(chart.data.lineBarsData.first.color, palette.seriesAt(1));
      expect(chart.data.showingTooltipIndicators, isNotEmpty);
      expect(find.byKey(const Key('legend_first')), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'hiding a configured legend restores all series without changing source rows',
    (tester) async {
      addTearDown(tester.view.reset);
      await show(tester, page('line', options: {'show_legend': 'true'}));
      await tester.tap(find.byKey(const Key('legend_first')));
      await tester.pump();
      expect(
        tester
            .widget<LineChart>(find.byType(LineChart).first)
            .data
            .lineBarsData
            .first
            .show,
        isFalse,
      );
      await show(tester, page('line', options: {'show_legend': 'false'}));
      expect(
        tester
            .widget<LineChart>(find.byType(LineChart).first)
            .data
            .lineBarsData
            .every((bar) => bar.show),
        isTrue,
      );
      expect(rows.first['first'], .25);
      expect(tester.takeException(), isNull);
    },
  );
  for (final visual in [
    'bar',
    'hbar',
    'grouped_bar',
    'stacked_bar',
    'line',
    'area',
    'stacked_area',
    'pie',
    'donut',
    'scatter',
    'histogram',
    'combo',
  ]) {
    testWidgets('$visual configured settings stay bounded at320dp', (
      tester,
    ) async {
      addTearDown(tester.view.reset);
      final circular = ['pie', 'donut'].contains(visual);
      await show(
        tester,
        page(
          visual,
          options: {
            if (!circular) 'x_axis_title': 'Day',
            if (!circular) 'y_axis_title': 'Value',
            'show_legend': 'true',
            'value_labels': 'true',
            'value_format': 'decimal',
            'value_decimals': '2',
            'series_color_1': '2',
          },
        ),
        width: 320,
        height: 360,
      );
      expect(tester.takeException(), isNull);
      expect(rows.first['category'], 'Gamma');
    });
  }
  testWidgets('legacy v1 retains automatic format and no added axis controls', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    await show(tester, page('bar', version: 1));
    expect(find.byKey(const Key('configured-x-axis-title')), findsNothing);
    final bar = tester.widget<BarChart>(find.byType(BarChart).first);
    expect(bar.data.barGroups.first.barRods.first.color, palette.seriesAt(0));
    expect(bar.data.barGroups.first.showingTooltipIndicators, isEmpty);
    expect(tester.takeException(), isNull);
  });
}
