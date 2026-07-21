import 'package:flutter_test/flutter_test.dart';
import 'package:lu_block/main.dart';

void main() {
  testWidgets('App boots without errors', (WidgetTester tester) async {
    await tester.pumpWidget(const LuBlockApp());
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(LuBlockApp), findsOneWidget);
  });
}
