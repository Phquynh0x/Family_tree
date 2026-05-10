# Kiến trúc dự án Gia Phả

## Luồng dữ liệu

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                              UI (Screens / Widgets)                          │
│  HomeScreen, TreeScreen, MemberDetailScreen, AddEditMemberScreen, ...       │
└─────────────────────────────────────────────────────────────────────────────┘
                                        │
                                        │ context.watch<MembersNotifier>()
                                        │ context.read<MembersNotifier>()
                                        ▼
┌─────────────────────────────────────────────────────────────────────────────┐
│  DI (get_it) + MultiProvider                                                 │
│  MembersNotifier | EventsNotifier | AppNotifier                              │
│  - Members: CRUD, cây gia phả, backup, seed, undo/redo                       │
│  - Events: todayEvents, sự kiện, addEvent                                    │
│  - App: isLoading, loadError, reload                                        │
└─────────────────────────────────────────────────────────────────────────────┘
                                        │
                                        │ inject
                                        ▼
┌─────────────────────────────────────────────────────────────────────────────┐
│  MembersNotifier | EventsNotifier | AppNotifier                              │
│  - Members: members, CRUD, tree, backup, seed, undo/redo                       │
│  - Events: todayEvents, getAllEvents, addEvent                              │
│  - App: isLoading, loadError, reload (điều phối load)                        │
└─────────────────────────────────────────────────────────────────────────────┘
                                        │
                    ┌───────────────────┼───────────────────┐
                    ▼                   ▼                   ▼
        ┌──────────────────┐ ┌──────────────────┐ ┌──────────────────┐
        │ FamilyTreeQuery  │ │  EventService    │ │  BackupService   │
        │ (utility)        │ │  (events CRUD)   │ │  (export/import) │
        └──────────────────┘ └──────────────────┘ └──────────────────┘
        ┌──────────────────┐
        │ MemberValidator  │
        │ (validation)     │
        └──────────────────┘
                                        │
                                        ▼
┌─────────────────────────────────────────────────────────────────────────────┐
│                              Database (Data Source)                          │
│  MemberDatabase (SQLite via sqflite)                                         │
│  - family_tree.db                                                            │
│  - members, events tables                                                    │
└─────────────────────────────────────────────────────────────────────────────┘
```

---

## Cấu trúc thư mục

```
lib/
├── main.dart
├── injection.dart                    # DI container (get_it)
│
├── models/
│   ├── member.dart
│   ├── member_relationship.dart
│   └── event.dart
│
├── data/
│   └── seed_data.dart               # Dữ liệu mẫu 5 thế hệ
│
├── providers/
│   ├── app_providers.dart           # MultiProvider config
│   ├── members_notifier.dart        # Members, CRUD, tree, backup, undo/redo
│   ├── events_notifier.dart         # Events, todayEvents
│   └── app_notifier.dart            # isLoading, loadError, reload
│
├── database/
│   ├── database_migrations.dart     # Lịch sử version, migration steps
│   ├── migration_helper.dart        # addColumnIfNotExists, createIndexIfNotExists
│   └── README.md                   # Hướng dẫn thêm migration
│
├── repositories/
│   └── member_repository.dart       # Data access (tách khỏi MembersNotifier)
│
├── services/
│   ├── member_database.dart         # SQLite CRUD
│   ├── member_filter_logic.dart     # Search, filter, sort (tách khỏi UI)
│   ├── event_service.dart           # CRUD sự kiện
│   ├── backup_service.dart          # Export/import JSON
│   ├── family_tree_query.dart       # Utility: getChildrenOf, maxGenerations...
│   └── member_validator.dart        # Kiểm tra quan hệ hợp lệ
│
├── screens/
│   ├── main_shell_screen.dart
│   ├── onboarding_screen.dart      # Onboarding lần đầu
│   ├── home_screen.dart
│   ├── tree_screen.dart
│   ├── member_detail_screen.dart
│   ├── add_edit_member_screen.dart
│   └── timeline_screen.dart
│
├── widgets/
│   ├── member_card.dart
│   ├── app_confirm_dialog.dart      # Dialog xác nhận thống nhất
│   ├── home_header.dart             # Header màn chính (tìm kiếm, menu)
│   ├── home_filter_sheet.dart       # Bottom sheet bộ lọc
│   └── skeleton_loading.dart       # Skeleton shimmer
│
├── l10n/
│   ├── app_vi.arb                   # Chuỗi tiếng Việt
│   └── app_localizations.dart       # (generated)
│
└── utils/
    ├── app_exceptions.dart
    ├── result.dart                  # Result<T,E> cho error handling
    ├── preferences.dart             # shared_preferences (onboarding)
    ├── image_storage.dart
    ├── image_provider_utils.dart
    └── file_picker_utils.dart
