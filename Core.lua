-- LastHitForever - Core: startup, defaults, coexistence guard, AddOns panel, and /lasthit

local ADDON, ns = ...
_G.LastHitForever = ns

local function Print(...)
  print("|cffd93a3aLast Hit|r |cffe7c45bForever|r:", ...)
end
ns.Print = Print

ns.DEFAULTS = {
  scale = 1.0,                -- killing blow banner scale
  killAlert = true,           -- banner when you land a killing blow on an enemy player (KillingBlow.lua)
  killSound = true,           -- Northshire Abbey bell with the killing blow alert
  execPlayers = true,         -- pulsing Red Skull on low-HP enemy players (Execute.lua)
  execNPCs = true,            -- pulsing Red Skull on low-HP hostile NPCs (both off = disabled, 0% CPU)
  execThreshold = 25,         -- % HP threshold (5-50, step 5)
  execOffsetY = 0,            -- px vertical offset from calibrated -6 px baseline (-60 to +100, step 2)
  execLockNameplates = false, -- force enemy nameplates ON and block V / Ctrl+V toggles while checked
  minimapButton = true,       -- Last Hit Forever button on the minimap
  minimapAngle = 325,         -- angle around the minimap
}

---------------------------------------------------------------------------
-- Read-only, fail-silent three-way coexistence (Arsenal Forever & Range Forever)
---------------------------------------------------------------------------
local arsenalLoaded = false
local rangeLoaded = false

local function IsAddonLoadedSafe(name, globalRef)
  if globalRef ~= nil then return true end
  if C_AddOns and C_AddOns.IsAddOnLoaded then
    local ok, loaded = pcall(C_AddOns.IsAddOnLoaded, name)
    if ok and loaded then return true end
  elseif IsAddOnLoaded then
    local ok, loaded = pcall(IsAddOnLoaded, name)
    if ok and loaded then return true end
  end
  return false
end

local function ArsenalKBOn()
  local db = _G.ArsenalForeverDB
  return arsenalLoaded and type(db) == "table" and db.killAlert == true
end

local function ArsenalExecOn()
  local db = _G.ArsenalForeverDB
  return arsenalLoaded and type(db) == "table" and (db.execPlayers == true or db.execNPCs == true)
end

local function RangeKBOn()
  if not rangeLoaded or arsenalLoaded then return false end
  local rf = _G.RangeForever
  if type(rf) ~= "table" or rf.KillingBlow == nil then return false end
  local db = _G.RangeForeverDB
  return type(db) == "table" and db.killAlert == true
end

function ns:RefreshCoexistence()
  local aKB = ArsenalKBOn()
  local rKB = RangeKBOn()
  local aExec = ArsenalExecOn()
  ns.arsenalLoaded = arsenalLoaded
  ns.rangeLoaded = rangeLoaded
  ns.kbSuppressed = (aKB or rKB) and true or false
  ns.kbSuppressedBy = aKB and "Arsenal Forever" or (rKB and "Range Forever" or nil)
  ns.execSuppressed = aExec and true or false
  ns.execSuppressedBy = aExec and "Arsenal Forever" or nil
end

function ns:IsKBSuppressed()
  return ArsenalKBOn() or RangeKBOn()
end

function ns:IsExecuteSuppressed()
  return ArsenalExecOn()
end

function ns:ApplySettings()
  ns:RefreshCoexistence()
  if ns.Minimap then ns.Minimap:Init() end
  if ns.KillingBlow then ns.KillingBlow:ApplySettings() end
  if ns.Execute then ns.Execute:ApplySettings() end
end

function ns:OpenSettings()
  if ns.Options then ns.Options:Toggle() end
end

---------------------------------------------------------------------------
-- Options > AddOns > Last Hit Forever
---------------------------------------------------------------------------
local function RegisterSettings()
  if not (Settings and Settings.RegisterCanvasLayoutCategory and Settings.RegisterAddOnCategory) then return end
  local canvas = CreateFrame("Frame")
  local title = canvas:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
  title:SetPoint("TOPLEFT", 16, -16)
  title:SetText("Last Hit Forever")
  local desc = canvas:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  desc:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -8)
  desc:SetText("Killing Blow Alert and Low-Health Execute Marker for WoW Forever.")

  local open = CreateFrame("Button", nil, canvas, "UIPanelButtonTemplate")
  open:SetSize(230, 24)
  open:SetPoint("TOPLEFT", desc, "BOTTOMLEFT", 0, -16)
  open:SetText("Open Last Hit Forever settings")
  open:SetScript("OnClick", function()
    if SettingsPanel and SettingsPanel:IsShown() and not InCombatLockdown() then HideUIPanel(SettingsPanel) end
    if ns.Options then ns.Options:Show() end
  end)

  local testKB = CreateFrame("Button", nil, canvas, "UIPanelButtonTemplate")
  testKB:SetSize(130, 24)
  testKB:SetPoint("LEFT", open, "RIGHT", 8, 0)
  testKB:SetText("Test Killing Blow")
  testKB:SetScript("OnClick", function()
    if ns.KillingBlow then ns.KillingBlow:Show(UnitName("player")) end
  end)

  local testExec = CreateFrame("Button", nil, canvas, "UIPanelButtonTemplate")
  testExec:SetSize(110, 24)
  testExec:SetPoint("LEFT", testKB, "RIGHT", 8, 0)
  testExec:SetText("Test Execute")
  testExec:SetScript("OnClick", function()
    if ns.Execute then ns.Execute:Test() end
  end)

  local ok, cat = pcall(Settings.RegisterCanvasLayoutCategory, canvas, "Last Hit Forever")
  if ok and cat then pcall(Settings.RegisterAddOnCategory, cat) end
