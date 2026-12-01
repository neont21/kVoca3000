"""한국어 위키낱말사전(`ko-extract.jsonl` / `.jsonl.gz`) 영어 표제어 뜻풀이 파서.

Kaikki에서 배포하는 한국어판 위키낱말사전(CC-BY-SA 3.0 / GFDL)을 스트리밍으로 읽어
`lang_code == "en"`인 영어 표제어의 한국어 뜻풀이(`senses[*].glosses`)를 정제해 추출합니다.
macOS Safari 등에서 `.gz`가 자동 압축 해제된 `.jsonl` 파일과 원본 `.jsonl.gz` 파일 모두 지원합니다.
"""

from __future__ import annotations

import gzip
import json
import re
from collections import defaultdict
from contextlib import AbstractContextManager
from pathlib import Path
from typing import Final, TextIO

from k_voca_pipeline.schemas import WordSense

MAX_KO_SENSES_PER_WORD: Final[int] = 3

# Kaikki pos 값을 표준 품사 명칭으로 정규화 (한국어판 미분류 항목은 unknown 유지)
KO_POS_NORMALIZATION_MAP: Final[dict[str, str]] = {
    "article": "article",
    "verb": "verb",
    "noun": "noun",
    "adj": "adjective",
    "adv": "adverb",
    "prep": "preposition",
    "conj": "conjunction",
    "pron": "pronoun",
    "det": "determiner",
    "num": "numeral",
    "intj": "interjection",
    "unknown": "unknown",
}

# 핵심 품사 우선순위 (낮을수록 우선)
POS_PRIORITY_MAP: Final[dict[str, int]] = {
    "article": 0,
    "verb": 1,
    "noun": 2,
    "adjective": 3,
    "adverb": 4,
    "preposition": 5,
    "conjunction": 6,
    "pronoun": 7,
    "determiner": 8,
    "unknown": 9,
    "numeral": 10,
    "interjection": 11,
}

_HANGUL_CHARACTER_PATTERN: Final[re.Pattern[str]] = re.compile(r"[가-힣]")
_PAREN_ANNOTATION_PATTERN: Final[re.Pattern[str]] = re.compile(r"\s*\([^)]*\)")
_BRACKET_ANNOTATION_PATTERN: Final[re.Pattern[str]] = re.compile(r"\s*\[[^\]]*\]")
_TORTOISE_ANNOTATION_PATTERN: Final[re.Pattern[str]] = re.compile(r"\s*〔[^〕]*〕?")
_ANGLE_ANNOTATION_PATTERN: Final[re.Pattern[str]] = re.compile(r"\s*[〈<«][^〉>»]*[〉>»]")
_DICT_SYMBOL_PATTERN: Final[re.Pattern[str]] = re.compile(r"[㉹㉶]")
_LEADING_ENGLISH_PATTERN: Final[re.Pattern[str]] = re.compile(
    r"^(?:[A-Za-z0-9/~|+.,'\"\- ]+\s+)(?=[가-힣])"
)
_TRAILING_BROKEN_ENGLISH_PATTERN: Final[re.Pattern[str]] = re.compile(
    r"\s+[A-Za-z][A-Za-z0-9.,'\"/ \-]*\)\s*$"
)
_ASCII_WORD_PATTERN: Final[re.Pattern[str]] = re.compile(r"[A-Za-z]{2,}")
_WHITESPACE_COLLAPSE_PATTERN: Final[re.Pattern[str]] = re.compile(r"\s+")

# 학습용 핵심 뜻이 아닌 위키 메타 설명·굴절 안내 문구 필터
_NOISE_GLOSS_SUBSTRINGS: Final[tuple[str, ...]] = (
    "public domain",
    "learning english",
    "의 복수형",
    "의 과거형",
    "의 과거분사",
    "의 과거 분사",
    "의 현재분사",
    "의 현재 분사",
    "의 비교급",
    "의 최상급",
    "3인칭 단수",
    "이형 표기",
    "다른 표기",
    "옛 표기",
    "구식 형태",
    "고어 ",
    "약어 ",
    "성씨",
    "남자 이름",
    "여자 이름",
    "관련된 의미",
)


