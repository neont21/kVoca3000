"""2022 개정 영어과 교육과정 [별표 3] 기본 어휘 3,000단어 좌표 기반 PDF 파서.

교육부 고시 제2022-33호 [별책 14] 영어과 교육과정 별표 영역 PDF의
23~55쪽(문서 쪽수 276~308쪽) 3단 레이아웃을 Bounding Box 좌표 기반으로 파싱하여
정확히 3,000개의 불변 `WordEntry` 튜플을 추출하고 수량 무결성을 검증합니다.
"""

from __future__ import annotations

import json
import re
from pathlib import Path
from typing import Final

import pdfplumber
from pdfplumber.page import Page

from k_voca_pipeline.schemas import WordEntry, WordLevel

# PDF 0-based 페이지 범위: 23쪽(index 22) ~ 55쪽(index 54)
VOCAB_START_PAGE_INDEX: Final[int] = 22
VOCAB_END_PAGE_INDEX_EXCLUSIVE: Final[int] = 55

# 본문 어휘 영역 y-좌표 경계 (상단 헤더 y≈76.7, 하단 쪽번호 y≈728.7 제외)
BODY_MIN_Y: Final[float] = 100.0
BODY_MAX_Y: Final[float] = 715.0

# 3단 컬럼 분리를 위한 x-좌표 경계 (실측 3단 시작: 95.6 / 237.4 / 379.0)
COLUMN_1_MIN_X: Final[float] = 230.0
COLUMN_2_MIN_X: Final[float] = 370.0

# 동일 행으로 병합할 y-좌표 허용 오차 (pt)
SAME_LINE_Y_TOLERANCE: Final[float] = 3.0

# 교육부 고시 수량 불변량
EXPECTED_ELEMENTARY_COUNT: Final[int] = 800
EXPECTED_COMMON_COUNT: Final[int] = 1200
EXPECTED_HIGH_SCHOOL_COUNT: Final[int] = 1000
EXPECTED_TOTAL_WORD_COUNT: Final[int] = 3000

_SINGLE_UPPERCASE_BADGE_PATTERN: Final[re.Pattern[str]] = re.compile(r"^[A-Z]$")
_MISSING_SPACE_BEFORE_PAREN_PATTERN: Final[re.Pattern[str]] = re.compile(r"([A-Za-z*])\(")
_ENTRY_STRUCTURE_PATTERN: Final[re.Pattern[str]] = re.compile(
    r"^([^(]+?)(?:\s*\(([^)]+)\))?$"
)
_VALID_WORD_TOKEN_PATTERN: Final[re.Pattern[str]] = re.compile(r"^[A-Za-z-]+$")
_DERIVATIVE_SPLIT_PATTERN: Final[re.Pattern[str]] = re.compile(r"[,/]")


def normalize_unicode_dashes(raw_text: str) -> str:
    """PDF 추출 텍스트 내 soft hyphen 및 비표준 유니코드 하이픈을 ASCII 하이픈으로 정규화합니다."""
    return (
        raw_text.replace("\u00ad", "-")
        .replace("\u2010", "-")
        .replace("\u2011", "-")
        .strip()
    )


def merge_wrapped_lines(raw_lines: list[str]) -> list[str]:
    """3단 레이아웃 폭 제한으로 줄바꿈된 항목들을 단일 어휘 항목으로 병합합니다.

    처리 대상:
    1. 직전 항목에 열린 괄호 `(`가 닫히지 않은 경우 (예: `behave (behavior /` + `behaviour)`)
    2. 현재 줄이 `(`로 시작하는 경우 (예: `administer` + `(administration)`)
    3. 직전 항목이 `/`로 끝나는 경우 (예: `mathematics* / maths* /` + `math*`)
    """
    merged_entries: list[str] = []

    for raw_line in raw_lines:
        normalized_line = normalize_unicode_dashes(raw_line)
        if not normalized_line:
            continue

        if merged_entries:
            previous_entry = merged_entries[-1]
            has_unclosed_parenthesis = previous_entry.count("(") > previous_entry.count(")")
            starts_with_parenthesis = normalized_line.startswith("(")
            ends_with_slash = previous_entry.endswith("/")

            if has_unclosed_parenthesis or starts_with_parenthesis or ends_with_slash:
                merged_entries[-1] = f"{previous_entry} {normalized_line}"
                continue

        merged_entries.append(normalized_line)

    return merged_entries