end

---------------------------------------------------------------------------
-- Startup
---------------------------------------------------------------------------
local reminderShown = false

local function PrintLoginReminder()
  if reminderShown then return end
  reminderShown = true
  if ns.kbSuppressed and ns.execSuppressed then
    Print("Arsenal Forever is already enabled with Killing Blow Alert and Low-Health Execute Marker turned on. Pausing standalone Last Hit Forever to avoid duplicate banners, bells, and skulls — you can safely disable one of the two.")
  elseif ns.kbSuppressed then
    Print((ns.kbSuppressedBy or "Another addon") .. " is already enabled with Killing Blow Alert turned on. Pausing Last Hit Forever's Killing Blow Alert to avoid duplicate banners and bells (Execute Marker remains active) — you can safely disable one of the two.")
  elseif ns.execSuppressed then
    Print("Arsenal Forever is already enabled with Low-Health Execute Marker turned on. Pausing Last Hit Forever's Execute Marker to avoid duplicate skulls (Killing Blow Alert remains active) — you can safely disable one of the two.")
  elseif ns.arsenalLoaded then
    Print("Arsenal Forever is also enabled and includes Killing Blow Alert and Low-Health Execute Marker (both currently off in /af > Combat). Keeping Last Hit Forever active; disable one of the two if you prefer.")
  end
end

local frame = CreateFrame("Frame")
frame:RegisterEvent("ADDON_LOADED")
frame:RegisterEvent("PLAYER_LOGIN")
frame:SetScript("OnEvent", function(_, event, arg)
  if event == "ADDON_LOADED" then
    if arg == ADDON then
      LastHitForeverDB = LastHitForeverDB or {}
      ns.db = LastHitForeverDB
      for k, v in pairs(ns.DEFAULTS) do
        if ns.db[k] == nil then ns.db[k] = v end
      end
      if type(ns.db.killSound) ~= "boolean" then ns.db.killSound = true end
    end
  elseif event == "PLAYER_LOGIN" then
    arsenalLoaded = IsAddonLoadedSafe("ArsenalForever", _G.ArsenalForever)
    rangeLoaded = IsAddonLoadedSafe("RangeForever", _G.RangeForever)
    ns:RefreshCoexistence()
    pcall(RegisterSettings)
    ns:ApplySettings()
    PrintLoginReminder()
    frame:UnregisterEvent("ADDON_LOADED")
    frame:UnregisterEvent("PLAYER_LOGIN")
  end
end)

---------------------------------------------------------------------------
-- /lasthit, /lasthitforever, /lhf
---------------------------------------------------------------------------
SLASH_LASTHITFOREVER1 = "/lasthit"
SLASH_LASTHITFOREVER2 = "/lasthitforever"
SLASH_LASTHITFOREVER3 = "/lhf"
SlashCmdList.LASTHITFOREVER = function(msg)
  msg = strtrim(msg or ""):lower()
  if msg == "" or msg == "settings" or msg == "options" then
    if ns.Options then ns.Options:Toggle() end
  elseif msg == "testkb" then
    if ns.KillingBlow then ns.KillingBlow:Show(UnitName("player")) end
  elseif msg == "testexec" then
    if ns.Execute then ns.Execute:Test() end
  elseif msg == "kbdebug" then
    if ns.KillingBlow then ns.KillingBlow:ToggleDebug() end
  elseif msg == "executedebug" then
    if ns.Execute then ns.Execute:Debug() end
  else
    Print("Killing Blow Alert and Low-Health Execute Marker.")
    print("  /lasthit - settings   /lasthit testkb - preview killing blow banner   /lasthit testexec - preview execute marker   /lasthit kbdebug   /lasthit executedebug")
  end
end
