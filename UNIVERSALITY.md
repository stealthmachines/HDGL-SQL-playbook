# Running wherever SQLite runs

## The two ways in

Every SQLite binding gets SQLite in one of two ways, so HDGL-SQL offers both:

1. **Load the library.** The binding links the system `libsqlite3.so.0` / `sqlite3.dll`. HDGL-SQL builds a library with the same name and the same 287 functions (290 on Windows); put its folder first (`LD_LIBRARY_PATH`, or the DLL next to the program) and the binding runs on HDGL-SQL unchanged.
2. **Compile the one file.** The binding compiles SQLite's `sqlite3.c` into itself. `make amalgamation` writes `dist/amalgamation/sqlite3.c` + `sqlite3.h` (all headers and sources in one file); build the binding from that instead.

What makes this work:
- **Symbol parity.** The shim exports exactly the function set of the real library. Check with `nm -D --defined-only` against the system `libsqlite3.so.0`. Bindings like PHP refuse to load if one symbol is missing.
- **Header parity.** `include/compat/sqlite3.h` carries SQLite's real constants and struct shapes (vtab, vfs, mutex, ...). Bindings that compile against it (better-sqlite3) need them even when the calls just return an error.
- **Behaviour bindings rely on:** `sqlite_master`, `PRAGMA table_info` and friends, `BEGIN DEFERRED`, savepoints, extended result codes, `last_insert_rowid()` as SQL, `sqlite3_libversion` reporting a modern 3.x.

## Build targets

| Target | Output |
|--------|--------|
| `make amalgamation` | `dist/amalgamation/sqlite3.c` + `sqlite3.h` |
| `make elf` | `dist/linux-x86_64`: static `hdglsql`, `hdgl_resign`; `libsqlite3.so.0` + `libsqlite3.so` link; `libhdglsql.a`; `sqlite3.h` (built for plain x86-64) |
| `make elf-arm64` | the same for arm64 (cross gcc); test under `qemu-aarch64-static` |
| `make windows` | `dist/windows-x86_64`: `hdglsql.exe`, `hdgl_resign.exe`, `sqlite3.dll`, `sqlite3.def`, `libsqlite3.dll.a` (mingw-w64; needs only KERNEL32 + msvcrt) |
| `make wasm` | `dist/wasm`: `hdgl-sqlite3.js` + `.wasm`, and `hdgl-sqlite3.single.js` (wasm inside; easiest in Node) |
| `make sqljs SQLJS=<checkout>` | sql.js's own API on HDGL-SQL (`tools/sqljs/build.sh` swaps sql.js's three single-file lines for a pack/unpack of the store directory) |

## Bindings and how each is checked

`sh tests/bindings/run.sh` runs each binding's script on SQLite and on HDGL-SQL and diffs the output. The HDGL-SQL run must leave a signed store directory behind (`signs.hdgl`): if it produced a SQLite file instead, the binding never loaded HDGL-SQL and the check fails. That proof caught two false passes already (see LESSONS.md).

| Binding | Way in | Needs |
|---------|--------|-------|
| Python `sqlite3` | library | a Python whose `_sqlite3` links `libsqlite3.so.0` (not one with SQLite built in) |
| C / C++ (SQLiteCpp) | library | `SQLITECPP=<checkout>` |
| PHP `SQLite3` + `PDO_SQLITE` | library | php with both extensions |
| Ruby `sqlite3` gem | library | gem built with `--enable-system-libraries` |
| Go `mattn/go-sqlite3` | library | build with `-tags libsqlite3` |
| Rust `rusqlite` | library (or `bundled` + one file) | cargo |
| .NET `Microsoft.Data.Sqlite.Core` + `SQLitePCLRaw.provider.sqlite3` | library | the `libsqlite3.so` link (it loads that name) |
| Java/Kotlin `sqlite-jdbc` | library, via its own JNI glue (`NativeDB.c`) built against the system library | `SQLITE_JDBC=<jars + source as src/>` |
| Node `better-sqlite3` | one file | `npx node-gyp rebuild --release --sqlite3=<dir with sqlite3.c/h>`; rebuild after every engine change |
| sql.js | one file, wasm | `make sqljs`, real sql.js from npm to compare |
| wasm C API | one file | `make wasm`; fixed expected output |

## Not ports, and what to say instead
- Pure rewrites (`modernc.org/sqlite`, Limbo/Turso, the official SQLite WASM build) carry their own engine and cannot load another library. Point Go users to go-sqlite3 with `-tags libsqlite3`, Rust users to rusqlite, browser users to sql.js on HDGL-SQL.
- `bun:sqlite` can swap the library only on macOS.
- `System.Data.SQLite` ships SQLite inside its interop DLL; use Microsoft.Data.Sqlite + `SQLitePCLRaw.provider.sqlite3`.
