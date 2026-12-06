import 'package:firebase_core/firebase_core.dart';
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:k_voca_3000/data/repositories/bookmark/bookmark_repository.dart';
import 'package:k_voca_3000/data/repositories/bookmark/bookmark_repository_local.dart';
import 'package:k_voca_3000/data/repositories/content_sync/content_sync_repository.dart';
import 'package:k_voca_3000/data/repositories/content_sync/content_sync_repository_local.dart';
import 'package:k_voca_3000/data/repositories/grammar/grammar_repository.dart';
import 'package:k_voca_3000/data/repositories/grammar/grammar_repository_local.dart';
import 'package:k_voca_3000/data/repositories/study_progress/study_progress_repository.dart';
import 'package:k_voca_3000/data/repositories/study_progress/study_progress_repository_local.dart';
import 'package:k_voca_3000/data/repositories/user_activity/user_activity_repository.dart';
import 'package:k_voca_3000/data/repositories/user_activity/user_activity_repository_local.dart';
import 'package:k_voca_3000/data/repositories/vocab/vocab_repository.dart';
import 'package:k_voca_3000/data/repositories/vocab/vocab_repository_local.dart';
import 'package:k_voca_3000/data/services/local/asset_bundle_loader_service.dart';
import 'package:k_voca_3000/data/services/local/bookmark_local_service.dart';
import 'package:k_voca_3000/data/services/local/content_sync_local_service.dart';
import 'package:k_voca_3000/data/services/local/database/app_database.dart';
import 'package:k_voca_3000/data/services/local/tts_service.dart';
import 'package:k_voca_3000/data/services/local/grammar_local_service.dart';
import 'package:k_voca_3000/data/services/local/study_progress_local_service.dart';
import 'package:k_voca_3000/data/services/local/user_activity_local_service.dart';
import 'package:k_voca_3000/data/services/local/vocab_local_service.dart';
import 'package:k_voca_3000/data/services/remote/firebase_auth_service.dart';
import 'package:k_voca_3000/data/services/remote/firebase_remote_content_service.dart';
import 'package:k_voca_3000/data/services/remote/firestore_sync_service.dart';
import 'package:k_voca_3000/data/services/remote/network_status_service.dart';
import 'package:k_voca_3000/data/services/remote/remote_services.dart';
import 'package:k_voca_3000/domain/models/study_progress.dart';
import 'package:k_voca_3000/domain/models/user_activity.dart';
import 'package:k_voca_3000/domain/models/user_bookmark.dart';
import 'package:k_voca_3000/domain/use_cases/fsrs_config.dart';
import 'package:k_voca_3000/domain/use_cases/auto_sync_coordinator.dart';
import 'package:k_voca_3000/domain/use_cases/fsrs_scheduler_use_case.dart';
import 'package:k_voca_3000/domain/use_cases/recommend_grammar_sentences_use_case.dart';
import 'package:k_voca_3000/domain/use_cases/sync_user_data_use_case.dart';

// ---------------------------------------------------------------------------
// Local & Remote Services
// ---------------------------------------------------------------------------

/// 온디바이스 영어 발음 재생(TTS) 서비스 Provider.
final Provider<TtsService> ttsServiceProvider = Provider<TtsService>((ref) {
  final service = createPlatformTtsService();
  ref.onDispose(() => unawaited(service.dispose()));
  return service;
});

/// 현재 기기·브라우저에서 영어 TTS 재생이 가능한지 비동기로 조회하는 Provider.
///
/// 미지원 환경(`false`)에서는 UI가 발음 버튼 자체를 숨깁니다.
final FutureProvider<bool> ttsAvailabilityProvider = FutureProvider<bool>((
  ref,
) {
  return ref.watch(ttsServiceProvider).checkAvailability();
});

/// Drift 로컬 데이터베이스 싱글턴 Provider (컨테이너 해제 시 자동 close).
final Provider<AppDatabase> appDatabaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase();
  ref.onDispose(database.close);
  return database;
});

/// 어휘 로컬 서비스 Provider.
final Provider<VocabLocalService> vocabLocalServiceProvider =
    Provider<VocabLocalService>(
      (ref) => VocabLocalService(
        vocabDao: ref.watch(appDatabaseProvider).vocabDao,
      ),
    );

/// 구문·풀이 기록 로컬 서비스 Provider.
final Provider<GrammarLocalService> grammarLocalServiceProvider =
    Provider<GrammarLocalService>(
      (ref) => GrammarLocalService(
        grammarDao: ref.watch(appDatabaseProvider).grammarDao,
      ),
    );

/// 학습 진도 로컬 서비스 Provider.
final Provider<StudyProgressLocalService> studyProgressLocalServiceProvider =
    Provider<StudyProgressLocalService>(
      (ref) => StudyProgressLocalService(
        studyProgressDao: ref.watch(appDatabaseProvider).studyProgressDao,
      ),
    );

