function HitusUI:HandleCommand(input)
  input = input:trim():match("^(.-);*$")

  if input == "install" then
    self:GetModule("Installer"):Show()
  elseif input == "clearbars" then
    self:ConfirmClearActionBars()
  else
    self:Print("Usage: /hui install or /hui clearbars")
  end
end
