---
name: jira-issue
description: "Write, review, or improve Jira issues in plain simple English, free of AI-writing tells and first-person voice. Use when the user asks for a Jira ticket, Jira issue, or Jira description."
metadata:
  scope: local
---

# Jira Issues in Plain English

There is no diff attached. State the problem, the wanted outcome, and only the constraints that bound the work so any reader (dev, support, non-native speaker) grasps the ticket in 15 seconds. Naming a target capability or version floor is scope; prescribing files, functions, or step-by-step code changes belongs in the PR.

## Pick the layout first

Walk this tree before writing:

```text
How complex is the issue?
├── Single topic, ≤100 words, no separate constraints → Layout A (plain paragraphs, no headers)
└── >100 words, or 2+ surfaces/outcomes, or real constraints/blockers → Layout B (### Why / ### What / optional ### Constraints)
```

### Layout A: small issues

One or two short paragraphs, ~60–100 words total (excluding title and links). No headers: headings on a three-sentence ticket add noise without helping scan.

1. **Paragraph 1 (Why):** soft BLUF. Open with what needs attention and its practical impact in a calm, factual sentence, followed by the verified cause if known.
2. **Paragraph 2 (What):** the wanted outcome as a target state of the system. Merge into one paragraph if the whole issue is three sentences or fewer.

Example:

```markdown
The CSV export fails after the upgrade because the server changed the date format and returns error 500. Support teams cannot pull weekly billing files.

Exports should produce the previous date format again and succeed on the weekly billing query.
```

### Layout B: scoped or multi-part issues

Target 120–220 words (hard ceiling 250 unless the user explicitly asks for full detail). Put **Why** and **What** above the fold so a reader never scrolls through investigation notes to learn the goal. Use `###` headings only, in this exact order:

1. `### Why` — one short paragraph (max 3 sentences). State the problem or risk, who or what is exposed, and the verified cause if known. Never put technical inventories or environment blockers here.
2. `### What` — the wanted outcome and scope. Write one sentence for a single outcome, or a short lead-in plus flat bullets when 2+ surfaces or deliverables exist. Add one `Out of scope:` line at the end only when a reader would otherwise assume adjacent systems or follow-up work are included.
3. `### Constraints` *(optional — omit when the task has none)* — real blockers, compatibility requirements, dependencies, or environment limits that bound the work. Use a compact table when 2+ surfaces have parallel constraints, or flat bullets for single-dimension constraints. Never write multi-paragraph prose here.

Example:

```markdown
### Why

Airflow authenticates to Doppler with long-lived static service tokens across EKS bootstrap, local development, and worker pods. Nothing rotates these tokens, so a leaked token exposes its Doppler config until someone revokes it by hand.

### What

Airflow should use short-lived OIDC identities via Doppler Kubernetes Operator 1.7.0+ instead of static service tokens:

- **EKS bootstrap:** the operator should authenticate with Kubernetes ServiceAccount OIDC (three identities per cluster) instead of SSM token Secrets.
- **Runtime pods:** worker pods should use per-team identities via `eksctl-airflow-application-serviceaccount`, while the triggerer and DAG processor should share one cross-team identity. Runtime config should also drop static `AIRFLOW_VARIABLES_DOPPLER_TOKEN`.

Out of scope: `mlops` and `streaming` clusters (they share the Doppler Helm charts and keep service tokens) and local development (blocked by AWS account setup).

### Constraints

| Surface | Gaps and blockers |
| --- | --- |
| EKS operator | Provisioner has no version pin and Helm does not upgrade CRDs. `DopplerSecret`s need explicit `project` and `config`. |
| Shared charts | `mlops` and `streaming` consume the same Helm charts, so service-token mode must stay backward compatible. |
```

## Scope hygiene

A Jira description is a work contract, not an investigation notebook.

- **Link or comment raw discovery.** Link RFCs, logs, measurements, and spike notes instead of pasting them. If the user supplies raw discovery notes with no external doc, keep the description concise and suggest posting the detailed findings as a follow-up ticket comment.
- **Flag mixed tracks.** If the input combines independent work with different blockers or owners (for example, unblocked EKS work and externally blocked localdev work), keep the description focused on the primary track and suggest splitting the rest into a follow-up ticket or sub-task outside the ticket text.
- **Keep numbers selective.** Include a date, count, or measurement only when it explains scope, cause, or impact.

## Title and boilerplate rules

- **Title:** name the open work, never a finished state (a present-tense wanted state reads as already done in a backlog).
  - Bug: the current wrong behavior. Good: `Login page rejects correct passwords after the upgrade`.
  - Change: an imperative outcome verb (`Show`, `Remove`, `Move`, `Reduce`, `Migrate`) plus the result, with no code-level detail. Good: `Show task start latency on the Airflow dashboards`.
  - Wrong: `Airflow dashboards show task start latency` (reads as done). Wrong: `As a user I want to log in so that…`.
