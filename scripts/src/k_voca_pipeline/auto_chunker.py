"""spaCy 의존 구문 분석 기반 자동 끊어 읽기(Chunking) 및 8대 문법 카테고리 분류 모듈.

오픈소스 `spaCy` (`en_core_web_sm`, MIT 라이선스)의 의존 구문 트리(Dependency Tree)를
순회해 모든 영어 예문에 대해 다음 두 가지를 자동으로 생성합니다:
1. 주어(S)·동사(V)·목적어/보어(O/C)·수식어구(괄호)의 문자 인덱스 기반 `ChunkToken` 목록
   (세부 문법 라벨 `가주어`, `진주어`, `수식(관계절)`, `수식(전치사구)`, `V(수동)` 등 포함)
2. 고교 핵심 8대 문법 카테고리(`GrammarCategory`) 분류
"""

from __future__ import annotations

from dataclasses import dataclass
from typing import TYPE_CHECKING, Final

from k_voca_pipeline.schemas import ChunkRole, ChunkToken, GrammarCategory, GrammarSentence

if TYPE_CHECKING:
    from spacy.language import Language
    from spacy.tokens import Doc, Token

_PUNCTUATION_DEPS: Final[frozenset[str]] = frozenset({"punct"})
_SUBJECT_DEPS: Final[frozenset[str]] = frozenset(
    {"nsubj", "nsubjpass", "csubj", "csubjpass", "expl"}
)
_OBJECT_DEPS: Final[frozenset[str]] = frozenset({"dobj", "iobj", "dative"})
_COMPLEMENT_DEPS: Final[frozenset[str]] = frozenset({"attr", "acomp", "oprd"})
_VERB_ATTACHED_DEPS: Final[frozenset[str]] = frozenset({"aux", "auxpass", "neg", "prt"})
_SPLIT_MODIFIER_DEPS: Final[frozenset[str]] = frozenset({"relcl", "advcl", "acl"})
_CONDITIONAL_MARKS: Final[frozenset[str]] = frozenset({"if", "unless"})
_COMPARATIVE_TAGS: Final[frozenset[str]] = frozenset({"JJR", "JJS", "RBR", "RBS"})
_INDEFINITE_OR_REFLEXIVE_LEMMAS: Final[frozenset[str]] = frozenset(
    {
        "myself",
        "yourself",
        "himself",
        "herself",
        "itself",
        "ourselves",
        "yourselves",
        "themselves",
        "someone",
        "somebody",
        "something",
        "anyone",
        "anybody",
        "anything",
        "everyone",
        "everybody",
        "everything",
        "nobody",
        "nothing",
        "none",
        "each",
        "either",
        "neither",
    }
)


@dataclass(frozen=True)
class _TokenTag:
    """단일 토큰에 할당된 구문 역할, 세부 라벨, 괄호 표시 여부."""

    role: ChunkRole
    label: str
    parenthesized: bool


def load_english_nlp_model(model_name: str = "en_core_web_sm") -> Language:
    """spaCy 영어 의존 구문 분석 모델을 로드합니다.

    NER(개체명 인식)은 구문 분석에 불필요하므로 비활성화해 처리 속도를 높입니다.
    """
    import spacy

    return spacy.load(model_name, disable=["ner"])


def build_chunks_from_spacy_doc(doc: Doc) -> tuple[ChunkToken, ...]:
    """spaCy [Doc]의 의존 구문 트리에서 비겹침·정렬된 `ChunkToken` 튜플을 생성합니다."""
    if len(doc) == 0:
        return ()

    root = next((token for token in doc if token.dep_ == "ROOT"), None)
    if root is None:
        return ()

    token_tags: dict[int, _TokenTag] = {}
    has_it_expletive = _has_anticipatory_it(root)

    if root.pos_ in {"VERB", "AUX"}:
        verb_label = _resolve_verb_label(root)
        verb_tag = _TokenTag(role=ChunkRole.VERB, label=verb_label, parenthesized=False)
        token_tags[root.i] = verb_tag

        for child in root.children:
            _assign_clause_dependent(
                child=child,
                root=root,
                has_it_expletive=has_it_expletive,
                verb_tag=verb_tag,
                token_tags=token_tags,
            )
    else:
        # 명사구/감탄문 등 비동사 루트 문장은 루트 구를 주어/핵심으로, 수식어를 수식어구로 태깅
        _assign_subtree_with_splits(
            head=root,
            base_tag=_TokenTag(role=ChunkRole.SUBJECT, label="S", parenthesized=False),
            token_tags=token_tags,
            split_prep=True,
        )

    # 루트와 연결되지 않은 잔여 실질 토큰(예: 등위접속사, 접속 절)은 문맥 역할로 보완
    _fill_unassigned_tokens(doc=doc, token_tags=token_tags)

    return _merge_tagged_tokens_into_chunks(doc=doc, token_tags=token_tags)


