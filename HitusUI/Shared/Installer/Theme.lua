local addonName = ...

local palette = {
  background = "#121218",
  backgroundTop = "#1c1822",
  foreground = "#f7f6fb",
  primary = "#ff50c8",
  primary_foreground = "#220e1d",
  secondary = "#33333f",
  muted = "#22222b",
  muted_foreground = "#b3b1c1",
  disabled = "#888698",
  border = "#34333f",
  header = "#1c1c24",
  sidebar = "#18181f",
  sidebarSelected = "#402039",
}

local colors = {}
for name, hex in pairs(palette) do
  colors[name] = {
    tonumber(hex:sub(2, 3), 16) / 255,
    tonumber(hex:sub(4, 5), 16) / 255,
    tonumber(hex:sub(6, 7), 16) / 255,
  }
end

local function colorize(text, color)
  local r, g, b = unpack(color)
  return ("|cFF%02x%02x%02x%s|r"):format(
    math.floor(r * 255 + 0.5),
    math.floor(g * 255 + 0.5),
    math.floor(b * 255 + 0.5),
    text
  )
end

local mediaPath = "Interface\\AddOns\\" .. addonName .. "\\Media\\"
colors.mediumFont = mediaPath .. "Fonts\\NotoSans-Medium.ttf"
colors.boldFont = mediaPath .. "Fonts\\NotoSans-Bold.ttf"
colors.logoPath = mediaPath .. "Logo.tga"
colors.brand = colorize("Hitus", colors.primary) .. colorize("UI", colors.foreground)

colors.size = {
  width = 768,
  height = 448,
  header = 52,
  sidebar = 196,
  sidebarRow = 40,
  padding = 12,
  contentPadding = 24,
  footer = 68,
  button = 36,
  footerButton = 116,
  actionButton = 148,
  smallFont = 12,
  font = 15,
  heading = 30,
  headerLogo = 32,
  welcomeLogo = 112,
  border = 1,
  headerTitleWidth = 250,
}
colors.buttonStyles = {
  primary = { background = colors.primary, foreground = colors.primary_foreground },
  secondary = { background = colors.secondary, foreground = colors.foreground },
  sidebar = { background = colors.sidebar, foreground = colors.muted_foreground, alpha = 0 },
  sidebarSelected = { background = colors.sidebarSelected, foreground = colors.foreground },
  close = { background = colors.header, foreground = colors.muted_foreground, alpha = 0 },
}
colors.buttonHighlightAlpha = 0.08
HitusUI:GetModule("Installer").Theme = colors
