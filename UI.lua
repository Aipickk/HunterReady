local _, ns = ...
local L = ns.L

----------------------------------------------------------------------
-- Look
----------------------------------------------------------------------

local WHITE = "Interface\\Buttons\\WHITE8X8"
local LOGO = "Interface\\AddOns\\HunterReady\\Media\\Logo"
ns.OPTIONS = { logo = LOGO, angle = 235, skipPage = true, enabled = function() return true end }
local QUESTION = "Interface\\Icons\\INV_Misc_QuestionMark"
local CLASS_ICONS = "Interface\\WorldStateFrame\\Icons-Classes"

-- Forest palette, overridden by Theme.lua.
local C = {
    bg         = { 0.055, 0.075, 0.060, 0.97 },
    border     = { 0.36, 0.48, 0.30, 1 },
    header     = { 0.085, 0.115, 0.085, 1 },
    card       = { 0.080, 0.105, 0.080, 0.92 },
    cardBorder = { 0.21, 0.29, 0.19, 1 },
    green      = { 0.67, 0.83, 0.45 },
    text       = { 0.92, 0.94, 0.90 },
    muted      = { 0.62, 0.68, 0.60 },
    tabOn      = { 0.15, 0.20, 0.14, 1 },
    tabOff     = { 0.070, 0.090, 0.070, 1 },
}
for key, value in pairs(ns.THEME.colors) do
    C[key] = value
end

local STATUS_COLOR = {
    bad     = { 0.92, 0.32, 0.26 },
    warn    = { 1.00, 0.70, 0.25 },
    ok      = { 0.45, 0.85, 0.40 },
    unknown = { 0.55, 0.57, 0.55 },
    off     = { 0.35, 0.38, 0.35 },
}
for key, value in pairs(ns.THEME.status) do
    STATUS_COLOR[key] = value
end

----------------------------------------------------------------------
-- Class and specialization names
----------------------------------------------------------------------

function ns.ClassName(class)
    local names = LOCALIZED_CLASS_NAMES_MALE
    return (names and names[class]) or L["CLASS_" .. class] or class
end

function ns.SpecName(spec)
    return L["SPEC_" .. (spec or "")] or spec or "?"
end

function ns.ClassColor(class)
    local c = RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
    if c then
        return { c.r, c.g, c.b }
    end
    return C.green
end

local function SetClassIcon(tex, class)
    local coords = CLASS_ICON_TCOORDS and CLASS_ICON_TCOORDS[class]
    if coords then
        tex:SetTexture(CLASS_ICONS)
        tex:SetTexCoord(unpack(coords))
    else
        tex:SetTexture(QUESTION)
        tex:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    end
end
ns.SetClassIcon = SetClassIcon

----------------------------------------------------------------------
-- Building blocks
----------------------------------------------------------------------

local function Paint(f, bg, border)
    f:SetBackdrop({ bgFile = WHITE, edgeFile = WHITE, edgeSize = 1 })
    f:SetBackdropColor(unpack(bg))
    f:SetBackdropBorderColor(unpack(border or bg))
end

local function Box(parent, bg, border)
    local f = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    Paint(f, bg, border)
    return f
end

local function Text(parent, font, color, wrapWidth)
    local t = parent:CreateFontString(nil, "OVERLAY", font)
    ns.ThemeFont(t, font)
    t:SetJustifyH("LEFT")
    t:SetTextColor(unpack(color or C.text))
    if wrapWidth then
        t:SetWidth(wrapWidth)
        t:SetWordWrap(true)
    else
        t:SetWordWrap(false)
    end
    return t
end

local function Icon(parent, size)
    local holder = CreateFrame("Frame", nil, parent)
    holder:SetSize(size, size)
    local edge = holder:CreateTexture(nil, "BACKGROUND")
    edge:SetAllPoints()
    edge:SetColorTexture(unpack(C.cardBorder))
    local tex = holder:CreateTexture(nil, "ARTWORK")
    tex:SetPoint("TOPLEFT", 1, -1)
    tex:SetPoint("BOTTOMRIGHT", -1, 1)
    tex:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    holder.texture = tex
    return holder
end

local function FlatButton(parent, width, height, label, template)
    local b = CreateFrame("Button", nil, parent, template and (template .. ", BackdropTemplate") or "BackdropTemplate")
    b:SetSize(width, height)
    Paint(b, C.tabOff, C.cardBorder)
    b.label = Text(b, "GameFontNormalSmall", C.green)
    b.label:SetPoint("CENTER")
    b.label:SetText(label or "")
    b:HookScript("OnEnter", function(self) self:SetBackdropColor(unpack(C.tabOn)) end)
    b:HookScript("OnLeave", function(self)
        if not self.selected then
            self:SetBackdropColor(unpack(C.tabOff))
        end
    end)
    return b
end

local function HideTooltip()
    GameTooltip:Hide()
end

local function SavePoint(f, key)
    local point, _, relativePoint, x, y = f:GetPoint()
    ns.db[key] = { point, relativePoint, x, y }
end

local function RestorePoint(f, key, default)
    f:ClearAllPoints()
    local pos = ns.db[key]
    if pos then
        f:SetPoint(pos[1], UIParent, pos[2], pos[3], pos[4])
    else
        f:SetPoint(unpack(default))
    end
end

----------------------------------------------------------------------
-- Choice menu (class, specialization)
----------------------------------------------------------------------

local menu

local function CloseMenu()
    if menu then
        menu:Hide()
    end
end
ns.CloseMenu = CloseMenu

-- items = { { text, value, icon = class or nil, checked } }, onPick(value)
local function OpenMenu(anchor, items, onPick)
    if not menu then
        menu = Box(UIParent, C.bg, C.border)
        menu:SetFrameStrata("FULLSCREEN_DIALOG")
        menu:SetClampedToScreen(true)
        menu:EnableMouse(true)
        menu.buttons = {}
        tinsert(UISpecialFrames, "HunterReadyChoiceMenu")
        _G.HunterReadyChoiceMenu = menu
    end
    if menu:IsShown() and menu.anchor == anchor then
        menu:Hide()
        return
    end
    menu.anchor = anchor
    local width = math.max(170, anchor:GetWidth())
    for i, item in ipairs(items) do
        local b = menu.buttons[i]
        if not b then
            b = CreateFrame("Button", nil, menu)
            b:SetHeight(22)
            b.hover = b:CreateTexture(nil, "BACKGROUND")
            b.hover:SetAllPoints()
            b.hover:SetColorTexture(1, 1, 1, 0.08)
            b.hover:Hide()
            b.icon = b:CreateTexture(nil, "ARTWORK")
            b.icon:SetSize(16, 16)
            b.icon:SetPoint("LEFT", 6, 0)
            b.text = Text(b, "GameFontHighlightSmall", C.text)
            b.dot = b:CreateTexture(nil, "OVERLAY")
            b.dot:SetTexture("Interface\\AddOns\\HunterReady\\Media\\Shapes\\Disc")
            b.dot:SetSize(7, 7)
            b.dot:SetPoint("RIGHT", -8, 0)
            b:SetScript("OnEnter", function(self) self.hover:Show() end)
            b:SetScript("OnLeave", function(self) self.hover:Hide() end)
            menu.buttons[i] = b
        end
        b:ClearAllPoints()
        b:SetPoint("TOPLEFT", 4, -4 - (i - 1) * 22)
        b:SetPoint("TOPRIGHT", -4, -4 - (i - 1) * 22)
        if item.class then
            SetClassIcon(b.icon, item.class)
            b.icon:Show()
            b.text:SetPoint("LEFT", b.icon, "RIGHT", 6, 0)
            local c = ns.ClassColor(item.class)
            b.text:SetTextColor(c[1], c[2], c[3])
        else
            b.icon:Hide()
            b.text:SetPoint("LEFT", 10, 0)
            b.text:SetTextColor(unpack(item.muted and C.muted or C.text))
        end
        b.text:SetText(item.text)
        b.dot:SetVertexColor(unpack(C.green))
        b.dot:SetShown(item.checked and true or false)
        b:SetScript("OnClick", function()
            menu:Hide()
            onPick(item.value)
        end)
        b:Show()
    end
    for i = #items + 1, #menu.buttons do
        menu.buttons[i]:Hide()
    end
    menu:SetSize(width, #items * 22 + 8)
    menu:ClearAllPoints()
    menu:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, -2)
    menu:Show()
