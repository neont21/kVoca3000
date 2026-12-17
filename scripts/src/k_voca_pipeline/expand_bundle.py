"""기존 정적 번들에 검수 완료된 고교 핵심 구문 예문을 병합해 상위 버전 번들을 생성합니다.

실행 예시 (프로젝트 루트 기준):
    cd scripts && uv run python -m k_voca_pipeline.expand_bundle
"""

from __future__ import annotations

import json
import re
from pathlib import Path
from typing import Final

from pydantic import BaseModel, ConfigDict, Field

from k_voca_pipeline.build_bundle import (
    SENTENCES_BUNDLE_FILENAME,
    WORDS_BUNDLE_FILENAME,
    build_static_bundle,
)
from k_voca_pipeline.schemas import (
    ChunkRole,
    ChunkToken,
    GrammarCategory,
    GrammarSentence,
    SchoolLevel,
    WordEntry,
)
from k_voca_pipeline.validate_coverage import VocabularyCoverageValidator

_WORD_CHAR_PATTERN: Final[re.Pattern[str]] = re.compile(r"[A-Za-z0-9]")

DEFAULT_BUNDLE_VERSION: Final[int] = 5
DEFAULT_UPDATE_NOTICE: Final[str] = (
    "2028 수능 대비 고교 핵심 구문 140문장이 새롭게 추가되었습니다."
)


class CuratedChunkSpec(BaseModel):
    """검수용 구문 JSON에서 문자 구간 대신 원문 부분 문자열로 청크를 정의하는 스펙."""

    model_config = ConfigDict(frozen=True, extra="forbid")

    text: str = Field(min_length=1)
    role: ChunkRole
    label: str = Field(min_length=1)
    parenthesized: bool | None = None


class CuratedSentenceSpec(BaseModel):
    """검수용 고교 핵심 구문 입력 스펙."""

    model_config = ConfigDict(frozen=True, extra="forbid")

    english_text: str = Field(min_length=1)
    korean_translation: str = Field(min_length=1)
    grammar_category: GrammarCategory
    curriculum_form_id: int = Field(ge=1, le=40)
    curriculum_form_name: str = Field(min_length=1)
    recommended_school_level: SchoolLevel
    chunks: tuple[CuratedChunkSpec, ...] = Field(min_length=1)


def resolve_chunk_tokens(
    english_text: str,
    chunk_specs: tuple[CuratedChunkSpec, ...],
) -> tuple[tuple[ChunkToken, ...], tuple[str, ...]]:
    """원문 내 부분 문자열 스펙을 비중첩·오름차순 [ChunkToken]과 `scramble_tokens`로 변환합니다.

    청크 구간 밖의 문자에 영숫자(단어)가 누락되어 있으면 [ValueError]를 발생시켜
    끊어 읽기 퀴즈에서 채점 불가능한 단어가 생기지 않도록 원천 차단합니다.
    """
    tokens: list[ChunkToken] = []
    scramble_tokens: list[str] = []
    cursor = 0

    for spec in chunk_specs:
        found_index = english_text.find(spec.text, cursor)
        if found_index == -1:
            raise ValueError(
                f"청크 원문('{spec.text}')을 커서({cursor}) 이후에서 찾을 수 없습니다: "
                f"{english_text!r}"
            )
        gap_text = english_text[cursor:found_index]
        if _WORD_CHAR_PATTERN.search(gap_text):
            raise ValueError(
                f"청크 사이 누락된 단어가 있습니다('{gap_text.strip()}'): {english_text!r}"
            )

        end_index = found_index + len(spec.text)
        parenthesized = (
            spec.parenthesized
            if spec.parenthesized is not None
            else spec.role == ChunkRole.MODIFIER
        )
        tokens.append(
            ChunkToken(
                start_index=found_index,
                end_index=end_index,
                role=spec.role,
                label=spec.label,
                parenthesized=parenthesized,
            )
        )
        scramble_tokens.append(spec.text)
        cursor = end_index

    trailing_text = english_text[cursor:]
    if _WORD_CHAR_PATTERN.search(trailing_text):
        raise ValueError(
            f"문장 끝에 청크로 지정되지 않은 단어가 남아 있습니다('{trailing_text.strip()}'): "
            f"{english_text!r}"
        )

    return tuple(tokens), tuple(scramble_tokens)


