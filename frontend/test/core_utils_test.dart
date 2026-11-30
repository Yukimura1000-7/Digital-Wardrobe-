import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_wardrobe/core/errors/error_mapper.dart';
import 'package:smart_wardrobe/core/l10n/enum_labels.dart';

void main() {
  group('enumLabel', () {
    test('translates single enum values', () {
      expect(enumLabel('Top', 'ru'), 'Верх');
      expect(enumLabel('AllYear', 'ru'), 'Всесезонное');
      expect(enumLabel('Clear', 'en'), 'Clear');
    });

    test('translates combined season flags', () {
      expect(enumLabel('Spring, Summer', 'en'), 'Spring, Summer');
      expect(enumLabel('Spring, Summer', 'ru'), 'Весна, Лето');
    });

    test('returns empty string for missing values', () {
      expect(enumLabel(null, 'ru'), '');
      expect(enumLabel('', 'ru'), '');
    });
  });

  group('describeError', () {
    test('prefers the validation error list', () {
      final request = RequestOptions(path: '/wardrobe');
      final error = DioException(
        requestOptions: request,
        response: Response(
          requestOptions: request,
          statusCode: 400,
          data: {
            'message': 'Validation failed.',
            'errors': ['Name is required.'],
          },
        ),
        type: DioExceptionType.badResponse,
      );

      expect(describeError(error), 'Name is required.');
    });

    test('returns a readable message for connection failures', () {
      final error = DioException(
        requestOptions: RequestOptions(path: '/wardrobe'),
        type: DioExceptionType.connectionError,
      );

      expect(describeError(error), contains('Cannot connect'));
    });
  });
}
