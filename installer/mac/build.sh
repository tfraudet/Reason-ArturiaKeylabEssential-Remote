#!/bin/bash
# Build the macOS installer: installer/mac/build.sh
# The package is created in dist/. To sign it, set SIGN_IDENTITY to a "Developer ID Installer" certificate name.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
CODECS="Codecs/Lua Codecs/Arturia"
MAPS="Maps/Arturia"
IDENTIFIER="com.github.tfraudet.keylab-essential-remote"
INSTALL_LOCATION="/Library/Application Support/Propellerhead Software/Remote"

# The version is the one of the codec: version={1,5,0}
VERSION="$(sed -n 's/^version={\([0-9]*\),\([0-9]*\),\([0-9]*\)}.*/\1.\2.\3/p' "$ROOT/Remote/$CODECS/Keylab61 Essential.luacodec")"
[ -n "$VERSION" ] || { echo "Codec version not found" >&2; exit 1; }

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

# Only the files of this project, without .DS_Store and other local files
mkdir -p "$WORK/payload/$CODECS" "$WORK/payload/$MAPS"
cp "$ROOT/Remote/$CODECS/"*.{lua,luacodec,png} "$WORK/payload/$CODECS/"
cp "$ROOT/Remote/$MAPS/"*.remotemap "$WORK/payload/$MAPS/"
find "$WORK/payload" -type d -exec chmod 755 {} +
find "$WORK/payload" -type f -exec chmod 644 {} +
xattr -cr "$WORK/payload"

pkgbuild --root "$WORK/payload" --identifier "$IDENTIFIER" --version "$VERSION" \
	--install-location "$INSTALL_LOCATION" --ownership recommended "$WORK/remote.pkg"

sed "s/@VERSION@/$VERSION/g" "$ROOT/installer/mac/distribution.xml" > "$WORK/distribution.xml"

mkdir -p "$ROOT/dist"
OUTPUT="$ROOT/dist/Reason-Keylab61-Essential-Remote-$VERSION.pkg"
SIGN=()
if [ -n "${SIGN_IDENTITY:-}" ]; then
	SIGN=(--sign "$SIGN_IDENTITY")
fi
productbuild --distribution "$WORK/distribution.xml" --package-path "$WORK" \
	--resources "$ROOT/installer/mac/resources" ${SIGN[@]+"${SIGN[@]}"} "$OUTPUT"
echo "Created $OUTPUT"