def load_curated_specs(curated_path: Path) -> tuple[CuratedSentenceSpec, ...]:
    """검수용 구문 JSON 파일을 로드하고 Pydantic 스키마로 검증합니다."""
    raw_items = json.loads(curated_path.read_text(encoding="utf-8"))
    if not isinstance(raw_items, list):
        raise ValueError(f"검수용 구문 파일은 JSON 배열이어야 합니다: {curated_path}")
    return tuple(CuratedSentenceSpec.model_validate(item) for item in raw_items)


def expand_static_bundle(
    *,
    assets_dir: Path,
    curated_path: Path,
    bundle_version: int = DEFAULT_BUNDLE_VERSION,
    update_notice: str = DEFAULT_UPDATE_NOTICE,
) -> tuple[int, int]:
    """기존 번들에 검수 구문을 추가·검증하고 [assets_dir]에 새 번들을 출력합니다.

    Returns:
        `(추가된 문장 수, 전체 문장 수)` 튜플.
    """
    words_raw = json.loads(
        (assets_dir / WORDS_BUNDLE_FILENAME).read_text(encoding="utf-8")
    )
    existing_sentences_raw = json.loads(
        (assets_dir / SENTENCES_BUNDLE_FILENAME).read_text(encoding="utf-8")
    )

    words = tuple(WordEntry.model_validate(item) for item in words_raw)
    existing_sentences = [
        GrammarSentence.model_validate(item) for item in existing_sentences_raw
    ]

    validator = VocabularyCoverageValidator(words)
    existing_texts = {
        sentence.english_text.strip().lower() for sentence in existing_sentences
    }
    max_numeric_id = max(
        int(sentence.id.split("_", maxsplit=1)[1]) for sentence in existing_sentences
    )

    curated_specs = load_curated_specs(curated_path)
    unknown_violations: list[str] = []
    added_sentences: list[GrammarSentence] = []
    next_id_number = max_numeric_id + 1

    for spec in curated_specs:
        normalized_text = spec.english_text.strip().lower()
        if normalized_text in existing_texts:
            raise ValueError(f"중복된 예문이 포함되어 있습니다: {spec.english_text!r}")
        existing_texts.add(normalized_text)

        report = validator.evaluate_sentence(spec.english_text)
        if not report.is_fully_covered:
            unknown_violations.append(
                f"{spec.english_text!r} -> 미등록 어휘: {list(report.unknown_tokens)}"
            )
            continue

        chunk_tokens, scramble_tokens = resolve_chunk_tokens(
            spec.english_text,
            spec.chunks,
        )
        added_sentences.append(
            GrammarSentence(
                id=f"s_{next_id_number:05d}",
                english_text=spec.english_text,
                korean_translation=spec.korean_translation,
                grammar_category=spec.grammar_category,
                curriculum_form_id=spec.curriculum_form_id,
                curriculum_form_name=spec.curriculum_form_name,
                recommended_school_level=spec.recommended_school_level,
                linked_word_ids=report.linked_word_ids,
                chunks=chunk_tokens,
                scramble_tokens=scramble_tokens,
            )
        )
        next_id_number += 1

    if unknown_violations:
        formatted = "\n".join(f"  - {item}" for item in unknown_violations)
        violation_count = len(unknown_violations)
        raise ValueError(
            f"[별표 3] 3,000단어 어휘 통제 위반 문장이 {violation_count}건 발견되었습니다:\n"
            f"{formatted}"
        )

    merged_sentences = tuple([*existing_sentences, *added_sentences])
    manifest = build_static_bundle(
        words=words,
        sentences=merged_sentences,
        output_dir=assets_dir,
        bundle_version=bundle_version,
        update_notice=update_notice,
    )
    return len(added_sentences), manifest.sentence_count


def main() -> None:
    """기본 경로(`assets/data/`, `scripts/data/curated_grammar_v5.json`)로 번들을 확충합니다."""
    scripts_dir = Path(__file__).resolve().parents[2]
    repo_root = scripts_dir.parent
    added_count, total_count = expand_static_bundle(
        assets_dir=repo_root / "assets" / "data",
        curated_path=scripts_dir / "data" / "curated_grammar_v5.json",
    )
    print(
        f"번들 v{DEFAULT_BUNDLE_VERSION} 생성 완료: "
        f"+{added_count}문장 추가 (전체 {total_count}문장)"
    )


if __name__ == "__main__":
    main()
