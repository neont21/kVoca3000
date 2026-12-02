"""케이보카 3000 정적 JSON 번들(assets/data/) 원클릭 빌드 CLI 오케스트레이터.

`scripts/raw_data/`의 원천 데이터(`source.pdf`, `kaikki.org-dictionary-English.jsonl`,
`en_US.txt`, `tatoeba_eng_kor.tsv`, 선택적 `korean_overrides.json`/`curated_sentences.json`)를
순차 처리해 어휘 통제율 100%가 검증된 `assets/data/` 번들 3종을 생성합니다.
"""

from __future__ import annotations

import argparse
import json
from pathlib import Path

from k_voca_pipeline.auto_chunker import (
    build_chunks_from_spacy_doc,
    load_english_nlp_model,
)
from k_voca_pipeline.build_bundle import build_static_bundle
from k_voca_pipeline.build_examples import (
    bind_examples_to_vocabulary,
    load_curated_sentences,
    match_tatoeba_controlled_examples,
)
from k_voca_pipeline.chunking import (
    ChunkSegmentSpec,
    build_chunk_tokens_from_segments,
    build_scramble_tokens_from_chunks,
)
from k_voca_pipeline.enrich_dictionary import (
    collect_target_lookup_keys,
    enrich_vocabulary_entries,
    load_ipa_dict_fallback,
    load_korean_overrides,
    parse_kaikki_jsonl_for_targets,
)
from k_voca_pipeline.extract_grammar import extract_official_grammar_examples
from k_voca_pipeline.extract_vocab import extract_vocabulary_from_pdf
from k_voca_pipeline.ko_wiktionary import (
    parse_ko_wiktionary_for_targets,
    resolve_ko_wiktionary_path,
)
from k_voca_pipeline.schemas import (
    ChunkRole,
    GrammarCategory,
    GrammarSentence,
    SchoolLevel,
)
from k_voca_pipeline.validate_coverage import VocabularyCoverageValidator


