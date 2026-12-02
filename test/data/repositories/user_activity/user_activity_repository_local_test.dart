import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:k_voca_3000/data/repositories/user_activity/user_activity_repository_local.dart';
import 'package:k_voca_3000/data/services/local/database/app_database.dart';
import 'package:k_voca_3000/data/services/local/user_activity_local_service.dart';
import 'package:k_voca_3000/domain/models/grammar_sentence.dart';
import 'package:k_voca_3000/domain/models/user_activity.dart';
import 'package:k_voca_3000/domain/models/word.dart';
import 'package:k_voca_3000/utils/result.dart';

void main() {
  test('UserActivityRepositoryLocal이 학습 옵션과 일별 학습 잔디를 영구 저장·누적한다', () async {
    final testDatabase = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(testDatabase.close);

    final repository = UserActivityRepositoryLocal(
      localService: UserActivityLocalService(
        userActivityDao: testDatabase.userActivityDao,
      ),
    );

    // 1. 초기 학습 옵션은 기본값(전체 수준·전체 문법·숨기기 false)
    final initialResult = await repository.getPreferences();
    switch (initialResult) {
      case Ok(:final value):
        expect(value.selectedWordLevels, WordLevel.values);
        expect(value.hideMasteredWords, isFalse);
        expect(value.selectedGrammarCategories, GrammarCategory.values);
      case Error(:final error):
        fail('예상치 못한 오류: $error');
    }

    // 2. 옵션 저장 후 재조회 일치 검증
    final now = DateTime.utc(2026, 12, 1, 10, 0);
    final updatedPrefs = UserPreferences(
      selectedWordLevels: const <WordLevel>[WordLevel.common],
      hideMasteredWords: true,
      selectedGrammarCategories: const <GrammarCategory>[
        GrammarCategory.tensesAndModals,
      ],
      updatedAt: now,
    );
    await repository.savePreferences(updatedPrefs);

    final savedResult = await repository.getPreferences();
    switch (savedResult) {
      case Ok(:final value):
        expect(value.selectedWordLevels, const <WordLevel>[WordLevel.common]);
        expect(value.hideMasteredWords, isTrue);
        expect(value.selectedGrammarCategories, const <GrammarCategory>[
          GrammarCategory.tensesAndModals,
        ]);
      case Error(:final error):
        fail('예상치 못한 오류: $error');
    }

    // 3. 일별 학습량 누적 및 잔디 강도(단어 20 = 구문 5 = 1세트) 검증
    final studiedAt = DateTime(2026, 12, 1, 19, 0);
    await repository.recordStudyActivity(studiedAt: studiedAt, vocabDelta: 12);
    await repository.recordStudyActivity(studiedAt: studiedAt, grammarDelta: 2);

    final dateKey = DailyStudyLog.formatDateKey(studiedAt);
    final logsResult = await repository.getDailyLogsSince('2026-11-01');
    switch (logsResult) {
      case Ok(:final value):
        final todayLog = value[dateKey]!;
        expect(todayLog.vocabCount, 12);
        expect(todayLog.grammarCount, 2);
        // 12 + (2 * 4) = 20점 -> 1세트 달성(2단계)
        expect(todayLog.activityScore, 20);
        expect(todayLog.heatmapLevel, 2);
      case Error(:final error):
        fail('예상치 못한 오류: $error');
    }
  });
}
