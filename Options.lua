-- LastHitForever - Settings window (/lasthit, minimap Left-click, Options > AddOns > Last Hit Forever)
-- Dark metal window frame over a dark stone body, dark crimson header band with
-- the Last Hit emblem and Minimap button toggle, and an aged-parchment page.

local ADDON, ns = ...

local O = {}
ns.Options = O

local SERIF = "Fonts\\MORPHEUS.TTF"
local SANS = "Fonts\\FRIZQT__.TTF"
local WHITE = "Interface\\Buttons\\WHITE8x8"

local C = {
  INK = { 0.14, 0.09, 0.04 },
  INK_MUTED = { 0.36, 0.27, 0.19 },
  PARCHMENT = { 0.90, 0.81, 0.61 },
  PARCHMENT_EDGE = { 0.35, 0.23, 0.09 },
  SECTION = { 0.13, 0.05, 0.05 },
  RULE = { 0.75, 0.16, 0.13 },
  GOLD = { 0.91, 0.77, 0.36 },
  LIGHT_TITLE = { 0.91, 0.83, 0.63 },
  LIGHT_TEXT = { 0.85, 0.78, 0.63 },
}

local CHROME_LAYOUTS = { "ButtonFrameTemplateNoPortrait", "PortraitFrameTemplateMinimizable" }
local PARCHMENT_ATLASES = { "QuestBG-Parchment", "QuestDetailsBackgrounds", "Professions-Recipe-Background" }

local frame

local function Text(parent, size, color, serif, justify)
  local fs = parent:CreateFontString(nil, "OVERLAY")
  fs:SetFont(serif and SERIF or SANS, size, "")
  fs:SetTextColor(color[1], color[2], color[3])
  fs:SetShadowOffset(0, 0)
  fs:SetJustifyH(justify or "LEFT")
  return fs
end

local function Rule(parent, color, alpha, height)
  local t = parent:CreateTexture(nil, "ARTWORK")
  t:SetColorTexture(color[1], color[2], color[3], alpha or 0.6)
  if t.SetSnapToPixelGrid then t:SetSnapToPixelGrid(true) end
  if t.SetTexelSnappingBias then t:SetTexelSnappingBias(0) end
  local h = height or 1
  if PixelUtil and PixelUtil.SetHeight then
    PixelUtil.SetHeight(t, h, h)
  else
    t:SetHeight(h)
  end
  return t
end

local function Window(f)
  local bg = f:CreateTexture(nil, "BACKGROUND", nil, -8)
  bg:SetPoint("TOPLEFT", 3, -3)
  bg:SetPoint("BOTTOMRIGHT", -3, 3)
  bg:SetColorTexture(0.07, 0.06, 0.06, 0.97)
  local rock = f:CreateTexture(nil, "BACKGROUND", nil, -7)
  rock:SetAllPoints(bg)
  rock:SetTexture("Interface\\FrameGeneral\\UI-Background-Rock", "REPEAT", "REPEAT")
  rock:SetHorizTile(true)
  rock:SetVertTile(true)
  rock:SetVertexColor(0.42, 0.38, 0.38, 0.6)

  local applied = false
  if NineSliceUtil and NineSliceUtil.ApplyLayoutByName then
    local ok, border = pcall(CreateFrame, "Frame", nil, f, "NineSlicePanelTemplate")
    if ok and border then
      border:SetAllPoints()
      border:SetFrameLevel(f:GetFrameLevel() + 20)
      for _, layout in ipairs(CHROME_LAYOUTS) do
        if pcall(NineSliceUtil.ApplyLayoutByName, border, layout) then
          applied = true
          break
        end
      end
      if not applied then border:Hide() end
    end
  end
  if not applied then
    f:SetBackdrop({ edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border", edgeSize = 24,
      insets = { left = 6, right = 6, top = 6, bottom = 6 } })
    f:SetBackdropBorderColor(0.6, 0.58, 0.55, 1)
  end
  f.inset = applied and { top = 26, side = 8, bottom = 8 } or { top = 26, side = 10, bottom = 10 }

  local titleLayer = CreateFrame("Frame", nil, f)
  titleLayer:SetAllPoints()
  titleLayer:SetFrameLevel(f:GetFrameLevel() + 25)
  local title = Text(titleLayer, 12, C.LIGHT_TITLE, false, "CENTER")
  title:SetPoint("TOP", 0, applied and -5 or -9)
  title:SetText("Last Hit Forever")

  local close = CreateFrame("Button", nil, f, "UIPanelCloseButton")
  close:SetFrameLevel(f:GetFrameLevel() + 30)
  close:SetPoint("TOPRIGHT", applied and 1 or -4, applied and 0 or -4)
  close:SetScript("OnClick", function() f:Hide() end)
