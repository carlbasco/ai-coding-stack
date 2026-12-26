#!/usr/bin/env bash
set -euo pipefail

# Smoke tests for install.sh against an isolated temporary HOME.
# Runs offline using --custom-only and verifies filesystem & manifest invariants.

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
INSTALLER="$REPO_DIR/install.sh"
EXPECTED_CUSTOM="$(grep -c '^custom|' "$REPO_DIR/stack.conf")"

TEST_ROOT="$(mktemp -d)"
trap 'rm -rf "$TEST_ROOT"' EXIT

PASS=0
FAIL=0

assert_eq() {
  local label="$1" expected="$2" actual="$3"
  if [[ "$expected" == "$actual" ]]; then
    echo "  PASS: $label"
    PASS=$((PASS + 1))
  else
    echo "  FAIL: $label (expected '$expected', got '$actual')" >&2
    FAIL=$((FAIL + 1))
  fi
}

assert_true() {
  local label="$1"
  shift
  if "$@"; then
    echo "  PASS: $label"
    PASS=$((PASS + 1))
  else
    echo "  FAIL: $label" >&2
    FAIL=$((FAIL + 1))
  fi
}

echo "==> 1. Dry-run creates zero files or temp dirs"
H1="$TEST_ROOT/h1"
mkdir -p "$H1"
HOME="$H1" "$INSTALLER" --dry-run >/dev/null
assert_eq "no files created in HOME" "0" "$(find "$H1" -mindepth 1 | wc -l | tr -d ' ')"

echo "==> 2. Fresh --custom-only install + manifest creation"
H2="$TEST_ROOT/h2"
mkdir -p "$H2"
HOME="$H2" "$INSTALLER" --custom-only >/dev/null
SKILLS_DIR="$H2/.gemini/config/skills"
MANIFEST="$SKILLS_DIR/.ai-coding-stack.json"
assert_true "manifest exists" test -f "$MANIFEST"
assert_true "clarify SKILL.md installed" test -f "$SKILLS_DIR/clarify/SKILL.md"
assert_true "angular-idioms SKILL.md installed" test -f "$SKILLS_DIR/angular-idioms/SKILL.md"
assert_true "setup-guardrails SKILL.md installed" test -f "$SKILLS_DIR/setup-guardrails/SKILL.md"
assert_true "setup-guardrails typescript.md installed" test -f "$SKILLS_DIR/setup-guardrails/references/languages/typescript.md"
assert_true "setup-guardrails angular.md installed" test -f "$SKILLS_DIR/setup-guardrails/references/frameworks/angular.md"
assert_eq "$EXPECTED_CUSTOM entries in manifest" "$EXPECTED_CUSTOM" "$(grep -c '"name":' "$MANIFEST")"
assert_true "no temp dirs left behind" test -z "$(find "$H2/.gemini/config" -maxdepth 1 -name '.acs-tmp-*')"

echo "==> 3. Idempotent re-run replaces owned skills without backups"
HOME="$H2" "$INSTALLER" --custom-only >/dev/null
assert_true "no backup dir created on re-run" test ! -d "$H2/.gemini/config/.ai-coding-stack-backups"

echo "==> 4. Unowned collision is backed up, not deleted"
H4="$TEST_ROOT/h4"
mkdir -p "$H4/.gemini/config/skills/clarify"
echo "my custom clarify" > "$H4/.gemini/config/skills/clarify/NOTES.txt"
HOME="$H4" "$INSTALLER" --custom-only >/dev/null
BACKUP_NOTE="$(find "$H4/.gemini/config/.ai-coding-stack-backups" -name NOTES.txt)"
assert_true "unowned skill backed up" test -n "$BACKUP_NOTE"
assert_true "stack clarify installed" test -f "$H4/.gemini/config/skills/clarify/SKILL.md"

echo "==> 5. Broken symlink at destination is replaced cleanly"
H5="$TEST_ROOT/h5"
mkdir -p "$H5/.gemini/config/skills"
ln -s "/nonexistent/target/clarify" "$H5/.gemini/config/skills/clarify"
HOME="$H5" "$INSTALLER" --custom-only >/dev/null
assert_true "broken symlink replaced with real skill" test -f "$H5/.gemini/config/skills/clarify/SKILL.md"

