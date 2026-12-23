# Roadmap

What is left of Laravel, in the order the parts depend on each other.

## Next

1. **Middleware groups and throttling for any route.** Today `APP/kernel.arn` decides by route name.
2. **Models.** Typed records with casts, timestamps, soft deletes, `hasMany` and `belongsTo` with eager loading. arnie has no reflection, so this probably needs a code generator.
3. **Query builder:** `orWhere`, `whereIn`, joins, aggregates, upsert, and pagination as a library function. Today `APP/tasks.arn` does its own.
4. **Console commands:** `migrate`, `migrate:rollback`, `route:list`, `key:generate`.
5. **Continuous integration** on macOS.

## Then

6. **Mail**, then email verification and password reset, which need it.
7. **Encryption and signed URLs.** Blocked: arnie has no cipher or HMAC.
8. **Cache**, with a database store first.
9. **Events**, then **queues** with a database driver, retries and failed jobs, then the **scheduler**.
10. **Authorisation:** gates and policies.
11. **File storage and uploads.** Uploads are limited by arnie's 64 KiB request bodies.
12. **Views:** a Blade-like template compiler with escaping by default.
13. **Notifications, localisation, broadcasting.**
14. **More databases.** Blocked: arnie speaks only SQLite.

## Validation rules still missing

`array`, nested fields with `*`, `date`, `url`, `regex`, `unique`, `exists`, `required_if`, `same`, `different`, `between`, `digits`, `file`.
