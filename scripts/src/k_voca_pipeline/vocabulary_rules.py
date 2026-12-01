"""2022 개정 영어과 교육과정 [별표 3] 어휘 통제 공식 규칙 정의.

교육부 고시 제2022-33호 [별책 14] 20~22쪽에 명시된 다음 지침을 코드화합니다:
1. 굴절 변이형(명사 복수, 동사 활용, 형용사·부사 비교급/최상급, 대명사 격변화)
2. 36개 공식 파생 접사(접두사 7개 + 접미사 29개, 이형태 포함)
   - 단, `precious`(price 의존 어근 + -ous)처럼 자립 어근이 기본 어휘 목록에 없는
     파생 변이형은 허용하지 않습니다.
3. 기본 어휘이자 새 어휘로도 간주하지 않는 예외 항목
   - 고유 명사, 호칭, 감탄사, 단위명, 약어, 화학식, 알파벳/기호, 기수·서수
"""

from __future__ import annotations

import re
from typing import Final

# [별표 3] 20쪽 명시: 공식 파생 접두사 7종 (이형태 포함)
OFFICIAL_DERIVATIONAL_PREFIXES: Final[tuple[str, ...]] = (
    "inter",
    "mis",
    "dis",
    "un",
    "in",
    "il",
    "im",
    "ir",
    "en",
    "em",
    "re",
)

# [별표 3] 20~21쪽 명시: 공식 파생 접미사 29종 (이형태 포함, 긴 접미사 우선 매칭)
OFFICIAL_DERIVATIONAL_SUFFIXES: Final[tuple[str, ...]] = (
    "ication",
    "icant",
    "ation",
    "ical",
    "able",
    "ance",
    "ence",
    "less",
    "ment",
    "ness",
    "ship",
    "ial",
    "ual",
    "ant",
    "ary",
    "ent",
    "ful",
    "ify",
    "ion",
    "ish",
    "ism",
    "ist",
    "ity",
    "ive",
    "ize",
    "ise",
    "ous",
    "ure",
    "al",
    "er",
    "ic",
    "ly",
    "or",
    "th",
    "y",
)

# 대명사 및 불규칙 기능어 굴절형 -> [별표 3] 대표형 매핑
IRREGULAR_INFLECTION_TO_LEMMA: Final[dict[str, str]] = {
    "am": "be",
    "are": "be",
    "is": "be",
    "was": "be",
    "were": "be",
    "been": "be",
    "being": "be",
    "has": "have",
    "had": "have",
    "having": "have",
    "does": "do",
    "did": "do",
    "done": "do",
    "doing": "do",
    "me": "i",
    "my": "i",
    "mine": "i",
    "myself": "i",
    "your": "you",
    "yours": "you",
    "yourself": "you",
    "yourselves": "you",
    "him": "he",
    "his": "he",
    "himself": "he",
    "her": "she",
    "hers": "she",
    "herself": "she",
    "its": "it",
    "itself": "it",
    "us": "we",
    "our": "we",
    "ours": "we",
    "ourselves": "we",
    "them": "they",
    "their": "they",
    "theirs": "they",
    "themselves": "they",
    "whom": "who",
    "whose": "who",
    "these": "this",
    "those": "that",
    "feet": "foot",
    "teeth": "tooth",
    "mice": "mouse",
    "men": "man",
    "women": "woman",
    "children": "child",
    "better": "good",
    "best": "good",
    "worse": "bad",
    "worst": "bad",
    "more": "much",
    "most": "much",
    "less": "little",
    "least": "little",
    "further": "far",
    "furthest": "far",
    "farther": "far",
    "farthest": "far",
    "an": "a",
}

