#!/bin/sh
# Builds DEADBOLT: Noir Remaster (visual mod only; gameplay and Workshop maps unchanged).
# Compiles remaster/gml + remaster/standalone into vanilla/data.win -> build/remaster_data.win.
# Pass --deploy to install into the Steam game folder.
# Pass --xdelta (if xdelta3 is on PATH) to emit a tiny distributable build/deadbolt_noir_remaster.xdelta patch.
set -e
cd "$(dirname "$0")"
GAME="${GAME:-/d/SteamLibrary/steamapps/common/DEADBOLT}"
DIRS="$(cygpath -w "$PWD/remaster/gml");$(cygpath -w "$PWD/remaster/standalone")"
MOD_GML_DIR="$DIRS" "${UMT_CLI:-UndertaleModCli.exe}" \
  load vanilla/data.win -s mod/build.csx -o build/remaster_data.win -f < /dev/null > build/remaster_build.log 2>&1 \
  || { tail -30 build/remaster_build.log; exit 1; }
grep "Imported\|= shader" build/remaster_build.log
if [ "$1" = "--deploy" ]; then
  cp build/remaster_data.win "$GAME/data.win"
  echo "deployed standalone Noir Remaster to $GAME"
fi
if [ "$1" = "--xdelta" ] || [ "$2" = "--xdelta" ]; then
  if command -v xdelta3 >/dev/null 2>&1; then
    xdelta3 -f -e -s vanilla/data.win build/remaster_data.win build/deadbolt_noir_remaster.xdelta
    ls -lh build/deadbolt_noir_remaster.xdelta
  else
    echo "note: xdelta3 not found on PATH; build/remaster_data.win is ready for patching"
  fi
fi
true
