import 'package:flutter_test/flutter_test.dart';
import 'package:maham_exhbo/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MahamExhboApp());

    // Verify that the app builds without errors
    expect(find.text('Maham Exhbo'), findsOneWidget);
  });
}
