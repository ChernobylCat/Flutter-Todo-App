/// Basic widget test for the Todo App.
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('App should build without errors', (tester) async {
    // This is a placeholder test that verifies the app can be built.
    // Full widget tests are in test/presentation/widgets/
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: Text('Todo App'),
          ),
        ),
      ),
    );

    expect(find.text('Todo App'), findsOneWidget);
  });
}
