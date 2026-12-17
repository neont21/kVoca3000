"""구문 번들 확충 빌더(`expand_bundle.py`)의 청크 정렬 및 무결성 검증 테스트."""

from __future__ import annotations

from pathlib import Path

import pytest

from k_voca_pipeline.expand_bundle import (
    CuratedChunkSpec,
    load_curated_specs,
    resolve_chunk_tokens,
)
from k_voca_pipeline.schemas import ChunkRole


def test_resolve_chunk_tokens_maps_exact_indices_and_parenthesized() -> None:
    english_text = "Although the budget was limited, the volunteers built a safe shelter."
    specs = (
        CuratedChunkSpec(
            text="Although the budget was limited",
            role=ChunkRole.MODIFIER,
            label="수식(부사절)",
        ),
        CuratedChunkSpec(text="the volunteers", role=ChunkRole.SUBJECT, label="S"),
        CuratedChunkSpec(text="built", role=ChunkRole.VERB, label="V"),
        CuratedChunkSpec(text="a safe shelter", role=ChunkRole.OBJECT, label="O"),
    )

    tokens, scramble_tokens = resolve_chunk_tokens(english_text, specs)

    assert len(tokens) == 4
    assert tokens[0].parenthesized is True
    assert tokens[1].parenthesized is False
    assert english_text[tokens[0].start_index : tokens[0].end_index] == specs[0].text
    assert english_text[tokens[3].start_index : tokens[3].end_index] == specs[3].text
    assert scramble_tokens == tuple(spec.text for spec in specs)


def test_resolve_chunk_tokens_rejects_missing_word_between_chunks() -> None:
    english_text = "The team won three straight games."
    specs = (
        CuratedChunkSpec(text="The team", role=ChunkRole.SUBJECT, label="S"),
        CuratedChunkSpec(text="three straight games", role=ChunkRole.OBJECT, label="O"),
    )

    with pytest.raises(ValueError, match="누락된 단어"):
        resolve_chunk_tokens(english_text, specs)


def test_curated_grammar_v5_specs_are_valid_and_complete() -> None:
    curated_path = Path(__file__).resolve().parents[1] / "data" / "curated_grammar_v5.json"
    specs = load_curated_specs(curated_path)

    assert len(specs) == 140
    for spec in specs:
        tokens, scramble_tokens = resolve_chunk_tokens(spec.english_text, spec.chunks)
        assert len(tokens) >= 2
        assert len(scramble_tokens) == len(tokens)
