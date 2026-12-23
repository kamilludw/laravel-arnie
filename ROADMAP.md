# Roadmap

What is left of Laravel, in the order the parts depend on each other.

## Next

1. **Models.** Typed records with casts, timestamps, soft deletes, `hasMany` and `belongsTo` with eager loading. arnie has no reflection, so this probably needs a code generator.
2. **Continuous integration** on macOS.

## Then

3. **Mail**, then email verification and password reset, which need it.
4. **Signed URLs.** They need an HMAC over the SHA-256 here.
5. **Encryption.** Blocked: arnie has no cipher.
6. **Cache locks and tags.**
7. **Events**, then **queues** with a database driver, retries and failed jobs, then the **scheduler**.
8. **Authorisation:** gates and policies.
9. **File storage and uploads.** Uploads are limited by arnie's 64 KiB request bodies.
10. **Views:** a Blade-like template compiler with escaping by default.
11. **Notifications, localisation, broadcasting.**
12. **More databases.** Blocked: arnie speaks only SQLite.

## Left out of the query builder

`avg`, because arnie cannot read fractional columns. `distinct`, `union`, subqueries and cursor pagination.

## Validation rules still missing

`array`, nested fields with `*`, `date`, `url`, `regex`, `unique`, `exists`, `required_if`, `same`, `different`, `between`, `digits`, `file`.
