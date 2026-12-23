# laravel-arnie

Laravel's request lifecycle, written in [arnie](https://github.com/kamilludw/arnie). It follows Laravel's documented behaviour and contains no Laravel source. Not affiliated with Laravel.

[ROADMAP.md](ROADMAP.md) lists what is left of Laravel. [UPSTREAM.md](UPSTREAM.md) lists the arnie problems met on the way.

Needs arnie 0.98.0 to 0.99.1 built in `../arnie`, or pass `ARNIE=/path/to/arnie`. arnie supports only macOS on Apple silicon. Password hashing uses the `htpasswd` that ships with macOS.

```sh
make -j test
make
export APP_KEY=$(build/artisan key:generate)
SESSION_SECURE_COOKIE=false build/tasks 8000
```

The server only queues mail. Run a worker beside it, in the same directory and with the same `APP_KEY`, to send it, and the scheduler, which deletes what has expired. Each needs a terminal of its own:

```sh
build/artisan queue:work
build/artisan schedule:work
```

`build/artisan broadcasting:start --port=8080` is only needed for clients that want to hear of changes at once.

Then open <http://127.0.0.1:8000>. The same routes answer programs with JSON. Register, open the link that arrives in `mail.eml`, then create an API token and use it:

```sh
U=http://127.0.0.1:8000
csrf() { awk '$6 == "XSRF-TOKEN" { print "X-XSRF-TOKEN: " $7 }' jar; }
curl -c jar $U/sanctum/csrf-cookie
curl -b jar -c jar -H "$(csrf)" $U/register -d 'name=Al&email=al@example.com&password=get to it&password_confirmation=get to it'
sleep 4
curl -b jar -c jar "$(grep -om1 'http://.*' mail.eml | tr -d '\r')"
curl -b jar -c jar -H "$(csrf)" $U/tokens -d 'name=laptop'
curl -H 'Authorization: Bearer TOKEN' $U/tasks -d 'title=Get to the chopper'
curl -H 'Authorization: Bearer TOKEN' $U/tasks/1/attachments -F 'file=@README.md'
```

## What exists

| Laravel | Here |
|---|---|
| `Route::apiResource`, groups with prefix, access and rate limit, 404, 405 with `Allow`, HEAD via GET | `LARAVEL/ROUTING` |
| Signed URLs with expiry (HMAC-SHA-256) | `LARAVEL/ROUTING` |
| Blade templates: `{{ }}`, `{!! !!}`, `@if`, `@unless`, `@foreach`, `@forelse`, `@extends`, `@section`, `@yield`, `@include`, `@csrf`, `@method`, `@error`, `@checked`, `@selected`, `@disabled`, `@lang`, `@choice` | `LARAVEL/VIEW` |
| Gates and policies: allow, deny with a reason, deny as not found | `LARAVEL/GATE` |
| Request input from query, form, multipart form and JSON, trimmed, blank to null, cookies, uploaded files, downloads | `LARAVEL/HTTP` |
| Translations with placeholders and plurals, `Accept-Language` | `LARAVEL/LANG` |
| Notifications by mail and in the database | `LARAVEL/NOTIFICATION` |
| Broadcasting: public, private and presence channels, client events, `toOthers`, a WebSocket server for the Pusher protocol like Reverb | `LARAVEL/BROADCASTING` |
| `required required_if required_unless required_with required_with_all required_without required_without_all present filled prohibited nullable accepted declined string integer boolean min max size gt gte lt lte between digits in not_in starts_with ends_with json same different confirmed email url uuid ip alpha:ascii alpha_num:ascii date before before_or_equal after after_or_equal unique exists`, 422 body, files by type and size | `LARAVEL/VALIDATION` |
| Query builder with joins, grouping, aggregates, distinct, unions, subqueries and upsert, transactions, migrations with batches, status and rollback (SQLite) | `LARAVEL/DATABASE` |
| Eloquent models: casts, enums, hidden columns, timestamps, soft deletes, `belongsTo`, `hasMany`, `hasOne`, `belongsToMany` with `attach`, `detach` and `sync`, eager loading | `LARAVEL/BLUEPRINT`, `LARAVEL/MODEL` |
| `paginate`, `simplePaginate`, `cursorPaginate`, resource JSON with links and meta | `LARAVEL/PAGINATION` |
| `Cache` with the database store: `get many pull put putMany add increment remember forget flush`, atomic locks, tags | `LARAVEL/CACHE` |
| Schema builder: columns, modifiers, indexes, foreign keys | `LARAVEL/SCHEMA` |
| `Hash::make`, `check`, `needsRehash` (bcrypt, compatible with PHP) | `LARAVEL/HASHING` |
| Database sessions, flash data, regenerate, invalidate, CSRF tokens | `LARAVEL/SESSION` |
| `RateLimiter` | `LARAVEL/LIMITER` |
| `Storage` with a local disk: `put get exists size delete copy move files` | `LARAVEL/STORAGE` |
| `Mail` with a file and an SMTP mailer: several recipients, copies, reply-to, names, text, HTML, images in it, attachments | `LARAVEL/MAIL` |
| Queues with a database driver: delays, named queues, tries with backoff, unique jobs, chains, failed jobs | `LARAVEL/QUEUE` |
| Scheduler with cron expressions, one server at a time, no overlap | `LARAVEL/SCHEDULE` |
| Register, login, remember me, email verification, password change and reset, Sanctum-style API tokens with abilities | `LARAVEL/AUTH` |
| An application: routes, middleware, controllers, a policy, events, jobs, a schedule | `APP`, `tasks.arn` |
| `artisan migrate`, `migrate:status`, `migrate:rollback`, `route:list`, `key:generate` | `artisan.arn` |
| `queue:work`, `queue:restart`, `queue:monitor`, `queue:failed`, `queue:retry`, `queue:forget`, `queue:prune-failed`, `queue:clear` | `artisan.arn` |
| `schedule:work`, `schedule:run`, `schedule:list` | `artisan.arn` |
| `broadcasting:start` | `artisan.arn` |

