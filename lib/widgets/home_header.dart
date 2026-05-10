import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/members_notifier.dart';
import '../widgets/app_confirm_dialog.dart';

/// Header xanh với tiêu đề, tìm kiếm, undo/redo, menu.
class HomeHeader extends StatelessWidget {
  final TextEditingController searchController;
  final VoidCallback onSearchChanged;
  final Future<void> Function() onExport;
  final Future<void> Function() onImport;
  final Future<void> Function() onSeedSample;

  const HomeHeader({
    super.key,
    required this.searchController,
    required this.onSearchChanged,
    required this.onExport,
    required this.onImport,
    required this.onSeedSample,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 40, 20, 24),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF2563EB), Color(0xFF3B82F6)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Text(
                  'Gia phả',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              _UndoRedoButtons(),
              _HomeMenu(
                onExport: onExport,
                onImport: onImport,
                onSeedSample: onSeedSample,
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Quản lý thành viên gia đình',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.85),
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: searchController,
            decoration: InputDecoration(
              hintText: 'Tìm kiếm theo tên, nghề nghiệp, ghi chú...',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(24),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 0, vertical: 0),
            ),
            onChanged: (_) => onSearchChanged(),
          ),
        ],
      ),
    );
  }
}

class _UndoRedoButtons extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<MembersNotifier>(
      builder: (ctx, members, _) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.undo, color: Colors.white),
            tooltip: 'Hoàn tác',
            onPressed: members.canUndo
                ? () async {
                    await members.undo();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Đã hoàn tác'),
                          duration: Duration(seconds: 2),
                        ),
                      );
                    }
                  }
                : null,
          ),
          IconButton(
            icon: const Icon(Icons.redo, color: Colors.white),
            tooltip: 'Làm lại',
            onPressed: members.canRedo
                ? () async {
                    await members.redo();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Đã làm lại'),
                          duration: Duration(seconds: 2),
                        ),
                      );
                    }
                  }
                : null,
          ),
        ],
      ),
    );
  }
}

class _HomeMenu extends StatelessWidget {
  final Future<void> Function() onExport;
  final Future<void> Function() onImport;
  final Future<void> Function() onSeedSample;

  const _HomeMenu({
    required this.onExport,
    required this.onImport,
    required this.onSeedSample,
  });

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      icon: const Icon(Icons.more_vert, color: Colors.white),
      onSelected: (value) => _onMenuSelected(context, value),
      itemBuilder: (_) => [
        const PopupMenuItem(
          value: 'export',
          child: Row(
            children: [
              Icon(Icons.upload_file),
              SizedBox(width: 12),
              Text('Xuất backup (JSON)'),
            ],
          ),
        ),
        const PopupMenuItem(
          value: 'import',
          child: Row(
            children: [
              Icon(Icons.download),
              SizedBox(width: 12),
              Text('Nhập từ file'),
            ],
          ),
        ),
        const PopupMenuItem(
          value: 'seed4',
          child: Row(
            children: [
              Icon(Icons.account_tree),
              SizedBox(width: 12),
              Text('Dữ liệu mẫu 5 thế hệ (20 người)'),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _onMenuSelected(BuildContext context, String value) async {
    if (value == 'export') {
      await onExport();
    } else if (value == 'import') {
      await onImport();
    } else if (value == 'seed4') {
      final confirm = await showAppConfirmDialog<bool>(
        context: context,
        title: 'Dữ liệu mẫu 5 thế hệ',
        message: 'Xóa toàn bộ dữ liệu hiện tại và tạo 20 thành viên mẫu để test cây gia phả. Tiếp tục?',
        confirmText: 'Đồng ý',
        cancelText: 'Hủy',
        icon: Icons.account_tree,
      );
      if (confirm == true) {
        await onSeedSample();
      }
    }
  }
}