/// 정적 번들 시딩 로컬 서비스 Provider.
final Provider<ContentSyncLocalService> contentSyncLocalServiceProvider =
    Provider<ContentSyncLocalService>(
      (ref) => ContentSyncLocalService(
        contentSyncDao: ref.watch(appDatabaseProvider).contentSyncDao,
      ),
    );

/// 사용자 학습 옵션·일별 활동 로컬 서비스 Provider.
final Provider<UserActivityLocalService> userActivityLocalServiceProvider =
    Provider<UserActivityLocalService>(
      (ref) => UserActivityLocalService(
        userActivityDao: ref.watch(appDatabaseProvider).userActivityDao,
      ),
    );

/// 단어·구문 통합 북마크 로컬 서비스 Provider.
final Provider<BookmarkLocalService> bookmarkLocalServiceProvider =
    Provider<BookmarkLocalService>(
      (ref) => BookmarkLocalService(
        bookmarkDao: ref.watch(appDatabaseProvider).bookmarkDao,
      ),
    );

/// 앱 내장 정적 JSON 에셋 로더 Provider.
final Provider<AssetBundleLoaderService> assetBundleLoaderServiceProvider =
    Provider<AssetBundleLoaderService>((ref) => AssetBundleLoaderService());

/// 사용자 인증 서비스 Provider (Firebase 초기화 환경에서는 [FirebaseAuthService] 사용).
final Provider<AuthService> authServiceProvider = Provider<AuthService>(
  (ref) => Firebase.apps.isNotEmpty
      ? FirebaseAuthService()
      : const NoOpAuthService(),
);

/// 현재 인증 사용자 상태를 전 계층에 전파하는 반응형 StreamProvider입니다.
final StreamProvider<AuthUser?> authUserStreamProvider =
    StreamProvider<AuthUser?>(
      (ref) => ref.watch(authServiceProvider).watchUser(),
    );

/// 클라우드 동기화 서비스 Provider (Firebase 초기화 환경에서는 [FirestoreSyncService] 사용).
final Provider<SyncService> syncServiceProvider = Provider<SyncService>(
  (ref) => Firebase.apps.isNotEmpty
      ? FirestoreSyncService()
      : const NoOpSyncService(),
);

/// 원격 정적 번들 업데이트 서비스 Provider (Firebase 초기화 환경에서는 [FirebaseRemoteContentService] 사용).
final Provider<RemoteContentService> remoteContentServiceProvider =
    Provider<RemoteContentService>(
      (ref) => Firebase.apps.isNotEmpty
          ? FirebaseRemoteContentService()
          : const NoOpRemoteContentService(),
    );

/// 기기 네트워크 연결 상태 감지 서비스 Provider.
final Provider<NetworkStatusService> networkStatusServiceProvider =
    Provider<NetworkStatusService>(
      (ref) => Firebase.apps.isNotEmpty
          ? ConnectivityNetworkStatusService()
          : const AlwaysOnlineNetworkStatusService(),
    );

/// 실시간 네트워크 온라인 여부(`true`: 온라인, `false`: 오프라인)를 전파하는 StreamProvider입니다.
final StreamProvider<bool> isOnlineStreamProvider = StreamProvider<bool>(
  (ref) => ref.watch(networkStatusServiceProvider).watchIsOnline(),
);

// ---------------------------------------------------------------------------
// Repositories (Drift 의존성 완전 격리 — LocalService만 주입)
// ---------------------------------------------------------------------------

/// 기본 어휘 Repository Provider.
final Provider<VocabRepository> vocabRepositoryProvider =
    Provider<VocabRepository>(
      (ref) => VocabRepositoryLocal(
        vocabLocalService: ref.watch(vocabLocalServiceProvider),
      ),
    );

/// 구문·문법 Repository Provider.
final Provider<GrammarRepository> grammarRepositoryProvider =
    Provider<GrammarRepository>(
      (ref) => GrammarRepositoryLocal(
        grammarLocalService: ref.watch(grammarLocalServiceProvider),
      ),
    );

/// FSRS 학습 진도 Repository Provider.
final Provider<StudyProgressRepository> studyProgressRepositoryProvider =
    Provider<StudyProgressRepository>(
      (ref) => StudyProgressRepositoryLocal(
        studyProgressLocalService: ref.watch(studyProgressLocalServiceProvider),
      ),
    );

/// 학습 진도 변경 사항을 전 계층에 단방향으로 전파하는 반응형 StreamProvider입니다.
final StreamProvider<Map<String, StudyProgress>> studyProgressStreamProvider =
    StreamProvider<Map<String, StudyProgress>>(
      (ref) => ref.watch(studyProgressRepositoryProvider).watchAllProgressMap(),
    );