def resolve_ko_wiktionary_path(raw_data_dir: Path) -> Path | None:
    """`raw_data_dir`에서 `ko-extract.jsonl` 또는 `ko-extract.jsonl.gz` 경로를 탐색합니다."""
    for filename in ("ko-extract.jsonl", "ko-extract.jsonl.gz"):
        candidate = raw_data_dir / filename
        if candidate.is_file():
            return candidate
    return None


def _open_jsonl_stream(file_path: Path) -> AbstractContextManager[TextIO]:
    """`.jsonl`과 `.jsonl.gz` 파일을 투명하게 텍스트 스트림으로 엽니다."""
    if file_path.suffix.lower() == ".gz":
        return gzip.open(file_path, mode="rt", encoding="utf-8")
    return file_path.open("r", encoding="utf-8")


def clean_korean_wiktionary_gloss(raw_gloss: str) -> str | None:
    """한국어 위키낱말사전의 원시 뜻풀이(gloss)를 플래시카드용 핵심 뜻으로 정제합니다.

    도메인 괄호 태그(`(식물)`, `(법률)`), 사전 기호(`㉹`, `㉶`, `〔...〕`, `«...»`, `<...>`),
    영문 용법 접두어(`something | ~ something`), 부가 설명 문장 및 굴절 안내 문구를 제거하고
    한글이 포함되지 않거나 영문 파편이 잔존한 항목은 `None`을 반환합니다.
    """
    lowered_raw = raw_gloss.lower()
    if any(noise in lowered_raw for noise in _NOISE_GLOSS_SUBSTRINGS):
        return None

    without_annotations = _PAREN_ANNOTATION_PATTERN.sub("", raw_gloss)
    without_annotations = _BRACKET_ANNOTATION_PATTERN.sub("", without_annotations)
    without_annotations = _TORTOISE_ANNOTATION_PATTERN.sub("", without_annotations)
    without_annotations = _ANGLE_ANNOTATION_PATTERN.sub("", without_annotations)
    without_annotations = _DICT_SYMBOL_PATTERN.sub("", without_annotations)
    without_annotations = _TRAILING_BROKEN_ENGLISH_PATTERN.sub("", without_annotations)
    normalized = _WHITESPACE_COLLAPSE_PATTERN.sub(" ", without_annotations).strip()
    normalized = _LEADING_ENGLISH_PATTERN.sub("", normalized).strip()

    # 마침표 뒤 부가 용법 설명(예: "어떤, 한. 뒤에 오는 낱말이...")은 첫 문장만 보존
    if ". " in normalized:
        normalized = normalized.split(". ", maxsplit=1)[0].strip()

    cleaned = normalized.strip(".,;:/~·- |+()[]")
    if not cleaned or _HANGUL_CHARACTER_PATTERN.search(cleaned) is None:
        return None
    # 정제 후에도 영문 파편이 남아 있으면 노이즈 뜻풀이로 제외
    if _ASCII_WORD_PATTERN.search(cleaned) is not None:
        return None

    return cleaned


