# laravel-arnie

Laravel's request lifecycle, written in [arnie](https://github.com/kamilludw/arnie). It follows Laravel's documented behaviour and contains no Laravel source. Not affiliated with Laravel.

[ROADMAP.md](ROADMAP.md) lists what is left of Laravel. [UPSTREAM.md](UPSTREAM.md) lists the arnie problems met on the way.

Needs arnie 0.98.0 to 0.99.1 built in `../arnie`, or pass `ARNIE=/path/to/arnie`. arnie supports only macOS on Apple silicon. Password hashing uses the `htpasswd` that ships with macOS.

```sh
make -j test
make
SESSION_SECURE_COOKIE=false build/tasks 8000
```

Register, then create an API token and use it:

```sh
U=http://127.0.0.1:8000
csrf() { awk '$6 == "XSRF-TOKEN" { print "X-XSRF-TOKEN: " $7 }' jar; }
curl -c jar $U/sanctum/csrf-cookie
curl -b jar -c jar -H "$(csrf)" $U/register -d 'name=Al&email=al@example.com&password=get to it&password_confirmation=get to it'
curl -b jar -c jar -H "$(csrf)" $U/tokens -d 'name=laptop'
curl -H 'Authorization: Bearer TOKEN' $U/tasks -d 'title=Get to the chopper'
```

## What exists

| Laravel | Here |
|---|---|
| `Route::apiResource`, groups with prefix, access and rate limit, 404, 405 with `Allow`, HEAD via GET | `LARAVEL/ROUTING` |
| Signed URLs with expiry (HMAC-SHA-256) | `LARAVEL/ROUTING` |
| Gates and policies: allow, deny with a reason, deny as not found | `LARAVEL/GATE` |
| Request input from query, form and JSON, trimmed, blank to null, cookies | `LARAVEL/HTTP` |
| `required nullable string integer boolean min max in email confirmed`, 422 body | `LARAVEL/VALIDATION` |
| Query builder with joins, grouping, aggregates and upsert, transactions, migrations with batches, status and rollback (SQLite) | `LARAVEL/DATABASE` |
| Eloquent models: casts, enums, hidden columns, timestamps, soft deletes, `belongsTo`, `hasMany`, `hasOne`, eager loading | `LARAVEL/BLUEPRINT`, `LARAVEL/MODEL` |
| `paginate`, `simplePaginate`, resource JSON with links and meta | `LARAVEL/PAGINATION` |
| `Cache` with the database store: `get put add increment remember forget flush` | `LARAVEL/CACHE` |
| Schema builder: columns, modifiers, indexes, foreign keys | `LARAVEL/SCHEMA` |
| `Hash::make`, `check`, `needsRehash` (bcrypt, compatible with PHP) | `LARAVEL/HASHING` |
| Database sessions, flash data, regenerate, invalidate, CSRF tokens | `LARAVEL/SESSION` |
| `RateLimiter` | `LARAVEL/LIMITER` |
| Register, login, remember me, password change, Sanctum-style API tokens with abilities | `LARAVEL/AUTH` |
| An application: routes, middleware, controllers, a policy | `APP`, `tasks.arn` |
| `artisan migrate`, `migrate:status`, `migrate:rollback`, `route:list` | `artisan.arn` |

| Route | Access |
|---|---|
| `GET /sanctum/csrf-cookie`, `POST /register`, `POST /login` | anyone |
| `POST /logout`, `PUT /user/password`, `GET /tokens`, `POST /tokens`, `DELETE /tokens/:int` | session |
| `GET /user`, `/tasks` resource | session or API token |

## Models

arnie has no reflection, so models are generated. Define them in `APP/BLUEPRINTS`, run `make models` and commit the result in `APP/MODELS`. A test fails when the two differ.

```
BLUEPRINT.DEFINE("post", "posts", [BLUEPRINT.WHOLE("author_id"), BLUEPRINT.TEXT("title"), BLUEPRINT.CHOICE("state", "draft,live")]).TIMESTAMPS().SOFT_DELETES().BELONGS_TO("author", "author", "author_id")
```

That gives a `POST` record and `CREATE_POST`, `FIND_POST`, `GET_POSTS`, `UPDATE_POST`, `DELETE_POST`, `RESTORE_POST`, `POST_JSON` and `POSTS_WITH_AUTHOR`, among others. `FIXTURES/BLOG` holds a full example.