end

local function ClassItems()
    local items = {
        { text = L["AUTO_CLASS"]:format(ns.ClassName(ns.PlayerClass())), value = false, checked = ns.IsAutoClass(), muted = true },
    }
    for _, class in ipairs(ns.CLASS_ORDER) do
        items[#items + 1] = { text = ns.ClassName(class), value = class, class = class,
            checked = not ns.IsAutoClass() and ns.CurrentClass() == class }
    end
    return items
end

local function SpecItems()
    local class = ns.CurrentClass()
    local items = {
        { text = L["AUTO_SPEC"]:format(ns.SpecName(ns.DetectSpec(class))), value = false, checked = ns.IsAutoSpec(), muted = true },
    }
    for _, spec in ipairs(ns.SPECS[class] or {}) do
        items[#items + 1] = { text = ns.SpecName(spec), value = spec, checked = not ns.IsAutoSpec() and ns.CurrentSpec() == spec }
    end
    return items
end

-- A pair of buttons that open the class and specialization menus.
local selectors = {}

local function Selector(parent, width)
    local row = CreateFrame("Frame", nil, parent)
    row:SetSize(width, 24)
    local half = (width - 6) / 2

    local classBtn = FlatButton(row, half, 24, "")
    classBtn:SetPoint("LEFT")
    classBtn.icon = classBtn:CreateTexture(nil, "ARTWORK")
    classBtn.icon:SetSize(16, 16)
    classBtn.icon:SetPoint("LEFT", 6, 0)
    classBtn.label:ClearAllPoints()
    classBtn.label:SetPoint("LEFT", classBtn.icon, "RIGHT", 6, 0)
    classBtn.label:SetPoint("RIGHT", -16, 0)
    classBtn.arrow = Text(classBtn, "GameFontHighlightSmall", C.muted)
    classBtn.arrow:SetPoint("RIGHT", -6, 0)
    classBtn.arrow:SetText("v")
    classBtn:SetScript("OnClick", function(self)
        OpenMenu(self, ClassItems(), function(value) ns.SetClass(value or nil) end)
    end)
    classBtn:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
        GameTooltip:AddLine(L["CHOOSE_CLASS"], 1, 1, 1)
        GameTooltip:AddLine(L["CHOOSE_HINT"], nil, nil, nil, true)
        GameTooltip:Show()
    end)
    classBtn:HookScript("OnLeave", HideTooltip)

    local specBtn = FlatButton(row, half, 24, "")
    specBtn:SetPoint("RIGHT")
    specBtn.label:ClearAllPoints()
    specBtn.label:SetPoint("LEFT", 10, 0)
    specBtn.label:SetPoint("RIGHT", -16, 0)
    specBtn.arrow = Text(specBtn, "GameFontHighlightSmall", C.muted)
    specBtn.arrow:SetPoint("RIGHT", -6, 0)
    specBtn.arrow:SetText("v")
    specBtn:SetScript("OnClick", function(self)
        OpenMenu(self, SpecItems(), function(value) ns.SetSpec(value or nil) end)
    end)
    specBtn:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
        GameTooltip:AddLine(L["CHOOSE_SPEC"], 1, 1, 1)
        GameTooltip:AddLine(L["CHOOSE_HINT"], nil, nil, nil, true)
        GameTooltip:Show()
    end)
    specBtn:HookScript("OnLeave", HideTooltip)

    row.classBtn, row.specBtn = classBtn, specBtn
    selectors[#selectors + 1] = row
    return row
end

local function RefreshSelectors()
    local class, spec = ns.CurrentClass(), ns.CurrentSpec()
    local color = ns.ClassColor(class)
    for _, row in ipairs(selectors) do
        SetClassIcon(row.classBtn.icon, class)
        row.classBtn.label:SetText(ns.ClassName(class) .. (ns.IsAutoClass() and (" " .. L["AUTO_MARK"]) or ""))
        row.classBtn.label:SetTextColor(color[1], color[2], color[3])
        row.specBtn.label:SetText(ns.SpecName(spec) .. (ns.IsAutoSpec() and (" " .. L["AUTO_MARK"]) or ""))
    end
end

----------------------------------------------------------------------
-- Reminder panel (out of combat only)
--
-- The fix buttons are secure, so the panel lives inside a holder that a
-- state driver hides during combat. Our own code only shows or hides the
-- panel out of combat.
----------------------------------------------------------------------

local PANEL_WIDTH = 286
local ROW_HEIGHT = 40
local MAX_ROWS = 14
local holder, panel
local rows = {}

local function ButtonTooltip(self)
    local action = self.action
    if not action then
        return
    end
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    if action.item then
        GameTooltip:SetItemByID(action.item)
    elseif action.spell then
        GameTooltip:SetText(action.spell, 1, 1, 1)
    else
        GameTooltip:SetText(action.label, 1, 1, 1)
    end
    if action.target then
        GameTooltip:AddLine(L["ON_TARGET"]:format(action.target), C.green[1], C.green[2], C.green[3])
    end
    GameTooltip:Show()
end

local function SecureButton(parent)
    local b = FlatButton(parent, 64, 20, "", "SecureActionButtonTemplate")
    b:RegisterForClicks("AnyUp", "AnyDown")
    b:HookScript("OnEnter", ButtonTooltip)
    b:HookScript("OnLeave", HideTooltip)
    b:Hide()
    return b
end

-- Only ever called out of combat.
local function ApplyAction(button, action)
    button.action = action
    if not action then
        button:SetAttribute("type", nil)
        button:Hide()
        return
    end
    if action.kind == "spell" then
        button:SetAttribute("type", "spell")
        button:SetAttribute("spell", action.spell)
        button:SetAttribute("unit", action.unit)
        button:SetAttribute("macrotext", nil)
    else
        button:SetAttribute("type", "macro")
        button:SetAttribute("macrotext", action.macro)
        button:SetAttribute("spell", nil)
        button:SetAttribute("unit", nil)
    end
    button.label:SetText(action.label or L["BTN_CAST"])
    button:SetWidth(math.max(54, (button.label:GetStringWidth() or 40) + 16))
    button:Show()
end

local function CreateRow(index)
    local row = Box(panel, C.card, C.cardBorder)
    row:SetSize(PANEL_WIDTH - 16, ROW_HEIGHT)

    row.strip = row:CreateTexture(nil, "ARTWORK")
    row.strip:SetPoint("TOPLEFT", 1, -1)
    row.strip:SetPoint("BOTTOMLEFT", 1, 1)
    row.strip:SetWidth(3)

    row.icon = Icon(row, 26)
    row.icon:SetPoint("LEFT", 9, 0)

    row.button = SecureButton(row)
    row.button:SetPoint("RIGHT", -6, 0)
    row.button2 = SecureButton(row)
    row.button2:SetPoint("RIGHT", row.button, "LEFT", -4, 0)

    row.title = Text(row, "GameFontNormalSmall", C.green)
    row.title:SetPoint("TOPLEFT", row.icon, "TOPRIGHT", 8, 1)
    row.text = Text(row, "GameFontHighlightSmall", C.text, 150)
    row.text:SetPoint("TOPLEFT", row.title, "BOTTOMLEFT", 0, -2)

    rows[index] = row
    return row
end

local function SetRow(row, label, result)
    local color = STATUS_COLOR[result.status] or STATUS_COLOR.unknown
    row.strip:SetColorTexture(color[1], color[2], color[3], 1)
    row:SetBackdropBorderColor(color[1] * 0.55, color[2] * 0.55, color[3] * 0.55, 1)
    row.icon.texture:SetTexture(result.icon or QUESTION)
    row.title:SetText(label)
    ApplyAction(row.button, result.action)
    ApplyAction(row.button2, result.action2)
    local buttons = (result.action and row.button:GetWidth() + 6 or 0) + (result.action2 and row.button2:GetWidth() + 4 or 0)
    row.text:SetWidth(PANEL_WIDTH - 16 - 52 - buttons - 6)
    row.text:SetText(result.text or "")
    local height = math.max(ROW_HEIGHT, (row.text:GetStringHeight() or 12) + 24)
    row:SetHeight(height)
    row:Show()
    return height
end

local function BuildPanel()
    holder = CreateFrame("Frame", "HunterReadyHolder", UIParent, "SecureHandlerStateTemplate")
    holder:SetAllPoints(UIParent)
    if RegisterStateDriver then
        RegisterStateDriver(holder, "visibility", "[combat] hide; show")
    end

    panel = CreateFrame("Frame", "HunterReadyPanel", holder, "BackdropTemplate")
    Paint(panel, C.bg, C.border)
    panel:SetSize(PANEL_WIDTH, 60)
    panel:SetFrameStrata("MEDIUM")
    panel:SetClampedToScreen(true)
    panel:SetMovable(true)
    panel:EnableMouse(true)
    panel:RegisterForDrag("LeftButton")
    panel:SetScript("OnDragStart", function(self)
        if not ns.db.locked and not InCombatLockdown() then
            self:StartMoving()
        end
    end)
    panel:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        SavePoint(self, "panelPosition")
    end)
    RestorePoint(panel, "panelPosition", { "TOP", UIParent, "TOP", 0, -170 })
    panel:Hide()

    local head = Box(panel, C.header)
    head:SetPoint("TOPLEFT", 1, -1)
    head:SetPoint("TOPRIGHT", -1, -1)
    head:SetHeight(26)
    head:EnableMouse(false)

    local logo = head:CreateTexture(nil, "ARTWORK")
    logo:SetSize(18, 18)
    logo:SetPoint("LEFT", 6, 0)
    logo:SetTexture(LOGO)

    panel.title = Text(head, "GameFontNormal", C.green)
    panel.title:SetPoint("LEFT", logo, "RIGHT", 6, 0)
    panel.title:SetText(L["PANEL_TITLE"])

    panel.count = Text(head, "GameFontHighlightSmall", C.muted)
    panel.count:SetPoint("LEFT", panel.title, "RIGHT", 6, 0)

    local fold = FlatButton(head, 20, 18, "-")
    fold:SetPoint("RIGHT", -4, 0)
    fold:SetScript("OnClick", function()
        ns.db.collapsed = not ns.db.collapsed
        ns.Refresh()
    end)
    panel.fold = fold

    local open = FlatButton(head, 20, 18, "?")
    open:SetPoint("RIGHT", fold, "LEFT", -3, 0)
    open:SetScript("OnClick", function() ns.ToggleWindow() end)

    panel.ready = Text(panel, "GameFontHighlight", STATUS_COLOR.ok)
    panel.ready:SetText(L["ALL_GOOD"])

    for i = 1, MAX_ROWS do
        CreateRow(i)
    end
    panel:SetScript("OnShow", function()
        if ns.RedrawFonts then
            ns.RedrawFonts()
        end
    end)
