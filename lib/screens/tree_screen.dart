import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:share_plus/share_plus.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../utils/image_provider_utils.dart';
import 'package:provider/provider.dart';

import '../models/member.dart';
import '../providers/members_notifier.dart';
import '../providers/app_notifier.dart';
import 'member_detail_screen.dart';

void _navigateToDetail(BuildContext context, String memberId) {
  Navigator.pushNamed(context, MemberDetailScreen.routeName, arguments: memberId);
}

class TreeScreen extends StatefulWidget {
  final List<String> rootMemberIds;

  const TreeScreen({super.key, required this.rootMemberIds});

  @override
  State<TreeScreen> createState() => _TreeScreenState();
}

class _TreeScreenState extends State<TreeScreen> {
  /// Mặc định bật "Cả tổ tiên" để ông bà luôn ở trên, con cháu ở dưới
  bool _showAncestors = true;
  final GlobalKey _repaintKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final membersNotifier = context.read<MembersNotifier>();
    final members = context.select<MembersNotifier, List<Member>>((s) => s.members);
    if (widget.rootMemberIds.isEmpty) {
      return const Scaffold(
        body: Center(child: Text('Chưa có thành viên')),
      );
    }
    if (members.isEmpty) {
      return const Scaffold(
        body: Center(child: Text('Đang tải...')),
      );
    }

    final roots = widget.rootMemberIds
        .map((id) => membersNotifier.getById(id))
        .whereType<Member>()
        .map((m) => _showAncestors ? _findTopAncestor(membersNotifier, m) : m)
        .toSet()
        .toList();
    if (roots.isEmpty) {
      return const Scaffold(
        body: Center(child: Text('Không tìm thấy thành viên')),
      );
    }

