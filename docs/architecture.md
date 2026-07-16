# Architecture

## Storage / compute split

The Asustor Drivestor 2 Lite (AS1102TL) is ARM-based (Realtek RTD1619B) with
1GB of non-upgradable RAM — well suited to file storage, RAID, and backups,
but not to running the application layer (reverse proxy + auth + a dozen
containers). Rather than fight the hardware, the system splits cleanly:

- **NAS = storage tier.** Documents, medical record scans, photos (recipe
  images, home inventory), and backups. Mounted to the Pi over the network
  (NFS/SMB) so the Pi's own storage stays small.
- **Raspberry Pi 5 (16GB RAM) = compute tier.** Runs the Docker stack: Caddy
  reverse proxy, all mini-app containers, and the kiosk-mode browser driving
  the physical touchscreen.

## Remote access

Tailscale (WireGuard-based mesh VPN). No ports forwarded on the home router,
no public DNS record pointing at the system. Each family member's device
joins the tailnet once; access works identically at home or away. This is
the core of the "obscured, not just firewalled" security posture — the
system is not discoverable or reachable from the open internet at all.

If a fully self-hosted alternative to Tailscale is wanted later, Headscale
(self-hosted control server for the same WireGuard mesh) is the drop-in
option — noted here as a future consideration, not a current decision.

## Reverse proxy & routing

Single Caddy instance in front of everything. One hostname (private,
Tailscale-only), all mini-apps routed as subpaths rather than separate
subdomains, so there's one certificate and one place remote-access rules
apply.

## Auth & database

Hosted Supabase for now — chosen for build speed, matching the existing
recipe app pattern. Postgres RLS is the actual permission boundary (adult
vs. kid tiers), enforced at the data layer rather than hidden in the UI, so
a compromised or buggy frontend can't leak data it shouldn't.

**Later migration path (self-hosted Postgres + Authelia or similar):**
schema/data migrates via `pg_dump`/`pg_restore` (Supabase's Postgres is
standard Postgres plus extensions); RLS policies travel with the dump;
`supabase-js` client code barely changes since self-hosted Supabase exposes
the same PostgREST/Realtime/Storage APIs. The real friction points are (a)
carrying over the JWT signing secret to avoid logging everyone out — though
the family has said a one-time forced logout is acceptable — and (b) a
separate copy step for Storage file blobs, since only metadata travels with
the DB dump. Realistic scope: a weekend project, not a rebuild.

## Kiosk dashboard (physical touchscreen)

Touchscreen attached directly to the Pi. Chromium in `--kiosk` mode points
at a curated dashboard route — a different, lower-privilege view than the
full mini-apps:

- **Default (no one authenticated):** a "today" view — one query against
  the shared `calendar_events` view, surfacing today's meals, chores,
  budget due-dates (date only, no dollar amounts), project management due
  dates, and school/logistics items across every bucket that feeds the
  calendar. No sensitive document/financial detail ever appears in this
  default view, regardless of RLS, as a physical exposure precaution —
  anyone standing in the room can see the default view.
- **Quick switch (PIN-gated):** tap a name/avatar, enter a short PIN, see
  that person's full personalized chore list / calendar, including
  anything sensitive RLS would otherwise allow them to see. This is the
  step-up path into real access, not just a filter.
- **Person filter (later, no PIN):** tap a name on the today view to see
  just that person's items within the already-public-safe today data — a
  filter, not an access change, so it doesn't require authentication.
  Distinct from quick switch above.
- **Item drill-in (later):** tap a today-view item for its detail, still
  bounded by whatever the unauthenticated default view is allowed to show.
- **Auto-revert:** idle timeout returns to the shared today view.

This requires Raspberry Pi OS with a desktop environment (not headless),
which is a minor setup difference from a typical server deployment, not a
redesign — resource overhead for a single kiosk browser tab is modest given
16GB RAM.

## Notifications

MVP: in-app only. A single shared `notifications` table in Supabase,
written to by whichever bucket triggers a reminder (chore due, bill due,
permission slip needed), read live across mini-apps and the kiosk dashboard
via Supabase Realtime.

Stretch: push notifications to phones. Worth noting even self-hosted
systems must route final delivery through Apple's (APNs) or Google's (FCM)
push infrastructure — no way around this at the OS level. Trigger logic and
data stay on-box either way; only a minimal ping (no sensitive payload)
leaves via the push pipe. Two implementation options considered:
Web Push API (if mini-apps are PWAs) or a self-hosted ntfy gateway (keeps
more of the pipeline on-box). Deferred until the shared notifications table
already exists, since push then becomes "also ping ntfy" rather than a
separate system.
