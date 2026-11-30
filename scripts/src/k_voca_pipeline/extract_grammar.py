"""2022 개정 영어과 교육과정 [별표 4] 40개 공식 언어 형식 표 파서.

교육부 고시 제2022-33호 [별책 14] 56~65쪽(문서 쪽수 309~318쪽)의 표를
pdfplumber의 명시적 수직선 좌표(explicit_vertical_lines)로 파싱하여
40개 공식 범주와 350개 공식 예문, 권장 학교급을 추출하고
고교 핵심 문법 8대 카테고리(`GrammarCategory`)로 1:1 매핑합니다.
"""

from __future__ import annotations

import json
import re
from dataclasses import dataclass
from pathlib import Path
from typing import Final

import pdfplumber

from k_voca_pipeline.schemas import GrammarCategory, SchoolLevel

# PDF 0-based 페이지 범위: 56쪽(index 55) ~ 65쪽(index 64)
GRAMMAR_START_PAGE_INDEX: Final[int] = 55
GRAMMAR_END_PAGE_INDEX_EXCLUSIVE: Final[int] = 65

# 실측 5개 컬럼(범주 | 예문 | 초 | 중 | 고) 경계 수직선 6개 x-좌표
TABLE_VERTICAL_LINES: Final[list[float]] = [91.5, 162.2, 408.0, 439.9, 471.5, 503.6]

EXPECTED_CURRICULUM_FORM_COUNT: Final[int] = 40
EXPECTED_OFFICIAL_EXAMPLE_COUNT: Final[int] = 350

# [별표 4] 40개 공식 언어 형식 번호(1~40) -> 고교 핵심 문법 8대 카테고리 1:1 매핑
FORM_ID_TO_GRAMMAR_CATEGORY: Final[dict[int, GrammarCategory]] = {
    # 1. 명사·한정사·대명사 (6개)
    1: GrammarCategory.NOUNS_AND_PRONOUNS,
    2: GrammarCategory.NOUNS_AND_PRONOUNS,
    3: GrammarCategory.NOUNS_AND_PRONOUNS,
    4: GrammarCategory.NOUNS_AND_PRONOUNS,
    5: GrammarCategory.NOUNS_AND_PRONOUNS,
    39: GrammarCategory.NOUNS_AND_PRONOUNS,
    # 2. 시제·상·조동사 (4개)
    7: GrammarCategory.TENSES_AND_MODALS,
    8: GrammarCategory.TENSES_AND_MODALS,
    9: GrammarCategory.TENSES_AND_MODALS,
    26: GrammarCategory.TENSES_AND_MODALS,
    # 3. 문장 구조·동사 구문·수동태 (3개)
    10: GrammarCategory.SENTENCE_PATTERNS_AND_VOICE,
    15: GrammarCategory.SENTENCE_PATTERNS_AND_VOICE,
    40: GrammarCategory.SENTENCE_PATTERNS_AND_VOICE,
    # 4. 준동사: 부정사·동명사·분사 (5개)
    16: GrammarCategory.NON_FINITE_VERBS,
    17: GrammarCategory.NON_FINITE_VERBS,
    18: GrammarCategory.NON_FINITE_VERBS,
    31: GrammarCategory.NON_FINITE_VERBS,
    32: GrammarCategory.NON_FINITE_VERBS,
    # 5. 비교·정도 구문 (4개)
    11: GrammarCategory.COMPARISON_AND_DEGREE,
    12: GrammarCategory.COMPARISON_AND_DEGREE,
    13: GrammarCategory.COMPARISON_AND_DEGREE,
    14: GrammarCategory.COMPARISON_AND_DEGREE,
    # 6. 관계사·접속사·절의 연결 (4개)
    27: GrammarCategory.RELATIVES_AND_CONJUNCTIONS,
    28: GrammarCategory.RELATIVES_AND_CONJUNCTIONS,
    29: GrammarCategory.RELATIVES_AND_CONJUNCTIONS,
    30: GrammarCategory.RELATIVES_AND_CONJUNCTIONS,
    # 7. 조건절·가정법·화법 (4개)
    22: GrammarCategory.CONDITIONALS_AND_SPEECH,
    23: GrammarCategory.CONDITIONALS_AND_SPEECH,
    24: GrammarCategory.CONDITIONALS_AND_SPEECH,
    25: GrammarCategory.CONDITIONALS_AND_SPEECH,
    # 8. 특수 구문: 도치·강조·생략·가주어·부정·의문 (10개)
    6: GrammarCategory.SPECIAL_CONSTRUCTIONS,
    19: GrammarCategory.SPECIAL_CONSTRUCTIONS,
    20: GrammarCategory.SPECIAL_CONSTRUCTIONS,
    21: GrammarCategory.SPECIAL_CONSTRUCTIONS,
    33: GrammarCategory.SPECIAL_CONSTRUCTIONS,
    34: GrammarCategory.SPECIAL_CONSTRUCTIONS,
    35: GrammarCategory.SPECIAL_CONSTRUCTIONS,
    36: GrammarCategory.SPECIAL_CONSTRUCTIONS,
    37: GrammarCategory.SPECIAL_CONSTRUCTIONS,
    38: GrammarCategory.SPECIAL_CONSTRUCTIONS,
}

