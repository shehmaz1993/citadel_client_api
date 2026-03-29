// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'entities.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$CharacterImpl _$$CharacterImplFromJson(Map<String, dynamic> json) =>
    _$CharacterImpl(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      status: json['status'] as String,
      species: json['species'] as String,
      type: json['type'] as String,
      gender: json['gender'] as String,
      originName: json['originName'] as String,
      locationName: json['locationName'] as String,
      imageUrl: json['imageUrl'] as String,
      episodeUrls: (json['episodeUrls'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      isFavorite: json['isFavorite'] as bool? ?? false,
      isLocalEdit: json['isLocalEdit'] as bool? ?? false,
    );

Map<String, dynamic> _$$CharacterImplToJson(_$CharacterImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'status': instance.status,
      'species': instance.species,
      'type': instance.type,
      'gender': instance.gender,
      'originName': instance.originName,
      'locationName': instance.locationName,
      'imageUrl': instance.imageUrl,
      'episodeUrls': instance.episodeUrls,
      'isFavorite': instance.isFavorite,
      'isLocalEdit': instance.isLocalEdit,
    };
