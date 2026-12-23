import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dcc_app/main.dart';

void main() {
  testWidgets('DCC app boots with MaterialApp', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: DccApp()));
    expect(find.byType(MaterialApp), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
  });
}
