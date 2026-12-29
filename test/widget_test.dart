import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:todo_app/theme/app_theme.dart';

void main() {
  testWidgets('TodoList theme renders its home surface', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: const Scaffold(
          body: Center(child: Text('TodoList')),
        ),
      ),
    );

    expect(find.text('TodoList'), findsOneWidget);
    expect(tester.widget<MaterialApp>(find.byType(MaterialApp)).theme, isNotNull);
  });
}
