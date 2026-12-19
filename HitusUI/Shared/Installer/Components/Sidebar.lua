local Installer = HitusUI:GetModule("Installer")
local Components = Installer.Components
local theme = Installer.Theme
local size = theme.size

function Components.Sidebar(window, header, steps, onSelect)
  local sidebar = Components.Region(window, theme.sidebar)
  sidebar:SetPoint("TOPLEFT", header.frame, "BOTTOMLEFT")
  sidebar:SetPoint("BOTTOMLEFT", window.content)
  sidebar:SetWidth(size.sidebar)

  local border = sidebar.frame:CreateTexture(nil, "BORDER")
  border:SetPoint("TOPRIGHT")
  border:SetPoint("BOTTOMRIGHT")
  border:SetWidth(size.border)
  Components.Tint(border, theme.border)

  local rowWidth = size.sidebar - 2 * size.padding
  local label =
    Components.Label(sidebar, "SETUP STEPS", rowWidth, size.smallFont, "LEFT", theme.muted_foreground, theme.boldFont)
  label:SetPoint("TOPLEFT", size.contentPadding, -size.contentPadding)

  local rows = {}
  for index, step in ipairs(steps) do
    local button = Components.Button(sidebar, step.label, rowWidth, function()
      onSelect(index)
    end)
    button:SetHeight(size.sidebarRow)
    if index == 1 then
      button:SetPoint("TOPLEFT", label.frame, "BOTTOMLEFT", size.padding - size.contentPadding, -size.padding)
    else
      button:SetPoint("TOPLEFT", rows[index - 1].button.frame, "BOTTOMLEFT", 0, -4)
    end

    local marker = button.frame:CreateTexture(nil, "OVERLAY")
    marker:SetPoint("TOPLEFT")
    marker:SetPoint("BOTTOMLEFT")
    marker:SetWidth(3)
    Components.Tint(marker, theme.primary)

    local number = button.frame:CreateFontString(nil, "OVERLAY")
    number:SetFont(theme.boldFont, size.smallFont, "")
    number:SetText(("%02d"):format(index))
    number:SetPoint("LEFT", size.padding, 0)
    button.label:ClearAllPoints()
    button.label:SetPoint("LEFT", 42, 0)
    rows[index] = { button = button, number = number, marker = marker }
  end

  local function select(active)
    for index, row in ipairs(rows) do
      local selected = index == active
      row.button:SetDisabled(not steps[index]:isEnabled())
      row.button:SetSelected(selected)
      row.marker:SetShown(selected)
      row.number:SetTextColor(unpack(selected and theme.primary or theme.disabled))
    end
  end
  return sidebar, select
end
