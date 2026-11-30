# K-Voca 3000 Data Pipeline

2022 개정 영어과 교육과정([별책 14]) 원천 PDF로부터 기본 어휘 3,000단어([별표 3])와 공식 언어 형식 40개 범주([별표 4])를 추출·정제·검증하여 Flutter 앱용 정적 JSON 번들(`assets/data/`)을 생성하는 Python 데이터 파이프라인입니다.

## 사전 준비

원천 PDF 파일을 `scripts/raw_data/source.pdf` 경로에 배치합니다(`raw_data/`는 `.gitignore`로 제외됨).

## 실행 및 검증

```bash
cd scripts
uv sync
uv run pytest
uv run ruff check src tests
uv run mypy src tests
```
