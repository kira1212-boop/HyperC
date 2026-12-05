#!/usr/bin/env bash
set -e

REPO_URL="https://github.com"
INSTALL_DIR="$HOME/HyperC"

if [ -n "$PREFIX" ] && [ -d "$PREFIX/bin" ]; then
    BIN_DIR="$PREFIX/bin"
    TARGET="Android (Termux)"
else
    BIN_DIR="$HOME/.local/bin"
    TARGET="$(uname -s) ($(uname -m))"
fi

echo "=================================================="
echo " HyperC v26 Online Installer — $TARGET"
echo "=================================================="

mkdir -p "$BIN_DIR"

if [ -d "$INSTALL_DIR/.git" ]; then
    echo "[1/3] Updating existing HyperC repository..."
    git -C "$INSTALL_DIR" pull --ff-only
else
    echo "[1/3] Cloning HyperC v26 from GitHub..."
    git clone --depth 1 "$REPO_URL" "$INSTALL_DIR"
fi

echo "[2/3] Installing HyperC compilers & tools to $BIN_DIR..."
for tool in hypc easyHYC sfthyc hypc-pkg webhyc hxman HYCVER; do
    if [ -f "$INSTALL_DIR/bin/$tool" ]; then
        cp -f "$INSTALL_DIR/bin/$tool" "$BIN_DIR/$tool"
        chmod +x "$BIN_DIR/$tool"
    fi
done

echo "[3/3] Configuring PATH..."
if [[ ":$PATH:" != *":$BIN_DIR:"* ]]; then
    echo "export PATH=\"$BIN_DIR:\$PATH\"" >> "$HOME/.bashrc" 2>/dev/null || true
    echo "export PATH=\"$BIN_DIR:\$PATH\"" >> "$HOME/.zshrc" 2>/dev/null || true
fi

echo "=================================================="
echo " [OK] HyperC v26 installed successfully!"
echo " Run: HYCVER"
echo " Compile: hypc -c app.hc -o app.hcp --run"
echo "=================================================="