# 영어 축약형 -> 분해 토큰 목록 매핑
CONTRACTION_EXPANSIONS: Final[dict[str, tuple[str, ...]]] = {
    "won't": ("will", "not"),
    "can't": ("can", "not"),
    "shan't": ("shall", "not"),
    "don't": ("do", "not"),
    "doesn't": ("do", "not"),
    "didn't": ("do", "not"),
    "isn't": ("be", "not"),
    "aren't": ("be", "not"),
    "wasn't": ("be", "not"),
    "weren't": ("be", "not"),
    "haven't": ("have", "not"),
    "hasn't": ("have", "not"),
    "hadn't": ("have", "not"),
    "wouldn't": ("would", "not"),
    "shouldn't": ("should", "not"),
    "couldn't": ("could", "not"),
    "mustn't": ("must", "not"),
    "needn't": ("need", "not"),
    "let's": ("let", "we"),
    "i'm": ("i", "be"),
    "you're": ("you", "be"),
    "we're": ("we", "be"),
    "they're": ("they", "be"),
    "he's": ("he", "be"),
    "she's": ("she", "be"),
    "it's": ("it", "be"),
    "that's": ("that", "be"),
    "there's": ("there", "be"),
    "what's": ("what", "be"),
    "who's": ("who", "be"),
    "i've": ("i", "have"),
    "you've": ("you", "have"),
    "we've": ("we", "have"),
    "they've": ("they", "have"),
    "i'll": ("i", "will"),
    "you'll": ("you", "will"),
    "he'll": ("he", "will"),
    "she'll": ("she", "will"),
    "it'll": ("it", "will"),
    "we'll": ("we", "will"),
    "they'll": ("they", "will"),
    "i'd": ("i", "would"),
    "you'd": ("you", "would"),
    "he'd": ("he", "would"),
    "she'd": ("she", "would"),
    "we'd": ("we", "would"),
    "they'd": ("they", "would"),
    # 기본 어휘 2개가 공백 없이 결합된 표준 복합 기능어
    "cannot": ("can", "not"),
    "anything": ("any", "thing"),
    "everyone": ("every", "one"),
    "nobody": ("no", "body"),
    "something": ("some", "thing"),
    "whoever": ("who", "ever"),
}

# [별표 3] 21~22쪽 예외 규칙 화이트리스트 (소문자 정규화 기준)
EXEMPT_TITLES: Final[frozenset[str]] = frozenset(
    {"mr", "ms", "mrs", "miss", "dr", "madam", "sir", "ma'am"}
)

EXEMPT_INTERJECTIONS: Final[frozenset[str]] = frozenset(
    {"oh", "ah", "aha", "wow", "yippee", "ouch", "ow", "ugh", "ouh", "shhh", "hmm", "oops"}
)

EXEMPT_UNITS: Final[frozenset[str]] = frozenset(
    {
        "pound", "pounds", "gram", "grams", "kilogram", "kilograms", "ounce", "ounces",
        "liter", "liters", "litre", "litres", "milliliter", "milliliters",
        "dollar", "dollars", "cent", "cents", "euro", "euros", "won",
        "meter", "meters", "metre", "metres", "kilometer", "kilometers", "centimeter",
        "centimeters", "millimeter", "millimeters", "yard", "yards", "mile", "miles",
        "inch", "inches", "percent", "celsius", "fahrenheit",
    }
)

EXEMPT_ABBREVIATIONS: Final[frozenset[str]] = frozenset(
    {
        "am", "pm", "ad", "bc", "tv", "cd", "dvd", "dna", "sns", "ai", "wi-fi", "wifi",
        "ok", "id", "pc", "uk", "us", "usa", "un", "ceo", "gps", "usb", "pdf", "url",
    }
)

EXEMPT_PROPER_NOUN_LEXICON: Final[frozenset[str]] = frozenset(
    {
        # 월·요일명
        "january", "february", "march", "april", "may", "june", "july", "august",
        "september", "october", "november", "december",
        "monday", "tuesday", "wednesday", "thursday", "friday", "saturday", "sunday",
        # 주요 언어·국적·축일명
        "korean", "english", "french", "german", "chinese", "japanese", "spanish", "arabic",
        "christmas", "halloween", "thanksgiving", "easter",
        # 주요 지명·로마자화 한국어 예시
        "korea", "seoul", "jeju", "jejudo", "asia", "europe", "africa", "america",
        "london", "paris", "spain", "canada", "egypt", "florida", "brazil", "california",
        "pacific", "bulgogi", "gimbap", "kimchi", "samullori", "pungsokdo",
        # 교육부 공식 예문 문두 인명 고유명사
        "andy", "ann", "betty", "bill", "billy", "chris", "cindy", "cooper", "dan",
        "emma", "jane", "jasmin", "joe", "john", "joshua", "kate", "mary", "melissa",
        "mike", "nolan", "rachel", "ray", "robin", "ron", "ryan", "stella", "susan", "tom",
    }
)

# [별표 3] 22쪽: 목록 외 기수·서수 (예외 허용 대상)
EXEMPT_CARDINALS_AND_ORDINALS: Final[frozenset[str]] = frozenset(
    {
        "fourteen", "fifteen", "sixteen", "seventeen", "eighteen", "nineteen",
        "forty", "fifty", "sixty", "seventy", "eighty", "ninety",
        "fourth", "fifth", "sixth", "seventh", "eighth", "ninth", "tenth",
        "eleventh", "twelfth", "thirteenth", "fourteenth", "fifteenth", "sixteenth",
        "seventeenth", "eighteenth", "nineteenth", "twentieth", "thirtieth",
        "fortieth", "fiftieth", "sixtieth", "seventieth", "eightieth", "ninetieth",
        "hundredth", "thousandth",
    }
)

