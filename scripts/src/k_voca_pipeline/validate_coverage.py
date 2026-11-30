"""[별표 3] 어휘 통제율(Vocabulary Coverage = 100%) 검증기 및 단어 ID 역색인기.

모든 예문(Track 1 단어별 예문 및 Track 2 구문·문법 예문)의 각 토큰이
교육부 기본 어휘 3,000단어(굴절 변이형 + 36개 공식 파생 접사 + 예외 규칙)
범위 안에 100% 포함되는지 검증하고, Track 1 조인용 `linked_word_ids`를 추출합니다.
"""

from __future__ import annotations

import re
from dataclasses import dataclass
from typing import Final

from lemminflect import getAllLemmas

from k_voca_pipeline.schemas import GrammarSentence, WordEntry
from k_voca_pipeline.vocabulary_rules import (
    CONTRACTION_EXPANSIONS,
    IRREGULAR_INFLECTION_TO_LEMMA,
    generate_candidate_stems_from_affixes,
    is_exempt_token,
)

# 아포스트로피 축약·소유격 및 하이픈 합성어를 보존하는 토큰화 정규식
_WORD_TOKEN_PATTERN: Final[re.Pattern[str]] = re.compile(
    r"[A-Za-z0-9]+(?:['’-][A-Za-z0-9]+)*"
)


@dataclass(frozen=True)
class CoverageReport:
    """단일 영어 문장에 대한 어휘 통제 검증 결과."""

    english_text: str
    total_tokens: int
    covered_tokens: int
    unknown_tokens: tuple[str, ...]
    linked_word_ids: tuple[str, ...]

    @property
    def coverage_rate(self) -> float:
        """어휘 통제율 (0.0 ~ 1.0). 토큰이 없는 경우 1.0을 반환합니다."""
        if self.total_tokens == 0:
            return 1.0
        return self.covered_tokens / self.total_tokens

    @property
    def is_fully_covered(self) -> bool:
        """문장의 모든 토큰이 [별표 3] 허용 범위(100%) 안에 있는지 여부."""
        return len(self.unknown_tokens) == 0