# 원문 PDF 62쪽(25. Unreal Conditionals)에서 ● 표기가 누락된 유일한 행에 대한 명시적 보정
MISSING_LEVEL_OVERRIDES: Final[dict[str, SchoolLevel]] = {
    "I'd rather we had dinner now.": SchoolLevel.HIGH,
}

_FORM_HEADER_PATTERN: Final[re.Pattern[str]] = re.compile(r"^(\d+)\.\s*(.+)$")


@dataclass(frozen=True)
class OfficialGrammarExample:
    """[별표 4] PDF 표에서 추출한 공식 언어 형식 예문 1건."""

    id: str
    curriculum_form_id: int
    curriculum_form_name: str
    grammar_category: GrammarCategory
    english_text: str
    recommended_school_level: SchoolLevel


def normalize_curriculum_sentence_text(raw_text: str) -> str:
    """PDF 추출 예문의 줄바꿈·스마트 따옴표를 표준 ASCII 문장부호로 정규화합니다."""
    collapsed = " ".join(raw_text.split())
    return (
        collapsed.replace("’", "'")
        .replace("‘", "'")
        .replace("“", '"')
        .replace("”", '"')
        .strip()
    )


def map_form_id_to_grammar_category(curriculum_form_id: int) -> GrammarCategory:
    """[별표 4] 공식 범주 번호(1~40)를 고교 핵심 문법 8대 카테고리로 변환합니다."""
    category = FORM_ID_TO_GRAMMAR_CATEGORY.get(curriculum_form_id)
    if category is None:
        raise ValueError(f"유효하지 않은 [별표 4] 범주 번호입니다: {curriculum_form_id}")
    return category


def extract_official_grammar_examples(pdf_path: Path) -> tuple[OfficialGrammarExample, ...]:
    """교육부 공식 PDF 56~65쪽에서 40개 범주, 350개 공식 예문을 추출하고 검증합니다."""
    if not pdf_path.is_file():
        raise FileNotFoundError(f"원천 PDF 파일을 찾을 수 없습니다: {pdf_path}")

    table_settings: dict[str, object] = {
        "vertical_strategy": "explicit",
        "explicit_vertical_lines": TABLE_VERTICAL_LINES,
    }

    current_form_id: int | None = None
    current_form_name = ""
    extracted_examples: list[OfficialGrammarExample] = []

    with pdfplumber.open(pdf_path) as document:
        for page_index in range(GRAMMAR_START_PAGE_INDEX, GRAMMAR_END_PAGE_INDEX_EXCLUSIVE):
            tables = document.pages[page_index].extract_tables(table_settings)
            for table in tables:
                for row in table:
                    if not row or len(row) != 5:
                        continue

                    category_cell = (row[0] or "").strip()
                    example_cell = (row[1] or "").strip()
                    elementary_cell = (row[2] or "").strip()
                    middle_cell = (row[3] or "").strip()
                    high_cell = (row[4] or "").strip()

                    # 표 제목 및 헤더 행 제외
                    if (
                        category_cell.startswith("[별표")
                        or category_cell == "범주"
                        or elementary_cell == "초"
                        or not example_cell
                    ):
                        continue

                    if category_cell:
                        flattened_category = " ".join(category_cell.split())
                        header_match = _FORM_HEADER_PATTERN.match(flattened_category)
                        if header_match is not None:
                            current_form_id = int(header_match.group(1))
                            current_form_name = header_match.group(2).strip()

                    if current_form_id is None:
                        raise ValueError(f"범주 번호 없이 예문이 등장했습니다: {example_cell!r}")

                    normalized_example = normalize_curriculum_sentence_text(example_cell)
                    school_level = _resolve_school_level(
                        elementary_cell=elementary_cell,
                        middle_cell=middle_cell,
                        high_cell=high_cell,
                        normalized_example=normalized_example,
                    )

                    sequence_number = len(extracted_examples) + 1
                    extracted_examples.append(
                        OfficialGrammarExample(
                            id=f"s_{sequence_number:04d}",
                            curriculum_form_id=current_form_id,
                            curriculum_form_name=current_form_name,
                            grammar_category=map_form_id_to_grammar_category(current_form_id),
                            english_text=normalized_example,
                            recommended_school_level=school_level,
                        )
                    )

    examples_tuple = tuple(extracted_examples)
    verify_grammar_extraction_invariants(examples_tuple)
    return examples_tuple


