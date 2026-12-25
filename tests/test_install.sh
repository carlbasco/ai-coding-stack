#!/usr/bin/env bash
set -euo pipefail

# Smoke tests for install.sh against an isolated temporary HOME.
# Runs offline using --custom-only and verifies filesystem & manifest invariants.

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
INSTALLER="$REPO_DIR/install.sh"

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
assert_true "java.md reference installed" test -f "$SKILLS_DIR/best-code-practices/references/java.md"
assert_eq "5 entries in manifest" "5" "$(grep -c '"name":' "$MANIFEST")"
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

echo "==> 6. Manifest carry-over keeps present upstream skills and prunes deleted ghosts"
H6="$TEST_ROOT/h6"
mkdir -p "$H6/.gemini/config/skills/how"
cat > "$H6/.gemini/config/skills/.ai-coding-stack.json" <<'EOF'
{
  "installer": "ai-coding-stack",
  "target": "antigravity",
  "updated_at": "20260101T000000Z",
  "skills": [
    {"name":"how","source":"pstack","ref":"abc1234"},
    {"name":"deleted-ghost","source":"pstack","ref":"abc1234"}
  ]
}
EOF
HOME="$H6" "$INSTALLER" --custom-only >/dev/null
assert_true "present upstream skill carried over (compact JSON)" grep -q '"name": "how"' "$H6/.gemini/config/skills/.ai-coding-stack.json"
assert_true "deleted ghost pruned from manifest" bash -c "! grep -q 'deleted-ghost' '$H6/.gemini/config/skills/.ai-coding-stack.json'"

echo "==> 7. Corrupt/empty manifest degrades gracefully"
H7="$TEST_ROOT/h7"
mkdir -p "$H7/.gemini/config/skills"
echo "{not valid json" > "$H7/.gemini/config/skills/.ai-coding-stack.json"
HOME="$H7" "$INSTALLER" --custom-only >/dev/null
assert_eq "manifest rewritten cleanly" "5" "$(grep -c '"name":' "$H7/.gemini/config/skills/.ai-coding-stack.json")"

echo "==> 8. --target=codex syntax and Codex \$ command prefix"
H8="$TEST_ROOT/h8"
mkdir -p "$H8"
OUT="$(HOME="$H8" "$INSTALLER" --target=codex --dry-run)"
assert_true "codex destination path" bash -c "echo \"\$1\" | grep -q '\.agents/skills'" _ "$OUT"
assert_true "codex \$stack-help hint" bash -c "echo \"\$1\" | grep -q '\$stack-help'" _ "$OUT"

echo ""
echo "Results: $PASS passed, $FAIL failed"
[[ $FAIL -eq 0 ]]
