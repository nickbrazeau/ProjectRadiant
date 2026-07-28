# Claude review disposition

## Review identity

- Phase:
- Cycle:
- Review timestamp:
- Raw response:
- Claude Code version:
- Provider:
- Model name returned by CLI:
- Model snapshot/release ID:
- Version resolution status: `exact | provider_unavailable | mutable_alias_only`
- Evaluator:
- Evaluation timestamp:

## Cycle decision

- Decision: `revise | ready | human-waiver-required`
- Deterministic checks:
- Follow-up review:
- Residual risk:

## Finding dispositions

| Finding ID | Severity | Disposition | Evaluation rationale | Implementation or verification evidence | Status |
|---|---|---|---|---|---|
| Example-001 | HIGH | accepted | The cited path bypasses the required transition guard. | Added negative test and guard in commit/diff reference. | verified |

Allowed dispositions are `accepted`, `rejected`, and `deferred`. Allowed statuses are `open`, `implemented`, `verified`, `waived`, and `closed`.

Every rejected finding needs evidence-based rationale. Every deferred finding needs an owner or triggering condition. Every accepted finding must reach `verified` before cycle closure.

## Human waiver

Use only when an authenticated human explicitly accepts an unresolved `BLOCKER` or `HIGH` risk.

- Finding ID:
- Human decision record:
- Scope and duration:
- Rationale:
- Compensating control:
