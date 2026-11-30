"""Track 2 끊어 읽기(Chunking) 문자 인덱스 계산 및 어순 배열 토큰 생성 모듈.

문장 성분 구간(`ChunkSegmentSpec`) 시퀀스를 입력받아 원문 문자열 내 정확한
`(start_index, end_index)` 문자 오프셋을 순차 탐색으로 계산하여
중첩·경계 오류가 없는 `tuple[ChunkToken, ...]`을 생성합니다.
"""

from __future__ import annotations

from dataclasses import dataclass

from k_voca_pipeline.schemas import ChunkRole, ChunkToken


@dataclass(frozen=True)
class ChunkSegmentSpec:
    """끊어 읽기 구간 정의 명세 (텍스트 조각 + 문장 성분 역할)."""

    text: str
    role: ChunkRole
    label: str
    parenthesized: bool = False


def build_chunk_tokens_from_segments(
    english_text: str,
    segments: tuple[ChunkSegmentSpec, ...],
) -> tuple[ChunkToken, ...]:
    """원문 문자열에서 각 성분 조각의 정확한 문자 인덱스를 순차 계산해 ChunkToken을 생성합니다.

    순차 커서(`search_cursor`)를 이동하며 매칭하므로, 동일한 단어가 문장에 여러 번
    등장하더라도 정확한 위치의 인덱스를 보장합니다.

    Raises:
        ValueError: 조각 문자열이 비어 있거나 원문 내 커서 이후 위치에서 찾을 수 없는 경우.
    """
    tokens: list[ChunkToken] = []
    search_cursor = 0

    for segment in segments:
        if not segment.text:
            raise ValueError("빈 문자열은 ChunkSegmentSpec으로 사용할 수 없습니다.")

        found_index = english_text.find(segment.text, search_cursor)
        if found_index == -1:
            raise ValueError(
                f"원문에서 Chunk 조각을 찾을 수 없습니다: "
                f"segment={segment.text!r}, cursor={search_cursor}, text={english_text!r}"
            )

        end_index = found_index + len(segment.text)
        tokens.append(
            ChunkToken(
                start_index=found_index,
                end_index=end_index,
                role=segment.role,
                label=segment.label,
                parenthesized=segment.parenthesized,
            )
        )
        search_cursor = end_index

    return tuple(tokens)


def build_scramble_tokens_from_chunks(
    english_text: str,
    chunks: tuple[ChunkToken, ...],
) -> tuple[str, ...]:
    """검증된 ChunkToken 목록으로부터 Track 2 어순 배열 퀴즈용 토큰 튜플을 추출합니다.

    마지막 Chunk 뒤에 문장 종결 부호(`.?!`)가 붙어 있다면 마지막 토큰에 자연스럽게 포함합니다.
    """
    if not chunks:
        return tuple(word for word in english_text.split() if word)

    extracted = [
        english_text[chunk.start_index : chunk.end_index]
        for chunk in chunks
    ]
    trailing = english_text[chunks[-1].end_index :].strip()
    if trailing and trailing in {".", "?", "!"}:
        extracted[-1] = f"{extracted[-1]}{trailing}"

    return tuple(extracted)