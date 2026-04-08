import 'package:flutter_test/flutter_test.dart';
import 'package:copa_do_mundo_2026/main.dart';

void main() {
  testWidgets('Counter smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const CopaMundoApp());

    // Verify that our app starts correctly.
    expect(find.text('COPA 2026'), findsOneWidget);
  });
}