class VocabularyCoverageValidator:
    """[별표 3] 3,000단어 기반 어휘 통제 검증기.

    초기화 시 3,000개의 `WordEntry`(대표형, 이형, 명시 파생어)로부터
    O(1) 조회용 불변 딕셔너리를 구축합니다.
    """

    def __init__(self, words: tuple[WordEntry, ...]) -> None:
        form_to_word_id: dict[str, str] = {}
        for word in words:
            form_to_word_id[word.headword.lower()] = word.id
            for variant in word.variants:
                form_to_word_id[variant.lower()] = word.id
            for derivative in word.explicit_derivatives:
                form_to_word_id[derivative.lower()] = word.id

        # 원문 특수 붙여쓰기 표기(livingroom)의 분리 형태(living room) 보조 지원
        self._form_to_word_id: Final[dict[str, str]] = form_to_word_id

    def resolve_word_id(self, lowered_token: str) -> str | None:
        """소문자 토큰을 3,000단어 ID(`w_XXXX`)로 해석합니다. 미매칭 시 `None`을 반환합니다."""
        # 1. 직접 매칭 (대표형 / 이형 / 괄호 명시 파생어)
        direct_match = self._form_to_word_id.get(lowered_token)
        if direct_match is not None:
            return direct_match

        # 2. 불규칙 굴절 변이형 매칭 (be/have/do/대명사/비교급 등)
        irregular_lemma = IRREGULAR_INFLECTION_TO_LEMMA.get(lowered_token)
        if irregular_lemma is not None:
            irregular_match = self._form_to_word_id.get(irregular_lemma)
            if irregular_match is not None:
                return irregular_match

        # 3. 일반 굴절 변이형 원형 복원 (lemminflect)
        candidate_bases: set[str] = {lowered_token}
        lemma_map = getAllLemmas(lowered_token)
        for lemmas in lemma_map.values():
            for lemma in lemmas:
                lowered_lemma = lemma.lower()
                candidate_bases.add(lowered_lemma)
                lemma_match = self._form_to_word_id.get(lowered_lemma)
                if lemma_match is not None:
                    return lemma_match

        # 4. 36개 공식 파생 접사 역추적 (원본 및 굴절 원형 모두 대상, 자립 어근 존재 시만 허용)
        for base_form in candidate_bases:
            for stem in generate_candidate_stems_from_affixes(base_form):
                stem_match = self._form_to_word_id.get(stem)
                if stem_match is not None:
                    return stem_match

        return None

    def evaluate_sentence(self, english_text: str) -> CoverageReport:
        """단일 영어 문장의 어휘 통제율과 연결된 기본 어휘 ID 목록을 산출합니다."""
        raw_tokens = _WORD_TOKEN_PATTERN.findall(english_text)
        total_tokens = 0
        covered_tokens = 0
        unknown_tokens: list[str] = []
        linked_ids_ordered: list[str] = []
        seen_ids: set[str] = set()

        for token_index, raw_token in enumerate(raw_tokens):
            normalized_token = raw_token.replace("’", "'")
            lowered = normalized_token.lower()
            is_sentence_initial = token_index == 0

            # 축약형 분해 (예: don't -> do + not, they're -> they + be)
            if lowered in CONTRACTION_EXPANSIONS:
                for expanded in CONTRACTION_EXPANSIONS[lowered]:
                    total_tokens += 1
                    word_id = self.resolve_word_id(expanded)
                    if word_id is not None:
                        covered_tokens += 1
                        self._record_word_id(word_id, linked_ids_ordered, seen_ids)
                    else:
                        unknown_tokens.append(raw_token)
                continue

            # 소유격 's / s' 제거 후 기저 단어 평가
            base_raw = normalized_token
            if lowered.endswith("'s"):
                base_raw = normalized_token[:-2]
            elif lowered.endswith("'") and len(normalized_token) > 1:
                base_raw = normalized_token[:-1]

            total_tokens += 1
            base_lowered = base_raw.lower()

            # 1) 기본 어휘/굴절/파생 매칭 우선 검사
            resolved_id = self.resolve_word_id(base_lowered)
            if resolved_id is not None:
                covered_tokens += 1
                self._record_word_id(resolved_id, linked_ids_ordered, seen_ids)
                continue

            # 2) 하이픈 합성어 (예: well-made, twenty-five) — 모든 구성 요소가 허용될 때만 통과
            if "-" in base_raw and base_lowered != "wi-fi":
                parts = [part for part in base_raw.split("-") if part]
                if parts and self._are_all_hyphen_parts_allowed(
                    parts=parts,
                    is_sentence_initial=is_sentence_initial,
                    linked_ids_ordered=linked_ids_ordered,
                    seen_ids=seen_ids,
                ):
                    covered_tokens += 1
                    continue

            # 3) [별표 3] 5항 예외 규칙 (고유명사/호칭/단위명/약어/화학식/기수·서수)
            if is_exempt_token(base_raw, is_sentence_initial=is_sentence_initial):
                covered_tokens += 1
                continue

            unknown_tokens.append(raw_token)

        return CoverageReport(
            english_text=english_text,
            total_tokens=total_tokens,
            covered_tokens=covered_tokens,
            unknown_tokens=tuple(unknown_tokens),
            linked_word_ids=tuple(linked_ids_ordered),
        )

    def validate_sentences_strict(
        self,
        sentences: tuple[GrammarSentence, ...],
    ) -> tuple[CoverageReport, ...]:
        """문장 전체의 어휘 통제율이 100%임을 강제 검증합니다. 위반 시 ValueError를 발생시킵니다."""
        reports = tuple(
            self.evaluate_sentence(sentence.english_text) for sentence in sentences
        )
        violations = [report for report in reports if not report.is_fully_covered]
        if violations:
            preview = "; ".join(
                f"{report.english_text!r} -> unknown={list(report.unknown_tokens)}"
                for report in violations[:5]
            )
            raise ValueError(
                f"어휘 통제율 100% 위반 문장 {len(violations)}건 발견: {preview}"
            )
        return reports

    def _are_all_hyphen_parts_allowed(
        self,
        *,
        parts: list[str],
        is_sentence_initial: bool,
        linked_ids_ordered: list[str],
        seen_ids: set[str],
    ) -> bool:
        """하이픈 합성어의 모든 구성 토큰이 기본 어휘 또는 예외 규칙에 속하는지 확인합니다."""
        matched_ids: list[str] = []
        for part_index, part in enumerate(parts):
            word_id = self.resolve_word_id(part.lower())
            if word_id is not None:
                matched_ids.append(word_id)
                continue
            if is_exempt_token(part, is_sentence_initial=is_sentence_initial and part_index == 0):
                continue
            return False

        for word_id in matched_ids:
            self._record_word_id(word_id, linked_ids_ordered, seen_ids)
        return True

    @staticmethod
    def _record_word_id(
        word_id: str,
        linked_ids_ordered: list[str],
        seen_ids: set[str],
    ) -> None:
        """중복을 제거하면서 등장 순서대로 단어 ID를 기록합니다."""
        if word_id not in seen_ids:
            seen_ids.add(word_id)
            linked_ids_ordered.append(word_id)