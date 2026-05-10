import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../database/database_migrations.dart';
import '../models/member.dart';
import '../models/event.dart';

class MemberDatabase {
  static final MemberDatabase _instance = MemberDatabase._internal();
  factory MemberDatabase() => _instance;

  MemberDatabase._internal();

  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _openDb();
    return _db!;
  }

  Future<Database> _openDb() async {
    final dir = await getApplicationDocumentsDirectory();
    final path = p.join(dir.path, 'family_tree.db');

    debugPrint('DB PATH: $path (version ${DatabaseMigrations.currentVersion})');

    return openDatabase(
      path,
      version: DatabaseMigrations.currentVersion,
      onCreate: (db, version) async {
        await DatabaseMigrations.onCreate(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        await DatabaseMigrations.run(db, oldVersion, newVersion);
      },
    );
  }

  Future<List<Member>> getAllMembers() async {
    final db = await database;
    final maps = await db.query('members', orderBy: 'birthYear ASC');
    return maps.map((m) => Member.fromMap(m)).toList();
  }

  Future<void> insertMember(Member member) async {
    final db = await database;
    await db.insert(
      'members',
      member.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Batch insert - nhanh hơn insert từng record.
  Future<void> insertMembersBatch(List<Member> members) async {
    if (members.isEmpty) return;
    final db = await database;
    final batch = db.batch();
    for (final m in members) {
      batch.insert(
        'members',
        m.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  /// Batch insert events.
  Future<void> insertEventsBatch(List<Event> events) async {
    if (events.isEmpty) return;
    final db = await database;
    final batch = db.batch();
    for (final e in events) {
      batch.insert(
        'events',
        e.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  Future<void> updateMember(Member member) async {
    final db = await database;
    await db.update(
      'members',
      member.toMap(),
      where: 'id = ?',
      whereArgs: [member.id],
    );
  }

  Future<void> deleteMember(String id) async {
    final db = await database;
    await db.delete(
      'members',
      where: 'id = ?',
      whereArgs: [id],
    );
    // Xóa cả các sự kiện liên quan
    await db.delete(
      'events',
      where: 'memberId = ?',
      whereArgs: [id],
    );
  }

  // EVENTS

  Future<List<Event>> getEventsForMember(String memberId) async {
    final db = await database;
    final maps = await db.query(
      'events',
      where: 'memberId = ?',
      whereArgs: [memberId],
      orderBy: 'date ASC',
    );
    return maps.map((e) => Event.fromMap(e)).toList();
  }

  Future<List<Event>> getTodayEvents(DateTime today) async {
    final db = await database;
    final start =
        DateTime(today.year, today.month, today.day).toIso8601String();
    final end =
        DateTime(today.year, today.month, today.day, 23, 59, 59).toIso8601String();

    final maps = await db.query(
      'events',
      where: 'date >= ? AND date <= ?',
      whereArgs: [start, end],
      orderBy: 'date ASC',
    );
    return maps.map((e) => Event.fromMap(e)).toList();
  }

  Future<List<Event>> getAllEvents() async {
    final db = await database;
    final maps = await db.query(
      'events',
      orderBy: 'date ASC',
    );
    return maps.map((e) => Event.fromMap(e)).toList();
  }

  Future<void> insertEvent(Event event) async {
    final db = await database;
    await db.insert(
      'events',
      event.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteEvent(String id) async {
    final db = await database;
    await db.delete(
      'events',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> clearAll() async {
    final db = await database;
    await db.delete('events');
    await db.delete('members');
  }

  /// Xóa toàn bộ thành viên, giữ nguyên sự kiện.
  Future<void> clearMembersOnly() async {
    final db = await database;
    await db.delete('members');
  }
}


