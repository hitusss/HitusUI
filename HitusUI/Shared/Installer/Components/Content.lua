local Installer = HitusUI:GetModule("Installer")
local Components = Installer.Components
local theme = Installer.Theme
local size = theme.size

local function layoutRenderBlock(block, widgets, width)
  local gap = size.padding
  local rows = {}
  local row
  local totalHeight = 0

  for _, widget in ipairs(widgets or {}) do
    block:AddChild(widget)
    local frame = widget.frame
    if widget.width == "fill" then
      widget:SetWidth(width)
    elseif widget.width == "relative" then
      widget:SetWidth(width * widget.relWidth)
    elseif frame:GetWidth() > width then
      widget:SetWidth(width)
    end
    if widget.DoLayout then
      widget:DoLayout()
    end
    local w, h = frame:GetWidth(), frame:GetHeight()
    if not row or row.width + gap + w > width then
      row = { width = 0, height = 0, widgets = {} }
      rows[#rows + 1] = row
      totalHeight = totalHeight + (#rows > 1 and gap or 0)
    end
    row.width = row.width + (#row.widgets > 0 and gap or 0) + w
    totalHeight = totalHeight + math.max(0, h - row.height)
    row.height = math.max(row.height, h)
    row.widgets[#row.widgets + 1] = widget
  end

  local y = 0
  for _, line in ipairs(rows) do
    local x = -line.width / 2
    for _, widget in ipairs(line.widgets) do
      local frame = widget.frame
      frame:ClearAllPoints()
      frame:SetPoint("TOPLEFT", block.content, "TOP", x, -y - (line.height - frame:GetHeight()) / 2)
      x = x + frame:GetWidth() + gap
    end
    y = y + line.height + gap
  end
  return totalHeight
end

function Components.Content(window, sidebar, footer)
  local content = Components.Region(window)
  local padding = size.contentPadding
  content:SetPoint("TOPLEFT", sidebar.frame, "TOPRIGHT", padding, -padding)
  content:SetPoint("BOTTOMRIGHT", footer.frame, "TOPRIGHT", -padding, padding)
  local width = size.width - size.sidebar - 2 * padding
  local height = size.height - size.header - size.footer - 2 * padding
  content:SetWidth(width)
  content:SetHeight(height)
  local function createView()
    local view = Components.Region(content)
    view:SetWidth(width)
    view:SetHeight(height)
    view.frame:SetAllPoints(content.content)
    return view
  end

  local standard = createView()
  local heading = Components.Label(standard, "", width, size.heading, "CENTER", nil, theme.boldFont)
  local description = Components.Label(standard, "", width, size.font, "CENTER", theme.muted_foreground)
  description:SetPoint("TOP", heading.frame, "BOTTOM", 0, -size.padding)
  local block = Components.Region(standard)
  block:SetWidth(width)

  local customViews, activeView = {}, standard
  return function(step)
    block:ReleaseChildren()
    local view = standard
    if step.mountContent then
      view = customViews[step]
      if not view then
        view = createView()
        step:mountContent(view, width)
        customViews[step] = view
      end
    end
    if activeView ~= view then
      activeView.frame:Hide()
      view.frame:Show()
      activeView = view
    end
    if view ~= standard then
      return
    end

    local widgets, message
    if step.render then
      widgets, message = step:render()
    end
    heading:SetText(step.title)
    local text = message or step.description or ""
    local hasDescription = text ~= ""
    description:SetText(text)
    description.frame:SetShown(hasDescription)

    local blockHeight = layoutRenderBlock(block, widgets, width)
    local totalHeight = heading.frame:GetHeight() + blockHeight
    if hasDescription then
      totalHeight = totalHeight + size.padding + description.frame:GetHeight()
    end
    if blockHeight > 0 then
      totalHeight = totalHeight + padding
    end
    heading:ClearAllPoints()
    heading:SetPoint("TOP", standard.content, "TOP", 0, -math.max(0, (height - totalHeight) / 2))
    block:ClearAllPoints()
    block:SetPoint("TOP", hasDescription and description.frame or heading.frame, "BOTTOM", 0, -padding)
    block:SetHeight(math.max(1, blockHeight))
  end
end
