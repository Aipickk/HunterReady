local addonName, ns = ...

----------------------------------------------------------------------
-- Look of the window: "Elven ranger".
--
-- Colours, the window art (Media\Art: background; Media\Frame: border
-- and ornaments) and two bundled fonts (SIL Open Font License, see
-- Media\Fonts). If a font can't be loaded, the game's font is kept.
----------------------------------------------------------------------

local MEDIA = "Interface\\AddOns\\" .. addonName .. "\\Media\\"

ns.THEME = {
    name = "Elven ranger",
    art = MEDIA .. "Art",
    frame = MEDIA .. "Frame",
    titleFont = MEDIA .. "Fonts\\CinzelDecorative-Bold.ttf",
    bodyFont = MEDIA .. "Fonts\\Spectral-Medium.ttf",
    titleScale = 0.95,
    bodyScale = 1.02,
    status = {
        bad = { 1.0, 0.604, 0.541, 1.0 },
        warn = { 1.0, 0.824, 0.478, 1.0 },
        ok = { 0.624, 0.941, 0.71, 1.0 },
        unknown = { 0.541, 0.635, 0.58, 1.0 },
        off = { 0.353, 0.431, 0.384, 1.0 },
    },
    colors = {
        bg = { 0.055, 0.141, 0.098, 0.97 },
        border = { 0.878, 0.753, 0.439, 0.45 },
        header = { 0.071, 0.188, 0.122, 0 },
        card = { 0.878, 0.753, 0.439, 0.05 },
        cardBorder = { 0.878, 0.753, 0.439, 0.3 },
        green = { 0.941, 0.831, 0.541, 1.0 },
        text = { 0.949, 0.965, 0.933, 1.0 },
        muted = { 0.659, 0.761, 0.69, 1.0 },
        tabOn = { 0.878, 0.753, 0.439, 0.18 },
        tabOff = { 0.0, 0.0, 0.0, 0.15 },
    },
}

-- Game font objects that become the title font; every other one
-- becomes the body font. Sizes follow the game's font objects.
local TITLE = {
    GameFontNormalHuge = true, GameFontNormalLarge = true, GameFontHighlightLarge = true,
    GameFontNormal = true, GameFontNormalSmall = true,
}

function ns.ThemeFont(fs, template)
    if not (fs and fs.GetFont and fs.SetFont) then
        return
    end
    local _, size, flags = fs:GetFont()
    if not size then
        return
    end
    local theme = ns.THEME
    local isTitle = TITLE[template]
    local path = isTitle and theme.titleFont or theme.bodyFont
    local scale = isTitle and theme.titleScale or theme.bodyScale
    local ok, done = pcall(fs.SetFont, fs, path, math.floor(size * scale + 0.5), flags or "")
    if not ok or done == false then
        if template then
            fs:SetFontObject(template)
        end
    end
end

local decorated = setmetatable({}, { __mode = "k" })

-- Puts the window art behind the content and the border over it.
function ns.ThemeDecorate(frame)
    if not frame or decorated[frame] then
        return
    end
    decorated[frame] = true
    if frame.SetBackdropColor then
        frame:SetBackdropColor(0, 0, 0, 0)
        frame:SetBackdropBorderColor(0, 0, 0, 0)
    end
    local art = frame:CreateTexture(nil, "BACKGROUND", nil, -7)
    art:SetAllPoints()
    art:SetTexture(ns.THEME.art)
    local holder = CreateFrame("Frame", nil, frame)
    holder:SetAllPoints()
    holder:SetFrameLevel((frame:GetFrameLevel() or 1) + 40)
    if holder.EnableMouse then
        holder:EnableMouse(false)
    end
    local border = holder:CreateTexture(nil, "OVERLAY")
    border:SetAllPoints()
    border:SetTexture(ns.THEME.frame)
end
