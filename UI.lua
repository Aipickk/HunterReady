local _, ns = ...
local L = ns.L

----------------------------------------------------------------------
-- Look
----------------------------------------------------------------------

local WHITE = "Interface\\Buttons\\WHITE8X8"
local LOGO = "Interface\\AddOns\\HunterReady\\Media\\Logo"
ns.OPTIONS = { logo = LOGO, angle = 235, skipPage = true, enabled = function() return ns.isHunter end }
local QUESTION = "Interface\\Icons\\INV_Misc_QuestionMark"

-- Forest palette with the Hunter class green.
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

local function SetSelected(button, on)
    button.selected = on
    button:SetBackdropColor(unpack(on and C.tabOn or C.tabOff))
    button:SetBackdropBorderColor(unpack(on and C.green or C.cardBorder))
    button.label:SetTextColor(unpack(on and C.green or C.muted))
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
-- Reminder panel (out of combat only)
--
-- The fix buttons are secure, so the panel lives inside a holder that a
-- state driver hides during combat. Our own code only shows or hides the
-- panel out of combat.
----------------------------------------------------------------------

local PANEL_WIDTH = 286
local ROW_HEIGHT = 40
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
    row.text:SetText(result.text or "")
    ApplyAction(row.button, result.action)
    ApplyAction(row.button2, result.action2)
    local buttons = (result.action and row.button:GetWidth() + 6 or 0) + (result.action2 and row.button2:GetWidth() + 4 or 0)
    row.text:SetWidth(PANEL_WIDTH - 16 - 52 - buttons - 6)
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

    for i = 1, #ns.CHECK_ORDER do
        CreateRow(i)
    end
end

function ns.UpdatePanel(show, results, problems, forced)
    if not panel or InCombatLockdown() then
        return
    end
    if not show then
        panel:Hide()
        return
    end

    -- Forced (ready check, /chasseur verif): show every check, good ones too.
    local list = {}
    for _, key in ipairs(ns.CHECK_ORDER) do
        local r = results[key]
        if r.status == "bad" or r.status == "warn" or (forced and r.status ~= "off") then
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
            y = y - SetRow(row, L[ns.CHECK_LABEL[r.key]], r) - 4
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
-- Main window: status and options
----------------------------------------------------------------------

local WIDTH, HEIGHT = 380, 630
local PAD = 14
local INNER = WIDTH - PAD * 2
local frame
local ui = {}

local function BuildHeader()
    local head = Box(frame, C.header)
    head:SetPoint("TOPLEFT", 1, -1)
    head:SetPoint("TOPRIGHT", -1, -1)
    head:SetHeight(60)

    local logo = head:CreateTexture(nil, "ARTWORK")
    logo:SetSize(42, 42)
    logo:SetPoint("LEFT", 10, 0)
    logo:SetTexture(LOGO)

    local title = Text(head, "GameFontNormalLarge", C.green)
    title:SetPoint("TOPLEFT", logo, "TOPRIGHT", 10, -4)
    title:SetText(L["TITLE"])

    local sub = Text(head, "GameFontHighlightSmall", C.muted)
    sub:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -4)
    sub:SetText(L["SUBTITLE"])

    local close = CreateFrame("Button", nil, head, "UIPanelCloseButton")
    close:SetPoint("TOPRIGHT", 2, 2)
    close:SetScript("OnClick", function() frame:Hide() end)

    local line = head:CreateTexture(nil, "BORDER")
    line:SetPoint("BOTTOMLEFT")
    line:SetPoint("BOTTOMRIGHT")
    line:SetHeight(1)
    line:SetColorTexture(unpack(C.border))
end

local function ShowTab(name)
    ns.db.tab = name
    SetSelected(ui.tabStatus, name == "status")
    SetSelected(ui.tabPets, name == "pets")
    SetSelected(ui.tabOptions, name == "options")
    ui.status:SetShown(name == "status")
    ui.pets:SetShown(name == "pets")
    ui.options:SetShown(name == "options")
    ns.UpdateWindow()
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
    for k, b in pairs(ui.petContext) do
        SetSelected(b, k == key)
    end
    ns.UpdatePets()
end

local function BuildPets(parent)
    ui.petContext = {}
    local third = (INNER - 12) / 3
    local keys = { "leveling", "dungeon", "pvp" }
    local labels = { L["PETS_LEVELING"], L["PETS_DUNGEON"], L["PETS_PVP"] }
    for i, key in ipairs(keys) do
        local b = FlatButton(parent, third, 22, labels[i])
        b:SetPoint("TOPLEFT", (i - 1) * (third + 6), 0)
        b:SetScript("OnClick", function() SetContext(key) end)
        ui.petContext[key] = b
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
        SetSelected(b, k == context)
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

