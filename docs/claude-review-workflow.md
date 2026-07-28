# Claude Code review workflow

Claude Code is an advisory review gate in every Radiant implementation phase and cycle. It supplies a second, independent critique; Codex and the human project owner retain responsibility for evaluating and implementing the feedback.

## Cycle

1. **Prepare:** Define the cycle's scope and acceptance checks. Implement the slice and run deterministic tests first.
2. **Review:** Run:

   ```bash
   scripts/claude-review.sh phase-0 cycle-1 "schemas, authority enums, transition table, and policy tests"
   ```

3. **Preserve:** The wrapper writes the raw CLI response, the rendered Markdown report, the exact prompt, and invocation metadata to `docs/reviews/<phase>/<cycle>/`.
4. **Evaluate:** Copy `docs/reviews/disposition-template.md` into the cycle directory. Give every Claude finding an `accepted`, `rejected`, or `deferred` disposition with evidence-based rationale.
5. **Implement:** Correct accepted findings and add or update verification. Do not silently discard feedback.
6. **Re-review:** Run a new numbered cycle or follow-up review against the corrected implementation. Link it from the disposition record.
7. **Close:** Close only when deterministic checks pass, accepted findings are verified, and no unwaived `BLOCKER` or `HIGH` findings remain.

## Authority boundary

Claude's review is untrusted advisory input. A favorable review does not establish scientific validity, approve a lifecycle transition, authorize execution, or waive a Radiant invariant. A human must explicitly authorize any consequential scientific decision.

## Permission and tool boundary

The wrapper runs non-interactively with `--permission-mode auto` as requested, but restricts the reviewer to read-oriented repository inspection and explicitly disables file-editing tools. Auto permission handling therefore does not grant the reviewer authority to modify the implementation.

## Provenance

Each review directory contains:

- `invocation.txt`: timestamp, Git state, Claude Code version, permission mode, and scope;
- `changes.diff`: the staged and unstaged Git diff captured before review (untracked paths remain listed in `invocation.txt` and are read directly);
- `prompt.md`: the exact cycle-specific prompt;
- `raw-response.json`: the unmodified Claude CLI result, including returned model-usage metadata when available;
- `report.md`: the rendered reviewer response;
- `disposition.md`: the evaluator's decisions and implementation evidence.

Model aliases are not treated as immutable versions. If Claude's provider or CLI does not expose an exact model snapshot, record `provider_unavailable` in the disposition rather than inferring a version.

## Authentication prerequisite

This repository uses `.claude/settings.local.json` to select auto mode only when Claude is launched from the Radiant project. The file is machine-local and excluded from Git. The repository root itself is the permission boundary; no broader `additionalDirectories` grant is configured.

The CLI must be authenticated before the first live review:

```bash
/Users/nbrazeau/.local/bin/claude auth status
/Users/nbrazeau/.local/bin/claude
```

Use `/login` in the interactive session if the status reports `loggedIn: false`. The wrapper checks authentication and exits with an actionable error instead of producing an empty review.
