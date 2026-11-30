import 'package:freezed_annotation/freezed_annotation.dart';

part 'word.freezed.dart';
part 'word.g.dart';

/// 기본 어휘의 권장 학교급 분류입니다.
enum WordLevel {
  /// `*` 표기 — 초등학교 권장 (800단어).
  @JsonValue('elementary')
  elementary(displayLabel: '초등 권장', officialWordCount: 800),

  /// `**` 표기 — 중학교 및 고등학교 공통과목 권장 (1,200단어).
  @JsonValue('common')
  common(displayLabel: '중·고 공통', officialWordCount: 1200),

  /// 무표기 — 그 외 고등학교 선택과목 권장 (1,000단어).
  @JsonValue('highSchool')
  highSchool(displayLabel: '고교 선택', officialWordCount: 1000);

  const WordLevel({
    required this.displayLabel,
    required this.officialWordCount,
  });

  /// UI 배지 및 필터 칩에 표시할 한국어 수준명.
  final String displayLabel;

  /// 교육부 고시 기준 해당 수준의 공식 어휘 수량.
  final int officialWordCount;
}

/// 단어의 개별 품사와 한국어 핵심 뜻을 표현하는 불변 모델입니다.
@freezed
abstract class WordSense with _$WordSense {
  /// 품사 [partOfSpeech]와 한국어 핵심 뜻 [koreanMeaning]으로 인스턴스를 생성합니다.
  const factory WordSense({
    required String partOfSpeech,
    required String koreanMeaning,
  }) = _WordSense;

  /// JSON 맵으로부터 [WordSense]를 역직렬화합니다.
  factory WordSense.fromJson(Map<String, dynamic> json) =>
      _$WordSenseFromJson(json);
}

/// 기본 어휘 3,000단어 중 개별 표제어를 표현하는 불변 도메인 모델입니다.
@freezed
abstract class Word with _$Word {
  /// [Word] 인스턴스를 생성합니다.
  const factory Word({
    required String id,
    required String headword,
    required WordLevel level,
    @Default(<String>[]) List<String> variants,
    @Default(<String>[]) List<String> explicitDerivatives,
    String? phoneticIpa,
    @Default(<WordSense>[]) List<WordSense> senses,
    String? exampleSentenceId,
  }) = _Word;

  /// `assets/data/words_3000.json` 항목으로부터 [Word]를 역직렬화합니다.
  factory Word.fromJson(Map<String, dynamic> json) => _$WordFromJson(json);
}
