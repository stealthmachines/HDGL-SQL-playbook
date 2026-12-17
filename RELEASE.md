# Releasing a version

## 1. Verify everything
`scripts/verify-all.sh <HDGL-SQL checkout>` builds every target and runs every suite and binding. All must pass. Also:
- Windows binaries cannot run on a Linux build machine (wine crashed there): check `objdump -p dist/windows-x86_64/sqlite3.dll` (290 `sqlite3_` exports, DLLs: KERNEL32 + msvcrt only) and ask the owner to run `hdglsql.exe` from the binaries zip. Say plainly that it was not run.
- Fresh clone of the release branch: `make`, `make test-sql`, `make test-sqlite3-c`, `make test-asm-sql` pass.

## 2. Label the version
- README: a "what is new since v0.(N-1)" list at the top, the SQL dialect, "Not in v0.N", Building targets, compatibility table. The README must match the code on the day of release.
- Version strings: `SQLITE_SOURCE_ID` in `include/compat/sqlite3.h`, the shell banner in `tools/hdglsql.c`, file headers, error messages that name the version.
- Leave historical notes ("one sign per statement (v0.4)") as they are.

## 3. Commit and package
```sh
git checkout -b v0.N            # from the last released branch
git add <only source, tests, docs>  # never dist/, obj/, binaries
git -c user.name="Josef Kulovany" -c user.email="<his GitHub email>" commit
scripts/package.sh <checkout> v0.N <previous release branch> <out dir>
```
`package.sh` writes the bundle (`origin/v0.2..v0.N`, verified), a source zip (`git archive`), a binaries zip (`dist/` without build scraps, with a README.txt), and the numbered patch, then prints the owner's commands.

## 4. Hand over
Attach the bundle, both zips and the patch. Give the commands, one per line, and remind him to paste each once (two on one line fails):
```
git fetch C:\Users\Owner\Downloads\HDGL-SQL-v0.N.bundle v0.N:v0.N
git push origin refs/heads/v0.N:refs/heads/v0.N
git tag -a v0.N v0.N -m "HDGL-SQL v0.N"
git push origin refs/tags/v0.N
```
Tell him which zip holds what: the source zip has no binaries; `hdglsql.exe` is in the binaries zip under `windows-x86_64`, and that zip must be downloaded before PowerShell can unpack it.

## 5. Record
Write the commit id, branch, files and open gaps to the project's notes so the next worker knows the state.
