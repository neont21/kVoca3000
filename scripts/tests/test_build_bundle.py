"""build_examples.py 및 build_bundle.py의 어휘 통제 필터링 및 번들 무결성 테스트."""

import json
from datetime import UTC, datetime
from pathlib import Path

import pytest

from k_voca_pipeline.build_bundle import (
    MANIFEST_FILENAME,
    SENTENCES_BUNDLE_FILENAME,
    WORDS_BUNDLE_FILENAME,
    build_static_bundle,
    compute_combined_sha256,
)
from k_voca_pipeline.build_examples import (
    bind_examples_to_vocabulary,
    match_tatoeba_controlled_examples,
)
from k_voca_pipeline.extract_vocab import extract_vocabulary_from_pdf
from k_voca_pipeline.schemas import (
    BundleManifest,
    ChunkRole,
    ChunkToken,
    GrammarCategory,
    GrammarSentence,
    SchoolLevel,
    WordEntry,
    WordLevel,
)
from k_voca_pipeline.validate_coverage import VocabularyCoverageValidator

SOURCE_PDF_PATH = Path(__file__).resolve().parent.parent / "raw_data" / "source.pdf"


def test_tatoeba_matcher_filters_out_uncontrolled_sentences(tmp_path: Path) -> None:
    """Tatoeba TSV에서 어휘 통제율 100% 문장만 채택하고 위반 문장은 탈락시킴을 검증한다."""
    words = (
        WordEntry(id="w_0001", headword="the", level=WordLevel.ELEMENTARY),
        WordEntry(id="w_0002", headword="boy", level=WordLevel.ELEMENTARY),
        WordEntry(id="w_0003", headword="like", level=WordLevel.ELEMENTARY),
        WordEntry(id="w_0004", headword="music", level=WordLevel.ELEMENTARY),
    )
    validator = VocabularyCoverageValidator(words)

    tsv_file = tmp_path / "tatoeba.tsv"
    tsv_file.write_text(
        "\n".join(
            [
                "1\tThe boy likes serendipity.\t101\t그 소년은 우연을 좋아한다.",
                "2\tThe boy likes music.\t102\t그 소년은 음악을 좋아한다.",
            ]
        ),
        encoding="utf-8",
    )

    matched_sentences, word_map, rejected = match_tatoeba_controlled_examples(
        tsv_file,
        words,
        validator,
    )

    assert len(matched_sentences) == 1
    assert rejected == 1
    assert matched_sentences[0].english_text == "The boy likes music."
    assert word_map["w_0004"] == matched_sentences[0].id

    updated_words, all_sentences, report = bind_examples_to_vocabulary(
        words,
        curated_sentences=(),
        tatoeba_sentences=matched_sentences,
        tatoeba_word_map=word_map,
        rejected_sentence_count=rejected,
    )
    assert report.words_with_example == 4
    assert report.word_example_coverage_rate == 1.0
    assert len(all_sentences) == 1
    assert all(word.example_sentence_id is not None for word in updated_words)


@pytest.mark.skipif(
    not SOURCE_PDF_PATH.is_file(),
    reason="원천 PDF 파일(scripts/raw_data/source.pdf)이 배치된 로컬 환경에서만 실행합니다.",
)
def test_build_static_bundle_writes_verified_assets_and_sha256(tmp_path: Path) -> None:
    """실제 3,000단어와 어휘 통제 문장으로 번들 3종 및 SHA-256 해시 일치를 검증한다."""
    words = extract_vocabulary_from_pdf(SOURCE_PDF_PATH)
    validator = VocabularyCoverageValidator(words)
    english_text = "The girl who is playing the piano is called Ann."
    coverage = validator.evaluate_sentence(english_text)

    sample_sentence = GrammarSentence(
        id="s_0001",
        english_text=english_text,
        korean_translation="피아노를 치고 있는 그 소녀는 앤이라고 불린다.",
        grammar_category=GrammarCategory.RELATIVES_AND_CONJUNCTIONS,
        curriculum_form_id=30,
        curriculum_form_name="Relative Clauses",
        recommended_school_level=SchoolLevel.MIDDLE,
        linked_word_ids=coverage.linked_word_ids,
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

    fixed_time = datetime(2026, 12, 1, 0, 0, 0, tzinfo=UTC)
    manifest = build_static_bundle(
        words=words,
        sentences=(sample_sentence,),
        output_dir=tmp_path,
        bundle_version=1,
        published_at=fixed_time,
    )

    words_text = (tmp_path / WORDS_BUNDLE_FILENAME).read_text(encoding="utf-8")
    sentences_text = (tmp_path / SENTENCES_BUNDLE_FILENAME).read_text(encoding="utf-8")
    manifest_raw = json.loads((tmp_path / MANIFEST_FILENAME).read_text(encoding="utf-8"))

    reloaded_manifest = BundleManifest.model_validate(manifest_raw)
    assert reloaded_manifest == manifest
    assert reloaded_manifest.word_count == 3000
    assert reloaded_manifest.sha256 == compute_combined_sha256(words_text, sentences_text)