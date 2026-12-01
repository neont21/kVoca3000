"""오픈 라이선스 사전 데이터셋 기반 품사·한국어 핵심 뜻·IPA 발음기호 매핑 모듈.

상업용 사전 크롤링을 사용하지 않고 다음 오픈 라이선스 데이터셋을 스트리밍으로 읽어
`WordEntry` 3,000단어에 품사, 한국어 핵심 뜻(최대 3개), 발음기호(IPA)를 결합합니다:
- Kaikki English Wiktionary JSONL (CC-BY-SA 3.0 / GFDL)
- ipa-dict en_US.txt (MIT, 선택적 IPA 폴백)
- 수동 검수 보완 JSON (선택적 한국어 뜻 보완)
"""

from __future__ import annotations

import json
import re
from collections import defaultdict
from dataclasses import dataclass
from pathlib import Path
from typing import Final

from k_voca_pipeline.ko_wiktionary import POS_PRIORITY_MAP, infer_korean_sense_pos
from k_voca_pipeline.schemas import WordEntry, WordSense

MAX_SENSES_PER_WORD: Final[int] = 3

# 원문의 붙여쓰기 예외 표기를 사전 표준 표제어로 매핑
HEADWORD_LOOKUP_ALIASES: Final[dict[str, str]] = {
    "livingroom": "living room",
}

# Kaikki pos 값을 표준 품사 명칭으로 정규화
POS_NORMALIZATION_MAP: Final[dict[str, str]] = {
    "noun": "noun",
    "verb": "verb",
    "adj": "adjective",
    "adv": "adverb",
    "pron": "pronoun",
    "prep": "preposition",
    "conj": "conjunction",
    "det": "determiner",
    "num": "numeral",
    "intj": "interjection",
    "article": "article",
}

_HANGUL_CHARACTER_PATTERN: Final[re.Pattern[str]] = re.compile(r"[가-힣]")
_PAREN_ANNOTATION_PATTERN: Final[re.Pattern[str]] = re.compile(r"\s*\([^)]*\)")


@dataclass(frozen=True)
class DictionaryRecord:
    """오픈소스 사전에서 추출한 단일 표제어의 발음기호, 품사별 의미 수 및 한국어 뜻 후보."""

    phonetic_ipa: str | None
    senses: tuple[WordSense, ...]
    primary_pos: str | None = None
    pos_sense_counts: tuple[tuple[str, int], ...] = ()


@dataclass(frozen=True)
class DictionaryEnrichmentReport:
    """3,000단어 사전 매핑 완료 후 품질 점검용 집계 리포트."""

    total_words: int
    words_with_ipa: int
    words_with_senses: int
    missing_ipa_headwords: tuple[str, ...]
    missing_senses_headwords: tuple[str, ...]


def clean_korean_translation(raw_translation: str) -> str | None:
    """Wiktionary 한국어 번역 문자열에서 괄호 부가설명과 노이즈를 제거합니다.

    한글이 한 글자도 포함되지 않은 항목(로마자 음역, 기호 등)은 `None`을 반환합니다.
    """
    without_parens = _PAREN_ANNOTATION_PATTERN.sub("", raw_translation).strip()
    cleaned = without_parens.strip(".,;:/~ ")
    if not cleaned or _HANGUL_CHARACTER_PATTERN.search(cleaned) is None:
        return None
    return cleaned


def load_ipa_dict_fallback(ipa_dict_path: Path) -> dict[str, str]:
    """`ipa-dict` TSV 파일(`en_US.txt`, MIT)을 로드해 소문자 단어 -> IPA 매핑을 반환합니다."""
    if not ipa_dict_path.is_file():
        return {}

    ipa_map: dict[str, str] = {}
    with ipa_dict_path.open("r", encoding="utf-8") as file_handle:
        for raw_line in file_handle:
            stripped_line = raw_line.strip()
            if not stripped_line or "\t" not in stripped_line:
                continue
            word_key, ipa_values = stripped_line.split("\t", maxsplit=1)
            first_ipa = ipa_values.split(",")[0].strip()
            if word_key and first_ipa:
                ipa_map[word_key.lower()] = first_ipa
    return ipa_map


