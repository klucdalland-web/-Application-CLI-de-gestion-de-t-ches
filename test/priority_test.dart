import 'package:dart1/models/priority.dart';
import 'package:test/test.dart';

void main() {
  group('Priority.fromString', () {
    test('parse les valeurs valides (insensible à la casse)', () {
      expect(Priority.fromString('low'), Priority.low);
      expect(Priority.fromString('MEDIUM'), Priority.medium);
      expect(Priority.fromString('High'), Priority.high);
    });

    test('lève ArgumentError pour une priorité invalide', () {
      expect(
        () => Priority.fromString('critique'),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('sortOrder classe high avant medium puis low', () {
      expect(Priority.high.sortOrder < Priority.medium.sortOrder, isTrue);
      expect(Priority.medium.sortOrder < Priority.low.sortOrder, isTrue);
    });
  });
}
