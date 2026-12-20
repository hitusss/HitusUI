local addonName, ns = ...

HitusUI = LibStub("AceAddon-3.0"):NewAddon(addonName, "AceConsole-3.0")

function HitusUI:OnInitialize()
  self:RegisterChatCommand("hui", "HandleCommand")
end
