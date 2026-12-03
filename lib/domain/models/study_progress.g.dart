// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'study_progress.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_StudyProgress _$StudyProgressFromJson(Map<String, dynamic> json) =>
    _StudyProgress(
      wordId: json['wordId'] as String,
      stability: (json['stability'] as num).toDouble(),
      difficulty: (json['difficulty'] as num).toDouble(),
      elapsedDays: (json['elapsedDays'] as num).toInt(),
      scheduledDays: (json['scheduledDays'] as num).toInt(),
      repetitions: (json['repetitions'] as num).toInt(),
      lapses: (json['lapses'] as num).toInt(),
      state: $enumDecode(_$FsrsStateEnumMap, json['state']),
      dueAt: DateTime.parse(json['dueAt'] as String),
      lastReviewedAt: json['lastReviewedAt'] == null
          ? null
          : DateTime.parse(json['lastReviewedAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      isDirty: json['isDirty'] as bool? ?? true,
      isExcluded: json['isExcluded'] as bool? ?? false,
    );

Map<String, dynamic> _$StudyProgressToJson(_StudyProgress instance) =>
    <String, dynamic>{
      'wordId': instance.wordId,
      'stability': instance.stability,
      'difficulty': instance.difficulty,
      'elapsedDays': instance.elapsedDays,
      'scheduledDays': instance.scheduledDays,
      'repetitions': instance.repetitions,
      'lapses': instance.lapses,
      'state': _$FsrsStateEnumMap[instance.state]!,
      'dueAt': instance.dueAt.toIso8601String(),
      'lastReviewedAt': instance.lastReviewedAt?.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
      'isDirty': instance.isDirty,
      'isExcluded': instance.isExcluded,
    };

const _$FsrsStateEnumMap = {
  FsrsState.newCard: 'newCard',
  FsrsState.learning: 'learning',
  FsrsState.review: 'review',
  FsrsState.relearning: 'relearning',
};

_GrammarAttempt _$GrammarAttemptFromJson(Map<String, dynamic> json) =>
    _GrammarAttempt(
      sentenceId: json['sentenceId'] as String,
      isCorrect: json['isCorrect'] as bool,
      wrongCount: (json['wrongCount'] as num).toInt(),
      lastAttemptedAt: DateTime.parse(json['lastAttemptedAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      isDirty: json['isDirty'] as bool? ?? true,
    );

Map<String, dynamic> _$GrammarAttemptToJson(_GrammarAttempt instance) =>
    <String, dynamic>{
      'sentenceId': instance.sentenceId,
      'isCorrect': instance.isCorrect,
      'wrongCount': instance.wrongCount,
      'lastAttemptedAt': instance.lastAttemptedAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
      'isDirty': instance.isDirty,
    };

_BundleManifest _$BundleManifestFromJson(Map<String, dynamic> json) =>
    _BundleManifest(
      bundleId: json['bundleId'] as String,
      bundleVersion: (json['bundleVersion'] as num).toInt(),
      publishedAt: DateTime.parse(json['publishedAt'] as String),
      wordCount: (json['wordCount'] as num).toInt(),
      sentenceCount: (json['sentenceCount'] as num).toInt(),
      sha256: json['sha256'] as String,
      updateNotice: json['updateNotice'] as String?,
    );

Map<String, dynamic> _$BundleManifestToJson(_BundleManifest instance) =>
    <String, dynamic>{
      'bundleId': instance.bundleId,
      'bundleVersion': instance.bundleVersion,
      'publishedAt': instance.publishedAt.toIso8601String(),
      'wordCount': instance.wordCount,
      'sentenceCount': instance.sentenceCount,
      'sha256': instance.sha256,
      'updateNotice': instance.updateNotice,
    };
