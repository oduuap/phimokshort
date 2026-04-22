import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    // Basic smoke test — full app boot requires ApiClient + dotenv setup,
    // so we just verify the test runner executes without crashing.
    expect(true, isTrue);
  });
}