echo "==> 6. Manifest carry-over keeps present upstream skills (compact + pretty JSON) and prunes ghosts"
H6="$TEST_ROOT/h6"
mkdir -p "$H6/.gemini/config/skills/how" "$H6/.gemini/config/skills/why"
cat > "$H6/.gemini/config/skills/.ai-coding-stack.json" <<'EOF'
{
  "installer": "ai-coding-stack",
  "target": "antigravity",
  "updated_at": "20260101T000000Z",
  "skills": [
    {"name":"how","source":"pstack","ref":"abc1234"},
    {
      "name": "why",
      "source": "pstack",
      "ref": "def5678"
    },
    {"name":"deleted-ghost","source":"pstack","ref":"abc1234"}
  ]
}
EOF
HOME="$H6" "$INSTALLER" --custom-only >/dev/null
H6_MANIFEST="$H6/.gemini/config/skills/.ai-coding-stack.json"
assert_true "present upstream skill carried over (compact JSON)" grep -q '"name": "how", "source": "pstack", "ref": "abc1234"' "$H6_MANIFEST"
assert_true "present upstream skill carried over (pretty-printed JSON)" grep -q '"name": "why", "source": "pstack", "ref": "def5678"' "$H6_MANIFEST"
assert_true "deleted ghost pruned from manifest" bash -c '! grep -q "deleted-ghost" "$1"' _ "$H6_MANIFEST"

echo "==> 7. Corrupt/empty manifest degrades gracefully"
H7="$TEST_ROOT/h7"
mkdir -p "$H7/.gemini/config/skills"
echo "{not valid json" > "$H7/.gemini/config/skills/.ai-coding-stack.json"
HOME="$H7" "$INSTALLER" --custom-only >/dev/null
assert_eq "manifest rewritten cleanly" "$EXPECTED_CUSTOM" "$(grep -c '"name":' "$H7/.gemini/config/skills/.ai-coding-stack.json")"

echo "==> 8. --target=codex syntax and dry-run completion message"
H8="$TEST_ROOT/h8"
mkdir -p "$H8"
OUT="$(HOME="$H8" "$INSTALLER" --target=codex --dry-run)"
assert_true "codex destination path" bash -c 'echo "$1" | grep -q "\.agents/skills"' _ "$OUT"
assert_true "dry-run prints dry-run completion" bash -c 'echo "$1" | grep -q "Dry run complete"' _ "$OUT"

echo "==> 9. Spaces in HOME path work cleanly"
H9="$TEST_ROOT/home with spaces"
mkdir -p "$H9"
HOME="$H9" "$INSTALLER" --custom-only >/dev/null
assert_true "manifest created under path with spaces" test -f "$H9/.gemini/config/skills/.ai-coding-stack.json"
assert_eq "all custom skills installed under path with spaces" "$EXPECTED_CUSTOM" "$(grep -c '"name":' "$H9/.gemini/config/skills/.ai-coding-stack.json")"

echo "==> 10. Stale removed stack skills: warn by default, --prune backs up, --prune=delete removes"
H10="$TEST_ROOT/h10"
mkdir -p "$H10/.gemini/config/skills/old-removed"
echo "old" > "$H10/.gemini/config/skills/old-removed/SKILL.md"
cat > "$H10/.gemini/config/skills/.ai-coding-stack.json" <<'EOF'
{
  "installer": "ai-coding-stack",
  "target": "antigravity",
  "updated_at": "20260101T000000Z",
  "skills": [
    {"name": "old-removed", "source": "ai-coding-stack", "ref": "abc1234"}
  ]
}
EOF
WARN_OUT="$(HOME="$H10" "$INSTALLER" --custom-only 2>&1 >/dev/null)"
assert_true "warns about removed stack skill" bash -c 'echo "$1" | grep -q "old-removed"' _ "$WARN_OUT"
assert_true "keeps removed skill on disk without --prune" test -d "$H10/.gemini/config/skills/old-removed"
HOME="$H10" "$INSTALLER" --custom-only --prune >/dev/null
assert_true "--prune removes skill from skills dir" test ! -e "$H10/.gemini/config/skills/old-removed"
assert_true "--prune moves skill into backups dir" test -n "$(find "$H10/.gemini/config/.ai-coding-stack-backups" -name SKILL.md)"
assert_true "--prune drops skill from manifest" bash -c '! grep -q "old-removed" "$1"' _ "$H10/.gemini/config/skills/.ai-coding-stack.json"

H11="$TEST_ROOT/h11"
mkdir -p "$H11/.gemini/config/skills/old-removed"
echo "old" > "$H11/.gemini/config/skills/old-removed/SKILL.md"
cat > "$H11/.gemini/config/skills/.ai-coding-stack.json" <<'EOF'
{
  "installer": "ai-coding-stack",
  "target": "antigravity",
  "updated_at": "20260101T000000Z",
  "skills": [
    {"name": "old-removed", "source": "ai-coding-stack", "ref": "abc1234"}
  ]
}
EOF
HOME="$H11" "$INSTALLER" --custom-only --prune=delete >/dev/null
assert_true "--prune=delete removes skill from skills dir" test ! -e "$H11/.gemini/config/skills/old-removed"
assert_true "--prune=delete creates no backup dir" test ! -d "$H11/.gemini/config/.ai-coding-stack-backups"
assert_true "--prune=delete drops skill from manifest" bash -c '! grep -q "old-removed" "$1"' _ "$H11/.gemini/config/skills/.ai-coding-stack.json"

echo ""
echo "Results: $PASS passed, $FAIL failed"
[[ $FAIL -eq 0 ]]
