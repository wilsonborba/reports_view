import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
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
    {'key': 'JavaScript', 'bytes': 460, 'total_bytes': 1000, 'percentage': 46.0},
    {'key': 'TypeScript', 'bytes': 220, 'total_bytes': 1000, 'percentage': 22.0},
    {'key': 'Dart', 'bytes': 140, 'total_bytes': 1000, 'percentage': 14.0},
    {'key': 'Python', 'bytes': 120, 'total_bytes': 1000, 'percentage': 12.0},
    {'key': 'Rust', 'bytes': 60, 'total_bytes': 1000, 'percentage': 6.0},
  ],
  offset: 0,
  limit: 5,
  totalRows: 5,
  visual: const CardVisualBinding(
    template: 'donut',
    version: 1,
    mapping: {'category': ['key'], 'value': ['percentage']},
  ),
  visualTemplate: const VisualTemplate(
    templateId: 'donut',
    version: 1,
    kind: 'chart',
    visual: 'donut',
    title: 'Donut Chart',
    slots: [
      TemplateSlot(slotName: 'category', role: 'dimension', minCount: 1, maxCount: 1, acceptedTypes: ['string', 'enum', 'boolean']),
      TemplateSlot(slotName: 'value', role: 'measure', minCount: 1, maxCount: 1, acceptedTypes: ['integer', 'float', 'percent']),
    ],
  ),
);

DatasetPage _countSharePage() => DatasetPage(
  descriptor: const DatasetDescriptor(
    datasetId: 'fixture-count-share',
    title: 'Count share',
    description: '',
    equation: null,
    fields: [
      FieldInfo(name: 'key', label: 'Category', type: 'string', role: 'dimension'),
      FieldInfo(name: 'count', label: 'Count', type: 'integer', unit: 'items', role: 'measure'),
    ],
    filters: [],
  ),
  rows: const [
    {'key': 'First', 'count': 80},
    {'key': 'Second', 'count': 20},
  ],
  offset: 0,
  limit: 2,
  totalRows: 2,
  visual: const CardVisualBinding(
    template: 'donut',
    version: 1,
    mapping: {'category': ['key'], 'value': ['count']},
  ),
  visualTemplate: const VisualTemplate(
    templateId: 'donut',
    version: 1,
    kind: 'chart',
    visual: 'donut',
    title: 'Donut Chart',
    slots: [
      TemplateSlot(slotName: 'category', role: 'dimension', minCount: 1, maxCount: 1, acceptedTypes: ['string', 'enum', 'boolean']),
      TemplateSlot(slotName: 'value', role: 'measure', minCount: 1, maxCount: 1, acceptedTypes: ['integer', 'float', 'percent']),
    ],
  ),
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
          VisualChooser.build(
            _languageSharePage(),
            const Slot('language-bytes-share'),
            height: 240,
          ),
          width: 390,
          height: 240,
        ),
      );
      await tester.pump(const Duration(milliseconds: 800));

      expect(tester.takeException(), isNull);
      expect(find.text('100.0%'), findsOneWidget);
      expect(find.text('%'), findsNothing);
      final listFrame = find.byKey(const Key('donut_list_frame'));
      expect(listFrame, findsOneWidget);
      final listRect = tester.getRect(listFrame);
      for (final (index, label, percent) in [
        (0, 'JavaScript', '46.0%'),
        (1, 'TypeScript', '22.0%'),
        (2, 'Dart', '14.0%'),
        (3, 'Python', '12.0%'),
        (4, 'Rust', '6.0%'),
      ]) {
        final row = find.byKey(Key('donut_row_$index'));
        final rowRect = tester.getRect(row);
        expect(rowRect.top, greaterThanOrEqualTo(listRect.top));
        expect(rowRect.bottom, lessThanOrEqualTo(listRect.bottom));
        final labelFinder = find.text(label);
        expect(labelFinder, findsOneWidget);
        expect(
          tester.renderObject<RenderParagraph>(labelFinder).didExceedMaxLines,
          isFalse,
          reason: '$label legend row $index must fit without ellipsis at 390px',
        );
        expect(find.byKey(Key('donut_row_bar_$index')), findsNothing,
            reason: '$label keeps the full label and value in the compact legend');
        expect(find.descendant(of: row, matching: find.text('$percent  $percent')), findsNothing);
        expect(find.descendant(of: row, matching: find.text(percent)), findsOneWidget);
      }

      // A count-valued donut still derives and displays its share.
      await tester.pumpWidget(
        _host(
          VisualChooser.build(_countSharePage(), const Slot('fixture-count-share'), height: 240),
          width: 390,
          height: 240,
        ),
      );
      await tester.pump(const Duration(milliseconds: 800));
      expect(tester.takeException(), isNull);
      expect(find.text('80  80.0%'), findsOneWidget);
    },
  );
}