def load_korean_overrides(overrides_path: Path) -> dict[str, tuple[WordSense, ...]]:
    """수동 검수 보완 JSON을 로드해 소문자 표제어 -> WordSense 튜플 매핑을 반환합니다.

    입력 형식: `{"headword": [{"partOfSpeech": "...", "koreanMeaning": "..."}]}`
    """
    if not overrides_path.is_file():
        return {}

    raw_data = json.loads(overrides_path.read_text(encoding="utf-8"))
    if not isinstance(raw_data, dict):
        raise ValueError(f"보완 사전 JSON 최상위는 객체(dict)여야 합니다: {overrides_path}")

    overrides: dict[str, tuple[WordSense, ...]] = {}
    for headword_key, raw_senses in raw_data.items():
        if not isinstance(raw_senses, list):
            continue
        parsed_senses = tuple(
            WordSense.model_validate(item) for item in raw_senses[:MAX_SENSES_PER_WORD]
        )
        if parsed_senses:
            overrides[str(headword_key).lower()] = parsed_senses
    return overrides


def parse_kaikki_jsonl_for_targets(
    kaikki_jsonl_path: Path,
    target_lookup_keys: frozenset[str],
) -> dict[str, DictionaryRecord]:
    """Kaikki 영어 Wiktionary JSONL을 스트리밍으로 읽어 대상 단어 정보만 추출합니다.

    Args:
        kaikki_jsonl_path: `kaikki.org-dictionary-English.jsonl` 파일 경로.
        target_lookup_keys: 소문자 기준 조회 대상 표제어·이형·별칭 집합.
    """
    if not kaikki_jsonl_path.is_file():
        raise FileNotFoundError(
            f"Kaikki 사전 파일을 찾을 수 없습니다: {kaikki_jsonl_path}"
        )

    us_ipa_by_key: dict[str, str] = {}
    fallback_ipa_by_key: dict[str, str] = {}
    pos_sense_counts_by_key: dict[str, dict[str, int]] = defaultdict(
        lambda: defaultdict(int)
    )
    sense_candidates_by_key: dict[str, list[tuple[int, int, WordSense]]] = defaultdict(list)
    seen_sense_pairs: dict[str, set[tuple[str, str]]] = defaultdict(set)
    insertion_order = 0

    with kaikki_jsonl_path.open("r", encoding="utf-8") as file_handle:
        for raw_line in file_handle:
            stripped_line = raw_line.strip()
            if not stripped_line:
                continue

            record = json.loads(stripped_line)
            if not isinstance(record, dict):
                continue

            raw_word = str(record.get("word", "")).strip()
            lookup_key = raw_word.lower()
            if lookup_key not in target_lookup_keys:
                continue

            raw_pos = str(record.get("pos", "")).lower().strip()
            normalized_pos = POS_NORMALIZATION_MAP.get(raw_pos)
            if normalized_pos is not None:
                raw_senses = record.get("senses")
                sense_weight = (
                    len(raw_senses)
                    if isinstance(raw_senses, list) and raw_senses
                    else 1
                )
                pos_sense_counts_by_key[lookup_key][normalized_pos] += sense_weight

            _extract_ipa_from_kaikki_record(
                record=record,
                lookup_key=lookup_key,
                us_ipa_by_key=us_ipa_by_key,
                fallback_ipa_by_key=fallback_ipa_by_key,
            )
            insertion_order = _extract_korean_senses_from_kaikki_record(
                record=record,
                lookup_key=lookup_key,
                sense_candidates_by_key=sense_candidates_by_key,
                seen_sense_pairs=seen_sense_pairs,
                insertion_order=insertion_order,
            )

    result: dict[str, DictionaryRecord] = {}
    for lookup_key in target_lookup_keys:
        phonetic_ipa = us_ipa_by_key.get(lookup_key) or fallback_ipa_by_key.get(lookup_key)
        raw_candidates = sense_candidates_by_key.get(lookup_key, [])
        sorted_candidates = sorted(raw_candidates, key=lambda item: (item[0], item[1]))
        senses = tuple(sense for _, _, sense in sorted_candidates[:MAX_SENSES_PER_WORD])
        counts_map = pos_sense_counts_by_key.get(lookup_key, {})
        sorted_pos_counts = tuple(
            sorted(
                counts_map.items(),
                key=lambda item: (-item[1], POS_PRIORITY_MAP.get(item[0], 99)),
            )
        )
        primary_pos = sorted_pos_counts[0][0] if sorted_pos_counts else None
        if phonetic_ipa is not None or senses or primary_pos is not None:
            result[lookup_key] = DictionaryRecord(
                phonetic_ipa=phonetic_ipa,
                senses=senses,
                primary_pos=primary_pos,
                pos_sense_counts=sorted_pos_counts,
            )

    return result


