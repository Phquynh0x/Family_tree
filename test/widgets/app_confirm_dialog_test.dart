import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_application_giapha/widgets/app_confirm_dialog.dart';

void main() {
  testWidgets('AppConfirmDialog hiển thị title và message', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            return ElevatedButton(
              onPressed: () async {
                await showAppConfirmDialog(
                  context: context,
                  title: 'Xác nhận xóa',
                  message: 'Bạn có chắc muốn xóa?',
                );
              },
              child: const Text('Mở dialog'),
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('Mở dialog'));
    await tester.pumpAndSettle();

    expect(find.text('Xác nhận xóa'), findsOneWidget);
    expect(find.text('Bạn có chắc muốn xóa?'), findsOneWidget);
  });

  testWidgets('AppConfirmDialog trả về true khi bấm Đồng ý', (tester) async {
    bool? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            return ElevatedButton(
              onPressed: () async {
                result = await showAppConfirmDialog<bool>(
                  context: context,
                  title: 'Test',
                  message: 'Message',
                  confirmText: 'Đồng ý',
                  cancelText: 'Hủy',
                );
              },
              child: const Text('Mở'),
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('Mở'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Đồng ý'));
    await tester.pumpAndSettle();

    expect(result, isTrue);
  });

  testWidgets('AppConfirmDialog trả về null khi bấm Hủy', (tester) async {
    bool? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            return ElevatedButton(
              onPressed: () async {
                result = await showAppConfirmDialog<bool>(
                  context: context,
                  title: 'Test',
                  message: 'Message',
                  confirmText: 'Đồng ý',
                  cancelText: 'Hủy',
                );
              },
              child: const Text('Mở'),
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('Mở'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Hủy'));
    await tester.pumpAndSettle();

    expect(result, isNull);
  });
}
