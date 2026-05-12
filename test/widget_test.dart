import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('smoke test', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: Text('Toi Zhyry'))),
    );

    expect(find.text('Toi Zhyry'), findsOneWidget);
  });
}
