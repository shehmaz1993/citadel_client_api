import 'package:drift/drift.dart';


class Characters extends Table {
  IntColumn get id => integer()();
  TextColumn get name => text()();
  TextColumn get status => text()();
  TextColumn get species => text()();
  TextColumn get type => text()();
  TextColumn get gender => text()();
  TextColumn get originName => text()();
  TextColumn get locationName => text()();
  TextColumn get imageUrl => text()();
  TextColumn get episodeUrls => text()(); // Store as joined String or JSON

  @override
  Set<Column> get primaryKey => {id};
}

// We only store the fields the user is allowed to edit.
class CharacterOverrides extends Table {
  IntColumn get id => integer().references(Characters, #id)();
  TextColumn get name => text().nullable()();
  TextColumn get status => text().nullable()();
  TextColumn get species => text().nullable()();
  TextColumn get type => text().nullable()();
  TextColumn get gender => text().nullable()();
  TextColumn get originName => text().nullable()();
  TextColumn get locationName => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

// Table 3: Favorites (Requirement 2.3)
class Favorites extends Table {
  IntColumn get characterId => integer()();
  @override
  Set<Column> get primaryKey => {characterId};
}