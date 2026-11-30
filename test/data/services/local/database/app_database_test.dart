import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:k_voca_3000/data/services/local/database/app_database.dart';
import 'package:k_voca_3000/domain/models/grammar_sentence.dart';
import 'package:k_voca_3000/domain/models/study_progress.dart';
import 'package:k_voca_3000/domain/models/word.dart';

void main() {
  late AppDatabase database;

  setUp(() {
    database = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await database.close();
  });

  group('AppDatabase schema & relations', () {
    test('단어·구문·조인 링크·학습 기록을 저장하고 isDirty 레코드를 조회한다', () async {
      final now = DateTime.utc(2026, 12, 1, 12);

      await database.into(database.words).insert(
        WordsCompanion.insert(
          id: 'w_0012',
          headword: 'act',
          level: WordLevel.elementary.name,
        ),
      );

      await database.into(database.grammarSentences).insert(
        GrammarSentencesCompanion.insert(
          id: 's_0001',
          englishText: 'Act now.',
          koreanTranslation: '지금 행동하라.',
          grammarCategory: GrammarCategory.sentencePatternsAndVoice.name,
          curriculumFormId: 10,
          curriculumFormName: 'Sentence Patterns',
          recommendedSchoolLevel: SchoolLevel.elementary.name,
        ),
      );

      await database.into(database.sentenceWordLinks).insert(
        SentenceWordLinksCompanion.insert(
          sentenceId: 's_0001',
          wordId: 'w_0012',
        ),
      );

      await database.studyProgressDao.upsertProgress(
        StudyProgressRecordsCompanion.insert(
          wordId: 'w_0012',
          stability: 2.5,
          difficulty: 5.0,
          elapsedDays: 0,
          scheduledDays: 3,
          repetitions: 1,
          lapses: 0,
          state: FsrsState.review.name,
          dueAt: now.add(const Duration(days: 3)),
          updatedAt: now,
        ),
      );

      final dirtyRecords = await database.studyProgressDao.selectDirtyRecords();
      expect(dirtyRecords, hasLength(1));
      expect(dirtyRecords.first.wordId, 'w_0012');

      final links = await database.grammarDao.selectWordLinksForSentences(
        const <String>['s_0001'],
      );
      expect(links, hasLength(1));
      expect(links.first.wordId, 'w_0012');

      // 학습 기록이 연결된 단어는 DELETE 시도 시 KeyAction.restrict로 보호되어야 함
      await expectLater(
        () => (database.delete(
          database.words,
        )..where((word) => word.id.equals('w_0012'))).go(),
        throwsA(isA<SqliteException>()),
      );
    });

    test('존재하지 않는 단어 ID로 학습 기록 삽입 시 외래 키 제약이 동작한다', () async {
      final now = DateTime.utc(2026, 12, 1, 12);

      await expectLater(
        () => database.studyProgressDao.upsertProgress(
          StudyProgressRecordsCompanion.insert(
            wordId: 'w_9999',
            stability: 1.0,
            difficulty: 5.0,
            elapsedDays: 0,
            scheduledDays: 1,
            repetitions: 1,
            lapses: 0,
            state: FsrsState.learning.name,
            dueAt: now,
            updatedAt: now,
          ),
        ),
        throwsA(isA<SqliteException>()),
      );
    });
  });
}