_CHEMICAL_FORMULA_PATTERN: Final[re.Pattern[str]] = re.compile(
    r"^(?:[A-Z][a-z]?\d*){2,}$"
)
_ALPHANUMERIC_CODE_PATTERN: Final[re.Pattern[str]] = re.compile(
    r"^(?:[A-Za-z]\d+|\d+(?:st|nd|rd|th)?)$"
)


def is_exempt_token(raw_token: str, *, is_sentence_initial: bool) -> bool:
    """토큰이 [별표 3] 5항의 예외 규칙(비학습 어휘)에 해당하는지 판별합니다.

    Args:
        raw_token: 원문 대소문자가 보존된 토큰 문자열.
        is_sentence_initial: 문장 첫 단어 여부 (문장 중간 대문자 시작 고유명사 판별에 사용).
    """
    cleaned = raw_token.strip(".,!?;:\"'()[]")
    if not cleaned:
        return True

    # 순수 숫자, 서수 숫자(1st, 2030), 기호 코드(A1, Q2)
    if cleaned.isdigit() or _ALPHANUMERIC_CODE_PATTERN.fullmatch(cleaned) is not None:
        return True

    # 화학식 (예: CO2, H2O, CH4)
    if any(character.isdigit() for character in cleaned) and (
        _CHEMICAL_FORMULA_PATTERN.fullmatch(cleaned) is not None
    ):
        return True

    # 단일 알파벳 문자 (예: A, B, C, x, y — 단 'a', 'I'는 기본 어휘로 처리)
    if len(cleaned) == 1 and cleaned.isalpha() and cleaned.lower() not in {"a", "i"}:
        return True

    lowered = cleaned.lower().replace(".", "")
    if (
        lowered in EXEMPT_TITLES
        or lowered in EXEMPT_INTERJECTIONS
        or lowered in EXEMPT_UNITS
        or lowered in EXEMPT_ABBREVIATIONS
        or lowered in EXEMPT_PROPER_NOUN_LEXICON
        or lowered in EXEMPT_CARDINALS_AND_ORDINALS
    ):
        return True

    # 문장 중간에 대문자로 시작하는 고유명사 (예: Kate, London, Mark, Twain, Justin)
    return not is_sentence_initial and cleaned[0].isupper() and cleaned.isalpha()


def generate_candidate_stems_from_affixes(lowered_token: str) -> set[str]:
    """36개 공식 파생 접사를 역추적하여 가능한 자립 어근 후보 집합을 생성합니다.

    영어 형태음운론 변화(무음 e 복원, y->i 역변환, 자음 중복 제거)를 반영하되,
    생성된 후보는 호출부에서 반드시 3,000단어 허용 집합 존재 여부로 검증됩니다.
    """
    candidates: set[str] = set()

    # 1. 접두사 제거 후보
    for prefix in OFFICIAL_DERIVATIONAL_PREFIXES:
        if lowered_token.startswith(prefix) and len(lowered_token) - len(prefix) >= 3:
            candidates.add(lowered_token[len(prefix) :])

    # 2. 접미사 제거 후보 (단독 및 접두사+접미사 동시 결합 포함)
    bases_to_strip_suffix = {lowered_token, *candidates}
    for base_word in bases_to_strip_suffix:
        for suffix in OFFICIAL_DERIVATIONAL_SUFFIXES:
            if not base_word.endswith(suffix):
                continue
            stem = base_word[: -len(suffix)]
            if len(stem) < 2:
                continue

            candidates.add(stem)
            # 무음 'e' 복원 (예: mak + er -> make, realiz + ation -> realize)
            candidates.add(f"{stem}e")
            # 'y -> i' 역변환 (예: happi + ly -> happy, beauti + ful -> beauty)
            if stem.endswith("i"):
                candidates.add(f"{stem[:-1]}y")
            # 단모음+단자음 중복 제거 (예: runn + er -> run, stopp + er -> stop)
            if len(stem) >= 3 and stem[-1] == stem[-2]:
                candidates.add(stem[:-1])
            # '-ic' / '-al' 결합 시 '-y' 복원 (예: biolog + ical -> biology)
            if suffix in {"ical", "ic", "ial", "ity", "ication"}:
                candidates.add(f"{stem}y")

    return candidates