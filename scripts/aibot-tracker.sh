#!/usr/bin/env bash
# aibot-tracker.sh — shared issue-tracker helpers for aibot-watcher and CI.
#
# Usage:
#   source "$(dirname "$0")/aibot-tracker.sh"

# has_entries <file> — 0 when the tracker file contains issue sections.
has_entries() { grep -qE '^### [0-9]+\.' "$1" 2>/dev/null; }

# resolve_tracker <workspace> — prefer .codex/known_issues.md when it has entries.
resolve_tracker() {
  local workspace="$1"
  local local_tracker="$workspace/.codex/known_issues.md"
  local root_tracker="$workspace/known_issues.md"
  if [[ -f "$local_tracker" ]] && has_entries "$local_tracker"; then
    printf '%s\n' "$local_tracker"; return 0
  fi
  if [[ -f "$root_tracker" ]] && has_entries "$root_tracker"; then
    printf '%s\n' "$root_tracker"; return 0
  fi
  if [[ -f "$local_tracker" ]]; then printf '%s\n' "$local_tracker"; return 0; fi
  if [[ -f "$root_tracker" ]]; then printf '%s\n' "$root_tracker"; return 0; fi
  printf '%s\n' ""
}

# resolve_resolved_archive <workspace> — resolved_issues.md (active or root).
resolve_resolved_archive() {
  local workspace="$1"
  local local_archive="$workspace/.codex/resolved_issues.md"
  local root_archive="$workspace/resolved_issues.md"
  if [[ -f "$local_archive" ]] && has_entries "$local_archive"; then
    printf '%s\n' "$local_archive"; return 0
  fi
  if [[ -f "$root_archive" ]] && has_entries "$root_archive"; then
    printf '%s\n' "$root_archive"; return 0
  fi
  if [[ -f "$local_archive" ]]; then printf '%s\n' "$local_archive"; return 0; fi
  if [[ -f "$root_archive" ]]; then printf '%s\n' "$root_archive"; return 0; fi
  printf '%s\n' ""
}

# find_tracked_issue <tracker> <remote_id> — local id whose Remote: == #<remote_id>
find_tracked_issue() {
  local tracker="$1"
  local rid="#$2"
  [[ -f "$tracker" ]] || { printf '%s\n' ""; return 0; }
  awk -v rid="$rid" '
    /^### [0-9]+\./ {
      if (in_section && remote == rid) { found = 1; print current_id; exit }
      current_id = $2; sub(/\.$/, "", current_id)
      remote = ""; in_section = 1
      next
    }
    in_section && /^- Remote:/ {
      remote = substr($0, index($0, ":")+2)
      sub(/[[:space:]]+$/, "", remote)
    }
    END { if (found != 1 && in_section && remote == rid) print current_id }
  ' "$tracker"
}

# get_field <tracker-or-archive> <local_id> <Field>
get_field() {
  local tracker="$1" id="$2" field="$3"
  [[ -f "$tracker" ]] || return 0
  awk -v id="$id" -v f="^- $field:" '
    $0 ~ "^### " id "\\." { found=1; next }
    found && $0 ~ /^### [0-9]+\./ { exit }
    found && $0 ~ f { sub(/^[^:]*: /, ""); print; exit }
  ' "$tracker"
}

# valid_pr <value> — 0 when PR field carries a real reference (#N or N).
valid_pr() {
  local pr="${1:-}"
  [[ -z "$pr" || "$pr" == "-" ]] && return 1
  local n="${pr#\#}"
  [[ "$n" =~ ^[0-9]+$ ]] && return 0
  return 1
}

# develop_delivery_success <workspace> <local_id>
# After develop-full: in-publish + PR, or archived/resolved entry with merged PR.
develop_delivery_success() {
  local workspace="$1" local_id="$2"
  local tracker status pr archive

  tracker="$(resolve_tracker "$workspace")"
  if [[ -n "$tracker" ]]; then
    status="$(get_field "$tracker" "$local_id" "Status")"
    pr="$(get_field "$tracker" "$local_id" "PR")"
    if [[ "$status" == "in-publish" ]] && valid_pr "$pr"; then
      return 0
    fi
    if [[ "$status" == "resolved" ]] && valid_pr "$pr"; then
      return 0
    fi
  fi

  archive="$(resolve_resolved_archive "$workspace")"
  if [[ -n "$archive" ]] && grep -qE "^### ${local_id}\\." "$archive" 2>/dev/null; then
    pr="$(get_field "$archive" "$local_id" "PR")"
    status="$(get_field "$archive" "$local_id" "Status")"
    if valid_pr "$pr"; then
      if [[ -z "$status" || "$status" == "resolved" || "$status" == "in-publish" ]]; then
        return 0
      fi
    fi
  fi

  return 1
}

# develop_delivery_pr <workspace> <local_id> — echo PR number (with or without #).
develop_delivery_pr() {
  local workspace="$1" local_id="$2"
  local tracker pr archive

  tracker="$(resolve_tracker "$workspace")"
  if [[ -n "$tracker" ]]; then
    pr="$(get_field "$tracker" "$local_id" "PR")"
    if valid_pr "$pr"; then
      printf '%s\n' "${pr#\#}"
      return 0
    fi
  fi

  archive="$(resolve_resolved_archive "$workspace")"
  if [[ -n "$archive" ]]; then
    pr="$(get_field "$archive" "$local_id" "PR")"
    if valid_pr "$pr"; then
      printf '%s\n' "${pr#\#}"
      return 0
    fi
  fi

  printf '%s\n' ""
}