* A misspelt column or a wrong type does not compile.
* An update writes only the columns that changed, so two processes changing different columns do not undo each other.
* A row that does not fit the definition is an error.
* Relations load for a whole list with one query. There is no lazy loading, so no hidden query per row.

## Security

* Passwords use bcrypt with cost 12. Ones over 72 bytes are refused, because bcrypt ignores the rest.
* The database holds only SHA-256 digests of session and API tokens. Tokens carry 315 random bits.
* Login replaces the session token. Logout deletes the session, and a request still running cannot bring it back.
* Send `remember` with a login or registration to stay logged in for 400 days. Each browser has its own token, stored only as a digest, and logging out forgets that browser alone. Laravel keeps one readable token per user.
* Changing the password ends every other session, remember token and API token of the user, including logins still running in another process. Laravel leaves API tokens alone.
* A login for an unknown address takes as long as one for a known address.
* Five login attempts a minute per address and client, five password changes a minute per user, 20 password hashes a minute per client.
* Sixty requests a minute per user, over all their sessions and API tokens. Responses carry `X-RateLimit-Limit` and `X-RateLimit-Remaining`.
* A route is for logged-in users unless its group says otherwise.
* Session writes need the CSRF token. Cookies are `SameSite=Lax`, and `Secure` unless switched off.
* An API token can be limited to `tasks:read` or `tasks:write` with `abilities`, separated by a space. Without `abilities` it can do everything its owner can with tasks. A request beyond them gets a 403.
* API tokens last 30 days. They cannot create or revoke tokens or change the password.

## Running it

| Variable | Default | Meaning |
|---|---|---|
| `SESSION_SECURE_COOKIE` | `true` | `false` allows cookies over plain HTTP |
| `TRUST_PROXY` | `false` | `true` takes the client address from the last `X-Forwarded-For` entry |

* **Put it behind a proxy** that ends TLS, buffers slow clients and appends to `X-Forwarded-For`, and set `TRUST_PROXY=true`. The server listens on 127.0.0.1 only. Without `TRUST_PROXY` all clients share one rate limit.
* **The proxy must send exactly one `X-Forwarded-For` line**, with the client last. arnie shows only the first line, so if the proxy adds a second one, clients can forge their address and avoid the rate limits.
* **Run it under a supervisor.** arnie has no way to catch a trap, so a bug such as an integer overflow ends the process.
* **Start it with `umask 077`**, and `build/artisan migrate` too. `tasks.db` is created in the working directory with default permissions.
* The server runs pending migrations when it starts. `build/artisan migrate:rollback --force` undoes the last batch and deletes its data, so stop the server first.
* Several processes can share one database on one machine.
* Errors go to stderr as JSON lines. Responses never contain the cause.

## Where arnie forces a different design

* **Routes name an action, not a closure.** Function values cannot go in lists or records, so `APP/kernel.arn` maps route names to controller functions.
* **Path parameters are `:int` and `:string`**, the forms `string.route` understands, not `{id}`.
* **Middleware is a route policy**, who may call and how often, that `APP/kernel.arn` applies. Lists cannot hold functions, so there is no chain of closures.
* **`orWhere` is `ANY([...])`**, always grouped, so it cannot loosen the conditions around it.
* **No container, facades or dynamic Eloquent properties.** They need reflection. Dependencies are passed as arguments.
* **Rules are enum values, not strings**, so a misspelt rule does not compile.
* **Validation messages use their own wording.** The 422 JSON shape matches.
* **Timestamps are Unix milliseconds** in integer columns.
* **Session values are text.**

## Known limits

* If the remember cookie is logging a browser in again at the very moment that browser logs out, in another process, the new session can outlive the logout. It ends after two idle hours or with a password change.
* When a session has expired, the next write gets a 419 even if the browser is remembered. Fetch `/sanctum/csrf-cookie` and send it again.
* One request at a time per process. A login holds it for about 0.35 seconds.
* 32 idle connections block others for up to ten seconds. The proxy prevents this.
* Bodies stop at 64 KiB in both directions. A larger response becomes a logged 500.
* After stopping, the port can stay busy for about 30 seconds.
* `arnie fmt` works only on files in the root.
