# Roadmap

What is left of Laravel, in the order the parts depend on each other.

## Next

1. **Remember me and changing a password.** Changing it must end the user's other sessions and API tokens.
2. **Middleware groups and throttling for any route.** Today `APP/kernel.arn` decides by route name.
3. **Models.** Typed records with casts, timestamps, soft deletes, `hasMany` and `belongsTo` with eager loading. arnie has no reflection, so this probably needs a code generator.
4. **Query builder:** `orWhere`, `whereIn`, joins, aggregates, upsert, and pagination as a library function. Today `APP/tasks.arn` does its own.
5. **Console commands:** `migrate`, `migrate:rollback`, `route:list`, `key:generate`.
6. **Continuous integration** on macOS and Linux.

## Then

7. **Mail**, then email verification and password reset, which need it.
8. **Encryption and signed URLs.** Blocked: arnie has no cipher or HMAC.
9. **Cache**, with a database store first.
10. **Events**, then **queues** with a database driver, retries and failed jobs, then the **scheduler**.
11. **Authorisation:** gates and policies.
12. **File storage and uploads.** Uploads are limited by arnie's 64 KiB request bodies.
13. **Views:** a Blade-like template compiler with escaping by default.
14. **Notifications, localisation, broadcasting.**
15. **More databases.** Blocked: arnie speaks only SQLite.

## Validation rules still missing

`array`, nested fields with `*`, `date`, `url`, `regex`, `unique`, `exists`, `required_if`, `same`, `different`, `between`, `digits`, `file`.
