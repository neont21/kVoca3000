import 'package:flutter/foundation.dart';
import 'package:k_voca_3000/domain/models/grammar_sentence.dart';
import 'package:k_voca_3000/domain/models/study_progress.dart';
import 'package:k_voca_3000/domain/models/user_activity.dart';
import 'package:k_voca_3000/domain/models/user_bookmark.dart';
import 'package:k_voca_3000/domain/models/word.dart';

/// 인증된 사용자 계정의 불변 요약 모델입니다.
@immutable
final class AuthUser {
  /// [AuthUser] 인스턴스를 생성합니다.
  const AuthUser({
    required this.userId,
    this.email,
    this.displayName,
    this.providerLabel,
  });

  /// Firebase Authentication 고유 사용자 식별자 (`uid`).
  final String userId;

  /// 사용자의 이메일 주소 (Apple 비공개 이메일 포함, 선택).
  final String? email;

  /// 사용자의 표시 이름 (선택).
  final String? displayName;

  /// 로그인에 사용한 소셜 공급자 표시명 (예: `Google`, `Apple`).
  final String? providerLabel;
}

/// 원격 서버에서 내려받은 정적 콘텐츠 번들 페이로드입니다.
@immutable
final class RemoteContentBundle {
  /// [RemoteContentBundle] 인스턴스를 생성합니다.
  const RemoteContentBundle({
    required this.manifest,
    required this.words,
    required this.sentences,
  });

  /// 원격 번들 버전 및 SHA-256 매니페스트.
  final BundleManifest manifest;

  /// 원격 번들의 3,000단어 목록.
  final List<Word> words;

  /// 원격 번들의 구문·문법 예문 목록.
  final List<GrammarSentence> sentences;
}

/// 사용자 인증 인프라 추상 인터페이스입니다.
///
/// Google 및 Apple 소셜 로그인 전용으로 설계되었으며,
/// 오프라인·테스트 환경에서는 [NoOpAuthService]를,
/// Firebase가 초기화된 환경에서는 `FirebaseAuthService` 구현체를 사용합니다.
abstract interface class AuthService {
  /// 현재 로그인된 사용자 정보. 비로그인 상태이면 `null`입니다.
  AuthUser? get currentUser;

  /// 인증 상태 변경 스트림 (로그인 시 [AuthUser], 로그아웃 시 `null`).
  Stream<AuthUser?> watchUser();

  /// Google 계정으로 로그인하고 인증된 사용자 정보를 반환합니다.
  Future<AuthUser> signInWithGoogle();

  /// Apple 계정(Sign in with Apple)으로 로그인하고 인증된 사용자 정보를 반환합니다.
  Future<AuthUser> signInWithApple();

  /// 현재 세션을 로그아웃합니다.
  Future<void> signOut();

  /// 계정 탈퇴 등 민감한 작업 전 현재 소셜 공급자(Google/Apple)로 본인 재인증을 수행합니다.
  ///
  /// Firebase Auth의 `requires-recent-login` 정책으로 인한 부분 실패를 방지하기 위해
  /// 클라우드 데이터 삭제 이전에 반드시 선행 호출합니다.
  Future<void> reauthenticate();

  /// Sign in with Apple 등 외부 공급자의 토큰 폐기(`/auth/revoke`)가 필요한 경우 수행합니다.
  ///
  /// App Store 심사 가이드라인 5.1.1(v)에 따라 Apple 계정은 탈퇴 시 서버 측에서
  /// Apple 토큰을 폐기해야 하며, Google 계정 등 별도 폐기가 불필요한 경우에는 즉시 반환합니다.
  Future<void> revokeExternalTokenIfNeeded();

  /// 현재 로그인된 Firebase 계정을 영구 삭제(탈퇴)합니다.
  Future<void> deleteAccount();
}

/// 개인 학습 기록·옵션·일일 활동 클라우드 동기화 인프라 추상 인터페이스입니다.
abstract interface class SyncService {
  /// 로컬에서 변경된(`isDirty == true`) 단어 학습 진도를 원격에 업로드합니다.
  Future<void> pushStudyProgress({
    required String userId,
    required List<StudyProgress> dirtyRecords,
  });

  /// 원격에 저장된 사용자의 단어 학습 진도를 내려받습니다.
  ///
  /// [updatedAfter]가 지정되면 해당 UTC 시각 이상으로 수정된 문서만 증분 조회합니다.
  Future<List<StudyProgress>> pullStudyProgress({
    required String userId,
    DateTime? updatedAfter,
  });

  /// 로컬에서 변경된(`isDirty == true`) Track 2 구문 풀이 기록을 원격에 업로드합니다.
  Future<void> pushGrammarAttempts({
    required String userId,
    required List<GrammarAttempt> dirtyAttempts,
  });

  /// 원격에 저장된 사용자의 Track 2 구문 풀이 기록을 내려받습니다.
  ///
  /// [updatedAfter]가 지정되면 해당 UTC 시각 이상으로 수정된 문서만 증분 조회합니다.
  Future<List<GrammarAttempt>> pullGrammarAttempts({
    required String userId,
    DateTime? updatedAfter,
  });

  /// 사용자 학습 옵션을 원격에 업로드합니다.
  Future<void> pushUserPreferences({
    required String userId,
    required UserPreferences preferences,
  });