end

local function EdgeShade(parent, point, size, vertical, flip, alpha)
  local c = C.PARCHMENT_EDGE
  local t = parent:CreateTexture(nil, "BACKGROUND", nil, 2)
  t:SetTexture(WHITE)
  if vertical then
    t:SetPoint(point .. "LEFT")
    t:SetPoint(point .. "RIGHT")
    t:SetHeight(size)
  else
    t:SetPoint("TOP" .. point)
    t:SetPoint("BOTTOM" .. point)
    t:SetWidth(size)
  end
  local dark, clear = CreateColor(c[1], c[2], c[3], alpha), CreateColor(c[1], c[2], c[3], 0)
  local ok = pcall(t.SetGradient, t, vertical and "VERTICAL" or "HORIZONTAL",
    flip and dark or clear, flip and clear or dark)
  if not ok then t:SetColorTexture(c[1], c[2], c[3], alpha * 0.4) end
end

local function Page(parent)
  local f = CreateFrame("Frame", nil, parent, "BackdropTemplate")
  f:SetBackdrop({ edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 12,
    insets = { left = 3, right = 3, top = 3, bottom = 3 } })
  f:SetBackdropBorderColor(0.12, 0.09, 0.06, 1)
  local page = CreateFrame("Frame", nil, f)
  page:SetPoint("TOPLEFT", 3, -3)
  page:SetPoint("BOTTOMRIGHT", -3, 3)
  page:SetFrameLevel(math.max(0, f:GetFrameLevel()))
  local base = page:CreateTexture(nil, "BACKGROUND", nil, 0)
  base:SetAllPoints()
  base:SetColorTexture(C.PARCHMENT[1], C.PARCHMENT[2], C.PARCHMENT[3], 1)
  if C_Texture and C_Texture.GetAtlasInfo then
    for _, name in ipairs(PARCHMENT_ATLASES) do
      local ok, info = pcall(C_Texture.GetAtlasInfo, name)
      if ok and info then
        local art = page:CreateTexture(nil, "BACKGROUND", nil, 1)
        art:SetAllPoints()
        pcall(art.SetAtlas, art, name)
        break
      end
    end
  end
  EdgeShade(page, "TOP", 30, true, false, 0.55)
  EdgeShade(page, "BOTTOM", 30, true, true, 0.55)
  EdgeShade(page, "LEFT", 34, false, true, 0.6)
  EdgeShade(page, "RIGHT", 34, false, false, 0.6)
  return f
end

local function Section(parent)
  local f = CreateFrame("Frame", nil, parent)
  local bg = f:CreateTexture(nil, "BACKGROUND", nil, 1)
  bg:SetAllPoints()
  bg:SetColorTexture(C.SECTION[1], C.SECTION[2], C.SECTION[3], 0.94)
  local top = Rule(f, C.RULE, 0.7)
  top:SetPoint("TOPLEFT")
  top:SetPoint("TOPRIGHT")
  local bottom = f:CreateTexture(nil, "ARTWORK")
  bottom:SetColorTexture(0, 0, 0, 0.8)
  bottom:SetPoint("BOTTOMLEFT")
  bottom:SetPoint("BOTTOMRIGHT")
  bottom:SetHeight(1)
  return f
end

local function Heading(parent, text, x, y, width)
  local h = Text(parent, 15, C.INK, true)
  h:SetPoint("TOPLEFT", x, y)
  h:SetText(text)
  local r = Rule(parent, C.RULE, 0.55, 2)
  if PixelUtil and PixelUtil.SetPoint then
    PixelUtil.SetPoint(r, "TOPLEFT", h, "BOTTOMLEFT", 0, -3)
    PixelUtil.SetWidth(r, width)
  else
    r:SetPoint("TOPLEFT", h, "BOTTOMLEFT", 0, -3)
    r:SetWidth(width)
  end
  return h
end

local function Button(parent, text, w, onClick)
  local b = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
  b:SetSize(w, 22)
  b:SetText(text)
  if onClick then b:SetScript("OnClick", onClick) end
  return b
end

