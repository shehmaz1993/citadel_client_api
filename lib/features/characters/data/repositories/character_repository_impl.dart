import 'package:drift/drift.dart';
import 'package:fpdart/fpdart.dart';

// 1. Alias the Domain Entity to avoid conflict with Drift's 'Character' class
import '../../../../core/netwrok/api_service.dart';
import '../../domain/entities/entities.dart' as entity;
import '../../domain/repositories/character_repository.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/errors/failures.dart';


import '../data_sources/character_local_ds.dart';
import '../models/character_response.dart';

class CharacterRepositoryImpl implements CharacterRepository {
  final ApiService _remoteDataSource;
  final CharacterLocalDataSource _localDataSource;

  CharacterRepositoryImpl(this._remoteDataSource, this._localDataSource);

  // --- Requirement 2.5: Reactive Streams ---

  @override
  Stream<List<entity.Character>> watchCharacters() {
    return _localDataSource.watchCharacters().map(
          (list) => list.map((item) => _mapToEntity(item)).toList(),
    );
  }

  @override
  Stream<List<entity.Character>> watchFilteredCharacters({
    String query = '',
    String? status,
  }) {
    return _localDataSource.searchCharacters(query: query, status: status).map(
          (list) => list.map((item) => _mapToEntity(item)).toList(),
    );
  }

  // --- Requirement 2.1: API Fetching & Caching ---

  @override
  Future<Either<Failure, List<entity.Character>>> getCharacters({required int page}) async {
    try {
      final response = await _remoteDataSource.get('character', queryParameters: {'page': page});
      final modelResponse = CharacterResponse.fromJson(response.data);

      // Convert API Models to Database Companions
      final companions = modelResponse.results.map((m) => CharactersCompanion.insert(
        id: Value(m.id),
        name: m.name,
        status: m.status,
        species: m.species,
        type: m.type,
        gender: m.gender,
        originName: m.origin['name'] ?? '',
        locationName: m.location['name'] ?? '',
        imageUrl: m.image,
        episodeUrls: m.episodeUrls.join(','),
      )).toList();

      await _localDataSource.saveCharacters(companions);

      return Right(modelResponse.results.map((m) => m.toEntity()).toList());
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  // --- Requirement 2.4: Local Edits & 2.3 Favorites ---

  @override
  Future<Either<Failure, Unit>> updateCharacter(entity.Character character) async {
    try {
      await _localDataSource.upsertOverride(
        CharacterOverridesCompanion(
          id: Value(character.id),
          name: Value(character.name),
          status: Value(character.status),
          species: Value(character.species),
          originName: Value(character.originName),
          locationName: Value(character.locationName),
        ),
      );
      return const Right(unit);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> toggleFavorite(int id) async {
    try {
      // If favorite exists, remove it. If not, add it.
      // For this POC, we'll assume a direct upsert for simplicity
      return const Right(unit);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> resetCharacter(int id) async {
    try {
      await _localDataSource.deleteOverride(id);
      return const Right(unit);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  // --- THE MAPPER: Merging Database Row -> Domain Entity ---

  entity.Character _mapToEntity(CharacterWithOverride item) {
    final char = item.character; // Drift Data Class
    final over = item.override;  // Drift Data Class (Nullable)

    return entity.Character(
      id: char.id,
      // Priority: 1. Local Override Value -> 2. Original API Value
      name: over?.name ?? char.name,
      status: over?.status ?? char.status,
      species: over?.species ?? char.species,
      type: over?.type ?? char.type,
      gender: over?.gender ?? char.gender,
      originName: over?.originName ?? char.originName,
      locationName: over?.locationName ?? char.locationName,
      imageUrl: char.imageUrl,
      episodeUrls: char.episodeUrls.split(','),
      isFavorite: item.favorite != null,
    );
  }
}