def _resolve_school_level(
    *,
    elementary_cell: str,
    middle_cell: str,
    high_cell: str,
    normalized_example: str,
) -> SchoolLevel:
    """표의 `●` 위치 또는 명시적 보정 규칙으로 학습 시작 권장 학교급을 판별합니다."""
    if "●" in elementary_cell:
        return SchoolLevel.ELEMENTARY
    if "●" in middle_cell:
        return SchoolLevel.MIDDLE
    if "●" in high_cell:
        return SchoolLevel.HIGH

    override_level = MISSING_LEVEL_OVERRIDES.get(normalized_example)
    if override_level is not None:
        return override_level

    raise ValueError(f"권장 학교급(●) 표기를 찾을 수 없습니다: {normalized_example!r}")


def verify_grammar_extraction_invariants(
    examples: tuple[OfficialGrammarExample, ...],
) -> None:
    """추출된 [별표 4] 데이터가 40개 범주(1~40) 및 350개 예문 불변량을 충족하는지 검증합니다."""
    unique_form_ids = sorted({example.curriculum_form_id for example in examples})
    expected_form_ids = list(range(1, EXPECTED_CURRICULUM_FORM_COUNT + 1))

    if unique_form_ids != expected_form_ids:
        raise ValueError(
            f"[별표 4] 공식 범주 1~40 불일치: actual_count={len(unique_form_ids)}"
        )
    if len(examples) != EXPECTED_OFFICIAL_EXAMPLE_COUNT:
        raise ValueError(
            f"[별표 4] 공식 예문 수량 불일치: "
            f"expected={EXPECTED_OFFICIAL_EXAMPLE_COUNT}, actual={len(examples)}"
        )


def save_official_grammar_examples(
    examples: tuple[OfficialGrammarExample, ...],
    output_path: Path,
) -> None:
    """추출된 공식 예문 목록을 JSON 파일로 저장합니다."""
    output_path.parent.mkdir(parents=True, exist_ok=True)
    serialized: list[dict[str, object]] = [
        {
            "id": example.id,
            "curriculumFormId": example.curriculum_form_id,
            "curriculumFormName": example.curriculum_form_name,
            "grammarCategory": example.grammar_category.value,
            "englishText": example.english_text,
            "recommendedSchoolLevel": example.recommended_school_level.value,
        }
        for example in examples
    ]
    output_path.write_text(
        json.dumps(serialized, ensure_ascii=False, indent=2),
        encoding="utf-8",
    )


if __name__ == "__main__":
    source_pdf = Path("raw_data/source.pdf")
    output_file = Path("raw_data/extracted_grammar_350.json")
    official_examples = extract_official_grammar_examples(source_pdf)
    save_official_grammar_examples(official_examples, output_file)
    print(f"추출 완료: {len(official_examples)}문장 (40개 범주) -> {output_file}")