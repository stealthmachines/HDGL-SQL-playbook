# Lessons

Each of these happened once. The fix is now part of the process.

| What happened | Why | Now |
|---------------|-----|-----|
| A published branch was overwritten by a push command. | The command named an existing remote branch. | Releases go on a new branch; never give a command that changes a published branch or tag. |
| An assistant appeared as a contributor on GitHub. | Default commit trailers. | Commits as the owner only, trailers off, grep before handover. |
| A third-party hash slipped in as a benchmark yardstick. | "It's only for comparison." | No third-party algorithm anywhere in his code. Real SQLite as the thing to match is the one exception. |
| Python binding check "passed" but had run on real SQLite. | That Python had SQLite built into its module, so `LD_LIBRARY_PATH` did nothing. | The binding runner requires a signed HDGL-SQL store after the run, and picks a Python whose `_sqlite3` links `libsqlite3.so.0`. |
| .NET check "passed" on real SQLite. | It loads `libsqlite3.so`, and only `.so.0` was in the folder. | `make elf` adds the `libsqlite3.so` link; the store-directory proof catches it. |
| Integer cells from PRAGMA came back NULL through `sqlite3_column_text`. | Constant rows kept only the number, never its text. | Text is made on demand, as `sqlite3_value_text` does; checked through the C API, not only Python. |
| Compound SELECT recursed forever. | Each part was run with the "whole compound" entry point. | Parts run as single SELECTs; only the head runs the compound. |
| `.NET` build wrote `obj/` into the repo's test folder. | `dotnet build` puts `obj/` next to the project. | The runner copies the project to the scratch folder first. |
| wasm module failed to load in Node 22. | The old loader fetches the `.wasm` by URL. | Pass `wasmBinary`, or use `hdgl-sqlite3.single.js`. |
| Owner ran `hdglsql.exe` in the source folder. | The exe is in the binaries zip, not the source zip. | The handover says which zip holds what, and that it must be downloaded first. |
| A command pasted twice on one line failed. | Long commands, copied in a block. | One command per line; say "paste each once". |
