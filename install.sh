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
    BIN_DIR="/usr/local/bin"
    TARGET="$(uname -s) ($(uname -m))"
fi

run_root() {
    if [ "$(id -u)" -eq 0 ] || [ -n "$PREFIX" ]; then
        bash -c "$1"
    elif command -v sudo >/dev/null 2>&1 && sudo -n true 2>/dev/null || groups 2>/dev/null | grep -qwE 'sudo|wheel'; then
        sudo bash -c "$1" < /dev/tty
    else
        echo "[AUTH] Enter ROOT password to install globally into $BIN_DIR:"
        su -c "$1" < /dev/tty
    fi
}

echo "=================================================="
echo " HyperC v26 System-Wide Installer — $TARGET"
echo "=================================================="

if ! command -v git >/dev/null 2>&1; then
    echo "[0/3] Installing git..."
    run_root "apt-get update -qq && apt-get install -y -qq git || pacman -Sy --noconfirm git"
fi

echo "[1/3] Fetching HyperC v26 from GitHub..."
if [ -d "$INSTALL_DIR/.git" ]; then
    git -C "$INSTALL_DIR" remote set-url origin "$REPO_URL"
    git -C "$INSTALL_DIR" pull --ff-only
else
    git clone --depth 1 "$REPO_URL" "$INSTALL_DIR"
fi

echo "[2/3] Installing binaries into $BIN_DIR..."
run_root "mkdir -p '$BIN_DIR' && for t in hypc easyHYC sfthyc hypc-pkg webhyc hxman HYCVER; do [ -f '$INSTALL_DIR/bin/'\$t ] && install -m 755 '$INSTALL_DIR/bin/'\$t '$BIN_DIR/'\$t; done"

echo "=================================================="
echo " [OK] HyperC v26 installed globally to $BIN_DIR!"
echo " Run from anywhere: HYCVER"
echo "=================================================="
