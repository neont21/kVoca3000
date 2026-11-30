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

from k_voca_pipeline.extract_vocab import extract_vocabulary_from_pdf, save_extracted_vocabulary
from k_voca_pipeline.schemas import WordEntry, WordSense

MAX_SENSES_PER_WORD: Final[int] = 3

# [별표 3] 원문의 붙여쓰기 예외 표기를 사전 표준 표제어로 매핑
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
    """오픈소스 사전에서 추출한 단일 표제어의 발음기호 및 품사별 한국어 뜻 후보."""

    phonetic_ipa: str | None
    senses: tuple[WordSense, ...]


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
    senses_by_key: dict[str, list[WordSense]] = defaultdict(list)
    seen_sense_pairs: dict[str, set[tuple[str, str]]] = defaultdict(set)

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

            _extract_ipa_from_kaikki_record(
                record=record,
                lookup_key=lookup_key,
                us_ipa_by_key=us_ipa_by_key,
                fallback_ipa_by_key=fallback_ipa_by_key,
            )
            _extract_korean_senses_from_kaikki_record(
                record=record,
                lookup_key=lookup_key,
                senses_by_key=senses_by_key,
                seen_sense_pairs=seen_sense_pairs,
            )

    result: dict[str, DictionaryRecord] = {}
    for lookup_key in target_lookup_keys:
        phonetic_ipa = us_ipa_by_key.get(lookup_key) or fallback_ipa_by_key.get(lookup_key)
        senses = tuple(senses_by_key.get(lookup_key, [])[:MAX_SENSES_PER_WORD])
        if phonetic_ipa is not None or senses:
            result[lookup_key] = DictionaryRecord(phonetic_ipa=phonetic_ipa, senses=senses)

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
    senses_by_key: dict[str, list[WordSense]],
    seen_sense_pairs: dict[str, set[tuple[str, str]]],
) -> None:
    """Kaikki 레코드의 `translations`에서 한국어(`ko`) 번역어를 최대 3개까지 추출합니다."""
    if len(senses_by_key[lookup_key]) >= MAX_SENSES_PER_WORD:
        return

    raw_pos = str(record.get("pos", "")).lower().strip()
    part_of_speech = POS_NORMALIZATION_MAP.get(raw_pos)
    if part_of_speech is None:
        return

    translations = record.get("translations")
    if not isinstance(translations, list):
        return

    for translation in translations:
        if len(senses_by_key[lookup_key]) >= MAX_SENSES_PER_WORD:
            break
        if not isinstance(translation, dict):
            continue
        if translation.get("lang_code") != "ko":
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
        senses_by_key[lookup_key].append(
            WordSense(part_of_speech=part_of_speech, korean_meaning=cleaned_korean)
        )


def collect_target_lookup_keys(words: tuple[WordEntry, ...]) -> frozenset[str]:
    """3,000단어의 표제어, 이형 표기, 별칭을 모두 포함하는 조회 키 집합을 생성합니다."""
    lookup_keys: set[str] = set()
    for word in words:
        lowered_headword = word.headword.lower()
        lookup_keys.add(lowered_headword)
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
    ipa_fallback_map: dict[str, str] | None = None,
    korean_overrides: dict[str, tuple[WordSense, ...]] | None = None,
) -> tuple[tuple[WordEntry, ...], DictionaryEnrichmentReport]:
    """3,000단어 튜플에 발음기호(IPA) 및 품사별 한국어 뜻을 매핑해 새 불변 튜플을 반환합니다."""
    fallback_ipa = ipa_fallback_map or {}
    overrides = korean_overrides or {}

    enriched_words: list[WordEntry] = []
    missing_ipa: list[str] = []
    missing_senses: list[str] = []

    for word in words:
        candidate_keys = _build_lookup_candidates_for_word(word)

        matched_ipa: str | None = None
        matched_senses: tuple[WordSense, ...] = ()

        for key in candidate_keys:
            record = kaikki_records.get(key)
            if record is not None:
                if matched_ipa is None and record.phonetic_ipa is not None:
                    matched_ipa = record.phonetic_ipa
                if not matched_senses and record.senses:
                    matched_senses = record.senses

        if matched_ipa is None:
            for key in candidate_keys:
                if key in fallback_ipa:
                    matched_ipa = fallback_ipa[key]
                    break

        # 수동 검수 보완 사전이 존재하면 최우선 적용
        for key in candidate_keys:
            if key in overrides:
                matched_senses = overrides[key][:MAX_SENSES_PER_WORD]
                break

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


if __name__ == "__main__":
    source_pdf = Path("raw_data/source.pdf")
    kaikki_path = Path("raw_data/kaikki.org-dictionary-English.jsonl")
    ipa_dict_path = Path("raw_data/en_US.txt")
    overrides_path = Path("raw_data/korean_overrides.json")
    output_path = Path("raw_data/enriched_words_3000.json")

    base_words = extract_vocabulary_from_pdf(source_pdf)
    target_keys = collect_target_lookup_keys(base_words)
    kaikki_data = parse_kaikki_jsonl_for_targets(kaikki_path, target_keys)
    ipa_fallback = load_ipa_dict_fallback(ipa_dict_path)
    overrides_data = load_korean_overrides(overrides_path)

    enriched, enrichment_report = enrich_vocabulary_entries(
        base_words,
        kaikki_records=kaikki_data,
        ipa_fallback_map=ipa_fallback,
        korean_overrides=overrides_data,
    )
    save_extracted_vocabulary(enriched, output_path)
    print(
        f"사전 매핑 완료: total={enrichment_report.total_words}, "
        f"ipa={enrichment_report.words_with_ipa}, "
        f"senses={enrichment_report.words_with_senses}"
    )