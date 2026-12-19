local Installer = HitusUI:GetModule("Installer")
local Components = Installer.Components
local theme = Installer.Theme
local size = theme.size

Installer.StepDefinitions.Welcome = {
  label = "Welcome",
  title = "Welcome to " .. theme.brand,
  description = "Choose which settings and layouts to apply.\nYou can skip any step or revisit it from the sidebar.",
  isEnabled = function()
    return true
  end,
  mountContent = function(self, view, width)
    local logo = Components.Logo(view, size.welcomeLogo)
    local heading = Components.Label(view, self.title, width, size.heading, "CENTER", nil, theme.boldFont)
    local description = Components.Label(view, self.description, width, size.font, "CENTER", theme.muted_foreground)
    local height = size.welcomeLogo + heading.frame:GetHeight() + size.padding + description.frame:GetHeight()
    logo:SetPoint("TOP", view.content, "CENTER", 0, height / 2)
    heading:SetPoint("TOP", logo, "BOTTOM")
    description:SetPoint("TOP", heading.frame, "BOTTOM", 0, -size.padding)
  end,
}