end

function ns.UpdatePanel(show, results, problems, forced, order)
    if not panel or InCombatLockdown() then
        return
    end
    if not show then
        panel:Hide()
        return
    end

    -- Forced (ready check, /pret verif): show every check, good ones too.
    local list = {}
    for _, key in ipairs(order or {}) do
        local r = results[key]
        if r and (r.status == "bad" or r.status == "warn" or (forced and r.status ~= "off")) then
            list[#list + 1] = r
        end
    end

    panel.count:SetText(#problems > 0 and ("(" .. #problems .. ")") or "")
    panel.fold.label:SetText(ns.db.collapsed and "+" or "-")

    local y = -32
    local collapsed = ns.db.collapsed
    local allGood = #problems == 0 and not collapsed
    panel.ready:SetShown(allGood)
    if allGood then
        panel.ready:ClearAllPoints()
        panel.ready:SetPoint("TOP", panel, "TOP", 0, y - 2)
        y = y - 22
    end
    for i, row in ipairs(rows) do
        local r = not collapsed and list[i]
        if r then
            row:ClearAllPoints()
            row:SetPoint("TOPLEFT", 8, y)
            y = y - SetRow(row, ns.CheckLabel(r.key), r) - 4
        else
            ApplyAction(row.button, nil)
            ApplyAction(row.button2, nil)
            row:Hide()
        end
    end

    panel:SetHeight(collapsed and 28 or (-y + 4))
    panel:Show()
end

----------------------------------------------------------------------
-- Main window: status, pets (Hunters) and options
----------------------------------------------------------------------

local WIDTH, HEIGHT = 380, 630
local PAD = 14
local INNER = WIDTH - PAD * 2
local frame
local ui = {}

local SHAPES = "Interface\\AddOns\\HunterReady\\Media\\Shapes\\"
local HEADER = 60
local TAB_ICONS = {
    status = "Interface\\Icons\\Ability_Warrior_BattleShout",
    pets = "Interface\\Icons\\Ability_Hunter_BeastCall",
    options = "Interface\\Icons\\INV_Misc_Gear_01",
}
local TAB_LABELS = { status = "TAB_STATUS", pets = "TAB_PETS", options = "TAB_OPTIONS" }

local function Shape(parent, name, size, color, layer, sub)
    local t = parent:CreateTexture(nil, layer or "ARTWORK", nil, sub or 0)
    t:SetTexture(SHAPES .. name)
    t:SetSize(size, size)
    t:SetVertexColor(unpack(color))
    return t
end

local function RoundTab(parent, key)
    local b = CreateFrame("Button", nil, parent)
    b:SetSize(30, 30)
    b.key = key
    b.fill = Shape(b, "Disc", 30, C.green, "BACKGROUND")
    b.fill:SetPoint("CENTER")
    b.icon = b:CreateTexture(nil, "ARTWORK")
    b.icon:SetSize(22, 22)
    b.icon:SetPoint("CENTER")
    b.icon:SetTexture(TAB_ICONS[key])
    if b.icon.SetMask then
        b.icon:SetMask("Interface\\CharacterFrame\\TempPortraitAlphaMask")
    else
        b.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    end
    b.ring = Shape(b, "RingThin", 30, C.cardBorder, "OVERLAY")
    b.ring:SetPoint("CENTER")
    b:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
        GameTooltip:SetText(L[TAB_LABELS[self.key]], 1, 1, 1)
        GameTooltip:Show()
    end)
    b:SetScript("OnLeave", HideTooltip)
    return b
end

local function SetRoundTab(b, on)
    b.fill:SetShown(on)
    b.ring:SetVertexColor(unpack(on and C.green or C.cardBorder))
    b.icon:SetDesaturated(not on)
    b.icon:SetAlpha(on and 1 or 0.7)
end

local function LayoutTabs()
    local order = ns.IsHunterMode() and { "options", "pets", "status" } or { "options", "status" }
    for _, b in pairs(ui.tabs) do
        b:Hide()
        b:ClearAllPoints()
    end
    local prev
    for _, key in ipairs(order) do
        local b = ui.tabs[key]
        if prev then
            b:SetPoint("RIGHT", prev, "LEFT", -6, 0)
        else
            b:SetPoint("RIGHT", ui.head, "RIGHT", -40, -2)
        end
        b:Show()
        prev = b
    end
end

local function BuildHeader()
    local head = CreateFrame("Frame", nil, frame)
    head:SetPoint("TOPLEFT")
    head:SetPoint("TOPRIGHT")
    head:SetHeight(HEADER)
    ui.head = head

    local title = Text(head, "GameFontNormalLarge", C.green)
    title:SetPoint("TOPLEFT", 18, -16)
    title:SetText(L["TITLE"])
    ui.headSub = Text(head, "GameFontHighlightSmall", C.muted)
    ui.headSub:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -4)

    local close = CreateFrame("Button", nil, head, "UIPanelCloseButton")
    close:SetPoint("TOPRIGHT", -4, -4)
    close:SetScale(0.85)
    close:SetScript("OnClick", function() frame:Hide() end)

    ui.tabs = {}
    for _, key in ipairs({ "options", "pets", "status" }) do
        local b = RoundTab(head, key)
        b:SetScript("OnClick", function(self) ns.ShowHunterTab(self.key) end)
        ui.tabs[key] = b
    end
    LayoutTabs()

    local line = head:CreateTexture(nil, "BORDER")
    line:SetPoint("BOTTOMLEFT", 16, 0)
    line:SetPoint("BOTTOMRIGHT", -16, 0)
    line:SetHeight(1)
    line:SetColorTexture(unpack(C.border))