def build_featured_chunked_sentences(
    validator: VocabularyCoverageValidator,
) -> tuple[GrammarSentence, ...]:
    """고교 핵심 문법 8대 카테고리를 대표하는 끊어 읽기(Chunking) 검증 문장을 생성합니다."""
    specs: tuple[
        tuple[
            str,
            str,
            str,
            GrammarCategory,
            int,
            str,
            SchoolLevel,
            tuple[ChunkSegmentSpec, ...],
        ],
        ...,
    ] = (
        (
            "s_0001",
            "The girl who is playing the piano is called Ann.",
            "피아노를 치고 있는 그 소녀는 앤이라고 불린다.",
            GrammarCategory.RELATIVES_AND_CONJUNCTIONS,
            30,
            "Relative Clauses",
            SchoolLevel.MIDDLE,
            (
                ChunkSegmentSpec("The girl", ChunkRole.SUBJECT, "S"),
                ChunkSegmentSpec(
                    "who is playing the piano",
                    ChunkRole.MODIFIER,
                    "수식(관계절)",
                    parenthesized=True,
                ),
                ChunkSegmentSpec("is called", ChunkRole.VERB, "V"),
                ChunkSegmentSpec("Ann", ChunkRole.COMPLEMENT, "C"),
            ),
        ),
        (
            "s_0002",
            "Walking along the street, I met an old friend.",
            "거리를 따라 걷다가 나는 오랜 친구를 만났다.",
            GrammarCategory.NON_FINITE_VERBS,
            32,
            "Adverbial Participles",
            SchoolLevel.MIDDLE,
            (
                ChunkSegmentSpec(
                    "Walking along the street,",
                    ChunkRole.MODIFIER,
                    "수식(분사구문)",
                    parenthesized=True,
                ),
                ChunkSegmentSpec("I", ChunkRole.SUBJECT, "S"),
                ChunkSegmentSpec("met", ChunkRole.VERB, "V"),
                ChunkSegmentSpec("an old friend", ChunkRole.OBJECT, "O"),
            ),
        ),
        (
            "s_0003",
            "It is important to protect our environment.",
            "우리의 환경을 보호하는 것은 중요하다.",
            GrammarCategory.SPECIAL_CONSTRUCTIONS,
            38,
            "Anticipatory It",
            SchoolLevel.MIDDLE,
            (
                ChunkSegmentSpec("It", ChunkRole.SUBJECT, "가주어"),
                ChunkSegmentSpec("is", ChunkRole.VERB, "V"),
                ChunkSegmentSpec("important", ChunkRole.COMPLEMENT, "C"),
                ChunkSegmentSpec(
                    "to protect our environment",
                    ChunkRole.SUBJECT,
                    "진주어",
                ),
            ),
        ),
        (
            "s_0004",
            "The novel was written by Mark Twain.",
            "그 소설은 마크 트웨인에 의해 쓰였다.",
            GrammarCategory.SENTENCE_PATTERNS_AND_VOICE,
            40,
            "Passive Voice",
            SchoolLevel.MIDDLE,
            (
                ChunkSegmentSpec("The novel", ChunkRole.SUBJECT, "S"),
                ChunkSegmentSpec("was written", ChunkRole.VERB, "V(수동)"),
                ChunkSegmentSpec(
                    "by Mark Twain",
                    ChunkRole.MODIFIER,
                    "수식(행위자)",
                    parenthesized=True,
                ),
            ),
        ),
        (
            "s_0005",
            "If I were a bird, I could fly home.",
            "내가 새라면 집으로 날아갈 수 있을 텐데.",
            GrammarCategory.CONDITIONALS_AND_SPEECH,
            25,
            "Unreal Conditionals",
            SchoolLevel.MIDDLE,
            (
                ChunkSegmentSpec(
                    "If I were a bird,",
                    ChunkRole.MODIFIER,
                    "수식(가정절)",
                    parenthesized=True,
                ),
                ChunkSegmentSpec("I", ChunkRole.SUBJECT, "S"),
                ChunkSegmentSpec("could fly", ChunkRole.VERB, "V"),
                ChunkSegmentSpec(
                    "home",
                    ChunkRole.MODIFIER,
                    "수식(장소)",
                    parenthesized=True,
                ),
            ),
        ),
        (
            "s_0006",
            "She is one of the smartest students in my class.",
            "그녀는 우리 반에서 가장 똑똑한 학생들 중 한 명이다.",
            GrammarCategory.COMPARISON_AND_DEGREE,
            14,
            "Superlatives",
            SchoolLevel.HIGH,
            (
                ChunkSegmentSpec("She", ChunkRole.SUBJECT, "S"),
                ChunkSegmentSpec("is", ChunkRole.VERB, "V"),
                ChunkSegmentSpec(
                    "one of the smartest students",
                    ChunkRole.COMPLEMENT,
                    "C",
                ),
                ChunkSegmentSpec(
                    "in my class",
                    ChunkRole.MODIFIER,
                    "수식(범위)",
                    parenthesized=True,
                ),
            ),
        ),
        (
            "s_0007",
            "I will have finished my homework by the time you get here.",
            "네가 여기 도착할 때쯤이면 나는 숙제를 끝마쳤을 것이다.",
            GrammarCategory.TENSES_AND_MODALS,
            9,
            "Perfectives",
            SchoolLevel.HIGH,
            (
                ChunkSegmentSpec("I", ChunkRole.SUBJECT, "S"),
                ChunkSegmentSpec("will have finished", ChunkRole.VERB, "V(미래완료)"),
                ChunkSegmentSpec("my homework", ChunkRole.OBJECT, "O"),
                ChunkSegmentSpec(
                    "by the time you get here",
                    ChunkRole.MODIFIER,
                    "수식(시간절)",
                    parenthesized=True,
                ),
            ),
        ),
        (
            "s_0008",
            "The fact that she was late did not surprise me.",
            "그녀가 늦었다는 사실은 나를 놀라게 하지 않았다.",
            GrammarCategory.NOUNS_AND_PRONOUNS,
            39,
            "Appositives",
            SchoolLevel.HIGH,
            (
                ChunkSegmentSpec("The fact", ChunkRole.SUBJECT, "S"),
                ChunkSegmentSpec(
                    "that she was late",
                    ChunkRole.MODIFIER,
                    "수식(동격절)",
                    parenthesized=True,
                ),
                ChunkSegmentSpec("did not surprise", ChunkRole.VERB, "V"),
                ChunkSegmentSpec("me", ChunkRole.OBJECT, "O"),
            ),
        ),
    )

    sentences: list[GrammarSentence] = []
    for (
        sentence_id,
        english_text,
        korean_translation,
        category,
        form_id,
        form_name,
        school_level,
        segment_specs,
    ) in specs:
        coverage = validator.evaluate_sentence(english_text)
        if not coverage.is_fully_covered:
            raise ValueError(
                f"대표 시드 문장이 어휘 통제율 100%를 위반했습니다: "
                f"{sentence_id} unknown={coverage.unknown_tokens}"
            )
        chunks = build_chunk_tokens_from_segments(english_text, segment_specs)
        scramble_tokens = build_scramble_tokens_from_chunks(english_text, chunks)
        sentences.append(
            GrammarSentence(
                id=sentence_id,
                english_text=english_text,
                korean_translation=korean_translation,
                grammar_category=category,
                curriculum_form_id=form_id,
                curriculum_form_name=form_name,
                recommended_school_level=school_level,
                linked_word_ids=coverage.linked_word_ids,
                chunks=chunks,
                scramble_tokens=scramble_tokens,
            )
        )

    return tuple(sentences)


