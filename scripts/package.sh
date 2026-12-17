#!/bin/sh
# Package a finished release branch for the owner to push himself.
#
#   sh scripts/package.sh <HDGL-SQL checkout> <branch, e.g. v0.5> <previous release, e.g. v0.4> <out dir>
#
# Writes: HDGL-SQL-<branch>.bundle (origin/v0.2..<branch>, verified),
#         HDGL-SQL-<branch>.zip (source, git archive),
#         HDGL-SQL-<branch>-binaries.zip (dist/ without build scraps),
#         the numbered patch(es) since <previous>,
# then checks authorship and prints the owner's push commands.
set -eu
ROOT=$(cd "${1:?checkout}" && pwd); B=${2:?branch}; PREV=${3:?previous release}; OUT=${4:?out dir}
mkdir -p "$OUT"; OUT=$(cd "$OUT" && pwd)
cd "$ROOT"

# authorship: the owner only, no other names
bad=$(git log --format='%an <%ae>|%cn <%ce>' "$PREV..$B" | grep -v '^Josef Kulovany <[^>]*>|Josef Kulovany <[^>]*>$' || true)
[ -z "$bad" ] || { echo "commits by someone else:"; echo "$bad"; exit 1; }
if git log --format=%B "$PREV..$B" | grep -qiE '^(co-authored-by|signed-off-by|[a-z-]*session[a-z-]*):'; then echo "a commit message names someone else"; exit 1; fi

git bundle create "$OUT/HDGL-SQL-$B.bundle" "origin/v0.2..$B"
git bundle verify "$OUT/HDGL-SQL-$B.bundle" >/dev/null
git archive --format=zip --prefix="HDGL-SQL-$B/" -o "$OUT/HDGL-SQL-$B.zip" "$B"
last=$(ls "$OUT"/[0-9][0-9][0-9][0-9]-*.patch 2>/dev/null | sed 's|.*/||' | cut -c1-4 | sort -n | tail -1)
git format-patch -q --start-number $(( ${last:-0} + 1 )) "$PREV..$B" -o "$OUT"

if [ -d dist ]; then
    S=$(mktemp -d); D=$S/HDGL-SQL-$B-binaries; mkdir -p "$D"
    for d in linux-x86_64 linux-arm64 windows-x86_64 wasm amalgamation; do [ -d "dist/$d" ] && cp -r "dist/$d" "$D/"; done
    if [ -f dist/sqljs/sql-wasm.js ]; then mkdir -p "$D/sqljs"; cp dist/sqljs/sql-wasm.js dist/sqljs/sql-wasm.wasm "$D/sqljs/"; fi
    find "$D" -name '*.o' -exec rm -f {} +
    printf 'HDGL-SQL %s binaries (branch %s, commit %s)\nSee the README of the source for what each folder holds.\n' "$B" "$B" "$(git rev-parse --short "$B")" > "$D/README.txt"
    (cd "$S" && zip -qry "$OUT/HDGL-SQL-$B-binaries.zip" "HDGL-SQL-$B-binaries")
fi

ls -la "$OUT" | grep -E "$B|\.patch$"
cat <<EOF

Owner's commands (PowerShell, in his HDGL-SQL folder; paste each line once):
git fetch C:\\Users\\Owner\\Downloads\\HDGL-SQL-$B.bundle $B:$B
git push origin refs/heads/$B:refs/heads/$B
git tag -a $B $B -m "HDGL-SQL $B"
git push origin refs/tags/$B
EOF
