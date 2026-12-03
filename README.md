# 케이보카 3000 (K-Voca 3000)

[2022 개정 영어과 교육과정 \[별표 3\] 기본 어휘 목록(3,000단어)](https://www.moe.go.kr/boardCnts/viewRenew.do?boardID=141&lev=0&boardSeq=93458)을 바탕으로 단어 암기와 구문·문법 학습을 함께 진행하는 오프라인 우선 Flutter 앱입니다.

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

## 데이터 출처

- **어휘·문법 목록:** [대한민국 교육부 고시 제2022-33호 \[별책 14\] 《영어과 교육과정》](https://www.moe.go.kr/boardCnts/viewRenew.do?boardID=141&lev=0&boardSeq=93458) [별표 3] 기본 어휘 목록 및 [별표 2] 언어 형식
- **사전·발음·예문 데이터:** 상업용 사전 크롤링 없이 오픈 라이선스 데이터셋(한국어·영어 Wiktionary CC-BY-SA 3.0, `ipa-dict` MIT, Tatoeba CC-BY 2.0) 및 3,000단어 전수 검수 보완 사전 사용
