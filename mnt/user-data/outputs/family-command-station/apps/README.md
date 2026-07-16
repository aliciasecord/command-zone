# apps/

No mini-apps exist yet — this folder is scaffolding for when they do,
including the recipe app, which is currently still in its own planning
stage rather than built.

## Convention for each mini-app, once started

- One subfolder per bucket (e.g. `apps/chores/`, `apps/documents/`)
- Vanilla HTML/CSS/JS, no framework or build tool — per the existing
  personal web dev style guide
- Talks to Supabase directly via `supabase-js`; no bucket runs its own
  auth or database
- Date-bearing items get written to the shared `calendar_events` table
  (see `supabase/migrations/0001_connector_init.sql`) in addition to
  whatever bucket-specific table it needs
- Reminders get written to the shared `notifications` table rather than
  building bucket-specific alerting
- Gets its own entry in `docker-compose.yml` and a `handle_path` block in
  `Caddyfile` once it's ready to be routed to

## Build order

Per CLAUDE.md: get the connector pieces (auth, calendar, notifications,
reverse proxy, Tailscale access) working end to end with a trivial
placeholder page before fleshing out any single bucket's real features.
