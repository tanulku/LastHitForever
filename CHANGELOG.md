# Changelog

## [1.0.5] - 2026-12-29

### Optimized
- **Killing Blow Alert (`KillingBlow.lua`):** Deferred banner construction to lazy `EnsureBanner()` on first alert (matching Arsenal Forever).

### Tooling
- Added `.luacheckrc`, `.github/workflows/ci.yml`, and updated `.pkgmeta` ignores.

## [1.0.4] - 2026-12-29

### Optimized
- **Killing Blow Alert (`KillingBlow.lua`):** Fast-rejected other players' kills first in `OnPartyKill` when `attackerGUID` is readable (preserving secret BG kills), and cached `cachedScoreIdx` in `BattlegroundKB` with GUID/name verification on each probe to handle scoreboard re-sorting.
- **Execute Marker (`Execute.lua`):** Started and stopped the glow animation on demand (without reading secret curve alpha), and added a `0.08 s` trailing-edge per-unit throttle for `UNIT_HEALTH`/`UNIT_MAXHEALTH` bursts.

## [1.0.3] - 2026-12-29

### Fixed & Cleaned Up
- **Execute Marker Preview (`Execute.lua`):** Fixed repeated `Test` clicks while disabled leaving orphaned skulls on disappeared plates (`testPlate` tracking + `IsForbidden` guard + temporary unit-removed cleanup), aligned the fallback threshold check to `<`, and removed dead style definitions.
- **Asset & Code Hygiene (`Core.lua`, `KillingBlow.lua`, `Options.lua`, `Media/fonts/`):** Removed the unreferenced `119 KB` `ExpresswayFree.{ttf,txt}` font files, removed dead `DEFAULTS.scale` and duplicate subtitle setup, refreshed `README.md`, and upgraded CI to `actions/checkout@v5`.

## [1.0.2] - 2026-12-29

### Changed
- **Killing Blow Alert Banner (`KillingBlow.lua`):** Matched the background and border to the Nemesis Forever alert popup with an aged-parchment fill (`QuestBG-Parchment` + darkened edges), crimson `UI-DialogBox-Border`, dark-ink victim name, crimson divider, and normal-blend crimson backing behind the flanking glowing-eye skulls so nothing washes out on parchment.

### Fixed & Optimized
- **Coexistence & Load Order (`Core.lua`, `Execute.lua`, `KillingBlow.lua`):** Cached coexistence checks for zero allocations, fixed the `RangeForever` load-order race (`RangeForever.KillingBlow ~= nil`), stacked Execute markers above Nemesis nameplate icons, and released `V`/`Ctrl+V` bindings if **Arsenal Forever** activates mid-session.
- **Settings & Minimap (`Options.lua`, `Minimap.lua`):** Added combat-lockdown guards on `HideUIPanel`, live subtitle refreshes, nil-DB guards, and `DragOnUpdate`/`OnHide` minimap drag cleanup.

## [1.0.1] - 2026-12-28

### Changed
- **Custom Execute Marker Skull (`Execute.lua`, `Media/skull.tga`):** Replaced Blizzard's tinted raid skull with Last Hit Forever's custom `256×256` obsidian, burnished-gold, and crimson-ruby skull on a smooth transparent background with cut-out eye sockets so the pulsing red glow shines through the eyes.
- **Harmonized Hi-Res Media (`Media/icon.tga`, `Media/minimap.tga`, `Options.lua`, `Minimap.lua`):** Color-matched the skull gold, gunmetal, and ruby palette to the rest of the Forever addon family, upgraded `icon.tga` and `minimap.tga` to `128×128` transparent TGAs (removing square corner edges on the minimap button and settings header), enabled `TRILINEAR` texture filtering across Execute, Options, and Minimap, and updated tooltip/description copy from "Red Skull" to the custom execute skull.
- **Forever-Branded Killing Blow Banner (`KillingBlow.lua`):** Redesigned the Killing Blow alert popup to match Last Hit Forever's window chrome with a dark crimson-to-obsidian stone gradient, antique-gold border, crimson top rule, Morpheus serif `KILLING BLOW!` title flanked by glowing-eye skulls, gold divider, and victim name in antique gold.

## [1.0.0] - 2026-12-25

Initial standalone release of **Last Hit Forever** — pairing the **Killing Blow Alert** and **Low-Health Execute Marker** from Arsenal Forever v1.3.0 for WoW Forever (`Interface: 16001`).

### Added
- **Killing Blow Alert** (`KillingBlow.lua`) — banner and optional Northshire Abbey bell on enemy player killing blows, using readable battleground scoreboard tracking, lifetime stat deltas paired with honourable kills, and secret-safe fallbacks to prevent false NPC triggers.
- **Low-Health Execute Marker** (`Execute.lua`) — pulsing Red Skull overlay above low-HP hostile enemy nameplates using Blizzard's secret-safe `C_CurveUtil.CreateCurve()` + `UnitHealthPercent()` pipeline piped directly to `SetAlpha()` (with readable fallback), independent **Players** and **NPCs** toggles (both off = disabled, 0% CPU), **HP threshold** (`5%–50%`), live **Marker height** (`-60` to `+100 px`, calibrated `0` baseline), optional **Lock enemy nameplates on**, and a 5-second **Test** preview.
- **Standalone Settings & Controls** (`Options.lua`, `Minimap.lua`) — parchment settings window (`/lasthit`, `/lasthitforever`, `/lhf`), minimap button with header toggle, AddOn Compartment entry, and Blizzard **Options → AddOns → Last Hit Forever** panel.
- **Isolated Storage & Three-Way Coexistence** (`Core.lua`) — independent `LastHitForeverDB` SavedVariables and strict `LastHitForever` namespace isolation with read-only, fail-silent detection for **Arsenal Forever** and **Range Forever** so alerts and markers never double up when multiple addons are installed.
- **Finalized Branding & Packaging** — `Media/icon.tga` and `Media/minimap.tga`, `Media/glow.tga`, `Media/fonts/ExpresswayFree.ttf`, `.pkgmeta`, and BigWigs packager workflow.
- **WoW Forever (`16001`) Compliance** — preserves all `issecretvalue` guards, never registers `COMBAT_LOG_EVENT_UNFILTERED`, never calls `C_DeathRecap`, and unregisters all game events (0% CPU) when features are disabled.