def parse_ko_wiktionary_for_targets(
    ko_wiktionary_path: Path,
    target_lookup_keys: frozenset[str],
) -> dict[str, tuple[WordSense, ...]]:
    """한국어 위키낱말사전 JSONL(.gz)에서 대상 영어 단어의 한국어 뜻풀이를 추출합니다.

    모든 품사 후보를 수집한 뒤 `POS_PRIORITY_MAP` 우선순위로 정렬해 최대 3개를 선택합니다.
    """
    if not ko_wiktionary_path.is_file():
        raise FileNotFoundError(
            f"한국어 위키낱말사전 파일을 찾을 수 없습니다: {ko_wiktionary_path}"
        )

    candidates_by_key: dict[str, list[tuple[int, int, WordSense]]] = defaultdict(list)
    seen_meanings_by_key: dict[str, set[str]] = defaultdict(set)
    insertion_order = 0

    with _open_jsonl_stream(ko_wiktionary_path) as file_handle:
        for raw_line in file_handle:
            stripped_line = raw_line.strip()
            if not stripped_line:
                continue

            record = json.loads(stripped_line)
            if not isinstance(record, dict):
                continue
            if record.get("lang_code") != "en":
                continue

            lookup_key = str(record.get("word", "")).strip().lower()
            if lookup_key not in target_lookup_keys:
                continue

            raw_pos = str(record.get("pos", "")).strip().lower()
            part_of_speech = KO_POS_NORMALIZATION_MAP.get(raw_pos)
            if part_of_speech is None:
                continue

            raw_senses = record.get("senses")
            if not isinstance(raw_senses, list):
                continue

            pos_priority = POS_PRIORITY_MAP.get(part_of_speech, 99)

            for sense in raw_senses:
                if not isinstance(sense, dict):
                    continue
                raw_glosses = sense.get("glosses")
                if not isinstance(raw_glosses, list):
                    continue

                for raw_gloss in raw_glosses:
                    if not isinstance(raw_gloss, str):
                        continue
                    cleaned_meaning = clean_korean_wiktionary_gloss(raw_gloss)
                    if cleaned_meaning is None:
                        continue
                    if cleaned_meaning in seen_meanings_by_key[lookup_key]:
                        continue

                    seen_meanings_by_key[lookup_key].add(cleaned_meaning)
                    candidates_by_key[lookup_key].append(
                        (
                            pos_priority,
                            insertion_order,
                            WordSense(
                                part_of_speech=part_of_speech,
                                korean_meaning=cleaned_meaning,
                            ),
                        )
                    )
                    insertion_order += 1

    result: dict[str, tuple[WordSense, ...]] = {}
    for lookup_key, candidates in candidates_by_key.items():
        sorted_candidates = sorted(candidates, key=lambda item: (item[0], item[1]))
        # 품사별로 최대 MAX_KO_SENSES_PER_WORD개까지 보존해, 이후 단계에서
        # 영문 Wiktionary 주품사 빈도순으로 최종 3개를 정확히 재정렬할 수 있게 합니다.
        per_pos_counts: dict[str, int] = defaultdict(int)
        selected_list: list[WordSense] = []
        for _, _, sense in sorted_candidates:
            if per_pos_counts[sense.part_of_speech] >= MAX_KO_SENSES_PER_WORD:
                continue
            per_pos_counts[sense.part_of_speech] += 1
            selected_list.append(sense)
        if selected_list:
            result[lookup_key] = tuple(selected_list)

    return result


_ADJECTIVE_KOREAN_ENDINGS: Final[tuple[str, ...]] = (
    "한",
    "은",
    "는",
    "의",
    "적인",
    "된",
    "스러운",
    "로운",
    "러운",
)


def infer_korean_sense_pos(
    korean_meaning: str,
    pos_sense_counts: tuple[tuple[str, int], ...],
) -> str:
    """한국어 뜻풀이의 어미와 영문 Wiktionary 품사별 의미 수를 결합해 `unknown` 품사를 추정합니다.

    한국어 위키낱말사전에서 품사 헤딩 파싱이 누락(`unknown`)된 항목에 대해,
    한국어 뜻의 종결 형태(`~다`, `~한/은/는/의`)와 영문 사전의 주 품사(의미 수 최다)를
    교차 검증해 `airplane -> verb` 같은 희귀 품사 오매핑을 방지합니다.
    """
    available_pos = {pos for pos, _ in pos_sense_counts}
    dominant_pos = pos_sense_counts[0][0] if pos_sense_counts else "general"
    first_clause = re.split(r"[,;]", korean_meaning, maxsplit=1)[0].strip()

    if first_clause.endswith("다"):
        if "verb" in available_pos:
            return "verb"
        if "adjective" in available_pos:
            return "adjective"

    if first_clause.endswith(_ADJECTIVE_KOREAN_ENDINGS) and "adjective" in available_pos:
        return "adjective"

    return dominant_pos

