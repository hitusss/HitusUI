local Installer = HitusUI:GetModule("Installer")

---@type Step
Installer.StepDefinitions.EditMode = {
  label = "Edit Mode",
  title = "Edit Mode",
  description = "Import the HitusUI layout, then load it to switch layouts.",
  isEnabled = function()
    return true
  end,
  render = function(self)
    local profile = self.profile
    local api = C_EditMode
    local exists = profile and profile.check()
    local available = api and api.GetLayouts
    if exists then
      available = available and api.SetActiveLayout
    else
      available = available
        and api.SaveLayouts
        and api.ConvertStringToLayoutInfo
        and api.OnLayoutAdded
        and api.IsValidLayoutName
    end
    local label = exists and "Load layout" or "Import layout"
    local action = profile and (exists and profile.load or profile.import)
    local button = Installer:ProfileButton(label, available, action)
    if not available then
      return { button }, "Edit Mode is unavailable on this client."
    elseif exists then
      return { button }, "Load the HitusUI layout to make it your active layout."
    end
    return { button }
  end,
}