def parse_single_vocab_entry(raw_entry: str, sequence_number: int) -> WordEntry:
    """정규화된 단일 어휘 문자열을 불변 `WordEntry` 모델로 변환합니다.

    Args:
        raw_entry: 줄바꿈 병합이 완료된 원문 어휘 문자열 (예: `cycle**(recycle, cyclist)`).
        sequence_number: 1부터 3000까지 부여되는 순번 (`w_0001` ~ `w_3000`).

    Raises:
        ValueError: 어휘 형식이나 허용 문자 규칙(`[A-Za-z-]+`)을 위반한 경우.
    """
    spaced_entry = _MISSING_SPACE_BEFORE_PAREN_PATTERN.sub(r"\1 (", raw_entry).strip()
    structure_match = _ENTRY_STRUCTURE_PATTERN.fullmatch(spaced_entry)
    if structure_match is None:
        raise ValueError(f"어휘 항목 구문 분석에 실패했습니다: {raw_entry!r}")

    headword_section = structure_match.group(1).strip()
    derivatives_section = structure_match.group(2)

    level = _determine_word_level(headword_section)
    raw_forms = [form.strip().rstrip("*") for form in headword_section.split("/")]
    cleaned_forms = [form for form in raw_forms if form]
    if not cleaned_forms:
        raise ValueError(f"유효한 표제어를 찾을 수 없습니다: {raw_entry!r}")

    for form in cleaned_forms:
        if _VALID_WORD_TOKEN_PATTERN.fullmatch(form) is None:
            raise ValueError(f"허용되지 않은 표제어 문자가 포함되어 있습니다: {form!r}")

    headword = cleaned_forms[0]
    variants = tuple(cleaned_forms[1:])

    explicit_derivatives: tuple[str, ...] = ()
    if derivatives_section is not None:
        derivative_tokens = [
            token.strip()
            for token in _DERIVATIVE_SPLIT_PATTERN.split(derivatives_section)
            if token.strip()
        ]
        for derivative in derivative_tokens:
            if _VALID_WORD_TOKEN_PATTERN.fullmatch(derivative) is None:
                raise ValueError(f"허용되지 않은 파생어 문자가 포함되어 있습니다: {derivative!r}")
        explicit_derivatives = tuple(derivative_tokens)

    return WordEntry(
        id=f"w_{sequence_number:04d}",
        headword=headword,
        level=level,
        variants=variants,
        explicit_derivatives=explicit_derivatives,
    )


def _determine_word_level(headword_section: str) -> WordLevel:
    """별표 표기(`*`, `**`, 무표기)에 따라 교육부 권장 수준을 판별합니다."""
    if "**" in headword_section:
        return WordLevel.COMMON
    if "*" in headword_section:
        return WordLevel.ELEMENTARY
    return WordLevel.HIGH_SCHOOL


def _extract_ordered_lines_from_page(page: Page) -> list[str]:
    """단일 PDF 페이지의 3단 레이아웃을 컬럼 우선, y-좌표 오름차순으로 추출합니다."""
    columns: dict[int, list[tuple[float, float, str]]] = {0: [], 1: [], 2: []}
    extracted_words = page.extract_words(
        keep_blank_chars=False,
        use_text_flow=False,
    )

    for word_box in extracted_words:
        token_text = str(word_box.get("text", "")).strip()
        if not token_text:
            continue

        x0 = float(word_box["x0"])
        top = float(word_box["top"])

        if top < BODY_MIN_Y or top > BODY_MAX_Y:
            continue

        column_index = _resolve_column_index(x0)
        columns[column_index].append((top, x0, token_text))

    ordered_lines: list[str] = []
    for column_index in (0, 1, 2):
        # y-좌표(top) 우선, 동일 행 내부는 x0 오름차순 정렬
        column_tokens = sorted(columns[column_index], key=lambda item: (item[0], item[1]))
        grouped_rows: list[tuple[float, list[tuple[float, str]]]] = []

        for top, x0, token_text in column_tokens:
            if grouped_rows and abs(grouped_rows[-1][0] - top) < SAME_LINE_Y_TOLERANCE:
                grouped_rows[-1][1].append((x0, token_text))
            else:
                grouped_rows.append((top, [(x0, token_text)]))

        for _, row_tokens in grouped_rows:
            row_tokens.sort(key=lambda item: item[0])
            line_text = " ".join(token for _, token in row_tokens).strip()
            if not line_text or line_text == "기본 어휘 목록":
                continue
            if _SINGLE_UPPERCASE_BADGE_PATTERN.fullmatch(line_text) is not None:
                continue
            ordered_lines.append(line_text)

    return ordered_lines


