# Family Command Station

A private, encrypted, multi-login home system that centralizes the family's
schedules, documents, communication, and household logistics into one place —
deployed from the home lab, obscured from the open internet by design.

See `docs/architecture.md` for hardware/network/security details,
`docs/hardware.md` for the physical shopping list, and `docs/mvp-buckets.md`
for the MVP scope of every mini-app. `docs/stretch-goals.md` holds the full
dream-state vision for later phases.

## Core philosophy

- **Obscurity is the primary security layer**, encryption and firewalling are
  the backstop, not the plan. No forwarded ports, no public DNS record. Remote
  access is via Tailscale mesh VPN only — the system doesn't exist from the
  open internet's point of view.
- **One system, not nine apps.** Every mini-app shares one login, one reverse
  proxy entry point, and one permissions model. A family member should never
  need to "sign in again" moving between buckets.
- **Real permission boundaries, not UI hiding.** Access control is enforced
  at the data layer (Postgres RLS via Supabase), the same pattern already
  proven out in the recipe app. Two tiers to start: adult and kid.
- **MVP first, dream state documented but deferred.** Every bucket has a
  deliberately thin MVP. Don't build the stretch version of bucket 3 before
  the MVP version of bucket 9 exists.

## Hardware & topology (summary — full detail in docs/architecture.md)

- **Storage:** Asustor Drivestor 2 Lite (AS1102TL) NAS — file storage,
  documents, photos, backups only. Not running application containers.
- **Compute:** Raspberry Pi 5, 16GB RAM — runs the Docker stack: reverse
  proxy, all mini-app containers, and the kiosk dashboard display.
- **Remote access:** Tailscale mesh VPN, no forwarded ports.
- **Reverse proxy:** Caddy, single hostname, all mini-apps routed as subpaths.
- **Auth + DB:** Hosted Supabase for now (speed over full self-hosting).
  Migration to self-hosted Postgres/Authelia is a documented later option —
  family is fine with a one-time forced logout if/when that happens.
- **Physical touchscreen:** attached to the Pi, running a kiosk-mode browser
  defaulting to a unified "today" view — one query against a shared
  `calendar_events` view spanning meals, chores, budget due-dates, project
  management due-dates, and school/logistics. Name + short-PIN quick-switch
  for deeper personalized views; a later no-PIN person filter narrows the
  today view itself without granting extra access. Auto-revert to the
  shared today view on idle. Sensitive buckets (documents, budget line
  detail) are never shown on the kiosk without a real step-up login.

## Tech stack & conventions

- Vanilla HTML/CSS/JS, no frameworks or build tools — matches the existing
  personal web dev style guide (13-skill system already built).
- ES modules, one HTML attribute per line, two-layer CSS token system,
  hybrid utility/pattern class naming — see the style guide skills for
  full conventions when writing any frontend code for a mini-app.
- Supabase (`supabase-js`) as the client for auth, database, and storage.
  RLS policies are the actual security boundary — the anon key is
  intentionally public, same pattern as the recipe app.
- Notifications: in-app only for MVP, via a single shared `notifications`
  table read live through Supabase Realtime. Push (ntfy or Web Push) is a
  documented stretch goal, deferred until the shared table/trigger logic
  already exists.

## Mini-app buckets (see docs/mvp-buckets.md for MVP detail on each)

1. Meal planning & recipe storage
2. Chores tracking
3. Secure document storage (incl. family medical records)
4. Encrypted communication
5. Project management
6. Budgeting & money management
7. Home inventory
8. Digital inventory (of the home server itself)
9. Kid & school logistics
10. Kiosk dashboard (touchscreen glance view — the physical front door)

## The real MVP: the connector system

The individual buckets are less important than the shared substrate they all
sit on. Build order should prioritize:

1. Reverse proxy + single hostname routing
2. Shared Supabase auth (adult/kid tiers) working across at least two buckets
3. Shared `notifications` table + Realtime wiring
4. Shared `calendar_events` table/view — unifies date-bearing items from
   meal planning, chores, budget, project management, and kid/school
   logistics into one calendar, filtered per person via the same RLS tiers
5. Tailscale access confirmed working from an external network
6. Only then: flesh out each bucket's MVP feature set

## Development environment

No need to wait on hardware to start building. Supabase is hosted, and
Docker Compose + Caddy run identically on a regular PC — the connector
system (auth, calendar_events, notifications, reverse proxy) can be built
and proven out there first. The kiosk dashboard can be opened in a normal
browser window for layout/logic work; only touch input and real kiosk-mode
behavior (auto-revert on idle, etc.) require the actual Pi + touchscreen.
Buy hardware (see docs/hardware.md) once the connector works on a PC, not
before.

## Status

Connector system is scaffolded: `docker-compose.yml`, `Caddyfile`,
`.env.example`, and the initial Supabase migration
(`supabase/migrations/0001_connector_init.sql`) covering profiles/roles,
shared `calendar_events`, and shared `notifications`. No mini-apps exist
yet, including the recipe app, which is still in its own planning stage.
Next: get the connector running end to end (Supabase project created,
migration applied, Tailscale joined, Caddy serving a placeholder page)
before building out any single bucket.
