"""케이보카 3000 데이터 파이프라인의 불변 데이터 스키마 정의.

Python 파이프라인 내부에서는 PEP 8 snake_case 속성을 사용하되,
JSON 번들 직렬화 시에는 Flutter(Dart) 도메인 모델과 1:1 호환되도록
camelCase 별칭으로 변환합니다.
"""

from __future__ import annotations

from datetime import datetime
from enum import StrEnum

from pydantic import BaseModel, ConfigDict, Field, model_validator
from pydantic.alias_generators import to_camel


class ImmutableBundleModel(BaseModel):
    """모든 번들 스키마 모델이 상속하는 불변 기반 클래스.

    - `frozen=True`: 생성 이후 필드 변경을 금지하여 파이프라인 단계 간 부수 효과를 차단합니다.
    - `alias_generator=to_camel`: JSON 직렬화 시 Dart 표준 camelCase 키를 생성합니다.
    - `populate_by_name=True`: Python snake_case 및 JSON camelCase 입력을 모두 허용합니다.
    """

    model_config = ConfigDict(
        frozen=True,
        alias_generator=to_camel,
        populate_by_name=True,
        extra="forbid",
    )


class WordLevel(StrEnum):
    """2022 개정 영어과 교육과정 [별표 3] 기본 어휘 권장 학교급 분류.

    - `ELEMENTARY`: `*` 표기 (초등학교 권장 800단어)
    - `COMMON`: `**` 표기 (중학교 및 고등학교 공통과목 권장 1,200단어)
    - `HIGH_SCHOOL`: 무표기 (그 외 고등학교 선택과목 권장 1,000단어)
    """

    ELEMENTARY = "elementary"
    COMMON = "common"
    HIGH_SCHOOL = "highSchool"


class SchoolLevel(StrEnum):
    """2022 개정 영어과 교육과정 [별표 4] 언어 형식 학습 시작 권장 학교급."""

    ELEMENTARY = "elementary"
    MIDDLE = "middle"
    HIGH = "high"


class GrammarCategory(StrEnum):
    """[별표 4] 40개 공식 언어 형식을 매핑하는 고교 핵심 문법 8대 카테고리."""

    NOUNS_AND_PRONOUNS = "nounsAndPronouns"
    TENSES_AND_MODALS = "tensesAndModals"
    SENTENCE_PATTERNS_AND_VOICE = "sentencePatternsAndVoice"
    NON_FINITE_VERBS = "nonFiniteVerbs"
    COMPARISON_AND_DEGREE = "comparisonAndDegree"
    RELATIVES_AND_CONJUNCTIONS = "relativesAndConjunctions"
    CONDITIONALS_AND_SPEECH = "conditionalsAndSpeech"
    SPECIAL_CONSTRUCTIONS = "specialConstructions"


class ChunkRole(StrEnum):
    """Track 2 끊어 읽기(Chunking) 시각화를 위한 문장 성분 역할."""

    SUBJECT = "subject"
    VERB = "verb"
    OBJECT = "object"
    COMPLEMENT = "complement"
    MODIFIER = "modifier"


class WordSense(ImmutableBundleModel):
    """단어의 개별 품사 및 한국어 핵심 뜻 항목."""

    part_of_speech: str = Field(
        min_length=1,
        description="품사 표준 영문 명칭 (예: noun, verb, adjective, adverb).",
    )
    korean_meaning: str = Field(
        min_length=1,
        description="오픈소스 사전 기반으로 정제한 한국어 핵심 뜻.",
    )


class WordEntry(ImmutableBundleModel):
    """[별표 3] 기본 어휘 3,000단어 중 개별 표제어 항목."""

    id: str = Field(
        pattern=r"^w_\d{4}$",
        description="고정 형식 단어 식별자 (예: w_0001 ~ w_3000).",
    )
    headword: str = Field(
        min_length=1,
        description="대표 표제어 (슬래시 이형 표기 시 첫 번째 표기).",
    )
    level: WordLevel = Field(
        description="교육부 고시 권장 수준 (elementary / common / highSchool).",
    )
    variants: tuple[str, ...] = Field(
        default=(),
        description="슬래시(/)로 병기된 이형 표기 목록 (예: advertise, maths, math).",
    )
    explicit_derivatives: tuple[str, ...] = Field(
        default=(),
        description="원문 괄호 안에 명시된 주요 파생어 목록 (예: actual, interact).",
    )
    phonetic_ipa: str | None = Field(
        default=None,
        description="국제음성기호(IPA) 발음 표기 (예: /ækt/).",
    )
    senses: tuple[WordSense, ...] = Field(
        default=(),
        max_length=3,
        description="품사별 한국어 핵심 뜻 목록 (최대 3개).",
    )
    example_sentence_id: str | None = Field(
        default=None,
        pattern=r"^s_\d{4,5}$",
        description="Track 1 플래시카드에 표시할 어휘 통제 예문 식별자.",
    )


