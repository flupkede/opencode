#!/usr/bin/env bash
# Installs Filip's opencode fork build (ACP fixes) side-by-side with the official opencode:
# the binary goes to $HOME/.opencode/fork/opencode-acp and the install skill to
# $HOME/.config/opencode/skills/install-acp-fork. Nothing on PATH and no official install
# is touched. Zed's agent_servers must point at the printed absolute path.
#
# Latest release:
#   curl -fsSL https://github.com/flupkede/opencode/releases/latest/download/install.sh | bash
# Pinned release:
#   curl -fsSL https://github.com/flupkede/opencode/releases/download/fork-vX.Y.Z/install.sh | bash -s -- fork-vX.Y.Z
set -euo pipefail

REPO="flupkede/opencode"
VERSION="${1:-latest}"

case "$(uname -s)" in
  Linux) OS=linux ;;
  Darwin) OS=darwin ;;
  *) echo "unsupported os: $(uname -s)" >&2; exit 1 ;;
esac
case "$(uname -m)" in
  x86_64 | amd64) ARCH=x64 ;;
  arm64 | aarch64) ARCH=arm64 ;;
  *) echo "unsupported arch: $(uname -m)" >&2; exit 1 ;;
esac

ASSET="opencode-$OS-$ARCH"
if [ "$VERSION" = "latest" ]; then
  BASE="https://github.com/$REPO/releases/latest/download"
else
  BASE="https://github.com/$REPO/releases/download/$VERSION"
fi

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
curl -fsSL "$BASE/$ASSET" -o "$TMP/$ASSET"
curl -fsSL "$BASE/SHA256SUMS" -o "$TMP/SHA256SUMS"

EXPECTED="$(awk -v a="$ASSET" '$2 == a { print $1 }' "$TMP/SHA256SUMS")"
[ -n "$EXPECTED" ] || { echo "SHA256SUMS has no entry for $ASSET" >&2; exit 1; }
if command -v sha256sum >/dev/null 2>&1; then
  echo "$EXPECTED  $TMP/$ASSET" | sha256sum -c - >/dev/null
else
  echo "$EXPECTED  $TMP/$ASSET" | shasum -a 256 -c - >/dev/null
fi

DEST="$HOME/.opencode/fork/opencode-acp"
mkdir -p "$(dirname "$DEST")"
mv "$TMP/$ASSET" "$DEST"
chmod +x "$DEST"

SKILL_DIR="$HOME/.config/opencode/skills/install-acp-fork"
mkdir -p "$SKILL_DIR"
curl -fsSL "$BASE/SKILL.md" -o "$SKILL_DIR/SKILL.md"

echo "Installed $DEST (SHA256 verified)."
echo
echo "Zed (~/.config/zed/settings.json):"
echo '"agent_servers": {'
echo '  "OpenCode (fork)": {'
echo "    \"command\": \"$DEST\","
echo '    "args": ["acp"]'
echo '  }'
echo '}'
echo
echo "Sign in first: $DEST auth login"
echo "Never run \"$DEST upgrade\": it would replace the fork build with the official release."
