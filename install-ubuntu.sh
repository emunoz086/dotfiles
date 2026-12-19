#!/usr/bin/env bash
# ============================================================
# Ubuntu setup for the Neovim config in this repo.
#
#   1. Installs dependencies (apt, plus GitHub downloads where apt is too old)
#   2. Links ~/.config/nvim    -> <this repo>/nvim
#            ~/.config/wezterm -> <this repo>/wezterm  (config only; install WezTerm yourself)
#
# Run:  ./install-ubuntu.sh      (asks for sudo when needed)
# ============================================================
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LOCAL_BIN="$HOME/.local/bin"
mkdir -p "$LOCAL_BIN"

info() { printf '\033[36m%s\033[0m\n' "$*"; }
skip() { printf '\033[90m  [skip] %s\033[0m\n' "$*"; }

ARCH="$(uname -m)"
case "$ARCH" in
  x86_64)  NVIM_ARCH=x86_64; TS_ARCH=x64 ;;
  aarch64) NVIM_ARCH=arm64;  TS_ARCH=arm64 ;;
  *) echo "Unsupported architecture: $ARCH" >&2; exit 1 ;;
esac

# ------------------------------------------------------------
info "== apt packages =="
# git:              vim.pack downloads plugins with git
# ripgrep / fd-find: Telescope grep and file search
# build-essential:  gcc + make (treesitter parsers, telescope-fzf-native, LuaSnip jsregexp)
# nodejs / npm:     Mason needs npm for some language servers
# unzip / curl:     used below and by Mason
# xclip / wl-clipboard: system clipboard (clipboard=unnamedplus) on X11 / Wayland
sudo apt-get update
sudo apt-get install -y git ripgrep fd-find build-essential nodejs npm unzip curl xclip wl-clipboard fontconfig

# Ubuntu names the fd binary "fdfind"; Telescope looks for "fd"
if ! command -v fd >/dev/null && command -v fdfind >/dev/null; then
  ln -sf "$(command -v fdfind)" "$LOCAL_BIN/fd"
fi

# ------------------------------------------------------------
info "== Neovim (latest release; apt's version is too old for vim.pack) =="
need_nvim=1
if command -v nvim >/dev/null; then
  ver="$(nvim --version | head -1 | sed -E 's/NVIM v([0-9]+)\.([0-9]+).*/\1 \2/')"
  read -r major minor <<<"$ver"
  if (( major > 0 || minor >= 12 )); then need_nvim=0; skip "nvim $(nvim --version | head -1)"; fi
fi
if (( need_nvim )); then
  tmp="$(mktemp -d)"
  curl -fL -o "$tmp/nvim.tar.gz" "https://github.com/neovim/neovim/releases/latest/download/nvim-linux-${NVIM_ARCH}.tar.gz"
  sudo rm -rf /opt/nvim
  sudo mkdir -p /opt/nvim
  sudo tar -xzf "$tmp/nvim.tar.gz" -C /opt/nvim --strip-components=1
  sudo ln -sf /opt/nvim/bin/nvim /usr/local/bin/nvim
  rm -rf "$tmp"
fi

# ------------------------------------------------------------
info "== tree-sitter CLI (nvim-treesitter main branch builds parsers with it) =="
if command -v tree-sitter >/dev/null; then
  skip "tree-sitter $(tree-sitter --version)"
else
  curl -fL "https://github.com/tree-sitter/tree-sitter/releases/latest/download/tree-sitter-linux-${TS_ARCH}.gz" \
    | gunzip > "$LOCAL_BIN/tree-sitter"
  chmod +x "$LOCAL_BIN/tree-sitter"
fi

# ------------------------------------------------------------
info "== JetBrainsMono Nerd Font =="
FONT_DIR="$HOME/.local/share/fonts/JetBrainsMonoNerdFont"
if [ -d "$FONT_DIR" ]; then
  skip "font already in $FONT_DIR"
else
  tmp="$(mktemp -d)"
  curl -fL -o "$tmp/font.zip" "https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.zip"
  mkdir -p "$FONT_DIR"
  unzip -oq "$tmp/font.zip" -d "$FONT_DIR"
  rm -rf "$tmp"
  fc-cache -f "$FONT_DIR"
fi

# ------------------------------------------------------------
info "== Linking configs =="
mkdir -p "$HOME/.config"
# link <source> <target>: anything already at target that isn't this link
# gets moved aside to <target>.bak-<timestamp>.
link() {
  local source="$1" target="$2"
  if [ -L "$target" ] && [ "$(readlink -f "$target")" = "$source" ]; then
    skip "$target already links to $source"
    return
  fi
  if [ -e "$target" ] || [ -L "$target" ]; then
    local backup="$target.bak-$(date +%Y%m%d-%H%M%S)"
    echo "  Moving existing $target -> $backup"
    mv "$target" "$backup"
  fi
  ln -s "$source" "$target"
  echo "  Linked $target -> $source"
}
link "$REPO_DIR/nvim"    "$HOME/.config/nvim"
link "$REPO_DIR/wezterm" "$HOME/.config/wezterm"

# ------------------------------------------------------------
info "== Check =="
case ":$PATH:" in
  *":$LOCAL_BIN:"*) ;;
  *) echo "  NOTE: add ~/.local/bin to your PATH (e.g. in ~/.bashrc): export PATH=\"\$HOME/.local/bin:\$PATH\"" ;;
esac
export PATH="$LOCAL_BIN:$PATH"
for exe in nvim git rg fd node tree-sitter gcc make; do
  if command -v "$exe" >/dev/null; then printf '\033[32m  [ok] %s\033[0m\n' "$exe"
  else printf '\033[33m  [missing] %s\033[0m\n' "$exe"; fi
done

cat <<'EOF'

Done. Next steps:
  1. Set your terminal font to "JetBrainsMono Nerd Font".
  2. Run: nvim
     The first launch downloads all plugins; restart nvim once it finishes.
EOF
