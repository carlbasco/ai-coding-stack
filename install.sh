#!/usr/bin/env bash
set -euo pipefail

# ai-coding-stack installer
# Reads stack.conf, copies custom skills from this repo, and fetches curated
# skills from pinned upstream commits into your IDE's global skills directory.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_FILE="$SCRIPT_DIR/stack.conf"

TARGET="antigravity"
DRY_RUN=false
CUSTOM_ONLY=false
INCLUDE_OPTIONAL=false
MANIFEST_NAME=".ai-coding-stack.json"

usage() {
  cat <<EOF
Usage: ./install.sh [options]

Options:
  --target <ide>      Target IDE skills directory (also accepts --target=<ide>):
                        antigravity  -> ~/.gemini/config/skills  (default)
                        claude       -> ~/.claude/skills
                        cursor       -> ~/.cursor/skills
                        codex        -> ~/.agents/skills
  --custom-only       Install only custom skills from this repo (skip upstream fetch)
  --include-optional  Also install skills that overlap the target IDE's built-ins
  --dry-run           Print planned actions without writing any files
  -h, --help          Show this help message

Existing skills with the same name that were not installed by ai-coding-stack
are moved to <ide dir>/.ai-coding-stack-backups/<timestamp>/ instead of deleted.
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --target)
      if [[ $# -lt 2 ]]; then
        echo "Error: missing value for --target" >&2
        usage
        exit 1
      fi
      TARGET="$2"
      shift 2
      ;;
    --target=*)
      TARGET="${1#*=}"
      shift
      ;;
    --custom-only)
      CUSTOM_ONLY=true
      shift
      ;;
    --include-optional)
      INCLUDE_OPTIONAL=true
      shift
      ;;
    --dry-run)
      DRY_RUN=true
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Error: unknown option: $1" >&2
      usage
      exit 1
      ;;
  esac
done

case "$TARGET" in
  antigravity) DEST_DIR="$HOME/.gemini/config/skills" ;;
  claude)      DEST_DIR="$HOME/.claude/skills" ;;
  cursor)      DEST_DIR="$HOME/.cursor/skills" ;;
  codex)       DEST_DIR="$HOME/.agents/skills" ;;
  *)
    echo "Error: unsupported target '$TARGET' (expected: antigravity, claude, cursor, codex)" >&2
    exit 1
    ;;
esac

if [[ ! -f "$CONFIG_FILE" ]]; then
  echo "Error: catalog file not found at $CONFIG_FILE" >&2
  exit 1
fi

# Parse stack.conf into structured arrays (Bash 3.2 compatible).
CUSTOM_SKILLS=()
REPOS=()            # "label|url|ref"
UPSTREAM_SKILLS=()  # "label|name|path"
BUILTIN_OVERLAPS=() # "target:name=builtin"

while IFS= read -r raw_line || [[ -n "$raw_line" ]]; do
  line="${raw_line%$'\r'}"
  [[ -z "$line" || "$line" == \#* ]] && continue
  IFS='|' read -r kind f1 f2 f3 <<< "$line"
  case "$kind" in
    custom)  CUSTOM_SKILLS+=("$f1") ;;
    repo)    REPOS+=("$f1|$f2|$f3") ;;
    skill)   UPSTREAM_SKILLS+=("$f1|$f2|$f3") ;;
    overlap) BUILTIN_OVERLAPS+=("$f1:$f2=$f3") ;;
    *)
      echo "Error: unknown record type '$kind' in $CONFIG_FILE" >&2
      exit 1
      ;;
  esac
done < "$CONFIG_FILE"

MANIFEST_PATH="$DEST_DIR/$MANIFEST_NAME"
TIMESTAMP="$(date -u +%Y%m%dT%H%M%SZ)"
BACKUP_DIR="$(dirname "$DEST_DIR")/.ai-coding-stack-backups/$TIMESTAMP"
TMP_DIR=""
PREV_RECORDS=()      # "name|source|ref"
OWNED_NAMES=()
INSTALLED_RECORDS=() # "name|source|ref"
MANIFEST_WRITTEN=false

# Preflight before touching anything, so a missing tool never leaves a partial install.
if ! $DRY_RUN && ! $CUSTOM_ONLY && ! command -v git >/dev/null 2>&1; then
  echo "Error: git is required to fetch upstream skills (or pass --custom-only)." >&2
  exit 1
fi

echo "Target IDE: $TARGET"
echo "Destination: $DEST_DIR"
$DRY_RUN && echo "[dry-run] No files will be written."

