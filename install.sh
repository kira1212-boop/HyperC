#!/usr/bin/env bash
set -e

GH_HOST="github.com"
GH_USER="kira1212-boop"
GH_REPO="HyperC"
REPO_URL="https://${GH_HOST}/${GH_USER}/${GH_REPO}.git"
INSTALL_DIR="$HOME/HyperC"

if [ -n "$PREFIX" ] && [ -d "$PREFIX/bin" ]; then
    BIN_DIR="$PREFIX/bin"
    TARGET="Android (Termux)"
else
    BIN_DIR="$HOME/.local/bin"
    TARGET="$(uname -s) ($(uname -m))"
fi

echo "=================================================="
echo " HyperC v26 Installer — $TARGET"
echo "=================================================="

mkdir -p "$BIN_DIR"

if [ -d "$INSTALL_DIR/.git" ]; then
    git -C "$INSTALL_DIR" remote set-url origin "$REPO_URL"
    git -C "$INSTALL_DIR" pull --ff-only
else
    git clone --depth 1 "$REPO_URL" "$INSTALL_DIR"
fi

for tool in hypc easyHYC sfthyc hypc-pkg webhyc hxman HYCVER; do
    if [ -f "$INSTALL_DIR/bin/$tool" ]; then
        cp -f "$INSTALL_DIR/bin/$tool" "$BIN_DIR/$tool"
        chmod +x "$BIN_DIR/$tool"
    fi
done

if [[ ":$PATH:" != *":$BIN_DIR:"* ]]; then
    echo "export PATH=\"$BIN_DIR:\$PATH\"" >> "$HOME/.bashrc" 2>/dev/null || true
    echo "export PATH=\"$BIN_DIR:\$PATH\"" >> "$HOME/.zshrc" 2>/dev/null || true
fi

echo "[OK] HyperC v26 installed! Run: HYCVER"
