# Folddown Design

## Purpose

Folddown is a structured-document layer over Markdown. It keeps a single
canonical source while producing deterministic views for readers with different
knowledge, roles, goals, locales, and evidence requirements.

The word "fold down" describes projection: a rich source is reduced to the
smallest view that is useful for a specific reader. It does not mean lossy
summarization. Omitted material remains in the canonical source and is recorded
in the render manifest.

Folddown is not a formal-methods prover, a replacement for a domain model, or
an LLM document generator. It is the document representation and projection
layer that can link to those systems.

## Source Of Truth

The source document is ordinary, readable Markdown plus Folddown annotations.
Markdown remains the baseline transport format, so editors, code review, diffs,
and plain renderers continue to work.

The canonical document owns:

- stable node identifiers;
- relationships such as prerequisites, alternatives, and evidence links;
- localized content variants and explicit fallback policy;
- content classification such as concept, procedure, reference, or evidence;
- declared visibility constraints.

Formal claims stay in their formal authority, for example Lean, TLA+, Dafny, or
dspec. A Folddown node can cite an immutable evidence reference, but Folddown
does not reinterpret or prove the claim.

## Core Invariants

1. **Canonical preservation**: rendering never mutates canonical source.
2. **Determinism**: identical source digest, profile, and renderer version
   produce byte-identical output and manifest.
3. **Traceability**: every emitted block has a node id and source span; every
   omitted annotated block has a recorded reason.
4. **Explicit fallback**: locale and evidence fallback are data, never an
   implicit LLM decision.
5. **Profile separation**: parsing does not know a reader; selection does not
   reparse Markdown; rendering does not change selection.
6. **Portable baseline**: removing Folddown annotations leaves useful Markdown.

These invariants make source-to-document drift inspectable in CI. A renderer
can compare prior and current manifests to distinguish a source change, a
profile change, and a renderer change.

## Reader Profile

The eventual core representation is deliberately small:

```text
ReaderProfile {
  locale: Locale,
  roles: Set[Role],
  known: Set[ConceptId],
  goals: Set[GoalId],
  evidence_mode: EvidenceMode,
}
```

Named presets such as `beginner`, `typescript-programmer`, `rust-programmer`,
`domain-expert`, and `llm-strict` are documents or configuration layered over
this model. They are not hard-coded audiences. This permits localized and
domain-specific profiles without making the core taxonomy English-centric.

## Proposed Annotation Surface

The first syntax prototype will use HTML comments around normal Markdown. They
are portable through CommonMark renderers, invisible in rendered baseline
documents, and do not require a new Markdown dialect.

```markdown
<!-- folddown:begin
id: auth.mfa.recovery-codes
kind: procedure
requires: [auth.mfa]
roles: [operator]
locale: ja
-->

## Recovery codes

Store recovery codes outside the primary authenticator.

<!-- folddown:end -->
```

The exact metadata grammar is intentionally not fixed in this scaffold. The
parser must reject duplicate ids, unmatched boundaries, unknown schema versions,
and invalid relationship references with source spans. The content inside a
block is standard Markdown and is parsed by `mizchi/markdown`.

Unannotated Markdown is always visible. Annotations only supply structure and
selection metadata; they do not change Markdown semantics.

## Pipeline

```text
canonical Markdown
  -> Markdown parse and normalization (mizchi/markdown)
  -> Folddown annotation scan and validation
  -> structured intermediate representation
  -> pure profile selector
  -> Markdown / HTML renderer
  -> output plus render manifest
```

The render manifest contains the canonical source digest, profile digest,
renderer version, selected node ids, omitted node ids and reasons, locale
fallbacks, and evidence references. It is the contract used by CI and later
drift detectors.

## Internationalization

Node identity is locale-independent. Localized variants share the same node id
and declare their locale. Selection chooses an exact locale first, then an
author-declared fallback chain. If no allowed variant exists, the manifest must
record the missing translation; it must not fabricate one.

Machine translation and LLM rewriting may prepare a candidate variant, but that
candidate becomes canonical only after it is stored as an explicit node variant
and passes the same validation as authored content.

## LLM Boundary

LLMs are useful for three bounded tasks:

- proposing an annotation or content change from a natural-language request;
- answering questions by citing selected node ids and evidence references;
- reviewing intent, formal claims, implementation, and rendered documents for
  drift.

They must emit a structured patch proposal, a list of referenced node ids, and
their evidence. The deterministic parser, selector, and renderer remain the
authority for accepted documents.

## Package Layout

The root MoonBit package is the public facade. The intended internal split is:

```text
syntax/       annotation scanner, diagnostics, and source spans
model/        canonical document and reader-profile data types
select/       pure visibility and prerequisite selection
render/       Markdown and later HTML renderers
manifest/     deterministic render provenance
cli/          file I/O, configuration loading, and commands
adapters/     optional dspec and LLM integrations
```

The scaffold begins with a Markdown bridge only. It keeps an external parser
dependency behind `normalize_markdown` before exposing Folddown-specific types.

## Delivery Phases

1. **Markdown bridge**: normalize with `mizchi/markdown`; establish test and
   package boundaries. This scaffold implements this phase.
2. **Syntax and diagnostics**: parse comment annotations into a validated IR.
3. **Profiles and selection**: implement deterministic visibility and a JSON
   render manifest; property-test determinism and stable ids.
4. **Markdown output**: render selected nodes as portable Markdown; add
   golden fixtures for Japanese and English documents.
5. **Evidence and drift adapters**: link nodes to dspec/formal artifacts and
   compare source, manifest, and implementation evidence in CI.
6. **Reader and writer applications**: interactive progressive disclosure and
   reviewed structured editing, both backed by the same canonical model.

## Development Dependency

Folddown declares a registry dependency on `mizchi/markdown@0.6.5`. Until that
version is published, `moon.work` resolves it to the sibling checkout at
`../markdown.mbt`. CI pins that checkout to
`cafa41ad327acc124407fd80cafff97ac88bb854`. This is a prototype-only workspace
constraint. Before a public Folddown release, publish that Markdown version and
remove `moon.work`.
