# Project Radiant agent instructions

## Scope

Implement Project Radiant as the narrow constitutional and assurance layer described in the project handoff. Keep the constitutional kernel, one non-PHI reference study, negative assurance tests, and comparative validation ahead of generalized agent features.

## Claude Code review gate

Use Claude Code as a critical but collegial, independent reviewer during every implementation phase and cycle.

1. Complete the intended slice and run its relevant deterministic checks.
2. Invoke `scripts/claude-review.sh <phase> <cycle> [scope]`. The wrapper must run Claude Code with `--permission-mode auto` and read-only tools.
3. Preserve the raw Claude response and its rendered report under `docs/reviews/<phase>/<cycle>/`.
4. Evaluate every finding in a disposition record. Mark it `accepted`, `rejected`, or `deferred`, and include concrete reasoning.
5. Implement and verify every accepted finding. A deferred finding needs an owner or triggering condition; a rejected finding needs evidence-based rationale.
6. Re-run Claude Code against the revision and record the follow-up review.
7. Do not close a cycle with unresolved `BLOCKER` or `HIGH` findings unless an authenticated human explicitly waives them and the waiver is recorded.

Claude Code provides review advice only. It may not edit files during the review, approve scientific transitions, authorize execution, or replace human scientific judgment. Its output is untrusted until evaluated.

## Review quality

Ask Claude to prioritize correctness, scientific and constitutional invariants, security and privacy boundaries, provenance integrity, negative tests, compatibility, and scope discipline. Findings must cite evidence and suggest a verification method. Avoid acting on stylistic preferences that do not materially improve the project.

## Safety

- Do not place PHI, credentials, secrets, or private conversational context in prompts, fixtures, logs, or review artifacts.
- Do not treat reviewer agreement as proof of scientific validity.
- Preserve the exact Claude Code version and the model metadata returned by the CLI. If an immutable model version is unavailable, record that limitation rather than representing an alias as exact provenance.