def _resolve_column_index(x0: float) -> int:
    """텍스트 라인의 좌측 x-좌표로부터 3단 컬럼 인덱스(0, 1, 2)를 판별합니다."""
    if x0 < COLUMN_1_MIN_X:
        return 0
    if x0 < COLUMN_2_MIN_X:
        return 1
    return 2


def verify_vocabulary_invariants(words: tuple[WordEntry, ...]) -> None:
    """추출된 어휘가 교육부 고시 수량(800 / 1,200 / 1,000)과 유일성을 충족하는지 검증합니다."""
    elementary_count = sum(1 for word in words if word.level == WordLevel.ELEMENTARY)
    common_count = sum(1 for word in words if word.level == WordLevel.COMMON)
    high_school_count = sum(1 for word in words if word.level == WordLevel.HIGH_SCHOOL)

    if len(words) != EXPECTED_TOTAL_WORD_COUNT:
        raise ValueError(
            f"전체 어휘 수량 불일치: expected={EXPECTED_TOTAL_WORD_COUNT}, actual={len(words)}"
        )
    if elementary_count != EXPECTED_ELEMENTARY_COUNT:
        raise ValueError(
            f"초등 권장 어휘 수량 불일치: "
            f"expected={EXPECTED_ELEMENTARY_COUNT}, actual={elementary_count}"
        )
    if common_count != EXPECTED_COMMON_COUNT:
        raise ValueError(
            f"중·고 공통 어휘 수량 불일치: "
            f"expected={EXPECTED_COMMON_COUNT}, actual={common_count}"
        )
    if high_school_count != EXPECTED_HIGH_SCHOOL_COUNT:
        raise ValueError(
            f"고교 선택 어휘 수량 불일치: "
            f"expected={EXPECTED_HIGH_SCHOOL_COUNT}, actual={high_school_count}"
        )

    unique_headwords = {word.headword for word in words}
    if len(unique_headwords) != EXPECTED_TOTAL_WORD_COUNT:
        raise ValueError(
            f"중복된 표제어가 발견되었습니다: unique={len(unique_headwords)}"
        )


def extract_vocabulary_from_pdf(pdf_path: Path) -> tuple[WordEntry, ...]:
    """교육부 공식 PDF 파일에서 [별표 3] 기본 어휘 3,000단어를 추출하고 검증합니다."""
    if not pdf_path.is_file():
        raise FileNotFoundError(f"원천 PDF 파일을 찾을 수 없습니다: {pdf_path}")

    raw_lines: list[str] = []
    with pdfplumber.open(pdf_path) as document:
        for page_index in range(VOCAB_START_PAGE_INDEX, VOCAB_END_PAGE_INDEX_EXCLUSIVE):
            raw_lines.extend(_extract_ordered_lines_from_page(document.pages[page_index]))

    merged_entries = merge_wrapped_lines(raw_lines)
    words = tuple(
        parse_single_vocab_entry(raw_entry=entry, sequence_number=index)
        for index, entry in enumerate(merged_entries, start=1)
    )
    verify_vocabulary_invariants(words)
    return words


def save_extracted_vocabulary(words: tuple[WordEntry, ...], output_path: Path) -> None:
    """추출된 3,000단어를 Dart 호환 camelCase JSON 파일로 저장합니다."""
    output_path.parent.mkdir(parents=True, exist_ok=True)
    serialized_words = [word.model_dump(mode="json", by_alias=True) for word in words]
    output_path.write_text(
        json.dumps(serialized_words, ensure_ascii=False, indent=2),
        encoding="utf-8",
    )


if __name__ == "__main__":
    default_pdf_path = Path("raw_data/source.pdf")
    default_output_path = Path("raw_data/extracted_words_3000.json")
    extracted_words = extract_vocabulary_from_pdf(default_pdf_path)
    save_extracted_vocabulary(extracted_words, default_output_path)
    print(f"추출 완료: {len(extracted_words)}단어 -> {default_output_path}")