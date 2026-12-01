"""enrich_dictionary.py의 오픈소스 사전 스트리밍 매핑, 폴백 및 보완 로직 단위 테스트."""

import gzip
import json
from pathlib import Path

from k_voca_pipeline.enrich_dictionary import (
    collect_target_lookup_keys,
    enrich_vocabulary_entries,
    load_ipa_dict_fallback,
    load_korean_overrides,
    parse_kaikki_jsonl_for_targets,
)
from k_voca_pipeline.ko_wiktionary import parse_ko_wiktionary_for_targets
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


def test_parse_kaikki_extracts_sense_level_translations_and_skips_north_korea_tag(
    tmp_path: Path,
) -> None:
    """Kaikki 후처리 JSONL의 senses[*].translations 우선 추출과 North-Korea 태그 제외를 검증한다."""
    words = (WordEntry(id="w_0010", headword="above", level=WordLevel.ELEMENTARY),)

    kaikki_file = tmp_path / "kaikki_sense_level.jsonl"
    kaikki_rows: list[dict[str, object]] = [
        {
            "word": "above",
            "pos": "prep",
            "sounds": [{"ipa": "/əˈbʌv/", "tags": ["US"]}],
            "senses": [
                {
                    "translations": [
                        {
                            "code": "ko",
                            "word": "...우에",
                            "tags": ["North-Korea"],
                        },
                        {
                            "code": "ko",
                            "word": "...위에",
                        },
                    ]
                }
            ],
            "translations": [
                {"lang_code": "ko", "word": "이상으로"},
            ],
        }
    ]
    kaikki_file.write_text(
        "\n".join(json.dumps(row, ensure_ascii=False) for row in kaikki_rows),
        encoding="utf-8",
    )

    target_keys = collect_target_lookup_keys(words)
    kaikki_records = parse_kaikki_jsonl_for_targets(kaikki_file, target_keys)
    enriched, report = enrich_vocabulary_entries(words, kaikki_records=kaikki_records)

    assert report.words_with_senses == 1
    assert enriched[0].senses == (
        WordSense(part_of_speech="preposition", korean_meaning="위에"),
        WordSense(part_of_speech="preposition", korean_meaning="이상으로"),
    )


