local addonName, ns = ...

----------------------------------------------------------------------
-- Look of the window: "Elven ranger", kept from Hunter Ready and now the
-- look of Battle Ready for every class.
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

-- A font file the game has not loaded yet can leave a FontString blank, and
-- the game does not draw it again while its text stays the same (seen in the
-- other Aipickk addons on 1 and 2 December 2026). So both fonts are loaded as
-- soon as the addon loads, every themed FontString is drawn again after
-- login and when a window opens, and each text is placed again (font, text
-- and anchors) whenever it changes.
local themed = setmetatable({}, { __mode = "k" })

local preload = CreateFrame("Frame", nil, UIParent)
preload:SetSize(1, 1)
preload:SetPoint("TOPLEFT", UIParent, "BOTTOMRIGHT", 100, -100)
preload:SetAlpha(0)
for _, path in ipairs({ ns.THEME.titleFont, ns.THEME.bodyFont }) do
    for _, size in ipairs({ 12 }) do
        local fs = preload:CreateFontString(nil, "OVERLAY")
        pcall(fs.SetFont, fs, path, size, "")
        fs:SetText("Aa\195\169\195\160 0123")
    end
end

local function Redraw(fs)
    local font = themed[fs]
    if not font then
        return
    end
    pcall(fs.SetFont, fs, font[1], font[2] + 1, font[3])
    pcall(fs.SetFont, fs, font[1], font[2], font[3])
    local raw = fs.__rawSetText or fs.SetText
    local text = fs:GetText()
    if text and text ~= "" then
        raw(fs, " ")
        raw(fs, text)
    end
    if fs.GetNumPoints and fs.GetPoint and fs.ClearAllPoints then
        local points = {}
        for i = 1, fs:GetNumPoints() or 0 do
            points[#points + 1] = { fs:GetPoint(i) }
        end
        if #points > 0 then
            fs:ClearAllPoints()
            for _, pt in ipairs(points) do
                fs:SetPoint(unpack(pt))
            end
        end
    end
end

-- Redraws one FontString.
function ns.RedrawText(fs)
    Redraw(fs)
end

function ns.RedrawFonts()
    for fs in pairs(themed) do
        Redraw(fs)
    end
end

local redrawFrame = CreateFrame("Frame")
redrawFrame:RegisterEvent("PLAYER_LOGIN")
redrawFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
redrawFrame:SetScript("OnEvent", function()
    if C_Timer and C_Timer.After then
        for _, delay in ipairs({ 0.5, 2, 5 }) do
            C_Timer.After(delay, ns.RedrawFonts)
        end
    end
end)

-- Every themed text is placed again when it changes.
local function WatchText(fs)
    if fs.__rawSetText then
        return
    end
    local raw = fs.SetText
    fs.__rawSetText = raw
    fs.SetText = function(self, text)
        local changed = self.__lastText ~= text
        self.__lastText = text
        raw(self, text)
        if changed then
            Redraw(self)
        end
    end
end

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
    local newSize = math.floor(size * scale + 0.5)
    local ok, done = pcall(fs.SetFont, fs, path, newSize, flags or "")
    if not ok or done == false then
        if template then
            fs:SetFontObject(template)
        end
    else
        themed[fs] = { path, newSize, flags or "" }
        WatchText(fs)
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

----------------------------------------------------------------------
-- The game loads an addon font file in the background the first time
-- it is used: a text written before the file is ready can stay empty
-- until /reload. Both fonts are loaded at once in a hidden text, and
-- every themed text is written again a moment after the window opens.
----------------------------------------------------------------------
do
    local themed = setmetatable({}, { __mode = "k" })
    local applyFont = ns.ThemeFont
    ns.ThemeFont = function(fs, template)
        applyFont(fs, template)
        if fs and fs.GetFont then
            themed[fs] = true
        end
    end

    -- Load the two font files now, off screen.
    local holder = CreateFrame("Frame", nil, UIParent)
    holder:SetSize(1, 1)
    holder:SetPoint("BOTTOMRIGHT", UIParent, "TOPLEFT", -200, 200)
    for _, path in ipairs({ ns.THEME.titleFont, ns.THEME.bodyFont }) do
        if path then
            local fs = holder:CreateFontString(nil, "ARTWORK")
            local ok, done = pcall(fs.SetFont, fs, path, 12, "")
            if ok and done ~= false then
                fs:SetText("Aa Éé 0123")
            end
        end
    end

    local redrawing = false

    -- Puts every themed text on the game's font for an instant, then back
    -- on the addon's font: setting the same font again changes nothing,
    -- but this switch makes the game draw the text (tested in game on
    -- 11 December 2026). Then the window lays itself out again.
    local function Redraw()
        redrawing = true
        for fs in pairs(themed) do
            local font, size, flags = fs:GetFont()
            if font and size then
                pcall(fs.SetFont, fs, STANDARD_TEXT_FONT, size, "")
                pcall(fs.SetFont, fs, font, size, flags or "")
            end
        end
        local layout = ns.UpdateWindow or ns.Refresh
        if type(layout) == "function" then
            pcall(layout)
        end
        redrawing = false
    end
    ns.ThemeRedraw = Redraw

    -- Each time an addon window opens, redraw it 0.5, 2 and 5 seconds later
    -- (the font file may still be loading). Each window is found from its
    -- visible themed texts, and its OnShow is hooked once (same fix as
    -- Tailoring Assistant 1.2.3, instead of at most 20 redraws per session).
    local hooked = setmetatable({}, { __mode = "k" })
    local function Burst()
        if C_Timer and C_Timer.After then
            C_Timer.After(0.5, Redraw)
            C_Timer.After(2, Redraw)
            C_Timer.After(5, Redraw)
        end
    end
    local function WindowOf(fs)
        local f = fs:GetParent()
        while f and f.GetParent and f:GetParent() and f:GetParent() ~= UIParent do
            f = f:GetParent()
        end
        return f
    end
    local function Schedule()
        if redrawing then
            return
        end
        for fs in pairs(themed) do
            if fs:IsVisible() then
                local window = WindowOf(fs)
                if window and not hooked[window] and window.HookScript then
                    hooked[window] = true
                    window:HookScript("OnShow", Burst)
                    Burst()
                end
            end
        end
    end

    local watcher = CreateFrame("Frame")
    watcher:RegisterEvent("PLAYER_LOGIN")
    watcher:SetScript("OnEvent", function(self)
        self:UnregisterAllEvents()
        -- A plain Lua wrapper, not hooksecurefunc: ns.Refresh must stay a
        -- function that C_Timer.After accepts.
        local refresh = ns.Refresh
        if type(refresh) == "function" then
            ns.Refresh = function(...)
                refresh(...)
                Schedule()
            end
        end
        if C_Timer and C_Timer.After then
            C_Timer.After(2, Redraw)
        end
    end)
end
