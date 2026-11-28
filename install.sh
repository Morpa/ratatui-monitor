#!/bin/sh
# Installer for ratatui-monitor.
#
#   curl -fsSL https://raw.githubusercontent.com/Morpa/ratatui-monitor/main/install.sh | sh
#
# Environment variables:
#   INSTALL_DIR  where to put the binary (default: /usr/local/bin, else ~/.local/bin)
#   REPO         override the GitHub repo (default: Morpa/ratatui-monitor)
#   VERSION      pin a release, e.g. v0.1.0 (default: latest)
#
# You can also pass the version as the first argument:  sh install.sh v0.1.0

set -eu

REPO="${REPO:-Morpa/ratatui-monitor}"
BIN="ratatui-monitor"

info() { printf '%s\n' "$*" >&2; }
die() { printf 'error: %s\n' "$*" >&2; exit 1; }

need() {
    command -v "$1" >/dev/null 2>&1 || die "missing required command: $1"
}

need uname
need curl
need tar

VERSION="${1:-${VERSION:-}}"

os="$(uname -s)"
arch="$(uname -m)"

case "$os" in
    Darwin)
        case "$arch" in
            arm64 | aarch64) target="aarch64-apple-darwin" ;;
            x86_64) target="x86_64-apple-darwin" ;;
            *) die "unsupported macOS architecture: $arch" ;;
        esac
        ;;
    Linux)
        case "$arch" in
            x86_64 | amd64) target="x86_64-unknown-linux-musl" ;;
            *) die "no prebuilt binary for Linux/$arch yet (only x86_64 is published); build from source: cargo install --git https://github.com/$REPO" ;;
        esac
        ;;
    *)
        die "unsupported OS: $os (on Windows download the .zip from https://github.com/$REPO/releases/latest)"
        ;;
esac

if [ -z "$VERSION" ]; then
    info "looking up the latest release of $REPO..."
    VERSION="$(curl -fsSLI -o /dev/null -w '%{url_effective}' "https://github.com/$REPO/releases/latest" |
        sed -n 's#.*/tag/##p')"
    [ -n "$VERSION" ] || die "could not determine the latest release (has one been published yet?)"
fi

url="https://github.com/$REPO/releases/download/$VERSION/$BIN-$target.tar.gz"

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

info "downloading $url"
curl -fL --progress-bar "$url" -o "$tmp/$BIN.tar.gz" ||
    die "download failed — does $VERSION ship a $target build?"

tar -xzf "$tmp/$BIN.tar.gz" -C "$tmp"

if [ -n "${INSTALL_DIR:-}" ]; then
    dir="$INSTALL_DIR"
elif [ -w /usr/local/bin ]; then
    dir="/usr/local/bin"
else
    dir="$HOME/.local/bin"
fi

mkdir -p "$dir"
install -m 755 "$tmp/$BIN" "$dir/$BIN" 2>/dev/null || {
    cp "$tmp/$BIN" "$dir/$BIN"
    chmod 755 "$dir/$BIN"
}

info "installed $BIN $VERSION to $dir/$BIN"

case ":$PATH:" in
    *":$dir:"*) ;;
    *) info "note: $dir is not in your PATH — add it with: export PATH=\"$dir:\$PATH\"" ;;
esac
