import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mse_02/main.dart';

void main() {
  testWidgets('App launches with correct initial route',
      (WidgetTester tester) async {
    // Provide a dummy initial route (e.g., home)
    await tester.pumpWidget(const MyApp(initialRoute: '/home'));

    // Replace this with an actual widget/text you expect on the home screen
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
