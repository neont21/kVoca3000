"""extract_vocab.py의 엣지 케이스 정규화 및 실제 PDF 3,000단어 추출 검증 테스트."""

from pathlib import Path

import pytest

from k_voca_pipeline.extract_vocab import (
    EXPECTED_COMMON_COUNT,
    EXPECTED_ELEMENTARY_COUNT,
    EXPECTED_HIGH_SCHOOL_COUNT,
    EXPECTED_TOTAL_WORD_COUNT,
    extract_vocabulary_from_pdf,
    merge_wrapped_lines,
    parse_single_vocab_entry,
)
from k_voca_pipeline.schemas import WordLevel

SOURCE_PDF_PATH = Path(__file__).resolve().parent.parent / "raw_data" / "source.pdf"


def test_merge_wrapped_lines_handles_all_curriculum_edge_cases() -> None:
    """줄바꿈된 괄호 파생어, 괄호 내부 줄바꿈, 슬래시 줄바꿈, soft hyphen 정규화를 검증한다."""
    sample_lines = [
        "administer",
        "(administration)",
        "behave (behavior /",
        "behaviour)",
        "mathematics* / maths* /",
        "math*",
        "moon* (half\u00admoon)",
    ]

    merged = merge_wrapped_lines(sample_lines)
    assert merged == [
        "administer (administration)",
        "behave (behavior / behaviour)",
        "mathematics* / maths* / math*",
        "moon* (half-moon)",
    ]


def test_parse_single_vocab_entry_normalizes_missing_space_and_variants() -> None:
    """공백 누락, 슬래시 이형 표기, 괄호 내 쉼표·슬래시 혼용 파생어 파싱을 검증한다."""
    cycle_entry = parse_single_vocab_entry("cycle**(recycle, cyclist)", sequence_number=660)
    assert cycle_entry.id == "w_0660"
    assert cycle_entry.headword == "cycle"
    assert cycle_entry.level == WordLevel.COMMON
    assert cycle_entry.explicit_derivatives == ("recycle", "cyclist")

    math_entry = parse_single_vocab_entry(
        "mathematics* / maths* / math*",
        sequence_number=1620,
    )
    assert math_entry.headword == "mathematics"
    assert math_entry.level == WordLevel.ELEMENTARY
    assert math_entry.variants == ("maths", "math")

    critic_entry = parse_single_vocab_entry(
        "critic (criticize / criticise, criticism)",
        sequence_number=645,
    )
    assert critic_entry.headword == "critic"
    assert critic_entry.level == WordLevel.HIGH_SCHOOL
    assert critic_entry.explicit_derivatives == ("criticize", "criticise", "criticism")


@pytest.mark.skipif(
    not SOURCE_PDF_PATH.is_file(),
    reason="원천 PDF 파일(scripts/raw_data/source.pdf)이 배치된 로컬 환경에서만 실행합니다.",
)
def test_extract_vocabulary_from_source_pdf_matches_ministry_counts_and_edge_cases() -> None:
    """실제 교육부 PDF에서 800 / 1,200 / 1,000 합계 3,000단어와 주요 엣지 케이스를 검증한다."""
    words = extract_vocabulary_from_pdf(SOURCE_PDF_PATH)

    assert len(words) == EXPECTED_TOTAL_WORD_COUNT
    assert sum(1 for word in words if word.level == WordLevel.ELEMENTARY) == (
        EXPECTED_ELEMENTARY_COUNT
    )
    assert sum(1 for word in words if word.level == WordLevel.COMMON) == EXPECTED_COMMON_COUNT
    assert sum(1 for word in words if word.level == WordLevel.HIGH_SCHOOL) == (
        EXPECTED_HIGH_SCHOOL_COUNT
    )

    by_headword = {word.headword: word for word in words}

    # 처음과 끝 경계 검증
    assert words[0].headword == "a"
    assert words[0].explicit_derivatives == ("an",)
    assert words[-1].headword == "zoo"
    assert words[-1].level == WordLevel.ELEMENTARY

    # 실제 PDF 확인 엣지 케이스 전수 검증
    assert by_headword["cycle"].explicit_derivatives == ("recycle", "cyclist")
    assert by_headword["mathematics"].variants == ("maths", "math")
    assert by_headword["advertize"].variants == ("advertise",)
    assert by_headword["administer"].explicit_derivatives == ("administration",)
    assert by_headword["behave"].explicit_derivatives == ("behavior", "behaviour")
    assert by_headword["moon"].explicit_derivatives == ("half-moon",)
    assert by_headword["twenty-first"].level == WordLevel.ELEMENTARY
    assert by_headword["livingroom"].level == WordLevel.COMMON