# Last Hit Forever

**Version:** `1.0.5`  
**Target Client:** World of Warcraft Forever (`Interface: 16001`)  
**Author:** tanulku  
**License:** MIT (see [LICENSE](LICENSE))  
**Support / Donations:** [Buy me a coffee on Ko-fi](https://ko-fi.com/tanulku)

The **Killing Blow Alert** and **Low-Health Execute Marker** from **Arsenal Forever**, packaged together as one lightweight standalone addon. The marker highlights the moment a hostile target drops into kill range; the alert celebrates the finish.

## Features
- **Killing Blow Alert** *(on by default)* — Displays a banner under your character with an optional **Northshire Abbey bell** when you land the killing blow on an **enemy player** (battlegrounds, arenas, and world PvP). Uses readable battleground scoreboard tracking, lifetime stat deltas paired with honourable kills, and secret-safe fallbacks to prevent false NPC triggers.
- **Low-Health Execute Marker** *(on by default)* — Places a pulsing custom **execute skull** overlay above low-HP hostile enemy nameplates across multiple enemies at once using Blizzard's secret-safe `C_CurveUtil.CreateCurve()` + `UnitHealthPercent()` pipeline piped straight to `SetAlpha()` (with a readable fallback when values are exposed).
  - Independent **Players** and **NPCs** checkboxes (both off = disabled, **0% CPU**).
  - **HP threshold** from `5%` to `50%` (in `5%` steps, default `25%`).
  - Live **Marker height** offset from `-60` to `+100 px` (in `2 px` steps, calibrated `0` baseline).
  - Optional **Lock enemy nameplates on** toggle to keep enemy nameplates visible and block `V` / `Ctrl+V` toggles while checked.
  - 5-second **Test** preview (on your target's nameplate when visible, or centered on screen).
- **0% CPU When Off** — Event registration is strictly isolated per feature: turning a feature off unregisters all of its game events.

## Controls & Commands
| Input | Action |
|---|---|
| `/lasthit` (or `/lasthitforever`, `/lhf`) | Toggle the Last Hit Forever settings window |
| `/lasthit testkb` | Preview the Killing Blow banner (and bell if enabled) |
| `/lasthit testexec` | Preview the execute skull marker for 5 seconds |
| Minimap **Left-click** | Open or close settings |
| Minimap **Drag** | Move the button around the minimap |

Also registered in Blizzard's **Options → AddOns → Last Hit Forever** and the **AddOn Compartment** menu.

## Storage & Running Alongside Arsenal Forever / Range Forever
- Uses its own isolated SavedVariables (`LastHitForeverDB`), frames, globals, slash commands, and media paths — never modifies or hooks any other addon.
- **With Arsenal Forever:** If Arsenal Forever is enabled with either Killing Blow Alert or Execute Marker turned on, Last Hit Forever prints a one-time login reminder and quietly pauses only the overlapping feature(s) so banners, bells, and skulls never double up.
- **With Range Forever:** If an older version of Range Forever that still includes Killing Blow Alert is enabled (without Arsenal Forever already pausing Range Forever), Last Hit Forever prints a one-time login reminder and pauses its own Killing Blow Alert while keeping the Execute Marker active.
- Detection is strictly read-only and fail-silent; if anything ever errors during detection, Last Hit Forever continues working standalone.

## Forever Family
- **Arsenal Forever** — All-in-one flagship containing every tool in the family.
- **Range Forever** — Live target distance counter, cast bar, and 10-slot ready icon.
- **Nemesis Forever** — World-PvP rival ledger, proximity alerts, and nameplate markers.
- **Spot Forever** — Floating world crystal for herbs, ore, chests, and quest objects, tracking switcher, mount trinket swap, World/Cave/Dungeon maps, and Gathering Nodes.
- **Maps Forever** — Standalone World, Cave & Dungeon maps and Gathering Nodes (with optional **Maps Forever Pack** for 9 custom dungeons).
- **Aggro Forever** — Out-of-combat hostile NPC aggro proximity warning.
- **Niche Forever** — Small-utilities bundle (Fast Loot, Item Lock, Mount Trinket Swap, Vendor Restock, Torch Helper).
- **Last Hit Forever** — Killing Blow Alert and Low-Health Execute Marker.

## Install
1. Copy or extract the `LastHitForever` folder into `World of Warcraft/_forever_/Interface/AddOns/`.
2. Launch the game or type `/reload`.

## Releasing
Releases are built by [BigWigs' packager](https://github.com/BigWigsMods/packager) (`.github/workflows/release.yml`, `.pkgmeta`) whenever a `v*` tag is pushed.

## License
MIT License — see [LICENSE](LICENSE).