| Route | Access |
|---|---|
| pages: `/login`, `/register`, `/forgot-password`, `/reset-password` | anyone |
| pages: `/tasks`, `/tasks/:int`, `/account` | session |
| `GET /sanctum/csrf-cookie`, `POST /register`, `POST /login`, `POST /forgot-password`, `POST /reset-password` | anyone |
| `POST /logout`, `PUT /user/password`, `GET /email/verify/:int/:string`, `POST /email/verification-notification`, `GET /tokens`, `DELETE /tokens/:int`, `GET /notifications`, `POST /notifications/read`, `POST /notifications/:int/read`, `DELETE /notifications/:int` | session |
| `POST /tokens` | session, verified address |
| `GET /user`, `POST /broadcasting/auth`, `/tasks` resource, `/tasks/:int/attachments` to list, upload, download and delete | session or API token |

## Models

arnie has no reflection, so models are generated. Define them in `APP/BLUEPRINTS`, run `make models` and commit the result in `APP/MODELS`. A test fails when the two differ.

```
BLUEPRINT.DEFINE("post", "posts", [BLUEPRINT.WHOLE("author_id"), BLUEPRINT.TEXT("title"), BLUEPRINT.CHOICE("state", "draft,live")]).TIMESTAMPS().SOFT_DELETES().BELONGS_TO("author", "author", "author_id")
```

That gives a `POST` record and `CREATE_POST`, `FIND_POST`, `GET_POSTS`, `UPDATE_POST`, `DELETE_POST`, `RESTORE_POST`, `POST_JSON` and `POSTS_WITH_AUTHOR`, among others. `FIXTURES/BLOG` holds a full example.

* A misspelt column or a wrong type does not compile.
* An update writes only the columns that changed, so two processes changing different columns do not undo each other.
* A row that does not fit the definition is an error.
* Relations load for a whole list with one query, `belongsToMany` with two. There is no lazy loading, so no hidden query per row.
* `BELONGS_TO_MANY("tags", "tag", "post_tag", "post_id", "tag_id")` also gives `POST_TAGS()`, which names the table of pairs: `MODEL.SYNC(DB, MODELS.POST_TAGS(), POST.ID, [1, 2])`. That table needs a unique index on both columns, so attaching twice does nothing, where Laravel adds a second row.

## Queries

