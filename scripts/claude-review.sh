#!/usr/bin/env bash

set -euo pipefail

usage() {
  echo "Usage: $0 <phase> <cycle> [review scope]" >&2
  exit 2
}

[[ $# -ge 2 && $# -le 3 ]] || usage

phase="$1"
cycle="$2"
scope="${3:-all working-tree changes and cycle artifacts}"

if [[ ! "$phase" =~ ^[a-zA-Z0-9._-]+$ || ! "$cycle" =~ ^[a-zA-Z0-9._-]+$ ]]; then
  echo "Phase and cycle may contain only letters, numbers, dots, underscores, and hyphens." >&2
  exit 2
fi

radiant_claude_bin="${RADIANT_CLAUDE_BIN:-}"
if [[ -z "$radiant_claude_bin" ]]; then
  if command -v claude >/dev/null 2>&1; then
    radiant_claude_bin="$(command -v claude)"
  elif [[ -x "/Users/nbrazeau/.local/bin/claude" ]]; then
    radiant_claude_bin="/Users/nbrazeau/.local/bin/claude"
  else
    echo "Claude Code was not found. Set RADIANT_CLAUDE_BIN to its executable path." >&2
    exit 127
  fi
fi

if [[ ! -x "$radiant_claude_bin" ]]; then
  echo "RADIANT_CLAUDE_BIN is not executable: $radiant_claude_bin" >&2
  exit 126
fi

auth_status="$("$radiant_claude_bin" auth status 2>&1 || true)"
if [[ "$auth_status" != *'"loggedIn": true'* ]]; then
  echo "Claude Code is installed but not authenticated." >&2
  echo "$auth_status" >&2
  echo "Start an interactive session with '$radiant_claude_bin' and run /login, then retry." >&2
  exit 3
fi

repo_root="$(git rev-parse --show-toplevel 2>/dev/null)" || {
  echo "Run this command from inside the Project Radiant Git repository." >&2
  exit 2
}

review_dir="$repo_root/docs/reviews/$phase/$cycle"
if [[ -e "$review_dir/raw-response.json" || -e "$review_dir/report.md" ]]; then
  echo "Review artifacts already exist in $review_dir; use a new cycle identifier." >&2
  exit 4
fi
mkdir -p "$review_dir"

timestamp="$(date -u +'%Y-%m-%dT%H:%M:%SZ')"
claude_version="$("$radiant_claude_bin" --version)"
if git_head="$(git rev-parse --verify HEAD 2>/dev/null)"; then
  :
else
  git_head="UNBORN"
fi
git_status="$(git status --short --branch)"

prompt_file="$review_dir/prompt.md"
invocation_file="$review_dir/invocation.txt"
changes_file="$review_dir/changes.diff"
raw_file="$review_dir/raw-response.json"
report_file="$review_dir/report.md"

git diff --no-ext-diff --cached > "$changes_file"
git diff --no-ext-diff >> "$changes_file"

{
  echo "# Project Radiant review request"
  echo
  echo "Review phase: $phase"
  echo "Review cycle: $cycle"
  echo "Review scope: $scope"
  echo
  echo "Act as the critical but collegial, feedback-only reviewer defined in CLAUDE.md."
  echo "Inspect the working tree, tests, documentation, invocation.txt, and changes.diff."
  echo "Paths marked untracked in invocation.txt are not present in changes.diff; read them directly."
  echo "Do not modify any file or Git state."
  echo
  echo "Return a Markdown report with these sections:"
  echo "1. Recommendation: READY, REVISE, or HUMAN DECISION REQUIRED."
  echo "2. Findings: stable ID, severity, evidence, impact, smallest correction, and verification."
  echo "3. Missing tests or acceptance evidence."
  echo "4. Questions and assumptions."
  echo "5. Residual risks, including risks that cannot be settled by code review."
  echo
  echo "Report every BLOCKER and HIGH issue. Include MEDIUM or LOW issues only when material."
  echo "Do not equate provenance, test success, or reviewer agreement with scientific validity."
} > "$prompt_file"

{
  echo "timestamp=$timestamp"
  echo "phase=$phase"
  echo "cycle=$cycle"
  echo "scope=$scope"
  echo "repository=$repo_root"
  echo "git_head=$git_head"
  echo "claude_code_version=$claude_version"
  echo "permission_mode=auto"
  echo "editing_tools=disabled"
  echo "git_status_begin"
  echo "$git_status"
  echo "git_status_end"
} > "$invocation_file"

if ! "$radiant_claude_bin" \
  --print \
  --permission-mode auto \
  --output-format json \
  --tools "Read,Grep,Glob" \
  --disallowed-tools "Bash,Edit,Write,NotebookEdit" \
  "$(<"$prompt_file")" > "$raw_file"; then
  echo "Claude Code review failed. The raw response, if any, is at $raw_file." >&2
  exit 5
fi

if command -v jq >/dev/null 2>&1; then
  jq -r '.result // empty' "$raw_file" > "$report_file"
else
  echo "jq is required to render report.md; raw response preserved at $raw_file." >&2
  exit 6
fi

if [[ ! -s "$report_file" ]]; then
  echo "Claude Code returned no review text. Inspect $raw_file." >&2
  exit 7
fi

echo "Claude review completed."
echo "Report: $report_file"
echo "Raw response: $raw_file"
echo "Copy docs/reviews/disposition-template.md to $review_dir/disposition.md and evaluate every finding."
