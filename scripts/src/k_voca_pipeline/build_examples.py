"""3,000단어 전수 어휘 통제 예문 매칭 및 보완 병합 파이프라인.

저작권 준수와 품질 일관성을 위해 2단계 하이브리드 전략을 사용합니다:
1. 1차 매칭: 오픈 라이선스 병렬 코퍼스(Tatoeba English-Korean TSV, CC BY 2.0)를
   스트리밍으로 읽어 [별표 3] 어휘 통제율 100%를 충족하는 자연스러운 예문을
   각 단어에 자동 매핑합니다.
2. 2차 보완: 미매칭 단어 및 Track 2 수능형 복문은 `curated_sentences.json`에서
   로드하되, 동일하게 어휘 통제율 100% 게이트를 통과한 문장만 채택합니다.
"""

from __future__ import annotations

import json
from dataclasses import dataclass
from pathlib import Path
from typing import Final

from k_voca_pipeline.schemas import (
    GrammarCategory,
    GrammarSentence,
    SchoolLevel,
    WordEntry,
)
from k_voca_pipeline.validate_coverage import VocabularyCoverageValidator

# 학습용 예문 적정 단어 수 범위 (너무 짧거나 지나치게 긴 문장 제외)
MIN_EXAMPLE_TOKEN_COUNT: Final[int] = 4
MAX_EXAMPLE_TOKEN_COUNT: Final[int] = 20


@dataclass(frozen=True)
class ExampleCoverageReport:
    """3,000단어 전수 예문 매핑 결과 요약 리포트."""

    total_words: int
    words_with_example: int
    total_sentences: int
    rejected_sentence_count: int
    missing_example_word_ids: tuple[str, ...]

    @property
    def word_example_coverage_rate(self) -> float:
        """3,000단어 중 어휘 통제 예문이 연결된 단어 비율 (0.0 ~ 1.0)."""
        if self.total_words == 0:
            return 1.0
        return self.words_with_example / self.total_words


def load_curated_sentences(
    curated_json_path: Path,
    validator: VocabularyCoverageValidator,
) -> tuple[tuple[GrammarSentence, ...], int]:
    """보완 검수 JSON을 로드하고 어휘 통제율 100% 검증 및 linked_word_ids를 자동 채웁니다.

    Returns:
        `(통과한 GrammarSentence 튜플, 어휘 통제 위반으로 제외된 문장 수)`
    """
    if not curated_json_path.is_file():
        return (), 0

    raw_items = json.loads(curated_json_path.read_text(encoding="utf-8"))
    if not isinstance(raw_items, list):
        raise ValueError(f"보완 예문 JSON 최상위는 배열(list)이어야 합니다: {curated_json_path}")

    accepted: list[GrammarSentence] = []
    rejected_count = 0

    for item in raw_items:
        sentence = GrammarSentence.model_validate(item)
        report = validator.evaluate_sentence(sentence.english_text)
        if not report.is_fully_covered:
            rejected_count += 1
            continue

        enriched_sentence = sentence.model_copy(
            update={"linked_word_ids": report.linked_word_ids}
        )
        accepted.append(enriched_sentence)

    return tuple(accepted), rejected_count


