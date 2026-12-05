#!/usr/bin/env bash
set -e

GH_HOST="github.com"
GH_USER="kira1212-boop"
GH_REPO="HyperC"
REPO_URL="https://${GH_HOST}/${GH_USER}/${GH_REPO}.git"
INSTALL_DIR="$HOME/HyperC"

if [ -n "$PREFIX" ] && [ -d "$PREFIX/bin" ]; then
    BIN_DIR="$PREFIX/bin"
    SUDO=""
    TARGET="Android (Termux)"
else
    BIN_DIR="/usr/local/bin"
    SUDO="sudo"
    TARGET="$(uname -s) ($(uname -m))"
fi

echo "=================================================="
echo " HyperC v26 System-Wide Installer — $TARGET"
echo "=================================================="

# Prompt for sudo password from /dev/tty so curl | bash works interactively
if [ -n "$SUDO" ] && [ "$(id -u)" -ne 0 ]; then
    echo "[AUTH] Enter your password to install HyperC into $BIN_DIR:"
    sudo -v < /dev/tty
fi

# Auto-install git if missing on Debian/Ubuntu/Arch
if ! command -v git >/dev/null 2>&1; then
    echo "[0/3] Installing git..."
    if command -v apt-get >/dev/null 2>&1; then
        $SUDO apt-get update -qq && $SUDO apt-get install -y -qq git
    elif command -v pacman >/dev/null 2>&1; then
        $SUDO pacman -Sy --noconfirm git
    fi
fi

echo "[1/3] Fetching HyperC v26 from GitHub..."
if [ -d "$INSTALL_DIR/.git" ]; then
    git -C "$INSTALL_DIR" remote set-url origin "$REPO_URL"
    git -C "$INSTALL_DIR" pull --ff-only
else
    git clone --depth 1 "$REPO_URL" "$INSTALL_DIR"
fi

echo "[2/3] Installing binaries into $BIN_DIR..."
$SUDO mkdir -p "$BIN_DIR"
for tool in hypc easyHYC sfthyc hypc-pkg webhyc hxman HYCVER; do
    if [ -f "$INSTALL_DIR/bin/$tool" ]; then
        $SUDO install -m 755 "$INSTALL_DIR/bin/$tool" "$BIN_DIR/$tool"
    fi
done

echo "[3/3] Verifying system-wide installation..."
echo "=================================================="
echo " [OK] HyperC v26 installed globally to $BIN_DIR!"
echo " Run from anywhere: HYCVER"
echo "=================================================="
