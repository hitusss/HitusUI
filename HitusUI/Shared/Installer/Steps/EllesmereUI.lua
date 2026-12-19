local Installer = HitusUI:GetModule("Installer")

---@type Step
Installer.StepDefinitions.EllesmereUI = {
  label = "EllesmereUI",
  title = "EllesmereUI",
  description = "Import and activate the HitusUI profile for EllesmereUI.",
  isEnabled = function()
    return true
  end,
  render = function(self)
    local profile = self.profile
    local api = _G.EllesmereUI
    local exists = profile and profile.check()
    local available = api and api.GetProfileKeys and api.GetCurrentProfileKey
    if exists then
      available = available and api.SetProfile and api.GetSpecProfile
    else
      available = available and api.ImportProfileSilent
    end
    local label = exists and "Load profile" or "Import & Apply"
    local action = profile and (exists and profile.load or profile.import)
    local button = Installer:ProfileButton(label, available, action)
    if not available then
      return { button }, "Install or enable a compatible version of EllesmereUI."
    elseif exists then
      return { button }, "Load the HitusUI profile to make it active in EllesmereUI."
    end
    return { button }
  end,
}
