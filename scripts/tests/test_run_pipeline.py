"""run_pipeline.py의 8대 문법 대표 Chunking 시드 문장 어휘 통제 100% 검증 테스트."""

from pathlib import Path

import pytest

from k_voca_pipeline.extract_vocab import extract_vocabulary_from_pdf
from k_voca_pipeline.run_pipeline import build_featured_chunked_sentences
from k_voca_pipeline.schemas import GrammarCategory
from k_voca_pipeline.validate_coverage import VocabularyCoverageValidator

SOURCE_PDF_PATH = Path(__file__).resolve().parent.parent / "raw_data" / "source.pdf"


@pytest.mark.skipif(
    not SOURCE_PDF_PATH.is_file(),
    reason="원천 PDF 파일(scripts/raw_data/source.pdf)이 배치된 로컬 환경에서만 실행합니다.",
)
def test_featured_chunked_sentences_cover_all_8_categories_with_100_percent_vocab() -> None:
    """대표 8대 문법 시드 문장이 8대 카테고리 전체와 어휘 통제율 100%를 충족함을 검증한다."""
    words = extract_vocabulary_from_pdf(SOURCE_PDF_PATH)
    validator = VocabularyCoverageValidator(words)

    featured = build_featured_chunked_sentences(validator)
    assert len(featured) == len(GrammarCategory)
    assert {sentence.grammar_category for sentence in featured} == set(GrammarCategory)

    for sentence in featured:
        assert len(sentence.chunks) >= 3
        assert len(sentence.linked_word_ids) >= 3
        assert validator.evaluate_sentence(sentence.english_text).is_fully_covered is True
