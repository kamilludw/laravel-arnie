# Problems met in arnie

Found with 0.98.0 and 0.99.0 on macOS arm64. Not reported yet unless an issue number is given.

## Bugs

1. **`ioSqlExec` refuses valid `ALTER TABLE ... ADD COLUMN`.** It returns `IoError.Argument` on any `STRICT` table, and on ordinary tables when the column has a `CHECK`. `src/sqlite.h` treats a non-zero `sqlite3_column_count` as a query, but SQLite reports one column for these statements.
   *Reproduce:* `create table t (a integer) strict`, then `alter table t add column b integer`.
   *Workaround:* `EXECUTE` in `LARAVEL/DATABASE/migrator.arn` prepares and steps instead.
2. **One failed `accept` ends `ioHttpServe`** with `IoError.Open`, and a failed `poll` with `IoError.Read`. A passing shortage of file descriptors therefore stops a server that treats errors as final.
   *Reproduce:* `ulimit -n 36`, 32 connection slots, open 45 connections.
   *Workaround:* `ACCEPT` in `tasks.arn` tries again.
3. **A response the server cannot send drops the connection** without any answer, for example a body over 65,536 bytes. A 500 would tell the client what happened.
   *Workaround:* `SEND` in `LARAVEL/HTTP/exchange.arn` checks first.
4. **A malformed request gets no 400.** The connection closes with no bytes sent. A `Cookie` header with a byte above 127 is enough.
5. **`ioTcpListen` sets no `SO_REUSEADDR`**, so a restart can wait about 30 seconds. Issue 2.
6. **`fmt` cannot resolve imports in nested modules.** Issue 3.

## Unsafe defaults

7. **`ioSqlOpen` accepts double-quoted string literals.** A misspelt `"column"` silently becomes text. `SQLITE_DBCONFIG_DQS_DML` and `SQLITE_DBCONFIG_DQS_DDL` turn this off.
   *Workaround:* the query builder quotes names with backticks.
8. **`ioSqlOpen` leaves foreign keys unenforced and the busy timeout at zero.** This is SQLite's own default, but it deserves a line in the guide.
   *Workaround:* `DATABASE.CONFIGURE`.

## Missing pieces that forced a detour

9. **No hash, HMAC, password hash or constant-time comparison.** SHA-256 is written in arnie here, and bcrypt runs `htpasswd`. This matters most: every web application needs it.
10. **No bitwise operators.** SHA-256 uses a table of nibble pairs. Issue 9.
11. **SQLite errors carry no detail.** A broken unique constraint looks like a full disk, so uniqueness needs a locked check before the insert.
12. **No way to ask for a column's type.** A failed integer read is taken to mean text. `REAL` and `BLOB` values cannot be read.
13. **`ioRun` cannot write to the child's stdin**, so secrets must go through its environment.
14. **The HTTP server exposes no peer address**, so rate limits need a proxy header.
15. **The HTTP server runs handlers one at a time.** A 0.35 second password check holds up everyone.
16. **A trap in a handler ends the server.** Nothing can catch it.
17. **Requests and responses stop at 64 KiB.**

## Language friction

18. **`IoError` gains `Timeout` only in programs that use timed calls**, so a library cannot match every variant and still compile everywhere.
19. **`NO FEAR` cannot check an error and use its result in one expression.** `NO FEAR ERR == NO CHANCE && COUNT == 5` is E020, so tests need a helper for each call with several results.
20. **`TAKE IT BACK` cannot forward a call with several results.** It must be bound, checked and returned.
21. **Lists cannot hold maps**, only records that contain them.