local function BuildStatus(parent)
    local hint = Text(parent, "GameFontHighlightSmall", C.muted, INNER)
    hint:SetPoint("TOPLEFT", 0, 0)
    hint:SetText(L["STATUS_HINT"])

    ui.cards = {}
    local y = -40
    for i, key in ipairs(ns.CHECK_ORDER) do
        local card = Box(parent, C.card, C.cardBorder)
        card:SetPoint("TOPLEFT", 0, y)
        card:SetSize(INNER, 54)
        card.strip = card:CreateTexture(nil, "ARTWORK")
        card.strip:SetPoint("TOPLEFT", 1, -1)
        card.strip:SetPoint("BOTTOMLEFT", 1, 1)
        card.strip:SetWidth(3)
        card.icon = Icon(card, 34)
        card.icon:SetPoint("LEFT", 10, 0)
        card.title = Text(card, "GameFontNormal", C.green)
        card.title:SetPoint("TOPLEFT", card.icon, "TOPRIGHT", 10, -1)
        card.title:SetText(L[ns.CHECK_LABEL[key]])
        card.text = Text(card, "GameFontHighlightSmall", C.text, INNER - 70)
        card.text:SetPoint("TOPLEFT", card.title, "BOTTOMLEFT", 0, -3)
        ui.cards[key] = card
        y = y - 58
    end

    local test = FlatButton(parent, INNER, 26, L["OPT_TEST"])
    test:SetPoint("TOPLEFT", 0, y - 6)
    test:SetScript("OnClick", function() ns.ForceShow(10) end)
end

local function Section(parent, label, y)
    local t = Text(parent, "GameFontNormal", C.green)
    t:SetPoint("TOPLEFT", 0, y)
    t:SetText(label)
    local line = parent:CreateTexture(nil, "BORDER")
    line:SetPoint("LEFT", t, "RIGHT", 8, 0)
    line:SetPoint("RIGHT", parent, "RIGHT", 0, 0)
    line:SetHeight(1)
    line:SetColorTexture(unpack(C.cardBorder))
    return y - 22
end

local toggles = {}
local steppers = {}

