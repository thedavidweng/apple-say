#!/usr/bin/env bash
set -euo pipefail

check=$(dirname "$0")/check-agent-entrypoint.sh
fixture=$(mktemp -d)
trap 'rm -rf "$fixture"' EXIT
git -C "$fixture" init -q

expect_failure() {
  local expected=$1 result status=0
  result=$(bash "$check" "$fixture" 2>&1) || status=$?
  if [[ "$status" != 1 || "$result" != *"$expected"* ]]; then
    printf 'Expected policy failure mentioning %s, got exit %s: %s\n' "$expected" "$status" "$result" >&2
    exit 1
  fi
}

printf '# fixture\n' > "$fixture/AGENTS.md"
expect_failure 'tracked regular root AGENTS.md'
git -C "$fixture" add -f AGENTS.md
printf '.scratch/\n' > "$fixture/.gitignore"

for path in '.scratch/audit.md' 'nested/.scratch/audit.md' '.Scratch/audit.md' \
  'nested dir/AGENTS.md' 'Sources/agents.md' 'AGENTS.override.md' 'CLAUDE.md' \
  'CLAUDE.local.md' 'nested/GEMINI.md' '.cursorrules' 'nested/.windsurfrules' \
  'nested/.cursor/rules/example.mdc' '.clinerules/example.md' '.claude/rules' \
  '.claude/rules/testing.md' '.claude/rules/deep/testing.md' 'nested/.claude/rules/example.md'; do
  mkdir -p "$fixture/$(dirname "$path")"
  printf 'fixture\n' > "$fixture/$path"
  bash "$check" "$fixture"
  git -C "$fixture" add -f -- "$path"
  expect_failure "$path"
  git -C "$fixture" rm -fq -- "$path"
done

blob=$(printf 'reference.md' | git -C "$fixture" hash-object -w --stdin)
git -C "$fixture" update-index --cacheinfo "120000,$blob,AGENTS.md"
expect_failure 'tracked regular root AGENTS.md'
printf 'Agent entrypoint: 19 rejection cases passed; untracked files are ignored.\n'
