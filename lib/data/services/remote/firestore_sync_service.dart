import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:k_voca_3000/data/services/remote/remote_services.dart';
import 'package:k_voca_3000/domain/models/grammar_sentence.dart';
import 'package:k_voca_3000/domain/models/study_progress.dart';
import 'package:k_voca_3000/domain/models/user_activity.dart';
import 'package:k_voca_3000/domain/models/user_bookmark.dart';
import 'package:k_voca_3000/domain/models/word.dart';
import 'package:k_voca_3000/utils/app_exception.dart';

/// Cloud Firestore `WriteBatch` 500건 제한에 여유를 둔 안전한 청크 크기.
const int _firestoreBatchChunkSize = 400;

/// Cloud Firestore의 `users/{userId}` 하위 4개 컬렉션과 통신하는 [SyncService] 구현체입니다.
///
/// 모든 직렬화 페이로드는 `firestore.rules`의 `hasOnly`/`hasAll` 스키마 검증 규칙을
/// 엄격히 준수합니다(`isDirty` 로컬 전용 필드는 업로드하지 않습니다).
final class FirestoreSyncService implements SyncService {
  /// [firestore] 인스턴스를 주입받아 [FirestoreSyncService]를 생성합니다.
  FirestoreSyncService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> _userRoot(String userId) {
    return _firestore.collection('users').doc(userId);
  }

  /// 플랫폼(Dart VM 6자리 / Web JS 3자리) 간 문자열 범위 비교 오차를 없애기 위해
  /// 모든 UTC 시각을 27자 고정폭(`YYYY-MM-DDTHH:MM:SS.mmmmmmZ`)으로 정규화합니다.
  static String formatIso8601Utc(DateTime dateTime) {
    final utc = dateTime.toUtc();
    final year = utc.year.toString().padLeft(4, '0');
    final month = utc.month.toString().padLeft(2, '0');
    final day = utc.day.toString().padLeft(2, '0');
    final hour = utc.hour.toString().padLeft(2, '0');
    final minute = utc.minute.toString().padLeft(2, '0');
    final second = utc.second.toString().padLeft(2, '0');
    final millisecond = utc.millisecond.toString().padLeft(3, '0');
    final microsecond = utc.microsecond.toString().padLeft(3, '0');
    return '$year-$month-${day}T$hour:$minute:$second.$millisecond${microsecond}Z';
  }

  /// [updatedAfter]가 주어지면 서버 수신 시각(`serverSyncedAt >= Timestamp`) 조건을 적용한
  /// 증분 쿼리를 반환합니다.
  ///
  /// 오프라인 장기 지연 기기가 과거 클라이언트 `updatedAt`으로 업로드하더라도
  /// 서버가 부여한 `serverSyncedAt`은 업로드 시점 시각이 되므로 타 기기 증분 Pull 누락을 방지합니다.
  Query<Map<String, dynamic>> _buildDeltaQuery(
    CollectionReference<Map<String, dynamic>> collection,
    DateTime? updatedAfter,
  ) {
    if (updatedAfter == null) {
      return collection;
    }
    return collection.where(
      'serverSyncedAt',
      isGreaterThanOrEqualTo: Timestamp.fromDate(updatedAfter.toUtc()),
    );
  }

  @override
  Future<void> pushStudyProgress({
    required String userId,
    required List<StudyProgress> dirtyRecords,
  }) async {
    if (dirtyRecords.isEmpty) {
      return;
    }
    await _guardFirestore(() async {
      final collection = _userRoot(userId).collection('studyProgress');
      for (
        var offset = 0;
        offset < dirtyRecords.length;
        offset += _firestoreBatchChunkSize
      ) {
        final chunk = dirtyRecords.skip(offset).take(_firestoreBatchChunkSize);
        final batch = _firestore.batch();
        for (final record in chunk) {
          batch.set(collection.doc(record.wordId), <String, Object?>{
            'wordId': record.wordId,
            'stability': record.stability,
            'difficulty': record.difficulty,
            'elapsedDays': record.elapsedDays,
            'scheduledDays': record.scheduledDays,
            'repetitions': record.repetitions,
            'lapses': record.lapses,
            'state': record.state.name,
            'dueAt': formatIso8601Utc(record.dueAt),
            'lastReviewedAt': record.lastReviewedAt == null
                ? null
                : formatIso8601Utc(record.lastReviewedAt!),
            'updatedAt': formatIso8601Utc(record.updatedAt),
            'isExcluded': record.isExcluded,
            'serverSyncedAt': FieldValue.serverTimestamp(),
          });
        }
        await batch.commit();
      }
    });
  }

