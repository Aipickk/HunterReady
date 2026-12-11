local addonName, ns = ...
local L = ns.L

----------------------------------------------------------------------
-- Hunter spells (kept from Hunter Ready 1.x, Forever ranks added).
-- Names come from the game client.
----------------------------------------------------------------------

ns.SPELLS = {
    hawk     = { 13165, 14318, 14319, 14320, 14321, 14322, 25296 },
    monkey   = { 13163 },
    cheetah  = { 5118 },
    pack     = { 13159 },
    wild     = { 20043, 20190 },
    beast    = { 13161, 1299445, 1299446, 1299447 },
    mark     = { 1130, 14323, 14324, 14325 },
    trueshot = { 1299346, 1299348, 19506, 20905, 20906 },
    mend     = { 136, 3111, 3661, 3662, 13542, 13543, 13544 },
    callPet  = { 883 },
    revive   = { 982 },
    feed     = { 6991 },
    feeding  = { 1539 },
}

local AMMO_SLOT = INVSLOT_AMMO or 0
local RANGED_SLOT = INVSLOT_RANGED or 18
local WEAPON_CLASS, PROJECTILE_CLASS, ARMOR_CLASS = 2, 6, 4
-- Weapon subclass -> projectile subclass it fires.
local AMMO_FOR_WEAPON = { [2] = 2, [18] = 2, [3] = 3 }

-- Settings shared by every character of the account (HunterReadyDB, the
-- same saved variable as Hunter Ready 1.x, so nothing is lost).
local DEFAULTS = {
    checks = {},
    ammoLimit = 200,
    petHealthLimit = 70,
    sound = true,
    volume = 70,
    chat = false,
    markElite = true,
    aspectContext = true,
    groupBuffs = true,
    locked = false,
    collapsed = false,
}

----------------------------------------------------------------------
-- Small helpers
----------------------------------------------------------------------

local function IsSecret(v)
    return issecretvalue ~= nil and v ~= nil and issecretvalue(v) or false
end
ns.IsSecret = IsSecret

-- Calls an API that may not exist on this client; never throws.
local function Try(fn, ...)
    if type(fn) ~= "function" then
        return nil
    end
    local results = { pcall(fn, ...) }
    if not results[1] then
        return nil
    end
    return select(2, unpack(results))
end
ns.Try = Try

function ns.SpellName(id)
    local name = C_Spell and Try(C_Spell.GetSpellName, id)
    if not name and GetSpellInfo then
        name = Try(GetSpellInfo, id)
    end
    return name
end

function ns.SpellIcon(id)
    local icon = C_Spell and Try(C_Spell.GetSpellTexture, id)
    if not icon and GetSpellTexture then
        icon = Try(GetSpellTexture, id)
    end
    return icon
end

local function KnowsAny(ids)
    if not ids then
        return false
    end
    for _, id in ipairs(ids) do
        if Try(IsPlayerSpell, id) or Try(IsSpellKnown, id) or Try(IsSpellKnownOrOverridesKnown, id) then
            return true
        end
    end
    return false
end
ns.KnowsAny = KnowsAny

local function Print(msg)
    DEFAULT_CHAT_FRAME:AddMessage("|cffa8d672" .. L["TITLE"] .. "|r : " .. msg)
end
ns.Print = Print

local function CopyDefaults(src, dst)
    for k, v in pairs(src) do
        if type(v) == "table" then
            dst[k] = type(dst[k]) == "table" and dst[k] or {}
            CopyDefaults(v, dst[k])
        elseif dst[k] == nil then
            dst[k] = v
        end
    end
end

local function Group(key)
    return ns.SPELL_GROUPS[key]
end

local function GroupIds(key)
    local g = ns.SPELL_GROUPS[key]
    return g and g.ids or nil
end

local function GroupKnown(key)
    return KnowsAny(GroupIds(key))
end

-- First group of the list the player knows.
local function FirstKnown(list)
    for _, key in ipairs(list or {}) do
        if GroupKnown(key) then
            return key
        end
    end
    return nil
end

local function GroupName(key)
    local ids = GroupIds(key)
    return ids and ids[1] and ns.SpellName(ids[1]) or nil
end

local function GroupIcon(key)
    local ids = GroupIds(key)
    return ids and ids[1] and ns.SpellIcon(ids[1]) or nil
end
ns.GroupName, ns.GroupIcon, ns.GroupKnown = GroupName, GroupIcon, GroupKnown

local function Minutes(seconds)
    return math.max(1, math.floor(seconds / 60 + 0.5))
end

----------------------------------------------------------------------
-- Item names: asked to the server when the client doesn't know them yet,
-- and tried again every second until they arrive (never stuck on
-- "Loading...").
----------------------------------------------------------------------

local waitingItems = {}
local itemTicker

local function RequestItem(id)
    if C_Item and C_Item.RequestLoadItemDataByID then
        Try(C_Item.RequestLoadItemDataByID, id)
    elseif GetItemInfo then
        Try(GetItemInfo, id)
    end
end

function ns.ItemName(id)
    local name = C_Item and Try(C_Item.GetItemNameByID, id)
    if not name and GetItemInfo then
        name = Try(GetItemInfo, id)
    end
    if name and not IsSecret(name) then
        waitingItems[id] = nil
        return name
    end
    if not waitingItems[id] then
        waitingItems[id] = 0
        RequestItem(id)
    end
    if not itemTicker and C_Timer and C_Timer.NewTicker then
        itemTicker = C_Timer.NewTicker(1, function()
            local left = false
            for itemID, tries in pairs(waitingItems) do
                if tries > 30 then
                    waitingItems[itemID] = nil
                else
                    waitingItems[itemID] = tries + 1
                    RequestItem(itemID)
                    left = true
                end
            end
            if ns.RequestRefresh then
                ns.RequestRefresh()
            end
            if not left and itemTicker then
                itemTicker:Cancel()
                itemTicker = nil
            end
        end)
    end
    return L["LOADING"]
end

function ns.ItemIcon(id)
    return (C_Item and Try(C_Item.GetItemIconByID, id)) or (GetItemIcon and Try(GetItemIcon, id)) or nil
end

local function ItemClass(itemID)
    local getter = (C_Item and C_Item.GetItemInfoInstant) or GetItemInfoInstant
    local _, _, _, _, _, classID, subClassID = Try(getter, itemID)
    return classID, subClassID
end

local function ItemCount(itemID)
    local getter = (C_Item and C_Item.GetItemCount) or GetItemCount
    return Try(getter, itemID) or 0
end

local function ItemsTotal(list)
    local total = 0
    for _, id in ipairs(list or {}) do
        total = total + ItemCount(id)
    end
    return total
end
ns.ItemsTotal = ItemsTotal

-- Best item of the list found in the bags: bag, slot, itemID.
local function BagFind(list)
    if not (C_Container and list) then
        return nil
    end
    local where = {}
    for bag = 0, 4 do
        local slots = Try(C_Container.GetContainerNumSlots, bag) or 0
        for slot = 1, slots do
            local info = Try(C_Container.GetContainerItemInfo, bag, slot)
            local id = info and info.itemID
            if id and not where[id] then
                where[id] = { bag, slot }
            end
        end
    end
    for _, id in ipairs(list) do
        if where[id] then
            return where[id][1], where[id][2], id
        end
    end
    return nil
end
ns.BagFind = BagFind

----------------------------------------------------------------------
-- Class and specialization (detected, or chosen by hand per character)
----------------------------------------------------------------------

function ns.PlayerClass()
    local _, class = UnitClass("player")
    return class
end

function ns.CurrentClass()
    local chosen = ns.charDB and ns.charDB.class
    if chosen and ns.SPECS[chosen] then
        return chosen
    end
    return ns.PlayerClass()
end

-- Points spent in each talent tab, whatever the shape of GetTalentTabInfo.
local function TabPoints(tab)
    local r = { Try(GetTalentTabInfo, tab) }
    if r[1] == nil then
        return nil
    end
    if type(r[1]) == "number" then
        return tonumber(r[5]) -- id, name, description, icon, pointsSpent, ...
    end
    return tonumber(r[3]) -- name, icon, pointsSpent, fileName
end

