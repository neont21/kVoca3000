# 케이보카 3000 (K-Voca 3000)

[2022 개정 영어과 교육과정 \[별표 3\] 기본 어휘 목록(3,000단어)](https://www.moe.go.kr/boardCnts/viewRenew.do?boardID=141&lev=0&boardSeq=93458)을 바탕으로 단어 암기와 구문·문법 학습을 함께 진행하는 Flutter 앱입니다.

## 주요 기능

### Track 1: 수준별 단어 학습
- 교육부 고시 기준에 따라 초등 권장(800), 중·고 공통(1,200), 고교 선택(1,000)으로 범위 필터링
- 3,000단어 범위 안의 어휘로만 구성한 예문 제공
- FSRS(Free Spaced Repetition Scheduler) 알고리즘 기반 복습 간격 계산

### Track 2: 단어 연계 구문·문법 학습
- Track 1에서 학습했거나 오답 처리한 단어를 우선 노출하는 수능형 복문 출제
- 고교 문법 8대 카테고리별 필터링
- 주어, 동사, 목적어·보어, 수식어구를 구분해 보는 끊어 읽기 토글

### 오프라인 지원 및 동기화
- Android, iOS, Web 모두 로컬 데이터베이스 기반으로 오프라인에서 동작
- 어휘·예문 번들 버전을 비교해 백그라운드에서 데이터 갱신
- 로그인 시 개인 학습 기록을 클라우드와 동기화

## 기술 스택

- **Flutter** (Dart SDK `^3.13.7`)
- **아키텍처:** [Flutter App Architecture](https://docs.flutter.dev/app-architecture) 기반 계층 분리 (UI / Domain / Data)
- **상태 관리 및 의존성 주입:** `flutter_riverpod` (`Notifier`, `AsyncNotifier`)
- **라우팅:** `go_router`
- **로컬 데이터베이스:** `drift`, `drift_flutter` (모바일 SQLite FFI, 웹 `sqlite3.wasm`)
- **클라우드 동기화:** Firebase Authentication, Cloud Firestore, Firebase Storage
- **데이터 파이프라인:** Python (원천 어휘 추출, 오픈소스 사전 매핑, 어휘 범위 검증)

## 디렉토리 구조

```text
k_voca_3000/
├── assets/
│   └── data/             # 정제된 어휘·구문 JSON 번들
├── scripts/              # Python 데이터 수집·정제·검증 스크립트
├── lib/
│   ├── config/           # 환경 설정, 상수, 의존성 구성
│   ├── routing/          # go_router 라우팅 및 경로 정의
│   ├── data/
│   │   ├── repositories/ # Repository 인터페이스 및 구현체 (데이터 소스 조합, 모델 매핑, 동기화 정책)
│   │   └── services/     # 인프라 래퍼 (Drift 로컬 DB, 에셋 로더, Firebase 연동)
│   ├── domain/
│   │   ├── models/       # 도메인 모델 (Word, GrammarSentence, ChunkToken, StudyProgress)
│   │   └── use_cases/    # FSRS 스케줄러, Track 1·2 연계 추천 로직
│   ├── ui/
│   │   ├── core/         # 디자인 시스템(themes), 공통 위젯(ui)
│   │   ├── home/         # 대시보드
│   │   ├── vocab_track/  # Track 1: 수준별 단어 학습
│   │   └── grammar_track/# Track 2: 구문·문법 학습
│   ├── utils/            # 전 계층 공용 유틸리티 (Result 타입 등)
│   └── main.dart
└── test/                 # 단위 테스트 및 위젯 테스트
```

## 데이터 출처

- **어휘 목록:** [대한민국 교육부 고시 제2022-33호 \[별책 14\] 《영어과 교육과정》](https://www.moe.go.kr/boardCnts/viewRenew.do?boardID=141&lev=0&boardSeq=93458) [별표 3] 기본 어휘 목록
- **사전 및 발음 데이터:** 상업용 사전 크롤링 없이 오픈소스·오픈 라이선스 데이터셋만 사용