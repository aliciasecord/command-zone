# Family Command Station

Private, encrypted, multi-login home system for schedules, documents,
communication, and household logistics — see `CLAUDE.md` for the full
project guide and `docs/` for architecture and scope decisions.

## Repo layout

```
CLAUDE.md               agent-facing project guide (read this first)
docs/
  architecture.md       hardware, network, security decisions
  mvp-buckets.md         MVP scope per mini-app
  stretch-goals.md       full dream-state vision, deferred
docker-compose.yml       runs on the Pi: Caddy + mini-app containers
Caddyfile                single-hostname routing for all mini-apps
supabase/migrations/     shared schema: profiles, calendar_events, notifications
apps/                    one folder per mini-app (none built yet)
.env.example             copy to .env and fill in
```

## Setup (once hardware is ready)

1. Create a Supabase project, copy the URL/anon key into `.env`
2. Apply `supabase/migrations/0001_connector_init.sql` (via `supabase db
   push` or the SQL editor)
3. Install Tailscale on the Pi, join the family tailnet
4. Set `FAMILY_HOSTNAME` in `.env` to the tailnet MagicDNS name
5. `docker compose up -d` on the Pi

No mini-apps exist yet — the goal is to get steps 1-5 working with a
placeholder page before building out any bucket's real features.
