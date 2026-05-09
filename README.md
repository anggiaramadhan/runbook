# Runbook

A small ops-runbook product: write, publish, search, and execute incident playbooks. Built as a working MVP from a Paper design across four screens — Library, Detail (Read/Run), Editor with live preview, and full-text Search.

![Runbook screens](docs/preview.png)

## Stack

- **Rails 8** with Hotwire (Turbo + Stimulus) and Tailwind 4
- **[Phlex 2](https://www.phlex.fun/)** for all views — no ERB
- **SQLite** with the **FTS5** extension for search
- **[LightService](https://github.com/adomokos/light-service)** for non-trivial writes
  (organizers in `app/actions/`)
- **Commonmarker + Rouge** for runbook markdown rendering
- **Solid Queue / Cache / Cable** (Rails 8 defaults, SQLite-backed)
- **Minitest + Standard Ruby**

## Quickstart

```bash
bundle install
bin/rails db:setup    # migrate + seed (8 runbooks, 1 in-progress run)
bin/dev               # rails server + tailwind --watch via foreman
```

Open <http://localhost:3000>. The seeded user `ar@runbook.local` is auto-signed-in
(single-user dev mode — see `Current.user`).

Pages:

- `/` — Library (filter by severity / tag / owner, sort, search)
- `/runbooks/restart-postgres-replica-after-lag-spike` — Detail with a live
  Run-mode checklist already in progress
- `/runbooks/<slug>/edit` — split markdown editor with debounced autosave and
  live Phlex preview via Turbo Streams
- `/search?q=postgres+lag` — FTS5 ranked results with snippet highlighting and
  facets; supports `tag:`, `owner:`, `sev<=:` operators

## What lives where

| Path | What |
|---|---|
| `app/components/` | Reusable Phlex components — `Components::Shell`, `Components::SeverityBadge`, `Components::RunbookContent`, `Components::ChecklistItemRow`, … |
| `app/views/<resource>/<action>.rb` | Page-level Phlex views (`Views::Runbooks::Index`, `Views::Search::Show`, …) |
| `app/actions/<domain>/` | LightService organizers (`Runs::StartOrganizer`, `Runbooks::PublishOrganizer`, `Runbooks::UpdateDraftOrganizer`, `Search::QueryOrganizer`) |
| `app/actions/<domain>/actions/` | Individual `LightService::Action` classes — one per file |
| `app/lib/markdown_renderer.rb` | Commonmarker → Rouge pipeline + section parser |
| `db/migrate/20260509000002_create_runbook_search.rb` | FTS5 virtual table |
| `test/` | Minitest. No fixtures — `test_helper.rb` provides `make_runbook`, `make_user`, `make_team` |

## Domain model

`Runbook` ⇒ `RunbookVersion` (`draft` → `published`); `Tag` HABTM through
`RunbookTag`; `Run` ⇒ `ChecklistItem`. `Runbook#current_version_id` always
points at the latest published version. The Editor mutates the latest
**draft** version; `Runbooks::PublishOrganizer` freezes title/summary/severity
into the version, renders `body_html`, marks it published, and re-points
`current_version_id`.

## Tests and lint

```bash
bin/rails test                                              # full suite
bin/rails test test/actions/runs/start_organizer_test.rb   # single file
bin/rails test test/models/runbook_test.rb -n /severity/   # by name regex

bundle exec standardrb         # lint
bundle exec standardrb --fix   # autofix
```

## Conventions worth knowing

- **App namespace is `RunbookApp`, not `Runbook`** — the directory name `runbook`
  would otherwise shadow the AR model `Runbook`. See `config/application.rb`.
- **Code fences use `lang:filename`** (e.g. ` ```bash:drain-replica.sh `) because
  Commonmarker truncates the fence info string at the first whitespace; the
  colon is the only separator that survives as one token.
- **FTS5 virtual table is not representable in `db/schema.rb`**. The migration
  creates it; `test/test_helper.rb` re-creates it on every test run.
- See [`CLAUDE.md`](CLAUDE.md) for the full set of architecture notes and
  non-obvious gotchas.

## Status

MVP. Auth, real-time editor collab, version-diff view, notifications, and the
service catalog are intentionally out of scope. The schema supports layering
those in without rewrites.
