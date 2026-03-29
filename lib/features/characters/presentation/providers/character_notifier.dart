import 'package:flutter/cupertino.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../data/repositories/repository_providers.dart';
import '../../domain/entities/entities.dart';

part 'character_notifier.g.dart';

@riverpod
class CharacterNotifier extends _$CharacterNotifier {
  int _currentPage = 1;
  bool _isFetching = false;

  @override
  Stream<List<Character>> build() {
    // 1. Requirement 2.5: The UI watches the Database Stream.
    // This makes the DB the "Single Source of Truth."
    return ref.watch(characterRepositoryProvider).watchCharacters();
  }

  /// Requirement 2.1: Infinite Scroll / Pagination logic
  Future<void> fetchNextPage() async {
    // Prevent multiple simultaneous requests
    if (_isFetching) return;
    _isFetching = true;

    _currentPage++;
    final repository = ref.read(characterRepositoryProvider);

    // We call the API. The Repository saves to DB.
    // Since our 'build()' method is watching the DB, we don't need to
    // manually update the state here!
    final result = await repository.getCharacters(page: _currentPage);

    result.fold(
          (failure) {
        _currentPage--; // Rollback page on failure
        // Optional: Push an error to a separate "Error UI" provider
      },
          (_) => null, // Success is handled automatically by the Stream
    );

    _isFetching = false;
  }

  /// Requirement 2.2: Search and Filter
  void updateFilters({String query = '', String? status}) {
    // We update the state by switching the stream to a filtered one
    state = AsyncValue.data(
        ref.read(characterRepositoryProvider).watchFilteredCharacters(
          query: query,
          status: status,
        ) as List<Character> // This is simplified; usually you'd pipe the stream
    );
  }

  /// Requirement 2.3 & 2.4: Local Edits
  Future<void> toggleFavorite(int id) async {
    await ref.read(characterRepositoryProvider).toggleFavorite(id);
  }


  Future<void> updateCharacter(Character character) async {
    // Use the repository to save the change to the Local DB
    final editedCharacter = character.copyWith(isLocalEdit: true);

    final result = await ref.read(characterRepositoryProvider).updateCharacter(editedCharacter);

    result.fold(
          (failure) => {
          debugPrint('Update failed: ${failure.message}')
          },
          (_) {
            debugPrint('Character ${character.name} updated successfully.');

      },
    );
  }
  Future<void> resetCharacter(int id) async {
    // 1. Delete the local override from DB
    await ref.read(characterRepositoryProvider).resetCharacter(id);

    // 2. The Stream will automatically detect the deletion and
    // fall back to the original API data!
    debugPrint('Character $id reset to original data.');
  }
}