local Installer = HitusUI:GetModule("Installer")
local Components = Installer.Components
local theme = Installer.Theme
local size = theme.size
local AceGUI = LibStub("AceGUI-3.0")

local buttonType = "HitusUIInstallerButton"
local fill, tint = Components.Fill, Components.Tint
local buttonStyles = theme.buttonStyles

AceGUI:RegisterWidgetType(buttonType, function()
  local frame = CreateFrame("Button", nil, UIParent)
  frame:Hide()
  frame:SetNormalTexture(fill(frame, theme.secondary, "ARTWORK"))
  frame:SetDisabledTexture(fill(frame, theme.muted, "ARTWORK"))
  frame:SetHighlightTexture(fill(frame, theme.foreground, "HIGHLIGHT", theme.buttonHighlightAlpha))

  local label = frame:CreateFontString(nil, "OVERLAY")

  local widget = AceGUI:RegisterAsWidget({ type = buttonType, frame = frame, label = label })

  function widget:SetText(text)
    self.label:SetText(text)
  end

  function widget:SetStyle(style)
    local colors = buttonStyles[style]
    tint(self.frame:GetNormalTexture(), colors.background, colors.alpha)
    self.label:SetFont(style == "primary" and theme.boldFont or theme.mediumFont, size.font, "")
    self:SetUserData("foreground", colors.foreground)
    self:SetDisabled(not self.frame:IsEnabled())
  end

  function widget:SetDisabled(disabled)
    self.frame:SetEnabled(not disabled)
    self.label:SetTextColor(unpack(disabled and theme.disabled or self:GetUserData("foreground")))
  end

  function widget:SetSelected(selected)
    self:SetStyle(selected and "sidebarSelected" or "sidebar")
  end

  function widget:OnAcquire()
    self.label:ClearAllPoints()
    self.label:SetPoint("CENTER")
    self:SetHeight(size.button)
    self.frame:SetEnabled(true)
    self:SetStyle("secondary")
    self:SetText("")
  end

  frame:SetScript("OnClick", function()
    AceGUI:ClearFocus()
    widget:Fire("OnClick")
  end)

  return widget
end, 1)

local function newButton(text, width, onClick)
  local button = AceGUI:Create(buttonType)
  button:SetText(text)
  button:SetWidth(width)
  button:SetDisabled(not onClick)
  button:SetCallback("OnClick", onClick)
  return button
end

local function createButton(parent, text, width, onClick)
  local button = newButton(text, width, onClick)
  parent:AddChild(button)
  return button
end

function Installer:Button(text, onClick, width)
  local function run()
    onClick()
    self:Refresh()
  end
  return newButton(text, width or size.actionButton, onClick and run)
end

function Installer:ProfileButton(text, available, action)
  local function missingPreset()
    self:ProfileError("No preset is configured for this step.")
  end
  return self:Button(text, available and (action or missingPreset) or nil)
end

Components.Button = createButton
