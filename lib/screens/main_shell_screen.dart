import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/member.dart';
import '../providers/members_notifier.dart';
import '../providers/app_notifier.dart';
import '../screens/home_screen.dart';
import '../screens/tree_screen.dart';
import '../screens/add_edit_member_screen.dart';
import '../screens/timeline_screen.dart';
import '../widgets/skeleton_loading.dart';

class MainShellScreen extends StatefulWidget {
  const MainShellScreen({super.key});

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  int _currentIndex = 0;

  void _onTabSelected(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  /// Chọn 1 gốc cây: người cao nhất (không có Cha/Mẹ, năm sinh sớm nhất)
  String _pickTreeRoot(List<Member> members) {
    final roots = members
        .where((m) => m.fatherId == null && m.motherId == null)
        .toList();
    if (roots.isEmpty) {
      return members.reduce((a, b) => a.birthYear <= b.birthYear ? a : b).id;
    }
    return roots.reduce((a, b) => a.birthYear <= b.birthYear ? a : b).id;
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppNotifier>();
    final members = context.watch<MembersNotifier>().members;
    final theme = Theme.of(context);

    if (app.isLoading) {
      return Scaffold(
        backgroundColor: const Color(0xFFF4F6F8),
        body: const HomeSkeleton(),
      );
    }

    if (app.loadError != null) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, size: 64, color: Colors.red.shade300),
                const SizedBox(height: 16),
                Text(
                  app.loadError!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 14),
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: () => app.reload(),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Thử lại'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // Chỉ build tab đang chọn để tránh heap overflow (TreeScreen build sớm gây lỗi)
    // Key thay đổi khi members thay đổi → ép rebuild khi xóa/thêm
    final membersKey = ValueKey('tab_${_currentIndex}_${members.length}');
    Widget body;
    if (_currentIndex == 0) {
      body = HomeScreen(key: membersKey);
    } else if (_currentIndex == 1) {
      body = const TimelineScreen(key: ValueKey('timeline'));
    } else {
      body = members.isEmpty
          ? const Center(child: Text('Chưa có dữ liệu để hiển thị cây gia phả.'))
          : TreeScreen(
              key: membersKey,
              rootMemberIds: [_pickTreeRoot(members)],
            );
    }

    return Scaffold(
      extendBody: true,
      body: body,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.pushNamed(context, AddEditMemberScreen.routeName);
        },
        backgroundColor: theme.colorScheme.primary,
        child: const Icon(Icons.add),
      ),
      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 8,
        color: Colors.white,
        elevation: 12,
        child: SizedBox(
          height: 60,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _BottomNavItem(
                icon: Icons.group_outlined,
                label: 'Thành viên',
                selected: _currentIndex == 0,
                onTap: () => _onTabSelected(0),
              ),
              _BottomNavItem(
                icon: Icons.timeline_outlined,
                label: 'Dòng thời gian',
                selected: _currentIndex == 1,
                onTap: () => _onTabSelected(1),
              ),
              const SizedBox(width: 56), // chỗ trống cho FAB
              _BottomNavItem(
                icon: Icons.account_tree_outlined,
                label: 'Cây gia phả',
                selected: _currentIndex == 2,
                onTap: () => _onTabSelected(2),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BottomNavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _BottomNavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final color = selected ? colorScheme.primary : Colors.grey[500];

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 11,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

