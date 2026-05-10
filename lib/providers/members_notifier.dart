import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../models/member.dart';
import '../data/seed_data.dart';
import '../utils/app_exceptions.dart';
import '../utils/result.dart' show Failure, Result, Success, Unit;
import '../utils/image_storage.dart';
import '../repositories/member_repository.dart';
import '../services/event_service.dart';
import '../services/backup_service.dart';
import '../services/family_tree_query.dart';
import '../services/member_validator.dart';

/// Provider cho thành viên: members, CRUD, cây gia phả, backup, seed, undo/redo.
class MembersNotifier extends ChangeNotifier {
  final MemberRepository _repo;
  final EventService _eventService;
  final BackupService _backupService;

  final List<Member> _members = [];
  Map<String, Member> _memberById = {};

  final List<String> _undoStack = [];
  final List<String> _redoStack = [];
  static const int _maxUndoSteps = 50;

  VoidCallback? onDataChanged;

  MembersNotifier({
    required MemberRepository repo,
    required EventService eventService,
    required BackupService backupService,
  })  : _repo = repo,
        _eventService = eventService,
        _backupService = backupService;

  List<Member> get members => List.unmodifiable(_members);
  Member? getById(String id) => _memberById[id];

  bool get canUndo => _undoStack.isNotEmpty;
  bool get canRedo => _redoStack.isNotEmpty;

  Future<void> load() async {
    final loaded = await _repo.getAllMembers();
    if (loaded.isEmpty) {
      await _seedSample();
    } else {
      _members
        ..clear()
        ..addAll(loaded);
      _rebuildMemberIndex();
    }
    onDataChanged?.call();
    notifyListeners();
  }

  void clearUndoRedo() {
    _undoStack.clear();
    _redoStack.clear();
    notifyListeners();
  }

  void _rebuildMemberIndex() {
    _memberById = {for (final m in _members) m.id: m};
  }

  String _snapshotMembers() {
    final data = {'members': _members.map((m) => m.toMap()).toList()};
    return const JsonEncoder().convert(data);
  }

  void _pushUndo() {
    final snapshot = _snapshotMembers();
    _undoStack.add(snapshot);
    if (_undoStack.length > _maxUndoSteps) _undoStack.removeAt(0);
    _redoStack.clear();
  }

  Future<void> _seedSample() async {
    await _repo.clearAll();
    await _repo.insertMembersBatch(SeedData.getSampleMembers());
    await load();
  }

  /// Thêm thành viên. Trả về [Result]: success hoặc failure với danh sách lỗi validation.
  Future<Result<Unit, List<String>>> addMemberResult(Member member) async {
    final errors = MemberValidator.validateRelations(_members, member);
    if (errors.isNotEmpty) return Failure(errors);
    _pushUndo();
    _members.add(member);
    _memberById[member.id] = member;
    await _repo.insertMember(member);
    notifyListeners();
    return const Success(Unit.unit);
  }

  /// Cập nhật thành viên. Trả về [Result]: success hoặc failure với danh sách lỗi validation.
  Future<Result<Unit, List<String>>> updateMemberResult(Member updated) async {
    final errors = MemberValidator.validateRelations(_members, updated);
    if (errors.isNotEmpty) return Failure(errors);
    final index = _members.indexWhere((m) => m.id == updated.id);
    if (index != -1) {
      _pushUndo();
      _members[index] = updated;
      _memberById[updated.id] = updated;
      await _repo.updateMember(updated);
      notifyListeners();
    }
    return const Success(Unit.unit);
  }

  @Deprecated('Dùng addMemberResult thay thế')
  Future<void> addMember(Member member) async {
    final result = await addMemberResult(member);
    result.when(
      success: (_) {},
      failure: (errors) => throw MemberRelationException(errors),
    );
  }

  @Deprecated('Dùng updateMemberResult thay thế')
  Future<void> updateMember(Member updated) async {
    final result = await updateMemberResult(updated);
    result.when(
      success: (_) {},
      failure: (errors) => throw MemberRelationException(errors),
    );
  }

  Future<void> deleteMember(String id) async {
    final member = _memberById[id];
    _pushUndo();
    if (member != null &&
        member.imagePath.isNotEmpty &&
        ImageStorage.isLocalPath(member.imagePath)) {
      await ImageStorage.deleteImage(member.imagePath);
    }
    _members.removeWhere((m) => m.id == id);
    _memberById.remove(id);
    await _repo.deleteMember(id);
    onDataChanged?.call();
    notifyListeners();
  }

  Future<void> undo() async {
    if (_undoStack.isEmpty) return;
    final snapshot = _undoStack.removeLast();
    _redoStack.add(_snapshotMembers());
    await _backupService.restoreMembersFromJson(snapshot);
    await load();
    onDataChanged?.call();
    notifyListeners();
  }

  Future<void> redo() async {
    if (_redoStack.isEmpty) return;
    final snapshot = _redoStack.removeLast();
    _undoStack.add(_snapshotMembers());
    await _backupService.restoreMembersFromJson(snapshot);
    await load();
    onDataChanged?.call();
    notifyListeners();
  }

  List<Member> getChildrenOf(String parentId) =>
      FamilyTreeQuery.getChildrenOf(_members, parentId);

  List<Member> getParentsOf(Member member) =>
      FamilyTreeQuery.getParentsOf(_members, member);

  Member? getSpouseOf(Member member) =>
      FamilyTreeQuery.getSpouseOf(_members, member);

  int countDescendants(String memberId) =>
      FamilyTreeQuery.countDescendants(_members, memberId);

  int get maxGenerations => FamilyTreeQuery.maxGenerations(_members);

  int? getGenerationFor(String memberId) =>
      FamilyTreeQuery.getGeneration(_members, memberId);

  Future<String> exportToJson() async {
    final events = await _eventService.getAllEvents();
    return _backupService.exportToJson(_members, events);
  }

  Future<String> importFromJson(String jsonStr) async {
    clearUndoRedo();
    final msg = await _backupService.importFromJson(jsonStr);
    await load();
    onDataChanged?.call();
    return msg;
  }

  Future<String> seedSample4Generations() async {
    clearUndoRedo();
    await _seedSample();
    return 'Đã tạo dữ liệu mẫu 5 thế hệ (20 thành viên)';
  }
}
