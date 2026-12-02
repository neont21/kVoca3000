// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_activity.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UserPreferences _$UserPreferencesFromJson(Map<String, dynamic> json) =>
    _UserPreferences(
      selectedWordLevels: (json['selectedWordLevels'] as List<dynamic>)
          .map((e) => $enumDecode(_$WordLevelEnumMap, e))
          .toList(),
      hideMasteredWords: json['hideMasteredWords'] as bool? ?? false,
      selectedGrammarCategories:
          (json['selectedGrammarCategories'] as List<dynamic>)
              .map((e) => $enumDecode(_$GrammarCategoryEnumMap, e))
              .toList(),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      isDirty: json['isDirty'] as bool? ?? true,
    );

Map<String, dynamic> _$UserPreferencesToJson(_UserPreferences instance) =>
    <String, dynamic>{
      'selectedWordLevels': instance.selectedWordLevels
          .map((e) => _$WordLevelEnumMap[e]!)
          .toList(),
      'hideMasteredWords': instance.hideMasteredWords,
      'selectedGrammarCategories': instance.selectedGrammarCategories
          .map((e) => _$GrammarCategoryEnumMap[e]!)
          .toList(),
      'updatedAt': instance.updatedAt.toIso8601String(),
      'isDirty': instance.isDirty,
    };

const _$WordLevelEnumMap = {
  WordLevel.elementary: 'elementary',
  WordLevel.common: 'common',
  WordLevel.highSchool: 'highSchool',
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

_DailyStudyLog _$DailyStudyLogFromJson(Map<String, dynamic> json) =>
    _DailyStudyLog(
      dateKey: json['dateKey'] as String,
      vocabCount: (json['vocabCount'] as num).toInt(),
      grammarCount: (json['grammarCount'] as num).toInt(),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      isDirty: json['isDirty'] as bool? ?? true,
    );

Map<String, dynamic> _$DailyStudyLogToJson(_DailyStudyLog instance) =>
    <String, dynamic>{
      'dateKey': instance.dateKey,
      'vocabCount': instance.vocabCount,
      'grammarCount': instance.grammarCount,
      'updatedAt': instance.updatedAt.toIso8601String(),
      'isDirty': instance.isDirty,
    };
