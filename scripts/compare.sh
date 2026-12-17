#!/bin/sh
# Run one Python script on real SQLite and on HDGL-SQL; the outputs must match.
#
#   sh scripts/compare.sh <script.py> [HDGL-SQL checkout]
#
# The script gets a database path as its first argument. HDGL-SQL is loaded
# through its drop-in libsqlite3.so.0 (make sqlite3), so the script must use
# Python's sqlite3 module and nothing else. The HDGL-SQL run must leave a store
# directory (signs.hdgl) behind: that proves it really ran on HDGL-SQL.
set -u
S=${1:?usage: compare.sh <script.py> [HDGL-SQL checkout]}
ROOT=${2:-.}
LIB=$(cd "$ROOT" && pwd)/sqlite3
W=${WORK:-/tmp/hdgl-compare}
mkdir -p "$W"
[ -f "$LIB/libsqlite3.so.0" ] || { echo "no $LIB/libsqlite3.so.0: run make sqlite3 in $ROOT"; exit 1; }

PY=""        # a python whose sqlite3 module loads libsqlite3.so.0 (not one with SQLite built in)
for p in ${PYTHON:-python3.13 python3.12 python3.11 /usr/bin/python3 python3}; do
    q=$(command -v "$p") || continue
    m=$("$q" -c 'import _sqlite3; print(_sqlite3.__file__)' 2>/dev/null) || continue
    ldd "$m" 2>/dev/null | grep -q 'libsqlite3\.so' && { PY=$q; break; }
done
[ -n "$PY" ] || { echo "no python3 whose sqlite3 module links libsqlite3.so.0"; exit 1; }

n=$(date +%s%N)
"$PY" "$S" "$W/real.$n.db" > "$W/real.txt" 2>&1
LD_LIBRARY_PATH=$LIB "$PY" "$S" "$W/hdgl.$n" > "$W/hdgl.txt" 2>&1
[ -f "$W/hdgl.$n/signs.hdgl" ] || { echo "FAIL: no HDGL-SQL store at $W/hdgl.$n (did not load HDGL-SQL, or the script deleted it)"; exit 1; }
if cmp -s "$W/real.txt" "$W/hdgl.txt"; then
    echo "SAME ($(wc -l < "$W/hdgl.txt") lines)"
else
    echo "DIFF (< SQLite, > HDGL-SQL)"; diff "$W/real.txt" "$W/hdgl.txt"; exit 1
fi
