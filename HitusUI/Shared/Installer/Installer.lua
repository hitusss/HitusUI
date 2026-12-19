local Installer = HitusUI:NewModule("Installer")
local Components = {}
Installer.Components = Components
Installer.StepDefinitions = {}

---@class InstallerProfile
---@field check fun(): boolean Whether the profile exists.
---@field import fun(): boolean Whether importing succeeded.
---@field load fun(): boolean Whether loading succeeded.

---@class Step
---@field label string
---@field title string
---@field description? string
---@field isEnabled fun(self: Step): boolean
---@field render? fun(self: Step): table[]|nil, string? Optional second return overrides the description.
---@field mountContent? fun(self: Step, view: table, width: number) Builds a custom view once in place of the standard layout.
---@field profile? InstallerProfile

local function createInstaller(clientSteps)
  local steps = { Installer.StepDefinitions.Welcome }
  for _, step in ipairs(clientSteps) do
    steps[#steps + 1] = step
  end
  steps[#steps + 1] = Installer.StepDefinitions.Complete

  local window = Components.Window()

  local header = Components.Header(window)
  local current = 1
  local updateSidebar, updateFooter, updateContent
  local function findStep(index, direction)
    for i = index + direction, direction > 0 and #steps or 1, direction do
      if steps[i]:isEnabled() then
        return i
      end
    end
  end

  local function showStep(index)
    local step = steps[index]
    if not step or not step:isEnabled() then
      return
    end
    current = index
    updateSidebar(index)
    updateFooter(index, findStep(index, -1) ~= nil, findStep(index, 1) ~= nil)
    updateContent(step)
  end

  local sidebar, footer
  sidebar, updateSidebar = Components.Sidebar(window, header, steps, showStep)
  footer, updateFooter = Components.Footer(window, sidebar, #steps, function(direction)
    showStep(findStep(current, direction))
  end)
  updateContent = Components.Content(window, sidebar, footer)

  window:SetCallback("OnShow", function()
    showStep(1)
  end)
  window:SetCallback("OnRefresh", function()
    showStep(steps[current]:isEnabled() and current or findStep(current, 1))
  end)
  return window
end

function Installer:ProfileError(message)
  HitusUI:Print(message)
  return false
end

function Installer:Refresh()
  if self.window then
    self.window:Fire("OnRefresh")
  end
end

function Installer:Show()
  self.window = self.window or createInstaller(assert(self.Steps, "Missing client installer steps"))
  self.window:Show()
end
