import 'package:k_voca_3000/domain/models/grammar_sentence.dart';
import 'package:k_voca_3000/domain/models/study_progress.dart';
import 'package:k_voca_3000/domain/models/word.dart';

/// 원격 서버에서 내려받은 정적 콘텐츠 번들 페이로드입니다.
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
/// 오프라인 기본 구성에서는 [NoOpAuthService]를 사용하며,
/// 클라우드 연동 시 Firebase Authentication 구현체로 교체합니다.
abstract interface class AuthService {
  /// 현재 로그인된 사용자 식별자. 비로그인 상태이면 `null`입니다.
  String? get currentUserId;

  /// 인증 상태 변경 스트림 (로그인 시 사용자 ID, 로그아웃 시 `null`).
  Stream<String?> watchUserId();

  /// 익명 또는 소셜 로그인을 수행하고 사용자 식별자를 반환합니다.
  Future<String> signIn();

  /// 현재 세션을 로그아웃합니다.
  Future<void> signOut();
}

/// 개인 학습 기록 클라우드 동기화 인프라 추상 인터페이스입니다.
///
/// 클라우드 연동 시 Cloud Firestore 구현체로 교체합니다.
abstract interface class SyncService {
  /// 로컬에서 변경된(`isDirty == true`) 단어 학습 기록을 원격에 업로드합니다.
  Future<void> pushStudyProgress({
    required String userId,
    required List<StudyProgress> dirtyRecords,
  });

  /// 지정 시각 [since] 이후 원격에서 갱신된 단어 학습 기록을 내려받습니다.
  Future<List<StudyProgress>> pullStudyProgressSince({
    required String userId,
    DateTime? since,
  });

  /// 로컬에서 변경된(`isDirty == true`) Track 2 구문 풀이 기록을 원격에 업로드합니다.
  Future<void> pushGrammarAttempts({
    required String userId,
    required List<GrammarAttempt> dirtyAttempts,
  });
}

/// 원격 정적 어휘·구문 번들 조회 및 다운로드 추상 인터페이스입니다.
///
/// 원격 번들 배포 연동 시 Firebase Storage 구현체로 교체합니다.
abstract interface class RemoteContentService {
  /// 원격 최신 번들의 [BundleManifest]를 조회합니다.
  Future<BundleManifest?> fetchLatestManifest();

  /// 최신 번들 전체 페이로드를 다운로드합니다.
  Future<RemoteContentBundle> downloadLatestBundle();
}

/// 오프라인 전용 구성에서 사용하는 비활성 [AuthService] 구현체입니다.
final class NoOpAuthService implements AuthService {
  /// [NoOpAuthService] 인스턴스를 생성합니다.
  const NoOpAuthService();

  @override
  String? get currentUserId => null;

  @override
  Stream<String?> watchUserId() => Stream<String?>.value(null);

  @override
  Future<String> signIn() async {
    throw UnsupportedError('클라우드 로그인은 Phase 4 Firebase 연동 후 활성화됩니다.');
  }

  @override
  Future<void> signOut() async {}
}

/// 오프라인 전용 구성에서 사용하는 비활성 [SyncService] 구현체입니다.
final class NoOpSyncService implements SyncService {
  /// [NoOpSyncService] 인스턴스를 생성합니다.
  const NoOpSyncService();

  @override
  Future<void> pushStudyProgress({
    required String userId,
    required List<StudyProgress> dirtyRecords,
  }) async {}

  @override
  Future<List<StudyProgress>> pullStudyProgressSince({
    required String userId,
    DateTime? since,
  }) async => const <StudyProgress>[];

  @override
  Future<void> pushGrammarAttempts({
    required String userId,
    required List<GrammarAttempt> dirtyAttempts,
  }) async {}
}

/// 오프라인 전용 구성에서 사용하는 비활성 [RemoteContentService] 구현체입니다.
final class NoOpRemoteContentService implements RemoteContentService {
  /// [NoOpRemoteContentService] 인스턴스를 생성합니다.
  const NoOpRemoteContentService();

  @override
  Future<BundleManifest?> fetchLatestManifest() async => null;

  @override
  Future<RemoteContentBundle> downloadLatestBundle() async {
    throw UnsupportedError('원격 번들 다운로드는 Phase 4 Firebase 연동 후 활성화됩니다.');
  }
}
