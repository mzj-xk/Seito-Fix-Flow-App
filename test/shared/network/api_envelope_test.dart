import 'package:flutter_test/flutter_test.dart';
import 'package:seito_fix_flow/shared/network/api_envelope.dart';

void main() {
  group('tryParseEnvelope', () {
    test('returns null for non-envelopes', () {
      expect(tryParseEnvelope(null), isNull);
      expect(tryParseEnvelope('oops'), isNull);
      expect(tryParseEnvelope({'message': 'no code'}), isNull);
      expect(tryParseEnvelope({'code': '200000', 'data': null}), isNull);
      expect(tryParseEnvelope({'code': 200000}), isNull);
    });

    test('reads the documented fields', () {
      final envelope = tryParseEnvelope({
        'code': 200000,
        'message': 'OK',
        'data': {'id': 'wo-1'},
        'traceId': 'trace-1',
        'timestamp': '2026-12-08T10:30:00.000Z',
      });

      expect(envelope, isNotNull);
      expect(envelope!.code, 200000);
      expect(envelope.traceId, 'trace-1');
      expect(envelope.data, {'id': 'wo-1'});
    });
  });

  group('parsePaginated', () {
    test('parses items and metadata', () {
      final page = parsePaginated<int>(
        {
          'items': [
            {'value': 1},
            {'value': 2},
          ],
          'page': 2,
          'pageSize': 10,
          'total': 12,
        },
        (json) => json['value'] as int,
      );

      expect(page.items, [1, 2]);
      expect(page.page, 2);
      expect(page.pageSize, 10);
      expect(page.total, 12);
    });

    test('tolerates missing metadata', () {
      final page = parsePaginated<int>(
        {
          'items': [
            {'value': 1},
          ],
        },
        (json) => json['value'] as int,
      );

      expect(page.page, 1);
      expect(page.total, 1);
    });
  });
}
