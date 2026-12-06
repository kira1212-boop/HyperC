#!/usr/bin/env bash
set -e

GH_HOST="github.com"
GH_USER="kira1212-boop"
GH_REPO="HyperC"
REPO_URL="https://${GH_HOST}/${GH_USER}/${GH_REPO}.git"
INSTALL_DIR="$HOME/HyperC"

echo "=================================================="
echo " HyperC v26 Updater"
echo "=================================================="

if [ -d "$INSTALL_DIR/.git" ]; then
    git -C "$INSTALL_DIR" remote set-url origin "$REPO_URL"
    git -C "$INSTALL_DIR" pull --ff-only
else
    git clone --depth 1 "$REPO_URL" "$INSTALL_DIR"
fi

if [ -n "$PREFIX" ] && [ -d "$PREFIX/bin" ]; then
    for t in hypc easyHYC sfthyc hypc-pkg webhyc hxman efihyc utilhyc HYCVER; do
        [ -f "$INSTALL_DIR/bin/$t" ] && cp -f "$INSTALL_DIR/bin/$t" "$PREFIX/bin/$t" && chmod +x "$PREFIX/bin/$t"
    done
else
    mkdir -p "$HOME/.local/bin"
    for t in hypc easyHYC sfthyc hypc-pkg webhyc hxman efihyc utilhyc HYCVER; do
        [ -f "$INSTALL_DIR/bin/$t" ] && install -m 755 "$INSTALL_DIR/bin/$t" "$HOME/.local/bin/$t"
    done
    if [ -w /usr/local/bin ]; then
        cp -f "$INSTALL_DIR/bin/"* /usr/local/bin/ 2>/dev/null || true
    elif command -v sudo >/dev/null 2>&1 && groups 2>/dev/null | grep -qwE 'sudo|wheel'; then
        sudo cp -f "$INSTALL_DIR/bin/"* /usr/local/bin/ 2>/dev/null || true
    fi
fi

echo "[OK] HyperC v26 is up to date! Run: HYCVER"
