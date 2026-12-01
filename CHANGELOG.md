# Changelog

## 0.2.2 (2026-12-02)

Coordinator discipline, five parts (protocol §10):
- **10.1 Tiered dispatch**: risk × scope × reversibility decides the channel — full ECA pipeline / single ECA agent / raw subagent / main-session direct. Downgrades cut process, never verification (gate 2 unchanged).
- **10.2 Dispatch slimming**: scope fences, anchor-based progressive disclosure, session strategy (fresh sessions for one-shot tasks, resumed sessions for iterative fixes), per-slot omission rules aligned with the dispatch template.
- **10.3 Model-tier routing (portable policy, host-bound wiring)**: three tiers by role (top reasoning for the architect's design/dissection work; strong tier for judgment roles incl. main session; budget tier for mechanical work). The published plugin ships with no model names; users wire their own via a first-run assistant (list host models → map by tier semantics → confirm). On-demand advisor tier for hard rulings, triggered via user adjudication.
- **10.4 Cost ledger**: one line per task in the knowledge root's `cost-ledger.md` (channel, agents, rejection rounds, tokens) — calibrates 10.1/10.3 with data instead of intuition; monthly review feeds the lessons library.
- **10.5 Dual-mode requirements clarification loop**: fuzzy requirements go through main-session brainstorming first; the analyst marks boundary questions as [confirm-item] or [suggest-brainstorm]; escalations converge interactively (at most one round per dispatch, merged into one session) and flow back into the clarification pack.
- New `scripts/validate.sh`: standing release-asset gate (frontmatter, version consistency, zero model names, zero machine-specific paths) — red/green tested.

## 0.2.1 (2026-12-02)

Knowledge layer, part 3 — reference-digest library:
- New protocol §9.5: dissect existing projects/software into a five-file digest (overview / module map / key decisions / patterns & pitfalls / source & license) stored under the configurable knowledge root, reusable across projects and tasks. Generation is dispatched to the architect with an embedded LeanREA-style methodology (docs before code, route by file type, slice large files, batch probes, read-only on a pre-cloned copy); filing stays with the main session.
- License guardrails on both ends: AGPL/GPL projects yield design facts only (no code copying) at generation; every consumed anchor must carry a license annotation with `source-and-license.md` as the authoritative record.
- Lifecycle conventions: lowercase-hyphen slug directories, in-place re-dissection with date/commit records, consumer-triggered refresh on major upstream versions.
- Dispatch template gains a "reference-digest anchors" slot (1–2 most relevant files + path + license annotation, progressive disclosure).

## 0.2.0 (2026-12-01)

Knowledge layer, part 2 — a seventh role and a requirements-discovery gate:
- New agent `eca:product-analyst`: requirements mining and domain clarification, producing a clarification pack (domain glossary / explicit assumptions with confidence / business rules / boundary questions ranked by impact / research-archive pointer). Web-enabled, read-only; full tier for L2 (default) and a lean three-part tier for conditional L1.
- L2 pipeline now has two user gates: gate ① confirms the clarification pack (fix understanding) before architecture; gate ② confirms the design (fixes the plan) — the confirmed assumptions and business rules become direction-locked inputs the architect must not reopen.
- Protocol §9.4: clarification packs are filed by the main session to `docs/requirements-brief.md`, consumed via anchor by the architect; research content is referenced by pointer inside the pack while the full seven-field archive is filed separately (no double-writing); research-archive file-name convention added.
- Polish: knowledge-root decline semantics tightened to per-session; agent count references updated to seven.

## 0.1.5 (2026-12-01)

Knowledge layer, part 1 (lessons library + research archives):
- New protocol §9: configurable knowledge root resolved via `ECA_KNOWLEDGE_ROOT` env var → `~/.config/eca/knowledge-root` file → ask-once on first deposit (main session only; declined roots degrade to project-local persistence for that session). No paths are baked into the plugin.
- Project lessons library (`knowledge/lessons.md`): implementer and debugger report deposit suggestions in their output protocol; the main session curates and writes entries (dedup, dated). Consumption is progressive disclosure — dispatch injects only the 1–3 most relevant one-liners plus anchors, never full files.
- Research archives: whoever researches produces a complete seven-field archive block in their report (including "what wasn't searched yet" and "follow-up triggers"); the main session files it (project `docs/research/`, or the knowledge root when cross-project value is high). Follow-up research resumes from the archive instead of repeating.
- README gains an optional knowledge-root configuration section.

## 0.1.4 (2026-11-29)

- Config-change DoD gains verification anchors, closing the last structural gap in the DoD library: effect verification (affected components pass a startup/reload smoke check or equivalent assertion under the new config) and full-suite regression under new defaults. Deliberately framed as verification evidence rather than new tests — config changes are usually behavior-equivalent and consume no test budget; no granularity qualifier added for the same reason. All six DoD categories now carry verification anchors.

## 0.1.3 (2026-11-29)

- API-change DoD gains test checkpoints, closing the last category without them: contract tests (request/response shape locked via at least one consumer-path test or equivalent assertion), full-suite regression after consumer updates, and the test-strategy granularity qualifier — structurally aligned with the other test-bearing DoD categories.
- Known open design question (deferred): the config-change DoD category still has no test checkpoint — config changes rarely warrant new tests and are covered by the mechanical-verification gate; revisit alongside a broader config-DoD review.

## 0.1.2 (2026-11-29)

Iteration driven by real-world usage feedback (direction drift between plan and implementation, oversized test suites, agents stuck without web escape hatches, rule governance):

- **Direction locking**: architect output gains an "implementation guide" (ordered approach, settled decisions with rationale, anti-paths); the dispatch template carries a direction-lock line; implementer must not re-design settled direction — disagreements escalate instead of detouring.
- **Test strategy over test sprawl**: architect now emits a four-part test strategy (layering with an explicit not-to-test list / risk-driven depth / behavior-unit granularity / size budget); implementer TDD gains granularity discipline (trivial changes exempt from red-first); test-engineer switches to risk-driven sampling with a test-budget field; DoD checklists add granularity checkpoints. Coverage is not reduced — redundant fineness is.
- **Web-search escape hatch**: architect and debugger gain WebSearch/WebFetch with strict guardrails (trigger: ≥2 falsified hypotheses or external-dependency error signatures; source priority: official docs/changelog/issues > high-star projects > blogs; sanitized queries; query counts disclosed). Implementer gains WebFetch, docs-only, with sanitized URLs and queries. Reviewer/security stay local-only by design.
- **Rules baseline & first-use alignment**: new `references/rules-baseline.md` (14 generalized engineering-governance rules + meta rules, scrubbed of machine/personal specifics); orchestration protocol §8 performs a read-only comparison against the host's own instruction rules on first use per session and proposes amendment suggestions — it never edits user files; user rules always take precedence.
- **Reviewer expansion**: checklist reorganized into an always-on group (maintainability, error handling, coupling, consistency, complexity + new: concurrency & shared state, test quality, observability, dependency discipline, expectation alignment) and a diff-triggered group (performance anti-patterns; timezone/encoding/i18n); dispatch must carry the original request text; new output field "expectation-confirmation items" — definite mismatches veto via issues, suspected gaps are flagged for user ruling; issue categories extended to all checklist blocks.
- Misc: terminology unified to "test strategy ④"; README tool tables aligned to actual frontmatter tools; model names marked as version-dependent examples; template slots for original-request text and DoD type.

## 0.1.1 (2026-09-08)

- code-reviewer: added "error-handling integrity" checklist block (swallowed exceptions / silent failures); semantic-coupling item now explicitly sweeps literal error/status codes crossing function boundaries; workflow gains a mandatory legacy-code sweep step (findings listed separately, never silently dropped).
- security-reviewer: error-handling section now checks swallowed exceptions and fake-success responses; same mandatory legacy-code sweep step.
- Both changes came out of a controlled acceptance run: v0.1.0 missed a planted bare-except defect; v0.1.1 detects it reliably (see README "Validation status").

## 0.1.0 (2026-09-07)

- Initial release: six agents, orchestration-protocol skill, `/eca` command entry.
