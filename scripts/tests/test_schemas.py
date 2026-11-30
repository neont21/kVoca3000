"""schemas.py의 불변성, camelCase 직렬화 및 Chunk 인덱스 무결성 검증 테스트."""

from datetime import UTC, datetime

import pytest
from pydantic import ValidationError

from k_voca_pipeline.schemas import (
    BundleManifest,
    ChunkRole,
    ChunkToken,
    GrammarCategory,
    GrammarSentence,
    SchoolLevel,
    WordEntry,
    WordLevel,
    WordSense,
)


def test_word_entry_serializes_to_camel_case_and_enforces_immutability() -> None:
    """WordEntry가 Dart 호환 camelCase로 직렬화되며 생성 후 변경이 불가함을 검증한다."""
    word = WordEntry(
        id="w_0012",
        headword="act",
        level=WordLevel.ELEMENTARY,
        explicit_derivatives=("actual", "interact"),
        phonetic_ipa="/ækt/",
        senses=(
            WordSense(part_of_speech="verb", korean_meaning="행동하다"),
            WordSense(part_of_speech="noun", korean_meaning="행위"),
        ),
        example_sentence_id="s_0001",
    )

    serialized = word.model_dump(by_alias=True)
    assert serialized["explicitDerivatives"] == ("actual", "interact")
    assert serialized["phoneticIpa"] == "/ækt/"
    assert serialized["senses"][0]["partOfSpeech"] == "verb"
    assert serialized["exampleSentenceId"] == "s_0001"

    attribute_name = "headword"
    with pytest.raises(ValidationError):
        setattr(word, attribute_name, "changed")


def test_word_entry_rejects_more_than_three_senses() -> None:
    """한국어 핵심 뜻이 최대 3개 제한을 초과하면 ValidationError가 발생함을 검증한다."""
    excess_senses = tuple(
        WordSense(part_of_speech="noun", korean_meaning=f"뜻{index}")
        for index in range(4)
    )

    with pytest.raises(ValidationError):
        WordEntry(
            id="w_0001",
            headword="run",
            level=WordLevel.ELEMENTARY,
            senses=excess_senses,
        )


def test_grammar_sentence_validates_chunk_indices_and_slices() -> None:
    """유효한 ChunkToken 인덱스가 원문 슬라이스와 정확히 일치함을 검증한다."""
    english_text = "The girl who is playing the piano is called Ann."
    sentence = GrammarSentence(
        id="s_0001",
        english_text=english_text,
        korean_translation="피아노를 치고 있는 그 소녀는 앤이라고 불린다.",
        grammar_category=GrammarCategory.RELATIVES_AND_CONJUNCTIONS,
        curriculum_form_id=30,
        curriculum_form_name="Relative Clauses",
        recommended_school_level=SchoolLevel.MIDDLE,
        linked_word_ids=("w_0842", "w_1910"),
        chunks=(
            ChunkToken(start_index=0, end_index=8, role=ChunkRole.SUBJECT, label="S"),
            ChunkToken(
                start_index=9,
                end_index=33,
                role=ChunkRole.MODIFIER,
                label="수식(관계절)",
                parenthesized=True,
            ),
            ChunkToken(start_index=34, end_index=43, role=ChunkRole.VERB, label="V"),
            ChunkToken(start_index=44, end_index=47, role=ChunkRole.COMPLEMENT, label="C"),
        ),
        scramble_tokens=("The girl", "who is playing the piano", "is called", "Ann."),
    )

    assert english_text[sentence.chunks[0].start_index : sentence.chunks[0].end_index] == "The girl"
    assert (
        english_text[sentence.chunks[1].start_index : sentence.chunks[1].end_index]
        == "who is playing the piano"
    )


def test_grammar_sentence_rejects_overlapping_or_out_of_bounds_chunks() -> None:
    """중첩되거나 원문 길이를 초과하는 ChunkToken을 거부함을 검증한다."""
    with pytest.raises(ValidationError):
        GrammarSentence(
            id="s_0002",
            english_text="He runs fast.",
            korean_translation="그는 빠르게 달린다.",
            grammar_category=GrammarCategory.TENSES_AND_MODALS,
            curriculum_form_id=7,
            curriculum_form_name="Tenses",
            recommended_school_level=SchoolLevel.ELEMENTARY,
            chunks=(
                ChunkToken(start_index=0, end_index=5, role=ChunkRole.SUBJECT, label="S"),
                ChunkToken(start_index=3, end_index=7, role=ChunkRole.VERB, label="V"),
            ),
        )

    with pytest.raises(ValidationError):
        GrammarSentence(
            id="s_0003",
            english_text="Short.",
            korean_translation="짧다.",
            grammar_category=GrammarCategory.NOUNS_AND_PRONOUNS,
            curriculum_form_id=1,
            curriculum_form_name="Nouns",
            recommended_school_level=SchoolLevel.ELEMENTARY,
            chunks=(
                ChunkToken(start_index=0, end_index=99, role=ChunkRole.SUBJECT, label="S"),
            ),
        )


def test_bundle_manifest_enforces_exact_3000_word_count() -> None:
    """BundleManifest가 word_count == 3000 불변량을 강제함을 검증한다."""
    valid_hash = "a" * 64
    manifest = BundleManifest(
        bundle_version=1,
        published_at=datetime.now(UTC),
        word_count=3000,
        sentence_count=3000,
        sha256=valid_hash,
    )
    assert manifest.word_count == 3000

    invalid_payload: dict[str, object] = {
        "bundle_version": 1,
        "published_at": datetime.now(UTC),
        "word_count": 2999,
        "sentence_count": 3000,
        "sha256": valid_hash,
    }
    with pytest.raises(ValidationError):
        BundleManifest.model_validate(invalid_payload)