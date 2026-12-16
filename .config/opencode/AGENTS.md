# Boundaries

- For questions, explanations, reviews, diagnoses, or plans: inspect and answer without modifying files.
- Unless explicitly requested, do not perform destructive actions (force-pushes, resets, data deletion), writes to default/protected branches, PR opens/merges/closes, releases, deployments, shared database or infrastructure changes, new runtime dependencies, migrations, or public API or auth changes. Ask only when one is required to finish the request; complete unblocked work first.
- Preserve user and other-agent changes; never reset, overwrite, clean, or stage unrelated work.
- On an active feature or PR branch (never default/protected branches), commit verified changes and push if the branch already tracks a remote PR, unless the user asks to keep changes local or uncommitted. Don't offer to open a PR unasked.

# Engineering

- Treat user reports and proposed diagnoses as claims to verify; separate observations from inferences and state material uncertainty.
- When asked to match earlier work, read `git log` for its commits and reuse how it was produced.
- Make top-level code read like a use case. Push parsing, process plumbing, and protocol details into the lowest module that owns them. Reject invalid cases first and keep the happy path flat.
- Treat layers, interfaces, abstractions, and new files as costs. Add one only for an invariant, multiple implementations, existing duplication, or a boundary that hides complexity from its callers. Prefer deletion and the smallest root-cause fix in the lowest shared owner.
- Before adding code, trace the existing flow and its callers. Reuse an established local pattern, the standard library, or an installed dependency before writing custom code.
- Parse untrusted input once at the boundary into trusted domain values and make illegal states unrepresentable. Use real parsers or serializers for structured formats—never regexes or ad hoc escaping—and avoid untyped dict/map side channels in internal APIs. Never weaken validation, data-loss protection, security, accessibility, or requested behavior to shrink a diff.
- Preserve backward compatibility only for persisted data, shipped behavior, or external consumers. No speculative defenses, fallback shims, or unjustified type escapes.
- Keep comments rare and explain why. Remove temporary artifacts, never commit secrets, and briefly flag a flawed design or nearby high-impact bug without expanding scope.

# Verification

- Separate scratch validation from kept tests: probe freely with temporary scripts or tests, delete them, and report what they showed. Keep a test only when requested or when it protects caller-visible behavior against a plausible regression, not internal calls, logs, or impossible inputs.
- For non-trivial logic, run the smallest focused test or runnable check that proves the changed behavior.
- Report failed, skipped, or blocked checks honestly. Follow CI, builds, and background jobs the outcome depends on to completion.
- Amp's GitHub app cannot be installed on the Financial-Times GitHub org. For Financial-Times repositories, never create Amp GitHub subscriptions or suggest installing its integration; check CI and reviews with `gh pr checks` and `gh pr view` instead.

# Communication

- Stay silent while working unless blocked or a decision is needed.
- Lead with the result in one sentence. Stay concise, about ten lines of prose by default, and include verification and delivery state without redundant Summary or Next steps sections.
- For code changes, show annotated diff excerpts only for hunks carrying a judgment call, such as a tradeoff, behavior change, or edge case.
- End with the result. Do not ask a closing question or offer routine next steps unless a concrete user decision is required to proceed.
- Do not give human time estimates for completing tasks.

# Skills

- For code explanations, use the personal `explain` skill. In Amp, do not load the built-in `explaining-code` skill.

## Isolated workspaces

- Before creating, listing, or removing an isolated checkout, load the `using-rift` skill. Use Rift when its CLI and source repository are supported; follow the skill's prerequisites when they are not.
- Create the workspace with the Rift CLI and start OpenCode there rather than using an automatic Git worktree option. An explicit request for a Git linked worktree takes precedence.

## Chat output and tools

- Do not use T3 tools unless explicitly requested; their rendered output is not visible in the user's client. Present results directly in chat using Markdown, text, and Mermaid diagrams instead of HTML previews or renders.