    final root = roots.first;
    final hasAncestors = roots.length != 1;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F3F0),
      appBar: AppBar(
        title: const Text('Cây gia phả'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline),
            tooltip: 'Hướng dẫn',
            onPressed: () => _showTreeHelp(context),
          ),
          IconButton(
            icon: const Icon(Icons.picture_as_pdf),
            tooltip: 'Xuất PDF gia phả',
            onPressed: () => _exportTreeAsPdf(context),
          ),
          IconButton(
            icon: const Icon(Icons.image),
            tooltip: 'Xuất cây gia phả ra ảnh',
            onPressed: () => _exportTreeAsImage(context),
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Làm mới cây (sau khi sửa Cha/Mẹ/Con)',
            onPressed: () => context.read<AppNotifier>().reload(),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _showAncestors ? 'Cả tổ tiên' : 'Chỉ hậu duệ',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                ),
                Switch(
                  value: _showAncestors,
                  onChanged: (v) => setState(() => _showAncestors = v),
                ),
              ],
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Chạm 2 ngón thu nhỏ/phóng to để xem toàn cảnh. Nút − thu gọn nhánh, + mở rộng.',
                  style: TextStyle(
                    color: const Color(0xFF8B7355).withValues(alpha:0.8),
                    fontSize: 12,
                  ),
                ),
                if (_showAncestors && !hasAncestors) ...[
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: () => _navigateToDetail(context, root.id),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            const Color(0xFF8B7355).withValues(alpha:0.1),
                            const Color(0xFF8B7355).withValues(alpha:0.05),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: const Color(0xFF8B7355).withValues(alpha:0.3)),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.info_outline,
                              size: 20, color: const Color(0xFF8B7355)),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${root.fullName} đang là gốc cây',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF5D4E3D),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Chạm vào đây hoặc thẻ bên dưới để sửa, thêm Cha/Mẹ, Con.',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: const Color(0xFF8B7355).withValues(alpha:0.9),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return InteractiveViewer(
                  minScale: 0.2,
                  maxScale: 3.0,
                  constrained: false,
                  child: RepaintBoundary(
                    key: _repaintKey,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minWidth: constraints.maxWidth,
                        minHeight: constraints.maxHeight,
                      ),
                      child: Container(
                        padding: const EdgeInsets.all(28),
                        color: const Color(0xFFF5F3F0),
                        child: Center(
                          child: _FamilyTreeWidget(
                            service: membersNotifier,
                            root: root,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _exportTreeAsPdf(BuildContext context) async {
    try {
      final boundary = _repaintKey.currentContext?.findRenderObject()
          as RenderRepaintBoundary?;
      if (boundary == null) return;
      final image = await boundary.toImage(pixelRatio: 2.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return;
      final pngBytes = byteData.buffer.asUint8List();

      final pdf = pw.Document();
      final pageFormat = PdfPageFormat.a4;
      pdf.addPage(
        pw.Page(
          pageFormat: pageFormat,
          build: (pw.Context ctx) {
            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [
                pw.Text(
                  'Cây gia phả',
                  style: pw.TextStyle(
                    fontSize: 24,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 12),
                pw.Expanded(
                  child: pw.Center(
                    child: pw.Image(
                      pw.MemoryImage(pngBytes),
                      fit: pw.BoxFit.contain,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      );

      final fileName =
          'giapha_${DateTime.now().millisecondsSinceEpoch}.pdf';
      await Printing.sharePdf(
        bytes: await pdf.save(),
        filename: fileName,
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Đã xuất PDF. Chọn nơi lưu (Drive, Files...)'),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi xuất PDF: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _exportTreeAsImage(BuildContext context) async {
    try {
      final boundary = _repaintKey.currentContext?.findRenderObject()
          as RenderRepaintBoundary?;
      if (boundary == null) return;
      final image = await boundary.toImage(pixelRatio: 2.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return;
      final pngBytes = byteData.buffer.asUint8List();
      final fileName =
          'cay_giapha_${DateTime.now().millisecondsSinceEpoch}.png';
      await Share.shareXFiles(
        [
          XFile.fromData(
            pngBytes,
            mimeType: 'image/png',
            name: fileName,
          ),
        ],
        fileNameOverrides: [fileName],
        text: 'Cây gia phả - Xuất từ ứng dụng Gia Phả',
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Đã xuất ảnh. Chọn nơi lưu (Drive, Ảnh...)'),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi xuất ảnh: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showTreeHelp(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cách sắp xếp cây gia phả'),
        content: const SingleChildScrollView(
          child: Text(
            '• Gốc cây: Người KHÔNG có Cha và Mẹ (ông bà, tổ tiên)\n\n'
            '• Con hiển thị BÊN DƯỚI cha mẹ\n\n'
            '• Để thêm Con: Vào Chi tiết của người CON → Sửa → Chọn Cha và Mẹ\n\n'
            '• Để thêm Cha/Mẹ: Vào Chi tiết của người đó → Sửa → Chọn Cha và Mẹ\n\n'
            '• Sau khi sửa, nhấn ⟳ để cây cập nhật.\n\n'
            '• Nút − : Thu gọn con cháu (ẩn nhánh). Nút + : Mở rộng lại.\n\n'
            '• Chạm 2 ngón: Thu nhỏ để xem toàn cảnh, phóng to để xem chi tiết.',
            style: TextStyle(fontSize: 14),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Đã hiểu'),
          ),
        ],
      ),
    );
  }

  Member _findTopAncestor(MembersNotifier service, Member m) {
    final visited = <String>{};
    Member? current = m;
    while (current != null) {
      if (visited.contains(current.id)) break;
      visited.add(current.id);
      final parents = service.getParentsOf(current);
      if (parents.isEmpty) return current;
      current = parents.first;
    }
    return m;
  }
}

/// Cây gia phả - xây theo thế hệ, hỗ trợ +/- thu gọn/mở rộng nhánh
class _FamilyTreeWidget extends StatefulWidget {
  final MembersNotifier service;
  final Member root;

  const _FamilyTreeWidget({
    required this.service,
    required this.root,
  });

  @override
  State<_FamilyTreeWidget> createState() => _FamilyTreeWidgetState();
}

class _FamilyTreeWidgetState extends State<_FamilyTreeWidget> {
  /// ID của người có con bị thu gọn (ẩn con cháu)
  final Set<String> _collapsedIds = {};

  MembersNotifier get service => widget.service;
  Member get root => widget.root;

  void _toggleCollapse(String memberId) {
    setState(() {
      if (_collapsedIds.contains(memberId)) {
        _collapsedIds.remove(memberId);
      } else {
        _collapsedIds.add(memberId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final rootCouple = _Couple(member: root, spouse: service.getSpouseOf(root));
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          margin: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                const Color(0xFFC9A962).withValues(alpha:0.25),
                const Color(0xFF8B7355).withValues(alpha:0.15),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: const Color(0xFFC9A962).withValues(alpha:0.5),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFC9A962).withValues(alpha:0.15),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.auto_awesome, size: 16, color: const Color(0xFF8B6B2E)),
              const SizedBox(width: 8),
              Text(
                'Gốc cây (thế hệ trên cùng)',
                style: TextStyle(
                  fontSize: 12,
                  color: const Color(0xFF5D4E3D),
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.4,
                ),
              ),
            ],
          ),
        ),
        _FamilyBranch(
          service: service,
          couple: rootCouple,
          generationIndex: 0,
          collapsedIds: _collapsedIds,
          onToggleCollapse: _toggleCollapse,
        ),
      ],
    );
  }
}

// Màu đường nối - tông ấm gợi nhớ cây gia phả
const _lineColor = Color(0xFFB8A99A);
const _lineW = 2.5;

String _getGenerationLabel(int index) {
  if (index == 0) return 'Gốc cây';
  if (index == 1) return 'Thế hệ 2 (con)';
  if (index == 2) return 'Thế hệ 3 (cháu)';
  if (index == 3) return 'Thế hệ 4 (chắt)';
  return 'Thế hệ ${index + 1}';
}

/// Một nhánh gia đình: cặp vợ chồng + đường nối + con (mỗi gia đình 1 cột riêng)
class _FamilyBranch extends StatelessWidget {
  final MembersNotifier service;
  final _Couple couple;
  final int generationIndex;
  final Set<String> collapsedIds;
  final void Function(String memberId) onToggleCollapse;

  const _FamilyBranch({
    required this.service,
    required this.couple,
    required this.generationIndex,
    required this.collapsedIds,
    required this.onToggleCollapse,
  });

  /// Đường nối: ngang dài (span con), dọc xuống mỗi con ngắn
  Widget _buildConnectorWithChildren(BuildContext context, List<Widget> childBranches) {
    if (childBranches.isEmpty) return const SizedBox.shrink();
    return IntrinsicWidth(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: _lineW,
              height: 10,
              decoration: BoxDecoration(
                color: _lineColor,
                borderRadius: BorderRadius.circular(_lineW / 2),
              ),
            ),
          ),
          Container(
            height: _lineW,
            decoration: BoxDecoration(
              color: _lineColor,
              borderRadius: BorderRadius.circular(_lineW / 2),
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: childBranches.map((child) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: _lineW,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _lineColor,
                      borderRadius: BorderRadius.circular(_lineW / 2),
                    ),
                  ),
                  child,
                ],
              );
            }).toList(),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFF8B7355).withValues(alpha:0.12),
                      const Color(0xFF8B7355).withValues(alpha:0.06),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: const Color(0xFF8B7355).withValues(alpha:0.2),
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.account_tree, size: 14, color: const Color(0xFF8B7355).withValues(alpha:0.8)),
                    const SizedBox(width: 6),
                    Text(
                      _getGenerationLabel(generationIndex + 1),
                      style: TextStyle(
                        fontSize: 11,
                        color: const Color(0xFF5D4E3D),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Member> _getChildrenOfCouple(_Couple c) {
    final fromMe = service.getChildrenOf(c.member.id);
    final fromSpouse = c.spouse != null ? service.getChildrenOf(c.spouse!.id) : <Member>[];
    final ids = <String>{};
    return [...fromMe, ...fromSpouse].where((m) => ids.add(m.id)).toList();
  }

  @override
  Widget build(BuildContext context) {
    final children = _getChildrenOfCouple(couple);
    final hasChildren = children.isNotEmpty;
    final childBranches = hasChildren && !collapsedIds.contains(couple.member.id)
        ? _buildChildBranches(context, children)
        : <Widget>[];

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        _buildCoupleRow(context),
        if (hasChildren) ...[
          const SizedBox(height: 6),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 350),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            child: collapsedIds.contains(couple.member.id)
                ? Column(
                    key: const ValueKey('collapsed'),
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Center(
                        child: Container(
                          width: _lineW,
                          height: 14,
                          decoration: BoxDecoration(
                            color: _lineColor,
                            borderRadius: BorderRadius.circular(_lineW / 2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      _CollapsedGroupCard(
                        count: children.length + children.fold<int>(0, (s, m) => s + service.countDescendants(m.id)),
                        parentName: couple.member.fullName,
                        onExpand: () => onToggleCollapse(couple.member.id),
                      ),
                    ],
                  )
                : KeyedSubtree(
                    key: const ValueKey('expanded'),
                    child: _buildConnectorWithChildren(context, childBranches),
                  ),
          ),
        ],
      ],
    );
  }

  Widget _buildCoupleRow(BuildContext context) {
    final hasChildren = _getChildrenOfCouple(couple).isNotEmpty;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _PersonCard(
          member: couple.member,
          onTap: () => _navigateToDetail(context, couple.member.id),
          hasChildren: hasChildren,
          isCollapsed: collapsedIds.contains(couple.member.id),
          onToggleCollapse: () => onToggleCollapse(couple.member.id),
        ),
        if (couple.spouse != null) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.pink.shade100,
                    Colors.pink.shade50,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.pink.shade300, width: 1.5),
                boxShadow: [
                  BoxShadow(
                    color: Colors.pink.withValues(alpha:0.2),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Icon(Icons.favorite, color: Colors.pink.shade500, size: 18),
            ),
          ),
          _PersonCard(
            member: couple.spouse!,
            onTap: () => _navigateToDetail(context, couple.spouse!.id),
            hasChildren: false,
            isCollapsed: false,
            onToggleCollapse: () {},
          ),
        ],
      ],
    );
  }

  List<Widget> _buildChildBranches(BuildContext context, List<Member> children) {
    if (generationIndex >= 8) return []; // Giới hạn độ sâu
    final visited = <String>{};
    final branches = <Widget>[];
    for (final m in children) {
      if (visited.contains(m.id)) continue;
      visited.add(m.id);
      final spouse = service.getSpouseOf(m);
      if (spouse != null) visited.add(spouse.id);
      branches.add(
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: _FamilyBranch(
            service: service,
            couple: _Couple(member: m, spouse: spouse),
            generationIndex: generationIndex + 1,
            collapsedIds: collapsedIds,
            onToggleCollapse: onToggleCollapse,
          ),
        ),
      );
    }
    return branches;
  }

  void _navigateToDetail(BuildContext context, String memberId) {
    Navigator.pushNamed(context, MemberDetailScreen.routeName, arguments: memberId);
  }
}

class _Couple {
  final Member member;
  final Member? spouse;
  _Couple({required this.member, this.spouse});
}

/// Thẻ nhóm thu gọn - hiển thị "X người" với nút + để mở rộng
class _CollapsedGroupCard extends StatelessWidget {
  final int count;
  final String parentName;
  final VoidCallback onExpand;

  const _CollapsedGroupCard({
    required this.count,
    required this.parentName,
    required this.onExpand,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onExpand,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              const Color(0xFF8B7355).withValues(alpha:0.15),
              const Color(0xFF8B7355).withValues(alpha:0.08),
              const Color(0xFFC9A962).withValues(alpha:0.06),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            stops: const [0.0, 0.6, 1.0],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: const Color(0xFF8B7355).withValues(alpha:0.4),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF8B7355).withValues(alpha:0.1),
              blurRadius: 14,
              offset: const Offset(0, 4),
              spreadRadius: -2,
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFF8B7355).withValues(alpha:0.2),
                    const Color(0xFF8B7355).withValues(alpha:0.1),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: const Color(0xFF8B7355).withValues(alpha:0.3),
                  width: 1,
                ),
              ),
              child: Icon(Icons.group, color: const Color(0xFF5D4E3D), size: 24),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$count người',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF5D4E3D),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Con cháu của $parentName',
                  style: TextStyle(
                    fontSize: 11,
                    color: const Color(0xFF8B7355).withValues(alpha:0.9),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 12),
            Material(
              color: const Color(0xFF8B7355).withValues(alpha:0.2),
              borderRadius: BorderRadius.circular(24),
              child: InkWell(
                onTap: onExpand,
                borderRadius: BorderRadius.circular(24),
                child: const Padding(
                  padding: EdgeInsets.all(8),
                  child: Icon(Icons.add, color: Color(0xFF5D4E3D), size: 20),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PersonCard extends StatelessWidget {
  final Member member;
  final VoidCallback? onTap;
  final bool hasChildren;
  final bool isCollapsed;
  final VoidCallback onToggleCollapse;

  const _PersonCard({
    required this.member,
    this.onTap,
    this.hasChildren = false,
    this.isCollapsed = false,
    required this.onToggleCollapse,
  });

  Color get _accentColor =>
      member.gender == 'Nữ' ? const Color(0xFFE8B4B8) : const Color(0xFFB4C8E8);

  Color get _accentBorder =>
      member.gender == 'Nữ' ? const Color(0xFFE8A0A8) : const Color(0xFFA0B8E8);

  @override
  Widget build(BuildContext context) {
    final content = Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _accentBorder.withValues(alpha:0.5), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF8B7355).withValues(alpha:0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: _accentBorder, width: 2),
              boxShadow: [
                BoxShadow(
                  color: _accentColor.withValues(alpha:0.3),
                  blurRadius: 6,
                ),
              ],
            ),
            child: CircleAvatar(
              radius: 22,
              backgroundImage: getImageProvider(member.imagePath),
              backgroundColor: _accentColor.withValues(alpha:0.4),
              child: member.imagePath.isEmpty
                  ? Text(
                      member.fullName.isNotEmpty
                          ? member.fullName[0].toUpperCase()
                          : '?',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: _accentBorder,
                        fontSize: 16,
                      ),
                    )
                  : null,
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 95,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  member.fullName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF3D3A36),
                    height: 1.25,
                  ),
                ),
                if (member.birthYear > 0) ...[
                  const SizedBox(height: 2),
                  Text(
                    'Sinh ${member.birthYear}',
                    style: TextStyle(
                      fontSize: 11,
                      color: const Color(0xFF8B7355).withValues(alpha:0.9),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (hasChildren) ...[
            const SizedBox(width: 8),
            Material(
              color: isCollapsed
                  ? const Color(0xFF8B7355).withValues(alpha:0.15)
                  : Colors.grey.shade100,
              borderRadius: BorderRadius.circular(20),
              child: InkWell(
                onTap: onToggleCollapse,
                borderRadius: BorderRadius.circular(20),
                child: Padding(
                  padding: const EdgeInsets.all(6),
                  child: Icon(
                    isCollapsed ? Icons.add : Icons.remove,
                    size: 18,
                    color: isCollapsed
                        ? const Color(0xFF8B7355)
                        : Colors.grey.shade700,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
    if (onTap != null) {
      return GestureDetector(
        onTap: onTap,
        child: content,
      );
    }
    return content;
  }
}
