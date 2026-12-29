-- LastHitForever - Minimap button + AddOn compartment entry
-- Left-click: settings | Drag: move this button

local ADDON, ns = ...

local MM = {}
ns.Minimap = MM

local ICON = "Interface\\AddOns\\LastHitForever\\Media\\minimap"

local button

local function UpdatePosition()
  local angle = math.rad(ns.db.minimapAngle or 325)
  local radius = (Minimap:GetWidth() / 2) + 6
  button:ClearAllPoints()
  button:SetPoint("CENTER", Minimap, "CENTER", math.cos(angle) * radius, math.sin(angle) * radius)
end

local function ShowTooltip(owner, anchor)
  if ns.RefreshCoexistence then ns:RefreshCoexistence() end
  GameTooltip:SetOwner(owner, anchor or "ANCHOR_LEFT")
  GameTooltip:AddLine("Last Hit Forever", 0.91, 0.77, 0.36)
  if ns.kbSuppressed and ns.execSuppressed then
    GameTooltip:AddLine("Paused while Arsenal Forever's modules are on", 0.85, 0.68, 0.35)
  elseif ns.kbSuppressed then
    GameTooltip:AddLine("Killing Blow paused (" .. (ns.kbSuppressedBy or "another addon") .. " is on)", 0.85, 0.68, 0.35)
  elseif ns.execSuppressed then
    GameTooltip:AddLine("Execute Marker paused (Arsenal Forever is on)", 0.85, 0.68, 0.35)
  end
  GameTooltip:AddLine("Left-click: settings", 0.8, 0.8, 0.8)
  GameTooltip:AddLine("Drag: move this button", 0.6, 0.6, 0.6)
  GameTooltip:Show()
end

local function DragOnUpdate()
  local mx, my = Minimap:GetCenter()
  local s = Minimap:GetEffectiveScale()
  if not (mx and my and s and s > 0) then return end
  local cx, cy = GetCursorPosition()
  ns.db.minimapAngle = math.deg(math.atan2(cy / s - my, cx / s - mx))
  UpdatePosition()
end

local function Build()
  button = CreateFrame("Button", "LastHitForeverMinimapButton", Minimap)
  button:SetSize(31, 31)
  button:SetFrameStrata("MEDIUM")
  button:SetFrameLevel(8)
  button:RegisterForClicks("LeftButtonUp")
  button:RegisterForDrag("LeftButton")
  button:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")

  local bg = button:CreateTexture(nil, "BACKGROUND")
  bg:SetTexture("Interface\\Minimap\\UI-Minimap-Background")
  bg:SetSize(24, 24)
  bg:SetPoint("CENTER", 0, 1)
  bg:SetVertexColor(0.08, 0.06, 0.06, 1)

  local icon = button:CreateTexture(nil, "ARTWORK")
  if not pcall(icon.SetTexture, icon, ICON, "CLAMP", "CLAMP", "TRILINEAR") then
    icon:SetTexture(ICON)
  end
  icon:SetSize(22, 22)
  icon:SetPoint("CENTER", 0, 1)

  -- At 50px the ring's centre lines up with the button's centre (LibDBIcon layout).
  local border = button:CreateTexture(nil, "OVERLAY")
  border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
  border:SetSize(50, 50)
  border:SetPoint("TOPLEFT")
  border:SetVertexColor(0.91, 0.77, 0.36, 1)

  button:SetScript("OnClick", function()
    ns:OpenSettings()
  end)
  button:SetScript("OnDragStart", function(self) self:SetScript("OnUpdate", DragOnUpdate) end)
  button:SetScript("OnDragStop", function(self) self:SetScript("OnUpdate", nil) end)
  button:SetScript("OnHide", function(self) self:SetScript("OnUpdate", nil) end)
  button:SetScript("OnEnter", function(self) ShowTooltip(self) end)
  button:SetScript("OnLeave", function() GameTooltip:Hide() end)
end

function MM:Init()
  if not button then Build() end
  UpdatePosition()
  button:SetShown(ns.db.minimapButton)
end

function LastHitForever_OnCompartmentClick()
  ns:OpenSettings()
end

function LastHitForever_OnCompartmentEnter(_, menuButton)
  ShowTooltip(menuButton, "ANCHOR_LEFT")
end

function LastHitForever_OnCompartmentLeave()
  GameTooltip:Hide()
end
