function HitusUI:HandleCommand(input)
  input = input:trim():match("^(.-);*$")

  if input == "install" then
    self:GetModule("Installer"):Show()
  elseif input == "clearbars" then
    self:ConfirmClearActionBars()
  elseif input == "leavechats" then
    self:LeaveChatChannels()
  else
    self:Print("Usage: /hui install, /hui clearbars, or /hui leavechats")
  end
end
