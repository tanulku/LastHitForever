# Changelog

## [1.0.0] - 2026-12-25

Initial standalone release of **Last Hit Forever** — pairing the **Killing Blow Alert** and **Low-Health Execute Marker** from Arsenal Forever v1.3.0 for WoW Forever (`Interface: 16001`).

### Added
- **Killing Blow Alert** (`KillingBlow.lua`) — banner and optional Northshire Abbey bell on enemy player killing blows, using readable battleground scoreboard tracking, lifetime stat deltas paired with honourable kills, and secret-safe fallbacks to prevent false NPC triggers.
- **Low-Health Execute Marker** (`Execute.lua`) — pulsing Red Skull overlay above low-HP hostile enemy nameplates using Blizzard's secret-safe `C_CurveUtil.CreateCurve()` + `UnitHealthPercent()` pipeline piped directly to `SetAlpha()` (with readable fallback), independent **Players** and **NPCs** toggles (both off = disabled, 0% CPU), **HP threshold** (`5%–50%`), live **Marker height** (`-60` to `+100 px`, calibrated `0` baseline), optional **Lock enemy nameplates on**, and a 5-second **Test** preview.
- **Standalone Settings & Controls** (`Options.lua`, `Minimap.lua`) — parchment settings window (`/lasthit`, `/lasthitforever`, `/lhf`), minimap button with header toggle, AddOn Compartment entry, and Blizzard **Options → AddOns → Last Hit Forever** panel.
- **Isolated Storage & Three-Way Coexistence** (`Core.lua`) — independent `LastHitForeverDB` SavedVariables and strict `LastHitForever` namespace isolation with read-only, fail-silent detection for **Arsenal Forever** and **Range Forever** so alerts and markers never double up when multiple addons are installed.
- **Finalized Branding & Packaging** — `Media/icon.tga` and `Media/minimap.tga`, `Media/glow.tga`, `Media/fonts/ExpresswayFree.ttf`, `.pkgmeta`, and BigWigs packager workflow.
- **WoW Forever (`16001`) Compliance** — preserves all `issecretvalue` guards, never registers `COMBAT_LOG_EVENT_UNFILTERED`, never calls `C_DeathRecap`, and unregisters all game events (0% CPU) when features are disabled.
