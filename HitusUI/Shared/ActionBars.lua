local clearBarsDialog = "HITUSUI_CONFIRM_CLEAR_BARS"
local actionBarSlotRanges = {
  { 1, 120 }, -- Standard and stance pages; special-purpose pages are not included.
  { 145, 180 }, -- Action bars 6–8.
}

local function CanClearActionBars()
  if InCombatLockdown() then
    HitusUI:Print("Action bars cannot be cleared in combat.")
    return false
  end

  if GetCursorInfo() then
    HitusUI:Print("Put down what you're holding before clearing action bars.")
    return false
  end

  return true
end

local function ClearActionBars()
  if not CanClearActionBars() then
    return
  end

  local remaining = 0
  for _, range in ipairs(actionBarSlotRanges) do
    for slot = range[1], range[2] do
      if C_ActionBar.HasAction(slot) then
        PickupAction(slot)
        ClearCursor()
        if C_ActionBar.HasAction(slot) then
          remaining = remaining + 1
        end
      end
    end
  end

  if remaining > 0 then
    HitusUI:Print(("Could not clear %d action bar slot(s)."):format(remaining))
  else
    HitusUI:Print("Action bars cleared.")
  end
end

StaticPopupDialogs[clearBarsDialog] = {
  text = "Clear all spells, macros, and item shortcuts from your action bar pages?\n\nThis cannot be undone.",
  button1 = "Clear Bars",
  button2 = CANCEL,
  OnAccept = ClearActionBars,
  timeout = 0,
  whileDead = true,
  hideOnEscape = true,
}

function HitusUI:ConfirmClearActionBars()
  if CanClearActionBars() then
    StaticPopup_Show(clearBarsDialog)
  end
end
