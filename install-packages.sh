#!/usr/bin/env zsh
set -euo pipefail

URL="https://raw.githubusercontent.com/bordercl/kaliInit/main/packages.txt"
TMPFILE=$(mktemp)
trap 'rm -f -- "$TMPFILE"' EXIT

echo "Downloading packages list from GitHub..."
if ! curl -fsSL "$URL" -o "$TMPFILE"; then
  echo "Failed to download packages list." >&2
  exit 1
fi

# コメントと空行を除外します。
packages=(${(f)"$(sed -E 's/[[:space:]]*#.*$//; /^[[:space:]]*$/d' "$TMPFILE")"})
if (( ${#packages[@]} == 0 )); then
  echo "Package list is empty." >&2
  exit 1
fi

echo "Updating package list..."
sudo apt update

echo "Installing packages..."
printf '%s\n' "${packages[@]}" | tee /dev/stderr | xargs -r sudo apt install -y

DESKTOP_DIR="$HOME/Desktop"

copy_shortcut() {
  local src="$1"
  local dst="$DESKTOP_DIR/$(basename "$src")"

  if [ -f "$src" ]; then
    echo "[*] Copying shortcut: $src -> $dst"
    cp "$src" "$dst"
    chmod +x "$dst"
  else
    echo "[!] Shortcut not found: $src"
  fi
}

copy_shortcut "/usr/share/applications/terminator.desktop"
#copy_shortcut "/usr/share/applications/com.gexperts.Tilix.desktop"
copy_shortcut "/usr/share/applications/kali-ghidra.desktop"

echo "[*] All done. Shortcuts are in $DESKTOP_DIR"