```
STAY HERE BUYERS = DATABASE.TABLE("sales").WHERE("amount", DATABASE.OPERATOR.GREATER, DATABASE.CELL.NUMBER(9)).SELECT(["user_id"])
STAY HERE OTHERS = DATABASE.TABLE("users").MATCHING(DATABASE.NOT(DATABASE.AMONG_ROWS("id", BUYERS))).SELECT(["name"])
STAY HERE ALL = DATABASE.FROM_ROWS(DATABASE.UNION(FIRST, SECOND), "people").ORDER_BY("name", AFFIRMATIVE).LIMIT(10).SELECT(["name"])
```

* `HAS_ROWS` is `whereExists`. With `COLUMNS` the inner query can refer to the row of the outer one.
* A `null` among the rows of `AMONG_ROWS` makes `NOT` match nothing. That is how SQL works, in Laravel too.
* `AVG` gives a text such as `2.5`, because arnie cannot read fractions from the database.
* `CURSOR_PAGINATE` takes the order as a list of columns that together are unique. Rows that come or go never make others repeat or go missing. The columns may hold `null`, which Laravel's version loses.

## Views

Templates live in `APP/VIEWS/*.blade`. Run `make views` after a change and commit `APP/VIEWS/views.arn`, which holds one function for each. A test fails when the two differ.

```blade
@props(TITLE: string, TAGS: [string], CSRF: string)
@extends(LAYOUT(TITLE, BODY))
@section(BODY)
@forelse(TAGS as TAG)
<a href="/tags/{{ TAG }}">{{ TAG }}</a>
@empty
<p>None yet.</p>
@endforelse
<form method="post" action="/tags">@csrf <button>Add</button></form>
@endsection
```

* `@props` declares what a view needs, with types. A misspelt or forgotten value does not compile. `@csrf` needs a prop `CSRF`, and `@error` a prop `ERRORS`.
* Expressions are arnie. `@use(APP.MODELS)` imports a module. Sections, layouts and included views are values and functions: `@yield(CONTENT)` prints a prop of type `VIEW.HTML`.
* `{{ }}` escapes. `{!! !!}` takes only `VIEW.HTML`, so plain text cannot get in by mistake.
* Escaping does not help everywhere, so a value does not compile inside a script, a style, an event handler, an unquoted attribute or an HTML comment, nor at the start of a link, where it could be `javascript:`. For a whole URL write `{{ VIEW.SAFE_URL(URL) }}`. Blade allows all of these.
* A block must leave tags and quotes as it found them.
* A directive that touches a word, as in `done@endif`, is an error. Blade prints it as text.
* Errors in a template name its line. Errors in an expression name the line in `views.arn`.

A request that accepts `text/html` gets pages from the same actions that answer programs with JSON: `APP/browser.arn` turns their answers into redirects, errors beside the fields, or a page that explains the problem.

## Languages

The lines of the application are in `APP/WORDING`, one function for each language. It has English and Polish. To add one, write its function and name it in `locale.arn`. A test compares the keys, placeholders and plural forms of the languages, and another looks for keys that are used but do not exist.

```
WORDS.GET("mail.changed.text", {"url": URL})
WORDS.CHOICE("task.bytes", SIZE, {})
```

* `:name`, `:Name` and `:NAME` take a value as it is, with a capital or in capitals. A value that looks like a placeholder stays text.
* A plural line has its forms separated by `|`, in the order Laravel uses, and can start one with `{0}` or `[2,*]`.
* In a template write `@lang("nav.tasks")` or `@choice("task.bytes", SIZE)`. The view needs a prop `WORDS`. Both escape the line and its values. Blade's `@lang` does not.
* Pages, validation messages and mail follow the browser's `Accept-Language`. A queued mail keeps the language of the request that caused it.
* Errors meant for programs, such as `Not Found`, and the output of `artisan` are always English.

## Notifications

```
NOTIFICATION.WRITE(WORDS, "Reset your password").LINE("Open this link.").ACTION("Choose a password", URL).MAIL(FROM, TO)
NOTIFICATION.NOTIFY(DB, USER.ID, "token-created", NAME, NOW)
```

* A letter becomes a mail with a text and an HTML version. It loads nothing from the network.
* `NOTIFY` leaves a notice for a user, with a kind and one text. The words come when it is read, in the language of the reader.
* The account page and `GET /notifications` show the latest 20 notices: password changes and new API tokens. The scheduler deletes them after 90 days.

