import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mobile/main.dart';

void main() {
  testWidgets('shows home title', (WidgetTester tester) async {
    await tester.pumpWidget(const StoreItApp());

    expect(find.text('Store it'), findsOneWidget);
  });
}
