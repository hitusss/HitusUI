local Installer = HitusUI:GetModule("Installer")

function Installer:CreateEllesmereUIProfile(name, export)
  if name == "" or name == "Default" or export == "" then
    return nil
  end

  local function check()
    local api = _G.EllesmereUI
    local keys = api and api.GetProfileKeys and api.GetProfileKeys()
    return keys ~= nil and keys[name] == true
  end

  return {
    check = check,
    import = function()
      local api = _G.EllesmereUI
      if not (api and api.ImportProfileSilent and api.GetProfileKeys and api.GetCurrentProfileKey) then
        return self:ProfileError("A compatible EllesmereUI installation is required.")
      end
      if InCombatLockdown() then
        return self:ProfileError("Leave combat before importing an EllesmereUI profile.")
      end
      if check() then
        return self:ProfileError("An EllesmereUI profile named " .. name .. " already exists.")
      end
      local ok, err, status = api.ImportProfileSilent({
        importString = export,
        profileName = name,
        cleanSlate = false,
        applyUIScale = false,
        autoAssignSpecs = false,
      })
      if not ok then
        return self:ProfileError("EllesmereUI import failed: " .. tostring(err or "unknown error"))
      end
      if status == "spec_locked" then
        HitusUI:Print(
          "EllesmereUI profile imported but not applied: another profile is assigned to this specialization."
        )
      elseif api.GetCurrentProfileKey() ~= name then
        return self:ProfileError("EllesmereUI imported the profile, but activation could not be confirmed.")
      end
      return true
    end,
    load = function()
      local api = _G.EllesmereUI
      if not (api and api.SetProfile and api.GetCurrentProfileKey and api.GetSpecProfile and check()) then
        return self:ProfileError("The EllesmereUI profile is not available to load.")
      end
      if InCombatLockdown() then
        return self:ProfileError("Leave combat before loading an EllesmereUI profile.")
      end
      local spec = GetSpecialization()
      local specID = spec and GetSpecializationInfo(spec)
      local assigned = specID and api.GetSpecProfile(specID)
      if assigned and assigned ~= name then
        return self:ProfileError("Another EllesmereUI profile is assigned to this specialization.")
      end
      api.SetProfile(name)
      if api.GetCurrentProfileKey() ~= name then
        return self:ProfileError("Could not confirm the active EllesmereUI profile.")
      end
      if api.RefreshAllAddons then
        api.RefreshAllAddons(true)
      end
      return true
    end,
  }
end