local function Toggle(parent, y, label, get, set, width)
    local b = CreateFrame("Button", nil, parent, "BackdropTemplate")
    b:SetPoint("TOPLEFT", 0, y)
    b:SetSize(width or INNER, 24)
    Paint(b, C.card, C.cardBorder)
    b.box = Box(b, C.tabOff, C.border)
    b.box:SetSize(14, 14)
    b.box:SetPoint("LEFT", 6, 0)
    b.fill = b.box:CreateTexture(nil, "ARTWORK")
    b.fill:SetPoint("TOPLEFT", 3, -3)
    b.fill:SetPoint("BOTTOMRIGHT", -3, 3)
    b.fill:SetColorTexture(unpack(C.green))
    b.text = Text(b, "GameFontHighlightSmall", C.text)
    b.text:SetPoint("LEFT", b.box, "RIGHT", 8, 0)
    b.text:SetText(label)
    b.get = get
    b:SetScript("OnClick", function(self)
        set(not self.get())
        ns.RefreshControls()
        ns.RequestRefresh()
    end)
    b:SetScript("OnEnter", function(self) self:SetBackdropColor(unpack(C.tabOn)) end)
    b:SetScript("OnLeave", function(self) self:SetBackdropColor(unpack(C.card)) end)
    toggles[#toggles + 1] = b
    return y - 26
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
    return y - 34
end

function ns.RefreshControls()
    for _, b in ipairs(toggles) do
        b.fill:SetShown(b.get() and true or false)
    end
    for _, st in ipairs(steppers) do
        st.value:SetText(st.get())
    end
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

local function BuildOptions(parent)
    local y = Section(parent, L["OPT_CHECKS"], 0)
    for _, key in ipairs(ns.CHECK_ORDER) do
        y = Toggle(parent, y, L[ns.CHECK_LABEL[key]],
            function() return ns.db.checks[key] end,
            function(v) ns.db.checks[key] = v end)
    end

    y = Section(parent, L["OPT_BEHAVIOUR"], y - 6)
    for _, opt in ipairs({ "aspectContext", "markElite", "sound", "chat", "locked" }) do
        local label = ({ aspectContext = "OPT_ASPECT_CONTEXT", markElite = "OPT_MARK_ELITE", sound = "OPT_SOUND",
            chat = "OPT_CHAT", locked = "OPT_LOCK" })[opt]
        y = Toggle(parent, y, L[label], function() return ns.db[opt] end, function(v) ns.db[opt] = v end)
    end
    y = Toggle(parent, y, L["MINIMAP_SHOW"], MinimapShown, SetMinimapShown)

    y = Stepper(parent, y - 4, L["OPT_VOLUME"], VolumeText, StepVolume, nil, TEST_SOUND)
    y = Stepper(parent, y, L["OPT_AMMO_LIMIT"], function() return tostring(ns.db.ammoLimit) end,
        function(dir) ns.db.ammoLimit = math.min(2000, math.max(50, ns.db.ammoLimit + dir * 50)) end)
    y = y - 4

    local half = (INNER - 8) / 2
    local test = FlatButton(parent, half, 26, L["OPT_TEST"])
    test:SetPoint("TOPLEFT", 0, y)
    test:SetScript("OnClick", function() ns.ForceShow(10) end)
    local reset = FlatButton(parent, half, 26, L["OPT_RESET"])
    reset:SetPoint("TOPRIGHT", parent, "TOPRIGHT", 0, y)
    reset:SetScript("OnClick", function()
        ns.ResetPositions()
        ns.Print(L["RESET_DONE"])
    end)
end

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

    local third = (INNER - 12) / 3
    ui.tabStatus = FlatButton(frame, third, 26, L["TAB_STATUS"])
    ui.tabStatus:SetPoint("TOPLEFT", PAD, -72)
    ui.tabStatus:SetScript("OnClick", function() ShowTab("status") end)
    ui.tabPets = FlatButton(frame, third, 26, L["TAB_PETS"])
    ui.tabPets:SetPoint("TOP", frame, "TOP", 0, -72)
    ui.tabPets:SetScript("OnClick", function() ShowTab("pets") end)
    ui.tabOptions = FlatButton(frame, third, 26, L["TAB_OPTIONS"])
    ui.tabOptions:SetPoint("TOPRIGHT", -PAD, -72)
    ui.tabOptions:SetScript("OnClick", function() ShowTab("options") end)

    ui.status = CreateFrame("Frame", nil, frame)
    ui.status:SetPoint("TOPLEFT", PAD, -110)
    ui.status:SetPoint("BOTTOMRIGHT", -PAD, PAD)
    BuildStatus(ui.status)

    ui.pets = CreateFrame("Frame", nil, frame)
    ui.pets:SetPoint("TOPLEFT", PAD, -110)
    ui.pets:SetPoint("BOTTOMRIGHT", -PAD, PAD)
    BuildPets(ui.pets)
    ui.pets:Hide()

    ui.options = CreateFrame("Frame", nil, frame)
    ui.options:SetPoint("TOPLEFT", PAD, -110)
    ui.options:SetPoint("BOTTOMRIGHT", -PAD, PAD)
    BuildOptions(ui.options)

    ui.notHunter = Text(frame, "GameFontHighlight", C.muted, INNER)
    ui.notHunter:SetPoint("TOPLEFT", PAD, -116)
    ui.notHunter:SetText(L["NOT_HUNTER"])

    frame:SetScript("OnShow", function() ns.RequestRefresh() end)
end

function ns.UpdateWindow()
    if not frame or not frame:IsShown() then
        return
    end
    ns.RefreshControls()

    local hunter = ns.isHunter
    ui.notHunter:SetShown(not hunter)
    if not hunter then
        ui.status:Hide()
        ui.pets:Hide()
        return
    end
    if ns.db.tab == "pets" then
        ns.UpdatePets()
        return
    end
    if ns.db.tab ~= "options" then
        ui.status:Show()
    end
    local results = ns.results or {}
    for _, key in ipairs(ns.CHECK_ORDER) do
        local card, r = ui.cards[key], results[key] or { status = "off" }
        local color = STATUS_COLOR[r.status] or STATUS_COLOR.unknown
        card.strip:SetColorTexture(color[1], color[2], color[3], 1)
        card.icon.texture:SetTexture(r.icon or QUESTION)
        card.icon.texture:SetDesaturated(r.status == "off")
        local text = r.text
        if not ns.db.checks[key] then
            text = L["DISABLED"]
        elseif not text then
            text = L["NOT_YET"]
        end
        card.text:SetText(text)
        card.text:SetTextColor(unpack(r.status == "off" and C.muted or C.text))
    end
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
    body:SetSize(width, 200)

    local y = Section(body, L["OPT_SOUND_SECTION"], 0)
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

    p:SetScript("OnShow", function() ns.RefreshControls() end)

    local category = Settings.RegisterCanvasLayoutCategory(p, L["TITLE"])
    Settings.RegisterAddOnCategory(category)
    settingsCategory = category
    if ns.SetSettingsCategory then
        ns.SetSettingsCategory(category)
    end
end

----------------------------------------------------------------------
-- Built by Core once we know the character is a Hunter
----------------------------------------------------------------------

function ns.BuildPanel()
    if not panel then
        BuildPanel()
    end
end