## Broadcasting

```
BROADCASTING.BROADCAST(DB, BROADCASTING.NEWS(CHANNEL = "private-tasks.1", EVENT = "task.deleted", DATA = "\{\"id\":7\}", EXCEPT = REQUEST.SOCKET), NOW)
```

`broadcasting:start` serves WebSockets and speaks the Pusher protocol, version 5 to 7, which Laravel Echo uses. It is tested with plain WebSocket clients, not with Echo itself. A client connects to `ws://127.0.0.1:8080/app/tasks?protocol=7`, is told its socket id and then subscribes:

```js
const { auth } = await post('/broadcasting/auth', { socket_id, channel_name: 'private-tasks.1' })
socket.send(JSON.stringify({ event: 'pusher:subscribe', data: { channel: 'private-tasks.1', auth } }))
```

| Channel | Events | Who may listen |
|---|---|---|
| `private-tasks.ID` of the user | `task.created`, `task.updated`, `task.deleted` | the user, and API tokens with `tasks:read` |
| `private-notices.ID` of the user | `notice.left` | the user |

* Events wait in the database, so one that is broadcast in a transaction leaves when that commits, and never if it is rolled back. Clients have it about 30 ms later.
* A client that sends its socket id as `X-Socket-ID` does not hear of its own changes.
* Nothing is kept for clients that are away. After connecting again they should load the current state.
* A server takes 1,000 clients, an event 10,000 bytes, a client 100 channels and ten client events a second. A silent client is asked for a sign of life after 60 seconds and dropped after 90.
* A signature is only for one socket id and channel. Whoever listens keeps listening until the connection ends, even after a logout or password change, as in Laravel.
* Anyone may listen to a channel without the prefix `private-` or `presence-`. The application uses none.

## Queues

```
QUEUE.PUSH(DB, QUEUE.NEW("mail.verification", "42").TRIES(5).BACKOFF([10000, 60000]), NOW)
```

`PERFORM` in `APP/jobs.arn` maps the name to the code that runs it and says whether the job is `DONE`, should run `AGAIN` or has `FAILED`.

* A job pushed in a transaction exists only once that commits.
* Each job goes to one worker. When a worker dies, the job runs again after 90 seconds, so a job can run twice and must stand that.
* A worker that took longer than that cannot remove or repeat the job once another worker has it. Laravel's database driver does not check this.
* A job that used up its tries moves to `failed_jobs` with the reason. `queue:retry` puts it back with all its tries.
* `QUEUE.NEW("report", "7").UNIQUE("7")` is not queued while a job with the same name and key waits or runs. `PUSH` then returns no id. The key goes with the job, so no lock can be left behind, and Laravel's `uniqueFor` is not needed.
* `A.THEN(B).THEN(C)` is a chain. `B` is queued in the same transaction that removes `A`, so none is lost or doubled. When one fails, the rest waits with it in `failed_jobs`, and `queue:retry` resumes the chain.
* A unique job that failed is no longer unique when it is tried again, and `UNIQUE` has no effect inside a chain.
* Payloads are readable in the database, so they hold ids and addresses, never tokens. The worker makes the token of a reset link when it sends the mail.

## Cache locks and tags

```
STAY HERE OWNER, ERR = CACHE.WAIT_FOR_LOCK(DB, "report", 60000, 5000)
```

That waits up to five seconds for a lock that lasts a minute. `OWNER` is absent when someone else kept it.

* Only the owner can `RELEASE` or `REFRESH` a lock. Both say whether it still was theirs.
* A lock ends by itself, so work that can take longer must refresh it and stop when that fails.
* Locks have their own table. `CACHE.FLUSH` does not drop them.
* `PUT_TAGGED` stores a value with tags and `FLUSH_TAGS` removes all values with any of them. Unlike in Laravel, tags are not needed to read the value. Flushing by tag reads the whole cache.

## Files

```
STORAGE.PUT(FILES, "attachments/{TOKEN}", FILE.DATA)
```