end

local function ShowTab(name)
    if name == "pets" and not ns.IsHunterMode() then
        name = "status"
    end
    ns.db.tab = name
    for key, b in pairs(ui.tabs) do
        SetRoundTab(b, key == name)
    end
    ui.headSub:SetText(L[TAB_LABELS[name]] .. "  ·  " .. ns.ClassName(ns.CurrentClass()) .. " " .. ns.SpecName(ns.CurrentSpec()))
    ui.status:SetShown(name == "status")
    ui.pets:SetShown(name == "pets")
    ui.options:SetShown(name == "options")
    CloseMenu()
    ns.UpdateWindow()
end

function ns.ShowHunterTab(name)
    ShowTab(name)
end

-- A row of joined choices (mood, pet use): one is lit.
local function Segments(parent, width, labels)
    local row = {}
    local w = (width - (#labels - 1) * 4) / #labels
    for i, label in ipairs(labels) do
        local b = CreateFrame("Button", nil, parent, "BackdropTemplate")
        b:SetSize(w, 22)
        Paint(b, { 0, 0, 0, 0 }, C.cardBorder)
        b.label = Text(b, "GameFontHighlightSmall", C.muted)
        b.label:SetPoint("CENTER")
        b.label:SetJustifyH("CENTER")
        b.label:SetText(label)
        if i == 1 then
            b:SetPoint("TOPLEFT")
        else
            b:SetPoint("LEFT", row[i - 1], "RIGHT", 4, 0)
        end
        row[i] = b
    end
    return row
end

local function LightSegment(b, color)
    if color then
        b:SetBackdropColor(color[1], color[2], color[3], 0.18)
        b:SetBackdropBorderColor(color[1], color[2], color[3], 1)
        b.label:SetTextColor(color[1], color[2], color[3])
    else
        b:SetBackdropColor(0, 0, 0, 0)
        b:SetBackdropBorderColor(unpack(C.cardBorder))
        b.label:SetTextColor(unpack(C.muted))
    end
end

----------------------------------------------------------------------
-- Pets tab
----------------------------------------------------------------------

local GREEN_HEX, MUTED_HEX = "ffabd473", "ff9eae99"

local function Colored(hex, text)
    return "|c" .. hex .. text .. "|r"
end

local function SetContext(key)
    ns.db.petContext = key
    ns.UpdatePets()
end

local function BuildPets(parent)
    ui.petContext = {}
    local keys = { "leveling", "dungeon", "pvp" }
    local segs = Segments(parent, INNER - 4, { L["PETS_LEVELING"], L["PETS_DUNGEON"], L["PETS_PVP"] })
    for i, key in ipairs(keys) do
        segs[i]:SetScript("OnClick", function() SetContext(key) end)
        ui.petContext[key] = segs[i]
    end

    local scroll = CreateFrame("ScrollFrame", nil, parent)
    scroll:SetPoint("TOPLEFT", 0, -30)
    scroll:SetPoint("BOTTOMRIGHT", 0, 16)
    scroll:EnableMouseWheel(true)
    local child = CreateFrame("Frame", nil, scroll)
    child:SetSize(INNER, 10)
    scroll:SetScrollChild(child)
    scroll:SetScript("OnMouseWheel", function(self, delta)
        local max = math.max(0, child:GetHeight() - self:GetHeight())
        self:SetVerticalScroll(math.max(0, math.min(max, self:GetVerticalScroll() - delta * 40)))
    end)
    ui.petScroll, ui.petChild = scroll, child

    ui.petText = Text(child, "GameFontHighlightSmall", C.text, INNER - 4)
    ui.petText:SetPoint("TOPLEFT", 2, 0)
    ui.petText:SetSpacing(2)

    local source = Text(parent, "GameFontDisableSmall", C.muted, INNER)
    source:SetPoint("BOTTOMLEFT", 0, 0)
    source:SetText(L["PETS_SOURCE"])
end

function ns.UpdatePets()
    if not ui.petText or not ui.pets:IsShown() then
        return
    end
    local context = ns.db.petContext or ((UnitLevel("player") or 1) >= 60 and "dungeon" or "leveling")
    for k, b in pairs(ui.petContext) do
        LightSegment(b, k == context and C.green or nil)
    end
    local playerLevel = UnitLevel("player") or 1
    local picks = ns.PET_PICKS[context]
    local lines = {}

    if context == "dungeon" and ns.HasLoneWolf() then
        lines[#lines + 1] = Colored("ffffb340", L["PETS_LONEWOLF"])
        lines[#lines + 1] = " "
    end

    -- Current pet
    local family, petLevel, familyName = ns.CurrentPet()
    if not petLevel then
        lines[#lines + 1] = L["PETS_NO_PET"]
    elseif not family then
        lines[#lines + 1] = string.format(L["PETS_CURRENT_UNKNOWN"], familyName or "?", petLevel)
    else
        local good = false
        for _, f in ipairs(picks) do
            if f == family then
                good = true
            end
        end
        if good then
            lines[#lines + 1] = string.format(L["PETS_CURRENT_GOOD"], ns.PetFamilyName(family), petLevel)
        else
            lines[#lines + 1] = string.format(L["PETS_CURRENT_OTHER"], ns.PetFamilyName(family), petLevel,
                ns.PetFamilyName(picks[1]))
        end
    end
    lines[#lines + 1] = " "

    -- Best families and where to tame them
    lines[#lines + 1] = Colored(GREEN_HEX, L["PETS_BEST_TITLE"])
    for i, f in ipairs(picks) do
        lines[#lines + 1] = Colored(GREEN_HEX, i .. ". " .. ns.PetFamilyName(f)) .. " - " .. (L["PETS_NOTE_" .. f] or "")
        lines[#lines + 1] = Colored(MUTED_HEX, string.format(L["PETS_DIET"], ns.PetDietText(f)))
        local beasts = ns.TameableBeasts(f, playerLevel, 2)
        if #beasts == 0 then
            lines[#lines + 1] = Colored(MUTED_HEX, L["PETS_NONE_YET"])
        else
            lines[#lines + 1] = Colored(MUTED_HEX, L["PETS_WHERE"])
            for _, b in ipairs(beasts) do
                lines[#lines + 1] = "- " .. ns.BeastText(b)
            end
        end
        lines[#lines + 1] = " "
    end

    -- Abilities for the current pet (or the first pick when there is none)
    local planFamily = family or picks[1]
    local planLevel = petLevel or playerLevel
    lines[#lines + 1] = Colored(GREEN_HEX, string.format(L["PETS_TEACH_TITLE"], ns.PetFamilyName(planFamily), planLevel))
    for _, a in ipairs(ns.AbilityPlan(planFamily, planLevel, playerLevel)) do
        local name = (C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(a.spell))
            or (GetSpellInfo and GetSpellInfo(a.spell)) or ("#" .. a.spell)
        if a.beast then
            lines[#lines + 1] = "- " .. string.format(L["PETS_TEACH_LINE"], name, a.rank, ns.BeastText(a.beast))
        else
            lines[#lines + 1] = "- " .. string.format(L["PETS_TEACH_NONE"], name, a.rank)
        end
    end
    lines[#lines + 1] = Colored(MUTED_HEX, L["PETS_TRAINER"])

    ui.petText:SetText(table.concat(lines, "\n"))
    ui.petChild:SetHeight(ui.petText:GetStringHeight() + 8)
end

----------------------------------------------------------------------
-- Status tab
----------------------------------------------------------------------

local TILE_GAP = 8
local TILE_W = (INNER - 4 - TILE_GAP) / 2
local TILE_H = 74
local AREA_BOTTOM = 462 -- tiles end above the pet line and the big button

local tiles = {}

local function Tile(parent, i)
    if tiles[i] then
        return tiles[i]
    end
    local card = Box(parent, C.card, C.cardBorder)
    card:SetSize(TILE_W, TILE_H)
    card.icon = Icon(card, 22)
    card.icon:SetPoint("TOPLEFT", 8, -8)
    card.title = Text(card, "GameFontNormalSmall", C.green)
    card.title:SetPoint("LEFT", card.icon, "RIGHT", 6, 0)
    card.title:SetPoint("RIGHT", card, "RIGHT", -8, 0)
    card.dot = Shape(card, "Disc", 8, C.muted)
    card.dot:SetPoint("TOPLEFT", card.icon, "BOTTOMLEFT", 1, -9)
    card.state = Text(card, "GameFontHighlightSmall", C.muted)
    card.state:SetPoint("LEFT", card.dot, "RIGHT", 5, 0)
    card.text = Text(card, "GameFontHighlightSmall", C.text, TILE_W - 16)
    card.text:SetPoint("TOPLEFT", card.dot, "BOTTOMLEFT", -1, -5)
    card.text:SetMaxLines(2)
    card:EnableMouse(true)
    card:SetScript("OnEnter", function(self)
        if self.full then
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:AddLine(ns.CheckLabel(self.key), 1, 1, 1)
            GameTooltip:AddLine(self.full, nil, nil, nil, true)
            GameTooltip:Show()
        end
    end)
    card:SetScript("OnLeave", HideTooltip)
    tiles[i] = card
    return card
end

-- Places one tile per check of the current class and specialization.
local function LayoutTiles()
    local parent = ui.status
    local hunter = ns.IsHunterMode()
    ui.mood[1]:GetParent():SetShown(hunter)
    local lineY = hunter and -100 or -72
    ui.bottomLine:ClearAllPoints()
    ui.bottomLine:SetPoint("TOPLEFT", 0, lineY)
    ui.bottomLine:SetPoint("TOPRIGHT", 0, lineY)
    local top = -lineY + 12

    local checks = ns.ActiveChecks()
    local count = #checks
    local lines = math.max(1, math.ceil(count / 2))
    local height = math.min(TILE_H, math.floor((AREA_BOTTOM - top - (lines - 1) * TILE_GAP) / lines))
    ui.tileKeys = {}
    for i, check in ipairs(checks) do
        local card = Tile(parent, i)
        local col, line = (i - 1) % 2, math.floor((i - 1) / 2)
        card:ClearAllPoints()
        card:SetPoint("TOPLEFT", col * (TILE_W + TILE_GAP), -top - line * (height + TILE_GAP))
        card:SetSize(TILE_W, height)
        card.text:SetMaxLines(height < 66 and 1 or 2)
        card.key = check.key
        -- A shorter name when the full one doesn't fit on a tile.
        card.title:SetText(rawget(L, "TILE_" .. check.key) or ns.CheckLabel(check.key))
        card:Show()
        ui.tileKeys[i] = check.key
    end
    for i = count + 1, #tiles do
        tiles[i]:Hide()
    end
    ui.noChecks:SetShown(count == 0)
end

local function BuildStatus(parent)
    -- Summary between two gold lines.
    local top = parent:CreateTexture(nil, "BORDER")
    top:SetColorTexture(unpack(C.border))
    top:SetHeight(1)
    top:SetPoint("TOPLEFT", 0, 0)
    top:SetPoint("TOPRIGHT", 0, 0)
    ui.summary = Text(parent, "GameFontNormalLarge", C.green)
    ui.summary:SetPoint("TOP", 0, -10)
    ui.summary:SetJustifyH("CENTER")

    -- Class and specialization, detected or chosen by hand.
    local sel = Selector(parent, INNER - 4)
    sel:SetPoint("TOP", 0, -36)

    -- Hunters: the pet's mood.
    local mood = CreateFrame("Frame", nil, parent)
    mood:SetSize(INNER - 44, 22)
    mood:SetPoint("TOP", sel, "BOTTOM", 0, -6)
    ui.mood = Segments(mood, INNER - 44, { L["MOOD_1"], L["MOOD_2"], L["MOOD_3"] })
    for _, b in ipairs(ui.mood) do
        b:EnableMouse(false)
    end
    ui.bottomLine = parent:CreateTexture(nil, "BORDER")
    ui.bottomLine:SetColorTexture(unpack(C.border))
    ui.bottomLine:SetHeight(1)

    ui.noChecks = Text(parent, "GameFontHighlight", C.muted, INNER - 20)
    ui.noChecks:SetPoint("TOP", 0, -110)
    ui.noChecks:SetJustifyH("CENTER")
    ui.noChecks:SetText(L["NO_CHECKS"])

    -- The pet (Hunter) or demon (Warlock) at a glance.
    ui.petLine = Text(parent, "GameFontHighlightSmall", C.muted)
    ui.petLine:SetPoint("BOTTOMLEFT", 0, 58)
    ui.petLine:SetWidth(150)
    ui.petPct = Text(parent, "GameFontHighlightSmall", C.text)
    ui.petPct:SetPoint("BOTTOMRIGHT", 0, 58)
    ui.petPct:SetJustifyH("RIGHT")
    local track = parent:CreateTexture(nil, "ARTWORK")
    track:SetColorTexture(0, 0, 0, 0.45)
    track:SetHeight(5)
    track:SetPoint("LEFT", ui.petLine, "RIGHT", 8, 0)
    track:SetPoint("RIGHT", ui.petPct, "LEFT", -8, 0)
    ui.petTrack = track
    ui.petFill = parent:CreateTexture(nil, "OVERLAY")
    ui.petFill:SetColorTexture(unpack(C.green))
    ui.petFill:SetPoint("TOPLEFT", track, "TOPLEFT")
    ui.petFill:SetPoint("BOTTOMLEFT", track, "BOTTOMLEFT")

    -- The big button: shows the reminder with its one-click fixes.
    local go = CreateFrame("Button", nil, parent)
    go:SetPoint("BOTTOMLEFT", 0, 6)
    go:SetPoint("BOTTOMRIGHT", 0, 6)
    go:SetHeight(36)
    local goBg = go:CreateTexture(nil, "BACKGROUND")
    goBg:SetAllPoints()
    goBg:SetColorTexture(unpack(C.green))
    local goShine = go:CreateTexture(nil, "BORDER")
    goShine:SetPoint("TOPLEFT")
    goShine:SetPoint("TOPRIGHT")
    goShine:SetHeight(18)
    goShine:SetColorTexture(1, 1, 1, 0.12)
    go.label = Text(go, "GameFontNormal", C.bg)
    go.label:SetPoint("CENTER")
    go.label:SetText(L["OPT_TEST"])
    go:SetScript("OnClick", function() ns.ForceShow(10) end)
    go:SetScript("OnEnter", function(self)
        goShine:SetColorTexture(1, 1, 1, 0.25)
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:AddLine(L["STATUS_HINT"], 1, 1, 1, true)
        GameTooltip:Show()
    end)
    go:SetScript("OnLeave", function()
        goShine:SetColorTexture(1, 1, 1, 0.12)
        HideTooltip()
    end)
end

local STATE_WORD = { ok = "STATE_OK", warn = "STATE_WARN", bad = "STATE_BAD", off = "STATE_OFF", unknown = "STATE_UNKNOWN" }

local function HidePetGlance(text)
    ui.petLine:SetText(text or "")
    ui.petPct:SetText("")
    ui.petFill:Hide()
    ui.petTrack:Hide()
end

local function UpdatePetGlance()
    local class = ns.CurrentClass()
    if class ~= "HUNTER" and class ~= "WARLOCK" then
        HidePetGlance()
        return
    end
    local name = UnitExists and UnitExists("pet") and UnitName("pet")
    if not name or (issecretvalue and issecretvalue(name)) then
        HidePetGlance(L["PETS_NO_PET_SHORT"])
        return
    end
    local level, familyName
    if class == "HUNTER" then
        _, level, familyName = ns.CurrentPet()
    else
        familyName = UnitCreatureFamily and UnitCreatureFamily("pet")
        if issecretvalue and issecretvalue(familyName) then
            familyName = nil
        end
    end
    ui.petLine:SetText(name .. (familyName and (" · " .. familyName) or "") .. (level and (" " .. level) or ""))
    local hp, max = UnitHealth("pet"), UnitHealthMax("pet")
    if issecretvalue and (issecretvalue(hp) or issecretvalue(max)) or not max or max <= 0 then
        -- The game hides the pet's health: no empty bar.
        ui.petPct:SetText("")
        ui.petFill:Hide()
        ui.petTrack:Hide()
        return
    end
    local pct = math.max(0, math.min(1, hp / max))
    ui.petPct:SetText(math.floor(pct * 100 + 0.5) .. " %")
    ui.petTrack:Show()
    local w = ui.petTrack:GetWidth()
    if not w or w <= 0 then
        w = 140
    end
    ui.petFill:SetWidth(math.max(0.001, w * pct))
    ui.petFill:SetShown(pct > 0)
end

local function UpdateStatus()
    local results = ns.results or {}
    local problems = 0
    for i, key in ipairs(ui.tileKeys or {}) do
        local card, r = tiles[i], results[key] or { status = "off" }
        local check
        for _, c in ipairs(ns.ActiveChecks()) do
            if c.key == key then
                check = c
            end
        end
        local enabled = check and ns.CheckEnabled(check)
        local status = r.status or "unknown"
        if not enabled then
            status = "off"
        end
        if status == "bad" or status == "warn" then
            problems = problems + 1
        end
        local color = STATUS_COLOR[status] or STATUS_COLOR.unknown
        card.dot:SetVertexColor(color[1], color[2], color[3], 1)
        card.state:SetText(L[STATE_WORD[status] or "STATE_UNKNOWN"])
        card.state:SetTextColor(color[1], color[2], color[3])
        if status == "bad" then
            card:SetBackdropBorderColor(color[1], color[2], color[3], 0.9)
        else
            card:SetBackdropBorderColor(unpack(C.cardBorder))
        end
        card.icon.texture:SetTexture(r.icon or QUESTION)
        card.icon.texture:SetDesaturated(status == "off")
        local text = r.text
        if not enabled then
            text = L["DISABLED"]
        elseif not text then
            text = L["NOT_YET"]
        end
        card.full = text
        card.text:SetText(text)
        card.text:SetTextColor(unpack(status == "off" and C.muted or C.text))
    end

    if problems == 0 then
        ui.summary:SetText(L["SUMMARY_OK"])
    elseif problems == 1 then
        ui.summary:SetText(L["SUMMARY_ONE"])
    else
        ui.summary:SetText(string.format(L["SUMMARY_N"], problems))
    end

    if ns.IsHunterMode() then
        local mood = ns.GetHappiness()
        local moodColor = { STATUS_COLOR.bad, STATUS_COLOR.warn, STATUS_COLOR.ok }
        for i, b in ipairs(ui.mood) do
            LightSegment(b, mood == i and moodColor[i] or nil)
        end
    end
    UpdatePetGlance()
end

----------------------------------------------------------------------
-- Options tab
----------------------------------------------------------------------

local function Section(parent, label, y, width)
    local t = Text(parent, "GameFontNormal", C.green)
    t:SetPoint("TOPLEFT", 0, y)
    t:SetText(label)
    local line = parent:CreateTexture(nil, "BORDER")
    line:SetPoint("LEFT", t, "RIGHT", 8, 0)
    line:SetPoint("TOPRIGHT", parent, "TOPRIGHT", 0, y - 8)
    line:SetHeight(1)
    line:SetColorTexture(unpack(C.cardBorder))
    return y - 22, t, line
end

local toggles = {}
local steppers = {}

local function NewToggle(parent, width)
    local b = CreateFrame("Button", nil, parent)
    b:SetSize(width or INNER, 24)
    b.hover = b:CreateTexture(nil, "BACKGROUND")
    b.hover:SetAllPoints()
    b.hover:SetColorTexture(1, 1, 1, 0.04)
    b.hover:Hide()
    b.ring = b:CreateTexture(nil, "ARTWORK")
    b.ring:SetTexture(SHAPES .. "RingThin")
    b.ring:SetVertexColor(unpack(C.green))
    b.ring:SetSize(16, 16)
    b.ring:SetPoint("LEFT", 4, 0)
    b.fill = b:CreateTexture(nil, "OVERLAY")
    b.fill:SetTexture(SHAPES .. "Disc")
    b.fill:SetVertexColor(unpack(C.green))
    b.fill:SetSize(8, 8)
    b.fill:SetPoint("CENTER", b.ring, "CENTER")
    b.text = Text(b, "GameFontHighlightSmall", C.text)
    b.text:SetPoint("LEFT", b.ring, "RIGHT", 9, 0)
    b.text:SetPoint("RIGHT", b, "RIGHT", -4, 0)
    b:SetScript("OnClick", function(self)
        self.set(not self.get())
        ns.RefreshControls()
        ns.RequestRefresh()
    end)
    b:SetScript("OnEnter", function(self) self.hover:Show() end)
    b:SetScript("OnLeave", function(self) self.hover:Hide() end)
    toggles[#toggles + 1] = b
    return b
end

local function Toggle(parent, y, label, get, set, width)
    local b = NewToggle(parent, width)
    b:SetPoint("TOPLEFT", 0, y)
    b.text:SetText(label)
    b.get, b.set = get, set
    return y - 26, b
end

-- A row with a label, an optional extra button, and - value + buttons.
local function Stepper(parent, y, label, getText, onStep, width, extra)
    local box = Box(parent, C.card, C.cardBorder)
    box:SetPoint("TOPLEFT", 0, y)
    box:SetSize(width or INNER, 30)
    local text = Text(box, "GameFontHighlightSmall", C.text)
    text:SetPoint("LEFT", 8, 0)
    text:SetText(label)
    local plus = FlatButton(box, 22, 20, "+")
    plus:SetPoint("RIGHT", -5, 0)
    local value = Text(box, "GameFontNormal", C.green)
    value:SetWidth(48)
    value:SetJustifyH("CENTER")
    value:SetPoint("RIGHT", plus, "LEFT", -2, 0)
    local minus = FlatButton(box, 22, 20, "-")
    minus:SetPoint("RIGHT", value, "LEFT", -2, 0)
    local function Step(delta)
        onStep(delta)
        ns.RefreshControls()
        ns.RequestRefresh()
    end
    plus:SetScript("OnClick", function() Step(1) end)
    minus:SetScript("OnClick", function() Step(-1) end)
    if extra then
        local b = FlatButton(box, 58, 20, extra.label)
        b:SetPoint("RIGHT", minus, "LEFT", -8, 0)
        b:SetScript("OnClick", extra.onClick)
    end
    steppers[#steppers + 1] = { value = value, get = getText }
    return y - 34, box
end

function ns.RefreshControls()
    for _, b in ipairs(toggles) do
        if b.get then
            b.fill:SetShown(b.get() and true or false)
        end
    end
    for _, st in ipairs(steppers) do
        st.value:SetText(st.get())
    end
    RefreshSelectors()
end

local function VolumeText()
    return ns.db.volume .. " %"
end

local function StepVolume(dir)
    ns.db.volume = math.min(100, math.max(0, ns.db.volume + dir * 10))
end

local function MinimapShown()
    return not (ns.db.minimap and ns.db.minimap.hide)
end

local function SetMinimapShown(v)
    if ns.SetMinimapButtonShown then
        ns.SetMinimapButtonShown(v)
    end
end

local TEST_SOUND = { label = L["OPT_VOLUME_TEST"], onClick = function() ns.PlayAlert(true) end }

-- Check toggles change with the class and specialization.
local checkToggles = {}

local function LayoutOptions()
    local o = ui.optChild
    if not o then
        return
    end
    local y = ui.optChecksY
    local checks = ns.ActiveChecks()
    for i, check in ipairs(checks) do
        local b = checkToggles[i]
        if not b then
            b = NewToggle(o)
            checkToggles[i] = b
        end
        b:ClearAllPoints()
        b:SetPoint("TOPLEFT", 0, y)
        local key = check.key
        b.text:SetText(ns.CheckLabel(key))
        b.get = function() return ns.CheckEnabled(check) end
        b.set = function(v) ns.db.checks[key] = v end
        b:Show()
        y = y - 26
    end
    for i = #checks + 1, #checkToggles do
        checkToggles[i]:Hide()
        checkToggles[i].get = nil
    end

    -- The rest follows the check list.
    y = y - 6
    ui.optRest:ClearAllPoints()
    ui.optRest:SetPoint("TOPLEFT", 0, y)
    local hunter = ns.IsHunterMode()
    for _, w in ipairs(ui.hunterOnly) do
        w:SetShown(hunter)
    end
    local ry = 0
    for _, item in ipairs(ui.restItems) do
        if item.widget:IsShown() then
            item.widget:ClearAllPoints()
            item.widget:SetPoint("TOPLEFT", 0, ry)
            if item.right then
                item.right:ClearAllPoints()
                item.right:SetPoint("TOPRIGHT", ui.optRest, "TOPRIGHT", 0, ry)
            end
            ry = ry - item.height
        end
    end
    ui.optRest:SetHeight(-ry + 4)
    o:SetHeight(-y - ry + 12)
    ns.RefreshControls()
end

local function BuildOptions(parent)
    local scroll = CreateFrame("ScrollFrame", nil, parent)
    scroll:SetAllPoints()
    scroll:EnableMouseWheel(true)
    local o = CreateFrame("Frame", nil, scroll)
    o:SetSize(INNER, 10)
    scroll:SetScrollChild(o)
    scroll:SetScript("OnMouseWheel", function(self, delta)
        local max = math.max(0, o:GetHeight() - self:GetHeight())
        self:SetVerticalScroll(math.max(0, math.min(max, self:GetVerticalScroll() - delta * 40)))
    end)
    ui.optScroll, ui.optChild = scroll, o

    local y = Section(o, L["OPT_CLASS"], 0)
    local sel = Selector(o, INNER - 4)
    sel:SetPoint("TOPLEFT", 0, y)
    y = y - 28
    local hint = Text(o, "GameFontHighlightSmall", C.muted, INNER - 4)
    hint:SetPoint("TOPLEFT", 0, y)
    hint:SetText(L["CHOOSE_HINT"])
    y = y - math.max(40, math.ceil(hint:GetStringHeight() or 0)) - 10

    y = Section(o, L["OPT_CHECKS"], y)
    ui.optChecksY = y

    -- Everything below the check list moves with it.
    local rest = CreateFrame("Frame", nil, o)
    rest:SetSize(INNER, 10)
    ui.optRest = rest
    ui.restItems, ui.hunterOnly = {}, {}
    local function Add(widget, height, hunterOnly, right)
        ui.restItems[#ui.restItems + 1] = { widget = widget, height = height, right = right }
        if hunterOnly then
            ui.hunterOnly[#ui.hunterOnly + 1] = widget
        end
    end

    local secHolder = CreateFrame("Frame", nil, rest)
    secHolder:SetSize(INNER, 22)
    Section(secHolder, L["OPT_BEHAVIOUR"], 0)
    Add(secHolder, 22)

    local labels = {
        aspectContext = "OPT_ASPECT_CONTEXT", markElite = "OPT_MARK_ELITE", groupBuffs = "OPT_GROUP_BUFFS",
        sound = "OPT_SOUND", chat = "OPT_CHAT", locked = "OPT_LOCK",
    }
    for _, opt in ipairs({ "aspectContext", "markElite", "groupBuffs", "sound", "chat", "locked" }) do
        local _, b = Toggle(rest, 0, L[labels[opt]], function() return ns.db[opt] end, function(v) ns.db[opt] = v end)
        Add(b, 26, opt == "markElite")
    end
    local _, mm = Toggle(rest, 0, L["MINIMAP_SHOW"], MinimapShown, SetMinimapShown)
    Add(mm, 26)

    local _, vol = Stepper(rest, 0, L["OPT_VOLUME"], VolumeText, StepVolume, nil, TEST_SOUND)
    Add(vol, 34)
    local _, ammo = Stepper(rest, 0, L["OPT_AMMO_LIMIT"], function() return tostring(ns.db.ammoLimit) end,
        function(dir) ns.db.ammoLimit = math.min(2000, math.max(50, ns.db.ammoLimit + dir * 50)) end)
    Add(ammo, 34, true)

    local half = (INNER - 8) / 2
    local test = FlatButton(rest, half, 26, L["OPT_TEST"])
    test:SetScript("OnClick", function() ns.ForceShow(10) end)
    local reset = FlatButton(rest, half, 26, L["OPT_RESET"])
    reset:SetScript("OnClick", function()
        ns.ResetPositions()
        ns.Print(L["RESET_DONE"])
    end)
    Add(test, 32, false, reset)

    LayoutOptions()
end

----------------------------------------------------------------------
-- Window
----------------------------------------------------------------------

local function BuildWindow()
    frame = CreateFrame("Frame", "HunterReadyFrame", UIParent, "BackdropTemplate")
    Paint(frame, C.bg, C.border)
    ns.ThemeDecorate(frame)
    frame:SetSize(WIDTH, HEIGHT)
    frame:SetFrameStrata("HIGH")
    frame:SetClampedToScreen(true)
    frame:SetMovable(true)
    frame:EnableMouse(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", frame.StartMoving)
    frame:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        SavePoint(self, "position")
    end)
    RestorePoint(frame, "position", { "CENTER", UIParent, "CENTER", 0, 0 })
    tinsert(UISpecialFrames, "HunterReadyFrame")
    frame:Hide()

    BuildHeader()

    ui.status = CreateFrame("Frame", nil, frame)
    ui.status:SetPoint("TOPLEFT", PAD + 2, -HEADER - 10)
    ui.status:SetPoint("BOTTOMRIGHT", -PAD - 2, PAD + 4)
    BuildStatus(ui.status)

    ui.pets = CreateFrame("Frame", nil, frame)
    ui.pets:SetPoint("TOPLEFT", PAD + 2, -HEADER - 14)
    ui.pets:SetPoint("BOTTOMRIGHT", -PAD - 2, PAD + 4)
    BuildPets(ui.pets)
    ui.pets:Hide()

    ui.options = CreateFrame("Frame", nil, frame)
    ui.options:SetPoint("TOPLEFT", PAD + 2, -HEADER - 14)
    ui.options:SetPoint("BOTTOMRIGHT", -PAD - 2, PAD + 4)
    BuildOptions(ui.options)

    LayoutTiles()
    frame:SetScript("OnShow", function()
        if ns.RedrawFonts then
            ns.RedrawFonts()
        end
        ns.RequestRefresh()
    end)
    frame:SetScript("OnHide", CloseMenu)
end

-- Class or specialization changed (by hand, talents or login).
function ns.OnClassChanged()
    if frame then
        LayoutTabs()
        LayoutTiles()
        LayoutOptions()
        if frame:IsShown() then
            ShowTab(ns.db.tab or "status")
        end
    end
    RefreshSelectors()
end

function ns.UpdateWindow()
    RefreshSelectors()
    if not frame or not frame:IsShown() then
        return
    end
    ns.RefreshControls()
    if ns.db.tab == "pets" then
        ns.UpdatePets()
        return
    end
    if ns.db.tab ~= "options" then
        ui.status:Show()
    end
    UpdateStatus()
end

function ns.ToggleWindow()
    if not frame then
        BuildWindow()
    end
    if frame:IsShown() then
        frame:Hide()
        return
    end
    frame:Show()
    local tab = ns.db.tab
    ShowTab((tab == "options" or tab == "pets") and tab or "status")
end

function ns.ResetPositions()
    ns.db.position = nil
    ns.db.panelPosition = nil
    if frame then
        RestorePoint(frame, "position", { "CENTER", UIParent, "CENTER", 0, 0 })
    end
    if panel and not InCombatLockdown() then
        RestorePoint(panel, "panelPosition", { "TOP", UIParent, "TOP", 0, -170 })
    end
end

----------------------------------------------------------------------
-- Panel in the game's Options > AddOns
----------------------------------------------------------------------

local settingsCategory

function ns.RegisterSettings()
    if settingsCategory ~= nil or not (Settings and Settings.RegisterCanvasLayoutCategory) then
        return
    end
    local width = 420
    local p = CreateFrame("Frame")
    p.name = L["TITLE"]

    local logo = p:CreateTexture(nil, "ARTWORK")
    logo:SetSize(48, 48)
    logo:SetPoint("TOPLEFT", 16, -16)
    logo:SetTexture(LOGO)
    local title = Text(p, "GameFontNormalLarge", C.green)
    title:SetPoint("TOPLEFT", logo, "TOPRIGHT", 10, -6)
    title:SetText(L["TITLE"])
    local sub = Text(p, "GameFontHighlightSmall", C.muted)
    sub:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -4)
    sub:SetText(L["SUBTITLE"])

    local body = CreateFrame("Frame", nil, p)
    body:SetPoint("TOPLEFT", 16, -84)
    body:SetSize(width, 300)

    local y = Section(body, L["OPT_CLASS"], 0)
    local sel = Selector(body, width)
    sel:SetPoint("TOPLEFT", 0, y)
    y = y - 30
    local hint0 = Text(body, "GameFontHighlightSmall", C.muted, width)
    hint0:SetPoint("TOPLEFT", 0, y)
    hint0:SetText(L["CHOOSE_HINT"])
    y = y - math.max(28, math.ceil(hint0:GetStringHeight() or 0)) - 10

    y = Section(body, L["OPT_SOUND_SECTION"], y)
    y = Toggle(body, y, L["OPT_SOUND"], function() return ns.db.sound end, function(v) ns.db.sound = v end, width)
    y = Stepper(body, y, L["OPT_VOLUME"], VolumeText, StepVolume, width, TEST_SOUND)
    y = Toggle(body, y, L["MINIMAP_SHOW"], MinimapShown, SetMinimapShown, width)
    local hint = Text(body, "GameFontHighlightSmall", C.muted, width)
    hint:SetPoint("TOPLEFT", 0, y - 2)
    hint:SetText(L["OPT_VOLUME_HINT"])

    local open = FlatButton(body, 180, 26, L["SETTINGS_OPEN"])
    open:SetPoint("TOPLEFT", 0, y - 40)
    open:SetScript("OnClick", function()
        if not (frame and frame:IsShown()) then
            ns.ToggleWindow()
        end
    end)

    p:SetScript("OnShow", function()
        ns.RefreshControls()
        if ns.RedrawFonts then
            ns.RedrawFonts()
        end
    end)
    p:SetScript("OnHide", CloseMenu)

    local category = Settings.RegisterCanvasLayoutCategory(p, L["TITLE"])
    Settings.RegisterAddOnCategory(category)
    settingsCategory = category
    if ns.SetSettingsCategory then
        ns.SetSettingsCategory(category)
    end
    ns.RefreshControls()
end

----------------------------------------------------------------------
-- Built by Core at login
----------------------------------------------------------------------

function ns.BuildPanel()
    if not panel then
        BuildPanel()
    end
end