def build_verified_official_grammar_sentences(
    *,
    pdf_path: Path,
    translations_path: Path,
    validator: VocabularyCoverageValidator,
    starting_sequence: int = 9,
) -> tuple[GrammarSentence, ...]:
    """검수된 교육부 공식 문법 예문에 한국어 해석과 spaCy 청킹을 결합해 Track 2 풀을 생성합니다."""
    if not translations_path.is_file():
        return ()

    raw_translations = json.loads(translations_path.read_text(encoding="utf-8"))
    if not isinstance(raw_translations, dict):
        raise ValueError(f"번역 JSON 최상위는 객체(dict)여야 합니다: {translations_path}")

    official_examples = extract_official_grammar_examples(pdf_path)
    selected_examples = [
        example for example in official_examples if example.id in raw_translations
    ]
    if not selected_examples:
        return ()

    nlp = load_english_nlp_model()
    texts = [example.english_text for example in selected_examples]
    sentences: list[GrammarSentence] = []

    sequence = starting_sequence
    for example, doc in zip(
        selected_examples, nlp.pipe(texts, batch_size=64), strict=True
    ):
        coverage = validator.evaluate_sentence(example.english_text)
        if not coverage.is_fully_covered:
            continue
        chunks = build_chunks_from_spacy_doc(doc)
        if not chunks:
            continue
        scramble_tokens = build_scramble_tokens_from_chunks(
            example.english_text,
            chunks,
        )
        sentences.append(
            GrammarSentence(
                id=f"s_{sequence:04d}",
                english_text=example.english_text,
                korean_translation=str(raw_translations[example.id]),
                grammar_category=example.grammar_category,
                curriculum_form_id=example.curriculum_form_id,
                curriculum_form_name=example.curriculum_form_name,
                recommended_school_level=example.recommended_school_level,
                linked_word_ids=coverage.linked_word_ids,
                chunks=chunks,
                scramble_tokens=scramble_tokens,
            )
        )
        sequence += 1

    return tuple(sentences)


