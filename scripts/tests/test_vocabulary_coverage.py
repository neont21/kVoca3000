"""vocabulary_rules.py 및 validate_coverage.py의 어휘 통제 100% 검증 테스트."""

from pathlib import Path

import pytest

from k_voca_pipeline.extract_vocab import extract_vocabulary_from_pdf
from k_voca_pipeline.schemas import WordEntry, WordLevel
from k_voca_pipeline.validate_coverage import VocabularyCoverageValidator

SOURCE_PDF_PATH = Path(__file__).resolve().parent.parent / "raw_data" / "source.pdf"


def _build_sample_validator() -> VocabularyCoverageValidator:
    """테스트용 소규모 기본 어휘 세트로 검증기를 생성합니다."""
    sample_words = (
        WordEntry(id="w_0001", headword="a", level=WordLevel.ELEMENTARY),
        WordEntry(id="w_0002", headword="be", level=WordLevel.ELEMENTARY),
        WordEntry(id="w_0003", headword="happy", level=WordLevel.ELEMENTARY),
        WordEntry(id="w_0004", headword="write", level=WordLevel.ELEMENTARY),
        WordEntry(id="w_0005", headword="build", level=WordLevel.ELEMENTARY),
        WordEntry(id="w_0006", headword="friend", level=WordLevel.ELEMENTARY),
        WordEntry(id="w_0007", headword="price", level=WordLevel.COMMON),
        WordEntry(id="w_0008", headword="the", level=WordLevel.ELEMENTARY),
        WordEntry(id="w_0009", headword="they", level=WordLevel.ELEMENTARY),
        WordEntry(id="w_0010", headword="do", level=WordLevel.ELEMENTARY),
        WordEntry(id="w_0011", headword="not", level=WordLevel.ELEMENTARY),
        WordEntry(id="w_0012", headword="like", level=WordLevel.ELEMENTARY),
        WordEntry(id="w_0013", headword="it", level=WordLevel.ELEMENTARY),
        WordEntry(id="w_0014", headword="and", level=WordLevel.ELEMENTARY),
        WordEntry(id="w_0015", headword="on", level=WordLevel.ELEMENTARY),
    )
    return VocabularyCoverageValidator(sample_words)


def test_validator_accepts_inflections_and_36_official_affixes() -> None:
    """굴절 변이형, 축약형, 36개 공식 파생 접사(un-, re-, -ly, -ship, -er)를 허용함을 검증한다."""
    validator = _build_sample_validator()
    report = validator.evaluate_sentence(
        "They're unhappy writers, and they don't rebuild the friendship happily."
    )

    assert report.is_fully_covered is True
    assert report.coverage_rate == 1.0
    assert report.unknown_tokens == ()
    assert "w_0003" in report.linked_word_ids  # happy <- unhappy / happily
    assert "w_0004" in report.linked_word_ids  # write <- writers
    assert "w_0005" in report.linked_word_ids  # build <- rebuild
    assert "w_0006" in report.linked_word_ids  # friend <- friendship


def test_validator_rejects_bound_root_derivatives_like_precious() -> None:
    """[별표 3] 4항 단서: 의존 어근 결합어(precious)는 목록에 없으면 불허함을 검증한다."""
    validator = _build_sample_validator()
    report = validator.evaluate_sentence("It is precious.")

    assert report.is_fully_covered is False
    assert report.unknown_tokens == ("precious",)


def test_validator_allows_ministry_exempt_categories() -> None:
    """[별표 3] 5항 예외 규칙(호칭, 고유명사, 단위, 약어, 화학식, 기수/서수, 감탄사)을 검증한다."""
    validator = _build_sample_validator()
    report = validator.evaluate_sentence(
        "Wow, Mr. Kim likes Wi-Fi, CO2, 15 percent, and the fifth Seoul trip on Monday."
    )

    # 'trip'은 샘플 13단어에 없으므로 정확히 'trip'만 미매칭되어야 함
    assert report.unknown_tokens == ("trip",)


@pytest.mark.skipif(
    not SOURCE_PDF_PATH.is_file(),
    reason="원천 PDF 파일(scripts/raw_data/source.pdf)이 배치된 로컬 환경에서만 실행합니다.",
)
def test_validator_with_full_3000_curriculum_words() -> None:
    """실제 추출된 3,000단어로 수능형 복문의 어휘 통제율 100% 및 단어 역색인을 검증한다."""
    words = extract_vocabulary_from_pdf(SOURCE_PDF_PATH)
    validator = VocabularyCoverageValidator(words)

    report = validator.evaluate_sentence(
        "The girl who is playing the piano in Seoul is called Ann."
    )
    assert report.is_fully_covered is True
    assert report.coverage_rate == 1.0
    assert len(report.linked_word_ids) >= 8