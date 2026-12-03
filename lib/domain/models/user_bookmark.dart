import 'package:flutter/foundation.dart';

/// 북마크 대상 학습 콘텐츠의 종류를 구분하는 열거형입니다.
enum BookmarkItemType {
  /// Track 1 기본 어휘 단어 (`Word.id`).
  word,

  /// Track 2 구문·문법 예문 (`GrammarSentence.id`).
  sentence,
}

/// 사용자의 단어 또는 구문 북마크 상태(Tombstone 기반 LWW 동기화 대상)입니다.
///
/// 북마크를 해제할 때 행을 물리 삭제하지 않고 `isBookmarked = false`와
/// 최신 `updatedAt`을 유지하여, 오프라인 기기 간 동기화 시 해제 상태가
/// 정확히 전파되도록 보장합니다.
@immutable
final class UserBookmark {
  /// [UserBookmark] 인스턴스를 생성합니다.
  const UserBookmark({
    required this.itemType,
    required this.itemId,
    required this.isBookmarked,
    required this.updatedAt,
    this.isDirty = true,
  });

  /// 북마크 대상 종류 (`word` 또는 `sentence`).
  final BookmarkItemType itemType;

  /// 대상 항목의 고유 식별자 (`wordId` 또는 `sentenceId`).
  final String itemId;

  /// 현재 북마크 활성화 여부 (`false`는 동기화용 해제 Tombstone).
  final bool isBookmarked;

  /// 클라우드 LWW 병합 기준 최종 수정 시각 (UTC).
  final DateTime updatedAt;

  /// 클라우드 미동기화 로컬 변경 여부.
  final bool isDirty;

  /// 로컬 SQLite PK 및 Firestore 문서 ID로 공용 사용하는 결정적 식별자입니다.
  ///
  /// 형식: `{itemType}_{itemId}` (예: `word_w_0001`, `sentence_s_0001`).
  String get bookmarkId => formatBookmarkId(itemType: itemType, itemId: itemId);

  /// [itemType]과 [itemId]로부터 결정적 북마크 문서 ID를 생성합니다.
  static String formatBookmarkId({
    required BookmarkItemType itemType,
    required String itemId,
  }) {
    return '${itemType.name}_$itemId';
  }

  /// 지정된 필드만 교체한 새 [UserBookmark] 불변 복사본을 반환합니다.
  UserBookmark copyWith({
    bool? isBookmarked,
    DateTime? updatedAt,
    bool? isDirty,
  }) {
    return UserBookmark(
      itemType: itemType,
      itemId: itemId,
      isBookmarked: isBookmarked ?? this.isBookmarked,
      updatedAt: updatedAt ?? this.updatedAt,
      isDirty: isDirty ?? this.isDirty,
    );
  }
}
