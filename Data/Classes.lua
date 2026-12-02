local _, ns = ...

----------------------------------------------------------------------
-- What each class and specialization keeps up before a fight in
-- WoW Forever. Sources: the Wowhead Forever class ability and talent
-- lists (2 December 2026) and Blizzard's Forever class deep dives:
-- one-hour Blessings, Kings baseline, Salvation no longer a Blessing;
-- Divine Spirit baseline at 30; 60-minute Shaman imbues that stack with
-- stones and oils; Water Shield (Restoration talent); Firestone and
-- Spellstone now weapon imbues; poisons stack with stones; Omen of
-- Clarity now passive; Trueshot Aura with new lower ranks.
--
-- Check kinds (see Classes.lua):
--   hunter     the original Hunter Ready checks (keys kept for settings)
--   selfbuff   one of the groups must be on you (mine: cast by you)
--   groupbuff  you and your group members in range need it
--   groupaura  one group member must carry it from you (Oath of Light)
--   weapon     temporary weapon enchant (poison, imbue, stone, firestone)
--   bagitem    an item to keep in your bags, made by a spell of yours
--   reagent    a reagent to keep in stock for a spell you know
--              (groupOnly: only in a group, for the group versions)
--   stance, fury, demon, soulstone, totems: one-off rules
--
-- context = only checked with an enemy targeted, inside a dungeon or
-- raid, or during a ready check (option in the settings).
-- default = false: turned off until the player turns it on.
----------------------------------------------------------------------

-- Specializations in the order of the talent tabs.
ns.CLASS_ORDER = { "WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST", "SHAMAN", "MAGE", "WARLOCK", "DRUID" }

ns.SPECS = {
    WARRIOR = { "arms", "fury", "protection" },
    PALADIN = { "holy", "protection", "retribution" },
    HUNTER = { "beastmastery", "marksmanship", "survival" },
    ROGUE = { "assassination", "combat", "subtlety" },
    PRIEST = { "discipline", "holy", "shadow" },
    SHAMAN = { "elemental", "enhancement", "restoration" },
    MAGE = { "arcane", "fire", "frost" },
    WARLOCK = { "affliction", "demonology", "destruction" },
    DRUID = { "balance", "feraldps", "feraltank", "restoration" },
}

-- Talent tab -> specialization (Druid: the Feral tab defaults to damage).
ns.SPEC_BY_TAB = {
    DRUID = { "balance", "feraldps", "restoration" },
}

local STONE_MH = { key = "stone_mh", kind = "weapon", slot = 16, source = "stone", default = false }
local STONE_OH = { key = "stone_oh", kind = "weapon", slot = 17, source = "stone", default = false }

local MIGHT_CLASSES = { WARRIOR = true, ROGUE = true, HUNTER = true }
ns.BLESSING_FOR_CLASS = function(class)
    if MIGHT_CLASSES[class] then
        return { "BLESS_MIGHT", "BLESS_KINGS", "BLESS_WISDOM" }
    end
    return { "BLESS_WISDOM", "BLESS_KINGS", "BLESS_MIGHT" }
end

local BLESSINGS = { "BLESS_MIGHT", "BLESS_WISDOM", "BLESS_KINGS", "GBLESS_MIGHT", "GBLESS_WISDOM", "GBLESS_KINGS" }
local PAL_AURAS = { "DEVOTION", "RETRIBUTION", "CONCENTRATION", "FIRE_RES", "FROST_RES", "SHADOW_RES" }

