#!/usr/bin/env bash
#
# Symlinks dotfiles from this repository into $HOME using GNU stow.
#
# How it works:
#   - Every file in the repo (minus the excludes below / .stow-local-ignore)
#     becomes a symlink in $HOME pointing back into this repo.
#   - Editing the file in $HOME edits the repo copy directly — commit anytime.
#   - --no-folding: files are linked individually, directories in $HOME stay
#     real directories, so apps writing new files there never touch the repo.
#
# Safety:
#   - Any existing real file that would conflict is first moved to
#     ~/.dotfiles-backup-<timestamp>/ preserving its relative path.
#   - Symlinks already pointing into this repo are left alone (re-stowed).
#   - Run with --dry-run to see what would happen without changing anything.
#
# Usage:
#   ./install.sh [--dry-run]

set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.dotfiles-backup-$(date +%Y%m%d-%H%M%S)"

DRY_RUN=0
if [[ "${1:-}" == "--dry-run" ]]; then
  DRY_RUN=1
  echo "dry run: no files will be changed"
  echo
fi

if ! command -v stow >/dev/null 2>&1; then
  if [[ $DRY_RUN -eq 1 ]]; then
    echo "would install: stow (via brew)"
  else
    echo "installing stow..."
    brew install stow
  fi
fi

# sdkman is curl-installed (not in Brewfile): the brew tap keeps SDKs inside
# brew's libexec, where an upgrade can wipe them. rcupdate=false because the
# repo .zshrc already contains the init lines — the installer must not append.
if [[ ! -d "$HOME/.sdkman" ]]; then
  if [[ $DRY_RUN -eq 1 ]]; then
    echo "would install: sdkman (via curl)"
  else
    echo "installing sdkman..."
    curl -s "https://get.sdkman.io?rcupdate=false" | bash
  fi
fi

# nvm is curl-installed (node itself is intentionally not in the Brewfile).
# PROFILE=/dev/null because the repo .zshrc already contains the init lines —
# the installer must not append to it.
if [[ ! -d "$HOME/.nvm" ]]; then
  if [[ $DRY_RUN -eq 1 ]]; then
    echo "would install: nvm (via curl)"
  else
    echo "installing nvm..."
    curl -o- "https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.3/install.sh" | PROFILE=/dev/null bash
  fi
fi

# Repo files that stow must not link into $HOME.
# Keep this list in sync with .stow-local-ignore.
EXCLUDES=(
  ".git"
  ".gitignore"
  ".stow-local-ignore"
  "install.sh"
  "README.md"
  "Brewfile"
  "windows"
  "linux"
  ".DS_Store"
)

is_excluded() {
  local rel="$1" e
  for e in "${EXCLUDES[@]}"; do
    if [[ "$rel" == "$e" || "$rel" == "$e"/* || "$(basename "$rel")" == ".DS_Store" ]]; then
      return 0
    fi
  done
  return 1
}

# --- Pre-pass 0: remove directory symlinks that point into this repo -------
# (e.g. a manually created ~/.config/nvim -> repo/.config/nvim). Stow aborts
# on targets it does not own. Removing the link is safe: only the pointer is
# deleted, the repo directory is untouched, and stow recreates per-file links.
while IFS= read -r -d '' dir; do
  if [[ "$dir" == "$REPO_DIR" ]]; then
    continue
  fi
  rel="${dir#"$REPO_DIR"/}"
  if is_excluded "$rel"; then
    continue
  fi
  dest="$HOME/$rel"
  if [[ -L "$dest" && "$dest" -ef "$dir" ]]; then
    if [[ $DRY_RUN -eq 1 ]]; then
      echo "would replace dir symlink with per-file links: ~/$rel"
    else
      rm "$dest"
      echo "removed dir symlink (stow takes over): ~/$rel"
    fi
  fi
done < <(find "$REPO_DIR" -type d -not -path "$REPO_DIR/.git" -not -path "$REPO_DIR/.git/*" -print0)

# --- Pre-pass: move conflicting real files out of the way (into backup) ----
backed_up=0

while IFS= read -r -d '' file; do
  rel="${file#"$REPO_DIR"/}"
  if is_excluded "$rel"; then
    continue
  fi
  dest="$HOME/$rel"

  # Nothing there -> stow will link it, no conflict.
  if [[ ! -e "$dest" && ! -L "$dest" ]]; then
    continue
  fi

  # Already the same file: a symlink to the repo, or reached through a
  # symlinked parent directory (e.g. ~/.config/nvim -> repo). Never move
  # these — that would pull the file out of the repo itself.
  if [[ "$dest" -ef "$file" ]]; then
    continue
  fi

  # Real file (or foreign symlink) in the way -> back it up (move).
  if [[ $DRY_RUN -eq 1 ]]; then
    echo "would back up: ~/$rel"
  else
    mkdir -p "$BACKUP_DIR/$(dirname "$rel")"
    mv "$dest" "$BACKUP_DIR/$rel"
    echo "backed up: ~/$rel"
  fi
  backed_up=$((backed_up + 1))
done < <(find "$REPO_DIR" -type f -not -path "$REPO_DIR/.git/*" -print0)

# --- Stow: create the symlinks -------------------------------------------
STOW_ARGS=(
  --no-folding
  --restow
  -t "$HOME"
  -d "$(dirname "$REPO_DIR")"
  "$(basename "$REPO_DIR")"
)

echo
if [[ $DRY_RUN -eq 1 ]]; then
  echo "stow plan (conflicts listed here would be resolved by the backups above):"
  stow -n -v "${STOW_ARGS[@]}" || true
else
  stow -v "${STOW_ARGS[@]}"
fi

echo
echo "done: $backed_up file(s) backed up"
if [[ $backed_up -gt 0 && $DRY_RUN -eq 0 ]]; then
  echo "backups saved in: $BACKUP_DIR"
fi

if [[ -f "$REPO_DIR/Brewfile" ]]; then
  echo
  echo "to install Homebrew packages: brew bundle --file=\"$REPO_DIR/Brewfile\""
fi
if [[ ! -d "$HOME/.oh-my-zsh" ]]; then
  echo "note: ~/.oh-my-zsh not found — .zshrc expects oh-my-zsh (+ powerlevel10k) to be installed"
fi