def _extract_ipa_from_kaikki_record(
    *,
    record: dict[str, object],
    lookup_key: str,
    us_ipa_by_key: dict[str, str],
    fallback_ipa_by_key: dict[str, str],
) -> None:
    """Kaikki 레코드의 `sounds` 목록에서 미국식(US/General-American) 우선 IPA를 추출합니다."""
    sounds = record.get("sounds")
    if not isinstance(sounds, list):
        return

    for sound in sounds:
        if not isinstance(sound, dict):
            continue
        ipa_value = sound.get("ipa")
        if not isinstance(ipa_value, str) or not ipa_value.strip():
            continue

        cleaned_ipa = ipa_value.strip()
        tags = sound.get("tags")
        tag_set = {str(tag).lower() for tag in tags} if isinstance(tags, list) else set()

        if lookup_key not in us_ipa_by_key and (
            "us" in tag_set or "general-american" in tag_set
        ):
            us_ipa_by_key[lookup_key] = cleaned_ipa
        elif lookup_key not in fallback_ipa_by_key:
            fallback_ipa_by_key[lookup_key] = cleaned_ipa


def _extract_korean_senses_from_kaikki_record(
    *,
    record: dict[str, object],
    lookup_key: str,
    sense_candidates_by_key: dict[str, list[tuple[int, int, WordSense]]],
    seen_sense_pairs: dict[str, set[tuple[str, str]]],
    insertion_order: int,
) -> int:
    """Kaikki 레코드에서 한국어(`ko`) 번역어 후보를 품사 우선순위와 함께 수집합니다.

    Kaikki 후처리 JSONL은 의미 구분이 완료된 번역을 각 `senses` 항목 내부의
    `translations`로 이동시키며, 미분류 번역만 최상위 `translations`에 남깁니다.
    특정 품사가 먼저 등장해 핵심 품사를 밀어내는 현상을 방지하기 위해 레코드별
    최대 3개 후보를 수집한 뒤 호출부에서 `POS_PRIORITY_MAP`으로 최종 정렬합니다.
    """
    raw_pos = str(record.get("pos", "")).lower().strip()
    part_of_speech = POS_NORMALIZATION_MAP.get(raw_pos)
    if part_of_speech is None:
        return insertion_order

    pos_priority = POS_PRIORITY_MAP.get(part_of_speech, 99)

    translation_groups: list[list[object]] = []
    raw_senses = record.get("senses")
    if isinstance(raw_senses, list):
        for sense in raw_senses:
            if isinstance(sense, dict):
                sense_translations = sense.get("translations")
                if isinstance(sense_translations, list):
                    translation_groups.append(sense_translations)

    top_level_translations = record.get("translations")
    if isinstance(top_level_translations, list):
        translation_groups.append(top_level_translations)

    added_for_record = 0
    for translations in translation_groups:
        for translation in translations:
            if added_for_record >= MAX_SENSES_PER_WORD:
                return insertion_order
            if not isinstance(translation, dict):
                continue
            if (
                translation.get("lang_code") != "ko"
                and translation.get("code") != "ko"
            ):
                continue

            raw_tags = translation.get("tags")
            if isinstance(raw_tags, list) and any(
                str(tag).lower() == "north-korea" for tag in raw_tags
            ):
                continue

            raw_korean = translation.get("word")
            if not isinstance(raw_korean, str):
                continue

            cleaned_korean = clean_korean_translation(raw_korean)
            if cleaned_korean is None:
                continue

            sense_pair = (part_of_speech, cleaned_korean)
            if sense_pair in seen_sense_pairs[lookup_key]:
                continue

            seen_sense_pairs[lookup_key].add(sense_pair)
            sense_candidates_by_key[lookup_key].append(
                (
                    pos_priority,
                    insertion_order,
                    WordSense(
                        part_of_speech=part_of_speech,
                        korean_meaning=cleaned_korean,
                    ),
                )
            )
            insertion_order += 1
            added_for_record += 1

    return insertion_order


def collect_target_lookup_keys(words: tuple[WordEntry, ...]) -> frozenset[str]:
    """3,000단어의 표제어, 이형, 별칭 및 하이픈 구성 단어를 포함한 조회 키 집합을 생성합니다."""
    lookup_keys: set[str] = set()
    for word in words:
        lowered_headword = word.headword.lower()
        lookup_keys.add(lowered_headword)
        if "-" in lowered_headword:
            for part in lowered_headword.split("-"):
                if part:
                    lookup_keys.add(part)
        alias = HEADWORD_LOOKUP_ALIASES.get(lowered_headword)
        if alias is not None:
            lookup_keys.add(alias)
        for variant in word.variants:
            lookup_keys.add(variant.lower())
    return frozenset(lookup_keys)