* Paths cannot leave the disk, and links on it are never followed.
* A file is replaced in one step, so no reader sees half of it. Only the user of the server can read it.
* `REQUEST.FILES` holds uploads. `NAME` comes from the sender, so never use it as a path. `TYPE` comes from the content, whatever the sender said.
* `HTTP.DOWNLOAD` makes the browser save a file and never show it as a page.
* A task can have 20 files of up to 60,000 bytes: PNG, JPEG, GIF, WebP, PDF or text.
* Deleting an attachment or its task queues a job in the same transaction, and the worker deletes the files.

## Mail

```
MAIL.WRITE(FROM, TO, "Report", "See the file.").WITH_HTML("<p>See the file.</p>").ATTACH("report.pdf", "application/pdf", DATA)
MAIL.WRITE(FROM, TO, "Chart", "See it in HTML.").SENT_BY("Reports").CC("ann@example.com", "Ann").BCC("log@example.com").REPLY_TO("help@example.com", "Help").WITH_HTML("<img src=\"cid:chart.png\">").EMBED("chart.png", "image/png", PNG)
```

* There is always a text version. Write the HTML as a view, or escape every value with `VIEW.ESCAPED`.
* The relay must take every recipient, or nobody gets the message and the job tries again.
* The name of an embedded image has only letters, digits, dots, hyphens and underscores. The HTML refers to it in double quotes.
* An address must be ASCII. Names and subjects can have any letters.
* An attachment with a malformed name or type is an error, so neither can add headers or recipients.

## Events and the scheduler

`ANNOUNCE` in `APP/events.arn` maps each event to its listeners, which are jobs. An event without a listener does not compile.

`SCHEDULED` in `APP/schedule.arn` pairs cron expressions with jobs:

```
SCHEDULE.TASK(CRON = SCHEDULE.DAILY_AT(3, 0), JOB = QUEUE.NEW("cleanup.failed-jobs", ""))
```

* Times are UTC. Fields take numbers, `*`, ranges, steps, lists, and names such as `MON-FRI` or `JAN`. Sunday is 0 or 7.
* The scheduler only queues jobs, so a slow task never delays another.
* However many schedulers run, a task is queued once a minute at most, and not while its last job is still on the queue.
* A minute in which no scheduler ran is not made up for.

## Security

* Passwords use bcrypt with cost 12. Ones over 72 bytes are refused, because bcrypt ignores the rest.
* The database holds only SHA-256 digests of session and API tokens. Tokens carry 315 random bits.
* Login replaces the session token. Logout deletes the session, and a request still running cannot bring it back.
* Send `remember` with a login or registration to stay logged in for 400 days. Each browser has its own token, stored only as a digest, and logging out forgets that browser alone. Laravel keeps one readable token per user.
* Changing the password ends every other session, remember token and API token of the user, including logins still running in another process. Laravel leaves API tokens alone.
* A password reset link works once, for an hour, and stops working when the password changes in any way. The answer to `POST /forgot-password` does not say whether the address has an account, and neither does the time it takes, because only the worker looks.
* The link that verifies an address is signed and works for an hour, only for the account it was sent to and only while logged in.
* An address gets at most five password reset messages an hour, and an account at most six more for verification.
* The owner gets a message whenever their password changes.
* Only a user with a verified address can create API tokens.
* A login for an unknown address takes as long as one for a known address.
* Five login attempts a minute per address and client, five password changes a minute per user, 20 password hashes a minute per client.
* Sixty requests a minute per user, over all their sessions and API tokens. Responses carry `X-RateLimit-Limit` and `X-RateLimit-Remaining`.
* A route is for logged-in users unless its group says otherwise.
* Pages run no scripts and cannot be framed: their `Content-Security-Policy` allows only the style sheet and forms to this site.
* A refused form comes back with what was typed, except passwords. They never reach the session.
* `_method` in a form can stand for PUT, PATCH or DELETE, never for GET, which needs no CSRF token.
* Session writes need the CSRF token. Cookies are `SameSite=Lax`, and `Secure` unless switched off.
* An API token can be limited to `tasks:read` or `tasks:write` with `abilities`, separated by a space. Without `abilities` it can do everything its owner can with tasks. A request beyond them gets a 403.
* API tokens last 30 days. They cannot create or revoke tokens or change the password.

## Running it

