local Installer = HitusUI:GetModule("Installer")
local Components = Installer.Components
local theme = Installer.Theme

function Components.Logo(parent, width)
  local logo = parent.content:CreateTexture(nil, "ARTWORK")
  logo:SetTexture(theme.logoPath)
  logo:SetSize(width, width)
  return logo
end
