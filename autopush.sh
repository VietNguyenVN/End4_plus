#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(git -C "$SCRIPT_DIR" rev-parse --show-toplevel)"
BRANCH="main"
STOCK_DOTS="$HOME/.config/end4pC/installer/dots"

# Keep the personal overlay and settings. The installer supplies the base dotfiles.
SYNC_PATHS=(
  ".config/hypr/custom"
  ".config/hypr/hyprland.lua"
  ".config/hypr/hyprland/rules.lua"
  ".config/hypr/hyprland/shellOverrides/main.lua"
  ".config/hypr/keybinds.tsv"
  ".config/hypr/monitors.lua"
  ".config/hypr/windowrules.tsv"
  ".config/nvim"
  ".config/fastfetch"
  ".config/fetch"
  ".config/mimeapps.list"
  ".config/vesktop-flags.conf"
  ".config/chatgpt-flags.conf"
  ".config/wireplumber/wireplumber.conf.d/51-disable-libcamera.conf"
  ".local/share/end4pC/config.json"
  ".local/share/end4pC/autostart.tsv"
  ".local/share/end4pC/presets"
)
RSYNC_EXCLUDES=(--exclude='.git' --exclude='*.bak' --exclude='*.old' --exclude='*.tmp' --exclude='*~' --exclude='*.end4pC-backup*')

log() {
  printf '[%s] %s\n' "$(date '+%Y-%m-%d %H:%M:%S')" "$*"
}

is_stock() {
  local rel="$1" source="$2"
  [[ "$rel" == .config/* ]] &&
    [[ -f "$STOCK_DOTS/${rel#.config/}" ]] &&
    cmp -s -- "$source" "$STOCK_DOTS/${rel#.config/}"
}

sync_one_path() {
  local rel="$1" src="$HOME/$1" dst="$REPO_DIR/$1"
  local export_dir file file_rel

  if [[ ! -e "$src" ]]; then
    log "Skipping missing path: $rel"
    return
  fi
  mkdir -p "$(dirname "$dst")"

  if [[ -d "$src" ]]; then
    export_dir="$SYNC_TMP/$rel"
    mkdir -p "$export_dir" "$dst"
    rsync -a --no-links "${RSYNC_EXCLUDES[@]}" "$src/" "$export_dir/"
    while IFS= read -r -d '' file; do
      file_rel="$rel/${file#"$export_dir/"}"
      if is_stock "$file_rel" "$file"; then
        rm -- "$file"
      fi
    done < <(find "$export_dir" -type f -print0)
    local repo_only=()
    if [[ "$rel" == .config/hypr/custom ]]; then
      repo_only=(--exclude='/README.md' --exclude='/tests/')
    fi
    rsync -a --delete "${repo_only[@]}" "$export_dir/" "$dst/"
  elif is_stock "$rel" "$src" || [[ "$rel" == .config/hypr/windowrules.tsv && ! -s "$src" ]]; then
    rm -f -- "$dst"
  else
    cp -p -- "$src" "$dst"
  fi
  log "Synced $rel"
}

backup_sync_changes() {
  local changes stash_name stash_ref
  changes="$(git status --short --untracked-files=all --ignored=matching -- "$@")"
  [[ -n "$changes" ]] || return 0

  stash_name="autopush: before live sync $(date '+%Y-%m-%d %H:%M:%S')"
  log "Backing up repository edits before syncing from your live dotfiles:"
  printf '%s\n' "$changes"
  if ! git stash push --all -m "$stash_name" -- "$@"; then
    log "Git could not back up the repository edits. Check git status and git stash list."
    return 1
  fi
  stash_ref="$(git rev-parse --short refs/stash)"
  log "Recovery stash: $stash_ref (git stash show --include-untracked -p $stash_ref)"
}

main() {
  local commit_msg="" rel state
  case "${1:-}" in
    -h | --help)
      printf '%s\n' 'Usage: autopush.sh [-m "commit message"]' \
        'Back up repository edits, sync personal configs from home, commit them, and push.'
      return
      ;;
    -m | --message)
      if [[ $# -ne 2 || -z "$2" ]]; then
        printf '%s\n' 'Usage: autopush.sh [-m "commit message"]' >&2
        return 2
      fi
      commit_msg="$2"
      ;;
    "")
      if (( $# != 0 )); then
        printf '%s\n' 'Usage: autopush.sh [-m "commit message"]' >&2
        return 2
      fi
      ;;
    *)
      printf '%s\n' 'Usage: autopush.sh [-m "commit message"]' >&2
      return 2
      ;;
  esac

  cd "$REPO_DIR"
  local lock_dir lock_fd
  lock_dir="$(git rev-parse --path-format=absolute --git-common-dir)"
  exec {lock_fd}>"$lock_dir/autopush.lock"
  if ! flock -n "$lock_fd"; then
    log "Another autopush is already running."
    return 1
  fi
  if [[ "$(git branch --show-current)" != "$BRANCH" ]]; then
    log "Switch to $BRANCH before syncing these dotfiles."
    return 1
  fi
  for state in MERGE_HEAD CHERRY_PICK_HEAD REVERT_HEAD rebase-merge rebase-apply sequencer; do
    if [[ -e "$(git rev-parse --git-path "$state")" ]]; then
      log "Finish the Git operation in progress before syncing."
      return 1
    fi
  done
  if [[ ! -d "$STOCK_DOTS" ]]; then
    log "Cannot compare against the end4pC installer dotfiles at $STOCK_DOTS."
    return 1
  fi

  local sync_paths=() stage_paths=()
  for rel in "${SYNC_PATHS[@]}"; do
    if [[ -e "$HOME/$rel" ]]; then
      sync_paths+=("$rel")
    else
      log "Skipping missing path: $rel"
    fi
  done
  if (( ${#sync_paths[@]} > 0 )); then
    backup_sync_changes "${sync_paths[@]}" || return 1
  fi

  SYNC_TMP="$(mktemp -d)"
  trap 'rm -rf -- "$SYNC_TMP"' EXIT
  for rel in "${sync_paths[@]}"; do
    sync_one_path "$rel"
    if [[ -e "$rel" ]] || git ls-files --error-unmatch -- "$rel" >/dev/null 2>&1; then
      stage_paths+=("$rel")
    fi
  done
  if (( ${#stage_paths[@]} > 0 )); then
    git add -A -- "${stage_paths[@]}"
  fi
  if (( ${#stage_paths[@]} == 0 )) || git diff --cached --quiet -- "${stage_paths[@]}"; then
    log "No changes to commit."
  else
    commit_msg="${commit_msg:-Sync dotfiles $(date '+%Y-%m-%d %H:%M:%S')}"
    git commit --only -m "$commit_msg" -- "${stage_paths[@]}"
  fi

  if git push origin "$BRANCH"; then
    log "origin/$BRANCH is up to date."
  else
    log "Push failed. Any new commits are saved locally. Rerun autopush.sh to retry."
    return 1
  fi
}

main "$@"
