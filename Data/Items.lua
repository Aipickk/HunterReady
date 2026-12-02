local _, ns = ...

-- Items, best first, from the Wowhead Forever database (item lists read on
-- 2 December 2026). Names come from the game in the client's language.

ns.ITEMS = {
    -- Warlock (conjured)
    HEALTHSTONES = { 9421, 19012, 19013, 5510, 19010, 19011, 5509, 19008, 19009, 5511, 19006, 19007, 5512, 19004, 19005 },
    SOULSTONES = { 16896, 16895, 16893, 16892, 5232 },
    SPELLSTONES = { 13603, 13602, 5522 },
    FIRESTONES = { 13701, 13700, 13699, 1254 },
    SOUL_SHARD = { 6265 },

    -- Mage (conjured)
    MANA_GEMS = { 8008, 8007, 5513, 5514 },
    CONJURED_WATER = { 8079, 8078, 8077, 3772, 2136, 2288, 5350 },

    -- Rogue poisons (Forever: more charges, they stack with stones)
    INSTANT_POISON = { 8928, 8927, 8926, 6950, 6949, 6947 },
    DEADLY_POISON = { 20844, 8985, 8984, 2893, 2892 },
    WOUND_POISON = { 10922, 10921, 10920, 10918 },
    CRIPPLING_POISON = { 3776, 3775 },
    MINDNUMBING_POISON = { 9186, 6951, 5237 },

    -- Weapon stones and oils (anyone)
    SHARPENING_STONES = { 23122, 18262, 287980, 12404, 7964, 2871, 2863, 2862, 287978 },
    WEIGHTSTONES = { 12643, 7965, 3241, 3240, 3239 },
    WIZARD_OILS = { 23123, 20749, 20750, 20746, 287979, 20744 },
    MANA_OILS = { 20748, 20747, 20745 },

    -- Reagents
    SYMBOL_OF_KINGS = { 21177 },
    CANDLES = { 17029, 17028 },     -- Sacred Candle, Holy Candle
    ARCANE_POWDER = { 17020 },
    WILD_REAGENTS = { 17026, 17021 }, -- Wild Thornroot, Wild Berries
    ANKH = { 17030 },
    FLASH_POWDER = { 5140 },
    BLINDING_POWDER = { 5530 },

    -- Shaman totem tools
    EARTH_TOTEM = { 5175 },
    FIRE_TOTEM = { 5176 },
    WATER_TOTEM = { 5177 },
    AIR_TOTEM = { 5178 },
}

-- Soulstone Resurrection, the effect a used Soulstone leaves on its target.
ns.SOULSTONE_BUFFS = { 20707, 20762, 20763, 20764, 20765 }
