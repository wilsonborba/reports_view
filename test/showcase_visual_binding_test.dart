import 'package:flutter_test/flutter_test.dart';
import 'package:reports_view/src/models/report.dart';

void main() {
  test('Showcase inline pages preserve the public visual binding contract', () {
    final showcase = Showcase.fromJson({
      'project': 'technical',
      'report': 'aggregates',
      'cards': [
        {
          'dataset_id': 'language-bytes-share',
          'title': 'Language share',
          'visibility': 'public',
          'data_tier': 'sample',
          'can_view': true,
          'descriptor': {
            'dataset_id': 'language-bytes-share',
            'title': 'Language share',
            'fields': [
              {'name': 'key', 'type': 'string', 'role': 'dimension'},
              {'name': 'percentage', 'type': 'percent', 'role': 'measure'},
            ],
          },
          'rows': [
            {'key': 'Dart', 'percentage': 91.0},
          ],
          'total_rows': 1,
          'visual': {
            'template': 'donut',
            'version': 1,
            'mapping': {
              'category': ['key'],
              'value': ['percentage'],
            },
            'options': {},
          },
        },
      ],
    });

    final binding = showcase.pages['language-bytes-share']!.visual!;
    expect(binding.template, 'donut');
    expect(binding.version, 1);
    expect(binding.mapping, {
      'category': ['key'],
      'value': ['percentage'],
    });
    expect(binding.options, isEmpty);
  });
}