class ChunkToken(ImmutableBundleModel):
    """문장 내 특정 문자 구간을 문장 성분(주어/동사/목적어·보어/수식어구)으로 표기하는 토큰.

    `start_index`는 포함(inclusive), `end_index`는 미포함(exclusive)이며
    Python 슬라이싱 `english_text[start_index:end_index]` 및
    Dart `englishText.substring(startIndex, endIndex)`와 동일하게 동작합니다.
    """

    start_index: int = Field(
        ge=0,
        description="원문 문자열 기준 시작 문자 인덱스 (포함).",
    )
    end_index: int = Field(
        gt=0,
        description="원문 문자열 기준 종료 문자 인덱스 (미포함).",
    )
    role: ChunkRole = Field(
        description="해당 구간의 문장 성분 역할.",
    )
    label: str = Field(
        min_length=1,
        description="UI 배지 표시용 짧은 라벨 (예: S, V, O, C, 수식(관계절)).",
    )
    parenthesized: bool = Field(
        default=False,
        description="끊어 읽기 토글 시 수식어구를 괄호 ( ... )로 감싸 표시할지 여부.",
    )

    @model_validator(mode="after")
    def validate_index_order(self) -> ChunkToken:
        """시작 인덱스가 종료 인덱스보다 반드시 작음을 검증합니다."""
        if self.start_index >= self.end_index:
            raise ValueError(
                f"start_index({self.start_index})는 end_index({self.end_index})보다 작아야 합니다."
            )
        return self


class GrammarSentence(ImmutableBundleModel):
    """Track 1 예문 및 Track 2 구문·문법 학습에 사용되는 어휘 통제 문장 항목."""

    id: str = Field(
        pattern=r"^s_\d{4,5}$",
        description="문장 고유 식별자 (예: s_0001).",
    )
    english_text: str = Field(
        min_length=1,
        description="[별표 3] 어휘 통제율 100%를 충족하는 영어 원문.",
    )
    korean_translation: str = Field(
        min_length=1,
        description="자연스러운 한국어 번역문.",
    )
    grammar_category: GrammarCategory = Field(
        description="고교 핵심 문법 8대 카테고리 분류.",
    )
    curriculum_form_id: int = Field(
        ge=1,
        le=40,
        description="[별표 4] 공식 언어 형식 번호 (1 ~ 40).",
    )
    curriculum_form_name: str = Field(
        min_length=1,
        description="[별표 4] 공식 언어 형식 영문 명칭 (예: Relative Clauses).",
    )
    recommended_school_level: SchoolLevel = Field(
        description="[별표 4] 기준 학습 시작 권장 학교급.",
    )
    linked_word_ids: tuple[str, ...] = Field(
        default=(),
        description="문장에 등장하여 Track 1과 조인되는 기본 어휘 ID 목록.",
    )
    chunks: tuple[ChunkToken, ...] = Field(
        default=(),
        description="끊어 읽기 시각화용 인덱스 기반 성분 토큰 목록 (오름차순, 비중첩).",
    )
    scramble_tokens: tuple[str, ...] = Field(
        default=(),
        description="Track 2 어순 배열 퀴즈용 의미 단위 토큰 목록.",
    )

    @model_validator(mode="after")
    def validate_chunks_integrity(self) -> GrammarSentence:
        """모든 ChunkToken이 원문 길이를 초과하지 않고 오름차순·비중첩임을 검증합니다."""
        text_length = len(self.english_text)
        previous_end_index = 0

        for chunk in self.chunks:
            if chunk.end_index > text_length:
                raise ValueError(
                    f"Chunk end_index({chunk.end_index})가 원문 길이({text_length})를 "
                    f"초과했습니다: sentence_id={self.id}"
                )
            if chunk.start_index < previous_end_index:
                raise ValueError(
                    f"Chunk 구간이 중첩되었거나 오름차순이 아닙니다: "
                    f"previous_end={previous_end_index}, current_start={chunk.start_index}"
                )
            previous_end_index = chunk.end_index

        return self


class BundleManifest(ImmutableBundleModel):
    """정적 JSON 번들 버전 관리 및 무결성 검증용 매니페스트.

    Flutter 로컬 Drift DB의 `content_version` 테이블 및 Phase 4 Firebase Storage
    원격 번들 비교 시 기준으로 사용됩니다.
    """

    bundle_id: str = Field(
        default="k_voca_3000_core",
        min_length=1,
        description="번들 식별자.",
    )
    bundle_version: int = Field(
        ge=1,
        description="단조 증가하는 정수형 번들 버전 코드.",
    )
    published_at: datetime = Field(
        description="번들 생성 시각 (UTC ISO-8601).",
    )
    word_count: int = Field(
        ge=3000,
        le=3000,
        description="교육부 고시 기본 어휘 수량 불변량 (정확히 3,000).",
    )
    sentence_count: int = Field(
        ge=1,
        description="번들에 포함된 어휘 통제 예문 총 개수.",
    )
    sha256: str = Field(
        pattern=r"^[a-f0-9]{64}$",
        description="words_3000.json 및 grammar_sentences.json 결합 SHA-256 해시.",
    )
    update_notice: str | None = Field(
        default=None,
        description="원격 번들 적용 시 앱 홈 상단 배너에 1회성으로 표시할 선택적 변경 안내 문구.",
    )