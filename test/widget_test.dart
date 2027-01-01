import 'package:flutter_test/flutter_test.dart';
import 'package:wasalny_customer/app/wasalny_app.dart';

void main() {
  test('app shell can be constructed', () {
    const app = WasalnyApp();
    expect(app, isA<WasalnyApp>());
  });
}
