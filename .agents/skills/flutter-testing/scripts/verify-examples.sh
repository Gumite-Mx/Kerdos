#!/usr/bin/env bash
set -Eeuo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
ROOT_DIR="$(cd -- "$SCRIPT_DIR/.." && pwd -P)"
SKILL_FILE="$ROOT_DIR/SKILL.md"

# ---- Configuration ----
DRY_RUN="${DRY_RUN:-false}"
VERBOSE="${VERBOSE:-false}"

# ---- Logging ----
log_info()  { echo "[$(date +'%H:%M:%S')] INFO: $*" >&2; }
log_warn()  { echo "[$(date +'%H:%M:%S')] WARN: $*" >&2; }
log_error() { echo "[$(date +'%H:%M:%S')] ERROR: $*" >&2; exit 1; }
log_debug() { [[ "$VERBOSE" == "true" ]] && echo "[$(date +'%H:%M:%S')] DEBUG: $*" >&2; }

# ---- Error handling ----
cleanup() {
  log_debug "Cleaning up temporary resources"
}

trap 'log_error "Unexpected failure at line $LINENO"' ERR
trap cleanup EXIT

# ---- Dependency check ----
check_dependencies() {
  local -ra cmds=("rg")
  local -a missing=()

  for cmd in "${cmds[@]}"; do
    if ! command -v "$cmd" &>/dev/null; then
      missing+=("$cmd")
    fi
  done

  [[ ${#missing[@]} -eq 0 ]] || {
    log_error "Missing required commands: ${missing[*]}"
  }
}

# ---- Dry-run helper ----
run_or_dry() {
  log_debug "Running: $*"
  if [[ "$DRY_RUN" == "true" ]]; then
    echo "[DRY-RUN] Would execute: $*" >&2
    return 0
  fi
  "$@"
}

# ---- Frontmatter validation (bash-native, no Ruby) ----
parse_frontmatter_field() {
  local file="$1" field="$2"
  sed -n '/^---$/,/^---$/p' "$file" \
    | sed -n "/^${field}:/p" \
    | sed "s/^${field}:[[:space:]]*//; s/^['\"]//; s/['\"]$//" \
    | head -1 \
    | xargs
}

validate_frontmatter() {
  local file="$1"

  [[ "$(head -1 "$file")" == "---" ]] || log_error "SKILL.md must start with YAML frontmatter"

  local name
  local description
  name=$(parse_frontmatter_field "$file" "name")
  description=$(parse_frontmatter_field "$file" "description")

  [[ -n "$name" ]] || log_error "Missing frontmatter name"
  [[ -n "$description" ]] || log_error "Missing frontmatter description"

  local expected
  expected=$(basename "$(dirname "$file")")
  [[ "$name" == "$expected" ]] || log_error "frontmatter name '$name' does not match '$expected'"

  local -ra required_terms=("unit" "widget" "integration" "mock" "plugin")
  local -a missing=()
  local desc_lower
  desc_lower=$(echo "$description" | tr '[:upper:]' '[:lower:]')

  for term in "${required_terms[@]}"; do
    if [[ "$desc_lower" != *"$term"* ]]; then
      missing+=("$term")
    fi
  done

  [[ ${#missing[@]} -eq 0 ]] || log_error "description missing trigger terms: ${missing[*]}"
}

# ---- Local link validation (bash-native, no Ruby) ----
validate_local_links() {
  local root="$1"
  local failed=0

  while IFS= read -r -d '' file; do
    local line_num=0
    while IFS= read -r line; do
      ((line_num++))
      local remaining="$line"
      while [[ "$remaining" =~ \[([^\]]+)\]\(([^)]+)\) ]]; do
        local url="${BASH_REMATCH[2]}"
        remaining="${remaining#*"${BASH_REMATCH[0]}"}"

        [[ "$url" =~ ^(https?|mailto): || "$url" == "#"* ]] && continue

        local target="${url%%#*}"
        [[ -z "$target" ]] && continue

        local full_path
        if [[ "$target" == /* ]]; then
          full_path="$root$target"
        else
          full_path="$(dirname -- "$file")/$target"
        fi

        if [[ ! -e "$full_path" ]]; then
          log_warn "Missing local link: ${file}:${line_num} -> $url"
          failed=1
        fi
      done
    done < "$file"
  done < <(find "$root" -name '*.md' -print0)

  return "$failed"
}

# ---- Check unbalanced fenced code blocks ----
check_fenced_blocks() {
  local root="$1"

  while IFS= read -r -d '' file; do
    local count
    count=$(grep -c '^```' "$file" || true)
    if (( count % 2 != 0 )); then
      log_error "Unbalanced fenced code blocks in $file"
    fi
  done < <(find "$root" -name '*.md' -print0)
}

# ---- Check for .DS_Store files ----
check_ds_store() {
  local root="$1"
  local found
  found=$(find "$root" -name '.DS_Store' -print)
  [[ -z "$found" ]] || log_error "Remove .DS_Store files from $(basename "$root")"
}

# ---- Check skill self-reference ----
check_self_reference() {
  local skill_file="$1"
  grep -q 'scripts/verify-examples.sh' "$skill_file" \
    || log_error "SKILL.md must reference scripts/verify-examples.sh"
}

# ---- Check forbidden patterns ----
check_forbidden_patterns() {
  local root="$1"
  local -ra patterns=(
    'tester\.trace\('
    'tester\.takeScreenshot\('
    'flutter test --platform'
    '--no-sound-null-safety'
    'captureNamed'
    'flutter pub run build_runner build'
    'setSurfaceSize\(Size\.zero\)'
  )

  for pattern in "${patterns[@]}"; do
    if rg -n --glob '*.md' -- "$pattern" "$root/references" 2>/dev/null; then
      log_error "Forbidden stale pattern found: $pattern"
    fi
  done
}

# ============================================================
# Main
# ============================================================

check_dependencies
log_info "Starting validation of flutter-testing skill"

[[ -f "$SKILL_FILE" ]] || log_error "Missing SKILL.md at $SKILL_FILE"

validate_frontmatter "$SKILL_FILE"
log_info "Frontmatter validated"

validate_local_links "$ROOT_DIR"
log_info "Local links validated"

check_fenced_blocks "$ROOT_DIR"
log_info "Fenced code blocks checked"

check_ds_store "$ROOT_DIR"
log_info "No .DS_Store files found"

check_self_reference "$SKILL_FILE"
log_info "Self-reference OK"

check_forbidden_patterns "$ROOT_DIR"
log_info "No forbidden patterns found"

log_info "flutter-testing skill checks passed"
