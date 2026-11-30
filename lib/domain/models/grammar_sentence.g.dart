// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'grammar_sentence.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ChunkToken _$ChunkTokenFromJson(Map<String, dynamic> json) => _ChunkToken(
  startIndex: (json['startIndex'] as num).toInt(),
  endIndex: (json['endIndex'] as num).toInt(),
  role: $enumDecode(_$ChunkRoleEnumMap, json['role']),
  label: json['label'] as String,
  parenthesized: json['parenthesized'] as bool? ?? false,
);

Map<String, dynamic> _$ChunkTokenToJson(_ChunkToken instance) =>
    <String, dynamic>{
      'startIndex': instance.startIndex,
      'endIndex': instance.endIndex,
      'role': _$ChunkRoleEnumMap[instance.role]!,
      'label': instance.label,
      'parenthesized': instance.parenthesized,
    };

const _$ChunkRoleEnumMap = {
  ChunkRole.subject: 'subject',
  ChunkRole.verb: 'verb',
  ChunkRole.object: 'object',
  ChunkRole.complement: 'complement',
  ChunkRole.modifier: 'modifier',
};

_GrammarSentence _$GrammarSentenceFromJson(Map<String, dynamic> json) =>
    _GrammarSentence(
      id: json['id'] as String,
      englishText: json['englishText'] as String,
      koreanTranslation: json['koreanTranslation'] as String,
      grammarCategory: $enumDecode(
        _$GrammarCategoryEnumMap,
        json['grammarCategory'],
      ),
      curriculumFormId: (json['curriculumFormId'] as num).toInt(),
      curriculumFormName: json['curriculumFormName'] as String,
      recommendedSchoolLevel: $enumDecode(
        _$SchoolLevelEnumMap,
        json['recommendedSchoolLevel'],
      ),
      linkedWordIds:
          (json['linkedWordIds'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
      chunks:
          (json['chunks'] as List<dynamic>?)
              ?.map((e) => ChunkToken.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <ChunkToken>[],
      scrambleTokens:
          (json['scrambleTokens'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
    );

Map<String, dynamic> _$GrammarSentenceToJson(_GrammarSentence instance) =>
    <String, dynamic>{
      'id': instance.id,
      'englishText': instance.englishText,
      'koreanTranslation': instance.koreanTranslation,
      'grammarCategory': _$GrammarCategoryEnumMap[instance.grammarCategory]!,
      'curriculumFormId': instance.curriculumFormId,
      'curriculumFormName': instance.curriculumFormName,
      'recommendedSchoolLevel':
          _$SchoolLevelEnumMap[instance.recommendedSchoolLevel]!,
      'linkedWordIds': instance.linkedWordIds,
      'chunks': instance.chunks,
      'scrambleTokens': instance.scrambleTokens,
    };

const _$GrammarCategoryEnumMap = {
  GrammarCategory.nounsAndPronouns: 'nounsAndPronouns',
  GrammarCategory.tensesAndModals: 'tensesAndModals',
  GrammarCategory.sentencePatternsAndVoice: 'sentencePatternsAndVoice',
  GrammarCategory.nonFiniteVerbs: 'nonFiniteVerbs',
  GrammarCategory.comparisonAndDegree: 'comparisonAndDegree',
  GrammarCategory.relativesAndConjunctions: 'relativesAndConjunctions',
  GrammarCategory.conditionalsAndSpeech: 'conditionalsAndSpeech',
  GrammarCategory.specialConstructions: 'specialConstructions',
};

const _$SchoolLevelEnumMap = {
  SchoolLevel.elementary: 'elementary',
  SchoolLevel.middle: 'middle',
  SchoolLevel.high: 'high',
};
