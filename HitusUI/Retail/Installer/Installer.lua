local Installer = HitusUI:GetModule("Installer")

local definitions = Installer.StepDefinitions
Installer.Steps = {
  definitions.CVars,
  definitions.EditMode,
  definitions.EllesmereUI,
}
