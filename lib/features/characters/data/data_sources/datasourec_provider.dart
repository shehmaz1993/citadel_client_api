import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/database/database_provider.dart';
import 'character_local_ds.dart';

part 'datasourec_provider.g.dart'; // This is critical!

@riverpod
CharacterLocalDataSource characterLocalDataSource(CharacterLocalDataSourceRef ref) {
  // 1. Get the database engine
  final db = ref.watch(appDatabaseProvider);

  // 2. Return the implementation you just showed me
  return CharacterLocalDataSourceImpl(db);
}