  @override
  Future<List<StudyProgress>> pullStudyProgress({
    required String userId,
    DateTime? updatedAfter,
  }) async {
    return _guardFirestore(() async {
      final snapshot = await _buildDeltaQuery(
        _userRoot(userId).collection('studyProgress'),
        updatedAfter,
      ).get();
      return snapshot.docs
          .map((doc) {
            final data = doc.data();
            final lastReviewedRaw = data['lastReviewedAt'] as String?;
            return StudyProgress(
              wordId: data['wordId'] as String,
              stability: (data['stability'] as num).toDouble(),
              difficulty: (data['difficulty'] as num).toDouble(),
              elapsedDays: (data['elapsedDays'] as num).toInt(),
              scheduledDays: (data['scheduledDays'] as num).toInt(),
              repetitions: (data['repetitions'] as num).toInt(),
              lapses: (data['lapses'] as num).toInt(),
              state: FsrsState.values.byName(data['state'] as String),
              dueAt: DateTime.parse(data['dueAt'] as String).toUtc(),
              lastReviewedAt: lastReviewedRaw == null
                  ? null
                  : DateTime.parse(lastReviewedRaw).toUtc(),
              updatedAt: DateTime.parse(data['updatedAt'] as String).toUtc(),
              isExcluded: data['isExcluded'] as bool? ?? false,
              isDirty: false,
            );
          })
          .toList(growable: false);
    });
  }

  @override
  Future<void> pushGrammarAttempts({
    required String userId,
    required List<GrammarAttempt> dirtyAttempts,
  }) async {
    if (dirtyAttempts.isEmpty) {
      return;
    }
    await _guardFirestore(() async {
      final collection = _userRoot(userId).collection('grammarAttempts');
      for (
        var offset = 0;
        offset < dirtyAttempts.length;
        offset += _firestoreBatchChunkSize
      ) {
        final chunk = dirtyAttempts.skip(offset).take(_firestoreBatchChunkSize);
        final batch = _firestore.batch();
        for (final attempt in chunk) {
          batch.set(collection.doc(attempt.sentenceId), <String, Object?>{
            'sentenceId': attempt.sentenceId,
            'isCorrect': attempt.isCorrect,
            'wrongCount': attempt.wrongCount,
            'lastAttemptedAt': formatIso8601Utc(attempt.lastAttemptedAt),
            'updatedAt': formatIso8601Utc(attempt.updatedAt),
            'serverSyncedAt': FieldValue.serverTimestamp(),
          });
        }
        await batch.commit();
      }
    });
  }

  @override
  Future<List<GrammarAttempt>> pullGrammarAttempts({
    required String userId,
    DateTime? updatedAfter,
  }) async {
    return _guardFirestore(() async {
      final snapshot = await _buildDeltaQuery(
        _userRoot(userId).collection('grammarAttempts'),
        updatedAfter,
      ).get();
      return snapshot.docs
          .map((doc) {
            final data = doc.data();
            return GrammarAttempt(
              sentenceId: data['sentenceId'] as String,
              isCorrect: data['isCorrect'] as bool,
              wrongCount: (data['wrongCount'] as num).toInt(),
              lastAttemptedAt: DateTime.parse(
                data['lastAttemptedAt'] as String,
              ).toUtc(),
              updatedAt: DateTime.parse(data['updatedAt'] as String).toUtc(),
              isDirty: false,
            );
          })
          .toList(growable: false);
    });
  }

  @override
  Future<void> pushUserPreferences({
    required String userId,
    required UserPreferences preferences,
  }) async {
    await _guardFirestore(() async {
      await _userRoot(userId).collection('preferences').doc('default').set(
        <String, Object?>{
          'selectedWordLevels': preferences.selectedWordLevels
              .map((level) => level.name)
              .toList(growable: false),
          'hideMasteredWords': preferences.hideMasteredWords,
          'selectedGrammarCategories': preferences.selectedGrammarCategories
              .map((category) => category.name)
              .toList(growable: false),
          'updatedAt': formatIso8601Utc(preferences.updatedAt),
        },
      );
    });
  }

  @override
  Future<UserPreferences?> pullUserPreferences({
    required String userId,
  }) async {
    return _guardFirestore(() async {
      final doc = await _userRoot(
        userId,
      ).collection('preferences').doc('default').get();
      final data = doc.data();
      if (!doc.exists || data == null) {
        return null;
      }
      final levels = (data['selectedWordLevels'] as List<dynamic>)
          .map((raw) => WordLevel.values.byName(raw as String))
          .toList(growable: false);
      final categories = (data['selectedGrammarCategories'] as List<dynamic>)
          .map((raw) => GrammarCategory.values.byName(raw as String))
          .toList(growable: false);
      return UserPreferences(
        selectedWordLevels: List<WordLevel>.unmodifiable(levels),
        hideMasteredWords: data['hideMasteredWords'] as bool? ?? false,
        selectedGrammarCategories: List<GrammarCategory>.unmodifiable(
          categories,
        ),
        updatedAt: DateTime.parse(data['updatedAt'] as String).toUtc(),
        isDirty: false,
      );
    });
  }

  @override
  Future<void> pushDailyLogs({
    required String userId,
    required List<DailyStudyLog> dirtyLogs,
  }) async {
    if (dirtyLogs.isEmpty) {
      return;
    }
    await _guardFirestore(() async {
      final collection = _userRoot(userId).collection('dailyLogs');
      for (
        var offset = 0;
        offset < dirtyLogs.length;
        offset += _firestoreBatchChunkSize
      ) {
        final chunk = dirtyLogs.skip(offset).take(_firestoreBatchChunkSize);
        final batch = _firestore.batch();
        for (final log in chunk) {
          batch.set(collection.doc(log.dateKey), <String, Object?>{
            'dateKey': log.dateKey,
            'vocabCount': log.vocabCount,
            'grammarCount': log.grammarCount,
            'updatedAt': formatIso8601Utc(log.updatedAt),
            'serverSyncedAt': FieldValue.serverTimestamp(),
          });
        }
        await batch.commit();
      }
    });
  }