def match_tatoeba_controlled_examples(
    tatoeba_tsv_path: Path,
    words: tuple[WordEntry, ...],
    validator: VocabularyCoverageValidator,
    *,
    starting_sentence_sequence: int = 1,
    already_covered_word_ids: frozenset[str] = frozenset(),
) -> tuple[tuple[GrammarSentence, ...], dict[str, str], int]:
    """Tatoeba 영한 TSV에서 어휘 통제율 100% 예문을 스트리밍 추출해 미매핑 단어에 할당합니다.

    TSV 행 형식: `<english_id>\\t<english_text>\\t<korean_id>\\t<korean_translation>`
    (2열 `<english_text>\\t<korean_translation>` 형식도 함께 지원합니다.)

    Returns:
        `(추출된 GrammarSentence 튜플, word_id -> sentence_id 매핑, 위반 탈락 건수)`
    """
    if not tatoeba_tsv_path.is_file():
        return (), {}, 0

    uncovered_word_ids: set[str] = {
        word.id for word in words if word.id not in already_covered_word_ids
    }
    word_to_sentence_id: dict[str, str] = {}
    selected_sentences: list[GrammarSentence] = []
    rejected_count = 0
    next_sequence = starting_sentence_sequence

    with tatoeba_tsv_path.open("r", encoding="utf-8") as file_handle:
        for raw_line in file_handle:
            if not uncovered_word_ids:
                break

            parts = raw_line.rstrip("\n").split("\t")
            if len(parts) >= 4:
                english_text = parts[1].strip()
                korean_translation = parts[3].strip()
            elif len(parts) == 2:
                english_text = parts[0].strip()
                korean_translation = parts[1].strip()
            else:
                continue

            if not english_text or not korean_translation:
                continue

            report = validator.evaluate_sentence(english_text)
            if not report.is_fully_covered:
                rejected_count += 1
                continue

            if not (MIN_EXAMPLE_TOKEN_COUNT <= report.total_tokens <= MAX_EXAMPLE_TOKEN_COUNT):
                continue

            newly_covered = [
                word_id
                for word_id in report.linked_word_ids
                if word_id in uncovered_word_ids
            ]
            if not newly_covered:
                continue

            sentence_id = f"s_{next_sequence:05d}"
            next_sequence += 1

            sentence = GrammarSentence(
                id=sentence_id,
                english_text=english_text,
                korean_translation=korean_translation,
                grammar_category=GrammarCategory.SENTENCE_PATTERNS_AND_VOICE,
                curriculum_form_id=10,
                curriculum_form_name="Sentence Patterns",
                recommended_school_level=SchoolLevel.MIDDLE,
                linked_word_ids=report.linked_word_ids,
                scramble_tokens=tuple(english_text.split()),
            )
            selected_sentences.append(sentence)

            for word_id in newly_covered:
                word_to_sentence_id[word_id] = sentence_id
                uncovered_word_ids.remove(word_id)

    return tuple(selected_sentences), word_to_sentence_id, rejected_count


def bind_examples_to_vocabulary(
    words: tuple[WordEntry, ...],
    *,
    curated_sentences: tuple[GrammarSentence, ...],
    tatoeba_sentences: tuple[GrammarSentence, ...],
    tatoeba_word_map: dict[str, str],
    rejected_sentence_count: int = 0,
) -> tuple[tuple[WordEntry, ...], tuple[GrammarSentence, ...], ExampleCoverageReport]:
    """검수 예문과 Tatoeba 예문을 통합하고 각 WordEntry에 example_sentence_id를 연결합니다."""
    word_to_sentence_id: dict[str, str] = {}

    # 1. 검수 예문(Chunking 포함 고품질 문장)을 우선 연결
    for sentence in curated_sentences:
        for word_id in sentence.linked_word_ids:
            if word_id not in word_to_sentence_id:
                word_to_sentence_id[word_id] = sentence.id

    # 2. 미매칭 단어에 Tatoeba 매칭 예문 연결
    for word_id, sentence_id in tatoeba_word_map.items():
        if word_id not in word_to_sentence_id:
            word_to_sentence_id[word_id] = sentence_id

    updated_words: list[WordEntry] = []
    missing_word_ids: list[str] = []

    for word in words:
        assigned_sentence_id = word_to_sentence_id.get(word.id)
        if assigned_sentence_id is None:
            missing_word_ids.append(word.id)
        updated_words.append(
            word.model_copy(update={"example_sentence_id": assigned_sentence_id})
        )

    all_sentences = curated_sentences + tatoeba_sentences
    report = ExampleCoverageReport(
        total_words=len(updated_words),
        words_with_example=len(updated_words) - len(missing_word_ids),
        total_sentences=len(all_sentences),
        rejected_sentence_count=rejected_sentence_count,
        missing_example_word_ids=tuple(missing_word_ids),
    )
    return tuple(updated_words), all_sentences, report