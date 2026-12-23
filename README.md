# laravel-arnie

Laravel's request lifecycle, written in [arnie](https://github.com/kamilludw/arnie). It follows Laravel's documented behaviour and contains no Laravel source. Not affiliated with Laravel.

Needs arnie 0.98.0 built in `../arnie`, or pass `ARNIE=/path/to/arnie`.

```sh
make -j test
make
TASKS_TOKEN=secret build/tasks 8000
```

```sh
curl -X POST http://127.0.0.1:8000/tasks -H 'Authorization: Bearer secret' -d 'title=Get to the chopper'
curl 'http://127.0.0.1:8000/tasks?done=0'
```

## What exists

| Laravel | Here |
|---|---|
| `Route::apiResource`, 404, 405 with `Allow`, HEAD via GET | `LARAVEL/ROUTING` |
| Request input from query, form and JSON, trimmed, blank to null | `LARAVEL/HTTP` |
| `required nullable string integer boolean min max in`, 422 body | `LARAVEL/VALIDATION` |
| Query builder, migrations (SQLite) | `LARAVEL/DATABASE` |
| An application: routes, middleware, controller | `APP`, `tasks.arn` |

```text
DATABASE.TABLE("tasks").WHERE("done", DATABASE.OPERATOR.EQUAL, DATABASE.CELL.NUMBER(0)).ORDER_BY("id", AFFIRMATIVE).LIMIT(10).SELECT(["id", "title"])
```

## Where arnie forces a different design

* **Routes name an action, not a closure.** Function values cannot go in lists or records, so `APP/kernel.arn` maps route names to controller functions.
* **Path parameters are `:int` and `:string`**, the forms `string.route` understands, not `{id}`.
* **Middleware is an ordinary call** returning a response to stop or `NO CHANCE` to continue.
* **No container, facades or Eloquent models.** They need reflection or dynamic properties. Dependencies are passed as arguments.
* **Rules are enum values, not strings**, so a misspelt rule does not compile.
* **Validation messages use their own wording.** The 422 JSON shape matches.

## Known limits

* The server listens on 127.0.0.1 only and handles one request at a time.
* After stopping, the port can stay busy for about 30 seconds: arnie's `src/tcp.h` binds without `SO_REUSEADDR`.
* `arnie fmt` cannot format `APP` or `LARAVEL/VALIDATION`, because it resolves imports from the module's own directory.
* A migration is one SQL statement, with no down step.