def classify_grammar_category(doc: Doc) -> GrammarCategory:
    """spaCy [Doc]의 품사·의존 구문 신호를 기반으로 고교 핵심 8대 문법 카테고리를 분류합니다."""
    tokens = list(doc)
    has_modal = any(token.tag_ == "MD" for token in tokens)

    # 1. 가정법·화법
    if any(
        token.dep_ == "mark" and token.lower_ in _CONDITIONAL_MARKS for token in tokens
    ) and (has_modal or any(token.tag_ == "VBD" for token in tokens)):
        return GrammarCategory.CONDITIONALS_AND_SPEECH
    if any(
        token.lemma_.lower() in {"wish", "say", "tell", "ask"}
        and any(child.dep_ == "ccomp" for child in token.children)
        for token in tokens
    ):
        return GrammarCategory.CONDITIONALS_AND_SPEECH

    # 2. 특수 구문 (가주어 It / 유도부사 There / 주어절)
    root = next((token for token in tokens if token.dep_ == "ROOT"), None)
    if any(token.dep_ in {"expl", "csubj", "csubjpass"} for token in tokens) or (
        root is not None and _has_anticipatory_it(root)
    ):
        return GrammarCategory.SPECIAL_CONSTRUCTIONS

    # 3. 비교 구문 (비교급·최상급)
    if any(token.tag_ in _COMPARATIVE_TAGS for token in tokens):
        return GrammarCategory.COMPARISON_AND_DEGREE

    # 4. 관계사·접속사 (관계절·종속접속사)
    if any(token.dep_ in {"relcl", "mark"} for token in tokens):
        return GrammarCategory.RELATIVES_AND_CONJUNCTIONS

    # 5. 준동사 (to부정사·동명사·분사)
    if any(token.dep_ in {"xcomp", "acl", "pcomp"} for token in tokens) or any(
        token.dep_ == "advcl" and token.tag_ in {"VBG", "VBN"} for token in tokens
    ):
        return GrammarCategory.NON_FINITE_VERBS

    # 6. 시제·조동사 (조동사·완료·진행)
    if has_modal or any(
        token.dep_ == "aux" and token.lemma_.lower() in {"have", "be"}
        for token in tokens
    ):
        return GrammarCategory.TENSES_AND_MODALS

    # 7. 명사·대명사 (재귀·부정대명사, 명사절)
    if any(
        token.lower_ in _INDEFINITE_OR_REFLEXIVE_LEMMAS or token.dep_ == "ccomp"
        for token in tokens
    ):
        return GrammarCategory.NOUNS_AND_PRONOUNS

    # 8. 문장 구조·동사 구문·수동태 (기본 S-V-O-C 및 수동태)
    return GrammarCategory.SENTENCE_PATTERNS_AND_VOICE


def enrich_sentences_with_auto_chunks(
    sentences: tuple[GrammarSentence, ...],
    *,
    nlp: Language,
) -> tuple[GrammarSentence, ...]:
    """`chunks`가 비어 있는 문장들에 spaCy 기반 끊어 읽기 및 8대 문법 카테고리를 자동 부여합니다.

    이미 수동 검수된 `chunks`가 존재하는 문장(`s_0001`~`s_0008` 등)은 원본을 그대로 보존합니다.
    """
    pending_indices: list[int] = []
    pending_texts: list[str] = []
    for index, sentence in enumerate(sentences):
        if not sentence.chunks:
            pending_indices.append(index)
            pending_texts.append(sentence.english_text)

    if not pending_texts:
        return sentences

    updated = list(sentences)
    for sentence_index, doc in zip(
        pending_indices,
        nlp.pipe(pending_texts, batch_size=128),
        strict=True,
    ):
        original = updated[sentence_index]
        chunks = build_chunks_from_spacy_doc(doc)
        category = classify_grammar_category(doc)
        if chunks:
            updated[sentence_index] = original.model_copy(
                update={
                    "chunks": chunks,
                    "grammar_category": category,
                }
            )

    return tuple(updated)


