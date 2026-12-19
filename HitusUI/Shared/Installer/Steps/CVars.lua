local Installer = HitusUI:GetModule("Installer")
local resetDialog = "HITUSUI_CONFIRM_RESET_CVARS"

StaticPopupDialogs[resetDialog] = {
  text = "Reset all CVars to their defaults?\n\nThis also resets settings outside the HitusUI preset. This cannot be undone.",
  button1 = "Reset CVars",
  button2 = CANCEL,
  OnAccept = function()
    ConsoleExec("cvar_default")
    Installer:Refresh()
  end,
  timeout = 0,
  whileDead = true,
  hideOnEscape = true,
}

---@type Step
Installer.StepDefinitions.CVars = {
  label = "CVars",
  title = "Game settings",
  description = "Load the HitusUI preset or reset all CVars to their defaults.\nResetting also affects settings outside this preset.",
  isEnabled = function()
    return true
  end,
  render = function(self)
    local profile = self.profile
    local reset = Installer:Button("Reset defaults", ConsoleExec and function()
      StaticPopup_Show(resetDialog)
    end)
    local load = Installer:ProfileButton("Load preset", C_CVar and C_CVar.SetCVar, profile and profile.load)
    return { reset, load }
  end,
}
