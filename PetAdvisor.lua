local _, ns = ...

-- Pet advice for the "Pets" tab. No UI here, so it can be tested alone.
-- Recommendations follow Wowhead's "Best Hunter Pets" guide for WoW Forever
-- (updated 19 November 2026): Cat and Raptor deal the most damage, Carrion
-- Bird is the alternative for leveling (Demoralizing Screech), and Spider
-- (Web) joins them for PvP.

ns.PET_PICKS = {
    leveling = { 2, 11, 7 },
    dungeon  = { 2, 11 },
    pvp      = { 2, 11, 7, 3 },
}

-- Abilities not worth spending a slot on in the plan (Cower, attack speed).
local SKIP = { [1742] = true, [1263099] = true, [1263113] = true }
-- Order in which abilities are listed: focus spenders first, movement last.
local ORDER = { [16827] = 1, [17253] = 2, [23099] = 9, [23145] = 9 }

ns.LONE_WOLF = 415370

-- Pet family ID from the name the game gives (any of our two languages).
function ns.PetFamilyID(name)
    if not name then
        return nil
    end
    for id in pairs(ns.PET_FAMILIES) do
        if name == ns.L["FAMILY_" .. id] or name == ns.PET_FAMILY_EN[id] then
            return id
        end
    end
    return nil
end

function ns.PetFamilyName(id)
    return ns.L["FAMILY_" .. id] or ns.PET_FAMILY_EN[id] or "?"
end

-- "Meat, Fish" in the player's language.
function ns.PetDietText(id)
    local fam = ns.PET_FAMILIES[id]
    if not fam then
        return ""
    end
    local foods = {}
    for _, bit in ipairs({ 1, 2, 4, 8, 16, 32 }) do
        if fam[1] % (bit * 2) >= bit then
            foods[#foods + 1] = ns.L["FOOD_" .. bit]
        end
    end
    return table.concat(foods, ", ")
end

-- Beasts of a family the player can tame now (level at most the player's),
-- highest level first; at the same level rares first, then normals, then
-- rare elites and elites (harder to tame alone).
local RARITY_ORDER = { [4] = 0, [0] = 1, [2] = 2, [1] = 3 }
function ns.TameableBeasts(family, playerLevel, count)
    local list = {}
    for _, b in ipairs(ns.PET_BEASTS) do
        if b[2] == family and b[5] <= playerLevel then
            list[#list + 1] = b
        end
    end
    table.sort(list, function(a, b)
        if a[5] ~= b[5] then
            return a[5] > b[5]
        end
        local ra, rb = RARITY_ORDER[a[3]] or 2, RARITY_ORDER[b[3]] or 2
        if ra ~= rb then
            return ra < rb
        end
        return a[6] < b[6]
    end)
    local result, seen = {}, {}
    for _, b in ipairs(list) do
        if not seen[b[9]] then
            seen[b[9]] = true
            result[#result + 1] = b
            if #result >= (count or 2) then
                break
            end
        end
    end
    return result
end

local function Known(beast, spell)
    for _, s in ipairs(beast[8]) do
        if s == spell then
            return true
        end
    end
    return false
end

-- Beast that teaches a given rank and that the player can tame now: not
-- elite if possible, then the highest level.
function ns.BeastTeaching(spell, playerLevel)
    local best
    for _, b in ipairs(ns.PET_BEASTS) do
        if b[5] <= playerLevel and Known(b, spell) then
            local elite = (b[3] == 1 or b[3] == 2) and 1 or 0
            local bestElite = best and ((best[3] == 1 or best[3] == 2) and 1 or 0)
            if not best or elite < bestElite or (elite == bestElite and b[5] > best[5]) then
                best = b
            end
        end
    end
    return best
end

-- Abilities to teach a pet of this family at this pet level: the best rank
-- it can learn, and a beast the player can tame to learn it from.
-- Returns { { ability = id, rank = n, spell = id, tp = n, beast = entry or nil }, ... }
function ns.AbilityPlan(family, petLevel, playerLevel)
    local plan = {}
    for id, ab in pairs(ns.PET_ABILITIES) do
        if not ab.passive and not SKIP[id] then
            local forFamily = false
            for _, f in ipairs(ab.families) do
                if f == family then
                    forFamily = true
                    break
                end
            end
            if forFamily then
                local best
                for _, r in ipairs(ab.ranks) do
                    if r[3] <= petLevel and (not best or r[2] > best[2]) then
                        best = r
                    end
                end
                if best then
                    plan[#plan + 1] = { ability = id, rank = best[2], spell = best[1], tp = best[4],
                        beast = ns.BeastTeaching(best[1], playerLevel) }
                end
            end
        end
    end
    table.sort(plan, function(a, b)
        local oa, ob = ORDER[a.ability] or 5, ORDER[b.ability] or 5
        if oa ~= ob then
            return oa < ob
        end
        return a.ability < b.ability
    end)
    return plan
end

-- The player's current pet: family ID (or nil), level, name.
function ns.CurrentPet()
    if not (UnitExists and UnitExists("pet")) then
        return nil
    end
    local familyName = UnitCreatureFamily and UnitCreatureFamily("pet")
    return ns.PetFamilyID(familyName), UnitLevel("pet") or 1, familyName
end

function ns.HasLoneWolf()
    return IsPlayerSpell and IsPlayerSpell(ns.LONE_WOLF) or false
end

-- "Name (Zone, level 18-19, rare, attack 1.3 s)"
function ns.BeastText(b)
    local L = ns.L
    local details = {}
    local zone = b[7][1] and ns.ZoneName and ns.ZoneName(b[7][1])
    if zone then
        details[#details + 1] = zone
    end
    local level = b[4] == b[5] and tostring(b[4]) or (b[4] .. "-" .. b[5])
    details[#details + 1] = string.format(L["PETS_LEVEL"], level)
    if b[3] == 4 or b[3] == 2 then
        details[#details + 1] = L["PETS_RARE"]
    end
    if b[3] == 1 or b[3] == 2 then
        details[#details + 1] = L["PETS_ELITE"]
    end
    if b[6] and b[6] < 2000 then
        local fast = string.format(L["PETS_FAST"], b[6] / 1000)
        if rawget(L, "DECIMAL") then
            fast = fast:gsub("(%d)%.(%d)", "%1" .. L["DECIMAL"] .. "%2")
        end
        details[#details + 1] = fast
    end
    local name = (ns.PET_NAMES_FR and ns.PET_NAMES_FR[b[1]]) or b[9]
    return string.format("%s (%s)", name, table.concat(details, ", "))
end

-- Some zone names come from the game as "Name (English name)": keep
-- the player's language only.
function ns.ZoneName(areaID)
    local info = C_Map and C_Map.GetAreaInfo and C_Map.GetAreaInfo(areaID)
    if type(info) == "table" then
        info = info.name
    end
    if type(info) == "string" then
        local locale = GetLocale and GetLocale() or "enUS"
        if locale ~= "enUS" and locale ~= "enGB" then
            local base, inner = info:match("^(.-)%s*%(([%a%s'%-]+)%)$")
            if base and base ~= "" and inner and not inner:find("[\128-\255]") then
                info = base
            end
        end
        if locale == "frFR" and info == "Thunder Bluff" then
            info = "Les Pitons-du-Tonnerre"
        end
    end
    return info
end