ns.CLASS_CHECKS = {
    HUNTER = {
        { key = "aspect", kind = "hunter" },
        { key = "pet", kind = "hunter" },
        { key = "happy", kind = "hunter" },
        { key = "pethp", kind = "hunter" },
        { key = "ammo", kind = "hunter" },
        { key = "mark", kind = "hunter" },
        { key = "trueshot", kind = "hunter" },
        STONE_MH,
    },
    WARRIOR = {
        { key = "w_shout", kind = "selfbuff", groups = { "BATTLE_SHOUT" }, context = true },
        { key = "w_stance", kind = "stance", context = true, prefer = {
            arms = { "BATTLE_STANCE" },
            fury = { "BERSERKER_STANCE", "BATTLE_STANCE" },
            protection = { "DEFENSIVE_STANCE" },
        } },
        STONE_MH, STONE_OH,
    },
    PALADIN = {
        { key = "p_aura", kind = "selfbuff", mine = true, groups = PAL_AURAS, prefer = {
            holy = { "CONCENTRATION", "DEVOTION" },
            protection = { "DEVOTION", "RETRIBUTION" },
            retribution = { "RETRIBUTION", "DEVOTION" },
        } },
        { key = "p_fury", kind = "fury", groups = { "RIGHTEOUS_FURY" } },
        { key = "p_bless", kind = "selfbuff", mine = true, groups = BLESSINGS, prefer = {
            holy = { "BLESS_WISDOM", "BLESS_KINGS", "BLESS_MIGHT" },
            protection = { "BLESS_KINGS", "BLESS_MIGHT", "BLESS_WISDOM" },
            retribution = { "BLESS_MIGHT", "BLESS_KINGS", "BLESS_WISDOM" },
        } },
        { key = "p_group", kind = "groupbuff", mine = true, others = true, groups = BLESSINGS, byClass = true,
            multi = { BLESS_MIGHT = "GBLESS_MIGHT", BLESS_WISDOM = "GBLESS_WISDOM", BLESS_KINGS = "GBLESS_KINGS" },
            reagent = "SYMBOL_OF_KINGS" },
        { key = "p_oath", kind = "groupaura", groups = { "OATH" }, specs = { "holy" } },
        { key = "p_symbols", kind = "reagent", items = "SYMBOL_OF_KINGS", min = 10, groupOnly = true,
            needs = { "GBLESS_MIGHT", "GBLESS_WISDOM", "GBLESS_KINGS" } },
        STONE_MH,
    },
    ROGUE = {
        { key = "r_poison_mh", kind = "weapon", slot = 16, source = "poison",
            prefer = { "INSTANT_POISON", "WOUND_POISON", "DEADLY_POISON", "MINDNUMBING_POISON", "CRIPPLING_POISON" } },
        { key = "r_poison_oh", kind = "weapon", slot = 17, source = "poison",
            prefer = { "DEADLY_POISON", "INSTANT_POISON", "CRIPPLING_POISON", "WOUND_POISON", "MINDNUMBING_POISON" } },
        { key = "r_flash", kind = "reagent", items = "FLASH_POWDER", min = 5, needs = { "VANISH" } },
        { key = "r_blind", kind = "reagent", items = "BLINDING_POWDER", min = 3, needs = { "BLIND" }, default = false },
        STONE_MH, STONE_OH,
    },
    PRIEST = {
        { key = "pr_fort", kind = "groupbuff", groups = { "FORTITUDE", "PRAYER_FORTITUDE" },
            single = "FORTITUDE", multi = "PRAYER_FORTITUDE", reagent = "CANDLES" },
        { key = "pr_spirit", kind = "groupbuff", groups = { "DIVINE_SPIRIT", "PRAYER_SPIRIT" },
            single = "DIVINE_SPIRIT", multi = "PRAYER_SPIRIT", reagent = "CANDLES" },
        { key = "pr_inner", kind = "selfbuff", groups = { "INNER_FIRE" } },
        { key = "pr_shadowform", kind = "selfbuff", groups = { "SHADOWFORM" }, shapeshift = true, specs = { "shadow" } },
        { key = "pr_shadowprot", kind = "groupbuff", groups = { "SHADOW_PROT", "PRAYER_SHADOW" },
            single = "SHADOW_PROT", multi = "PRAYER_SHADOW", reagent = "CANDLES", default = false },
        { key = "pr_candles", kind = "reagent", items = "CANDLES", min = 5, groupOnly = true,
            needs = { "PRAYER_FORTITUDE", "PRAYER_SPIRIT" } },
    },
    SHAMAN = {
        { key = "s_imbue", kind = "weapon", slot = 16, source = "imbue",
            groups = { "ROCKBITER", "FLAMETONGUE", "FROSTBRAND", "WINDFURY" }, prefer = {
                elemental = { "FLAMETONGUE", "ROCKBITER" },
                enhancement = { "WINDFURY", "ROCKBITER", "FLAMETONGUE" },
                restoration = { "FLAMETONGUE", "ROCKBITER" },
            } },
        { key = "s_shield", kind = "selfbuff", groups = { "LIGHTNING_SHIELD", "WATER_SHIELD" }, prefer = {
            restoration = { "WATER_SHIELD", "LIGHTNING_SHIELD" },
        } },
        { key = "s_totems", kind = "totems" },
        { key = "s_ankh", kind = "reagent", items = "ANKH", min = 1, needs = { "REINCARNATION" } },
        STONE_MH,
    },
    MAGE = {
        { key = "m_int", kind = "groupbuff", groups = { "ARCANE_INT", "ARCANE_BRIL" },
            single = "ARCANE_INT", multi = "ARCANE_BRIL", reagent = "ARCANE_POWDER" },
        { key = "m_armor", kind = "selfbuff", groups = { "MAGE_ARMOR", "ICE_ARMOR", "FROST_ARMOR" }, prefer = {
            arcane = { "MAGE_ARMOR", "ICE_ARMOR", "FROST_ARMOR" },
            fire = { "MAGE_ARMOR", "ICE_ARMOR", "FROST_ARMOR" },
            frost = { "ICE_ARMOR", "FROST_ARMOR", "MAGE_ARMOR" },
        } },
        { key = "m_barrier", kind = "selfbuff", groups = { "ICE_BARRIER" }, specs = { "frost" }, context = true, status = "warn" },
        { key = "m_gem", kind = "bagitem", items = "MANA_GEMS", create = { "MANA_RUBY", "MANA_CITRINE", "MANA_JADE", "MANA_AGATE" } },
        { key = "m_water", kind = "bagitem", items = "CONJURED_WATER", min = 10, status = "warn", create = { "CONJURE_WATER" } },
        { key = "m_powder", kind = "reagent", items = "ARCANE_POWDER", min = 5, groupOnly = true, needs = { "ARCANE_BRIL" } },
    },
    WARLOCK = {
        { key = "l_demon", kind = "demon", prefer = {
            affliction = { "SUMMON_SUCCUBUS", "SUMMON_INCUBUS", "SUMMON_FELHUNTER", "SUMMON_VOID", "SUMMON_IMP" },
            demonology = { "SUMMON_FELHUNTER", "SUMMON_VOID", "SUMMON_SUCCUBUS", "SUMMON_IMP" },
            destruction = { "SUMMON_IMP", "SUMMON_SUCCUBUS", "SUMMON_VOID" },
        } },
        { key = "l_armor", kind = "selfbuff", groups = { "DEMON_ARMOR", "DEMON_SKIN" } },
        { key = "l_link", kind = "selfbuff", groups = { "SOUL_LINK" }, needPet = true },
        { key = "l_healthstone", kind = "bagitem", items = "HEALTHSTONES", create = { "HEALTHSTONE" } },
        { key = "l_soulstone", kind = "soulstone" },
        { key = "l_stone", kind = "weapon", slot = 16, source = "lockstone", prefer = {
            affliction = { "SPELLSTONE", "FIRESTONE" },
            demonology = { "SPELLSTONE", "FIRESTONE" },
            destruction = { "FIRESTONE", "SPELLSTONE" },
        } },
        { key = "l_shards", kind = "reagent", items = "SOUL_SHARD", min = 3, needs = { "SUMMON_VOID" } },
    },
    DRUID = {
        { key = "d_mark", kind = "groupbuff", groups = { "MARK_WILD", "GIFT_WILD" },
            single = "MARK_WILD", multi = "GIFT_WILD", reagent = "WILD_REAGENTS" },
        { key = "d_thorns", kind = "selfbuff", groups = { "THORNS" }, specs = { "feraltank" } },
        { key = "d_form", kind = "selfbuff", shapeshift = true, context = true, status = "warn",
            specs = { "balance", "feraldps", "feraltank" }, prefer = {
                balance = { "MOONKIN" },
                feraldps = { "CAT" },
                feraltank = { "DIRE_BEAR", "BEAR" },
            } },
        { key = "d_reagent", kind = "reagent", items = "WILD_REAGENTS", min = 5, groupOnly = true, needs = { "GIFT_WILD" } },
        STONE_MH,
    },
}