def run_full_pipeline(
    *,
    raw_data_dir: Path,
    output_dir: Path,
    bundle_version: int = 2,
) -> None:
    """원천 추출 → 3계층 사전 매핑 → Track 2 공식 구문 + Track 1 예문 분리 결합 → 번들 빌드."""
    pdf_path = raw_data_dir / "source.pdf"
    kaikki_path = raw_data_dir / "kaikki.org-dictionary-English.jsonl"
    ko_wiktionary_path = resolve_ko_wiktionary_path(raw_data_dir)
    ipa_dict_path = raw_data_dir / "en_US.txt"
    data_dir = raw_data_dir.parent / "data"
    versioned_overrides_path = data_dir / "korean_overrides.json"
    overrides_path = (
        versioned_overrides_path
        if versioned_overrides_path.is_file()
        else raw_data_dir / "korean_overrides.json"
    )
    official_translations_path = data_dir / "official_grammar_translations.json"
    tatoeba_path = raw_data_dir / "tatoeba_eng_kor.tsv"
    curated_path = raw_data_dir / "curated_sentences.json"

    print("[1/5] 교육부 공식 PDF에서 기본 어휘 3,000단어 추출 중...")
    base_words = extract_vocabulary_from_pdf(pdf_path)

    print("[2/5] 오픈소스 사전(한국어·영어 Wiktionary + ipa-dict) 3계층 매핑 중...")
    target_keys = collect_target_lookup_keys(base_words)
    ko_wiktionary_senses = (
        parse_ko_wiktionary_for_targets(ko_wiktionary_path, target_keys)
        if ko_wiktionary_path is not None
        else {}
    )
    kaikki_records = (
        parse_kaikki_jsonl_for_targets(kaikki_path, target_keys)
        if kaikki_path.is_file()
        else {}
    )
    ipa_fallback = load_ipa_dict_fallback(ipa_dict_path)
    korean_overrides = load_korean_overrides(overrides_path)

    enriched_words, dict_report = enrich_vocabulary_entries(
        base_words,
        kaikki_records=kaikki_records,
        ko_wiktionary_senses=ko_wiktionary_senses,
        ipa_fallback_map=ipa_fallback,
        korean_overrides=korean_overrides,
    )
    print(
        f"      사전 매핑 완료: IPA {dict_report.words_with_ipa}/{dict_report.total_words}, "
        f"한국어 뜻 {dict_report.words_with_senses}/{dict_report.total_words}"
    )

    print("[3/5] Track 2 전용 교육부 공식 문법 구문(검수 165문장) 생성 중...")
    validator = VocabularyCoverageValidator(enriched_words)
    featured_sentences = build_featured_chunked_sentences(validator)
    official_grammar_sentences = build_verified_official_grammar_sentences(
        pdf_path=pdf_path,
        translations_path=official_translations_path,
        validator=validator,
        starting_sequence=len(featured_sentences) + 1,
    )
    extra_curated, curated_rejected = load_curated_sentences(curated_path, validator)
    curated_sentences = (
        featured_sentences + official_grammar_sentences + extra_curated
    )
    print(
        f"      Track 2 검수 구문 준비 완료: {len(curated_sentences)}문장 "
        f"(대표 {len(featured_sentences)} + 공식 {len(official_grammar_sentences)})"
    )

    already_covered_ids = frozenset(
        word_id
        for sentence in curated_sentences
        for word_id in sentence.linked_word_ids
    )

    print("[4/5] Track 1 단어 예문용 Tatoeba 영한 코퍼스 어휘 통제 100% 매칭 중...")
    tatoeba_sentences, tatoeba_word_map, tatoeba_rejected = (
        match_tatoeba_controlled_examples(
            tatoeba_path,
            enriched_words,
            validator,
            starting_sentence_sequence=len(curated_sentences) + 1,
            already_covered_word_ids=already_covered_ids,
        )
    )

    final_words, all_sentences, example_report = bind_examples_to_vocabulary(
        enriched_words,
        curated_sentences=curated_sentences,
        tatoeba_sentences=tatoeba_sentences,
        tatoeba_word_map=tatoeba_word_map,
        rejected_sentence_count=curated_rejected + tatoeba_rejected,
    )
    chunked_count = sum(1 for sentence in all_sentences if sentence.chunks)
    print(
        f"      예문 결합 완료: Track 1 예문 연결 {example_report.words_with_example}/"
        f"{example_report.total_words}단어, Track 2 구문 {chunked_count}문장, "
        f"총 {example_report.total_sentences}문장"
    )

    print(f"[5/5] 최종 정적 JSON 번들 생성 중 -> {output_dir}")
    manifest = build_static_bundle(
        words=final_words,
        sentences=all_sentences,
        output_dir=output_dir,
        bundle_version=bundle_version,
    )
    print(
        f"완료! version={manifest.bundle_version}, words={manifest.word_count}, "
        f"sentences={manifest.sentence_count}, sha256={manifest.sha256[:12]}..."
    )


def main() -> None:
    """CLI 진입점 (`uv run k-voca-pipeline`)."""
    parser = argparse.ArgumentParser(
        description="케이보카 3000 정적 어휘·구문 JSON 번들 빌더",
    )
    parser.add_argument(
        "--raw-data-dir",
        type=Path,
        default=Path("raw_data"),
        help="원천 데이터 디렉토리 경로 (기본값: raw_data)",
    )
    parser.add_argument(
        "--output-dir",
        type=Path,
        default=Path("../assets/data"),
        help="출력 번들 디렉토리 경로 (기본값: ../assets/data)",
    )
    parser.add_argument(
        "--version",
        type=int,
        default=4,
        help="번들 정수 버전 코드 (기본값: 4)",
    )
    arguments = parser.parse_args()
    run_full_pipeline(
        raw_data_dir=arguments.raw_data_dir,
        output_dir=arguments.output_dir,
        bundle_version=arguments.version,
    )


if __name__ == "__main__":
    main()
