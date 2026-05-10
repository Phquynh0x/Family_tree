import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_application_giapha/injection.dart';
import 'package:flutter_application_giapha/main.dart';

void main() {
  testWidgets('App Gia Phả khởi động', (WidgetTester tester) async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await setupInjection();
    await tester.pumpWidget(const MyApp());
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
