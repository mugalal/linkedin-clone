import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project/widgets/UpdatesList.dart';

void main() {
  testWidgets('Updateslist renders professional update cards', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: Updateslist())),
    );

    expect(find.text('Hiring activity'), findsOneWidget);
    expect(find.text('Network growth'), findsOneWidget);
    expect(find.byType(Card), findsWidgets);
  });
}
