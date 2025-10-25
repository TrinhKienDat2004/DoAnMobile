import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dantchat/main.dart';

void main() {
  testWidgets('App launches and shows title', (WidgetTester tester) async {
    // Build app
    await tester.pumpWidget(const ModernChatApp());

    // Wait for frames
    await tester.pumpAndSettle();

    expect(find.text('ModernChat'), findsOneWidget);
  });
}