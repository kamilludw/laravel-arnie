# Roadmap

What is left of Laravel, in the order the parts depend on each other.

## Next

1. **Mail**, then email verification and password reset, which need it.
2. **Signed URLs.** They need an HMAC over the SHA-256 here.
3. **Encryption.** Blocked: arnie has no cipher.
4. **Cache locks and tags.**
5. **Events**, then **queues** with a database driver, retries and failed jobs, then the **scheduler**.
6. **Authorisation:** gates and policies.
7. **File storage and uploads.** Uploads are limited by arnie's 64 KiB request bodies.
8. **Views:** a Blade-like template compiler with escaping by default.
9. **Notifications, localisation, broadcasting.**
10. **More databases.** Blocked: arnie speaks only SQLite.

## Left out of models

`belongsToMany`, polymorphic relations, observers, factories and casts to JSON or decimals. The users table still has hand-written code in `LARAVEL/AUTH`.

## Left out of the query builder

`avg`, because arnie cannot read fractional columns. `distinct`, `union`, subqueries and cursor pagination.

## Validation rules still missing

`array`, nested fields with `*`, `date`, `url`, `regex`, `unique`, `exists`, `required_if`, `same`, `different`, `between`, `digits`, `file`.
