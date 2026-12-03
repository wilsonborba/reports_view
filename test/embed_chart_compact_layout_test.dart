import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reports_view/src/charts/donut_chart.dart';
import 'package:reports_view/src/charts/visual_chooser.dart';
import 'package:reports_view/src/models/report.dart';
import 'package:reports_view/src/models/template.dart';
import 'package:reports_view/src/themes/report_palette.dart';

const _palette = ReportPalette(
  canvas: Color(0xFFFFFFFF),
  surface: Color(0xFFF4F4F4),
  surfaceAlt: Color(0xFFE0E0E0),
  border: Color(0xFFD0D0D0),
  textPrimary: Color(0xFF161616),
  textMuted: Color(0xFF525252),
  accent: Color(0xFF0F62FE),
  onAccent: Color(0xFFFFFFFF),
  positive: Color(0xFF198038),
  warning: Color(0xFFF1C21B),
  negative: Color(0xFFDA1E28),
  info: Color(0xFF0043CE),
  caution: Color(0xFFFF832B),
  series: [
    Color(0xFF0F62FE),
    Color(0xFF8A3FFC),
    Color(0xFF007D79),
    Color(0xFFEE5396),
    Color(0xFFFF832B),
    Color(0xFF198038),
    Color(0xFF0043CE),
    Color(0xFFFA4D56),
  ],
  other: Color(0xFF8D8D8D),
  highlight: Color(0xFF0F62FE),
);

Widget _host(Widget child, {double width = 640, double height = 360}) =>
    MaterialApp(
      theme: ThemeData.light().copyWith(extensions: const [_palette]),
      home: Scaffold(
        body: Center(
          child: SizedBox(width: width, height: height, child: child),
        ),
      ),
    );

DatasetPage _rankedPage(int count) {
  const descriptor = DatasetDescriptor(
    datasetId: 'fixture-status-ranking',
    title: 'Status ranking',
    description: '',
    equation: null,
    fields: [
      FieldInfo(
        name: 'status',
        label: 'Status',
        type: 'string',
        role: 'dimension',
      ),
      FieldInfo(
        name: 'count',
        label: 'Count',
        type: 'integer',
        role: 'measure',
      ),
    ],
    filters: [],
  );
  return DatasetPage(
    descriptor: descriptor,
    rows: [
      for (var i = 0; i < count; i++)
        {'status': 'Status ${i + 1}', 'count': (count - i) * 17},
    ],
    offset: 0,
    limit: count,
    totalRows: count,
    visual: const CardVisualBinding(
      template: 'ranking_bar',
      version: 1,
      mapping: {
        'category': ['status'],
        'value': ['count'],
      },
    ),
    visualTemplate: const VisualTemplate(
      templateId: 'ranking_bar',
      version: 1,
      kind: 'chart',
      visual: 'hbar',
      title: 'Status ranking',
      slots: [
        TemplateSlot(slotName: 'category', role: 'dimension'),
        TemplateSlot(slotName: 'value', role: 'value'),
      ],
    ),
  );
}

DatasetPage _languageSharePage() => DatasetPage(
  descriptor: const DatasetDescriptor(
    datasetId: 'language-bytes-share',
    title: 'Language share',
    description: '',
    equation: null,
    fields: [
      FieldInfo(
        name: 'key',
        label: 'Language',
        type: 'string',
        role: 'dimension',
      ),
      FieldInfo(
        name: 'bytes',
        label: 'Bytes',
        type: 'integer',
        unit: 'bytes',
        role: 'measure',
      ),
      FieldInfo(
        name: 'total_bytes',
        label: 'Total known bytes',
        type: 'integer',
        unit: 'bytes',
        role: 'measure',
      ),
      FieldInfo(
        name: 'percentage',
        label: 'Share',
        type: 'percent',
        unit: '%',
        role: 'measure',
      ),
    ],
    filters: [],
  ),
  rows: const [
    {'key': 'Dart', 'bytes': 800, 'total_bytes': 1000, 'percentage': 80.0},
    {'key': 'Rust', 'bytes': 150, 'total_bytes': 1000, 'percentage': 15.0},
    {'key': 'Python', 'bytes': 50, 'total_bytes': 1000, 'percentage': 5.0},
  ],
  offset: 0,
  limit: 3,
  totalRows: 3,
);

void main() {
  for (final count in [3, 6]) {
    testWidgets(
      'configured short/long ranking uses the embedded body height ($count rows)',
      (tester) async {
        await tester.pumpWidget(
          _host(
            VisualChooser.build(
              _rankedPage(count),
              const Slot('fixture-status-ranking'),
              height: 300,
            ),
            height: 320,
          ),
        );
        await tester.pump(const Duration(milliseconds: 800));

        expect(tester.takeException(), isNull);
        final first = tester.getRect(find.byKey(const Key('rank_row_0')));
        final last = tester.getRect(find.byKey(Key('rank_row_${count - 1}')));
        expect(first.center.dy, lessThan(last.center.dy));
        expect(
          last.center.dy - first.center.dy,
          greaterThan(count == 3 ? 100 : 150),
        );
      },
    );
  }

  testWidgets('ten-row ranking keeps natural height and scrolls within a short card body', (tester) async {
    await tester.pumpWidget(
      _host(
        VisualChooser.build(_rankedPage(10), const Slot('fixture-status-ranking'), height: 180),
        height: 200,
      ),
    );
    await tester.pump(const Duration(milliseconds: 800));

    expect(tester.takeException(), isNull);
    final lastRow = find.byKey(const Key('rank_row_9'));
    expect(lastRow, findsOneWidget);
    final viewport = find.byType(SingleChildScrollView).first;
    await tester.ensureVisible(lastRow);
    await tester.pump();
    final rowRect = tester.getRect(lastRow);
    final viewportRect = tester.getRect(viewport);
    expect(rowRect.top, greaterThanOrEqualTo(viewportRect.top));
    expect(rowRect.bottom, lessThanOrEqualTo(viewportRect.bottom));
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'percent donut avoids a duplicate unit and keeps its legend beside the chart at embed width',
    (tester) async {
      await tester.pumpWidget(
        _host(
          DonutChart(
            page: _languageSharePage(),
            label: const FieldInfo(
              name: 'key',
              label: 'Language',
              type: 'string',
              role: 'dimension',
            ),
            value: const FieldInfo(
              name: 'percentage',
              label: 'Share',
              type: 'percent',
              unit: '%',
              role: 'measure',
            ),
            availableHeight: 240,
          ),
          width: 390,
          height: 240,
        ),
      );
      await tester.pump(const Duration(milliseconds: 800));

      expect(tester.takeException(), isNull);
      expect(find.text('100.0%'), findsOneWidget);
      expect(find.text('%'), findsNothing);
      expect(find.byKey(const Key('donut_list_frame')), findsOneWidget);
      expect(find.byKey(const Key('donut_row_0')), findsOneWidget);
      expect(
        tester.getRect(find.byKey(const Key('donut_row_0'))).left,
        greaterThan(350),
      );
    },
  );
}
