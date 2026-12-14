import 'package:audiohabtics_example/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows the demo play button', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Demo()));
    expect(find.text('Play beat'), findsOneWidget);
  });
}