def test_three_tier_ko_wiktionary_pos_priority_and_hyphenated_ipa(
    tmp_path: Path,
) -> None:
    """한국어 Wiktionary(.gz) 1차 매핑, unknown 품사 보완, 우선순위 및 하이픈 IPA를 검증한다."""
    words = (
        WordEntry(id="w_0001", headword="a", level=WordLevel.ELEMENTARY),
        WordEntry(id="w_0002", headword="accomplish", level=WordLevel.COMMON),
        WordEntry(id="w_0003", headword="twenty-third", level=WordLevel.ELEMENTARY),
    )

    kaikki_file = tmp_path / "kaikki_en.jsonl"
    kaikki_rows: list[dict[str, object]] = [
        {
            "word": "a",
            "pos": "num",
            "sounds": [{"ipa": "/eɪ/", "tags": ["US"]}],
            "translations": [{"lang_code": "ko", "word": "가"}],
        },
        {
            "word": "a",
            "pos": "article",
            "sounds": [{"ipa": "/ə/", "tags": ["US"]}],
            "translations": [{"lang_code": "ko", "word": "하나의"}],
        },
        {
            "word": "accomplish",
            "pos": "verb",
            "sounds": [{"ipa": "/əˈkɑːm.plɪʃ/", "tags": ["US"]}],
            "translations": [],
        },
        {
            "word": "twenty",
            "pos": "num",
            "sounds": [{"ipa": "/ˈtwɛnti/ [-ɛɾ̃i]", "tags": ["US"]}],
            "translations": [{"lang_code": "ko", "word": "스물"}],
        },
        {
            "word": "third",
            "pos": "adj",
            "sounds": [{"ipa": "/θɜːrd/", "tags": ["US"]}],
            "translations": [{"lang_code": "ko", "word": "세 번째의"}],
        },
    ]
    kaikki_file.write_text(
        "\n".join(json.dumps(row, ensure_ascii=False) for row in kaikki_rows),
        encoding="utf-8",
    )

    ko_wiktionary_gz = tmp_path / "ko-extract.jsonl.gz"
    ko_rows: list[dict[str, object]] = [
        {
            "word": "a",
            "lang_code": "en",
            "pos": "article",
            "senses": [
                {
                    "glosses": [
                        "(부정관사) 어떤, 한. 뒤에 오는 낱말이 모음으로 시작될 때에는 'an'을 쓴다."
                    ]
                },
                {"glosses": [", Learning English (public domain)"]},
            ],
        },
        {
            "word": "accomplish",
            "lang_code": "en",
            "pos": "unknown",
            "senses": [{"glosses": ["완수하다."]}],
        },
    ]
    with gzip.open(ko_wiktionary_gz, mode="wt", encoding="utf-8") as gz_handle:
        gz_handle.write("\n".join(json.dumps(row, ensure_ascii=False) for row in ko_rows))

    target_keys = collect_target_lookup_keys(words)
    kaikki_records = parse_kaikki_jsonl_for_targets(kaikki_file, target_keys)
    ko_senses = parse_ko_wiktionary_for_targets(ko_wiktionary_gz, target_keys)

    enriched, report = enrich_vocabulary_entries(
        words,
        kaikki_records=kaikki_records,
        ko_wiktionary_senses=ko_senses,
    )

    by_headword = {word.headword: word for word in enriched}

    # 1. 한국어 위키낱말사전 1차 매핑 + 부가 문장/노이즈 제거
    assert by_headword["a"].senses == (
        WordSense(part_of_speech="article", korean_meaning="어떤, 한"),
    )
    # 2. 영문 Wiktionary 자체도 article이 num보다 우선 정렬됨
    assert kaikki_records["a"].senses[0] == WordSense(
        part_of_speech="article",
        korean_meaning="하나의",
    )
    # 3. 한국어판 unknown 품사가 영문판 primary_pos(verb)로 보완됨
    assert by_headword["accomplish"].senses == (
        WordSense(part_of_speech="verb", korean_meaning="완수하다"),
    )
    # 4. 하이픈 복합어 IPA 조합 폴백(twenty-third -> /ˈtwɛnti θɜːrd/)
    assert report.words_with_ipa == 3
    assert by_headword["twenty-third"].phonetic_ipa == "/ˈtwɛnti θɜːrd/"


def test_dominant_pos_from_en_wiktionary_supplements_missing_primary_pos_in_ko(
    tmp_path: Path,
) -> None:
    """한국어판에 주변 품사(sock=verb)만 있을 때 영문판 주 품사(noun=양말)를 최우선 보충한다."""
    words = (WordEntry(id="w_2400", headword="sock", level=WordLevel.ELEMENTARY),)

    kaikki_file = tmp_path / "kaikki_sock.jsonl"
    kaikki_rows: list[dict[str, object]] = [
        {
            "word": "sock",
            "pos": "noun",
            "sounds": [{"ipa": "/sɑk/", "tags": ["US"]}],
            "senses": [
                {"translations": [{"lang_code": "ko", "word": "양말"}]},
                {"glosses": ["covering for the foot"]},
            ],
        },
        {
            "word": "sock",
            "pos": "verb",
            "senses": [{"glosses": ["to hit"]}],
        },
    ]
    kaikki_file.write_text(
        "\n".join(json.dumps(row, ensure_ascii=False) for row in kaikki_rows),
        encoding="utf-8",
    )

    ko_file = tmp_path / "ko_sock.jsonl"
    ko_file.write_text(
        json.dumps(
            {
                "word": "sock",
                "lang_code": "en",
                "pos": "verb",
                "senses": [{"glosses": ["쥐어박다, 때리다"]}],
            },
            ensure_ascii=False,
        ),
        encoding="utf-8",
    )

    target_keys = collect_target_lookup_keys(words)
    kaikki_records = parse_kaikki_jsonl_for_targets(kaikki_file, target_keys)
    ko_senses = parse_ko_wiktionary_for_targets(ko_file, target_keys)

    enriched, _ = enrich_vocabulary_entries(
        words,
        kaikki_records=kaikki_records,
        ko_wiktionary_senses=ko_senses,
    )
    assert enriched[0].senses == (
        WordSense(part_of_speech="noun", korean_meaning="양말"),
        WordSense(part_of_speech="verb", korean_meaning="쥐어박다, 때리다"),
    )


