"""enrich_dictionary.py의 오픈소스 사전 스트리밍 매핑, 폴백 및 보완 로직 단위 테스트."""

import json
from pathlib import Path

from k_voca_pipeline.enrich_dictionary import (
    collect_target_lookup_keys,
    enrich_vocabulary_entries,
    load_ipa_dict_fallback,
    load_korean_overrides,
    parse_kaikki_jsonl_for_targets,
)
from k_voca_pipeline.schemas import WordEntry, WordLevel, WordSense


def test_parse_kaikki_and_enrich_with_us_ipa_variants_aliases_and_fallbacks(
    tmp_path: Path,
) -> None:
    """US IPA 우선 선택, 최대 3개 뜻 제한, 이형/별칭/ipa-dict/overrides 폴백을 검증한다."""
    words = (
        WordEntry(id="w_0001", headword="act", level=WordLevel.ELEMENTARY),
        WordEntry(
            id="w_0002",
            headword="advertize",
            level=WordLevel.COMMON,
            variants=("advertise",),
        ),
        WordEntry(id="w_0003", headword="livingroom", level=WordLevel.COMMON),
    )

    kaikki_file = tmp_path / "kaikki_sample.jsonl"
    kaikki_rows: list[dict[str, object]] = [
        {
            "word": "act",
            "pos": "verb",
            "sounds": [
                {"ipa": "/ɑːkt/", "tags": ["UK"]},
                {"ipa": "/ækt/", "tags": ["US"]},
            ],
            "translations": [
                {"lang_code": "ko", "word": "행동하다 (to behave)"},
                {"lang_code": "ko", "word": "연기하다"},
                {"lang_code": "ko", "word": "romanized-only"},
                {"lang_code": "ko", "word": "행동하다"},  # 중복 제거 대상
            ],
        },
        {
            "word": "act",
            "pos": "noun",
            "sounds": [],
            "translations": [
                {"lang_code": "ko", "word": "행위"},
                {"lang_code": "ko", "word": "법률"},  # 최대 3개 제한으로 제외
            ],
        },
        {
            "word": "advertise",
            "pos": "verb",
            "sounds": [],
            "translations": [{"lang_code": "ko", "word": "광고하다"}],
        },
        {
            "word": "living room",
            "pos": "noun",
            "sounds": [{"ipa": "/ˈlɪvɪŋ ɹuːm/"}],
            "translations": [{"lang_code": "ko", "word": "거실"}],
        },
    ]
    kaikki_file.write_text(
        "\n".join(json.dumps(row, ensure_ascii=False) for row in kaikki_rows),
        encoding="utf-8",
    )

    ipa_file = tmp_path / "en_US.txt"
    ipa_file.write_text("advertise\t/ˈædvɚtaɪz/, /ˌædvɚˈtaɪz/\n", encoding="utf-8")

    overrides_file = tmp_path / "korean_overrides.json"
    overrides_file.write_text(
        json.dumps(
            {
                "living room": [
                    {"partOfSpeech": "noun", "koreanMeaning": "거실, 응접실"},
                ]
            },
            ensure_ascii=False,
        ),
        encoding="utf-8",
    )

    target_keys = collect_target_lookup_keys(words)
    kaikki_records = parse_kaikki_jsonl_for_targets(kaikki_file, target_keys)
    ipa_fallback = load_ipa_dict_fallback(ipa_file)
    overrides = load_korean_overrides(overrides_file)

    enriched, report = enrich_vocabulary_entries(
        words,
        kaikki_records=kaikki_records,
        ipa_fallback_map=ipa_fallback,
        korean_overrides=overrides,
    )

    assert report.total_words == 3
    assert report.words_with_ipa == 3
    assert report.words_with_senses == 3

    by_headword = {word.headword: word for word in enriched}

    # 1. US IPA 우선 + 괄호 노이즈·로마자·중복 제거 + 최대 3개 제한
    assert by_headword["act"].phonetic_ipa == "/ækt/"
    assert by_headword["act"].senses == (
        WordSense(part_of_speech="verb", korean_meaning="행동하다"),
        WordSense(part_of_speech="verb", korean_meaning="연기하다"),
        WordSense(part_of_speech="noun", korean_meaning="행위"),
    )

    # 2. 이형 표기(advertise)로 뜻 매칭 + ipa-dict 폴백 IPA 매칭
    assert by_headword["advertize"].phonetic_ipa == "/ˈædvɚtaɪz/"
    assert by_headword["advertize"].senses == (
        WordSense(part_of_speech="verb", korean_meaning="광고하다"),
    )

    # 3. 별칭(livingroom -> living room) + overrides 최우선 적용
    assert by_headword["livingroom"].phonetic_ipa == "/ˈlɪvɪŋ ɹuːm/"
    assert by_headword["livingroom"].senses == (
        WordSense(part_of_speech="noun", korean_meaning="거실, 응접실"),
    )