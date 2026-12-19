local Installer = HitusUI:GetModule("Installer")
local Components = Installer.Components
local theme = Installer.Theme
local AceGUI = LibStub("AceGUI-3.0")

function Components.Label(parent, text, width, size, justify, color, font)
  local label = AceGUI:Create("Label")
  label:SetFont(font or theme.mediumFont, size, "")
  label.label:SetShadowOffset(0, 0)
  label:SetWidth(width)
  label:SetJustifyH(justify)
  label:SetColor(unpack(color or theme.foreground))
  label:SetText(text)
  parent:AddChild(label)
  return label
end