  @override
  Future<List<DailyStudyLog>> pullDailyLogs({
    required String userId,
    DateTime? updatedAfter,
  }) async {
    return _guardFirestore(() async {
      final snapshot = await _buildDeltaQuery(
        _userRoot(userId).collection('dailyLogs'),
        updatedAfter,
      ).get();
      return snapshot.docs
          .map((doc) {
            final data = doc.data();
            return DailyStudyLog(
              dateKey: data['dateKey'] as String,
              vocabCount: (data['vocabCount'] as num).toInt(),
              grammarCount: (data['grammarCount'] as num).toInt(),
              updatedAt: DateTime.parse(data['updatedAt'] as String).toUtc(),
              isDirty: false,
            );
          })
          .toList(growable: false);
    });
  }

  @override
  Future<void> pushBookmarks({
    required String userId,
    required List<UserBookmark> dirtyBookmarks,
  }) async {
    if (dirtyBookmarks.isEmpty) {
      return;
    }
    await _guardFirestore(() async {
      final collection = _userRoot(userId).collection('bookmarks');
      for (
        var offset = 0;
        offset < dirtyBookmarks.length;
        offset += _firestoreBatchChunkSize
      ) {
        final chunk = dirtyBookmarks
            .skip(offset)
            .take(_firestoreBatchChunkSize);
        final batch = _firestore.batch();
        for (final bookmark in chunk) {
          batch.set(collection.doc(bookmark.bookmarkId), <String, Object?>{
            'bookmarkId': bookmark.bookmarkId,
            'itemType': bookmark.itemType.name,
            'itemId': bookmark.itemId,
            'isBookmarked': bookmark.isBookmarked,
            'updatedAt': formatIso8601Utc(bookmark.updatedAt),
            'serverSyncedAt': FieldValue.serverTimestamp(),
          });
        }
        await batch.commit();
      }
    });
  }

  @override
  Future<List<UserBookmark>> pullBookmarks({
    required String userId,
    DateTime? updatedAfter,
  }) async {
    return _guardFirestore(() async {
      final snapshot = await _buildDeltaQuery(
        _userRoot(userId).collection('bookmarks'),
        updatedAfter,
      ).get();
      return snapshot.docs
          .map((doc) {
            final data = doc.data();
            return UserBookmark(
              itemType: BookmarkItemType.values.byName(
                data['itemType'] as String,
              ),
              itemId: data['itemId'] as String,
              isBookmarked: data['isBookmarked'] as bool,
              updatedAt: DateTime.parse(data['updatedAt'] as String).toUtc(),
              isDirty: false,
            );
          })
          .toList(growable: false);
    });
  }

  @override
  Future<void> deleteAllUserData({required String userId}) async {
    await _guardFirestore(() async {
      final userRoot = _userRoot(userId);
      for (final collectionName in const <String>[
        'studyProgress',
        'grammarAttempts',
        'dailyLogs',
        'bookmarks',
      ]) {
        await _deleteCollectionInChunks(userRoot.collection(collectionName));
      }
      final preferencesRef = userRoot.collection('preferences').doc('default');
      final preferencesSnapshot = await preferencesRef.get();
      if (preferencesSnapshot.exists) {
        await preferencesRef.delete();
      }
    });
  }

  Future<void> _deleteCollectionInChunks(
    CollectionReference<Map<String, dynamic>> collection,
  ) async {
    while (true) {
      final snapshot = await collection.limit(_firestoreBatchChunkSize).get();
      if (snapshot.docs.isEmpty) {
        return;
      }
      final batch = _firestore.batch();
      for (final doc in snapshot.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
      if (snapshot.docs.length < _firestoreBatchChunkSize) {
        return;
      }
    }
  }

  Future<T> _guardFirestore<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on AppException {
      rethrow;
    } on FirebaseException catch (error) {
      throw RemoteServiceException(
        userMessage: '클라우드 동기화 중 오류가 발생했습니다. (${error.code})',
        cause: error,
      );
    } on TypeError catch (error) {
      throw RemoteServiceException(
        userMessage: '클라우드 동기화 데이터 형식이 올바르지 않습니다.',
        cause: error,
      );
    } on ArgumentError catch (error) {
      throw RemoteServiceException(
        userMessage: '클라우드 동기화 데이터 값이 올바르지 않습니다.',
        cause: error,
      );
    } on FormatException catch (error) {
      throw RemoteServiceException(
        userMessage: '클라우드 동기화 날짜 형식이 올바르지 않습니다.',
        cause: error,
      );
    } on Exception catch (error) {
      throw RemoteServiceException(
        userMessage: '클라우드 동기화 중 오류가 발생했습니다.',
        cause: error,
      );
    }
  }
}
