# 케이보카 3000 (K-Voca 3000)

[![CI](https://github.com/neont21/kVoca3000/actions/workflows/ci.yml/badge.svg)](https://github.com/neont21/kVoca3000/actions/workflows/ci.yml)
[![App Store](https://img.shields.io/badge/App_Store-Download-0D96F6?logo=apple&logoColor=white)](https://apps.apple.com/app/id6842353485)
[![Web App](https://img.shields.io/badge/Web_App-kvoca3000.neonsigntrap.com-2563EB?logo=googlechrome&logoColor=white)](https://kvoca3000.neonsigntrap.com)
[![Flutter](https://img.shields.io/badge/Flutter-3.50.1-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.13+-0175C2?logo=dart&logoColor=white)](https://dart.dev)
![Platforms](https://img.shields.io/badge/Platforms-Android%20%7C%20iOS%20%7C%20Web-475569)
![Offline-First](https://img.shields.io/badge/Offline--First-Drift%20SQLite%20%2F%20WASM-0F766E?logo=sqlite&logoColor=white)

[2022 개정 영어과 교육과정](https://www.moe.go.kr/boardCnts/viewRenew.do?boardID=141&lev=0&boardSeq=93458) \[별표 3\] 기본 어휘 목록(3,000단어)과 [별표 4] 언어 형식을 바탕으로, 영단어 암기와 구문·문법 학습을 함께 진행하는 오프라인 우선 Flutter 앱입니다.

> [App Store(iOS · iPadOS)](https://apps.apple.com/app/id6842353485)에서 설치하거나, 별도 설치 없이 [웹 버전](https://kvoca3000.neonsigntrap.com)에서 바로 체험해 볼 수 있습니다.

## 미리보기

<table>
  <tr>
    <th width="25%">홈 대시보드</th>
    <th width="25%">Track 1: 단어 학습</th>
    <th width="25%">Track 2: 끊어 읽기</th>
    <th width="25%">4단계 문법 로드맵</th>
  </tr>
  <tr>
    <td width="25%" align="center"><img src="docs/screenshots/phone_home.png" alt="홈 대시보드" width="100%" /></td>
    <td width="25%" align="center"><img src="docs/screenshots/phone_vocab.png" alt="단어 학습" width="100%" /></td>
    <td width="25%" align="center"><img src="docs/screenshots/phone_grammar.png" alt="구문 끊어 읽기" width="100%" /></td>
    <td width="25%" align="center"><img src="docs/screenshots/phone_roadmap.png" alt="4단계 문법 로드맵" width="100%" /></td>
  </tr>
</table>

<details>
<summary>태블릿 · 대화면 적응형 레이아웃 보기</summary>

![태블릿 홈 대시보드](docs/screenshots/tablet_home.png)

</details>

## 아키텍처 및 데이터 흐름

### 1. 오프라인 우선 저장소 · 클라우드 동기화 · 무중단 번들 업데이트

```mermaid
flowchart LR
    subgraph Pipeline["오프라인 데이터 파이프라인 (scripts/)"]
        MOE["교육부 고시 PDF<br/>별표 3 어휘 · 별표 4 언어 형식"] --> PY["uv + Pydantic<br/>pdfplumber + spaCy"]
        OPEN["오픈 라이선스 데이터셋<br/>Wiktionary · ipa-dict · Tatoeba"] --> PY
        PY --> BUNDLE["정적 JSON 번들<br/>manifest · words · grammar"]
    end

    subgraph Cloud["Firebase (선택적 온라인 기능)"]
        STORAGE["Firebase Storage<br/>bundles/latest/"]
        FIRESTORE["Cloud Firestore<br/>사용자 학습 백업"]
        AUTH["Firebase Auth<br/>Google · Apple"]
    end

    subgraph App["Flutter 앱 (iOS · Android · Web)"]
        DRIFT["Drift 로컬 DB<br/>SQLite FFI / sqlite3.wasm"]
        UI["MVVM UI 계층<br/>Riverpod + go_router"]
        DRIFT <--> UI
    end

    BUNDLE -->|"번들 배포"| STORAGE
    STORAGE -->|"논블로킹 버전 확인<br/>SHA-256 검증 + UPSERT"| DRIFT
    AUTH -->|"로그인 시 귀속"| FIRESTORE
    DRIFT <-->|"Pull-First LWW 양방향 병합<br/>일별 기록 max · 북마크 Tombstone"| FIRESTORE
```

### 2. Track 1 ↔ Track 2 연계 학습 루프

```mermaid
flowchart TD
    T1["Track 1: 단어 학습<br/>플래시카드 · 4지선다 퀴즈"] --> FSRS["FSRS-5 간격 반복 스케줄링<br/>체감 난이도 · 확신도 반영"]
    FSRS --> DB["Drift 로컬 학습 기록<br/>이해도 · 오답 이력 · 북마크"]
    DB -->|"학습·오답 단어 가중치 전달"| REC["구문 추천 유스케이스<br/>RecommendGrammarSentencesUseCase"]
    REC --> T2["Track 2: 구문·문법 학습<br/>단어 단위 S/V/O·C/수식어 끊어 읽기"]
    T2 -->|"풀이 이력 · 일별 학습량 반영"| DB
```

## 주요 기능

### 홈 대시보드 및 어휘 탐색
- 최근 16주 학습 기록 히트맵(단어 20개 ≈ 구문 5문장 = 1세트 기준 5단계 강도, 오늘 학습 진행률, 연속 학습일)
- 수준별 어휘 진도 카드 및 수준별 사전순 어휘 목록(영단어·한국어 뜻 실시간 검색, 이해도 상태 필터링, 원탭 북마크)
- 단어 상세 바텀시트에서 발음기호(IPA), 전체 품사·뜻, 예문 확인, 북마크 및 이해도 즉시 변경

### Track 1: 수준별 단어 학습 & 북마크 단어장
- 교육부 고시 기준 초등 권장(800), 중·고 공통(1,200), 고교 선택(1,000) 범위 필터링(컴팩트 바텀시트, 세션 중 수준 필터 잠금)
- 플래시카드 및 4지선다 객관식 퀴즈(정답 후 3단계 확신도 평가), 미해결 오답 복습, `확실한 단어 숨기기` 옵션
- 3,000단어 범위 안의 어휘로만 구성한 예문 제공 및 FSRS-5 알고리즘 기반 복습 간격 계산
- 헷갈리는 단어를 원탭으로 저장하는 **북마크 단어장**(`/vocab/bookmarks`) 및 북마크 전용 플래시카드·4지선다 집중 학습

### Track 2: 단어 연계 구문·문법 학습 & 북마크 구문장
- Track 1에서 학습했거나 오답 처리한 단어를 우선 노출하는 교육부 공식 문법 구문 출제
- 주어(S), 동사(V), 목적어·보어(O/C), 수식어구를 단어 단위로 직접 표시하는 끊어 읽기 하이라이트 퀴즈 및 청크 단위 오답 이유 자동 해설
- 고교 문법 8대 카테고리를 4단계 독해 흐름(뼈대 → 동사 확장 → 구와 절 결합 → 비교·특수구문)과 완료 진도 바로 묶은 **4단계 로드맵 필터**
- 헷갈리는 문장을 저장해 끊어 읽기 색상 구조와 해석을 다시 확인하는 **북마크 구문장**(`/grammar/bookmarks`)

### 오프라인 우선, 클라우드 동기화 및 무중단 번들 갱신
- Drift 로컬 데이터베이스 기반으로 오프라인에서도 전체 학습·북마크 기능이 정상 동작하며, `connectivity_plus`로 실시간 온라인/오프라인 상태를 표시
- **Google · Apple 소셜 로그인** 및 Pull 우선 Last-Write-Wins(LWW) 양방향 클라우드 동기화(일별 학습 기록은 `max` 병합, 북마크는 Tombstone 동기화)
- 로그아웃 시 미동기화 기록 자동 업로드 후 기기 사용자 데이터 초기화(오프라인 로그아웃 차단), 계정 탈퇴 시 Firestore 사용자 데이터 및 인증 계정 영구 삭제
- **원격 정적 번들 무중단 업데이트**: Firebase Storage(`bundles/latest/`)에서 상위 `bundleVersion` 감지 시 SHA-256 무결성 검증 후 단일 트랜잭션 `UPSERT`로 사용자 진도를 보존하며 자동 갱신
- **폴더블 · 대화면 적응형 레이아웃**: Material 3 Window Size Class 기반 `NavigationBar` ↔ `NavigationRail` 전환, 2단 홈 대시보드, 2열 어휘 그리드, 폴더블 힌지 및 iPhone Duo 좌우 `SafeArea` 대응

## 기술 스택

- **Flutter `3.50.1`** (FVM, Dart SDK `^3.13.7`, `material_ui`)
- **아키텍처:** [Flutter App Architecture](https://docs.flutter.dev/app-architecture) 기반 계층 분리 (UI / Domain / Data)
- **상태 관리 및 의존성 주입:** `flutter_riverpod` (`Notifier`, `AsyncNotifier`)
- **라우팅:** `go_router` (`StatefulShellRoute.indexedStack`)
- **로컬 데이터베이스:** `drift`, `drift_flutter` (모바일 SQLite FFI, 웹 `sqlite3.wasm` 확장 대응)
- **클라우드 동기화 및 인증:** Firebase Authentication (Google · Apple), Cloud Firestore, Firebase Storage, `connectivity_plus`
- **데이터 파이프라인:** Python (`uv`, `spaCy` 구문 분석, 오픈소스 사전 매핑, 어휘 통제율 100% 검증)

## 디렉토리 구조

```text
k_voca_3000/
├── assets/
│   └── data/              # 정제된 어휘·구문 JSON 번들 (manifest, words_3000, grammar_sentences)
├── docs/
│   └── screenshots/       # README 미리보기용 경량 스크린샷
├── scripts/               # Python 데이터 수집·정제·검증 파이프라인
├── firestore.rules        # Cloud Firestore 소유자 격리 및 스키마 검증 보안 규칙
├── storage.rules          # Firebase Storage 정적 번들 읽기 전용 보안 규칙
├── lib/
│   ├── config/            # 환경 설정, 상수, 의존성 구성
│   ├── routing/           # go_router 라우팅 및 적응형 쉘 스캐폴드
│   ├── data/
│   │   ├── repositories/  # Repository 인터페이스 및 구현체 (어휘·구문·진도·활동·북마크·번들 동기화)
│   │   └── services/      # 인프라 래퍼 (Drift 로컬 DB·DAO, 에셋 로더, Firebase 인증·동기화·Storage·네트워크 감지)
│   ├── domain/
│   │   ├── models/        # 도메인 모델 (Word, GrammarSentence, ChunkToken, StudyProgress, UserActivity, UserBookmark)
│   │   └── use_cases/     # FSRS-5 스케줄러, Track 1·2 연계 추천, LWW 양방향 클라우드 동기화
│   ├── ui/
│   │   ├── core/          # 디자인 시스템(themes), 적응형 레이아웃·공통 위젯(ui)
│   │   ├── account/       # Google·Apple 소셜 로그인 및 클라우드 동기화 바텀시트
│   │   ├── bookmarks/     # 북마크 단어장, 북마크 집중 학습, 북마크 구문장
│   │   ├── home/          # 홈 대시보드 (16주 학습 기록 히트맵, 수준별 진도)
│   │   ├── vocab_list/    # 수준별 사전순 어휘 목록, 검색 및 상세/이해도 변경 시트
│   │   ├── vocab_track/   # Track 1: 수준별 단어 학습 (플래시카드·4지선다 퀴즈)
│   │   └── grammar_track/ # Track 2: 구문·문법 학습 (단어 단위 끊어 읽기 퀴즈·4단계 로드맵)
│   ├── utils/             # 전 계층 공용 유틸리티 (Result 타입, AppException 등)
│   └── main.dart
└── test/                  # 단위 테스트 및 위젯 테스트
```

## 데이터 출처 및 라이선스

본 프로젝트의 정적 어휘·구문 번들(`assets/data/`)은 상업용 사전 크롤링 없이 공공 원문과 오픈 라이선스 데이터셋을 가공·검수하여 구축했습니다.

| 항목 | 출처 | 라이선스 | 비고 (가공 여부) |
| --- | --- | --- | --- |
| 기본 어휘 3,000단어 · 40개 문법 범주 | [대한민국 교육부 고시 제2022-33호 \[별책 14\] 《영어과 교육과정》](https://www.moe.go.kr/boardCnts/viewRenew.do?boardID=141&lev=0&boardSeq=93458) (`[별표 3]`, `[별표 4]`) | 공공 원문 (저작권법 제7조 비보호) | PDF에서 어휘·언어 형식 구조화 추출 |
| 품사 · 한국어 핵심 뜻 · IPA 발음기호 | [Wiktionary](https://www.wiktionary.org/) ([Kaikki.org](https://kaikki.org/) 추출 JSONL) | [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/) / [3.0](https://creativecommons.org/licenses/by-sa/3.0/) & GFDL | 3,000단어 기준 한국어 뜻 정제 및 전수 검수 가공 |
| 미국식 IPA 발음기호 보완 | [open-dict-data/ipa-dict](https://github.com/open-dict-data/ipa-dict) (`en_US.txt`) | [MIT License](https://opensource.org/license/mit) | Wiktionary 누락 발음기호 폴백 보완 |
| 어휘 통제 예문 & 구문 풀 | [Tatoeba](https://tatoeba.org/) 영-한 병렬 코퍼스 | [CC BY 2.0 FR](https://creativecommons.org/licenses/by/2.0/fr/) | 3,000단어 어휘 통제율 100% 필터링 및 자체 검수 예문 병행 |
| 구문 끊어 읽기 의존 구문 분석 | [spaCy](https://spacy.io/) (`en_core_web_sm`) | [MIT License](https://opensource.org/license/mit) | 자동 청크 생성 후 수동 검수 |
| 간격 반복 스케줄링 알고리즘 | [FSRS-5 (open-spaced-repetition)](https://github.com/open-spaced-repetition/fsrs4anki) | [MIT License](https://opensource.org/license/mit) | Dart 도메인 유스케이스로 구현 |
| 웹 SQLite 런타임 에셋 | `web/sqlite3.wasm` ([sqlite3.dart](https://github.com/simolus3/sqlite3.dart)), `web/drift_worker.js` ([drift](https://github.com/simolus3/drift)) | SQLite Public Domain / [MIT License](https://opensource.org/license/mit) | 웹 오프라인 로컬 DB 구동용 |

> **라이선스 구분 안내**
> - **소스코드 (`lib/`, `scripts/` 등) 및 자체 디자인·브랜드 에셋:** Copyright © 2026 케이보카 팀 (K-Voca 3000). **All Rights Reserved.** 저장소는 학습 및 참고 목적의 열람을 위해 공개되어 있으며, 사전 서면 동의 없는 무단 복제·상업적 이용·스토어 재배포를 금합니다.
> - **파생 어휘·예문 데이터 (`assets/data/`):** Wiktionary 및 Tatoeba에서 파생된 데이터 부분은 각 원천 라이선스([CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/), [CC BY 2.0 FR](https://creativecommons.org/licenses/by/2.0/fr/))의 조건을 따릅니다.
