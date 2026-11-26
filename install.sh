#!/usr/bin/env bash
set -euo pipefail

# Elevedia Code installer
#   curl -fsSL https://raw.githubusercontent.com/Theo-Elevedia/elevedia-code/main/install.sh | bash
#   curl -fsSL ... | bash -s -- --version 0.1.0
#   ./install.sh --binary /path/to/elevedia
#
# Environment:
#   ELEVEDIA_REPO          GitHub owner/repo serving the releases (default: elevedia/elevedia-code)
#   ELEVEDIA_VERSION       Version to install (default: latest)
#   ELEVEDIA_INSTALL_DIR   Install directory (default: ~/.elevedia/bin)
#   ELEVEDIA_NO_MODIFY_PATH  Set to 1 to skip shell rc edits

APP=elevedia
REPO="${ELEVEDIA_REPO:-Theo-Elevedia/elevedia-code}"
INSTALL_DIR="${ELEVEDIA_INSTALL_DIR:-$HOME/.elevedia/bin}"

MUTED='\033[0;2m'
RED='\033[0;31m'
TEAL='\033[38;5;37m'
ORANGE='\033[38;5;208m'
NC='\033[0m'

usage() {
  cat <<EOF
Elevedia Code Installer

Usage: install.sh [options]

Options:
    -h, --help              Display this help
    -v, --version <version> Install a specific version (default: latest)
    -b, --binary <path>     Install a local binary instead of downloading
        --no-modify-path    Don't modify shell config files

Examples:
    curl -fsSL https://raw.githubusercontent.com/$REPO/main/install.sh | bash
    ./install.sh --binary ./elevedia
EOF
}

requested_version="${ELEVEDIA_VERSION:-latest}"
no_modify_path=false
[[ -n "${ELEVEDIA_NO_MODIFY_PATH:-}" ]] && no_modify_path=true
binary_path=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    -h|--help) usage; exit 0 ;;
    -v|--version)
      [[ -n "${2:-}" ]] || { echo -e "${RED}Error: --version requires an argument${NC}" >&2; exit 1; }
      requested_version="$2"; shift 2 ;;
    -b|--binary)
      [[ -n "${2:-}" ]] || { echo -e "${RED}Error: --binary requires a path${NC}" >&2; exit 1; }
      binary_path="$2"; shift 2 ;;
    --no-modify-path) no_modify_path=true; shift ;;
    *) echo -e "${RED}Unknown option: $1${NC}" >&2; usage; exit 1 ;;
  esac
done

info() { echo -e "${MUTED}$*${NC}"; }
ok() { echo -e "${TEAL}$*${NC}"; }
fail() { echo -e "${RED}$*${NC}" >&2; exit 1; }

detect_target() {
  local os arch
  case "$(uname -s)" in
    Darwin) os=darwin ;;
    Linux) os=linux ;;
    MINGW*|MSYS*|CYGWIN*) os=windows ;;
    *) fail "Unsupported operating system: $(uname -s)" ;;
  esac
  case "$(uname -m)" in
    arm64|aarch64) arch=arm64 ;;
    x86_64|amd64) arch=x64 ;;
    *) fail "Unsupported architecture: $(uname -m)" ;;
  esac
  echo "$os-$arch"
}

ensure_path() {
  case ":$PATH:" in
    *":$INSTALL_DIR:"*) return ;;
  esac
  [[ "$no_modify_path" == true ]] && { info "Add $INSTALL_DIR to your PATH to run $APP."; return; }
  local line="export PATH=\"$INSTALL_DIR:\$PATH\""
  for rc in "$HOME/.zshrc" "$HOME/.bashrc" "$HOME/.profile"; do
    [[ -f "$rc" ]] || continue
    grep -qF "$INSTALL_DIR" "$rc" && continue
    printf '\n# Elevedia Code\n%s\n' "$line" >>"$rc"
    info "Added $INSTALL_DIR to PATH in $rc (restart your shell or run: source $rc)"
  done
}

install_binary() {
  local source="$1"
  mkdir -p "$INSTALL_DIR"
  local target="$INSTALL_DIR/$APP"
  [[ "$(uname -s)" == MINGW* || "$(uname -s)" == MSYS* || "$(uname -s)" == CYGWIN* ]] && target="$target.exe"
  cp "$source" "$target"
  chmod 755 "$target" 2>/dev/null || true
  ensure_path
  ok "Installed $APP to $target"
  "$target" --version || true
}

if [[ -n "$binary_path" ]]; then
  [[ -f "$binary_path" ]] || fail "Binary not found: $binary_path"
  install_binary "$binary_path"
  exit 0
fi

command -v curl >/dev/null 2>&1 || fail "curl is required"

target=$(detect_target)
asset="$APP-$target.tar.gz"
if [[ "$requested_version" == "latest" ]]; then
  base="https://github.com/$REPO/releases/latest/download"
else
  version="${requested_version#v}"
  base="https://github.com/$REPO/releases/download/v$version"
fi

tmp_dir="$(mktemp -d "${TMPDIR:-/tmp}/elevedia_install.XXXXXX")"
trap 'rm -rf "$tmp_dir"' EXIT

info "Downloading $asset ($requested_version)…"
curl -fsSL "$base/$asset" -o "$tmp_dir/$asset" || fail "Could not download $base/$asset"

if curl -fsSL "$base/checksums.txt" -o "$tmp_dir/checksums.txt" 2>/dev/null; then
  expected=$(grep " $asset\$" "$tmp_dir/checksums.txt" | awk '{print $1}' | head -1)
  if [[ -n "$expected" ]]; then
    if command -v sha256sum >/dev/null 2>&1; then
      actual=$(sha256sum "$tmp_dir/$asset" | awk '{print $1}')
    else
      actual=$(shasum -a 256 "$tmp_dir/$asset" | awk '{print $1}')
    fi
    [[ "$actual" == "$expected" ]] || fail "Checksum mismatch for $asset"
    info "Checksum verified"
  fi
fi

tar -xzf "$tmp_dir/$asset" -C "$tmp_dir"
binary="$tmp_dir/$APP"
[[ -f "$binary" ]] || binary="$(find "$tmp_dir" -type f -name "$APP*" ! -name "*.tar.gz" | head -1)"
[[ -f "$binary" ]] || fail "Archive did not contain the $APP binary"

install_binary "$binary"