local function SpecFromTalents(class)
    local specs = ns.SPEC_BY_TAB[class] or ns.SPECS[class]
    if not (specs and GetTalentTabInfo) then
        return nil
    end
    local best, bestPoints = nil, 0
    for tab = 1, 3 do
        local points = TabPoints(tab)
        if points and not IsSecret(points) and points > bestPoints then
            best, bestPoints = specs[tab], points
        end
    end
    return best
end

-- Signature spells when the talents can't be read.
local SPEC_SPELLS = {
    { "PRIEST", "SHADOWFORM", "shadow" },
    { "DRUID", "MOONKIN", "balance" },
    { "WARLOCK", "SOUL_LINK", "demonology" },
    { "MAGE", "ICE_BARRIER", "frost" },
    { "PALADIN", "OATH", "holy" },
    { "SHAMAN", "WATER_SHIELD", "restoration" },
}

function ns.DetectSpec(class)
    class = class or ns.PlayerClass()
    if class ~= ns.PlayerClass() then
        return ns.SPECS[class] and ns.SPECS[class][1]
    end
    local spec = SpecFromTalents(class)
    if not spec then
        for _, row in ipairs(SPEC_SPELLS) do
            if row[1] == class and GroupKnown(row[2]) then
                spec = row[3]
            end
        end
    end
    return spec or (ns.SPECS[class] and ns.SPECS[class][1])
end

function ns.CurrentSpec()
    local class = ns.CurrentClass()
    local chosen = ns.charDB and ns.charDB.spec
    if chosen then
        for _, s in ipairs(ns.SPECS[class] or {}) do
            if s == chosen then
                return chosen
            end
        end
    end
    return ns.DetectSpec(class)
end

function ns.IsAutoClass()
    return not (ns.charDB and ns.charDB.class)
end

function ns.IsAutoSpec()
    return not (ns.charDB and ns.charDB.spec)
end

-- nil = automatic.
function ns.SetClass(class)
    ns.charDB.class = class
    ns.charDB.spec = nil
    ns.lastProblemsReset = true
    if ns.OnClassChanged then
        ns.OnClassChanged()
    end
    ns.RequestRefresh()
end

function ns.SetSpec(spec)
    ns.charDB.spec = spec
    if ns.OnClassChanged then
        ns.OnClassChanged()
    end
    ns.RequestRefresh()
end

function ns.IsHunterMode()
    return ns.CurrentClass() == "HUNTER"
end

----------------------------------------------------------------------
-- Auras
----------------------------------------------------------------------

local function GetAura(unit, index, filter)
    if C_UnitAuras and C_UnitAuras.GetAuraDataByIndex then
        return Try(C_UnitAuras.GetAuraDataByIndex, unit, index, filter)
    end
    if UnitAura then
        local name, _, _, _, duration, expirationTime, source, _, _, spellId = Try(UnitAura, unit, index, filter)
        if name then
            return { name = name, spellId = spellId, duration = duration, expirationTime = expirationTime, sourceUnit = source }
        end
    end
    return nil
end

-- Returns the matching group key, false when none is found,
-- or "secret" when the game hides the aura data.
function ns.FindAura(unit, groups, filter)
    local byId, byName = {}, {}
    for key, ids in pairs(groups) do
        for _, id in ipairs(ids) do
            byId[id] = key
        end
        local name = ns.SpellName(ids[1])
        if name then
            byName[name] = key
        end
    end
    for i = 1, 40 do
        local aura = GetAura(unit, i, filter)
        if not aura then
            break
        end
        if IsSecret(aura.spellId) or IsSecret(aura.name) then
            return "secret"
        end
        local key = byId[aura.spellId] or byName[aura.name]
        if key then
            return key, aura
        end
    end
    return false
end

-- Same, for a list of SPELL_GROUPS keys. mine: only auras cast by the player.
local function FindGroupAura(unit, keys, mine, filter)
    local groups = {}
    for _, key in ipairs(keys) do
        local ids = GroupIds(key)
        if ids and #ids > 0 then
            groups[key] = ids
        end
    end
    if not mine then
        return ns.FindAura(unit, groups, filter or "HELPFUL")
    end
    local byId, byName = {}, {}
    for key, ids in pairs(groups) do
        for _, id in ipairs(ids) do
            byId[id] = key
        end
        local name = ns.SpellName(ids[1])
        if name then
            byName[name] = key
        end
    end
    for i = 1, 40 do
        local aura = GetAura(unit, i, filter or "HELPFUL")
        if not aura then
            break
        end
        if IsSecret(aura.spellId) or IsSecret(aura.name) then
            return "secret"
        end
        local key = byId[aura.spellId] or byName[aura.name]
        if key then
            local source = aura.sourceUnit
            if source == nil or IsSecret(source) or source == "player" or UnitIsUnit and Try(UnitIsUnit, source, "player") then
                return key, aura
            end
        end
    end
    return false
end

-- Seconds left on an aura, or nil when it has no end.
local function AuraLeft(aura)
    local expires = aura and aura.expirationTime
    if not expires or IsSecret(expires) or expires == 0 then
        return nil
    end
    return expires - GetTime()
end

-- A long buff that is about to end deserves a reminder too.
local function Expiring(aura)
    local left = AuraLeft(aura)
    local duration = aura and aura.duration
    if not left or not duration or IsSecret(duration) or duration < 300 then
        return nil
    end
    if left < math.min(180, duration * 0.1) then
        return left
    end
    return nil
end

