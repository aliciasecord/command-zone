# Hardware

The physical shopping list for the compute + kiosk side of the system.
Storage (the Asustor NAS) is already owned — see docs/architecture.md for
its role in the storage/compute split.

## Compute node

- **Raspberry Pi 5 (16GB) starter kit** — the compute node running the
  Docker stack (reverse proxy, mini-app containers, kiosk browser). 16GB
  gives headroom to run every mini-app plus the kiosk display without
  memory pressure.
- **NVMe SSD + M.2 HAT** (e.g. the official Raspberry Pi M.2 HAT+, or
  Geekworm/Pimoroni equivalents) — boot storage instead of microSD.
  Running Docker with continuous database writes (calendar events,
  notifications) on an SD card is a known reliability/corruption risk under
  sustained I/O; NVMe avoids it and is faster. 256-500GB is plenty.
- **Active Cooler** (official Raspberry Pi 5 Active Cooler, or equivalent)
  — the Pi 5 runs hot under sustained load, and this device runs
  continuously rather than occasionally. A passive heatsink alone
  (common in starter kits) isn't enough for 24/7 Docker + kiosk browser.
- **Official 27W USB-C PD power supply** — confirm the starter kit
  includes the correct one; underpowered third-party supplies cause
  intermittent instability that's hard to diagnose. Note some kiosk
  monitor vendors recommend a 5A supply specifically when running an NVMe
  SSD off the Pi 5 — worth double-checking against whatever supply ships
  with the kit.
- **Ethernet cable** — wired beats Wi-Fi for this device: more stable
  Tailscale connectivity, no dropouts affecting the whole family's access.
- **Case/enclosure or shelf spot for the Pi** — since the touchscreen is
  wall-mounted separately (not clipped to the Pi), the Pi needs its own
  home nearby — a cabinet, shelf, or enclosure with room and airflow for
  the NVMe HAT + Active Cooler stack, not just the bare board. Keep the
  HDMI/USB cable run to the wall mount in mind when picking the spot.

## Kiosk touchscreen

- **10-13" HDMI + USB touchscreen monitor** — IPS panel, 10-point
  capacitive touch, standard 75x75mm VESA mounting holes on the back.
  This is a well-covered product category (Elecrow, MAGEX, and similar
  vendors all make this spec) — more a matter of picking one in the
  right size/price range than finding something unusual.
- **VESA wall mount bracket** — separate purchase from the monitor itself;
  the monitor's mounting holes are the standard, the bracket is what
  actually attaches it to drywall.
- **HDMI cable + USB cable** (video + touch input) — length depends on the
  actual distance between wherever the Pi lives and the wall-mounted
  screen. Measure before ordering standard-length cables.

## Nice-to-have, not essential

- **UPS / small battery backup** — the main risk once this device writes
  continuously to a database is an unclean power loss mid-write. Cheap
  insurance against data corruption, especially if outages happen
  occasionally in your area.

## Notes / open questions

- Exact touchscreen model, size within the 10-13" range, and mounting
  location (which wall, distance from the Pi's spot) still need to be
  picked — this doc has the category and requirements, not a specific SKU.
- Confirm whatever Pi 5 starter kit is chosen actually includes the
  Active Cooler and the correct wattage power supply rather than assuming.

## Cost estimate (mid-grade residential, not budget or premium tier)

| Item | Status | Estimated cost |
|---|---|---|
| Asustor Drivestor 2 Lite (AS1102TL) NAS | owned | $175 |
| 8TB hard drive (drive 1) | owned | $180 |
| 8TB hard drive (drive 2) | not yet purchased, watching for a better price | $300 |
| Raspberry Pi 5 (16GB) starter kit | to buy | $350-400 |
| NVMe SSD + M.2 HAT (256-512GB) | to buy | $40-60 |
| Ethernet cable | to buy | $10 |
| 10-13" HDMI/USB touchscreen | to buy | $100-180 |
| VESA wall mount bracket | to buy | $20-40 |
| HDMI + USB cables | to buy | $20-30 |
| Small UPS/battery backup (nice-to-have) | to buy | $60-100 |
| **Total (including already-owned NAS/drives)** | | **~$1,255-1,475** |
| **Remaining spend (excluding already-owned items)** | | **~$900-1,120** |

Comfortably in the sub-$1.5k range overall, well under the $5k mid-grade
residential ceiling. The second 8TB drive is the one line item still
fluctuating — worth revisiting the price periodically before buying rather
than locking in at $300 if it's not urgent yet.
