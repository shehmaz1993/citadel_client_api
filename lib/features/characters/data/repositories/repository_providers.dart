import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/netwrok/network_provider.dart';
import '../../domain/repositories/character_repository.dart';
import '../data_sources/datasourec_provider.dart';
import 'character_repository_impl.dart';

part 'repository_providers.g.dart';

@riverpod
CharacterRepository characterRepository(CharacterRepositoryRef ref) {
  // 1. Grab the ApiService we created earlier
  final apiService = ref.watch(apiServiceProvider);
  final localDataSource = ref.watch(characterLocalDataSourceProvider);

  // 2. Return the Implementation, but cast it as the Interface (Domain)
  return CharacterRepositoryImpl(apiService,localDataSource
  );
}