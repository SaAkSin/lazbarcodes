#!/bin/sh
# Compiles all units with the options of Arti Studio, and runs the tests without a screen.
# ARTI_STUDIO is the folder of the sources of Arti Studio, when it is not next to this one.
# Set FPC to the compiler to choose another one.
set -e
cd "$(dirname "$0")/.."
ARTI_STUDIO=${ARTI_STUDIO:-$(cd .. && pwd)/arti-studio}
if [ ! -f "$ARTI_STUDIO/src/vcl/Vcl.Controls.pas" ]; then
  echo "There is no Arti Studio in $ARTI_STUDIO. Set ARTI_STUDIO." >&2
  exit 1
fi
PACKAGE_PATHS="-dVCL_HEADLESS -Fusrc -Fusrc/zint -Fudesign -Fu$ARTI_STUDIO/src/vcl
  -Fu$ARTI_STUDIO/src/vcl/lnet -Fi$ARTI_STUDIO/src/vcl/lnet"
. scripts/fpc.sh
OUT=build/tests
rm -rf "$OUT"
mkdir -p "$OUT/design"
# The package for the palette has to name every unit.
sed -n "s|.* in '\.\./\(.*\)'.*|\1|p" packages/LazBarcodes.dpk | sort > "$OUT/listed"
find src design -name '*.pas' -o -name '*.pp' | sort > "$OUT/found"
diff "$OUT/listed" "$OUT/found"
compile -v0e -gl "-FU$OUT" "-FE$OUT" tests/BarcodeTests.dpr
"$OUT/BarcodeTests"
PACKAGE_PATHS="$PACKAGE_PATHS -Fu$ARTI_STUDIO/src/ide -Fu$ARTI_STUDIO/src/packages
  -Fu$ARTI_STUDIO/src/terminal -Fu$ARTI_STUDIO/src/sql -Fu$ARTI_STUDIO/src/uml
  -Fu$ARTI_STUDIO/src/paravel/src"
compile -v0e -gl "-FU$OUT/design" "-FE$OUT" tests/DesignTests.dpr
"$OUT/DesignTests" "$(pwd)/packages/LazBarcodes.dpk"
