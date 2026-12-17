#!/bin/sh
# Everything before a release: every build target, every test suite, every binding.
#
#   sh scripts/verify-all.sh <HDGL-SQL checkout>
#
# Optional, for the targets and bindings that need them (skipped and reported
# when missing, never counted as passed):
#   SQLJS=<sql.js checkout>                    make sqljs
#   SQLITECPP, SQLITE_JDBC, BSQ_REAL, BSQ_HDGL, SQLJS_REAL   see tests/bindings/run.sh
set -u
ROOT=$(cd "${1:?usage: verify-all.sh <HDGL-SQL checkout>}" && pwd)
cd "$ROOT"
FAIL=0
step() { printf '%-22s' "$1"; shift; if "$@" > /tmp/hdgl-verify.log 2>&1; then echo ok; else echo FAIL; tail -8 /tmp/hdgl-verify.log; FAIL=1; fi; }
have() { command -v "$1" >/dev/null 2>&1; }

step "library + shim"      make -s all sqlite3 shell
step "amalgamation"        make -s amalgamation
step "elf x86-64"          make -s elf
if have aarch64-linux-gnu-gcc; then step "elf arm64" make -s elf-arm64; else echo "elf arm64             skipped (no aarch64-linux-gnu-gcc)"; fi
if have x86_64-w64-mingw32-gcc; then
    step "windows"         make -s windows
    n=$(objdump -p dist/windows-x86_64/sqlite3.dll 2>/dev/null | grep -c 'sqlite3_')
    echo "  sqlite3.dll exports: $n (expect 290); needs: $(objdump -p dist/windows-x86_64/sqlite3.dll | awk '/DLL Name/{print $3}' | tr '\n' ' ')"
else echo "windows               skipped (no mingw-w64)"; fi
if have emcc; then
    step "wasm"            make -s wasm
    if [ -n "${SQLJS:-}" ]; then step "sql.js" make -s sqljs SQLJS="$SQLJS"; else echo "sql.js                skipped (set SQLJS)"; fi
else echo "wasm / sql.js         skipped (no emcc)"; fi

for t in test test-sql test-seal test-asm test-asm-sql test-asm-prep test-sqlite3-py test-sqlite3-c; do
    step "$t" make -s "$t"
done

echo "bindings:"
HDGL_LIB=${HDGL_LIB:-$ROOT/dist/linux-x86_64} sh tests/bindings/run.sh || FAIL=1

if [ "$FAIL" -eq 0 ]; then echo "ALL PASS"; else echo "SOMETHING FAILED"; fi
exit $FAIL