| Variable | Default | Meaning |
|---|---|---|
| `APP_KEY` | none, required | signs links and the right to listen to channels, at least 32 characters. The same for every server, worker and broadcasting server. A new one makes the links already sent useless |
| `STORAGE_PATH` | `storage` | where uploads are kept. The same directory for every server and worker |
| `APP_URL` | `http://127.0.0.1:8000` | worker: where browsers find the application |
| `MAIL_MAILER` | `file` | worker: `file` keeps only the latest message, in `mail.eml`. `smtp` sends through a relay on this machine |
| `MAIL_PORT` | `25` | worker: the port of the relay |
| `MAIL_FROM` | `noreply@localhost` | worker: the sender |
| `MAIL_FROM_NAME` | none | worker: the name of the sender |
| `SESSION_SECURE_COOKIE` | `true` | `false` allows cookies over plain HTTP |
| `TRUST_PROXY` | `false` | `true` takes the client address from the last `X-Forwarded-For` entry |

* **Put it behind a proxy** that ends TLS, buffers slow clients and appends to `X-Forwarded-For`, and set `TRUST_PROXY=true`. The server listens on 127.0.0.1 only. Without `TRUST_PROXY` all clients share one rate limit.
* **The proxy must send exactly one `X-Forwarded-For` line**, with the client last. arnie shows only the first line, so if the proxy adds a second one, clients can forge their address and avoid the rate limits.
* **Set `MAIL_MAILER=smtp`** and run a relay such as Postfix on the same machine. arnie can only connect to 127.0.0.1, so the relay does TLS and DKIM. Mail that it refuses is tried five times over about 20 minutes and is then a failed job.
* **Refuse bodies over 64 KiB in the proxy,** in nginx with `client_max_body_size 64k`. arnie resets the connection instead of answering 413.
* **Back up `tasks.db` and `STORAGE_PATH` together.**
* **Run at least one `queue:work`,** or no mail is sent and no deleted file goes. Several share the work.
* **Run one `schedule:work`,** or call `schedule:run` from cron every minute. Without it expired sessions, tokens and rate limits are never deleted and the database only grows.
* **Pass `/app/` on to `broadcasting:start`,** with the `Upgrade` and `Connection` headers. It listens on 127.0.0.1 only. Allow it more than 1,000 open files with `ulimit -n`. Each server passes on every event, so several can share the clients, but a presence channel only knows the members on its own server.
* **Run `queue:restart` after an upgrade.** Workers finish their job and stop, the scheduler and the broadcasting server stop too, clients of the latter are told to connect again, and the supervisor starts the new version. arnie cannot catch signals, so killing a worker interrupts its job, which runs again after 90 seconds.
* **Run server, workers and scheduler under a supervisor.** arnie has no way to catch a trap, so a bug such as an integer overflow ends the process.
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
* **`unique` and `exists` are a second step,** `VALIDATE_ROWS`, because `VALIDATE` cannot reach the database. They look only at fields that passed so far.
* **`date` takes `2026-12-31`** or a time with its zone, not everything that PHP can read.
* **`before` and `after` take a date or a field,** not `today`. Pass `time.format(NOW)` for that. When the other field holds no date, they fail.
* **`gt` and its kin fail when the other field holds nothing to compare with.** They measure numbers beside `integer` and the length of text otherwise.
* **Timestamps are Unix milliseconds** in integer columns.
* **Session values are text.**

## Known limits

* A mail job that is interrupted after the relay took the message sends it again. For a password reset only the link in the latest message works.
* No job can be stopped while it runs. One that hangs keeps its worker busy.
* If the remember cookie is logging a browser in again at the very moment that browser logs out, in another process, the new session can outlive the logout. It ends after two idle hours or with a password change.
* When a session has expired, the next write gets a 419 even if the browser is remembered. Reload the page, or fetch `/sanctum/csrf-cookie`, and send it again.
* The pages have no form for API tokens yet.
* One request at a time per process. A login holds it for about 0.35 seconds.
* 32 idle connections block others for up to ten seconds. The proxy prevents this.
* Bodies stop at 64 KiB in both directions, so files do too. A larger response becomes a logged 500.
* A server that dies in the middle of an upload can leave a file that nothing refers to.
* There is no limit to how much one user can store, only to files per task and requests per minute.
* A file input can take one file. Of several under one name the last wins.
* After stopping, the port can stay busy for about 30 seconds.
* `arnie fmt` works only on files in the root.
