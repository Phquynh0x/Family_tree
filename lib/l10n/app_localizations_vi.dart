// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppLocalizationsVi extends AppLocalizations {
  AppLocalizationsVi([String locale = 'vi']) : super(locale);

  @override
  String get appTitle => 'Gia Phả';

  @override
  String get appSubtitle => 'Quản lý thành viên gia đình';

  @override
  String get searchHint => 'Tìm kiếm theo tên, nghề nghiệp, ghi chú...';

  @override
  String get allMembers => 'Tất cả thành viên';

  @override
  String get addMember => 'Thêm thành viên';

  @override
  String get editMember => 'Sửa thành viên';

  @override
  String get save => 'Lưu';

  @override
  String get cancel => 'Hủy';

  @override
  String get filter => 'Bộ lọc';

  @override
  String get sort => 'Sắp xếp';

  @override
  String peopleCount(Object count) {
    return '$count người';
  }
}
