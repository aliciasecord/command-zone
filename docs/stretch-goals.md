# Stretch Goals (Dream State)

The full vision for each bucket once the MVP connector system and thin
bucket versions are working end to end. Not sequenced — pull from here as
the MVP stabilizes.

## Meal planning & recipe storage
- Auto-generated grocery list by diffing planned meals against a running
  pantry inventory (only lists what's actually out of stock)
- Leftover tracking with use-it-soon nudges

## Chores tracking
- Rotating chore schedules among siblings
- Points/streak system for kids
- Payout tie-in with budgeting bucket (completing a chore moves a kid's
  tracked balance)

## Secure document storage
- OCR on scanned documents so details ("when does the passport expire")
  are searchable, not a filing-cabinet hunt
- Dedicated medical records sub-view: vaccination history, allergies,
  prescriptions, provider contacts — exportable as a PDF packet
- Expiring share links for sending a document externally without granting
  vault access

## Encrypted communication
- Multiple topic threads instead of one channel (household logistics,
  kids/school, just-for-fun)
- Messages linkable directly to a chore, document, or budget line

## Project management
- Per-property boards with photo and document attachments on cards
- Board-level visibility scoped precisely per outside helper

## Budgeting & money management
- Envelope-style budgets per category
- Kid allowance system tied to completed chores
- Escalating reminders for unpaid recurring bills

## Home inventory
- Receipt linking back to the document vault
- Warranty expiration tracking
- Estimated value per item, rolled up for insurance purposes

## Digital inventory
- Live backup status and last-backup timestamp per service
- Disk usage dashboard
- Auto-discovery of running containers instead of manual upkeep

## Kid & school logistics
- School calendar imported automatically rather than manually entered
- Permission slips/forms landing directly in the document vault
- Fuller communication log with the school itself

## Kiosk dashboard
- Full unified notification feed on the touchscreen
- Touch-optimized check-off flows for chores and meal plan directly from
  the kiosk
- Drill into a specific today-view item for detail
- No-PIN person filter on the today view (tap a name to see just their
  items within the already-public-safe data — distinct from the PIN-gated
  quick switch, which grants deeper personalized access)

## Cross-cutting / connector stretch goals
- Single unified notification feed across every bucket, not per-app
- Cross-linking everywhere: a chore points at a document, a budget line
  points at a receipt, a project card points at a communication thread
- Push notifications to phones (Web Push or self-hosted ntfy gateway),
  layered on top of the existing shared notifications table
- Migration from hosted Supabase to self-hosted Postgres/Authelia, keeping
  everything on-box (see docs/architecture.md for the migration path)
