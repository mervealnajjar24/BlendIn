import 'package:flutter_test/flutter_test.dart';
import 'package:blendin/main.dart';

void main() {
  testWidgets('BlendIn app starts', (WidgetTester tester) async {
    await tester.pumpWidget(const BlendInApp());
    await tester.pumpAndSettle();

    expect(find.text('BlendIn'), findsWidgets);
  });
}
