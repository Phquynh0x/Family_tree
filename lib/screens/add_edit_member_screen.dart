import 'dart:async';

import 'package:flutter/material.dart';

import '../utils/image_provider_utils.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../models/member.dart';
import '../models/member_relationship.dart';
import '../utils/image_storage.dart';
import '../providers/members_notifier.dart';

class AddEditMemberScreen extends StatefulWidget {
  static const routeName = '/add-edit-member';

  final Member? member;

  const AddEditMemberScreen({super.key, this.member});

  @override
  State<AddEditMemberScreen> createState() => _AddEditMemberScreenState();
}

class _AddEditMemberScreenState extends State<AddEditMemberScreen> {
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();

  late TextEditingController _fullNameController;
  late TextEditingController _birthYearController;
  late TextEditingController _deathYearController;
  late TextEditingController _occupationController;
  late TextEditingController _notesController;

  String _selectedGender = 'Nam';
  MemberRelationship _selectedRelationship = MemberRelationship.cha;
  String? _selectedFatherId;
  String? _selectedMotherId;
  String? _selectedSpouseId;
  List<String> _selectedChildIds = [];
  String? _imagePath;
  bool _isSaving = false;
  Timer? _autoSaveTimer;

  @override
  void initState() {
    super.initState();
    final member = widget.member;
    _fullNameController =
        TextEditingController(text: member?.fullName ?? '');
    _birthYearController =
        TextEditingController(text: member != null ? member.birthYear.toString() : '');
    _deathYearController =
        TextEditingController(text: member?.deathYear?.toString() ?? '');
    _occupationController =
        TextEditingController(text: member?.occupation ?? '');
    _notesController = TextEditingController(text: member?.notes ?? '');
    _selectedGender = member?.gender ?? 'Nam';
    _selectedRelationship = member?.relationship ?? MemberRelationship.cha;
    _selectedFatherId = member?.fatherId;
    _selectedMotherId = member?.motherId;
    _selectedSpouseId = member?.spouseId;
    _selectedChildIds = member != null
        ? Provider.of<MembersNotifier>(context, listen: false)
            .getChildrenOf(member.id)
            .map((m) => m.id)
            .toList()
        : [];
    _imagePath = member?.imagePath;
    if (widget.member != null) {
      _fullNameController.addListener(_scheduleAutoSave);
      _birthYearController.addListener(_scheduleAutoSave);
      _deathYearController.addListener(_scheduleAutoSave);
      _occupationController.addListener(_scheduleAutoSave);
      _notesController.addListener(_scheduleAutoSave);
    }
  }

  void _scheduleAutoSave() {
    if (widget.member == null || _isSaving) return;
    _autoSaveTimer?.cancel();
    _autoSaveTimer = Timer(const Duration(seconds: 2), () {
      if (!mounted || widget.member == null || _isSaving) return;
      _performSave(popOnSuccess: false);
    });
  }

