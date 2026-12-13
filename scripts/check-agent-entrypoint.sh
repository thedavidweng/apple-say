#!/usr/bin/env bash
set -euo pipefail

root=${1:-.}
paths=$(mktemp)
trap 'rm -f "$paths"' EXIT
git -C "$root" ls-files --cached -z > "$paths"
entry=$(git -C "$root" ls-files --stage -- AGENTS.md)
regular_entry=$'^100(644|755) [0-9a-f]+ 0\tAGENTS[.]md$'

failed=0
if [[ ! "$entry" =~ $regular_entry || ! -f "$root/AGENTS.md" || -L "$root/AGENTS.md" ]]; then
  printf 'FAIL: expected a tracked regular root AGENTS.md\n' >&2
  failed=1
fi

while IFS= read -r -d '' path; do
  shopt -u nocasematch
  if [[ "$path" == AGENTS.md ]]; then
    continue
  fi
  shopt -s nocasematch
  case "$path" in
    .scratch|.scratch/*|*/.scratch|*/.scratch/*)
      printf 'FAIL: local scratch must not be tracked: %s\n' "$path" >&2
      failed=1
      continue ;;
    .cursor/rules|.cursor/rules/*|*/.cursor/rules|*/.cursor/rules/*|.clinerules/*|*/.clinerules/*|.claude/rules|.claude/rules/*|*/.claude/rules|*/.claude/rules/*)
      printf 'FAIL: competing agent rules: %s\n' "$path" >&2
      failed=1
      continue ;;
  esac
  case "${path##*/}" in
    AGENTS.md|AGENTS.override.md|CLAUDE.md|CLAUDE.local.md|GEMINI.md|.cursorrules|.windsurfrules|.clinerules)
      printf 'FAIL: competing agent instructions: %s\n' "$path" >&2
      failed=1 ;;
  esac
done < "$paths"
exit "$failed"
