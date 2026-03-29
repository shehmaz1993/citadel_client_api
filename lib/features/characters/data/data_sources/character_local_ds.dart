import 'package:drift/drift.dart';
import '../../../../core/database/app_database.dart';

abstract class CharacterLocalDataSource {
  /// Saves characters from the API into the local DB.
  Future<void> saveCharacters(List<CharactersCompanion> characters);

  /// Watches all characters, automatically merging with local overrides.
  Stream<List<CharacterWithOverride>> watchCharacters();

  /// Search and filter characters by name and status (Requirement 2.2).
  Stream<List<CharacterWithOverride>> searchCharacters({
    String query = '',
    String? status,
  });

  /// Updates or creates a local override (Requirement 2.3 & 2.4).
  Future<void> upsertOverride(CharacterOverridesCompanion override);

  /// Deletes a local override to restore original API data (Requirement 6).
  Future<void> deleteOverride(int id);
}

class CharacterLocalDataSourceImpl implements CharacterLocalDataSource {
  final AppDatabase _db;

  CharacterLocalDataSourceImpl(this._db);

  @override
  Future<void> saveCharacters(List<CharactersCompanion> characters) async {
    // Senior Move: Use a transaction for batch inserts to ensure data integrity
    await _db.batch((batch) {
      batch.insertAllOnConflictUpdate(_db.characters, characters);
    });
  }

  @override
  Stream<List<CharacterWithOverride>> watchCharacters() {
    // Uses the custom 'watchMergedCharacters' method we added to your AppDatabase
    return _db.watchMergedCharacters();
  }

  @override
  Future<void> upsertOverride(CharacterOverridesCompanion override) async {
    // Updates the user's custom name/status or favorite status locally
    await _db.into(_db.characterOverrides).insertOnConflictUpdate(override);
  }

  @override
  Future<void> deleteOverride(int id) async {
    // Removes the override, effectively "Resetting" the character (Requirement 6)
    await (_db.delete(_db.characterOverrides)..where((t) => t.id.equals(id))).go();
  }

  @override
  Stream<List<CharacterWithOverride>> searchCharacters({
    String query = '',
    String? status,
  }) {
    // 1. Create the JOIN statement
    // We name it 'statement' so it doesn't conflict with 'String query'
    final statement = _db.select(_db.characters).join([
      leftOuterJoin(
        _db.characterOverrides,
        _db.characterOverrides.id.equalsExp(_db.characters.id),
      ),
      leftOuterJoin(
        _db.favorites,
        _db.favorites.characterId.equalsExp(_db.characters.id),
      ),
    ]);

    // 2. Add Filters (Requirement 2.2)
    // Search by name
    statement.where(_db.characters.name.contains(query));

    // Filter by status if provided (and not "All")
    if (status != null && status.isNotEmpty && status != 'All') {
      statement.where(_db.characters.status.equals(status));
    }

    // 3. Watch and Map the rows to our custom class
    return statement.watch().map((rows) {
      return rows.map((row) {
        return CharacterWithOverride(
          character: row.readTable(_db.characters),
          override: row.readTableOrNull(_db.characterOverrides),
          favorite: row.readTableOrNull(_db.favorites),
        );
      }).toList();
    });
  }
}