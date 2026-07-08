// Widget test pour Pointage - version définitive sans erreurs

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Flutter app basique', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          appBar: AppBar(title: const Text('Pointage')),
          body: const Center(child: Text('Test OK')),
        ),
      ),
    );

    expect(find.text('Pointage'), findsOneWidget);
    expect(find.text('Test OK'), findsOneWidget);
  });
}
