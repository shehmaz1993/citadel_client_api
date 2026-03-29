import 'dart:ffi';
import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'tables.dart';
import 'package:sqlite3_flutter_libs/sqlite3_flutter_libs.dart'; // Add this
import 'package:sqlite3/open.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [Characters, CharacterOverrides, Favorites])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;


  Stream<List<CharacterWithOverride>> watchMergedCharacters() {
    final query = select(characters).join([
      leftOuterJoin(characterOverrides, characterOverrides.id.equalsExp(characters.id)),
      leftOuterJoin(favorites, favorites.characterId.equalsExp(characters.id)),
    ]);

    return query.watch().map((rows) {
      return rows.map((row) {
        return CharacterWithOverride(
          character: row.readTable(characters),
          override: row.readTableOrNull(characterOverrides),
          favorite: row.readTableOrNull(favorites),
        );
      }).toList();
    });
  }

  // Helper: Save API data (Requirement 2.5)
  Future<void> saveApiCharacters(List<CharactersCompanion> entries) async {
    await batch((batch) {
      batch.insertAllOnConflictUpdate(characters, entries);
    });
  }

  // Helper: Save Local Edit (Requirement 2.4)
  Future<void> saveLocalEdit(CharacterOverridesCompanion entry) async {
    await into(characterOverrides).insertOnConflictUpdate(entry);
  }
}

// --- Modern 2026 Connection Logic ---
/// 🛠️ THE CONNECTION ENGINE (Moved to this file)
LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    // 1. Fix for the 'libsqlite3.so not found' error on Android
    if (Platform.isAndroid) {
      open.overrideFor(OperatingSystem.android, _openOnAndroid);
    }

    // 2. Set up the file path
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'db.sqlite'));

    // 3. Create the background connection
    return NativeDatabase.createInBackground(file);
  });
}

/// 🏛️ FFI Helper for Android Native Library Loading
DynamicLibrary _openOnAndroid() {
  try {
    // 1. Try the standard bundled name
    return DynamicLibrary.open('libsqlite3.so');
  } catch (_) {
    try {
      // 2. Try the system-provided name (Some emulators have this pre-loaded)
      return DynamicLibrary.open('sqlite3.so');
    } catch (_) {
      // 3. THE MAGIC FIX: Look inside the current process memory.
      // If the library is loaded anywhere in the app's RAM, this will find it.
      return DynamicLibrary.process();
    }
  }
}
class CharacterWithOverride {
  final Character character;      // From Characters table
  final CharacterOverride? override;  // From CharacterOverrides table
  final Favorite? favorite;           // From Favorites table

  CharacterWithOverride({
    required this.character,
    this.override,
    this.favorite,
  });
}