def _assign_clause_dependent(
    *,
    child: Token,
    root: Token,
    has_it_expletive: bool,
    verb_tag: _TokenTag,
    token_tags: dict[int, _TokenTag],
) -> None:
    """주절 동사 [root]의 직속 자식 [child]에 구문 역할과 세부 라벨을 할당합니다."""
    dep = child.dep_
    if dep in _PUNCTUATION_DEPS:
        return

    if dep in _VERB_ATTACHED_DEPS:
        token_tags[child.i] = verb_tag
        return

    if dep in _SUBJECT_DEPS:
        subject_label = (
            "가주어"
            if has_it_expletive and child.lower_ == "it"
            else _resolve_subject_label(child)
        )
        _assign_subtree_with_splits(
            head=child,
            base_tag=_TokenTag(
                role=ChunkRole.SUBJECT,
                label=subject_label,
                parenthesized=False,
            ),
            token_tags=token_tags,
            split_prep=True,
        )
        return

    if dep in _OBJECT_DEPS:
        object_label = "간접목적어" if dep in {"iobj", "dative"} else "O"
        _assign_subtree_with_splits(
            head=child,
            base_tag=_TokenTag(
                role=ChunkRole.OBJECT,
                label=object_label,
                parenthesized=False,
            ),
            token_tags=token_tags,
            split_prep=True,
        )
        return

    if dep in _COMPLEMENT_DEPS:
        _assign_subtree_with_splits(
            head=child,
            base_tag=_TokenTag(
                role=ChunkRole.COMPLEMENT,
                label="C",
                parenthesized=False,
            ),
            token_tags=token_tags,
            split_prep=True,
        )
        return

    if dep in {"xcomp", "ccomp"}:
        if has_it_expletive:
            comp_tag = _TokenTag(
                role=ChunkRole.SUBJECT,
                label="진주어",
                parenthesized=False,
            )
        elif dep == "ccomp":
            comp_tag = _TokenTag(
                role=ChunkRole.OBJECT,
                label="O(명사절)",
                parenthesized=False,
            )
        elif root.pos_ == "AUX" or root.lemma_.lower() in {"be", "seem", "appear", "become"}:
            comp_tag = _TokenTag(
                role=ChunkRole.COMPLEMENT,
                label="C(준동사)",
                parenthesized=False,
            )
        else:
            comp_tag = _TokenTag(
                role=ChunkRole.OBJECT,
                label="O(준동사)",
                parenthesized=False,
            )
        _assign_subtree_with_splits(
            head=child,
            base_tag=comp_tag,
            token_tags=token_tags,
            split_prep=False,
        )
        return

    if dep == "conj" and child.pos_ in {"VERB", "AUX"}:
        conj_verb_tag = _TokenTag(
            role=ChunkRole.VERB,
            label=_resolve_verb_label(child),
            parenthesized=False,
        )
        token_tags[child.i] = conj_verb_tag
        for grandchild in child.children:
            _assign_clause_dependent(
                child=grandchild,
                root=child,
                has_it_expletive=False,
                verb_tag=conj_verb_tag,
                token_tags=token_tags,
            )
        return

    if dep == "cc":
        # 절을 잇는 등위접속사(and, but, or)는 수식어구가 아니므로 비태깅으로 남겨둠
        return

    modifier_label = _resolve_modifier_label(child)
    _assign_subtree_with_splits(
        head=child,
        base_tag=_TokenTag(
            role=ChunkRole.MODIFIER,
            label=modifier_label,
            parenthesized=True,
        ),
        token_tags=token_tags,
        split_prep=False,
    )


def _assign_subtree_with_splits(
    *,
    head: Token,
    base_tag: _TokenTag,
    token_tags: dict[int, _TokenTag],
    split_prep: bool,
) -> None:
    """[head] 서브트리에 [base_tag]를 부여하되 후치 수식절·전치사구는 수식어구로 분리합니다."""
    if head.dep_ not in _PUNCTUATION_DEPS:
        token_tags[head.i] = base_tag

    for child in head.children:
        if child.dep_ in _PUNCTUATION_DEPS:
            continue
        should_split_modifier = child.dep_ in _SPLIT_MODIFIER_DEPS or (
            split_prep and child.dep_ in {"prep", "agent"} and child.i > head.i
        )
        if should_split_modifier:
            modifier_tag = _TokenTag(
                role=ChunkRole.MODIFIER,
                label=_resolve_modifier_label(child),
                parenthesized=True,
            )
            _assign_subtree_with_splits(
                head=child,
                base_tag=modifier_tag,
                token_tags=token_tags,
                split_prep=False,
            )
        else:
            _assign_subtree_with_splits(
                head=child,
                base_tag=base_tag,
                token_tags=token_tags,
                split_prep=split_prep,
            )


def _fill_unassigned_tokens(*, doc: Doc, token_tags: dict[int, _TokenTag]) -> None:
    """구두점과 절 연결 등위접속사(`cc`)를 제외한 잔여 미할당 토큰에 인접 역할을 보완합니다."""
    for token in doc:
        if (
            token.i in token_tags
            or token.dep_ in _PUNCTUATION_DEPS
            or token.dep_ == "cc"
            or token.is_space
        ):
            continue
        if token.head.i in token_tags:
            token_tags[token.i] = token_tags[token.head.i]
        else:
            token_tags[token.i] = _TokenTag(
                role=ChunkRole.MODIFIER,
                label="수식",
                parenthesized=True,
            )


