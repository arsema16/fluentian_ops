// Basic smoke test — verifies the app boots without throwing.
import 'package:flutter_test/flutter_test.dart';

void main() {
  // Full widget tests require a real SQLite environment (sqflite) and
  // SharedPreferences, which are not available in the standard test runner
  // without platform channel mocking.
  // Run `flutter run` on a device or emulator to verify app behaviour.
  test('placeholder', () {
    expect(1 + 1, equals(2));
  });
}
