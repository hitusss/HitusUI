local Installer = HitusUI:GetModule("Installer")

local function findLayout(layouts, name, layoutType)
  for index, layout in ipairs(layouts or {}) do
    if layout.layoutName == name and (not layoutType or layout.layoutType == layoutType) then
      return index
    end
  end
end

function Installer:CreateEditModeProfile(name, export)
  if name == "" or export == "" then
    return nil
  end

  local function read()
    local api, manager = C_EditMode, EditModeManagerFrame
    local types = Enum and Enum.EditModeLayoutType
    if not (api and api.GetLayouts and types and manager and manager.accountSettings) then
      return
    end
    local ok, info = pcall(api.GetLayouts)
    if ok and info and type(info.layouts) == "table" then
      return info, types, manager
    end
  end

  local function writable()
    local info, types, manager = read()
    if not info then
      self:ProfileError("Edit Mode layouts are not ready.")
    elseif InCombatLockdown() or manager:IsEditModeActive() or manager:IsShown() then
      self:ProfileError("Leave combat and close Edit Mode before changing layouts.")
    else
      return info, types, manager
    end
  end

  local function combinedLayouts(info)
    local presets = EditModePresetLayoutManager
    if not presets or not presets.GetCopyOfPresetLayouts then
      return
    end
    local layouts = presets:GetCopyOfPresetLayouts()
    if type(layouts) ~= "table" or #layouts == 0 then
      return
    end
    for _, layout in ipairs(info.layouts) do
      layouts[#layouts + 1] = layout
    end
    return layouts
  end

  local function check()
    local info, types = read()
    return info ~= nil and findLayout(info.layouts, name, types.Account) ~= nil
  end

  return {
    check = check,
    import = function()
      local info, types, manager = writable()
      if not info then
        return false
      end
      local api = C_EditMode
      local layouts = combinedLayouts(info)
      local max = Constants and Constants.EditModeConsts and Constants.EditModeConsts.EditModeMaxLayoutsPerType
      if
        not (
          layouts
          and max
          and api.IsValidLayoutName
          and api.ConvertStringToLayoutInfo
          and api.SaveLayouts
          and api.OnLayoutAdded
        )
      then
        return self:ProfileError("Edit Mode import is unavailable.")
      end
      if findLayout(layouts, name) then
        return self:ProfileError("An Edit Mode layout named " .. name .. " already exists.")
      end
      local count, slot = 0, #layouts + 1
      for index, layout in ipairs(layouts) do
        if layout.layoutType == types.Account then
          count = count + 1
        elseif layout.layoutType == types.Character then
          slot = math.min(slot, index)
        end
      end
      if count >= max then
        return self:ProfileError("There is no free Account layout slot.")
      end
      if not api.IsValidLayoutName(name) or not layouts[info.activeLayout] then
        return self:ProfileError("Edit Mode layout name or selection is invalid.")
      end
      local decoded, layout = pcall(api.ConvertStringToLayoutInfo, export)
      if not decoded or not layout then
        return self:ProfileError("The Edit Mode export could not be decoded on this client.")
      end
      layout.layoutName, layout.layoutType = name, types.Account
      local styles = Enum.InputDeviceInterfaceType
      if styles and styles.Gamepad ~= nil and layout.interfaceStyle == styles.Gamepad then
        if manager.ReconcileWithGamepad then
          manager:ReconcileWithGamepad(layout)
        end
      elseif manager.ReconcileWithModern then
        manager:ReconcileWithModern(layout)
      end

      -- The save blob and add notification use preset-prefixed indices.
      local previousActive = layouts[info.activeLayout]
      local previousIndex = info.activeLayout
      table.insert(layouts, slot, layout)
      info.layouts = layouts
      if slot <= previousIndex then
        info.activeLayout = previousIndex + 1
      end
      if not pcall(api.SaveLayouts, info) then
        return self:ProfileError("Could not save the Edit Mode layout.")
      end
      if not pcall(api.OnLayoutAdded, slot, false, true) then
        return self:ProfileError("The layout was saved, but Edit Mode could not finish the import.")
      end
      local current = read()
      if not current or not findLayout(current.layouts, name, types.Account) then
        return self:ProfileError("Could not confirm the Edit Mode import.")
      end
      local savedLayouts = combinedLayouts(current)
      local active = savedLayouts and savedLayouts[current.activeLayout]
      if
        not active
        or active.layoutName ~= previousActive.layoutName
        or active.layoutType ~= previousActive.layoutType
      then
        return self:ProfileError("The layout was imported, but the previous selection could not be confirmed.")
      end
      return true
    end,
    load = function()
      local info, types = writable()
      if not info then
        return false
      end
      local layouts = combinedLayouts(info)
      local index = findLayout(layouts, name, types.Account)
      if not index or not C_EditMode.SetActiveLayout then
        return self:ProfileError("The Edit Mode layout is not available to load.")
      end
      if not pcall(C_EditMode.SetActiveLayout, index) then
        return self:ProfileError("Could not select the Edit Mode layout.")
      end
      local current = read()
      if not current or current.activeLayout ~= index then
        return self:ProfileError("Could not confirm the selected Edit Mode layout.")
      end
      return true
    end,
  }
end
