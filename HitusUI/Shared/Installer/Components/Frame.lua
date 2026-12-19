local Installer = HitusUI:GetModule("Installer")
local Components = Installer.Components
local theme = Installer.Theme
local size = theme.size
local AceGUI = LibStub("AceGUI-3.0")

local windowType = "HitusUIInstallerWindow"
local anchorLayout = "HitusUIInstallerAnchors"

-- AceGUI owns the children; this fixed layout positions them with explicit anchors.
AceGUI:RegisterLayout(anchorLayout, function() end)

local function tint(texture, color, alpha)
  texture:SetColorTexture(color[1], color[2], color[3], alpha or 1)
end

local function fill(frame, color, layer, alpha)
  local texture = frame:CreateTexture(nil, layer or "BACKGROUND")
  texture:SetAllPoints()
  tint(texture, color, alpha)
  return texture
end

AceGUI:RegisterWidgetType(windowType, function()
  local frame = CreateFrame("Frame", windowType .. AceGUI:GetNextWidgetNum(windowType), UIParent)
  frame:SetFrameStrata("DIALOG")
  frame:EnableMouse(true)
  frame:SetMovable(true)
  frame:SetClampedToScreen(true)
  frame:Hide()
  local outline = frame:CreateTexture(nil, "BACKGROUND")
  outline:SetPoint("TOPLEFT", -size.border, size.border)
  outline:SetPoint("BOTTOMRIGHT", size.border, -size.border)
  tint(outline, theme.border)

  local background = frame:CreateTexture(nil, "BORDER")
  background:SetAllPoints()
  background:SetColorTexture(1, 1, 1)
  background:SetGradient("VERTICAL", CreateColor(unpack(theme.background)), CreateColor(unpack(theme.backgroundTop)))
  tinsert(UISpecialFrames, frame:GetName())

  local content = CreateFrame("Frame", nil, frame)
  content:SetAllPoints()

  local widget = AceGUI:RegisterAsContainer({ type = windowType, frame = frame, content = content })

  function widget:OnAcquire()
    self:SetWidth(size.width)
    self:SetHeight(size.height)
    self:SetPoint("CENTER")
  end

  function widget:Show()
    self.frame:Show()
  end

  function widget:Hide()
    self.frame:Hide()
  end

  frame:SetScript("OnShow", function()
    widget:Fire("OnShow")
  end)
  frame:SetScript("OnHide", function()
    widget:Fire("OnClose")
  end)

  return widget
end, 1)

local function createRegion(parent, color)
  local group = AceGUI:Create("SimpleGroup")
  group:SetLayout(anchorLayout)
  group:SetAutoAdjustHeight(false)
  group.frame:SetFrameStrata("DIALOG")
  if color then
    fill(group.frame, color)
  end
  parent:AddChild(group)
  return group
end

function Components.Window()
  local window = AceGUI:Create(windowType)
  window:SetLayout(anchorLayout)
  return window
end

Components.Tint = tint
Components.Fill = fill
Components.Region = createRegion
