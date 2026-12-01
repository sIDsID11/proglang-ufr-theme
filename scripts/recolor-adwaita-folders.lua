-- Replace Adwaita's folder blues while retaining its SVG artwork.
local palette = require("proglang_colors").palette
local source, target = arg[1], arg[2]

local colors = {
    ["#438de6"] = palette.blau,
    ["#62a0ea"] = palette.blau80,
    ["#a4caee"] = palette.blau60,
    ["#afd4ff"] = palette.blau20,
    ["#c0d5ea"] = palette.blau40,
}

local icons = {
    "places/folder",
    "places/folder-documents",
    "places/folder-download",
    "places/folder-drag-accept",
    "places/folder-music",
    "places/folder-pictures",
    "places/folder-publicshare",
    "places/folder-remote",
    "places/folder-templates",
    "places/folder-videos",
    "places/user-desktop",
    "places/user-home",
    "mimetypes/inode-directory",
}

for _, icon in ipairs(icons) do
    local path = icon .. ".svg"
    local input = assert(io.open(source .. "/scalable/" .. path, "r"))
    local svg = assert(input:read("*a"))
    assert(input:close())

    local recolored, count = svg:gsub('([%w%-]+)="(#[%x]+)"', function(attribute, color)
        if attribute == "fill" or attribute == "stroke" or attribute == "stop-color" then
            local replacement = colors[color:lower()]
            if replacement then
                return attribute .. '="' .. replacement .. '"'
            end
        end
    end)
    assert(count > 0 and recolored ~= svg, "Adwaita folder colors changed upstream: " .. path)

    local output_path = target .. "/scalable/" .. path
    vim.fn.mkdir(vim.fs.dirname(output_path), "p")
    local output = assert(io.open(output_path, "w"))
    assert(output:write(recolored))
    assert(output:close())
end