def enrich_vocabulary_entries(
    words: tuple[WordEntry, ...],
    *,
    kaikki_records: dict[str, DictionaryRecord],
    ko_wiktionary_senses: dict[str, tuple[WordSense, ...]] | None = None,
    ipa_fallback_map: dict[str, str] | None = None,
    korean_overrides: dict[str, tuple[WordSense, ...]] | None = None,
) -> tuple[tuple[WordEntry, ...], DictionaryEnrichmentReport]:
    """3,000단어 튜플에 발음기호(IPA) 및 3계층 한국어 뜻을 매핑해 새 불변 튜플을 반환합니다.

    한국어 뜻 우선순위:
    1. 수동 검수 보완 사전(`korean_overrides`)
    2. 한국어 위키낱말사전(`ko_wiktionary_senses`, 미분류 품사는 영문 사전 대표 품사로 보완)
    3. 영문 위키낱말사전(`kaikki_records`, 품사 우선순위 정렬 적용)
    """
    ko_senses_map = ko_wiktionary_senses or {}
    fallback_ipa = ipa_fallback_map or {}
    overrides = korean_overrides or {}

    enriched_words: list[WordEntry] = []
    missing_ipa: list[str] = []
    missing_senses: list[str] = []

    for word in words:
        candidate_keys = _build_lookup_candidates_for_word(word)

        matched_ipa: str | None = None
        matched_pos_counts: tuple[tuple[str, int], ...] = ()
        english_wiktionary_senses: tuple[WordSense, ...] = ()

        for key in candidate_keys:
            record = kaikki_records.get(key)
            if record is not None:
                if matched_ipa is None and record.phonetic_ipa is not None:
                    matched_ipa = record.phonetic_ipa
                if not matched_pos_counts and record.pos_sense_counts:
                    matched_pos_counts = record.pos_sense_counts
                if not english_wiktionary_senses and record.senses:
                    english_wiktionary_senses = record.senses

        if matched_ipa is None:
            for key in candidate_keys:
                if key in fallback_ipa:
                    matched_ipa = fallback_ipa[key]
                    break

        if matched_ipa is None:
            matched_ipa = _compose_hyphenated_ipa(
                word.headword.lower(),
                kaikki_records=kaikki_records,
                ipa_fallback_map=fallback_ipa,
            )

        matched_senses = _select_three_tier_senses(
            candidate_keys=candidate_keys,
            overrides=overrides,
            ko_senses_map=ko_senses_map,
            english_wiktionary_senses=english_wiktionary_senses,
            pos_sense_counts=matched_pos_counts,
        )

        if matched_ipa is None:
            missing_ipa.append(word.headword)
        if not matched_senses:
            missing_senses.append(word.headword)

        enriched_words.append(
            word.model_copy(
                update={
                    "phonetic_ipa": matched_ipa,
                    "senses": matched_senses,
                }
            )
        )

    report = DictionaryEnrichmentReport(
        total_words=len(enriched_words),
        words_with_ipa=len(enriched_words) - len(missing_ipa),
        words_with_senses=len(enriched_words) - len(missing_senses),
        missing_ipa_headwords=tuple(missing_ipa),
        missing_senses_headwords=tuple(missing_senses),
    )
    return tuple(enriched_words), report


_CLOSED_CLASS_POS: Final[frozenset[str]] = frozenset(
    {
        "article",
        "conjunction",
        "interjection",
        "numeral",
        "preposition",
        "pronoun",
    }
)


def _rank_senses_by_pos_frequency(
    senses: tuple[WordSense, ...],
    pos_sense_counts: tuple[tuple[str, int], ...],
) -> tuple[WordSense, ...]:
    """영문 Wiktionary 품사별 의미 수 순위에 따라 뜻을 정렬합니다."""
    if not pos_sense_counts:
        return senses

    pos_rank = {pos: rank for rank, (pos, _) in enumerate(pos_sense_counts)}
    indexed = list(enumerate(senses))
    indexed.sort(
        key=lambda item: (
            pos_rank.get(
                item[1].part_of_speech,
                50 + POS_PRIORITY_MAP.get(item[1].part_of_speech, 99),
            ),
            item[0],
        )
    )
    return tuple(sense for _, sense in indexed)