def test_senses_ranked_by_word_pos_frequency_and_closed_class_preserved(
    tmp_path: Path,
) -> None:
    """단어별 영문 품사 빈도순으로 정렬하고, 수사 등 닫힌 품사는 명사 보충으로 덮지 않는다."""
    words = (
        WordEntry(id="w_0300", headword="book", level=WordLevel.ELEMENTARY),
        WordEntry(id="w_2700", headword="two", level=WordLevel.ELEMENTARY),
    )

    kaikki_file = tmp_path / "kaikki_rank.jsonl"
    kaikki_rows: list[dict[str, object]] = [
        {
            "word": "book",
            "pos": "noun",
            "senses": [{"glosses": ["a"]}, {"glosses": ["b"]}, {"glosses": ["c"]}],
        },
        {
            "word": "book",
            "pos": "verb",
            "senses": [{"glosses": ["reserve"]}],
        },
        {
            "word": "two",
            "pos": "noun",
            "senses": [
                {"translations": [{"lang_code": "ko", "word": "2달러 지폐"}]},
                {"glosses": ["bill"]},
                {"glosses": ["card"]},
            ],
        },
        {
            "word": "two",
            "pos": "num",
            "senses": [{"glosses": ["2"]}],
        },
    ]
    kaikki_file.write_text(
        "\n".join(json.dumps(row, ensure_ascii=False) for row in kaikki_rows),
        encoding="utf-8",
    )

    ko_file = tmp_path / "ko_rank.jsonl"
    ko_rows: list[dict[str, object]] = [
        {
            "word": "book",
            "lang_code": "en",
            "pos": "verb",
            "senses": [{"glosses": ["예약하다"]}],
        },
        {
            "word": "book",
            "lang_code": "en",
            "pos": "noun",
            "senses": [{"glosses": ["'도서와 관련된 의미'"]}, {"glosses": ["책"]}],
        },
        {
            "word": "two",
            "lang_code": "en",
            "pos": "num",
            "senses": [{"glosses": ["둘, 이"]}],
        },
    ]
    ko_file.write_text(
        "\n".join(json.dumps(row, ensure_ascii=False) for row in ko_rows),
        encoding="utf-8",
    )

    target_keys = collect_target_lookup_keys(words)
    kaikki_records = parse_kaikki_jsonl_for_targets(kaikki_file, target_keys)
    ko_senses = parse_ko_wiktionary_for_targets(ko_file, target_keys)

    enriched, _ = enrich_vocabulary_entries(
        words,
        kaikki_records=kaikki_records,
        ko_wiktionary_senses=ko_senses,
    )
    by_headword = {word.headword: word for word in enriched}

    # book은 noun 빈도가 verb보다 높으므로 책이 예약하다보다 먼저 배치되고 메타 헤더는 제거됨
    assert by_headword["book"].senses == (
        WordSense(part_of_speech="noun", korean_meaning="책"),
        WordSense(part_of_speech="verb", korean_meaning="예약하다"),
    )
    # two는 닫힌 품사(numeral)가 확보되어 있으므로 2달러 지폐(noun)가 앞을 덮지 않음
    assert by_headword["two"].senses == (
        WordSense(part_of_speech="numeral", korean_meaning="둘, 이"),
    )