- **Headings:** never `#` or `##` (too large in Jira's narrow pane). In Layout B, use only `### Why`, `### What`, and optional `### Constraints`.
- **No PM boilerplate:** no `As a… I want… So that…`, no `Summary / Goals / Acceptance Criteria / Test Plan`, no checklists, and no Gherkin (`Given/When/Then`) unless the user explicitly asks.
- **No implementation orders in the body:** avoid step-by-step commands ("Edit `values.yaml`…", "Configure X…", "Add a flag…"). State the target state of the system instead.
- **At most one plain check sentence** inside the outcome if done is not already clear. Never repeat the outcome as acceptance criteria.

## Formatting

Use formatting only to help a reader scan. Never repeat a table or list in prose.

- Backticks for code names, paths, config keys, commands, image tags, and error codes: `workflow/lib`, `KubernetesPodOperator`, `error 500`.
- Bold in prose: at most 1–2 load-bearing facts (a key number or target), never whole sentences.
- Bold lead-ins in bullets: allowed only for concrete surface or component names in a multi-surface `### What` list (`- **EKS bootstrap:** …`). Never use generic meta-labels that restate their line (`**Impact:**`, `**Context:**`, `**Note:**`, `**Summary:**`).
- Flat bullet lists for 2+ parallel scope items or 3+ parallel facts. No nested lists.
- Compact 2- or 3-column tables for before/after numbers (2+ metrics) or constraints across 2+ surfaces.
- Code blocks only for a short log line or error message. Link full logs.

## Voice: third person, no author

A ticket outlives its author and moves between people. It speaks about the system, the people it affects, and the wanted state, never about the writer.

- No `I`, `we`, `our`, `us`, `my` anywhere (title or body).
- Make the subject the system, a component, a measurement, or the affected group: "Task pods compile…", "DAG owners wait…".
- Make three things visible: who or what is affected, why it matters (cost, delay, risk, failure), and what the wanted state gives.
- State wanted outcomes with `should` so they read as a target, not an existing fact: "Task pods should start without compiling packages." Never "Task pods start…" (reads as done), "I want…", "We should…", or "After this ticket…".
- Turn first-person estimates and tests into facts with their source: "We estimate 13 s" → "The estimated median is about 13 s." "Our test showed…" → "A local test of the prod image showed…".
- Name the owning thing instead of "our": "our image build" → "the Airflow image build".

This overrides the "use I" and "have a reaction" advice in `emil-unslop-writing`. A ticket states facts without an opinion voice.

## STE-mini

Every sentence is a full simple sentence (unlike commit subjects, Jira has no imperative-fragment shorthand):

- Active voice, simple present or simple past. Name the actor: "the scheduler drops the task", not "the task is dropped".
- Short sentences: max 25 words. Split long sentences.
- One idea per sentence.
- One term per thing. No synonyms, no idioms. Reuse the same word.
- No `-ing` clauses to carry order or cause. Write two plain sentences instead.
- Short paragraphs: one topic each, max 3 sentences.

## Slop sweep

Apply `emil-unslop-writing` in order: words, sentences, punctuation, claims. Ticket tells to strip on sight:

- Model words: leverage/utilize → use, facilitate → help, enhance → improve (or the exact change), crucial/critical → name the consequence, seamless/robust → delete, additionally → also, numerous → many, in order to → to, due to the fact that → because.
- Costume verbs: "serves as", "offers", "features" → "is", "has".
- Adverbs and intensifiers: "significantly slower" → the number; "very flaky" → the failure rate.
- Stacked hedges: one "may" at most. A measured number needs no hedge.
- Rule of three: count the real items; never pad to three.
- "Not just X, but Y": state Y.
- Trailing `-ing` conclusions: "…, ensuring reliability" → delete or give it its own sentence with evidence.
- Unsourced claims: "It is known that…", "Users report…" → name the source, link it, or cut it.
- Generic endings: "This will greatly improve the experience." → state the number or delete.
- Punctuation: no em dashes (use periods or commas), no mid-sentence colon connectors, no emojis, straight quotes.

## Verify

Run this checklist silently when writing; output only the ticket text (plus a one-line split or comment note outside the ticket only when Scope hygiene triggers). When reviewing an existing ticket, report only the broken rules with a corrected version.

1. Title names open work (bug behavior or imperative outcome, never a done state).
2. Correct layout picked: Layout A (≤100 words, 1 topic, no headers) or Layout B (`### Why` → `### What` → optional `### Constraints`, ≤250 words).
3. Why and What sit above the fold; constraints never precede What.
4. Who/what is affected, why it matters, and the wanted state (`should`) are clear without reading the title.
5. No `I`/`we`/`our`/`us`/`my`, no step-by-step code orders, no PM boilerplate, no `#`/`##`.
6. Formatting aids scanning (backticks, ≤2 bold facts in prose, concrete surface labels only, flat lists, compact tables, no prose repeating tables).
7. STE-mini sentences (≤25 words, active voice, ≤3 sentences/paragraph) and slop sweep clean (no model words, no em dashes).
8. Real newlines, no literal `\n`, one line per paragraph (no hard wraps).

Final test: which sentence would make a reader suspect a model wrote it? Fix it.

## Posting mechanics

Jira text is pasted or posted as-is. Use real newlines, never `\n` escapes (`"para1\n\npara2"` renders as visible `\n\n`). Keep each paragraph on a single unwrapped line because Jira reflows text itself. Use only the Markdown from the Formatting section plus `###` headings in Layout B; put a blank line around every heading, paragraph, list, and table.