  @override
  void dispose() {
    _autoSaveTimer?.cancel();
    if (widget.member != null) {
      _fullNameController.removeListener(_scheduleAutoSave);
      _birthYearController.removeListener(_scheduleAutoSave);
      _deathYearController.removeListener(_scheduleAutoSave);
      _occupationController.removeListener(_scheduleAutoSave);
      _notesController.removeListener(_scheduleAutoSave);
    }
    _fullNameController.dispose();
    _birthYearController.dispose();
    _deathYearController.dispose();
    _occupationController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _updateChildrenParents(
    MembersNotifier service, {
    required String parentId,
    required String parentGender,
    required String? spouseId,
    required List<String> childIds,
  }) async {
    final spouse = spouseId != null ? service.getById(spouseId) : null;
    final currentChildren = service.getChildrenOf(parentId);
    if (spouse != null) {
      for (final c in service.getChildrenOf(spouseId!)) {
        if (!currentChildren.any((x) => x.id == c.id)) currentChildren.add(c);
      }
    }
    for (final child in currentChildren) {
      if (!childIds.contains(child.id)) {
        final newFatherId = (child.fatherId == parentId || child.fatherId == spouseId) ? null : child.fatherId;
        final newMotherId = (child.motherId == parentId || child.motherId == spouseId) ? null : child.motherId;
        final res = await service.updateMemberResult(child.copyWith(fatherId: newFatherId, motherId: newMotherId));
        if (res.isFailure && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(res.errorOrNull!.join('\n')), backgroundColor: Colors.red.shade700),
          );
          return;
        }
      }
    }
    for (final childId in childIds) {
      final child = service.getById(childId);
      if (child == null) continue;
      final newFatherId = parentGender == 'Nam'
          ? parentId
          : (spouse != null && spouse.gender == 'Nam' ? spouseId : child.fatherId);
      final newMotherId = parentGender == 'Nữ'
          ? parentId
          : (spouse != null && spouse.gender == 'Nữ' ? spouseId : child.motherId);
      final res = await service.updateMemberResult(child.copyWith(fatherId: newFatherId, motherId: newMotherId));
      if (res.isFailure && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(res.errorOrNull!.join('\n')), backgroundColor: Colors.red.shade700),
        );
        return;
      }
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    final picked = await _picker.pickImage(
      source: source,
      maxWidth: 800,
      imageQuality: 85,
    );
    if (picked != null) {
      setState(() {
        _imagePath = picked.path;
      });
      _scheduleAutoSave();
    }
  }

  Future<void> _save() async => _performSave(popOnSuccess: true);

  Future<void> _performSave({required bool popOnSuccess}) async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isSaving = true);

    final birthYear = int.parse(_birthYearController.text.trim());
    int? deathYear;
    if (_deathYearController.text.trim().isNotEmpty) {
      deathYear = int.tryParse(_deathYearController.text.trim());
    }

    final service = Provider.of<MembersNotifier>(context, listen: false);

    try {
      if (widget.member == null) {
        final newId = DateTime.now().millisecondsSinceEpoch.toString();
        String imagePath = '';
        if (_imagePath != null &&
            _imagePath!.isNotEmpty &&
            ImageStorage.isLocalPath(_imagePath)) {
          imagePath = await ImageStorage.saveImage(_imagePath!, newId) ?? '';
        } else if (_imagePath != null && _imagePath!.isNotEmpty) {
          imagePath = _imagePath!; // URL (seed) giữ nguyên
        }
        final newMember = Member(
          id: newId,
          fullName: _fullNameController.text.trim(),
          birthYear: birthYear,
          deathYear: deathYear,
          gender: _selectedGender,
          occupation: _occupationController.text.trim(),
          relationship: _selectedRelationship,
          imagePath: imagePath,
          notes: _notesController.text.trim(),
          fatherId: _selectedFatherId,
          motherId: _selectedMotherId,
          spouseId: _selectedSpouseId,
        );
        final addResult = await service.addMemberResult(newMember);
        if (addResult.isFailure) {
          if (mounted) {
            setState(() => _isSaving = false);
            showDialog(
              context: context,
              builder: (ctx) => AlertDialog(
                title: const Text('Lỗi quan hệ'),
                content: Text(addResult.errorOrNull!.join('\n')),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Đã hiểu'),
                  ),
                ],
              ),
            );
          }
          return;
        }
        await _updateChildrenParents(
          service,
          parentId: newId,
          parentGender: _selectedGender,
          spouseId: _selectedSpouseId,
          childIds: _selectedChildIds,
        );
      } else {
        String imagePath = _imagePath ?? '';
        if (_imagePath != null &&
            _imagePath!.isNotEmpty &&
            ImageStorage.isLocalPath(_imagePath)) {
          imagePath = await ImageStorage.saveImage(
                _imagePath!,
                widget.member!.id,
              ) ??
              _imagePath!;
        }
        final updated = widget.member!.copyWith(
          fullName: _fullNameController.text.trim(),
          birthYear: birthYear,
          deathYear: deathYear,
          gender: _selectedGender,
          occupation: _occupationController.text.trim(),
          relationship: _selectedRelationship,
          imagePath: imagePath,
          notes: _notesController.text.trim(),
          fatherId: _selectedFatherId,
          motherId: _selectedMotherId,
          spouseId: _selectedSpouseId,
        );
        final updateResult = await service.updateMemberResult(updated);
        if (updateResult.isFailure) {
          if (mounted) {
            setState(() => _isSaving = false);
            showDialog(
              context: context,
              builder: (ctx) => AlertDialog(
                title: const Text('Lỗi quan hệ'),
                content: Text(updateResult.errorOrNull!.join('\n')),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Đã hiểu'),
                  ),
                ],
              ),
            );
          }
          return;
        }
        await _updateChildrenParents(
          service,
          parentId: widget.member!.id,
          parentGender: _selectedGender,
          spouseId: _selectedSpouseId,
          childIds: _selectedChildIds,
        );
      }
      if (mounted) {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white, size: 20),
                const SizedBox(width: 8),
                Text(widget.member != null ? 'Đã lưu thay đổi.' : 'Đã thêm thành viên.'),
              ],
            ),
            backgroundColor: Colors.green.shade700,
            duration: popOnSuccess ? const Duration(seconds: 4) : const Duration(seconds: 2),
          ),
        );
        if (popOnSuccess) Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi: ${e.toString()}'),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.member != null;
    final service = context.watch<MembersNotifier>();
    final members = service.members;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Sửa thành viên' : 'Thêm thành viên'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Form(
                    key: _formKey,
                    child: Column(
                  children: [
                    Column(
                      children: [
                        CircleAvatar(
                          radius: 40,
                          backgroundImage: _imagePath != null &&
                                  _imagePath!.isNotEmpty
                              ? getImageProvider(_imagePath!)
                              : null,
                          child: _imagePath == null || _imagePath!.isEmpty
                              ? const Icon(Icons.person, size: 40)
                              : null,
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            OutlinedButton.icon(
                              onPressed: () => _pickImage(ImageSource.gallery),
                              icon: const Icon(Icons.photo),
                              label: const Text('Chọn từ album'),
                            ),
                            const SizedBox(width: 8),
                            OutlinedButton.icon(
                              onPressed: () => _pickImage(ImageSource.camera),
                              icon: const Icon(Icons.camera_alt),
                              label: const Text('Chụp ảnh'),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _fullNameController,
                      decoration: const InputDecoration(
                        labelText: 'Họ và tên',
                        prefixIcon: Icon(Icons.person),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Vui lòng nhập họ tên';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _birthYearController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Năm sinh',
                              prefixIcon: Icon(Icons.cake),
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Bắt buộc';
                              }
                              final year = int.tryParse(value.trim());
                              if (year == null) {
                                return 'Năm không hợp lệ';
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: _deathYearController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Năm mất (nếu có)',
                              prefixIcon: Icon(Icons.auto_awesome),
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return null;
                              }
                              final year = int.tryParse(value.trim());
                              if (year == null) {
                                return 'Năm không hợp lệ';
                              }
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedGender,
                      items: const [
                        DropdownMenuItem(
                          value: 'Nam',
                          child: Text('Nam'),
                        ),
                        DropdownMenuItem(
                          value: 'Nữ',
                          child: Text('Nữ'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            _selectedGender = value;
                          });
                          _scheduleAutoSave();
                        }
                      },
                      decoration: const InputDecoration(
                        labelText: 'Giới tính',
                        prefixIcon: Icon(Icons.wc),
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<MemberRelationship>(
                      initialValue: _selectedRelationship,
                      items: MemberRelationship.formOptions
                          .map((r) => DropdownMenuItem(
                                value: r,
                                child: Text(r.label),
                              ))
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            _selectedRelationship = value;
                          });
                          _scheduleAutoSave();
                        }
                      },
                      decoration: const InputDecoration(
                        labelText: 'Vai trò trong gia đình',
                        hintText: 'Cha/Mẹ/Con/Vợ chồng',
                        prefixIcon: Icon(Icons.family_restroom),
                      ),
                    ),
                    if (_selectedRelationship == MemberRelationship.con)
                      Padding(
                        padding: const EdgeInsets.only(top: 4, bottom: 8),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Chọn Cha và Mẹ bên dưới để xác định con của ai.',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.teal.shade700,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ),
                      ),
                    if (members.isEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Text(
                          'Thêm thành viên khác trước để chọn Cha/Mẹ/Vợ chồng.',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.orange.shade800,
                          ),
                        ),
                      ),
                    const SizedBox(height: 16),
                    // === Quan hệ gia đình - sắp xếp rõ ràng ===
                    Text(
                      'Quan hệ gia đình',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Colors.teal.shade800,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      isEditing
                          ? 'Cha, Mẹ, Vợ/Chồng của "${widget.member!.fullName}"'
                          : 'Cha, Mẹ, Vợ/Chồng của người đang thêm',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String?>(
                      initialValue: _selectedFatherId,
                      items: [
                        const DropdownMenuItem(
                          value: null,
                          child: Text('— Không rõ / Bỏ trống —'),
                        ),
                        ...members
                            .where((m) =>
                                m.id != widget.member?.id && m.gender == 'Nam')
                            .map(
                              (m) => DropdownMenuItem(
                                value: m.id,
                                child: Text('${m.fullName} (Nam)'),
                              ),
                            ),
                      ],
                      onChanged: (value) {
                        setState(() {
                          _selectedFatherId = value;
                          if (value != null) {
                            final father = service.getById(value);
                            final spouseId = father?.spouseId;
                            if (spouseId != null) {
                              final spouse = service.getById(spouseId);
                              if (spouse != null && spouse.gender == 'Nữ') {
                                _selectedMotherId = spouseId;
                              }
                            }
                          }
                        });
                        _scheduleAutoSave();
                      },
                      decoration: InputDecoration(
                        labelText: isEditing
                            ? 'Cha (bố của ${widget.member!.fullName})'
                            : 'Cha (bố của người đang thêm)',
                        hintText: 'Chọn người là bố',
                        prefixIcon: const Icon(Icons.male),
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String?>(
                      initialValue: _selectedMotherId,
                      items: [
                        const DropdownMenuItem(
                          value: null,
                          child: Text('— Không rõ / Bỏ trống —'),
                        ),
                        ...members
                            .where((m) =>
                                m.id != widget.member?.id && m.gender == 'Nữ')
                            .map(
                              (m) => DropdownMenuItem(
                                value: m.id,
                                child: Text('${m.fullName} (Nữ)'),
                              ),
                            ),
                      ],
                      onChanged: (value) {
                        setState(() {
                          _selectedMotherId = value;
                          if (value != null) {
                            final mother = service.getById(value);
                            final spouseId = mother?.spouseId;
                            if (spouseId != null) {
                              final spouse = service.getById(spouseId);
                              if (spouse != null && spouse.gender == 'Nam') {
                                _selectedFatherId = spouseId;
                              }
                            }
                          }
                        });
                        _scheduleAutoSave();
                      },
                      decoration: InputDecoration(
                        labelText: isEditing
                            ? 'Mẹ (mẹ của ${widget.member!.fullName})'
                            : 'Mẹ (mẹ của người đang thêm)',
                        hintText: 'Chọn người là mẹ',
                        prefixIcon: const Icon(Icons.female),
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String?>(
                      initialValue: _selectedSpouseId,
                      items: [
                        const DropdownMenuItem(
                          value: null,
                          child: Text('Không có'),
                        ),
                        ...members
                            .where((m) => m.id != widget.member?.id)
                            .map(
                              (m) => DropdownMenuItem(
                                value: m.id,
                                child: Text('${m.fullName} (${m.gender})'),
                              ),
                            ),
                      ],
                      onChanged: (value) {
                        setState(() {
                          _selectedSpouseId = value;
                        });
                        _scheduleAutoSave();
                      },
                      decoration: InputDecoration(
                        labelText: isEditing
                            ? 'Vợ/Chồng của ${widget.member!.fullName}'
                            : 'Vợ/Chồng của người đang thêm',
                        prefixIcon: const Icon(Icons.favorite),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Con (chọn những người là con của người này)',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: Colors.teal.shade800,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: members
                          .where((m) => m.id != widget.member?.id)
                          .map((m) {
                        final isSelected = _selectedChildIds.contains(m.id);
                        return FilterChip(
                          label: Text('${m.fullName} (${m.gender})'),
                          selected: isSelected,
                          onSelected: (selected) {
                            setState(() {
                              if (selected) {
                                _selectedChildIds.add(m.id);
                              } else {
                                _selectedChildIds.remove(m.id);
                              }
                            });
                            _scheduleAutoSave();
                          },
                        );
                      }).toList(),
                    ),
                    if (members.where((m) => m.id != widget.member?.id).isEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          'Chưa có thành viên khác để chọn làm Con.',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _occupationController,
                      decoration: const InputDecoration(
                        labelText: 'Nghề nghiệp',
                        prefixIcon: Icon(Icons.work),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _notesController,
                      decoration: const InputDecoration(
                        labelText: 'Tiểu sử / Ghi chú',
                        prefixIcon: Icon(Icons.notes),
                      ),
                      maxLines: 3,
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              Navigator.pop(context);
                            },
                            child: const Text('Hủy'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _isSaving ? null : _save,
                            child: _isSaving
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  )
                                : Text(isEditing ? 'Lưu thay đổi' : 'Lưu'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

