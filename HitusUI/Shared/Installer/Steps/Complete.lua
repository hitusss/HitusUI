local Installer = HitusUI:GetModule("Installer")

Installer.StepDefinitions.Complete = {
  label = "Complete",
  title = "Ready to finish",
  description = "Reload your interface to finish setup.",
  isEnabled = function()
    return true
  end,
  render = function()
    local reload = Installer:Button("Reload UI", ReloadUI)
    reload:SetStyle("primary")
    return { reload }
  end,
}
