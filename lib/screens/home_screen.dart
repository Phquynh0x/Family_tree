import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../models/event.dart';
import '../models/member.dart';
import '../providers/members_notifier.dart';
import '../providers/events_notifier.dart';
import '../providers/app_notifier.dart';
import '../services/member_filter_logic.dart';
import '../utils/file_picker_utils.dart';
import '../widgets/member_card.dart';
import '../widgets/app_confirm_dialog.dart';
import '../widgets/home_header.dart';
import '../widgets/home_filter_sheet.dart';
import 'add_edit_member_screen.dart';
import 'member_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  MemberSortOption _sortOption = MemberSortOption.birthYearAsc;
  HomeFilterState _filterState = const HomeFilterState(null, null, null);

  Future<void> _exportData(BuildContext context, MembersNotifier members) async {
    try {
      final json = await members.exportToJson();
      final fileName = 'giapha_backup_${DateTime.now().millisecondsSinceEpoch}.json';
      await Share.shareXFiles(
        [
          XFile.fromData(
            utf8.encode(json),
            mimeType: 'application/json',
            name: fileName,
          ),
        ],
        fileNameOverrides: [fileName],
        text: 'Backup gia phả - Lưu file này để khôi phục khi cập nhật app',
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Chọn "Lưu vào Drive" hoặc gửi email cho mình để giữ backup. '
              'Sau khi cài app mới → Nhập từ file để khôi phục.',
            ),
            duration: Duration(seconds: 5),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi xuất: $e'),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    }
  }

  Future<void> _importData(BuildContext context, MembersNotifier members) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
      withData: true,
    );
    if (result == null || result.files.isEmpty) return;
    if (!context.mounted) return;

    final confirmed = await showAppConfirmDialog<bool>(
      context: context,
      title: 'Xác nhận nhập',
      message: 'Dữ liệu mới sẽ thay thế toàn bộ dữ liệu hiện tại. Tiếp tục?',
      confirmText: 'Nhập',
      cancelText: 'Hủy',
      icon: Icons.download,
    );
    if (confirmed != true || !context.mounted) return;

    try {
      final jsonStr = await readFileAsString(result.files.single);
      if (jsonStr == null || jsonStr.isEmpty) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Không đọc được nội dung file'),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }
      final message = await members.importFromJson(jsonStr);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi nhập: $e'),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    }
  }

  Future<void> _seedSample(BuildContext context) async {
    final members = context.read<MembersNotifier>();
    final msg = await members.seedSample4Generations();
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final membersNotifier = context.read<MembersNotifier>();
    final eventsNotifier = context.read<EventsNotifier>();
    final allMembers = context.select<MembersNotifier, List<Member>>((s) => s.members);

    final members = MemberFilterLogic.apply(
      allMembers,
      _searchController.text,
      filterGeneration: _filterState.generation,
      filterGender: _filterState.gender,
      filterStatus: _filterState.status,
      sortOption: _sortOption,
    );

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      body: Column(
        children: [
          HomeHeader(
            searchController: _searchController,
            onSearchChanged: () => setState(() {}),
            onExport: () => _exportData(context, membersNotifier),
            onImport: () => _importData(context, membersNotifier),
            onSeedSample: () => _seedSample(context),
          ),
          const SizedBox(height: 12),
          _StatsSection(
            memberCount: allMembers.length,
            generationCount: membersNotifier.maxGenerations,
            upcomingEventsFuture: eventsNotifier.getUpcomingEvents(14),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Tất cả thành viên',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: Badge(
                        isLabelVisible: _filterState.generation != null ||
                            _filterState.gender != null ||
                            _filterState.status != null,
                        smallSize: 8,
                        child: const Icon(Icons.filter_list, size: 20),
                      ),
                      tooltip: 'Bộ lọc',
                      onPressed: () {
                        showHomeFilterSheet(
                          context,
                          notifier: membersNotifier,
                          filterGeneration: _filterState.generation,
                          filterGender: _filterState.gender,
                          filterStatus: _filterState.status,
                          onApply: (s) => setState(() => _filterState = s),
                        );
                      },
                    ),
                    PopupMenuButton<MemberSortOption>(
                      icon: const Icon(Icons.sort, size: 20),
                      tooltip: 'Sắp xếp',
                      onSelected: (v) => setState(() => _sortOption = v),
                      itemBuilder: (_) => [
                        const PopupMenuItem(
                          value: MemberSortOption.birthYearAsc,
                          child: Text('Năm sinh: Cũ → Mới'),
                        ),
                        const PopupMenuItem(
                          value: MemberSortOption.birthYearDesc,
                          child: Text('Năm sinh: Mới → Cũ'),
                        ),
                        const PopupMenuItem(
                          value: MemberSortOption.nameAsc,
                          child: Text('Tên: A → Z'),
                        ),
                        const PopupMenuItem(
                          value: MemberSortOption.nameDesc,
                          child: Text('Tên: Z → A'),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.blue.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${members.length} người',
                        style: const TextStyle(
                          color: Color(0xFF2563EB),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: members.isEmpty
                ? _EmptyState(
                    isSearchEmpty: allMembers.isNotEmpty,
                    onAddTap: () => Navigator.pushNamed(context, AddEditMemberScreen.routeName),
                  )
                : RefreshIndicator(
                    onRefresh: () => context.read<AppNotifier>().reload(),
                    child: ListView.builder(
                      padding: const EdgeInsets.fromLTRB(8, 8, 8, 80),
                      itemCount: members.length,
                      itemBuilder: (context, index) {
                        final member = members[index];
                        return MemberCard(
                          key: ValueKey(member.id),
                          member: member,
                          onTap: () {
                            Navigator.pushNamed(
                              context,
                              MemberDetailScreen.routeName,
                              arguments: member.id,
                            );
                          },
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, AddEditMemberScreen.routeName),
        icon: const Icon(Icons.add),
        label: const Text('Thêm thành viên'),
      ),
    );
  }
}

class _StatsSection extends StatelessWidget {
  final int memberCount;
  final int generationCount;
  final Future<List<Event>> upcomingEventsFuture;

  const _StatsSection({
    required this.memberCount,
    required this.generationCount,
    required this.upcomingEventsFuture,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: _StatCard(icon: Icons.people, label: 'Thành viên', value: '$memberCount'),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _StatCard(icon: Icons.account_tree, label: 'Thế hệ', value: '$generationCount'),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: FutureBuilder<List<Event>>(
              future: upcomingEventsFuture,
              builder: (context, snapshot) {
                final count = snapshot.data?.length ?? 0;
                return _StatCard(
                  icon: Icons.event_available,
                  label: 'Sự kiện (14 ngày)',
                  value: '$count',
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _StatCard({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, size: 22, color: Colors.teal.shade400),
          const SizedBox(height: 6),
          Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          Text(label, style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final bool isSearchEmpty;
  final VoidCallback onAddTap;

  const _EmptyState({required this.isSearchEmpty, required this.onAddTap});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.blue.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isSearchEmpty ? Icons.search_off : Icons.people_outline,
                size: 64,
                color: Colors.blue.shade300,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              isSearchEmpty ? 'Không tìm thấy thành viên phù hợp' : 'Chưa có thành viên',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              isSearchEmpty
                  ? 'Thử lại với từ khóa khác hoặc xóa bộ lọc.'
                  : 'Nhấn nút bên dưới để thêm thành viên đầu tiên vào gia phả.',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
              textAlign: TextAlign.center,
            ),
            if (!isSearchEmpty) ...[
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: onAddTap,
                icon: const Icon(Icons.add),
                label: const Text('Thêm thành viên'),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
