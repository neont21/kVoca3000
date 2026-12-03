"""Flutter 앱용 정적 JSON 번들(assets/data/) 생성 및 SHA-256 무결성 검증 빌더.

출력 파일 (Flutter 앱의 `assets/data/` 경로):
- `words_3000.json`: 3,000개 불변 WordEntry (Dart 호환 camelCase)
- `grammar_sentences.json`: 어휘 통제율 100% 검증 완료된 GrammarSentence 목록
- `manifest.json`: 번들 버전, 생성 시각, 수량 불변량 및 결합 SHA-256 해시
"""

from __future__ import annotations

import hashlib
import json
from datetime import UTC, datetime
from pathlib import Path
from typing import Final

from k_voca_pipeline.extract_vocab import verify_vocabulary_invariants
from k_voca_pipeline.schemas import BundleManifest, GrammarSentence, WordEntry
from k_voca_pipeline.validate_coverage import VocabularyCoverageValidator

WORDS_BUNDLE_FILENAME: Final[str] = "words_3000.json"
SENTENCES_BUNDLE_FILENAME: Final[str] = "grammar_sentences.json"
MANIFEST_FILENAME: Final[str] = "manifest.json"


def compute_combined_sha256(words_json_text: str, sentences_json_text: str) -> str:
    """어휘 JSON과 구문 JSON 바이트를 결합한 결정론적 SHA-256 16진수 해시를 계산합니다."""
    hasher = hashlib.sha256()
    hasher.update(words_json_text.encode("utf-8"))
    hasher.update(b"\n")
    hasher.update(sentences_json_text.encode("utf-8"))
    return hasher.hexdigest()


def build_static_bundle(
    *,
    words: tuple[WordEntry, ...],
    sentences: tuple[GrammarSentence, ...],
    output_dir: Path,
    bundle_version: int = 1,
    published_at: datetime | None = None,
    update_notice: str | None = None,
) -> BundleManifest:
    """3,000단어 수량 및 어휘 통제 100%를 최종 검증한 뒤 정적 JSON 번들 3종을 기록합니다.

    Raises:
        ValueError: 3,000단어 수량 불변량 위반, 문장 0건, 또는 어휘 통제 100% 위반 시.
    """
    verify_vocabulary_invariants(words)
    if not sentences:
        raise ValueError("번들에는 최소 1건 이상의 어휘 통제 예문이 포함되어야 합니다.")

    validator = VocabularyCoverageValidator(words)
    validator.validate_sentences_strict(sentences)

    words_payload = [word.model_dump(mode="json", by_alias=True) for word in words]
    sentences_payload = [
        sentence.model_dump(mode="json", by_alias=True) for sentence in sentences
    ]

    words_json_text = json.dumps(words_payload, ensure_ascii=False, indent=2)
    sentences_json_text = json.dumps(sentences_payload, ensure_ascii=False, indent=2)
    combined_hash = compute_combined_sha256(words_json_text, sentences_json_text)

    manifest = BundleManifest(
        bundle_version=bundle_version,
        published_at=published_at or datetime.now(UTC),
        word_count=len(words),
        sentence_count=len(sentences),
        sha256=combined_hash,
        update_notice=update_notice,
    )

    output_dir.mkdir(parents=True, exist_ok=True)
    (output_dir / WORDS_BUNDLE_FILENAME).write_text(words_json_text, encoding="utf-8")
    (output_dir / SENTENCES_BUNDLE_FILENAME).write_text(
        sentences_json_text,
        encoding="utf-8",
    )
    manifest_json_text = json.dumps(
        manifest.model_dump(mode="json", by_alias=True),
        ensure_ascii=False,
        indent=2,
    )
    (output_dir / MANIFEST_FILENAME).write_text(manifest_json_text, encoding="utf-8")

    return manifest