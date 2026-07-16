# MVP Buckets

The connector system (below) is the real MVP — the buckets are thin shells
on top of it to start. Build the connector pieces first; see CLAUDE.md
"real MVP" build order.

## The connector system (build this first)

- Single shared login (Supabase Auth) across every mini-app — one session,
  no per-bucket accounts
- Single reverse proxy (Caddy), all mini-apps under one hostname
- Tailscale remote access — no forwarded ports, no public DNS record
- Two permission tiers (adult/kid) enforced via Postgres RLS, not UI-only
- Shared `notifications` table + Supabase Realtime for in-app alerts
- Shared `calendar_events` table/view — buckets with date-bearing items
  (meal plan, chores, budget due dates, project management due dates, kid &
  school logistics) feed into one unified calendar, filtered per person
  automatically via the same RLS tiers

## 1. Meal planning & recipe storage
- Recipe app (existing) linked in as the data source
- Weekly meal calendar — manually assign recipes to days
- Grocery list — manually checked off, built from the week's assigned recipes

## 2. Chores tracking
- Recurring + one-off chore list, assigned per person
- Simple check-off completion
- Due dates with basic reminders (via shared notifications table)

## 3. Secure document storage
- Encrypted vault with folder/category structure (medical, financial,
  legal, school)
- Upload / view / download
- Two-tier access: adult vs. kid visibility

## 4. Encrypted communication
- One encrypted family chat channel (not yet multi-threaded)
- Text + file attachment support

## 5. Project management
- One kanban board per property, basic cards (title, status, notes, due date)
- Card due dates feed the shared `calendar_events` view
- Limited-scope logins so outside helpers (Bryan, Dylan, Matt) see only
  their relevant board

## 6. Budgeting & money management
- Manual account/bill dashboard
- Upcoming bill reminders (via shared notifications table)

## 7. Home inventory
- Item list per room: photo, name, purchase date

## 8. Digital inventory
- Manually maintained list of what's running on the server and what each
  service does

## 9. Kid & school logistics
- Shared calendar for school events (manual entry to start)
- Simple task-delegation list ("who's doing pickup Thursday")

## 10. Kiosk dashboard (touchscreen)
- Default view: "today" — a single query against the shared
  `calendar_events` view, showing today's meals, chores, and logistics
  across every bucket that feeds it (not per-bucket queries stitched
  together)
- Name-based quick switch with a short PIN for personalized chore/calendar
  view (deeper, potentially sensitive access)
- Auto-revert to shared glance view after idle timeout
- Never surfaces sensitive buckets (documents, budget line detail) in the
  default view
- Later (not MVP): drilling into a specific item from the today view for
  detail, and a lightweight person-filter on the today view itself (tap a
  name to see just their items — no PIN needed, since it's filtering
  already-public-safe data, distinct from the PIN-gated quick switch above)