# Always record partial installs on failure and clean up temp dir on exit.
on_exit() {
  local status=$?
  if ! $DRY_RUN && ! $MANIFEST_WRITTEN && [[ ${#INSTALLED_RECORDS[@]} -gt 0 ]]; then
    write_manifest || true
  fi
  if [[ -n "$TMP_DIR" && -d "$TMP_DIR" ]]; then
    rm -rf "$TMP_DIR"
  fi
  exit "$status"
}
trap on_exit EXIT

# Returns 0 if a path exists on disk (including broken symlinks).
path_exists() {
  [[ -e "$1" || -L "$1" ]]
}

contains() {
  local needle="$1"
  shift
  local item
  for item in "$@"; do
    [[ "$item" == "$needle" ]] && return 0
  done
  return 1
}

ensure_tmp_dir() {
  if [[ -z "$TMP_DIR" ]]; then
    local parent
    parent="$(dirname "$DEST_DIR")"
    mkdir -p "$parent"
    TMP_DIR="$parent/.acs-tmp-$$-$TIMESTAMP"
    mkdir -p "$TMP_DIR"
  fi
}

builtin_overlap() {
  local target="$1" skill="$2" entry
  for entry in "${BUILTIN_OVERLAPS[@]+"${BUILTIN_OVERLAPS[@]}"}"; do
    if [[ "${entry%%=*}" == "$target:$skill" ]]; then
      printf '%s' "${entry#*=}"
      return 0
    fi
  done
  return 1
}

# Loads existing manifest entries into PREV_RECORDS and OWNED_NAMES using POSIX awk
# (handles both pretty-printed and compact JSON without Bash 3.2 regex quirks).
load_existing_manifest() {
  [[ -f "$MANIFEST_PATH" ]] || return 0
  local record name
  while IFS= read -r record; do
    [[ -z "$record" ]] && continue
    PREV_RECORDS+=("$record")
    name="${record%%|*}"
    OWNED_NAMES+=("$name")
  done < <(
    awk '
      function json_field(line, key,    re, s) {
        re = "\"" key "\"[[:space:]]*:[[:space:]]*\"[^\"]*\""
        if (match(line, re)) {
          s = substr(line, RSTART, RLENGTH)
          sub("^.*\"" key "\"[[:space:]]*:[[:space:]]*\"", "", s)
          sub("\"$", "", s)
          return s
        }
        return ""
      }
      {
        sub(/\r$/, "")
        n = json_field($0, "name")
        if (n != "") {
          print n "|" json_field($0, "source") "|" json_field($0, "ref")
        }
      }
    ' "$MANIFEST_PATH"
  )
}

owned_by_stack() {
  contains "$1" "${OWNED_NAMES[@]+"${OWNED_NAMES[@]}"}"
}

# Unified install pipeline for both custom and upstream skills.
install_skill() {
  local src="$1" name="$2" source_label="$3" ref="$4"
  local dst="$DEST_DIR/$name"
  local builtin

  if ! $INCLUDE_OPTIONAL && builtin="$(builtin_overlap "$TARGET" "$name")"; then
    if $DRY_RUN; then
      echo "  [dry-run] skip $name ($TARGET has built-in $builtin; pass --include-optional to install)"
    else
      echo "  [skip] $name ($TARGET has built-in $builtin; pass --include-optional to install)"
    fi
    return
  fi

  if { ! $DRY_RUN || [[ "$source_label" == "ai-coding-stack" ]]; } && [[ ! -f "$src/SKILL.md" ]]; then
    echo "Error: '$name' missing SKILL.md at $src" >&2
    exit 1
  fi

  if $DRY_RUN; then
    if path_exists "$dst" && ! owned_by_stack "$name"; then
      echo "  [dry-run] back up existing $name -> $BACKUP_DIR/$name"
    fi
    echo "  [dry-run] install $name -> $dst"
    return
  fi

  ensure_tmp_dir
  local staged="$TMP_DIR/stage/$name"
  mkdir -p "$TMP_DIR/stage"
  cp -R "$src" "$staged"

  mkdir -p "$DEST_DIR"
  if path_exists "$dst"; then
    if owned_by_stack "$name"; then
      rm -rf "$dst"
    else
      mkdir -p "$BACKUP_DIR"
      mv "$dst" "$BACKUP_DIR/$name"
      echo "  [backup] existing $name -> $BACKUP_DIR/$name"
    fi
  fi
  mv "$staged" "$dst"
  echo "  installed $name"

  INSTALLED_RECORDS+=("$name|$source_label|$ref")
}

fetch_repo() {
  local label="$1" repo_url="$2" ref="$3"
  ensure_tmp_dir
  local dir="$TMP_DIR/src/$label"
  local log="$TMP_DIR/git-$label.log"

  if ! {
    git -c init.defaultBranch=main init --quiet "$dir" &&
      git -C "$dir" remote add origin "$repo_url" &&
      git -C "$dir" fetch --quiet --depth 1 --filter=blob:none origin "$ref" &&
      git -C "$dir" sparse-checkout set skills &&
      git -C "$dir" -c advice.detachedHead=false checkout --quiet FETCH_HEAD
  } >"$log" 2>&1; then
    cat "$log" >&2
    echo "Error: failed to fetch $label @ $ref from $repo_url" >&2
    exit 1
  fi

  local actual
  actual="$(git -C "$dir" rev-parse HEAD)"
  if [[ "$actual" != "$ref" ]]; then
    echo "Error: $label checked out $actual, expected pinned $ref" >&2
    exit 1
  fi
}

install_from_repo() {
  local label="$1" repo_url="$2" ref="$3"
  local repo_skills=() entry s_label s_name s_path
  for entry in "${UPSTREAM_SKILLS[@]+"${UPSTREAM_SKILLS[@]}"}"; do
    IFS='|' read -r s_label s_name s_path <<< "$entry"
    [[ "$s_label" == "$label" ]] && repo_skills+=("$s_name|$s_path")
  done

  echo ""
  echo "==> Fetching curated skills from $label @ ${ref:0:7} (${#repo_skills[@]})"

  local clone_dir=""
  if ! $DRY_RUN; then
    fetch_repo "$label" "$repo_url" "$ref"
    clone_dir="$TMP_DIR/src/$label"
  fi

  for entry in "${repo_skills[@]+"${repo_skills[@]}"}"; do
    IFS='|' read -r s_name s_path <<< "$entry"
    install_skill "$clone_dir/$s_path" "$s_name" "$label" "$ref"
  done
}

write_manifest() {
  local installed_names=() rec name src ref
  for rec in "${INSTALLED_RECORDS[@]+"${INSTALLED_RECORDS[@]}"}"; do
    installed_names+=("${rec%%|*}")
  done

  # Carry over prior stack-owned entries still present on disk (e.g. during --custom-only).
  local all_records=()
  for rec in "${PREV_RECORDS[@]+"${PREV_RECORDS[@]}"}"; do
    name="${rec%%|*}"
    contains "$name" "${installed_names[@]+"${installed_names[@]}"}" && continue
    path_exists "$DEST_DIR/$name" || continue
    all_records+=("$rec")
  done
  for rec in "${INSTALLED_RECORDS[@]+"${INSTALLED_RECORDS[@]}"}"; do
    all_records+=("$rec")
  done

  mkdir -p "$DEST_DIR"
  {
    echo "{"
    echo "  \"installer\": \"ai-coding-stack\","
    echo "  \"target\": \"$TARGET\","
    echo "  \"updated_at\": \"$TIMESTAMP\","
    echo "  \"skills\": ["
    local i last=$(( ${#all_records[@]} - 1 ))
    for i in "${!all_records[@]}"; do
      IFS='|' read -r name src ref <<< "${all_records[$i]}"
      if [[ $i -lt $last ]]; then
        echo "    {\"name\": \"$name\", \"source\": \"$src\", \"ref\": \"$ref\"},"
      else
        echo "    {\"name\": \"$name\", \"source\": \"$src\", \"ref\": \"$ref\"}"
      fi
    done
    echo "  ]"
    echo "}"
  } > "$MANIFEST_PATH.tmp"
  mv "$MANIFEST_PATH.tmp" "$MANIFEST_PATH"
  MANIFEST_WRITTEN=true
}

load_existing_manifest

LOCAL_REF="$(git -C "$SCRIPT_DIR" rev-parse --verify --quiet HEAD 2>/dev/null || echo "local")"

echo ""
echo "==> Installing custom skills (${#CUSTOM_SKILLS[@]})"
for skill in "${CUSTOM_SKILLS[@]+"${CUSTOM_SKILLS[@]}"}"; do
  install_skill "$SCRIPT_DIR/skills/$skill" "$skill" "ai-coding-stack" "$LOCAL_REF"
done

if ! $CUSTOM_ONLY; then
  for repo_rec in "${REPOS[@]+"${REPOS[@]}"}"; do
    IFS='|' read -r r_label r_url r_ref <<< "$repo_rec"
    install_from_repo "$r_label" "$r_url" "$r_ref"
  done
fi

if $DRY_RUN; then
  echo ""
  echo "  [dry-run] write manifest -> $MANIFEST_PATH"
else
  write_manifest
  echo ""
  echo "Manifest: $MANIFEST_PATH"
fi

CMD_PREFIX="/"
[[ "$TARGET" == "codex" ]] && CMD_PREFIX='$'

echo ""
if $CUSTOM_ONLY; then
  echo "Done (custom skills only)."
else
  echo "Done! Run ${CMD_PREFIX}stack-help in your IDE to verify, or ${CMD_PREFIX}init-agent-md inside a repo."
fi
