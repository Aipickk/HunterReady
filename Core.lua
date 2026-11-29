local addonName, ns = ...
local L = ns.L

----------------------------------------------------------------------
-- Spells and items (Classic IDs, names come from the game client)
----------------------------------------------------------------------

ns.SPELLS = {
    hawk     = { 13165, 14318, 14319, 14320, 14321, 14322, 25296 },
    monkey   = { 13163 },
    cheetah  = { 5118 },
    pack     = { 13159 },
    wild     = { 20043, 20190 },
    beast    = { 13161 },
    mark     = { 1130, 14323, 14324, 14325 },
    trueshot = { 19506, 20905, 20906 },
    mend     = { 136, 3111, 3661, 3662, 13542, 13543, 13544 },
    callPet  = { 883 },
    revive   = { 982 },
    feed     = { 6991 },
    feeding  = { 1539 },
}

local AMMO_SLOT = INVSLOT_AMMO or 0
local RANGED_SLOT = INVSLOT_RANGED or 18
local WEAPON_CLASS, PROJECTILE_CLASS = 2, 6
-- Weapon subclass -> projectile subclass it fires.
local AMMO_FOR_WEAPON = { [2] = 2, [18] = 2, [3] = 3 }

ns.CHECK_ORDER = { "aspect", "pet", "happy", "pethp", "ammo", "mark", "trueshot" }
ns.CHECK_LABEL = {
    aspect = "CHECK_ASPECT", pet = "CHECK_PET", happy = "CHECK_HAPPY", pethp = "CHECK_PETHP",
    ammo = "CHECK_AMMO", mark = "CHECK_MARK", trueshot = "CHECK_TRUESHOT",
}

