import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:flutter_application_giapha/main.dart' as app;

/// Integration test cho luồng chính: thêm → sửa → xóa thành viên.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Luồng thêm/sửa/xóa thành viên', (tester) async {
    await app.initializeApp();
    await tester.pumpAndSettle();

    // Bỏ qua onboarding nếu có
    final skipBtn = find.text('Bỏ qua');
    if (skipBtn.evaluate().isNotEmpty) {
      await tester.tap(skipBtn);
      await tester.pumpAndSettle();
    }

    // === 1. Thêm thành viên ===
    await tester.tap(find.text('Thêm thành viên'));
    await tester.pumpAndSettle();

    final nameFields = find.byType(TextFormField);
    expect(nameFields, findsWidgets);
    await tester.enterText(nameFields.first, 'Nguyễn Văn Test');
    await tester.enterText(nameFields.at(1), '1990');
    await tester.pumpAndSettle();

    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle(const Duration(seconds: 3));

    expect(find.text('Nguyễn Văn Test'), findsOneWidget);

    // === 2. Sửa thành viên ===
    await tester.tap(find.text('Nguyễn Văn Test'));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.edit));
    await tester.pumpAndSettle();

    final editFields = find.byType(TextFormField);
    await tester.enterText(editFields.first, 'Nguyễn Văn Đã Sửa');
    await tester.pumpAndSettle();

    await tester.tap(find.text('Lưu thay đổi'));
    await tester.pumpAndSettle(const Duration(seconds: 3));

    expect(find.text('Nguyễn Văn Đã Sửa'), findsOneWidget);

    // === 3. Xóa thành viên ===
    await tester.tap(find.text('Nguyễn Văn Đã Sửa'));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.delete));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Xóa'));
    await tester.pumpAndSettle(const Duration(seconds: 3));

    expect(find.text('Nguyễn Văn Đã Sửa'), findsNothing);
  });
}
