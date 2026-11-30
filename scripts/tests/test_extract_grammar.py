"""extract_grammar.py 및 chunking.py의 40개 범주 매핑·추출·인덱스 계산 검증 테스트."""

from pathlib import Path

import pytest

from k_voca_pipeline.chunking import (
    ChunkSegmentSpec,
    build_chunk_tokens_from_segments,
    build_scramble_tokens_from_chunks,
)
from k_voca_pipeline.extract_grammar import (
    EXPECTED_CURRICULUM_FORM_COUNT,
    EXPECTED_OFFICIAL_EXAMPLE_COUNT,
    FORM_ID_TO_GRAMMAR_CATEGORY,
    extract_official_grammar_examples,
)
from k_voca_pipeline.schemas import ChunkRole, GrammarCategory, SchoolLevel

SOURCE_PDF_PATH = Path(__file__).resolve().parent.parent / "raw_data" / "source.pdf"


def test_all_40_curriculum_forms_map_to_8_grammar_categories() -> None:
    """[별표 4] 1~40번 공식 범주가 누락 없이 8대 문법 카테고리 전체를 커버함을 검증한다."""
    assert sorted(FORM_ID_TO_GRAMMAR_CATEGORY.keys()) == list(
        range(1, EXPECTED_CURRICULUM_FORM_COUNT + 1)
    )
    mapped_categories = set(FORM_ID_TO_GRAMMAR_CATEGORY.values())
    assert mapped_categories == set(GrammarCategory)


def test_chunking_builder_computes_exact_indices_even_with_repeated_words() -> None:
    """단어 반복 문장에서도 순차 커서로 정확한 Chunk 인덱스와 어순 토큰을 생성함을 검증한다."""
    english_text = "The girl who is playing the piano is called Ann."
    segments = (
        ChunkSegmentSpec(text="The girl", role=ChunkRole.SUBJECT, label="S"),
        ChunkSegmentSpec(
            text="who is playing the piano",
            role=ChunkRole.MODIFIER,
            label="수식(관계절)",
            parenthesized=True,
        ),
        ChunkSegmentSpec(text="is called", role=ChunkRole.VERB, label="V"),
        ChunkSegmentSpec(text="Ann", role=ChunkRole.COMPLEMENT, label="C"),
    )

    chunks = build_chunk_tokens_from_segments(english_text, segments)
    assert len(chunks) == 4
    assert english_text[chunks[0].start_index : chunks[0].end_index] == "The girl"
    assert english_text[chunks[2].start_index : chunks[2].end_index] == "is called"
    assert chunks[1].parenthesized is True

    scramble = build_scramble_tokens_from_chunks(english_text, chunks)
    assert scramble == ("The girl", "who is playing the piano", "is called", "Ann.")


def test_chunking_builder_raises_when_segment_missing() -> None:
    """원문에 존재하지 않는 조각이 전달되면 ValueError가 발생함을 검증한다."""
    with pytest.raises(ValueError, match="원문에서 Chunk 조각을 찾을 수 없습니다"):
        build_chunk_tokens_from_segments(
            "He runs fast.",
            (ChunkSegmentSpec(text="she", role=ChunkRole.SUBJECT, label="S"),),
        )


@pytest.mark.skipif(
    not SOURCE_PDF_PATH.is_file(),
    reason="원천 PDF 파일(scripts/raw_data/source.pdf)이 배치된 로컬 환경에서만 실행합니다.",
)
def test_extract_official_grammar_examples_from_source_pdf() -> None:
    """실제 교육부 PDF 56~65쪽에서 40개 범주, 350개 공식 예문과 62쪽 보정 케이스를 검증한다."""
    examples = extract_official_grammar_examples(SOURCE_PDF_PATH)

    assert len(examples) == EXPECTED_OFFICIAL_EXAMPLE_COUNT
    assert examples[0].curriculum_form_id == 1
    assert examples[0].curriculum_form_name == "Nouns"
    assert examples[-1].curriculum_form_id == 40
    assert examples[-1].curriculum_form_name == "Passive Voice"

    # 원문 62쪽 ● 누락 행 보정 검증
    missing_dot_matches = [
        example
        for example in examples
        if example.english_text == "I'd rather we had dinner now."
    ]
    assert len(missing_dot_matches) == 1
    assert missing_dot_matches[0].recommended_school_level == SchoolLevel.HIGH