def _select_three_tier_senses(
    *,
    candidate_keys: tuple[str, ...],
    overrides: dict[str, tuple[WordSense, ...]],
    ko_senses_map: dict[str, tuple[WordSense, ...]],
    english_wiktionary_senses: tuple[WordSense, ...],
    pos_sense_counts: tuple[tuple[str, int], ...],
) -> tuple[WordSense, ...]:
    """3계층(보완 사전 -> 한국어 위키낱말사전 -> 영문 위키낱말사전) 순으로 뜻을 선택합니다.

    단어별 영문 Wiktionary 품사 빈도순으로 뜻을 재정렬하며, 한국어 위키낱말사전에
    주 품사가 누락된 경우 영문 위키낱말사전 뜻으로 보충합니다.
    """
    for key in candidate_keys:
        if key in overrides:
            return overrides[key][:MAX_SENSES_PER_WORD]

    dominant_pos = pos_sense_counts[0][0] if pos_sense_counts else None

    for key in candidate_keys:
        ko_senses = ko_senses_map.get(key)
        if ko_senses:
            inferred_ko = tuple(
                WordSense(
                    part_of_speech=(
                        infer_korean_sense_pos(sense.korean_meaning, pos_sense_counts)
                        if sense.part_of_speech == "unknown"
                        else sense.part_of_speech
                    ),
                    korean_meaning=sense.korean_meaning,
                )
                for sense in ko_senses
            )
            ranked_ko = _rank_senses_by_pos_frequency(inferred_ko, pos_sense_counts)
            resolved_ko = ranked_ko[:MAX_SENSES_PER_WORD]

            # 수사·전치사·접속사 등 닫힌 품사가 이미 확보된 경우(예: two -> numeral: 둘)는
            # 영문판 명사 파생 뜻(예: 2달러 지폐)이 앞을 덮지 않도록 보충을 생략합니다.
            has_closed_class = any(
                sense.part_of_speech in _CLOSED_CLASS_POS for sense in resolved_ko
            )
            if (
                dominant_pos is not None
                and not has_closed_class
                and not any(sense.part_of_speech == dominant_pos for sense in resolved_ko)
            ):
                dominant_en_senses = tuple(
                    sense
                    for sense in english_wiktionary_senses
                    if sense.part_of_speech == dominant_pos
                )[:2]
                if dominant_en_senses:
                    merged: list[WordSense] = []
                    seen_meanings: set[str] = set()
                    for sense in (*dominant_en_senses, *resolved_ko):
                        if sense.korean_meaning in seen_meanings:
                            continue
                        seen_meanings.add(sense.korean_meaning)
                        merged.append(sense)
                        if len(merged) >= MAX_SENSES_PER_WORD:
                            break
                    return tuple(merged)

            return resolved_ko

    return _rank_senses_by_pos_frequency(
        english_wiktionary_senses,
        pos_sense_counts,
    )[:MAX_SENSES_PER_WORD]


def _compose_hyphenated_ipa(
    lowered_headword: str,
    *,
    kaikki_records: dict[str, DictionaryRecord],
    ipa_fallback_map: dict[str, str],
) -> str | None:
    """하이픈 복합어(예: `twenty-third`)의 구성 단어 IPA를 결합해 폴백 발음기호를 생성합니다."""
    if "-" not in lowered_headword:
        return None

    parts = [part for part in lowered_headword.split("-") if part]
    if len(parts) < 2:
        return None

    component_ipas: list[str] = []
    for part in parts:
        record = kaikki_records.get(part)
        part_ipa = (
            record.phonetic_ipa
            if record is not None and record.phonetic_ipa is not None
            else ipa_fallback_map.get(part)
        )
        if part_ipa is None:
            return None
        first_token = part_ipa.strip().split()[0]
        stripped_ipa = first_token.strip("/[]")
        if not stripped_ipa:
            return None
        component_ipas.append(stripped_ipa)

    return f"/{' '.join(component_ipas)}/"


def _build_lookup_candidates_for_word(word: WordEntry) -> tuple[str, ...]:
    """표제어 -> 별칭(예: livingroom -> living room) -> 이형 표기 순으로 조회 후보를 생성합니다."""
    lowered_headword = word.headword.lower()
    candidates: list[str] = [lowered_headword]
    alias = HEADWORD_LOOKUP_ALIASES.get(lowered_headword)
    if alias is not None:
        candidates.append(alias)
    for variant in word.variants:
        candidates.append(variant.lower())
    return tuple(candidates)