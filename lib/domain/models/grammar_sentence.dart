import 'package:freezed_annotation/freezed_annotation.dart';

part 'grammar_sentence.freezed.dart';
part 'grammar_sentence.g.dart';

/// 언어 형식의 학습 시작 권장 학교급입니다.
enum SchoolLevel {
  /// 초등학교 권장.
  @JsonValue('elementary')
  elementary('초등'),

  /// 중학교 권장.
  @JsonValue('middle')
  middle('중등'),

  /// 고등학교 권장.
  @JsonValue('high')
  high('고등');

  const SchoolLevel(this.displayLabel);

  /// UI 배지에 표시할 학교급 명칭.
  final String displayLabel;
}

/// 40개 공식 언어 형식을 매핑한 고교 핵심 문법 8대 카테고리입니다.
enum GrammarCategory {
  /// 명사, 한정사, 총칭 표현, 대명사, 대용 표현, 동격.
  @JsonValue('nounsAndPronouns')
  nounsAndPronouns('명사·한정사·대명사'),

  /// 시제, 진행상, 완료상, 조동사.
  @JsonValue('tensesAndModals')
  tensesAndModals('시제·상·조동사'),

  /// 문장 5형식, 사역·지각동사, 수동태.
  @JsonValue('sentencePatternsAndVoice')
  sentencePatternsAndVoice('문장 구조·동사 구문·수동태'),

  /// to부정사, 동명사, 후치 수식 분사, 분사구문.
  @JsonValue('nonFiniteVerbs')
  nonFiniteVerbs('준동사 (부정사·동명사·분사)'),

  /// enough/too 구문, 원급·비교급·최상급.
  @JsonValue('comparisonAndDegree')
  comparisonAndDegree('비교·정도 구문'),

  /// 등위·종속 접속사, 접속부사, 관계사절.
  @JsonValue('relativesAndConjunctions')
  relativesAndConjunctions('관계사·접속사·절의 연결'),

  /// 직·간접 화법, 의문문·평서문 전달, 조건절, 가정법.
  @JsonValue('conditionalsAndSpeech')
  conditionalsAndSpeech('조건절·가정법·화법'),

  /// 비인칭 it, 문장 종류, 부정, 의문, 태도 표지, 생략, 도치, 유도부사 there, 강조, 가주어 it.
  @JsonValue('specialConstructions')
  specialConstructions('특수 구문 (도치·강조·생략·가주어)');

  const GrammarCategory(this.displayLabel);

  /// Track 2 필터 칩 및 문법 설명 카드에 표시할 한국어 카테고리명.
  final String displayLabel;
}

/// Track 2 끊어 읽기(Chunking) 시각화를 위한 문장 성분 역할입니다.
enum ChunkRole {
  /// 주어 (S).
  @JsonValue('subject')
  subject,

  /// 동사 (V).
  @JsonValue('verb')
  verb,

  /// 목적어 (O).
  @JsonValue('object')
  object,

  /// 보어 (C).
  @JsonValue('complement')
  complement,

  /// 수식어구 (괄호 표시 대상).
  @JsonValue('modifier')
  modifier,
}

/// 문장 내 특정 문자 구간(`startIndex` 포함 ~ `endIndex` 미포함)을 성분으로 표기하는 토큰입니다.
@freezed
abstract class ChunkToken with _$ChunkToken {
  /// [ChunkToken] 인스턴스를 생성합니다.
  const factory ChunkToken({
    required int startIndex,
    required int endIndex,
    required ChunkRole role,
    required String label,
    @Default(false) bool parenthesized,
  }) = _ChunkToken;

  /// JSON 맵으로부터 [ChunkToken]을 역직렬화합니다.
  factory ChunkToken.fromJson(Map<String, dynamic> json) =>
      _$ChunkTokenFromJson(json);
}

/// Track 1 예문 및 Track 2 구문·문법 학습에 사용하는 어휘 통제 문장 도메인 모델입니다.
@freezed
abstract class GrammarSentence with _$GrammarSentence {
  /// [GrammarSentence] 인스턴스를 생성합니다.
  const factory GrammarSentence({
    required String id,
    required String englishText,
    required String koreanTranslation,
    required GrammarCategory grammarCategory,
    required int curriculumFormId,
    required String curriculumFormName,
    required SchoolLevel recommendedSchoolLevel,
    @Default(<String>[]) List<String> linkedWordIds,
    @Default(<ChunkToken>[]) List<ChunkToken> chunks,
    @Default(<String>[]) List<String> scrambleTokens,
  }) = _GrammarSentence;

  /// `assets/data/grammar_sentences.json` 항목으로부터 [GrammarSentence]를 역직렬화합니다.
  factory GrammarSentence.fromJson(Map<String, dynamic> json) =>
      _$GrammarSentenceFromJson(json);
}
