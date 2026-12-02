import 'package:k_voca_3000/domain/models/word.dart';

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

  /// Track 2: 단어 연계 구문·문법 학습 경로.
  static const String grammarTrack = '/grammar';
}