```

---

## Dependency Injection (get_it)

```dart
// lib/injection.dart
getIt.registerLazySingleton<MemberDatabase>(() => MemberDatabase());
getIt.registerLazySingleton<MemberRepository>(() => MemberRepositoryImpl(getIt<MemberDatabase>()));
getIt.registerLazySingleton<EventService>(() => EventService(getIt<MemberDatabase>()));
getIt.registerLazySingleton<BackupService>(() => BackupService(getIt<MemberDatabase>()));

getIt.registerLazySingleton<EventsNotifier>(() => EventsNotifier(...));
getIt.registerLazySingleton<MembersNotifier>(() => MembersNotifier(
  repo: getIt<MemberRepository>(),
  eventService: getIt<EventService>(),
  backupService: getIt<BackupService>(),
));
getIt.registerLazySingleton<AppNotifier>(() => AppNotifier(...));
```

- **Test**: Gọi `getIt.reset()` rồi register mock trước khi test.
- **Provider**: `ChangeNotifierProvider.value(value: getIt<MembersNotifier>())` dùng singleton từ DI.

---

## Chi tiết từng lớp

| Lớp | Trách nhiệm | Phụ thuộc |
|-----|-------------|-----------|
| **UI** | Hiển thị, nhận input, gọi `notifier.xxx()` | Provider (MembersNotifier, EventsNotifier, AppNotifier) |
| **MembersNotifier** | Members, CRUD, tree, backup, seed, undo/redo | MemberDatabase, EventService, BackupService |
| **EventsNotifier** | todayEvents, getAllEvents, addEvent | EventService |
| **AppNotifier** | isLoading, loadError, reload | MembersNotifier, EventsNotifier |
| **FamilyTreeQuery** | getChildrenOf, maxGenerations, getGeneration... | Không |
| **EventService** | CRUD sự kiện | MemberDatabase |
| **BackupService** | exportToJson, importFromJson, restoreMembersFromJson | MemberDatabase |
| **MemberValidator** | validateRelations | FamilyTreeQuery |
| **MemberDatabase** | SQLite CRUD, schema | sqflite, path_provider |

---

## Ví dụ luồng: Thêm thành viên

```
1. AddEditMemberScreen
   → onPressed: result = await membersNotifier.addMemberResult(member)

2. MembersNotifier.addMemberResult(member)
   → MemberValidator.validateRelations(_members, member)
   → Nếu lỗi: return Failure(errors)
   → _db.insertMember(member)
   → notifyListeners()
   → return Success(Unit.unit)

3. MemberDatabase.insertMember(member)
   → db.insert('members', member.toMap())

4. UI rebuild (Provider notifyListeners)
   → HomeScreen, TreeScreen cập nhật
```

**Error handling**: Dùng `Result<T, E>` (lib/utils/result.dart) thay vì throw exception cho validation. `addMemberResult` / `updateMemberResult` trả về `Result<Unit, List<String>>`.

---

## Các service nhỏ

| Service | Trách nhiệm | Loại |
|---------|-------------|------|
| **FamilyTreeQuery** | getChildrenOf, getParentsOf, getSpouseOf, countDescendants, maxGenerations, getGeneration | Static utility |
| **EventService** | getAllEvents, getTodayEvents, getUpcomingEvents, addEvent | Stateless |
| **BackupService** | exportToJson, importFromJson, restoreMembersFromJson | Stateless |
| **MemberValidator** | validateRelations | Static utility |
| **SeedData** | getSampleMembers() | Static data |
