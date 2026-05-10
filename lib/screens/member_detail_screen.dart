import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/member.dart';
import '../providers/members_notifier.dart';
import '../providers/events_notifier.dart';
import '../utils/image_provider_utils.dart';
import '../widgets/app_confirm_dialog.dart';
import 'add_edit_member_screen.dart';
import 'tree_screen.dart';

Future<void> _showDeleteConfirm(
  BuildContext context,
  Member member,
  MembersNotifier members,
) async {
  final childCount = members.getChildrenOf(member.id).length;
  var message = 'Xóa "${member.fullName}"? Bạn có thể hoàn tác sau khi xóa.';
  if (childCount > 0) {
    message += '\n\nThành viên này có $childCount con. Quan hệ Cha/Mẹ của họ sẽ bị xóa.';
  }
  message += '\n\nSự kiện liên quan cũng sẽ bị xóa.';

  final confirm = await showAppConfirmDialog<bool>(
    context: context,
    title: 'Xóa thành viên',
    message: message,
    confirmText: 'Xóa',
    cancelText: 'Hủy',
    destructive: true,
    icon: Icons.delete_outline,
  );
  if (confirm != true || !context.mounted) return;
  try {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => const Center(
        child: Card(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text('Đang xóa...'),
              ],
            ),
          ),
        ),
      ),
    );
    await members.deleteMember(member.id);
    if (context.mounted) {
      Navigator.pop(context); // đóng loading
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Đã xóa thành viên.'),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 2),
          action: SnackBarAction(
            label: 'Hoàn tác',
            textColor: Colors.white,
            onPressed: () async {
              await members.undo();
            },
          ),
        ),
      );
      Navigator.pop(context); // quay lại màn trước
    }
  } catch (e) {
    if (context.mounted) {
      Navigator.pop(context); // đóng loading nếu có
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Lỗi xóa: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}

class MemberDetailScreen extends StatelessWidget {
  static const routeName = '/member-detail';

  final String memberId;

  const MemberDetailScreen({super.key, required this.memberId});

  @override
  Widget build(BuildContext context) {
    final members = Provider.of<MembersNotifier>(context);
    final member = members.getById(memberId);

    if (member == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Chi tiết thành viên'),
        ),
        body: const Center(
          child: Text('Không tìm thấy thành viên.'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chi tiết thành viên'),
        actions: [
          IconButton(
            icon: const Icon(Icons.account_tree),
            tooltip: 'Xem cây gia phả',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => TreeScreen(rootMemberIds: [member.id]),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              Navigator.pushNamed(
                context,
                AddEditMemberScreen.routeName,
                arguments: member,
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () => _showDeleteConfirm(context, member, members),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // Cha, Mẹ ở TRÊN (thế hệ cao) - đường nối xuống người xem
              _ParentsSection(
                member: member,
                membersNotifier: members,
              ),
              Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
                elevation: 3,
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 48,
                        backgroundImage: member.imagePath.isNotEmpty
                            ? getImageProvider(member.imagePath)
                            : null,
                        child: member.imagePath.isEmpty
                            ? Text(
                                member.fullName.isNotEmpty
                                    ? member.fullName[0].toUpperCase()
                                    : '?',
                                style: const TextStyle(fontSize: 36),
                              )
                            : null,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        member.fullName,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${member.birthYear}'
                        '${member.deathYear != null ? ' - ${member.deathYear}' : ''}',
                        style: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.copyWith(color: Colors.grey[700]),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        member.occupation.isNotEmpty
                            ? member.occupation
                            : '—',
                        style: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.copyWith(color: Colors.grey[700]),
                      ),
                      const SizedBox(height: 16),
                      _SpouseChildrenSection(
                        member: member,
                        membersNotifier: members,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              FutureBuilder(
                future: context.read<EventsNotifier>().getEventsForMember(member.id),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const SizedBox.shrink();
                  }
                  final events = snapshot.data ?? [];
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Sự kiện',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(fontWeight: FontWeight.bold),
                              ),
                              IconButton(
                                icon: const Icon(Icons.add),
                                onPressed: () async {
                                  await _showAddEventDialog(context, context.read<EventsNotifier>(), member.id);
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          if (events.isEmpty)
                            const Text(
                              'Chưa có sự kiện nào.',
                              style: TextStyle(color: Colors.grey),
                            )
                          else
                            Column(
                              children: events
                                  .map<Widget>(
                                    (e) => ListTile(
                                      contentPadding: EdgeInsets.zero,
                                      title: Text(e.title),
                                      subtitle: Text(
                                        '${e.date.day.toString().padLeft(2, '0')}/'
                                        '${e.date.month.toString().padLeft(2, '0')}/'
                                        '${e.date.year}',
                                      ),
                                    ),
                                  )
                                  .toList(),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _DetailRow(
                        icon: Icons.wc,
                        label: 'Giới tính',
                        value: member.gender,
                      ),
                      const SizedBox(height: 12),
                      _DetailRow(
                        icon: Icons.cake,
                        label: 'Năm sinh',
                        value: member.birthYear.toString(),
                      ),
                      if (member.deathYear != null) ...[
                        const SizedBox(height: 12),
                        _DetailRow(
                          icon: Icons.auto_awesome,
                          label: 'Năm mất',
                          value: member.deathYear.toString(),
                        ),
                      ],
                      const SizedBox(height: 12),
                      _DetailRow(
                        icon: Icons.family_restroom,
                        label: 'Vai trò',
                        value: member.relationship.label,
                      ),
                      const SizedBox(height: 12),
                      _DetailRow(
                        icon: Icons.work,
                        label: 'Nghề nghiệp',
                        value: member.occupation,
                      ),
                      if (member.notes.isNotEmpty) ...[
                        const SizedBox(height: 20),
                        Text(
                          'Ghi chú',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          member.notes,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> _showAddEventDialog(
  BuildContext context,
  EventsNotifier events,
  String memberId,
) async {
  final titleController = TextEditingController();
  DateTime? selectedDate = DateTime.now();

  await showDialog(
    context: context,
    builder: (ctx) {
      return AlertDialog(
        title: const Text('Thêm sự kiện'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(
                labelText: 'Tiêu đề sự kiện',
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.event),
                const SizedBox(width: 8),
                TextButton(
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: ctx,
                      initialDate: selectedDate ?? DateTime.now(),
                      firstDate: DateTime(1900),
                      lastDate: DateTime(2100),
                    );
                    if (picked != null) {
                      selectedDate = picked;
                    }
                  },
                  child: Text(
                    selectedDate != null
                        ? '${selectedDate!.day.toString().padLeft(2, '0')}/'
                          '${selectedDate!.month.toString().padLeft(2, '0')}/'
                          '${selectedDate!.year}'
                        : 'Chọn ngày',
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (titleController.text.trim().isEmpty || selectedDate == null) {
                return;
              }
              await events.addEventForMember(
                memberId: memberId,
                title: titleController.text.trim(),
                date: selectedDate!,
              );
              // ignore: use_build_context_synchronously
              Navigator.pop(ctx);
            },
            child: const Text('Lưu'),
          ),
        ],
      );
    },
  );
}

/// Cha, Mẹ ở TRÊN người xem - đúng thứ bậc thế hệ
class _ParentsSection extends StatelessWidget {
  final Member member;
  final MembersNotifier membersNotifier;

  const _ParentsSection({
    required this.member,
    required this.membersNotifier,
  });

  @override
  Widget build(BuildContext context) {
    final father = member.fatherId != null
        ? membersNotifier.getById(member.fatherId!)
        : null;
    final mother = member.motherId != null
        ? membersNotifier.getById(member.motherId!)
        : null;

    if (father == null && mother == null) return const SizedBox.shrink();

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: [
            if (father != null)
              _RelationChip(
                label: 'Cha',
                sublabel: 'Bố của ${member.fullName}',
                name: father.fullName,
                onTap: () => _navigateToDetail(context, father.id),
              ),
            if (mother != null)
              _RelationChip(
                label: 'Mẹ',
                sublabel: 'Mẹ của ${member.fullName}',
                name: mother.fullName,
                onTap: () => _navigateToDetail(context, mother.id),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          width: 2,
          height: 20,
          color: Colors.teal.withValues(alpha:0.4),
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  void _navigateToDetail(BuildContext context, String memberId) {
    Navigator.pushNamed(context, MemberDetailScreen.routeName, arguments: memberId);
  }
}

/// Vợ/Chồng, Con - ở dưới người xem
class _SpouseChildrenSection extends StatelessWidget {
  final Member member;
  final MembersNotifier membersNotifier;

  const _SpouseChildrenSection({
    required this.member,
    required this.membersNotifier,
  });

  @override
  Widget build(BuildContext context) {
    final spouse = member.spouseId != null
        ? membersNotifier.getById(member.spouseId!)
        : null;
    final children = membersNotifier.getChildrenOf(member.id);

    final items = <Widget>[];

    if (spouse != null) {
      items.add(_RelationChip(
        label: 'Vợ/Chồng',
        sublabel: null,
        name: spouse.fullName,
        onTap: () => _navigateToDetail(context, spouse.id),
      ));
    }
    for (final c in children) {
      items.add(_RelationChip(
        label: 'Con',
        sublabel: 'Con của ${member.fullName}',
        name: c.fullName,
        onTap: () => _navigateToDetail(context, c.id),
      ));
    }

    if (items.isEmpty) return const SizedBox.shrink();

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: items,
    );
  }

  void _navigateToDetail(BuildContext context, String memberId) {
    Navigator.pushNamed(context, MemberDetailScreen.routeName, arguments: memberId);
  }
}

class _RelationChip extends StatelessWidget {
  final String label;
  final String? sublabel;
  final String name;
  final VoidCallback? onTap;

  const _RelationChip({
    required this.label,
    this.sublabel,
    required this.name,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final chip = Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.teal.withValues(alpha:0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.teal.withValues(alpha:0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$label: $name',
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: Colors.teal,
              fontSize: 13,
            ),
          ),
          if (sublabel != null) ...[
            const SizedBox(height: 2),
            Text(
              sublabel!,
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey[600],
              ),
            ),
          ],
        ],
      ),
    );
    if (onTap != null) {
      return GestureDetector(
        onTap: onTap,
        child: chip,
      );
    }
    return chip;
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: Colors.teal),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
        Text(
          value,
          style: Theme.of(context)
              .textTheme
              .bodyMedium
              ?.copyWith(fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}

