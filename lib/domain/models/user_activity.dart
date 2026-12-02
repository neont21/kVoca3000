import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:k_voca_3000/domain/models/grammar_sentence.dart';
import 'package:k_voca_3000/domain/models/word.dart';

part 'user_activity.freezed.dart';
part 'user_activity.g.dart';

/// 사용자의 Track 1·Track 2 학습 필터 및 옵션 설정(클라우드 동기화 대상)입니다.
@freezed
abstract class UserPreferences with _$UserPreferences {
  /// [UserPreferences] 인스턴스를 생성합니다.
  const factory UserPreferences({
    required List<WordLevel> selectedWordLevels,
    @Default(false) bool hideMasteredWords,
    required List<GrammarCategory> selectedGrammarCategories,
    required DateTime updatedAt,
    @Default(true) bool isDirty,
  }) = _UserPreferences;

  /// 최초 설치 시 사용하는 기본 학습 옵션을 생성합니다.
  factory UserPreferences.defaults({required DateTime now}) {
    return UserPreferences(
      selectedWordLevels: List<WordLevel>.unmodifiable(WordLevel.values),
      hideMasteredWords: false,
      selectedGrammarCategories: List<GrammarCategory>.unmodifiable(
        GrammarCategory.values,
      ),
      updatedAt: now.toUtc(),
      isDirty: false,
    );
  }

  /// JSON 맵으로부터 [UserPreferences]를 역직렬화합니다.
  factory UserPreferences.fromJson(Map<String, dynamic> json) =>
      _$UserPreferencesFromJson(json);
}

/// 날짜(`YYYY-MM-DD`)별 누적 학습량 기록(홈 대시보드 학습 잔디 및 클라우드 동기화 대상)입니다.
@freezed
abstract class DailyStudyLog with _$DailyStudyLog {
  const DailyStudyLog._();

  /// [DailyStudyLog] 인스턴스를 생성합니다.
  const factory DailyStudyLog({
    required String dateKey,
    required int vocabCount,
    required int grammarCount,
    required DateTime updatedAt,
    @Default(true) bool isDirty,
  }) = _DailyStudyLog;

  /// JSON 맵으로부터 [DailyStudyLog]를 역직렬화합니다.
  factory DailyStudyLog.fromJson(Map<String, dynamic> json) =>
      _$DailyStudyLogFromJson(json);

  /// 단어 1개 = 1점, 구문 1문장 = 4점(단어 20개 ≈ 구문 5문장 = 1세트) 기준 일일 활동 점수.
  int get activityScore => vocabCount + (grammarCount * 4);

  /// 홈 대시보드 잔디 히트맵 5단계 강도 (0: 미학습, 1: 1~19, 2: 20~39, 3: 40~59, 4: 60+).
  int get heatmapLevel {
    final score = activityScore;
    if (score <= 0) {
      return 0;
    }
    if (score < 20) {
      return 1;
    }
    if (score < 40) {
      return 2;
    }
    if (score < 60) {
      return 3;
    }
    return 4;
  }

  /// 로컬 [date]를 `YYYY-MM-DD` 형식의 일자 키 문자열로 포맷합니다.
  static String formatDateKey(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }
}
