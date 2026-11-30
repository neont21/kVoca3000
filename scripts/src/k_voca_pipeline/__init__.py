"""케이보카 3000(K-Voca 3000) 데이터 파이프라인 패키지.

대한민국 교육부 고시 제2022-33호 [별책 14] 영어과 교육과정 원천 PDF에서
[별표 3] 기본 어휘 3,000단어와 [별표 4] 40개 공식 언어 형식을 추출하고,
오픈소스 사전 매핑·어휘 통제 검증(Coverage 100%)·끊어 읽기(Chunking)
메타데이터를 결합해 Flutter 앱용 정적 JSON 번들을 생성합니다.
"""

from k_voca_pipeline.schemas import (
    BundleManifest,
    ChunkRole,
    ChunkToken,
    GrammarCategory,
    GrammarSentence,
    SchoolLevel,
    WordEntry,
    WordLevel,
    WordSense,
)

__all__ = [
    "BundleManifest",
    "ChunkRole",
    "ChunkToken",
    "GrammarCategory",
    "GrammarSentence",
    "SchoolLevel",
    "WordEntry",
    "WordLevel",
    "WordSense",
]