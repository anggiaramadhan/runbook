# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Stack

Rails 8 + Phlex 2 (no ERB) + SQLite (with FTS5) + LightService + Hotwire (Turbo + Stimulus) + Tailwind 4. Single-user dev mode (`Current.user` returns the seeded `ar@runbook.local`). Minitest + Standard Ruby.

## Common commands

```bash
bin/rails db:setup               # migrate + seed (8 runbooks, 1 in-progress run)
bin/rails db:seed                # re-seed only — wipes runbook state, keeps schema
bin/dev                          # foreman: rails server + tailwind --watch
bin/rails s -p 3000              # rails server only

bin/rails test                                          # full Minitest suite
bin/rails test test/actions/runs/start_organizer_test.rb   # one file
bin/rails test test/models/runbook_test.rb -n /severity/  # one test by name regex

bundle exec standardrb           # lint
bundle exec standardrb --fix     # autofix
```

Pages to verify after structural changes: `/`, `/runbooks/restart-postgres-replica-after-lag-spike` (renders Run mode checklist), `/runbooks/<slug>/edit`, `/search?q=postgres+lag`.

## Architecture map

```
app/
  components/   # reusable Phlex components (namespace Components::)
  views/        # page-level Phlex views (namespace Views::, one per controller action)
  actions/      # LightService organizers and actions (one class per file)
    <domain>/<name>_organizer.rb       defines <Domain>::<Name>Organizer
    <domain>/actions/<name>.rb         defines <Domain>::Actions::<Name>
  lib/markdown_renderer.rb   # commonmarker + rouge + section parser
```

**Phlex layout** is set up by the gem's installer in `config/initializers/phlex.rb`:
`app/views/` is autoloaded under the `Views::` namespace, `app/components/` under `Components::`. A page view inherits `Views::Base`; reusable components inherit `Components::Base`.

**LightService convention**: every non-trivial write goes through an organizer
(`Runs::StartOrganizer`, `Runbooks::PublishOrganizer`, `Runbooks::UpdateDraftOrganizer`,
`Search::QueryOrganizer`). Reads stay in model scopes. Each organizer's actions
live in `app/actions/<domain>/actions/` — one class per file (Zeitwerk).

**Domain model**: `Runbook` ⇒ `RunbookVersion` (draft → published, content frozen
on publish), `Tag` (HABTM through `RunbookTag`), `Run` ⇒ `ChecklistItem`.
`Runbook#current_version_id` always points at the latest published version.
The Editor mutates the latest **draft** version; `PublishOrganizer` flips its
status, freezes title/summary/severity into the version, renders `body_html`,
and re-points `current_version_id`.

## Non-obvious gotchas

- **App namespace is `RunbookApp`, not `Runbook`** (see `config/application.rb`).
  `Runbook` is the AR model — using the directory name as the app namespace
  shadows the model. Never rename the app module back.
- **Code fences use `lang:filename`** (e.g. ` ```bash:drain.sh `) because
  Commonmarker truncates the info string at whitespace. The colon is the only
  preserved-as-one-token separator. `MarkdownRenderer.apply_syntax_highlighting`
  parses on `:` and re-renders the fenced block as `<div class="code-block">`
  with a styled header.
- **Phlex `format` clashes with `Kernel#format`** — use `String#rjust` /
  string interpolation when you'd reach for `format("%02d", n)`.
- **Phlex 2's `raw` requires a `Phlex::SafeObject`** — wrap inline HTML strings
  with `safe(...)` (e.g. SVG icons) before passing to `raw`.
- **Tailwind syntax-highlight tokens** (`.code-block .highlight .nb`, `.s`,
  etc.) live in `app/assets/tailwind/application.css`, not in a Rouge theme
  file — Rouge emits `<span class="...">` and CSS colors them.
- **FTS5 virtual table is not in `db/schema.rb`.** Migration
  `20260509000002_create_runbook_search.rb` creates it; `test/test_helper.rb`
  re-creates it on every test run because `db:test:prepare` only loads
  `schema.rb`. If you add columns to `runbook_search`, change all three places.
- **Search-index updates** are managed manually: `db/seeds.rb` and
  `Runbooks::Actions::ReindexSearch` issue raw INSERT/DELETE on `runbook_search`.
  No triggers — when adding fields to runbooks/versions that should be searchable,
  update both call sites.
- **Stimulus autosave** posts to `PATCH /runbooks/:slug/draft` with
  `Accept: text/vnd.turbo-stream.html`; the server returns a Turbo Stream that
  replaces `#live_preview`. Same `Components::PreviewPane` renders both the
  Editor preview and (a richer variant of) the Detail page so they don't drift.
- **Run mode toggle** posts to `POST /runbooks/:slug/runs` which calls
  `Runs::StartOrganizer` to snapshot the current version, seed checklist items
  from prereqs + numbered procedure steps, and broadcast.
  `PATCH /runs/:run_id/checklist_items/:id?status=...` returns a Turbo Stream
  replacing the single `#checklist-item-:id` row.

## Out of scope (intentional)

No auth, no real-time collab on the editor, no version-diff view, no
notifications, no service catalog. Schema supports adding these without
rewrites — see the original plan at
`/Users/anggiaramadhan/.claude/plans/use-rails-as-backend-prancy-kite.md`.
