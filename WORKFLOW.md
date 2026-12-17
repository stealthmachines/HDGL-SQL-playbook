# The loop for one change

## Know where things are

| Path | What lives there |
|------|------------------|
| `src/hdgl_sql.c` | SQL tokenizer, parser (`p_select_core`, `p_select`, `p_stmt`), AST (`stmt`, `srcdef`, `expr`), executor (`exec_select`, `exec_compound`, `run_stmt`), prepared statements and the fast lane (`fast_init`). |
| `src/hdgl_sqlite3.c` | The sqlite3 C API on top of `hdgl_*`: all 287 functions of the system `libsqlite3`, PRAGMA answers, user functions, hooks. |
| `include/compat/sqlite3.h` | SQLite's real constants and struct shapes, so bindings compile unchanged. |
| `include/hdgl_port.h` | The only OS-specific code (Windows file I/O, clocks). |
| `src/zchg_store.c` | Strand store and one sign per statement. CRLF. |
| `asm/` | Hand-written x86-64 store + SQL subset. Must stay byte-identical to the C build (`make test-asm*`). New SQL features are C-only unless asked. |
| `tests/test_sql.c` | SQL tests: `q(db, sql, "row|row;row")`, `qerr(db, sql, "message part")`. |
| `tests/bindings/` | Same script on SQLite and on HDGL-SQL for each language binding. |

## Steps

1. **Edit with a script, not by hand.** Write a small Python edit script that replaces exact strings and stops if a string is not found exactly once. Keeps big files safe and makes the edit repeatable.
2. **Build both libraries.** `make -s` builds `libhdglsql.a`; the sqlite3 shim is separate: `make -s sqlite3`. Forgetting the second one means testing old code.
3. **Compare against SQLite.** Put the queries in a Python script and run `scripts/compare.sh t.py`. It runs the script on real SQLite and on HDGL-SQL and diffs the output. Cover normal rows, NULLs, empty results, and the error messages.
4. **Pin the answer.** Turn the SQLite answers into `q(...)` / `qerr(...)` lines in `tests/test_sql.c` (generate them from SQLite with a script, never type expected values by hand).
5. **Run the suites that the change can touch**, then the whole battery before release (`scripts/verify-all.sh`).
6. **Update the README in the same change**: dialect, "Not in vN", Building targets, compatibility notes.

## Things a new SQL shape must also do
- The fast lane (`fast_init`) must refuse shapes it does not understand (compound SELECT, subquery sources).
- The strict "no such table" check at prepare (sqlite3 API only) must walk every part of a compound and every subquery.
- Reserved words: add new keywords (`UNION`, `CASE`, `END`, ...) to `RESERVED`, or they get taken as aliases.
- The asm build keeps working: `make test-asm test-asm-sql test-asm-prep`.

## Known, intended differences from SQLite
- A database is a **directory** (strand files + `signs.hdgl`), not one file.
- Integers past 64 bits stay exact and come back as TEXT digits; SQLite turns them into REAL.
- Through the native `hdgl_*` API a never-created table reads as empty; through the sqlite3 API it is `no such table`, as in SQLite.
