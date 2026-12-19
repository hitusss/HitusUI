local Installer = HitusUI:GetModule("Installer")

function Installer:CreateCVarProfile(values)
  if not next(values) then
    return nil
  end

  local function load()
    local api = C_CVar
    if not api or not api.SetCVar then
      return self:ProfileError("CVar changes are unavailable.")
    end
    local failed = {}
    for name, value in pairs(values) do
      local ok, result = pcall(api.SetCVar, name, value)
      if not ok or not result then
        failed[#failed + 1] = name
      end
    end
    if #failed > 0 then
      table.sort(failed)
      return self:ProfileError("Could not set CVars: " .. table.concat(failed, ", "))
    end
    return true
  end

  return {
    check = function()
      if not C_CVar or not C_CVar.GetCVar then
        return false
      end
      for name, value in pairs(values) do
        if C_CVar.GetCVar(name) ~= tostring(value) then
          return false
        end
      end
      return true
    end,
    import = load, -- CVars have no separate named storage; applying is the import.
    load = load,
  }
end
