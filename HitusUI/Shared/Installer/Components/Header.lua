local Installer = HitusUI:GetModule("Installer")
local Components = Installer.Components
local theme = Installer.Theme
local size = theme.size

function Components.Header(window)
  local header = Components.Region(window, theme.header)
  header:SetPoint("TOPLEFT")
  header:SetPoint("TOPRIGHT")
  header:SetHeight(size.header)

  local border = header.frame:CreateTexture(nil, "BORDER")
  border:SetPoint("BOTTOMLEFT")
  border:SetPoint("BOTTOMRIGHT")
  border:SetHeight(size.border)
  Components.Tint(border, theme.border)

  header.frame:EnableMouse(true)
  header.frame:RegisterForDrag("LeftButton")

  local dragging = false
  local function stopDragging()
    if dragging then
      window.frame:StopMovingOrSizing()
      dragging = false
    end
  end
  header.frame:SetScript("OnDragStart", function()
    window.frame:StartMoving()
    dragging = true
  end)
  header.frame:SetScript("OnDragStop", stopDragging)
  window:SetCallback("OnClose", stopDragging)

  local logo = Components.Logo(header, size.headerLogo)
  logo:SetPoint("LEFT", size.contentPadding - 4, 0)
  local title =
    Components.Label(header, theme.brand .. " Installer", size.headerTitleWidth, size.font, "LEFT", nil, theme.boldFont)
  title:SetPoint("LEFT", logo, "RIGHT", 8, 0)
  local close = Components.Button(header, "×", size.button, function()
    window:Hide()
  end)
  close:SetStyle("close")
  close.label:SetFont(theme.mediumFont, 22, "")
  close:SetPoint("RIGHT", -size.padding, 0)
  return header
end
