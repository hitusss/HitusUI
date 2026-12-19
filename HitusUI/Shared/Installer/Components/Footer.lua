local Installer = HitusUI:GetModule("Installer")
local Components = Installer.Components
local theme = Installer.Theme
local size = theme.size

function Components.Footer(window, sidebar, stepCount, onMove)
  local footer = Components.Region(window, theme.sidebar)
  footer:SetPoint("BOTTOMLEFT", sidebar.frame, "BOTTOMRIGHT")
  footer:SetPoint("BOTTOMRIGHT", window.content, "BOTTOMRIGHT")
  footer:SetHeight(size.footer)

  local track = footer.frame:CreateTexture(nil, "BORDER")
  track:SetPoint("TOPLEFT")
  track:SetPoint("TOPRIGHT")
  track:SetHeight(2)
  Components.Tint(track, theme.border)
  local progress = footer.frame:CreateTexture(nil, "ARTWORK")
  progress:SetPoint("TOPLEFT", track)
  progress:SetPoint("BOTTOMLEFT", track)
  Components.Tint(progress, theme.primary)

  local counter = Components.Label(footer, "", size.footerButton, size.font, "LEFT", theme.muted_foreground)
  counter:SetPoint("LEFT", size.contentPadding, 0)

  local previous = Components.Button(footer, "Back", size.footerButton, function()
    onMove(-1)
  end)
  local nextStep = Components.Button(footer, "Continue", size.footerButton, function()
    onMove(1)
  end)
  nextStep:SetStyle("primary")
  nextStep:SetPoint("RIGHT", -size.contentPadding, 0)
  previous:SetPoint("RIGHT", nextStep.frame, "LEFT", -size.padding, 0)

  local function update(index, canGoBack, canContinue)
    counter:SetText(("Step %d of %d"):format(index, stepCount))
    progress:SetWidth((size.width - size.sidebar) * index / stepCount)
    previous:SetDisabled(not canGoBack)
    nextStep:SetDisabled(not canContinue)
  end
  return footer, update
end
