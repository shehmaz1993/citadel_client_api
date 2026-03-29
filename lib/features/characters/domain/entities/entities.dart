import 'package:freezed_annotation/freezed_annotation.dart';

part  'entities.freezed.dart';

part 'entities.g.dart';

@freezed
class Character with _$Character {
  const factory Character({
    required int id,
    required String name,
    required String status,
    required String species,
    required String type,
    required String gender,
    required String originName,
    required String locationName,
    required String imageUrl,
    required List<String> episodeUrls,
    @Default(false) bool isFavorite,
    @Default(false) bool isLocalEdit,
  }) = _Character;

  factory Character.fromJson(Map<String, dynamic> json) =>
      _$CharacterFromJson(json);
}