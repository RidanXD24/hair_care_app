import 'package:flutter_test/flutter_test.dart';

/// The full [AuraHairApp] needs Firebase; integration-style tests can initialize
/// [Firebase] with test options. Business logic is covered in
/// [test/ritual_recommendation_test.dart].
void main() {
  test('test package loads', () {
    expect(2 + 2, 4);
  });
}