-- Item families for the weapon checks, by source.
ns.WEAPON_ITEMS = {
    poison = { "INSTANT_POISON", "DEADLY_POISON", "WOUND_POISON", "CRIPPLING_POISON", "MINDNUMBING_POISON" },
    stone = { "SHARPENING_STONES", "WEIGHTSTONES", "WIZARD_OILS", "MANA_OILS" },
    lockstone = { "FIRESTONES", "SPELLSTONES" },
}

-- Item family made by each Warlock stone spell.
ns.LOCKSTONE_ITEMS = { FIRESTONE = "FIRESTONES", SPELLSTONE = "SPELLSTONES" }

-- Classic enchant IDs, used when the game gives the enchant but no tooltip.
ns.ENCHANT_IDS = {
    poison = { 323, 324, 325, 623, 624, 625, 7, 8, 626, 627, 2630, 703, 704, 705, 706, 22, 603, 35, 23, 643 },
    imbue = { 1, 6, 29, 503, 683, 1663, 1664, 3, 4, 5, 523, 1665, 1666, 2, 12, 524, 1667, 1668, 283, 284, 525, 1669 },
    stone = { 40, 13, 14, 19, 20, 1643, 2506, 2713, 2623, 2624, 2626, 2628, 2629, 2625, 2627, 2685 },
}
