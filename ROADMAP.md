# Roadmap

What is left of Laravel, in the order the parts depend on each other.

## Next

1. **Encryption.** Blocked: arnie has no cipher.
2. **More databases.** Blocked: arnie speaks only SQLite.

## Left out of broadcasting

Pages that follow events, because the pages run no scripts, encrypted and cache channels, the HTTP API and webhooks of Pusher, presence across several servers, a check of the `Origin` header, compression, and ending the connections of a user who logs out.

## Left out of views

`@switch`, `@for`, `@while`, `$loop` beyond the index, `@stack` and `@push`, `@class`, `@json`, `@auth` and `@can`, components with slots as `<x-tags>`, `@php`, view composers, and lines of the template in errors that arnie finds in an expression.

## Left out of localisation

A choice of language that outlasts the browser's, dates and numbers in the style of a language, languages written from right to left, and lines from JSON files.

## Left out of notifications

SMS, Slack and other channels, one notification class for several channels, a preferred channel or language per user, marking or deleting a single notice, and Markdown in letters.

## Left out of the cache

Other stores, and `flexible`, which makes a new value after the response is sent. arnie cannot work on after a response.

## Left out of file storage

Other disks such as S3, public files with URLs, directories as such, modification times, visibility, several files under one name, image dimensions, and files over 64 KiB, which arnie's requests cannot carry.

## Left out of mail

Several recipients, copies, reply-to, display names, images inside HTML, Markdown mail and other mailers.

## Left out of queues

Batches, jobs that are unique only until they start, a job for when a chain fails, job middleware, other drivers and a time limit for a running job, which arnie cannot enforce.

## Left out of the scheduler

Time zones, names of days and months in cron expressions, periods shorter than a minute, output to files or mail, and hooks before and after a task.

## Left out of models

More columns in the table of pairs of `belongsToMany`, polymorphic relations, `hasManyThrough`, observers, factories and casts to JSON or decimals. The users table still has hand-written code in `LARAVEL/AUTH`.

## Left out of the query builder

Joins with subqueries, right and cross joins, subqueries as columns, `chunk` and `lazy`, dates and JSON in conditions, and row locks, which SQLite does not have.

## Validation rules still missing

`array`, nested fields with `*`, `regex`, which arnie's patterns are too weak for, `alpha` and `alpha_num` for all alphabets, because arnie does not know which characters are letters, `accepted`, `size`, `gt` and `lt`, `starts_with` and `ends_with`, `not_in`, `prohibited`, `filled` and `present`, `required_unless`, `required_with_all` and `required_without_all`, `json`, `timezone` and `decimal`.
