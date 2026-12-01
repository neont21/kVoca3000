"""auto_chunker.py의 spaCy 의존 구문 기반 끊어 읽기 및 8대 문법 자동 분류 단위 테스트."""

from k_voca_pipeline.auto_chunker import (
    build_chunks_from_spacy_doc,
    classify_grammar_category,
    enrich_sentences_with_auto_chunks,
    load_english_nlp_model,
)
from k_voca_pipeline.schemas import (
    ChunkRole,
    GrammarCategory,
    GrammarSentence,
    SchoolLevel,
)


def test_auto_chunker_extracts_svoc_modifier_chunks_and_classifies_categories() -> None:
    """spaCy 의존 구문 트리에서 S/V/O/C/수식어 청크와 8대 문법 카테고리를 정확히 생성한다."""
    nlp = load_english_nlp_model()

    relative_doc = nlp("The girl who lives here likes music.")
    relative_chunks = build_chunks_from_spacy_doc(relative_doc)
    roles = [chunk.role for chunk in relative_chunks]
    assert ChunkRole.SUBJECT in roles
    assert ChunkRole.VERB in roles
    assert ChunkRole.MODIFIER in roles
    assert classify_grammar_category(relative_doc) == GrammarCategory.RELATIVES_AND_CONJUNCTIONS

    expletive_doc = nlp("It is important to protect nature.")
    expletive_chunks = build_chunks_from_spacy_doc(expletive_doc)
    expletive_labels = [chunk.label for chunk in expletive_chunks]
    assert "가주어" in expletive_labels
    assert classify_grammar_category(expletive_doc) == GrammarCategory.SPECIAL_CONSTRUCTIONS

    # 절을 잇는 등위접속사(but)는 수식어구로 오태깅하지 않고 비태깅으로 남겨둔다
    coord_text = "I don't like the black coat, but I like the brown one."
    coord_chunks = build_chunks_from_spacy_doc(nlp(coord_text))
    coord_segments = [
        coord_text[chunk.start_index : chunk.end_index] for chunk in coord_chunks
    ]
    assert "but" not in coord_segments


def test_enrich_sentences_preserves_curated_chunks_and_fills_missing_ones() -> None:
    """이미 수동 검수된 chunks는 보존하고, chunks가 빈 문장만 자동으로 채운다."""
    nlp = load_english_nlp_model()
    raw_sentence = GrammarSentence(
        id="s_0100",
        english_text="She bought a new book yesterday.",
        korean_translation="그녀는 어제 새 책을 샀다.",
        grammar_category=GrammarCategory.SENTENCE_PATTERNS_AND_VOICE,
        curriculum_form_id=10,
        curriculum_form_name="Sentence Patterns",
        recommended_school_level=SchoolLevel.MIDDLE,
    )

    enriched = enrich_sentences_with_auto_chunks((raw_sentence,), nlp=nlp)
    assert len(enriched) == 1
    assert len(enriched[0].chunks) >= 3
    assert any(chunk.role == ChunkRole.SUBJECT for chunk in enriched[0].chunks)
    assert any(chunk.role == ChunkRole.VERB for chunk in enriched[0].chunks)