  /// 원격에 저장된 사용자 학습 옵션을 내려받습니다. 없으면 `null`을 반환합니다.
  Future<UserPreferences?> pullUserPreferences({required String userId});

  /// 로컬에서 변경된(`isDirty == true`) 일별 학습 기록을 원격에 업로드합니다.
  Future<void> pushDailyLogs({
    required String userId,
    required List<DailyStudyLog> dirtyLogs,
  });

  /// 원격에 저장된 사용자의 일별 학습 기록 목록을 내려받습니다.
  ///
  /// [updatedAfter]가 지정되면 해당 UTC 시각 이상으로 수정된 문서만 증분 조회합니다.
  Future<List<DailyStudyLog>> pullDailyLogs({
    required String userId,
    DateTime? updatedAfter,
  });

  /// 로컬에서 변경된(`isDirty == true`) 단어·구문 북마크를 원격에 업로드합니다.
  Future<void> pushBookmarks({
    required String userId,
    required List<UserBookmark> dirtyBookmarks,
  });

  /// 원격에 저장된 사용자의 단어·구문 북마크(Tombstone 포함)를 내려받습니다.
  ///
  /// [updatedAfter]가 지정되면 해당 UTC 시각 이상으로 수정된 문서만 증분 조회합니다.
  Future<List<UserBookmark>> pullBookmarks({
    required String userId,
    DateTime? updatedAfter,
  });

  /// 계정 탈퇴 시 원격에 저장된 사용자의 모든 하위 컬렉션 문서를 영구 삭제합니다.
  Future<void> deleteAllUserData({required String userId});
}

/// 원격 정적 어휘·구문 번들 조회 및 다운로드 추상 인터페이스입니다.
abstract interface class RemoteContentService {
  /// 원격 최신 번들의 [BundleManifest]를 조회합니다.
  Future<BundleManifest?> fetchLatestManifest();

  /// 최신 번들 전체 페이로드를 다운로드합니다.
  Future<RemoteContentBundle> downloadLatestBundle();
}

/// 오프라인 및 테스트 환경에서 사용하는 비활성 [AuthService] 구현체입니다.
final class NoOpAuthService implements AuthService {
  /// [NoOpAuthService] 인스턴스를 생성합니다.
  const NoOpAuthService();

  @override
  AuthUser? get currentUser => null;

  @override
  Stream<AuthUser?> watchUser() => Stream<AuthUser?>.value(null);

  @override
  Future<AuthUser> signInWithGoogle() async {
    throw UnsupportedError('Firebase가 초기화되지 않아 Google 로그인을 수행할 수 없습니다.');
  }

  @override
  Future<AuthUser> signInWithApple() async {
    throw UnsupportedError('Firebase가 초기화되지 않아 Apple 로그인을 수행할 수 없습니다.');
  }

  @override
  Future<void> signOut() async {}

  @override
  Future<void> reauthenticate() async {}

  @override
  Future<void> revokeExternalTokenIfNeeded() async {}

  @override
  Future<void> deleteAccount() async {}
}

/// 오프라인 및 테스트 환경에서 사용하는 비활성 [SyncService] 구현체입니다.
final class NoOpSyncService implements SyncService {
  /// [NoOpSyncService] 인스턴스를 생성합니다.
  const NoOpSyncService();

  @override
  Future<void> pushStudyProgress({
    required String userId,
    required List<StudyProgress> dirtyRecords,
  }) async {}

  @override
  Future<List<StudyProgress>> pullStudyProgress({
    required String userId,
    DateTime? updatedAfter,
  }) async => const <StudyProgress>[];

  @override
  Future<void> pushGrammarAttempts({
    required String userId,
    required List<GrammarAttempt> dirtyAttempts,
  }) async {}

  @override
  Future<List<GrammarAttempt>> pullGrammarAttempts({
    required String userId,
    DateTime? updatedAfter,
  }) async => const <GrammarAttempt>[];

  @override
  Future<void> pushUserPreferences({
    required String userId,
    required UserPreferences preferences,
  }) async {}

  @override
  Future<UserPreferences?> pullUserPreferences({
    required String userId,
  }) async => null;

  @override
  Future<void> pushDailyLogs({
    required String userId,
    required List<DailyStudyLog> dirtyLogs,
  }) async {}

  @override
  Future<List<DailyStudyLog>> pullDailyLogs({
    required String userId,
    DateTime? updatedAfter,
  }) async => const <DailyStudyLog>[];

  @override
  Future<void> pushBookmarks({
    required String userId,
    required List<UserBookmark> dirtyBookmarks,
  }) async {}

  @override
  Future<List<UserBookmark>> pullBookmarks({
    required String userId,
    DateTime? updatedAfter,
  }) async => const <UserBookmark>[];

  @override
  Future<void> deleteAllUserData({required String userId}) async {}
}

/// 오프라인 전용 구성에서 사용하는 비활성 [RemoteContentService] 구현체입니다.
final class NoOpRemoteContentService implements RemoteContentService {
  /// [NoOpRemoteContentService] 인스턴스를 생성합니다.
  const NoOpRemoteContentService();

  @override
  Future<BundleManifest?> fetchLatestManifest() async => null;

  @override
  Future<RemoteContentBundle> downloadLatestBundle() async {
    throw UnsupportedError('원격 번들 다운로드는 아직 구성되지 않았습니다.');
  }
}