/// 정적 콘텐츠 시딩 및 원격 번들 갱신 Repository Provider.
final Provider<ContentSyncRepository> contentSyncRepositoryProvider =
    Provider<ContentSyncRepository>(
      (ref) => ContentSyncRepositoryLocal(
        contentSyncLocalService: ref.watch(contentSyncLocalServiceProvider),
        assetLoader: ref.watch(assetBundleLoaderServiceProvider),
        remoteContentService: ref.watch(remoteContentServiceProvider),
      ),
    );

/// 사용자 학습 옵션 및 일별 학습 잔디 Repository Provider.
final Provider<UserActivityRepository> userActivityRepositoryProvider =
    Provider<UserActivityRepository>(
      (ref) => UserActivityRepositoryLocal(
        localService: ref.watch(userActivityLocalServiceProvider),
      ),
    );

/// 단어·구문 통합 북마크 Repository Provider.
final Provider<BookmarkRepository> bookmarkRepositoryProvider =
    Provider<BookmarkRepository>(
      (ref) => BookmarkRepositoryLocal(
        bookmarkLocalService: ref.watch(bookmarkLocalServiceProvider),
      ),
    );

/// 활성 단어 북마크 ID 집합을 실시간 전파하는 StreamProvider입니다.
final StreamProvider<Set<String>> bookmarkedWordIdsStreamProvider =
    StreamProvider<Set<String>>(
      (ref) => ref
          .watch(bookmarkRepositoryProvider)
          .watchActiveIdsByType(BookmarkItemType.word),
    );

/// 활성 구문 북마크 ID 집합을 실시간 전파하는 StreamProvider입니다.
final StreamProvider<Set<String>> bookmarkedSentenceIdsStreamProvider =
    StreamProvider<Set<String>>(
      (ref) => ref
          .watch(bookmarkRepositoryProvider)
          .watchActiveIdsByType(BookmarkItemType.sentence),
    );

/// 최근 12주(84일) 일별 학습 기록 변경을 홈 대시보드에 전파하는 반응형 StreamProvider입니다.
final StreamProvider<Map<String, DailyStudyLog>> recentDailyLogsStreamProvider =
    StreamProvider<Map<String, DailyStudyLog>>((ref) {
      final today = DateTime.now();
      final minDate = DateTime(today.year, today.month, today.day)
          .subtract(const Duration(days: 119));
      final minDateKey = DailyStudyLog.formatDateKey(minDate);
      return ref
          .watch(userActivityRepositoryProvider)
          .watchDailyLogsSince(minDateKey);
    });

// ---------------------------------------------------------------------------
// Domain Use Cases
// ---------------------------------------------------------------------------

/// FSRS-5 기본 설정 Provider.
final Provider<FsrsConfig> fsrsConfigProvider = Provider<FsrsConfig>(
  (ref) => const FsrsConfig(),
);

/// FSRS-5 복습 스케줄러 UseCase Provider.
final Provider<FsrsSchedulerUseCase> fsrsSchedulerUseCaseProvider =
    Provider<FsrsSchedulerUseCase>(
      (ref) => FsrsSchedulerUseCase(
        defaultConfig: ref.watch(fsrsConfigProvider),
      ),
    );

/// Track 1 → Track 2 연계 구문 추천 UseCase Provider.
final Provider<RecommendGrammarSentencesUseCase>
recommendGrammarSentencesUseCaseProvider =
    Provider<RecommendGrammarSentencesUseCase>(
      (ref) => RecommendGrammarSentencesUseCase(
        grammarRepository: ref.watch(grammarRepositoryProvider),
        studyProgressRepository: ref.watch(studyProgressRepositoryProvider),
      ),
    );

/// 로컬 Drift DB와 Cloud Firestore 간 양방향 동기화 UseCase Provider.
final Provider<SyncUserDataUseCase> syncUserDataUseCaseProvider =
    Provider<SyncUserDataUseCase>(
      (ref) => SyncUserDataUseCase(
        studyProgressRepository: ref.watch(studyProgressRepositoryProvider),
        grammarRepository: ref.watch(grammarRepositoryProvider),
        userActivityRepository: ref.watch(userActivityRepositoryProvider),
        bookmarkRepository: ref.watch(bookmarkRepositoryProvider),
        syncService: ref.watch(syncServiceProvider),
      ),
    );

/// 로그인 사용자의 앱 시작 자동 Pull 및 학습·백그라운드 자동 백업 코디네이터 Provider.
final Provider<AutoSyncCoordinator> autoSyncCoordinatorProvider =
    Provider<AutoSyncCoordinator>((ref) {
      final coordinator = AutoSyncCoordinator(
        authService: ref.watch(authServiceProvider),
        networkStatusService: ref.watch(networkStatusServiceProvider),
        syncUserDataUseCase: ref.watch(syncUserDataUseCaseProvider),
      );
      ref.onDispose(coordinator.dispose);
      return coordinator;
    });
