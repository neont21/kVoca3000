// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'word.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_WordSense _$WordSenseFromJson(Map<String, dynamic> json) => _WordSense(
  partOfSpeech: json['partOfSpeech'] as String,
  koreanMeaning: json['koreanMeaning'] as String,
);

Map<String, dynamic> _$WordSenseToJson(_WordSense instance) =>
    <String, dynamic>{
      'partOfSpeech': instance.partOfSpeech,
      'koreanMeaning': instance.koreanMeaning,
    };

_Word _$WordFromJson(Map<String, dynamic> json) => _Word(
  id: json['id'] as String,
  headword: json['headword'] as String,
  level: $enumDecode(_$WordLevelEnumMap, json['level']),
  variants:
      (json['variants'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
  explicitDerivatives:
      (json['explicitDerivatives'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
  phoneticIpa: json['phoneticIpa'] as String?,
  senses:
      (json['senses'] as List<dynamic>?)
          ?.map((e) => WordSense.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <WordSense>[],
  exampleSentenceId: json['exampleSentenceId'] as String?,
);

Map<String, dynamic> _$WordToJson(_Word instance) => <String, dynamic>{
  'id': instance.id,
  'headword': instance.headword,
  'level': _$WordLevelEnumMap[instance.level]!,
  'variants': instance.variants,
  'explicitDerivatives': instance.explicitDerivatives,
  'phoneticIpa': instance.phoneticIpa,
  'senses': instance.senses,
  'exampleSentenceId': instance.exampleSentenceId,
};

const _$WordLevelEnumMap = {
  WordLevel.elementary: 'elementary',
  WordLevel.common: 'common',
  WordLevel.highSchool: 'highSchool',
};
