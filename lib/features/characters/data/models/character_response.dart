import 'package:json_annotation/json_annotation.dart';
import 'character_model.dart'; // Ensure this path is correct!

part 'character_response.g.dart';

@JsonSerializable()
class CharacterResponse {
  final List<CharacterModel> results;

  CharacterResponse({required this.results});

  factory CharacterResponse.fromJson(Map<String, dynamic> json) =>
      _$CharacterResponseFromJson(json);
}