def _merge_tagged_tokens_into_chunks(
    *,
    doc: Doc,
    token_tags: dict[int, _TokenTag],
) -> tuple[ChunkToken, ...]:
    """연속된 동일 역할 토큰을 하나의 `ChunkToken`으로 병합합니다."""
    chunks: list[ChunkToken] = []
    current_tag: _TokenTag | None = None
    span_start: int | None = None
    span_end: int | None = None

    for token in doc:
        tag = token_tags.get(token.i)
        if tag is None:
            # 쉼표가 같은 수식어구 내부에 있을 때만 스팬을 유지하고, 문장 말미 구두점은 끊어냄
            if token.text == "," and current_tag is not None:
                continue
            if current_tag is not None and span_start is not None and span_end is not None:
                chunks.append(
                    ChunkToken(
                        start_index=span_start,
                        end_index=span_end,
                        role=current_tag.role,
                        label=current_tag.label,
                        parenthesized=current_tag.parenthesized,
                    )
                )
                current_tag = None
                span_start = None
                span_end = None
            continue

        token_start = token.idx
        token_end = token.idx + len(token.text)
        if current_tag == tag and span_start is not None:
            span_end = token_end
        else:
            if current_tag is not None and span_start is not None and span_end is not None:
                chunks.append(
                    ChunkToken(
                        start_index=span_start,
                        end_index=span_end,
                        role=current_tag.role,
                        label=current_tag.label,
                        parenthesized=current_tag.parenthesized,
                    )
                )
            current_tag = tag
            span_start = token_start
            span_end = token_end

    if current_tag is not None and span_start is not None and span_end is not None:
        chunks.append(
            ChunkToken(
                start_index=span_start,
                end_index=span_end,
                role=current_tag.role,
                label=current_tag.label,
                parenthesized=current_tag.parenthesized,
            )
        )

    return tuple(chunks)


def _resolve_verb_label(verb: Token) -> str:
    """동사의 조동사·수동태·완료·진행 결합 상태에 따른 세부 라벨을 결정합니다."""
    children = list(verb.children)
    has_passive = any(child.dep_ == "auxpass" for child in children)
    has_modal = any(child.tag_ == "MD" for child in children)
    has_perfect = any(
        child.dep_ == "aux" and child.lemma_.lower() == "have" for child in children
    )
    has_progressive = any(
        child.dep_ == "aux" and child.lemma_.lower() == "be" for child in children
    )

    if has_passive:
        return "V(수동)"
    if has_modal and has_perfect:
        return "V(조동사·완료)"
    if has_modal:
        return "V(조동사)"
    if has_perfect:
        return "V(완료)"
    if has_progressive:
        return "V(진행)"
    return "V"


def _resolve_subject_label(subject: Token) -> str:
    """주어 토큰의 의존 라벨에 따른 세부 라벨을 결정합니다."""
    if subject.dep_ == "expl":
        return "가주어" if subject.lower_ == "it" else "유도부사"
    if subject.dep_ in {"csubj", "csubjpass"}:
        return "주어절"
    return "S"


def _resolve_modifier_label(modifier: Token) -> str:
    """수식어 토큰의 의존 라벨에 따른 한국어 세부 문법 라벨을 결정합니다."""
    dep = modifier.dep_
    if dep == "relcl":
        return "수식(관계절)"
    if dep == "agent":
        return "수식(행위자)"
    if dep == "prep":
        return "수식(전치사구)"
    if dep == "acl":
        return "수식(분사)"
    if dep == "advcl":
        marks = {
            child.lower_ for child in modifier.children if child.dep_ == "mark"
        }
        if marks & _CONDITIONAL_MARKS:
            return "수식(조건절)"
        if not marks and modifier.tag_ in {"VBG", "VBN"}:
            return "수식(분사구문)"
        return "수식(부사절)"
    if dep in {"advmod", "npadvmod"}:
        return "수식(부사)"
    return "수식"


def _has_anticipatory_it(root: Token) -> bool:
    """`It is important to ...` / `It seems that ...` 형태의 가주어-진주어 구문인지 판별합니다."""
    children = list(root.children)
    has_it_subject = any(
        child.dep_ in {"expl", "nsubj"} and child.lower_ == "it" for child in children
    )
    if not has_it_subject:
        return False
    if any(child.dep_ in {"xcomp", "ccomp"} for child in children):
        return True
    return any(
        child.dep_ in {"acomp", "attr"}
        and any(grandchild.dep_ in {"xcomp", "ccomp"} for grandchild in child.children)
        for child in children
    )
