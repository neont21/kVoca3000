import 'package:k_voca_3000/domain/models/word.dart';
import 'package:k_voca_3000/ui/vocab_track/view_models/vocab_track_ui_state.dart';

/// 애플리케이션의 모든 선언적 라우트 경로 상수를 정의합니다.
abstract final class AppRoutes {
  /// 홈 대시보드 경로.
  static const String home = '/';

  /// 홈 대시보드 하위 수준별 어휘 목록 상대 경로 세그먼트.
  static const String levelWordsSegment = 'levels/:levelName';

  /// 특정 어휘 수준([level])의 어휘 목록 경로를 생성합니다.
  static String levelWordsPath(WordLevel level) => '/levels/${level.name}';

  /// Track 1: 수준별 단어 학습 경로.
  static const String vocabTrack = '/vocab';

  /// Track 1 하위 북마크 단어장 상대 경로 세그먼트.
  static const String wordBookmarksSegment = 'bookmarks';

  /// Track 1 북마크 단어장 전체 경로.
  static const String wordBookmarks = '/vocab/bookmarks';

  /// Track 1 북마크 단어장 하위 집중 복습 상대 경로 세그먼트.
  static const String wordBookmarkStudySegment = 'study';

  /// 북마크 단어 집중 복습 경로([mode]: 플래시카드 또는 4지선다 퀴즈)를 생성합니다.
  static String wordBookmarkStudyPath(VocabStudyMode mode) =>
      '/vocab/bookmarks/study?mode=${mode.name}';

  /// Track 2: 단어 연계 구문·문법 학습 경로.
  static const String grammarTrack = '/grammar';

  /// Track 2 하위 북마크 구문장 상대 경로 세그먼트.
  static const String sentenceBookmarksSegment = 'bookmarks';

  /// Track 2 북마크 구문장 전체 경로.
  static const String sentenceBookmarks = '/grammar/bookmarks';
}
