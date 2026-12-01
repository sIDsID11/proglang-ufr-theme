local colors = require("proglang_colors")
local palette = {}
for _, color in pairs(colors.palette) do
    palette[color:lower()] = true
end
for _, theme in pairs(colors.themes) do
    for _, value in pairs(theme) do
        if value:match("^#") then
            palette[value:lower()] = true
        end
    end
end

local function read(path)
    local css = table.concat(vim.fn.readfile("gnome/" .. path), "\n")
    for color in css:gmatch("#%x%x%x%x%x%x%f[^%w_-]") do
        assert(palette[color:lower()], path .. ": unknown palette color " .. color)
    end
    return css
end

local function luminance(hex)
    local function channel(i)
        local value = tonumber(hex:sub(i, i + 1), 16) / 255
        return value <= 0.04045 and value / 12.92 or ((value + 0.055) / 1.055) ^ 2.4
    end
    return 0.2126 * channel(2) + 0.7152 * channel(4) + 0.0722 * channel(6)
end

local function contrast(fg, bg)
    local a, b = luminance(fg), luminance(bg)
    return (math.max(a, b) + 0.05) / (math.min(a, b) + 0.05)
end

for _, name in ipairs(colors.names()) do
    local t = colors.get(name)
    local gtk3 = read("gtk3/proglang-ufr-" .. name .. "/gtk-3.0/gtk.css")
    local gtk4 = read("gtk4/" .. name .. ".css")
    local shell = read("shell/" .. name .. ".css")
    local base = t.background == "dark" and "gtk-dark.css" or "gtk.css"
    assert(gtk3:find("/Adwaita/" .. base, 1, true))
    assert(gtk3:find("@define-color theme_bg_color " .. t.bg, 1, true))
    assert(gtk4:find("prefers-color-scheme: " .. t.background, 1, true))
    assert(gtk4:find("--window-bg-color: " .. t.bg, 1, true))
    assert(shell:find("#overviewGroup {\n  background-color: " .. t.bg, 1, true))
    assert(contrast(t.visual_fg, t.visual_bg) >= 4.5, name .. " selection")

    for _, role in ipairs({
        "window", "view", "headerbar", "sidebar", "secondary-sidebar", "card",
        "popover", "dialog", "accent", "error", "warning", "success",
    }) do
        local fg = gtk4:match("%-%-" .. vim.pesc(role) .. "%-fg%-color: (#%x+);")
        local bg = gtk4:match("%-%-" .. vim.pesc(role) .. "%-bg%-color: (#%x+);")
        assert(contrast(fg, bg) >= 4.5, name .. " " .. role)
    end
end