local DEFAULTS = {
    checks = { aspect = true, pet = true, happy = true, pethp = true, ammo = true, mark = true, trueshot = true },
    ammoLimit = 200,
    petHealthLimit = 70,
    sound = true,
    volume = 70,
    chat = false,
    markElite = true,
    aspectContext = true,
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

----------------------------------------------------------------------
-- Auras
----------------------------------------------------------------------

local function GetAura(unit, index, filter)
    if C_UnitAuras and C_UnitAuras.GetAuraDataByIndex then
        return Try(C_UnitAuras.GetAuraDataByIndex, unit, index, filter)
    end
    if UnitAura then
        local name, _, _, _, _, _, _, _, _, spellId = Try(UnitAura, unit, index, filter)
        if name then
            return { name = name, spellId = spellId }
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

----------------------------------------------------------------------
-- Pet
----------------------------------------------------------------------

local function PetExists()
    return UnitExists("pet") and true or false
end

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

local function ItemClass(itemID)
    local getter = (C_Item and C_Item.GetItemInfoInstant) or GetItemInfoInstant
    local _, _, _, _, _, classID, subClassID = Try(getter, itemID)
    return classID, subClassID
end

local function ItemCount(itemID)
    local getter = (C_Item and C_Item.GetItemCount) or GetItemCount
    return Try(getter, itemID) or 0
end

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

-- True when the reminder must stay hidden (dead, on a taxi, mounted...).
function ns.ShouldSleep()
    if Try(UnitIsDeadOrGhost, "player") then return true end
    if Try(UnitOnTaxi, "player") then return true end
    if Try(IsMounted) then return true end
    if Try(UnitInVehicle, "player") then return true end
    return false
end

----------------------------------------------------------------------
-- The checks
-- Each returns a result: { status = "ok" | "warn" | "bad" | "unknown" | "off",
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
    return { kind = "spell", spell = name, unit = unit, label = label, icon = ns.SpellIcon(ids[1]) }
end

local Checks = {}

function Checks.aspect()
    local S = ns.SPELLS
    local all = { hawk = S.hawk, monkey = S.monkey, cheetah = S.cheetah, pack = S.pack, wild = S.wild, beast = S.beast }
    if not (KnowsAny(S.hawk) or KnowsAny(S.monkey)) then
        return Result("off")
    end
    if ns.db.aspectContext and not (ns.HostileTarget() or ns.InDungeon() or ns.ReadyCheckActive()) then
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
        name = L["CHECK_PET"]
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
    local icon = (C_Item and Try(C_Item.GetItemIconByID, itemID)) or feedIcon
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
    local found = ns.FindAura("player", { trueshot = S.trueshot }, "HELPFUL")
    if found == "secret" then
        return Result("unknown", L["UNKNOWN"], icon)
    end
    if found then
        return Result("ok", L["TRUESHOT_OK"], icon)
    end
    return Result("warn", L["TRUESHOT_MISSING"], icon, SpellAction(S.trueshot, L["BTN_CAST"]))
end

ns.Checks = Checks

-- Runs every enabled check. Returns results by key and the list of problems.
function ns.RunChecks()
    local results, problems = {}, {}
    for _, key in ipairs(ns.CHECK_ORDER) do
        local r
        if ns.db.checks[key] then
            local ok, value = pcall(Checks[key])
            r = ok and value or Result("unknown", L["UNKNOWN"])
        else
            r = Result("off")
        end
        r.key = key
        results[key] = r
        if r.status == "bad" or r.status == "warn" then
            problems[#problems + 1] = r
        end
    end
    return results, problems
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
            parts[#parts + 1] = L[ns.CHECK_LABEL[r.key]] .. " (" .. (r.text:gsub("\n.*", "")) .. ")"
        end
        Print(L["CHAT_PROBLEMS"]:format(table.concat(parts, ", ")))
    end
end

function ns.Refresh()
    pending = false
    if not ns.active then
        return
    end
    local results, problems = ns.RunChecks()
    ns.results, ns.problems = results, problems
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
        ns.UpdatePanel(show, results, problems, forced)
    end
end

function ns.RequestRefresh()
    if pending then
        return
    end
    pending = true
    C_Timer.After(0.15, ns.Refresh)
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
-- Events
----------------------------------------------------------------------

local events = CreateFrame("Frame")

local WATCH = {
    "PLAYER_ENTERING_WORLD", "PLAYER_REGEN_ENABLED", "PLAYER_TARGET_CHANGED", "UNIT_AURA", "UNIT_PET",
    "PET_UI_UPDATE", "UNIT_HAPPINESS", "UNIT_HEALTH", "UNIT_MAXHEALTH", "UNIT_POWER_UPDATE",
    "BAG_UPDATE_DELAYED", "PLAYER_EQUIPMENT_CHANGED", "UNIT_INVENTORY_CHANGED", "SPELLS_CHANGED",
    "PLAYER_LEVEL_UP", "ZONE_CHANGED_NEW_AREA", "PLAYER_MOUNT_DISPLAY_CHANGED", "PLAYER_ALIVE",
    "PLAYER_UNGHOST", "PLAYER_CONTROL_GAINED", "PLAYER_CONTROL_LOST", "UNIT_ENTERED_VEHICLE",
    "UNIT_EXITED_VEHICLE", "READY_CHECK",
}

local UNIT_EVENTS = {
    UNIT_AURA = true, UNIT_HEALTH = true, UNIT_MAXHEALTH = true, UNIT_POWER_UPDATE = true,
    UNIT_HAPPINESS = true, UNIT_INVENTORY_CHANGED = true, UNIT_ENTERED_VEHICLE = true, UNIT_EXITED_VEHICLE = true,
}
local WATCHED_UNITS = { player = true, pet = true, target = true }

local function Start()
    ns.active = true
    ns.BuildPanel()
    ns.RegisterSettings()
    for _, e in ipairs(WATCH) do
        pcall(events.RegisterEvent, events, e)
    end
    pcall(events.RegisterEvent, events, "PLAYER_REGEN_DISABLED")
    -- Some states (taxi, feeding) have no event of their own.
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
            HunterReadyDB = HunterReadyDB or {}
            CopyDefaults(DEFAULTS, HunterReadyDB)
            ns.db = HunterReadyDB
        end
        return
    end
    if event == "PLAYER_LOGIN" then
        local _, class = UnitClass("player")
        ns.isHunter = class == "HUNTER"
        if ns.isHunter then
            Start()
        end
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
    if UNIT_EVENTS[event] and not WATCHED_UNITS[arg1] then
        return
    end
    ns.RequestRefresh()
end)

----------------------------------------------------------------------
-- Slash commands and addon compartment
----------------------------------------------------------------------

local function HandleSlash(msg)
    msg = strlower(strtrim(msg or ""))
    if msg == "check" or msg == "verif" or msg == "vérif" or msg == "test" then
        if not ns.isHunter then
            Print(L["NOT_HUNTER"])
            return
        end
        ns.ForceShow(10)
    elseif msg == "reset" then
        ns.ResetPositions()
        Print(L["RESET_DONE"])
    elseif msg == "minimap" or msg == "minicarte" then
        local m = ns.db.minimap or {}
        ns.SetMinimapButtonShown(m.hide == true)
    elseif msg == "help" or msg == "aide" then
        Print(L["HELP"])
    else
        ns.ToggleWindow()
    end
end

SLASH_HUNTERREADY1 = "/hready"
SLASH_HUNTERREADY2 = "/chasseur"
SlashCmdList.HUNTERREADY = HandleSlash

function HunterReady_OnAddonCompartmentClick()
    ns.ToggleWindow()
end
