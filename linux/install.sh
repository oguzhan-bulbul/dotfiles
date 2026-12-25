#!/usr/bin/env bash
#
# Neovim and its tools on Linux (x86_64), without root or Homebrew.
#
#   - Tools go to ~/.local/bin, Neovim and jdtls to ~/.local/opt, the font to ~/.local/share/fonts.
#     Versions and SHA-256 sums are pinned below; a file that does not match is not installed.
#   - ~/.config/nvim becomes a symlink into this repo. The other dotfiles are not linked: they
#     are for macOS.
#   - What is already there is kept, so it is safe to run again.
#
# Needed beforehand: git, curl, tar, xz, unzip, python3, a C compiler; Node and Java (nvm, sdkman)
# for the language servers. ~/.local/bin has to be on PATH.
#
# Usage: linux/install.sh

set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BIN="$HOME/.local/bin"
OPT="$HOME/.local/opt"
FONTS="$HOME/.local/share/fonts/JetBrainsMonoNerd"

# name sha256 url
PINS="
neovim c5729f72f4e1928b5a986237f6b9e0751471724734389c3d6110dab857a805a0 https://github.com/neovim/neovim/releases/download/v0.13.0/nvim-linux-x86_64.tar.gz
ripgrep 54268ab4643c00a290a29b0086066d64b3f56236dd805ec64629a86f9bd29fd0 https://github.com/BurntSushi/ripgrep/releases/download/16.0.0/ripgrep-16.0.0-x86_64-unknown-linux-musl.tar.gz
fd 7e2d07fa2b8807642aaec67b7e2972a9fbe4db26fcb340a7372392db42b26694 https://github.com/sharkdp/fd/releases/download/v10.5.2/fd-v10.5.2-x86_64-unknown-linux-musl.tar.gz
fzf 7eb7b8db41cd3d996979cc816e79221613aa841ab895943b4156fca44177d4a5 https://github.com/junegunn/fzf/releases/download/v0.76.0/fzf-0.76.0-linux_amd64.tar.gz
lazygit a6d8b2b1e193f5a51cd69d7f33009d38842e57740a38099deb0a2865cd7c58a4 https://github.com/jesseduffield/lazygit/releases/download/v0.68.0/lazygit_0.68.0_linux_x86_64.tar.gz
tree-sitter 89ec9033f64b5880b46a15b3cc00c4683ac08f649315b79c88c43a3c65a374d2 https://github.com/tree-sitter/tree-sitter/releases/download/v0.27.3/tree-sitter-cli-linux-x64.zip
nerd-fonts 04d5e8f903693f9dd13e16f867e994834e681eb3c72c0d337a770dcda09010cf https://github.com/ryanoasis/nerd-fonts/releases/download/v3.5.1/JetBrainsMono.tar.xz
jdtls 3621cbc4649c676873676bfde8bcf07bf3ed08da19e04bd98ab8aff5debdf6fd https://download.eclipse.org/jdtls/milestones/1.64.0/jdt-language-server-1.64.0-202612071418.tar.gz
lombok 85477a4655ebb2c074a9099cfb749be454449fee564d4282610df1b85f7c508b https://repo1.maven.org/maven2/org/projectlombok/lombok/1.18.48/lombok-1.18.48.jar
"

if [[ "$(uname -sm)" != "Linux x86_64" ]]; then
  echo "this script is for Linux x86_64 only" >&2
  exit 1
fi
for tool in git curl tar xz unzip python3 cc; do
  command -v "$tool" >/dev/null || { echo "missing: $tool" >&2; exit 1; }
done

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
mkdir -p "$BIN" "$OPT" "$HOME/.config"

# fetch <name>: downloads the pinned file to $TMP/<name>.file and checks it
fetch() {
  local name sum url
  read -r name sum url < <(grep "^$1 " <<<"$PINS")
  echo "downloading $name"
  curl -fsSL -o "$TMP/$name.file" "$url"
  echo "$sum  $TMP/$name.file" | sha256sum --check --quiet
}

# install_bin <name> <binary>: one binary out of an archive
install_bin() {
  if [[ -e "$BIN/$2" ]]; then
    echo "kept: $BIN/$2"
    return
  fi
  fetch "$1"
  mkdir "$TMP/$1"
  case "$(grep "^$1 " <<<"$PINS")" in
    *.zip) unzip -q "$TMP/$1.file" -d "$TMP/$1" ;;
    *) tar xf "$TMP/$1.file" -C "$TMP/$1" ;;
  esac
  install -m755 "$(find "$TMP/$1" -type f -name "$2*" -perm -u+x | head -n1)" "$BIN/$2"
}

install_bin ripgrep rg
install_bin fd fd
install_bin fzf fzf
install_bin lazygit lazygit
install_bin tree-sitter tree-sitter

if [[ -e "$BIN/nvim" ]]; then
  echo "kept: $BIN/nvim"
else
  fetch neovim
  mkdir -p "$OPT/nvim-0.13.0"
  tar xf "$TMP/neovim.file" -C "$OPT/nvim-0.13.0" --strip-components=1
  ln -s ../opt/nvim-0.13.0/bin/nvim "$BIN/nvim"
fi

# See .config/nvim/lua/plugins/java.lua for why this does not come from Mason.
if [[ -e "$BIN/jdtls" ]]; then
  echo "kept: $BIN/jdtls"
else
  fetch jdtls
  fetch lombok
  mkdir -p "$OPT/jdtls-1.64.0"
  tar xf "$TMP/jdtls.file" -C "$OPT/jdtls-1.64.0"
  cp "$TMP/lombok.file" "$OPT/jdtls-1.64.0/lombok.jar"
  chmod +x "$OPT/jdtls-1.64.0/bin/jdtls"
  ln -s ../opt/jdtls-1.64.0/bin/jdtls "$BIN/jdtls"
fi

if [[ -d "$FONTS" ]]; then
  echo "kept: $FONTS"
else
  fetch nerd-fonts
  mkdir -p "$FONTS"
  tar xf "$TMP/nerd-fonts.file" -C "$FONTS"
  if command -v fc-cache >/dev/null; then fc-cache -f "$FONTS"; fi
fi

if [[ "$HOME/.config/nvim" -ef "$REPO_DIR/.config/nvim" ]]; then
  echo "kept: ~/.config/nvim"
else
  if [[ -e "$HOME/.config/nvim" || -L "$HOME/.config/nvim" ]]; then
    backup="$HOME/.config/nvim.backup-$(date +%Y%m%d-%H%M%S)"
    mv "$HOME/.config/nvim" "$backup"
    echo "backed up: $backup"
  fi
  ln -s "$REPO_DIR/.config/nvim" "$HOME/.config/nvim"
fi

if ! grep -qs '^export EDITOR=' "$HOME/.bashrc"; then
  printf '\nexport EDITOR=nvim\nexport VISUAL=nvim\n' >>"$HOME/.bashrc"
fi

echo
echo "done. Start nvim once: it installs the plugins and language servers."
