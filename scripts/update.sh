#!/bin/sh
# Replaces src with a release of LazBarcodes.
# Usage: scripts/update.sh 2.0.2
# Then look at the changes with git diff, run tests/run.sh, and change the version in README.md.
# When arti.patch no longer fits, look at each change again.
set -e
if [ $# -ne 1 ]; then
  echo "Usage: $0 <version of LazBarcodes>" >&2
  exit 2
fi
VERSION=$1
cd "$(dirname "$0")/.."
PATCH=$(pwd)/scripts/arti.patch
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
trap 'exit 1' HUP INT TERM
curl -fsSL -o "$WORK/lazbarcodes.zip" \
  "https://downloads.sourceforge.net/project/lazarus-ccr/LazBarcodes/lazbarcodes-$VERSION.zip"
unzip -q "$WORK/lazbarcodes.zip" -d "$WORK"
FROM=$(dirname "$(find "$WORK" -name ubarcodes.pas)")
mkdir -p "$WORK/new/src/zint"
# lazbarcodes.pas is the package for Lazarus.
for file in ubarcodes.pas udrawers.pas; do
  tr -d '\r' < "$FROM/$file" > "$WORK/new/src/$file"
done
for file in "$FROM"/zint/*.p*; do
  tr -d '\r' < "$file" > "$WORK/new/src/zint/$(basename "$file")"
done
(cd "$WORK/new" && GIT_CEILING_DIRECTORIES="$WORK" git apply --whitespace=nowarn "$PATCH")
rm -rf src
mv "$WORK/new/src" src
cp "$FROM/lazbarcodes_icons.res" design/LazBarcodes.dcr
find src design -type f -exec chmod 644 {} +
echo "src has LazBarcodes $VERSION."