----------------------------------------------------------------------
-- Group members in range (pets can't receive buffs in Forever)
----------------------------------------------------------------------

local function UnitUsable(unit)
    if not Try(UnitExists, unit) then
        return false
    end
    if Try(UnitIsDeadOrGhost, unit) == true or Try(UnitIsConnected, unit) == false then
        return false
    end
    if unit ~= "player" then
        local inRange, checked = Try(UnitInRange, unit)
        if IsSecret(inRange) then
            return false
        end
        if checked and not inRange then
            return false
        end
        if Try(UnitIsVisible, unit) == false then
            return false
        end
    end
    return true
end

function ns.GroupUnits()
    local units = { "player" }
    if not ns.db.groupBuffs then
        return units
    end
    if IsInRaid and IsInRaid() then
        for i = 1, (GetNumGroupMembers and GetNumGroupMembers() or 0) do
            local u = "raid" .. i
            if not Try(UnitIsUnit, u, "player") and UnitUsable(u) then
                units[#units + 1] = u
            end
        end
    elseif IsInGroup and IsInGroup() then
        for i = 1, 4 do
            local u = "party" .. i
            if UnitUsable(u) then
                units[#units + 1] = u
            end
        end
    end
    return units
end

local function InGroup()
    return (IsInGroup and IsInGroup()) or (IsInRaid and IsInRaid()) or false
end

local function ShortName(unit)
    local name = Try(UnitName, unit)
    if not name or IsSecret(name) then
        return "?"
    end
    return name
end

----------------------------------------------------------------------
-- Pet
----------------------------------------------------------------------

local function PetExists()
    return UnitExists("pet") and true or false
end
ns.PetExists = PetExists

local function IsHunterPet()
    if not HasPetUI then
        return true
    end
    local hasUI, isHunterPet = Try(HasPetUI)
    if hasUI == nil then
        return true
    end
    return hasUI and isHunterPet and true or false
end

-- Returns 1 (unhappy), 2 (content), 3 (happy) or nil.
function ns.GetHappiness()
    local fn = (C_PetInfo and C_PetInfo.GetPetHappiness) or GetPetHappiness
    local a, b = Try(fn)
    if type(a) == "table" then
        a = a.happiness or a.level or a.state or a[1]
    end
    if IsSecret(a) or type(a) ~= "number" then
        return nil
    end
    if a >= 1 and a <= 3 then
        return a, b
    end
    return nil
end

function ns.FindPetFood()
    if not (C_PetInfo and C_PetInfo.CanPetEatItem and C_Container) then
        return nil
    end
    for bag = 0, 4 do
        local slots = Try(C_Container.GetContainerNumSlots, bag) or 0
        for slot = 1, slots do
            local info = Try(C_Container.GetContainerItemInfo, bag, slot)
            local itemID = info and info.itemID
            if itemID and Try(C_PetInfo.CanPetEatItem, itemID) then
                return bag, slot, itemID
            end
        end
    end
    return nil
end

----------------------------------------------------------------------
-- Ammo
----------------------------------------------------------------------

-- Returns state, count, bag, slot. State: "noweapon", "none", "ok", "skip".
function ns.GetAmmo()
    local weapon = Try(GetInventoryItemID, "player", RANGED_SLOT)
    if not weapon then
        return "noweapon"
    end
    local classID, subClassID = ItemClass(weapon)
    local wanted = classID == WEAPON_CLASS and AMMO_FOR_WEAPON[subClassID]
    if classID and not wanted then
        return "skip" -- thrown weapon or wand: no ammo needed
    end

    local equipped = Try(GetInventoryItemID, "player", AMMO_SLOT)
    if equipped then
        local count = math.max(Try(GetInventoryItemCount, "player", AMMO_SLOT) or 0, ItemCount(equipped))
        return "ok", count
    end

    -- Nothing in the ammo slot: look for usable ammo in the bags.
    local total, bestBag, bestSlot = 0, nil, nil
    if C_Container then
        for bag = 0, 4 do
            local slots = Try(C_Container.GetContainerNumSlots, bag) or 0
            for slot = 1, slots do
                local info = Try(C_Container.GetContainerItemInfo, bag, slot)
                if info and info.itemID then
                    local c, s = ItemClass(info.itemID)
                    if c == PROJECTILE_CLASS and (not wanted or s == wanted) then
                        total = total + (info.stackCount or 1)
                        bestBag, bestSlot = bestBag or bag, bestSlot or slot
                    end
                end
            end
        end
    end
    return "none", total, bestBag, bestSlot
end

----------------------------------------------------------------------
-- Temporary weapon enchants (poisons, imbues, stones, oils)
--
-- In Forever a weapon can carry a poison or an imbue and a stone or oil at
-- the same time, so the enchant lines of the weapon's tooltip are read
-- (they end with a duration such as "(30 min)"), with the game's
-- GetWeaponEnchantInfo as a fallback.
----------------------------------------------------------------------

local TIME_WORDS = {
    min = 60, mins = 60, minute = 60, minutes = 60, m = 60,
    sec = 1, secs = 1, s = 1, seconde = 1, secondes = 1, second = 1, seconds = 1,
    h = 3600, hr = 3600, hrs = 3600, hour = 3600, hours = 3600, heure = 3600, heures = 3600,
}

local scanTip

local function TooltipLines(slot)
    local lines = {}
    if C_TooltipInfo and C_TooltipInfo.GetInventoryItem then
        local data = Try(C_TooltipInfo.GetInventoryItem, "player", slot)
        if data and data.lines then
            for _, line in ipairs(data.lines) do
                local text = line.leftText
                if text and not IsSecret(text) then
                    lines[#lines + 1] = text
                end
            end
            return lines
        end
    end
    if not scanTip then
        scanTip = CreateFrame("GameTooltip", addonName .. "ScanTip", nil, "GameTooltipTemplate")
    end
    scanTip:SetOwner(WorldFrame, "ANCHOR_NONE")
    scanTip:ClearLines()
    if not Try(scanTip.SetInventoryItem, scanTip, "player", slot) then
        return lines
    end
    for i = 1, scanTip:NumLines() or 0 do
        local fs = _G[addonName .. "ScanTipTextLeft" .. i]
        local text = fs and fs:GetText()
        if text and not IsSecret(text) then
            lines[#lines + 1] = text
        end
    end
    scanTip:Hide()
    return lines
end

-- Temporary enchant lines: { text, seconds }.
local function EnchantLines(slot)
    local out = {}
    for _, text in ipairs(TooltipLines(slot)) do
        local seconds
        for num, word in text:gmatch("%((%d+)%s*([^%d%s%)%.]+)%.?%)") do
            local mult = TIME_WORDS[strlower(word)]
            if mult then
                seconds = tonumber(num) * mult
            end
        end
        if seconds then
            out[#out + 1] = { text = text, seconds = seconds }
        end
    end
    return out
end

-- Shortest name of an item family in the client's language ("Instant
-- Poison", "Firestone"): the enchant line starts with it.
local function FamilyKeyword(family)
    local best
    for _, id in ipairs(ns.ITEMS[family] or {}) do
        local name = C_Item and Try(C_Item.GetItemNameByID, id) or (GetItemInfo and Try(GetItemInfo, id))
        if name and not IsSecret(name) then
            name = name:gsub("%s+[IVX]+$", "")
            if not best or #name < #best then
                best = name
            end
        else
            RequestItem(id)
        end
    end
    return best
end

-- "Rockbiter Weapon" -> "Rockbiter", "Arme Croque-roc" -> "Croque-roc".
local function ImbueKeyword(groupKey)
    local name = GroupName(groupKey)
    if not name then
        return nil
    end
    name = name:gsub("%s+[Ww]eapon$", ""):gsub("^[Aa]rme%s+de%s+", ""):gsub("^[Aa]rme%s+", "")
    return name
end

local function Contains(text, word)
    return word and word ~= "" and text:lower():find(word:lower(), 1, true) ~= nil
end

local function InList(list, value)
    for _, v in ipairs(list or {}) do
        if v == value then
            return true
        end
    end
    return false
end

-- Kind of a temporary enchant line: "poison", "imbue", "lockstone" or "stone".
local function LineKind(text)
    for _, family in ipairs(ns.WEAPON_ITEMS.poison) do
        if Contains(text, FamilyKeyword(family)) then
            return "poison"
        end
    end
    for _, family in ipairs(ns.WEAPON_ITEMS.lockstone) do
        if Contains(text, FamilyKeyword(family)) then
            return "lockstone"
        end
    end
    for _, key in ipairs({ "ROCKBITER", "FLAMETONGUE", "FROSTBRAND", "WINDFURY" }) do
        if Contains(text, ImbueKeyword(key)) then
            return "imbue"
        end
    end
    return "stone"
end

-- Returns found (true/false), seconds left (or nil).
function ns.WeaponEnchant(slot, source)
    local lines = EnchantLines(slot)
    for _, line in ipairs(lines) do
        if LineKind(line.text) == source then
            return true, line.seconds
        end
    end
    local hasMain, mainLeft, _, mainID, hasOff, offLeft, _, offID = Try(GetWeaponEnchantInfo)
    local has, left, enchantID
    if slot == 16 then
        has, left, enchantID = hasMain, mainLeft, mainID
    else
        has, left, enchantID = hasOff, offLeft, offID
    end
    if IsSecret(has) then
        return nil
    end
    if not has then
        return false
    end
    left = (not IsSecret(left) and tonumber(left)) and left / 1000 or nil
    if enchantID and not IsSecret(enchantID) then
        for kind, ids in pairs(ns.ENCHANT_IDS) do
            if InList(ids, enchantID) then
                return kind == source, left
            end
        end
    end
    -- The game says there is an enchant but not which one.
    if #lines == 0 then
        return true, left
    end
    return false
end

local function WeaponInSlot(slot)
    local id = Try(GetInventoryItemID, "player", slot)
    if not id then
        return nil
    end
    local classID = ItemClass(id)
    if classID and classID ~= WEAPON_CLASS then
        return nil -- shield or held in off-hand
    end
    return id
end

----------------------------------------------------------------------
-- Context
----------------------------------------------------------------------

local readyCheckUntil = 0

function ns.InDungeon()
    local inInstance, kind = Try(IsInInstance)
    return inInstance and (kind == "party" or kind == "raid") or false
end

function ns.HostileTarget()
    if not UnitExists("target") then
        return false
    end
    local canAttack = Try(UnitCanAttack, "player", "target")
    local dead = Try(UnitIsDead, "target")
    if IsSecret(canAttack) or IsSecret(dead) then
        return false
    end
    return canAttack and not dead or false
end

local function TargetIsImportant()
    local class = Try(UnitClassification, "target")
    local level = Try(UnitLevel, "target")
    if IsSecret(class) or IsSecret(level) then
        return ns.InDungeon()
    end
    return class == "elite" or class == "rareelite" or class == "worldboss" or level == -1
end

function ns.ReadyCheckActive()
    return GetTime() < readyCheckUntil
end

local function InFightContext()
    return ns.HostileTarget() or ns.InDungeon() or ns.ReadyCheckActive()
end

-- True when the reminder must stay hidden (dead, on a taxi, mounted...).
function ns.ShouldSleep()
    if Try(UnitIsDeadOrGhost, "player") then return true end
    if Try(UnitOnTaxi, "player") then return true end
    if Try(IsMounted) then return true end
    if Try(UnitInVehicle, "player") then return true end
    return false
end

----------------------------------------------------------------------
-- Results and fixes
-- Each check returns { status = "ok" | "warn" | "bad" | "unknown" | "off",
--   text, icon, action = { kind, spell | macro, unit, label }, action2 }
----------------------------------------------------------------------

local function Result(status, text, icon, action, action2)
    return { status = status, text = text, icon = icon, action = action, action2 = action2 }
end

local function SpellAction(ids, label, unit)
    local name = ns.SpellName(ids[1])
    if not name then
        return nil
    end
    return { kind = "spell", spell = name, unit = unit, label = label, icon = ns.SpellIcon(ids[1]),
        target = unit and unit ~= "player" and ShortName(unit) or nil }
end

local function GroupAction(key, label, unit)
    local ids = GroupIds(key)
    return ids and SpellAction(ids, label, unit) or nil
end

local function MacroAction(macro, label, item)
    return { kind = "macro", macro = macro, label = label, item = item }
end

local function CancelAction(key)
    local name = GroupName(key)
    if not name then
        return nil
    end
    return MacroAction("/cancelaura " .. name, L["BTN_CANCEL"])
end

-- "Learned at level 30" or "Needs a talent".
local function NotKnownText(keys)
    local level
    for _, key in ipairs(keys or {}) do
        local g = Group(key)
        if g then
            if g.level and g.level > 0 then
                level = level and math.min(level, g.level) or g.level
            end
        end
    end
    if level then
        return L["LEARN_AT"]:format(level)
    end
    return L["NEEDS_TALENT"]
end

----------------------------------------------------------------------
-- Hunter checks (unchanged from Hunter Ready 1.x)
----------------------------------------------------------------------

local Checks = {}

function Checks.aspect()
    local S = ns.SPELLS
    local all = { hawk = S.hawk, monkey = S.monkey, cheetah = S.cheetah, pack = S.pack, wild = S.wild, beast = S.beast }
    if not (KnowsAny(S.hawk) or KnowsAny(S.monkey)) then
        return Result("off")
    end
    if ns.db.aspectContext and not InFightContext() then
        return Result("off", L["SKIPPED"])
    end
    local best = KnowsAny(S.hawk) and S.hawk or S.monkey
    local fix = SpellAction(best, KnowsAny(S.hawk) and L["BTN_HAWK"] or L["BTN_CAST"])
    local active, aura = ns.FindAura("player", all, "HELPFUL")
    if active == "secret" then
        return Result("unknown", L["UNKNOWN"], ns.SpellIcon(best[1]))
    end
    if active == "cheetah" or active == "pack" then
        local name = aura and aura.name or ns.SpellName(all[active][1]) or "?"
        return Result("bad", L["ASPECT_TRAVEL"]:format(name), ns.SpellIcon(all[active][1]), fix)
    end
    if not active then
        return Result("bad", L["ASPECT_NONE"], ns.SpellIcon(best[1]), fix)
    end
    local name = aura and aura.name or ns.SpellName(all[active][1]) or "?"
    return Result("ok", L["ASPECT_OK"]:format(name), ns.SpellIcon(all[active][1]))
end

function Checks.pet()
    local S = ns.SPELLS
    if not KnowsAny(S.callPet) then
        return Result("off")
    end
    local call = SpellAction(S.callPet, L["BTN_CALL"])
    local revive = KnowsAny(S.revive) and SpellAction(S.revive, L["BTN_REVIVE"]) or nil
    if not PetExists() then
        return Result("bad", L["PET_NONE"], ns.SpellIcon(S.callPet[1]), call, revive)
    end
    if Try(UnitIsDead, "pet") == true then
        return Result("bad", L["PET_DEAD"], ns.SpellIcon(S.revive[1]), revive)
    end
    local name = Try(UnitName, "pet")
    if IsSecret(name) or not name then
        name = L["CHECK_pet"]
    end
    return Result("ok", L["PET_OK"]:format(name), ns.SpellIcon(S.callPet[1]))
end

local HAPPY_ICON = {
    "Interface\\Icons\\Ability_Hunter_BeastTraining",
    "Interface\\Icons\\Ability_Hunter_BeastCall",
    "Interface\\Icons\\Ability_Hunter_BeastSoothe",
}

function Checks.happy()
    local S = ns.SPELLS
    if not PetExists() or Try(UnitIsDead, "pet") == true or not IsHunterPet() then
        return Result("off", L["NEEDS_PET"])
    end
    local level = ns.GetHappiness()
    local feedIcon = ns.SpellIcon(S.feed[1])
    if not level then
        return Result("unknown", L["UNKNOWN"], feedIcon)
    end
    if level == 3 then
        return Result("ok", L["HAPPY_3"], HAPPY_ICON[3])
    end
    if ns.FindAura("pet", { feeding = S.feeding }, "HELPFUL") == "feeding" then
        return Result("ok", L["HAPPY_EATING"], feedIcon)
    end
    local text = L["HAPPY_" .. level]
    local status = level == 1 and "bad" or "warn"
    local feedName = ns.SpellName(S.feed[1])
    local bag, slot, itemID = ns.FindPetFood()
    if not (bag and feedName and KnowsAny(S.feed)) then
        return Result(status, text .. "\n" .. L["HAPPY_NOFOOD"], HAPPY_ICON[level])
    end
    local icon = ns.ItemIcon(itemID) or feedIcon
    local action = {
        kind = "macro",
        macro = ("/cast %s\n/use %d %d"):format(feedName, bag, slot),
        label = L["BTN_FEED"],
        icon = icon,
        item = itemID,
    }
    return Result(status, text, HAPPY_ICON[level], action)
end

function Checks.pethp()
    local S = ns.SPELLS
    if not PetExists() or Try(UnitIsDead, "pet") == true then
        return Result("off", L["NEEDS_PET"])
    end
    local hp, maxHp = Try(UnitHealth, "pet"), Try(UnitHealthMax, "pet")
    if IsSecret(hp) or IsSecret(maxHp) or not hp or not maxHp or maxHp == 0 then
        return Result("unknown", L["UNKNOWN"], ns.SpellIcon(S.mend[1]))
    end
    local pct = math.floor(hp / maxHp * 100 + 0.5)
    if pct >= ns.db.petHealthLimit then
        return Result("ok", L["PETHP_OK"], ns.SpellIcon(S.mend[1]))
    end
    local fix = KnowsAny(S.mend) and SpellAction(S.mend, L["BTN_MEND"]) or nil
    return Result("warn", L["PETHP_LOW"]:format(pct), ns.SpellIcon(S.mend[1]), fix)
end

local AMMO_ICON = "Interface\\Icons\\INV_Ammo_Arrow_02"

function Checks.ammo()
    local state, count, bag, slot = ns.GetAmmo()
    if state == "skip" then
        return Result("off", L["AMMO_SKIP"])
    end
    if state == "noweapon" then
        if (UnitLevel("player") or 1) < 2 then
            return Result("off")
        end
        return Result("warn", L["AMMO_NOWEAPON"], "Interface\\Icons\\INV_Weapon_Bow_07")
    end
    if state == "none" then
        if (count or 0) > 0 and bag then
            local equip = { kind = "macro", macro = ("/use %d %d"):format(bag, slot), label = L["BTN_EQUIP"] }
            return Result("bad", L["AMMO_NONE"], AMMO_ICON, equip)
        end
        return Result("bad", L["AMMO_EMPTY"], AMMO_ICON)
    end
    if count == 0 then
        return Result("bad", L["AMMO_EMPTY"], AMMO_ICON)
    end
    if count < ns.db.ammoLimit then
        return Result("warn", L["AMMO_LOW"]:format(count), AMMO_ICON)
    end
    return Result("ok", L["AMMO_OK"]:format(count), AMMO_ICON)
end

function Checks.mark()
    local S = ns.SPELLS
    if not KnowsAny(S.mark) then
        return Result("off")
    end
    if not ns.HostileTarget() then
        return Result("off", L["SKIPPED"])
    end
    if ns.db.markElite and not TargetIsImportant() then
        return Result("off", L["SKIPPED"])
    end
    local icon = ns.SpellIcon(S.mark[1])
    local found = ns.FindAura("target", { mark = S.mark }, "HARMFUL")
    if found == "secret" then
        return Result("unknown", L["UNKNOWN"], icon)
    end
    if found then
        return Result("ok", L["MARK_OK"], icon)
    end
    return Result("warn", L["MARK_MISSING"], icon, SpellAction(S.mark, L["BTN_MARK"], "target"))
end

function Checks.trueshot()
    local S = ns.SPELLS
    if not KnowsAny(S.trueshot) then
        return Result("off")
    end
    local icon = ns.SpellIcon(S.trueshot[1])
    local found, aura = ns.FindAura("player", { trueshot = S.trueshot }, "HELPFUL")
    if found == "secret" then
        return Result("unknown", L["UNKNOWN"], icon)
    end
    if found then
        local left = Expiring(aura)
        if left then
            return Result("warn", L["ENDS_IN"]:format(Minutes(left)), icon, SpellAction(S.trueshot, L["BTN_CAST"]))
        end
        return Result("ok", L["TRUESHOT_OK"], icon)
    end
    return Result("warn", L["TRUESHOT_MISSING"], icon, SpellAction(S.trueshot, L["BTN_CAST"]))
end

ns.Checks = Checks

----------------------------------------------------------------------
-- Checks for every class (kinds described in Data\Classes.lua)
----------------------------------------------------------------------

local Kinds = {}

local function Prefer(check, spec)
    local p = check.prefer
    if p and p[spec] then
        return p[spec]
    end
    return check.groups or {}
end

local function AcceptedGroups(check, spec)
    if check.groups then
        return check.groups
    end
    return Prefer(check, spec)
end

-- Active shapeshift form (stances, forms, Shadowform) as a group key.
local function ActiveForm(keys)
    if not (GetNumShapeshiftForms and GetShapeshiftFormInfo) then
        return nil
    end
    local wanted = {}
    for _, key in ipairs(keys) do
        for _, id in ipairs(GroupIds(key) or {}) do
            wanted[id] = key
        end
        local name = GroupName(key)
        if name then
            wanted[name] = key
        end
    end
    for i = 1, Try(GetNumShapeshiftForms) or 0 do
        local a, b, c, d = Try(GetShapeshiftFormInfo, i)
        local active, spellID
        if type(b) == "boolean" then
            active, spellID = b, d -- icon, active, castable, spellID
        else
            active = c         -- icon, name, active, castable
            spellID = b
        end
        if active and not IsSecret(active) then
            local name = type(spellID) == "number" and ns.SpellName(spellID) or spellID
            local key = wanted[spellID] or (name and wanted[name])
            return key or false, name
        end
    end
    return false
end

function Kinds.selfbuff(check, spec)
    local accepted = AcceptedGroups(check, spec)
    local preferred = Prefer(check, spec)
    local best = FirstKnown(preferred) or FirstKnown(accepted)
    if not best then
        return Result("off", NotKnownText(preferred))
    end
    if check.needPet and not PetExists() then
        return Result("off", L["NEEDS_DEMON"])
    end
    if check.context and ns.db.aspectContext and not InFightContext() then
        return Result("off", L["SKIPPED"], GroupIcon(best))
    end
    local found, aura = FindGroupAura("player", accepted, check.mine)
    if found == "secret" then
        return Result("unknown", L["UNKNOWN"], GroupIcon(best))
    end
    if not found and check.shapeshift then
        found = ActiveForm(accepted)
    end
    local fix = GroupAction(best, L["BTN_CAST"])
    if found then
        local name = (aura and aura.name) or GroupName(found) or "?"
        local left = Expiring(aura)
        if left then
            return Result("warn", L["ENDS_IN_NAME"]:format(name, Minutes(left)), GroupIcon(found), GroupAction(found, L["BTN_CAST"]))
        end
        return Result("ok", L["ACTIVE"]:format(name), GroupIcon(found))
    end
    return Result(check.status or "bad", L["MISSING"]:format(GroupName(best) or "?"), GroupIcon(best), fix)
end

function Kinds.stance(check, spec)
    local preferred = Prefer(check, spec)
    local best = FirstKnown(preferred)
    if not best then
        return Result("off", NotKnownText(preferred))
    end
    if check.context and ns.db.aspectContext and not InFightContext() then
        return Result("off", L["SKIPPED"], GroupIcon(best))
    end
    local found, activeName = ActiveForm(preferred)
    if found then
        return Result("ok", L["ACTIVE"]:format(GroupName(found) or activeName or "?"), GroupIcon(found))
    end
    local text = activeName and L["WRONG_STANCE"]:format(activeName, GroupName(best) or "?")
        or L["MISSING"]:format(GroupName(best) or "?")
    return Result(check.status or "warn", text, GroupIcon(best), GroupAction(best, L["BTN_CAST"]))
end

-- Righteous Fury: needed by a Protection Paladin, a threat risk for the others in a group.
function Kinds.fury(check, spec)
    local key = "RIGHTEOUS_FURY"
    if not GroupKnown(key) then
        return Result("off", NotKnownText({ key }))
    end
    local icon = GroupIcon(key)
    local found, aura = FindGroupAura("player", { key })
    if found == "secret" then
        return Result("unknown", L["UNKNOWN"], icon)
    end
    if spec == "protection" then
        if found then
            local left = Expiring(aura)
            if left then
                return Result("warn", L["ENDS_IN_NAME"]:format(GroupName(key), Minutes(left)), icon, GroupAction(key, L["BTN_CAST"]))
            end
            return Result("ok", L["ACTIVE"]:format(GroupName(key) or "?"), icon)
        end
        return Result("bad", L["MISSING"]:format(GroupName(key) or "?"), icon, GroupAction(key, L["BTN_CAST"]))
    end
    if found and InGroup() then
        return Result("warn", L["FURY_NOT_TANK"]:format(GroupName(key) or "?"), icon, CancelAction(key))
    end
    return Result("ok", found and L["ACTIVE"]:format(GroupName(key) or "?") or L["FURY_OFF_OK"], icon)
end

-- Best group for a unit (Paladin Blessings follow the target's class).
local function GroupFor(check, unit)
    if check.byClass then
        local _, class = Try(UnitClass, unit)
        return FirstKnown(ns.BLESSING_FOR_CLASS(class))
    end
    return check.single and GroupKnown(check.single) and check.single or nil
end

function Kinds.groupbuff(check, spec)
    local single = check.single or (check.byClass and FirstKnown({ "BLESS_MIGHT", "BLESS_WISDOM", "BLESS_KINGS" }))
    if not single or not GroupKnown(single) then
        return Result("off", NotKnownText({ check.single or "BLESS_MIGHT" }))
    end
    if check.others and not InGroup() then
        return Result("off", L["SOLO"], GroupIcon(single))
    end
    local missing, total, selfLeft = {}, 0, nil
    for _, unit in ipairs(ns.GroupUnits()) do
        if not (check.others and unit == "player") then
            total = total + 1
            local found, aura = FindGroupAura(unit, check.groups, check.mine)
            if found == "secret" then
                return Result("unknown", L["UNKNOWN"], GroupIcon(single))
            end
            if not found then
                missing[#missing + 1] = unit
            elseif unit == "player" then
                selfLeft = Expiring(aura)
            end
        end
    end
    local icon = GroupIcon(single)
    if #missing == 0 then
        if selfLeft then
            return Result("warn", L["ENDS_IN_NAME"]:format(GroupName(single), Minutes(selfLeft)), icon,
                GroupAction(single, L["BTN_CAST"], "player"))
        end
        if total <= 1 then
            return Result("ok", L["ACTIVE"]:format(GroupName(single) or "?"), icon)
        end
        return Result("ok", L["GROUP_OK"]:format(total), icon)
    end

    local first = missing[1]
    local key = GroupFor(check, first) or single
    local fix = GroupAction(key, L["BTN_CAST"], first)

    -- Group version (Prayer, Brilliance, Gift, Greater Blessing) when it pays.
    local fix2
    local multi = type(check.multi) == "table" and check.multi[key] or check.multi
    if multi and GroupKnown(multi) and #missing >= 2 and ItemsTotal(ns.ITEMS[check.reagent]) > 0 then
        fix2 = GroupAction(multi, L["BTN_GROUP"], first)
    end

    local names = {}
    for i = 1, math.min(3, #missing) do
        names[#names + 1] = missing[i] == "player" and L["YOU"] or ShortName(missing[i])
    end
    local text
    if total <= 1 then
        text = L["MISSING"]:format(GroupName(key) or "?")
    else
        text = L["GROUP_MISSING"]:format(#missing, total, table.concat(names, ", ") .. (#missing > 3 and "..." or ""))
    end
    local selfMissing = missing[1] == "player"
    return Result(selfMissing and "bad" or "warn", text, GroupIcon(key), fix, fix2)
end

-- One group member carries it from you (Oath of Light).
function Kinds.groupaura(check, spec)
    local key = check.groups[1]
    if not GroupKnown(key) then
        return Result("off", NotKnownText(check.groups))
    end
    if not InGroup() then
        return Result("off", L["SOLO"], GroupIcon(key))
    end
    for _, unit in ipairs(ns.GroupUnits()) do
        local found = FindGroupAura(unit, check.groups, true)
        if found == "secret" then
            return Result("unknown", L["UNKNOWN"], GroupIcon(key))
        end
        if found then
            return Result("ok", L["ON_UNIT"]:format(GroupName(key) or "?", unit == "player" and L["YOU"] or ShortName(unit)), GroupIcon(key))
        end
    end
    return Result("warn", L["NOBODY"]:format(GroupName(key) or "?"), GroupIcon(key), GroupAction(key, L["BTN_TARGET"]))
end

-- Item families a weapon check accepts, best first.
local function WeaponFamilies(check, spec)
    if check.source == "lockstone" then
        local out = {}
        for _, key in ipairs(Prefer(check, spec)) do
            out[#out + 1] = ns.LOCKSTONE_ITEMS[key]
        end
        return out
    end
    if check.prefer and check.prefer[1] then
        return check.prefer
    end
    return ns.WEAPON_ITEMS[check.source] or {}
end

function Kinds.weapon(check, spec)
    local slot = check.slot
    local weapon = WeaponInSlot(slot)
    if not weapon then
        return Result("off", slot == 17 and L["NO_OFFHAND"] or L["NO_WEAPON"])
    end
    local icon = ns.ItemIcon(weapon) or "Interface\\Icons\\INV_Sword_04"
    local slotName = slot == 17 and L["OFFHAND"] or L["MAINHAND"]

    -- Shaman imbues are spells.
    if check.source == "imbue" then
        local best = FirstKnown(Prefer(check, spec)) or FirstKnown(check.groups)
        if not best then
            return Result("off", NotKnownText(Prefer(check, spec)))
        end
        local found, left = ns.WeaponEnchant(slot, "imbue")
        if found == nil then
            return Result("unknown", L["UNKNOWN"], GroupIcon(best))
        end
        if found then
            if left and left < 300 then
                return Result("warn", L["WEAPON_ENDS"]:format(slotName, Minutes(left)), GroupIcon(best), GroupAction(best, L["BTN_CAST"]))
            end
            return Result("ok", L["WEAPON_OK"]:format(slotName), GroupIcon(best))
        end
        return Result("bad", L["WEAPON_NONE_IMBUE"]:format(slotName, GroupName(best) or "?"), GroupIcon(best), GroupAction(best, L["BTN_CAST"]))
    end

    -- Warlock stones: known spell needed.
    local createKey
    if check.source == "lockstone" then
        createKey = FirstKnown(Prefer(check, spec))
        if not createKey then
            return Result("off", NotKnownText(Prefer(check, spec)))
        end
    end
    if check.source == "poison" and ItemsTotal(ns.ITEMS.INSTANT_POISON) + ItemsTotal(ns.ITEMS.DEADLY_POISON)
        + ItemsTotal(ns.ITEMS.WOUND_POISON) + ItemsTotal(ns.ITEMS.CRIPPLING_POISON) + ItemsTotal(ns.ITEMS.MINDNUMBING_POISON) == 0
        and (UnitLevel("player") or 1) < 20 then
        return Result("off", L["LEARN_AT"]:format(20))
    end

    local found, left = ns.WeaponEnchant(slot, check.source)
    if found == nil then
        return Result("unknown", L["UNKNOWN"], icon)
    end

    -- Best item to apply, from the bags.
    local families = WeaponFamilies(check, spec)
    local bag, bslot, itemID
    for _, family in ipairs(families) do
        bag, bslot, itemID = BagFind(ns.ITEMS[family])
        if bag then
            break
        end
    end
    local apply
    if bag then
        apply = MacroAction(("/use %d %d\n/use %d"):format(bag, bslot, slot), L["BTN_APPLY"], itemID)
        apply.icon = ns.ItemIcon(itemID)
    end

    local what = L["WEAPON_" .. check.source] or ""
    if found then
        if left and left < 300 then
            return Result("warn", L["WEAPON_ENDS"]:format(slotName, Minutes(left)), icon, apply)
        end
        return Result("ok", L["WEAPON_OK_KIND"]:format(slotName, what), icon)
    end
    if apply then
        return Result(check.default == false and "warn" or "bad", L["WEAPON_NONE"]:format(slotName, what), ns.ItemIcon(itemID) or icon, apply)
    end
    if createKey then
        return Result("bad", L["WEAPON_NONE"]:format(slotName, what) .. "\n" .. L["NONE_IN_BAGS"], GroupIcon(createKey),
            GroupAction(createKey, L["BTN_CREATE"]))
    end
    return Result(check.source == "stone" and "warn" or "bad", L["WEAPON_NONE"]:format(slotName, what) .. "\n" .. L["NONE_IN_BAGS"], icon)
end

function Kinds.bagitem(check, spec)
    local key = FirstKnown(check.create)
    if not key then
        return Result("off", NotKnownText(check.create))
    end
    local items = ns.ITEMS[check.items]
    local count = ItemsTotal(items)
    local min = check.min or 1
    local icon = ns.ItemIcon(items[1]) or GroupIcon(key)
    if count >= min then
        return Result("ok", L["IN_BAGS"]:format(count), icon)
    end
    local fix = GroupAction(key, L["BTN_CREATE"])
    if count > 0 then
        return Result("warn", L["ONLY_N"]:format(count), icon, fix)
    end
    return Result(check.status or "bad", L["NONE_IN_BAGS"], icon, fix)
end

function Kinds.reagent(check, spec)
    if not FirstKnown(check.needs) then
        return Result("off", NotKnownText(check.needs))
    end
    if check.groupOnly and not InGroup() then
        return Result("off", L["SOLO"], ns.ItemIcon(ns.ITEMS[check.items][1]))
    end
    local items = ns.ITEMS[check.items]
    local count = ItemsTotal(items)
    local icon = ns.ItemIcon(items[1])
    local name = ns.ItemName(items[1])
    if count == 0 then
        return Result("bad", L["REAGENT_NONE"]:format(name), icon)
    end
    if count < (check.min or 1) then
        return Result("warn", L["REAGENT_LOW"]:format(count, name), icon)
    end
    return Result("ok", L["REAGENT_OK"]:format(count, name), icon)
end

function Kinds.demon(check, spec)
    local order = Prefer(check, spec)
    local best = FirstKnown(order)
    if not best then
        return Result("off", NotKnownText({ "SUMMON_IMP" }))
    end
    local icon = GroupIcon(best)
    if PetExists() and Try(UnitIsDead, "pet") ~= true then
        local name = Try(UnitName, "pet")
        if IsSecret(name) or not name then
            name = L["CHECK_l_demon"]
        end
        return Result("ok", L["PET_OK"]:format(name), icon)
    end
    if FindGroupAura("player", { "SACRIFICE_BUFFS" }) then
        return Result("ok", L["SACRIFICE_OK"], GroupIcon("DEMONIC_SACRIFICE") or icon)
    end
    local second
    for _, key in ipairs(order) do
        if key ~= best and GroupKnown(key) then
            second = key
            break
        end
    end
    return Result("bad", L["DEMON_NONE"], icon, GroupAction(best, GroupName(best) and L["BTN_SUMMON"] or L["BTN_CAST"]),
        second and GroupAction(second, L["BTN_OTHER"]) or nil)
end

function Kinds.soulstone(check, spec)
    local key = "SOULSTONE"
    if not GroupKnown(key) then
        return Result("off", NotKnownText({ key }))
    end
    local icon = ns.ItemIcon(ns.ITEMS.SOULSTONES[1]) or GroupIcon(key)
    local buffs = {}
    for _, id in ipairs(ns.SOULSTONE_BUFFS) do
        buffs[#buffs + 1] = id
    end
    for _, unit in ipairs(ns.GroupUnits()) do
        local found = ns.FindAura(unit, { stone = buffs }, "HELPFUL")
        if found == "stone" then
            return Result("ok", L["SOULSTONE_ON"]:format(unit == "player" and L["YOU"] or ShortName(unit)), icon)
        end
    end
    local bag, slot, itemID = BagFind(ns.ITEMS.SOULSTONES)
    if bag then
        local use = MacroAction(("/use [@target,help,nodead][@player] %d %d"):format(bag, slot), L["BTN_USE"], itemID)
        return Result("warn", L["SOULSTONE_UNUSED"], icon, use)
    end
    return Result("warn", L["SOULSTONE_NONE"], icon, GroupAction(key, L["BTN_CREATE"]))
end

local TOTEM_TOOLS = {
    { "EARTH_TOTEM", { "STONESKIN", "STRENGTH_EARTH" } },
    { "FIRE_TOTEM", { "SEARING" } },
    { "WATER_TOTEM", { "HEALING_STREAM" } },
    { "AIR_TOTEM", { "GROUNDING", "GRACE_AIR" } },
}

function Kinds.totems(check, spec)
    local missing, needed = {}, 0
    for _, row in ipairs(TOTEM_TOOLS) do
        if FirstKnown(row[2]) then
            needed = needed + 1
            if ItemsTotal(ns.ITEMS[row[1]]) == 0 then
                missing[#missing + 1] = ns.ItemName(ns.ITEMS[row[1]][1])
            end
        end
    end
    local icon = ns.ItemIcon(ns.ITEMS.EARTH_TOTEM[1])
    if needed == 0 then
        return Result("off", NotKnownText({ "STONESKIN" }))
    end
    if #missing > 0 then
        return Result("bad", L["TOTEMS_MISSING"]:format(table.concat(missing, ", ")), icon)
    end
    return Result("ok", L["TOTEMS_OK"], icon)
end

function Kinds.hunter(check)
    return Checks[check.key]()
end

----------------------------------------------------------------------
-- Active checks for the current class and specialization
----------------------------------------------------------------------

local function AppliesToSpec(check, spec)
    if not check.specs then
        return true
    end
    for _, s in ipairs(check.specs) do
        if s == spec then
            return true
        end
    end
    return false
end

-- Every check of the class (for the settings), and those of the spec.
function ns.ClassChecks(class)
    return ns.CLASS_CHECKS[class or ns.CurrentClass()] or {}
end

function ns.ActiveChecks()
    local class, spec = ns.CurrentClass(), ns.CurrentSpec()
    local out = {}
    for _, check in ipairs(ns.ClassChecks(class)) do
        if AppliesToSpec(check, spec) then
            out[#out + 1] = check
        end
    end
    return out
end

local CHECK_GROUP = {
    w_shout = "BATTLE_SHOUT", pr_inner = "INNER_FIRE", pr_shadowform = "SHADOWFORM", pr_fort = "FORTITUDE",
    pr_spirit = "DIVINE_SPIRIT", pr_shadowprot = "SHADOW_PROT", m_int = "ARCANE_INT", m_barrier = "ICE_BARRIER",
    l_link = "SOUL_LINK", d_mark = "MARK_WILD", d_thorns = "THORNS", p_fury = "RIGHTEOUS_FURY", p_oath = "OATH",
}

local CHECK_BY_KEY = {}
for _, list in pairs(ns.CLASS_CHECKS) do
    for _, check in ipairs(list) do
        CHECK_BY_KEY[check.key] = check
    end
end

-- Label of a check: the reagent's name or our own text, else the spell's
-- name from the game.
function ns.CheckLabel(key)
    local check = CHECK_BY_KEY[key]
    if check and check.kind == "reagent" then
        local items = ns.ITEMS[check.items]
        if items and #items == 1 then
            local name = ns.ItemName(items[1])
            if name ~= L["LOADING"] then
                return name
            end
        end
    end
    local own = rawget(L, "CHECK_" .. key)
    if own then
        return own
    end
    local group = CHECK_GROUP[key]
    return group and GroupName(group) or key
end

function ns.CheckDefault(check)
    return check.default ~= false
end

function ns.CheckEnabled(check)
    local v = ns.db.checks[check.key]
    if v == nil then
        return ns.CheckDefault(check)
    end
    return v
end

-- Icon of a check whose result has none (spell not learned yet, turned off).
local HUNTER_ICONS = {
    aspect = 13165, pet = 883, happy = 6991, pethp = 136, mark = 1130, trueshot = 19506,
}
local function DefaultIcon(check, spec)
    if HUNTER_ICONS[check.key] then
        return ns.SpellIcon(HUNTER_ICONS[check.key])
    end
    if check.key == "ammo" then
        return "Interface\\Icons\\INV_Ammo_Arrow_02"
    end
    local lists = { Prefer(check, spec), check.groups, check.create, check.needs, check.single and { check.single } }
    for _, list in ipairs(lists) do
        for _, key in ipairs(list or {}) do
            local icon = GroupIcon(key) or (ns.ITEMS[key] and ns.ItemIcon(ns.ITEMS[key][1]))
            if icon then
                return icon
            end
        end
    end
    if check.items and ns.ITEMS[check.items] then
        return ns.ItemIcon(ns.ITEMS[check.items][1])
    end
    if check.kind == "totems" then
        return ns.ItemIcon(ns.ITEMS.EARTH_TOTEM[1])
    end
    if check.kind == "weapon" then
        return "Interface\\Icons\\INV_Stone_SharpeningStone_01"
    end
    if check.kind == "demon" or check.kind == "soulstone" then
        return GroupIcon(check.kind == "demon" and "SUMMON_IMP" or "SOULSTONE")
    end
    return nil
end

-- Runs every enabled check. Returns results by key, the problems and the order.
function ns.RunChecks()
    local results, problems, order = {}, {}, {}
    local spec = ns.CurrentSpec()
    for _, check in ipairs(ns.ActiveChecks()) do
        local key = check.key
        local r
        if ns.CheckEnabled(check) then
            local fn = Kinds[check.kind]
            local ok, value = pcall(fn, check, spec)
            r = ok and value or Result("unknown", L["UNKNOWN"])
        else
            r = Result("off")
        end
        if not r.icon then
            r.icon = DefaultIcon(check, spec)
        end
        r.key = key
        results[key] = r
        order[#order + 1] = key
        if r.status == "bad" or r.status == "warn" then
            problems[#problems + 1] = r
        end
    end
    return results, problems, order
end

----------------------------------------------------------------------
-- Refresh loop
----------------------------------------------------------------------

local SOUND_PATH = "Interface\\AddOns\\HunterReady\\Media\\Sounds\\Alert_%d.ogg"

-- Plays the addon's own chime at the chosen volume (0 = silent).
-- The game gives addons no volume setting, so each level is its own file.
function ns.PlayAlert(force)
    if not (ns.db.sound or force) then
        return
    end
    local level = math.floor((ns.db.volume or 70) / 10 + 0.5) * 10
    if level <= 0 then
        return
    end
    Try(PlaySoundFile, SOUND_PATH:format(math.min(100, level)), "Master")
end

local lastProblems = {}
local lastSound = 0
local pending = false
ns.forceUntil = 0

local function Announce(problems)
    local fresh = {}
    local now = {}
    for _, r in ipairs(problems) do
        local id = r.key .. ":" .. (r.text or "")
        now[id] = true
        if not lastProblems[id] then
            fresh[#fresh + 1] = r
        end
    end
    lastProblems = now
    if #fresh == 0 then
        return
    end
    if GetTime() - lastSound > 10 then
        lastSound = GetTime()
        ns.PlayAlert()
    end
    if ns.db.chat then
        local parts = {}
        for _, r in ipairs(fresh) do
            parts[#parts + 1] = ns.CheckLabel(r.key) .. " (" .. ((r.text or ""):gsub("\n.*", "")) .. ")"
        end
        Print(L["CHAT_PROBLEMS"]:format(table.concat(parts, ", ")))
    end
end

function ns.Refresh()
    pending = false
    if not ns.active then
        return
    end
    if ns.lastProblemsReset then
        lastProblems = {}
        ns.lastProblemsReset = nil
    end
    local results, problems, order = ns.RunChecks()
    ns.results, ns.problems, ns.order = results, problems, order
    if ns.UpdateWindow then
        ns.UpdateWindow()
    end
    if InCombatLockdown() then
        return
    end
    local forced = GetTime() < ns.forceUntil
    local show = forced or (#problems > 0 and not ns.ShouldSleep())
    if show and not forced then
        Announce(problems)
    elseif not show then
        lastProblems = {}
    end
    if ns.UpdatePanel then
        ns.UpdatePanel(show, results, problems, forced, order)
    end
end

function ns.RequestRefresh()
    if pending then
        return
    end
    pending = true
    -- A closure, not ns.Refresh itself: C_Timer.After refuses a hooked
    -- function (2.0.2 to 2.0.3 bug: the refresh stopped for good).
    C_Timer.After(0.15, function()
        ns.Refresh()
    end)
end

-- Shows the reminder for a few seconds, even when everything is fine.
function ns.ForceShow(seconds)
    if InCombatLockdown() then
        Print(L["COMBAT_LOCKED"])
        return
    end
    ns.forceUntil = GetTime() + (seconds or 8)
    ns.Refresh()
    C_Timer.After((seconds or 8) + 0.1, ns.RequestRefresh)
end

----------------------------------------------------------------------
-- Saved settings: Hunter Ready 1.x settings are kept as they are (same
-- saved variable, same check keys); the class and specialization chosen
-- by hand are saved per character.
----------------------------------------------------------------------

local function InitDB()
    HunterReadyDB = HunterReadyDB or {}
    local db = HunterReadyDB
    local wasHunterReady = db.dbVersion == nil and next(db) ~= nil
    CopyDefaults(DEFAULTS, db)
    db.dbVersion = 2
    if wasHunterReady then
        db.migratedFrom1 = true
    end
    ns.db = db
    HunterReadyCharDB = HunterReadyCharDB or {}
    ns.charDB = HunterReadyCharDB
end

----------------------------------------------------------------------
-- Events
----------------------------------------------------------------------

local events = CreateFrame("Frame")

local WATCH = {
    "PLAYER_ENTERING_WORLD", "PLAYER_REGEN_ENABLED", "PLAYER_TARGET_CHANGED", "UNIT_AURA", "UNIT_PET",
    "PET_UI_UPDATE", "UNIT_HAPPINESS", "UNIT_HEALTH", "UNIT_MAXHEALTH", "UNIT_POWER_UPDATE",
    "BAG_UPDATE_DELAYED", "PLAYER_EQUIPMENT_CHANGED", "UNIT_INVENTORY_CHANGED", "SPELLS_CHANGED",
    "PLAYER_LEVEL_UP", "ZONE_CHANGED_NEW_AREA", "PLAYER_MOUNT_DISPLAY_CHANGED", "PLAYER_ALIVE",
    "PLAYER_UNGHOST", "PLAYER_CONTROL_GAINED", "PLAYER_CONTROL_LOST", "UNIT_ENTERED_VEHICLE",
    "UNIT_EXITED_VEHICLE", "READY_CHECK", "GROUP_ROSTER_UPDATE", "UPDATE_SHAPESHIFT_FORM",
    "UPDATE_SHAPESHIFT_FORMS", "CHARACTER_POINTS_CHANGED", "PLAYER_TALENT_UPDATE",
    "ACTIVE_TALENT_GROUP_CHANGED", "TRAIT_CONFIG_UPDATED", "GET_ITEM_INFO_RECEIVED", "ITEM_DATA_LOAD_RESULT",
    "UNIT_CONNECTION", "UNIT_FLAGS",
}

local UNIT_EVENTS = {
    UNIT_AURA = true, UNIT_HEALTH = true, UNIT_MAXHEALTH = true, UNIT_POWER_UPDATE = true,
    UNIT_HAPPINESS = true, UNIT_INVENTORY_CHANGED = true, UNIT_ENTERED_VEHICLE = true, UNIT_EXITED_VEHICLE = true,
    UNIT_CONNECTION = true, UNIT_FLAGS = true,
}
local WATCHED_UNITS = { player = true, pet = true, target = true }

local function Watched(unit)
    if type(unit) ~= "string" or IsSecret(unit) then
        return false
    end
    return WATCHED_UNITS[unit] or unit:find("^party%d") ~= nil or unit:find("^raid%d") ~= nil
end

local function Start()
    ns.active = true
    ns.BuildPanel()
    ns.RegisterSettings()
    for _, e in ipairs(WATCH) do
        pcall(events.RegisterEvent, events, e)
    end
    pcall(events.RegisterEvent, events, "PLAYER_REGEN_DISABLED")
    -- Some states (taxi, feeding, range) have no event of their own.
    C_Timer.NewTicker(2, function()
        if not InCombatLockdown() then
            ns.RequestRefresh()
        end
    end)
    ns.RequestRefresh()
end

events:RegisterEvent("ADDON_LOADED")
events:RegisterEvent("PLAYER_LOGIN")
events:SetScript("OnEvent", function(_, event, arg1)
    if event == "ADDON_LOADED" then
        if arg1 == addonName then
            InitDB()
        end
        return
    end
    if event == "PLAYER_LOGIN" then
        ns.isHunter = ns.PlayerClass() == "HUNTER"
        Start()
        return
    end
    if event == "PLAYER_REGEN_DISABLED" then
        lastProblems = {}
        return
    end
    if event == "READY_CHECK" then
        readyCheckUntil = GetTime() + 35
        ns.ForceShow(8)
        return
    end
    if UNIT_EVENTS[event] and not Watched(arg1) then
        return
    end
    if event == "CHARACTER_POINTS_CHANGED" or event == "PLAYER_TALENT_UPDATE" or event == "ACTIVE_TALENT_GROUP_CHANGED"
        or event == "TRAIT_CONFIG_UPDATED" then
        if ns.OnClassChanged then
            ns.OnClassChanged()
        end
    end
    ns.RequestRefresh()
end)

----------------------------------------------------------------------
-- Slash commands and addon compartment
----------------------------------------------------------------------

local function HandleSlash(msg)
    msg = strlower(strtrim(msg or ""))
    if msg == "check" or msg == "verif" or msg == "vérif" or msg == "test" then
        ns.ForceShow(10)
    elseif msg == "reset" then
        ns.ResetPositions()
        Print(L["RESET_DONE"])
    elseif msg == "minimap" or msg == "minicarte" then
        local m = ns.db.minimap or {}
        ns.SetMinimapButtonShown(m.hide == true)
    elseif msg == "auto" then
        ns.SetClass(nil)
        Print(L["AUTO_DONE"])
    elseif msg == "help" or msg == "aide" then
        Print(L["HELP"])
    else
        ns.ToggleWindow()
    end
end

SLASH_HUNTERREADY1 = "/bready"
SLASH_HUNTERREADY2 = "/pret"
SLASH_HUNTERREADY3 = "/hready"
SLASH_HUNTERREADY4 = "/chasseur"
SlashCmdList.HUNTERREADY = HandleSlash

function HunterReady_OnAddonCompartmentClick()
    ns.ToggleWindow()
end