local function AttachTooltip(widget, tip)
  if not tip then return end
  widget:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:SetText(tip, 1, 1, 1, 1, true)
    GameTooltip:Show()
  end)
  widget:SetScript("OnLeave", function() GameTooltip:Hide() end)
end

local function Set(key, value)
  ns.db[key] = value
  ns:ApplySettings()
end

local function Check(parent, label, key, tip)
  local cb = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")
  cb:SetSize(24, 24)
  cb.label = Text(cb, 12, C.INK)
  cb.label:SetPoint("LEFT", cb, "RIGHT", 2, 0)
  cb.label:SetText(label)
  cb:SetScript("OnClick", function(self) Set(key, self:GetChecked() and true or false) end)
  AttachTooltip(cb, tip)
  function cb:Refresh() self:SetChecked(ns.db[key] and true or false) end
  return cb
end

local function LightCheck(parent, label, key, tip)
  local cb = Check(parent, label, key, tip)
  cb.label:SetTextColor(C.LIGHT_TITLE[1], C.LIGHT_TITLE[2], C.LIGHT_TITLE[3])
  return cb
end

---------------------------------------------------------------------------
-- The window
---------------------------------------------------------------------------
local function Build()
  frame = CreateFrame("Frame", "LastHitForeverOptions", UIParent, "BackdropTemplate")
  frame:SetSize(720, 368)
  frame:SetPoint("CENTER", 0, 40)
  frame:SetFrameStrata("DIALOG")
  frame:SetToplevel(true)
  frame:SetClampedToScreen(true)
  frame:SetMovable(true)
  frame:EnableMouse(true)
  frame:RegisterForDrag("LeftButton")
  frame:SetScript("OnDragStart", frame.StartMoving)
  frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
  tinsert(UISpecialFrames, "LastHitForeverOptions")
  Window(frame)
  local inset = frame.inset

  -- Header band with the Last Hit emblem
  local header = Section(frame)
  header:SetPoint("TOPLEFT", inset.side, -inset.top)
  header:SetPoint("TOPRIGHT", -inset.side, -inset.top)
  header:SetHeight(58)

  local logo = header:CreateTexture(nil, "ARTWORK")
  if not pcall(logo.SetTexture, logo, "Interface\\AddOns\\LastHitForever\\Media\\minimap", "CLAMP", "CLAMP", "TRILINEAR") then
    logo:SetTexture("Interface\\AddOns\\LastHitForever\\Media\\minimap")
  end
  logo:SetSize(44, 44)
  logo:SetPoint("LEFT", 10, 0)

  local title = Text(header, 22, C.LIGHT_TITLE, true)
  title:SetPoint("TOPLEFT", logo, "TOPRIGHT", 10, -4)
  title:SetText("LAST HIT FOREVER")

  local page = Page(frame)
  page:SetPoint("TOPLEFT", header, "BOTTOMLEFT", 0, -6)
  page:SetPoint("BOTTOMRIGHT", -inset.side, inset.bottom)

  frame.controls = {}
  local function Track(c) frame.controls[#frame.controls + 1] = c; return c end

  local mini = Track(LightCheck(header, "Minimap button", "minimapButton",
    "The Last Hit Forever button on the minimap. Hidden, open settings with /lasthit."))
  mini:SetPoint("RIGHT", header, "RIGHT", -114, 0)

  local sub = Text(header, 11, C.LIGHT_TEXT)
  sub:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -2)
  sub:SetPoint("RIGHT", mini, "LEFT", -12, 0)
  sub:SetWordWrap(false)
  sub:SetText("Killing blow alerts and low-health execute nameplates.")
  frame.subtitle = sub

  -------------------------------------------------------------------------
  -- Left column: Killing Blow Alert
  -------------------------------------------------------------------------
  local h = Heading(page, "Killing Blow Alert", 20, -14, 318)

  local kill = Track(Check(page, "Killing blow alert", "killAlert",
    "A banner under your character when you land the killing blow on an enemy player."))
  kill:SetPoint("TOPLEFT", h, "BOTTOMLEFT", 0, -8)

  local testKill = Button(page, "Test", 74, function()
    if ns.KillingBlow then ns.KillingBlow:Show(UnitName("player")) end
  end)
  testKill:SetPoint("LEFT", kill, "LEFT", 244, 0)
  AttachTooltip(testKill, "Preview the Killing Blow banner (and bell if enabled).")

  local killSound = Track(Check(page, "Play Northshire bell", "killSound",
    "Ring the Northshire Abbey bell with the alert."))
  killSound:SetPoint("TOPLEFT", kill, "BOTTOMLEFT", 0, -4)

  local killNote = Text(page, 11, C.INK_MUTED)
  killNote:SetPoint("TOPLEFT", killSound, "BOTTOMLEFT", 2, -6)
  killNote:SetWidth(314)
  killNote:SetSpacing(2)
  killNote:SetText(
    "Triggers on enemy player killing blows using battleground scoreboard tracking, "
    .. "lifetime stat deltas paired with honourable kills, and secret-safe fallbacks so NPC kills never trigger. "
    .. "Uncheck to unregister all events (0% CPU)."
  )

  -------------------------------------------------------------------------
  -- Right column: Low-Health Execute Marker
  -------------------------------------------------------------------------
  h = Heading(page, "Low-Health Execute Marker", 366, -14, 318)

  local execPlayers = Track(Check(page, "Players", "execPlayers",
    "Show the pulsing execute skull above low-health enemy players. Uncheck both Players and NPCs to turn off (0% CPU)."))
  execPlayers:SetPoint("TOPLEFT", h, "BOTTOMLEFT", 0, -8)

  local execNPCs = Track(Check(page, "NPCs", "execNPCs",
    "Show the pulsing execute skull above low-health hostile NPCs and mobs. Uncheck both Players and NPCs to turn off (0% CPU)."))
  execNPCs:SetPoint("LEFT", execPlayers, "LEFT", 96, 0)

  local testExec = Button(page, "Test", 74, function()
    if ns.Execute then ns.Execute:Test() end
  end)
  testExec:SetPoint("LEFT", execPlayers, "LEFT", 244, 0)
  AttachTooltip(testExec, "Preview the execute skull marker on your target's nameplate (or centered on screen) for 5 seconds.")

  local execPct = CreateFrame("Frame", nil, page)
  execPct:SetSize(314, 24)
  execPct:SetPoint("TOPLEFT", execPlayers, "BOTTOMLEFT", 4, -4)
  execPct:EnableMouse(true)
  local execPctLbl = Text(execPct, 12, C.INK)
  execPctLbl:SetPoint("LEFT")
  execPctLbl:SetText("HP threshold")
  local execPlus = Button(execPct, "+", 24)
  execPlus:SetPoint("RIGHT")
  local execVal = Text(execPct, 12, C.INK, false, "CENTER")
  execVal:SetWidth(76)
  execVal:SetPoint("RIGHT", execPlus, "LEFT", -6, 0)
  local execMinus = Button(execPct, "-", 24)
  execMinus:SetPoint("RIGHT", execVal, "LEFT", -6, 0)
  function execPct:Refresh()
    local v = tonumber(ns.db.execThreshold) or 25
    execVal:SetText(string.format("%d%%", v))
    local on = (ns.db.execPlayers or ns.db.execNPCs) and true or false
    execMinus:SetEnabled(on)
    execPlus:SetEnabled(on)
    self:SetAlpha(on and 1 or 0.45)
  end
  local function BumpExecPct(d)
    local cur = tonumber(ns.db.execThreshold) or 25
    local v = math.max(5, math.min(50, cur + d))
    v = math.floor(v / 5 + 0.5) * 5
    Set("execThreshold", v)
    execPct:Refresh()
  end
  execMinus:SetScript("OnClick", function() BumpExecPct(-5) end)
  execPlus:SetScript("OnClick", function() BumpExecPct(5) end)
  AttachTooltip(execPct, "Enemy health percentage where the execute skull appears (5%–50%, in 5% steps). Rebuilds the secret-safe curve immediately.")
  Track(execPct)

  local execHeight = CreateFrame("Frame", nil, page)
  execHeight:SetSize(314, 24)
  execHeight:SetPoint("TOPLEFT", execPct, "BOTTOMLEFT", 0, -4)
  execHeight:EnableMouse(true)
  local execHLbl = Text(execHeight, 12, C.INK)
  execHLbl:SetPoint("LEFT")
  execHLbl:SetText("Marker height")
  local execHPlus = Button(execHeight, "+", 24)
  execHPlus:SetPoint("RIGHT")
  local execHVal = Text(execHeight, 12, C.INK, false, "CENTER")
  execHVal:SetWidth(76)
  execHVal:SetPoint("RIGHT", execHPlus, "LEFT", -6, 0)
  local execHMinus = Button(execHeight, "-", 24)
  execHMinus:SetPoint("RIGHT", execHVal, "LEFT", -6, 0)
  function execHeight:Refresh()
    local v = tonumber(ns.db.execOffsetY) or 0
    execHVal:SetText(string.format("%+d", v))
    local on = (ns.db.execPlayers or ns.db.execNPCs) and true or false
    execHMinus:SetEnabled(on)
    execHPlus:SetEnabled(on)
    self:SetAlpha(on and 1 or 0.45)
  end
  local function BumpExecHeight(d)
    local cur = tonumber(ns.db.execOffsetY) or 0
    local v = math.max(-60, math.min(100, cur + d))
    v = math.floor(v / 2 + 0.5) * 2
    Set("execOffsetY", v)
    execHeight:Refresh()
  end
  execHMinus:SetScript("OnClick", function() BumpExecHeight(-2) end)
  execHPlus:SetScript("OnClick", function() BumpExecHeight(2) end)
  AttachTooltip(execHeight, "Moves the execute skull up (+) or down (-) above enemy nameplates (-60 to +100 px, in 2 px steps). Updates live during Test.")
  Track(execHeight)

  execPlayers:HookScript("OnClick", function()
    execPct:Refresh()
    execHeight:Refresh()
  end)
  execNPCs:HookScript("OnClick", function()
    execPct:Refresh()
    execHeight:Refresh()
  end)

  local execLock = Track(Check(page, "Lock enemy nameplates on", "execLockNameplates",
    "Forces enemy nameplates ON and blocks your V / Ctrl+V toggle shortcuts so you can't turn them off by accident. Uncheck anytime to restore normal shortcuts (changes made in combat apply right after combat)."))
  execLock:SetPoint("TOPLEFT", execHeight, "BOTTOMLEFT", -4, -6)

  -------------------------------------------------------------------------
  -- Full-width bottom section: How it works
  -------------------------------------------------------------------------
  h = Heading(page, "How it works", 20, -180, 664)

  local notes = Text(page, 11, C.INK_MUTED)
  notes:SetPoint("TOPLEFT", h, "BOTTOMLEFT", 2, -8)
  notes:SetWidth(662)
  notes:SetSpacing(3)
  notes:SetText(
    "The Low-Health Execute Marker pulses a skull above visible hostile enemy nameplates (press V to turn enemy nameplates on) "
    .. "using Blizzard's secret-safe curve pipeline, so multiple enemies highlight at once without reading hidden health values. "
    .. "The Killing Blow Alert celebrates the finish with a banner and optional bell when you land a killing blow on an enemy player. "
    .. "Each feature registers its own game events independently — disabling both uses 0% CPU."
  )

  local function UpdateSubtitle()
    if ns.RefreshCoexistence then ns:RefreshCoexistence() end
    if not frame.subtitle then return end
    if ns.kbSuppressed and ns.execSuppressed then
      frame.subtitle:SetText("Paused while Arsenal Forever's modules are on")
      frame.subtitle:SetTextColor(C.GOLD[1], C.GOLD[2], C.GOLD[3])
    elseif ns.kbSuppressed then
      frame.subtitle:SetText("Killing Blow paused (" .. (ns.kbSuppressedBy or "another addon") .. " is on)")
      frame.subtitle:SetTextColor(C.GOLD[1], C.GOLD[2], C.GOLD[3])
    elseif ns.execSuppressed then
      frame.subtitle:SetText("Execute Marker paused (Arsenal Forever is on)")
      frame.subtitle:SetTextColor(C.GOLD[1], C.GOLD[2], C.GOLD[3])
    else
      frame.subtitle:SetText("Killing blow alerts and low-health execute nameplates.")
      frame.subtitle:SetTextColor(C.LIGHT_TEXT[1], C.LIGHT_TEXT[2], C.LIGHT_TEXT[3])
    end
  end

  kill:HookScript("OnClick", UpdateSubtitle)
  execPlayers:HookScript("OnClick", UpdateSubtitle)
  execNPCs:HookScript("OnClick", UpdateSubtitle)

  frame:SetScript("OnShow", function(self)
    UpdateSubtitle()
    for _, c in ipairs(self.controls) do c:Refresh() end
  end)
  frame:Hide()
end

function O:Show()
  if not ns.db then return end
  if not frame then Build() end
  frame:Show()
  if frame.Raise then frame:Raise() end
end

function O:Hide()
  if frame then frame:Hide() end
end

function O:Toggle()
  if frame and frame:IsShown() then self:Hide() else self:Show() end
end
