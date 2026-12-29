import 'package:blendin/screens/auth/auth_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('empty sign-in form shows validation errors', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: AuthScreen()));

    final button = find.byType(FilledButton);
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pump();

    expect(find.text('Please enter a valid email address.'), findsOneWidget);
    expect(
      find.text('Password must be at least 6 characters.'),
      findsOneWidget,
    );
  });

  testWidgets('registration asks for a name', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: AuthScreen()));

    final toggle = find.text("Don't have an account? Create one");
    await tester.ensureVisible(toggle);
    await tester.tap(toggle);
    await tester.pump();

    expect(find.text('Full Name'), findsOneWidget);

    final button = find.byType(FilledButton);
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pump();

    expect(
      find.text('Please enter your name (2-50 characters).'),
      findsOneWidget,
    );
  });
}
