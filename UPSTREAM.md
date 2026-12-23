# Problems met in arnie

Found with 0.98.0 and 0.99.0 on macOS arm64. Numbers are issues in [kamilludw/arnie](https://github.com/kamilludw/arnie/issues). When one is fixed, remove its workaround here.

| Issue | Problem | Workaround here |
|---|---|---|
| 2 | A restart can wait about 30 seconds for the port | none |
| 3 | `fmt` cannot format nested modules with imports | format a copy of the module in a root beside `LARAVEL` |
| 9 | No bitwise operators | nibble table in `LARAVEL/SUPPORT/sha256.arn` |
| 12 | `ioSqlExec` refuses some valid `ALTER TABLE ADD COLUMN` | `EXECUTE` in `LARAVEL/DATABASE/migrator.arn` prepares and steps |
| 13 | One failed accept ends `ioHttpServe` | `ACCEPT` in `tasks.arn` tries again |
| 14 | Bad requests and oversized responses get no answer | `SEND` in `LARAVEL/HTTP/exchange.arn` checks responses first |
| 15 | Misspelt names in double quotes become text | the query builder quotes with backticks |
| 16 | Foreign keys off, no wait for locks | `DATABASE.CONFIGURE` |
| 17 | No hash, HMAC, password hash or constant-time comparison | SHA-256 in arnie, bcrypt through `htpasswd`, digests compared |
| 18 | A constraint violation looks like any failed write | `ADD` in `LARAVEL/AUTH/users.arn` checks inside a transaction |
| 19 | No column types, `REAL` or `BLOB` | `READ_CELL` in `LARAVEL/DATABASE/connection.arn` tries an integer first |
| 20 | `ioRun` cannot write to stdin | secrets go through the child's environment |
| 21 | Only the first of several headers with one name is visible | the proxy must send a single `X-Forwarded-For` |
| 22 | A slow handler blocks every other request | several processes on different ports |
| 23 | A trap in a handler ends the server | a supervisor |
| 24 | Bodies stop at 64 KiB | short pages and names |
| 25 | `IoError` has `Timeout` only in some programs | `SUPPORT.ERROR_NAME` compares instead of matching |
| 26 | `NO FEAR` cannot check an error and use its result | test helpers |
| 27 | `TAKE IT BACK` cannot forward several results | bind, check, return |
| 28 | Lists cannot hold maps | `LAYER` in `LARAVEL/SESSION/values.arn` |

## Not filed yet

* A statement takes at most 64 bindings. SQLite allows 32,766. Lists of numbers go into the SQL text instead, see `SET` in `LARAVEL/DATABASE/conditions.arn`. A list of more than 64 texts fails.
* A program cannot catch SIGTERM. A supervisor that stops a worker always interrupts its job. `queue:restart` stops workers cleanly instead.
* Function types take only scalars, so a library cannot hand a record to a callback. The worker loop is in `APP/worker.arn` instead of `LARAVEL/QUEUE`.
* A request body over 65,536 bytes ends in a connection reset. The client never gets a 413, so it cannot tell the user why.
* No call deletes a file, creates a directory or renames one. `LARAVEL/STORAGE` starts `/bin/rm` and `/bin/mkdir` instead, one process per file.
* A failed `ioKind` is always `Open`, so nothing at a path looks the same as a directory that may not be read.
* `ioMultipart` refuses file names that are not ASCII, which browsers send as plain UTF-8, and names with an escaped quote. It also reads only from an open file, so a request body must be written to disk first, and its callback has no way to hand back the data. `LARAVEL/HTTP/multipart.arn` parses forms itself.
* `arnie test` hands the place of a failure over through stderr. When a failing test has also written to stderr, as anything that logs does, the runner prints `cannot execute or capture test` and skips every test after it.
* A byte outside ASCII in any request header, even one that nobody reads, closes the connection without an answer. HTTP allows such bytes.
* 0.98.0 cannot ignore the value in `REPEAT KEY, _ in MAP`. 0.99.1 can.
* There are no multi-line expressions, so a long list or map is one long line. Translations use one `map.put` per line instead.
* `string.html` knows six tags and reads its template at run time, so pages need the compiler in `LARAVEL/VIEW`.
* A listener queues at most 16 connections that wait to be accepted, and there is no way to ask for more. On macOS a short burst beyond that is reset. `LARAVEL/BROADCASTING` accepts all that wait in every round.
* No call waits for several sockets at once, so a server with many connections must ask each one in turn, 40 times a second.
* `ioTcpAccept` ties the connection to the function that called it, so accepting cannot move out of the main loop. This follows from the rule for all handles, but makes that loop long.
* Enum payloads take only scalars. A parser cannot return "incomplete", "broken" or a record as one enum, so `READING` in `LARAVEL/BROADCASTING/frames.arn` has two optional fields instead.
* Records have no update syntax. Changing one field means naming them all.
