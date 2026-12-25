import 'package:flutter_test/flutter_test.dart';
import 'package:motosecure/models.dart';

void main() {
  test('batas km pengingat', () {
    expect(lewatKm(3000, 1000, 2000), true);
    expect(lewatKm(2999, 1000, 2000), false);
    expect(lewatKm(9000, 0, 0), false);
  });
}
