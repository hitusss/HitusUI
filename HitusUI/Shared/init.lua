local addonName, ns = ...

HitusUI = LibStub("AceAddon-3.0"):NewAddon(addonName, "AceConsole-3.0")

function HitusUI:OnInitialize()
  self:RegisterChatCommand("hui", "HandleCommand")
end

function HitusUI:HandleCommand(input)
  input = input:trim():match("^(.-);*$")

  if input == "install" then
    self:GetModule("Installer"):Show()
  else
    self:Print("Usage: /hui install")
  end
end
