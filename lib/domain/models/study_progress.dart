import 'package:freezed_annotation/freezed_annotation.dart';

part 'study_progress.freezed.dart';
part 'study_progress.g.dart';

/// FSRS-5 카드 학습 상태 열거형입니다.
enum FsrsState {
  /// 아직 한 번도 학습하지 않은 신규 카드.
  newCard,

  /// 단기 학습 단계.
  learning,

  /// 장기 기억 복습 단계.
  review,

  /// 복습 중 오답(`again`) 발생 후 재학습 단계.
  relearning,
}

/// FSRS-5 4단계 학습 회상 평점입니다.
enum ReviewRating {
  /// 전혀 기억나지 않음 (1).
  again(gradeValue: 1, displayLabel: '다시'),

  /// 어렵게 기억남 (2).
  hard(gradeValue: 2, displayLabel: '어려움'),

  /// 적절히 기억남 (3).
  good(gradeValue: 3, displayLabel: '보통'),

  /// 매우 쉽게 기억남 (4).
  easy(gradeValue: 4, displayLabel: '쉬움');

  const ReviewRating({
    required this.gradeValue,
    required this.displayLabel,
  });

  /// FSRS-5 수식에 투입되는 정수 등급 값 (1 ~ 4).
  final int gradeValue;

  /// UI 평점 버튼에 표시할 한국어 라벨.
  final String displayLabel;
}

/// 개별 단어에 대한 사용자의 FSRS-5 복습 상태 및 클라우드 동기화 메타데이터입니다.
@freezed
abstract class StudyProgress with _$StudyProgress {
  /// [StudyProgress] 인스턴스를 생성합니다.
  const factory StudyProgress({
    required String wordId,
    required double stability,
    required double difficulty,
    required int elapsedDays,
    required int scheduledDays,
    required int repetitions,
    required int lapses,
    required FsrsState state,
    required DateTime dueAt,
    DateTime? lastReviewedAt,
    required DateTime updatedAt,
    @Default(true) bool isDirty,
    @Default(false) bool isExcluded,
  }) = _StudyProgress;

  /// 아직 학습 이력이 없는 단어의 초기 [StudyProgress]를 생성합니다.
  factory StudyProgress.initial({
    required String wordId,
    required DateTime now,
  }) {
    final utcNow = now.toUtc();
    
    return StudyProgress(
      wordId: wordId,
      stability: 0,
      difficulty: 0,
      elapsedDays: 0,
      scheduledDays: 0,
      repetitions: 0,
      lapses: 0,
      state: FsrsState.newCard,
      dueAt: utcNow,
      updatedAt: utcNow,
      isDirty: false,
    );
  }

  /// JSON 맵으로부터 [StudyProgress]를 역직렬화합니다.
  factory StudyProgress.fromJson(Map<String, dynamic> json) =>
      _$StudyProgressFromJson(json);
}

/// Track 2 구문·어순 배열 퀴즈 풀이 이력 및 클라우드 동기화 메타데이터입니다.
@freezed
abstract class GrammarAttempt with _$GrammarAttempt {
  /// [GrammarAttempt] 인스턴스를 생성합니다.
  const factory GrammarAttempt({
    required String sentenceId,
    required bool isCorrect,
    required int wrongCount,
    required DateTime lastAttemptedAt,
    required DateTime updatedAt,
    @Default(true) bool isDirty,
  }) = _GrammarAttempt;

  /// JSON 맵으로부터 [GrammarAttempt]를 역직렬화합니다.
  factory GrammarAttempt.fromJson(Map<String, dynamic> json) =>
      _$GrammarAttemptFromJson(json);
}

/// 정적 JSON 번들(`assets/data/manifest.json`)의 버전 및 SHA-256 무결성 메타데이터입니다.
@freezed
abstract class BundleManifest with _$BundleManifest {
  /// [BundleManifest] 인스턴스를 생성합니다.
  const factory BundleManifest({
    required String bundleId,
    required int bundleVersion,
    required DateTime publishedAt,
    required int wordCount,
    required int sentenceCount,
    required String sha256,
    String? updateNotice,
  }) = _BundleManifest;

  /// JSON 맵으로부터 [BundleManifest]를 역직렬화합니다.
  factory BundleManifest.fromJson(Map<String, dynamic> json) =>
      _$BundleManifestFromJson(json);
}
