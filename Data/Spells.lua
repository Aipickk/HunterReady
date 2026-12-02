local _, ns = ...

-- Spell groups for WoW Forever, from the Wowhead Forever database (class
-- ability and talent lists, read on 2 December 2026). Every rank is listed by
-- its spell ID: names come from the game in the client's language. "level" is
-- the level at which the first rank is learned (talents: 0).

ns.SPELL_GROUPS = {
    BATTLE_SHOUT = { level = 1, ids = { 6673, 5242, 6192, 11549, 11550, 11551, 25289 } }, -- Battle Shout
    BATTLE_STANCE = { level = 1, ids = { 2457 } }, -- Battle Stance
    BERSERKER_STANCE = { level = 30, ids = { 2458 } }, -- Berserker Stance
    DEVOTION = { level = 1, ids = { 465, 10290, 643, 10291, 1032, 10292, 10293 } }, -- Devotion Aura
    RETRIBUTION = { level = 16, ids = { 7294, 10298, 10299, 10300, 10301 } }, -- Retribution Aura
    CONCENTRATION = { level = 22, ids = { 19746 } }, -- Concentration Aura
    FIRE_RES = { level = 36, ids = { 19891, 19899, 19900 } }, -- Fire Resistance Aura
    FROST_RES = { level = 32, ids = { 19888, 19897, 19898 } }, -- Frost Resistance Aura
    SHADOW_RES = { level = 28, ids = { 19876, 19895, 19896 } }, -- Shadow Resistance Aura
    RIGHTEOUS_FURY = { level = 10, ids = { 25780 } }, -- Righteous Fury
    BLESS_MIGHT = { level = 4, ids = { 19740, 19834, 19835, 19836, 19837, 19838, 25291 } }, -- Blessing of Might
    BLESS_WISDOM = { level = 14, ids = { 19742, 19850, 19852, 19853, 19854, 25290 } }, -- Blessing of Wisdom
    BLESS_KINGS = { level = 20, ids = { 20217 } }, -- Blessing of Kings
    GBLESS_MIGHT = { level = 52, ids = { 25782, 25916 } }, -- Greater Blessing of Might
    GBLESS_WISDOM = { level = 54, ids = { 25894, 25918 } }, -- Greater Blessing of Wisdom
    GBLESS_KINGS = { level = 60, ids = { 25898 } }, -- Greater Blessing of Kings
    OATH = { level = 0, ids = { 1328548 } }, -- Oath of Light
    BEAST = { level = 30, ids = { 13161, 1299445, 1299446, 1299447 } }, -- Aspect of the Beast
    TRUESHOT = { level = 25, ids = { 1299346, 1299348, 19506, 20905, 20906 } }, -- Trueshot Aura
    FORTITUDE = { level = 1, ids = { 1243, 1244, 1245, 2791, 10937, 10938 } }, -- Power Word: Fortitude
    PRAYER_FORTITUDE = { level = 48, ids = { 21562, 21564 } }, -- Prayer of Fortitude
    DIVINE_SPIRIT = { level = 30, ids = { 14752, 14818, 14819, 27841 } }, -- Divine Spirit
    PRAYER_SPIRIT = { level = 60, ids = { 27681 } }, -- Prayer of Spirit
    INNER_FIRE = { level = 12, ids = { 588, 7128, 602, 1006, 10951, 10952 } }, -- Inner Fire
    SHADOWFORM = { level = 0, ids = { 15473 } }, -- Shadowform
    SHADOW_PROT = { level = 30, ids = { 976, 10957, 10958 } }, -- Shadow Protection
    PRAYER_SHADOW = { level = 56, ids = { 27683 } }, -- Prayer of Shadow Protection
    ROCKBITER = { level = 1, ids = { 8017, 8018, 8019, 10399, 16314, 16315, 16316 } }, -- Rockbiter Weapon
    FLAMETONGUE = { level = 10, ids = { 8024, 8027, 8030, 16339, 16341, 16342 } }, -- Flametongue Weapon
    FROSTBRAND = { level = 20, ids = { 8033, 8038, 10456, 16355, 16356 } }, -- Frostbrand Weapon
    WINDFURY = { level = 30, ids = { 8232, 8235, 10486, 16362 } }, -- Windfury Weapon
    LIGHTNING_SHIELD = { level = 8, ids = { 324, 325, 905, 945, 8134, 10431, 10432 } }, -- Lightning Shield
    WATER_SHIELD = { level = 20, ids = { 408510 } }, -- Water Shield
    REINCARNATION = { level = 30, ids = { 20608 } }, -- Reincarnation
    SEARING = { level = 10, ids = { 3599, 6363, 6364, 6365, 10437, 10438 } }, -- Searing Totem
    STRENGTH_EARTH = { level = 10, ids = { 8075, 8160, 8161, 10442, 25361 } }, -- Strength of Earth Totem
    STONESKIN = { level = 4, ids = { 8071, 8154, 8155, 10406, 10407, 10408 } }, -- Stoneskin Totem
    HEALING_STREAM = { level = 20, ids = { 5394, 6375, 6377, 10462, 10463 } }, -- Healing Stream Totem
    GRACE_AIR = { level = 42, ids = { 8835, 10627, 25359 } }, -- Grace of Air Totem
    GROUNDING = { level = 30, ids = { 8177 } }, -- Grounding Totem
    ARCANE_INT = { level = 1, ids = { 1459, 1460, 1461, 10156, 10157 } }, -- Arcane Intellect
    ARCANE_BRIL = { level = 56, ids = { 23028 } }, -- Arcane Brilliance
    FROST_ARMOR = { level = 1, ids = { 168, 7300, 7301 } }, -- Frost Armor
    ICE_ARMOR = { level = 30, ids = { 7302, 7320, 10219, 10220 } }, -- Ice Armor
    MAGE_ARMOR = { level = 34, ids = { 6117, 22782, 22783 } }, -- Mage Armor
    ICE_BARRIER = { level = 0, ids = { 11426, 13031, 13032, 13033 } }, -- Ice Barrier
    MANA_AGATE = { level = 28, ids = { 759 } }, -- Conjure Mana Agate
    MANA_JADE = { level = 38, ids = { 3552 } }, -- Conjure Mana Jade
    MANA_CITRINE = { level = 48, ids = { 10053 } }, -- Conjure Mana Citrine
    MANA_RUBY = { level = 58, ids = { 10054 } }, -- Conjure Mana Ruby
    CONJURE_WATER = { level = 4, ids = { 5504, 5505, 5506, 6127, 10138, 10139, 10140 } }, -- Conjure Water
    DEMON_SKIN = { level = 1, ids = { 687, 696 } }, -- Demon Skin
    DEMON_ARMOR = { level = 20, ids = { 706, 1086, 11733, 11734, 11735 } }, -- Demon Armor
    SUMMON_IMP = { level = 1, ids = { 688 } }, -- Summon Imp
    SUMMON_VOID = { level = 10, ids = { 697 } }, -- Summon Voidwalker
    SUMMON_SUCCUBUS = { level = 20, ids = { 712 } }, -- Summon Succubus
    SUMMON_INCUBUS = { level = 20, ids = { 713 } }, -- Summon Incubus
    SUMMON_FELHUNTER = { level = 30, ids = { 691 } }, -- Summon Felhunter
    HEALTHSTONE = { level = 10, ids = { 6201, 6202, 5699, 11729, 11730 } }, -- Create Healthstone
    SOULSTONE = { level = 18, ids = { 693, 20752, 20755, 20756, 20757 } }, -- Create Soulstone
    SPELLSTONE = { level = 36, ids = { 2362, 17727, 17728 } }, -- Create Spellstone
    FIRESTONE = { level = 28, ids = { 6366, 17951, 17952, 17953 } }, -- Create Firestone
    SOUL_LINK = { level = 0, ids = { 19028 } }, -- Soul Link
    DEMONIC_SACRIFICE = { level = 0, ids = { 18788 } }, -- Demonic Sacrifice
    MARK_WILD = { level = 1, ids = { 1126, 5232, 6756, 5234, 8907, 9884, 9885 } }, -- Mark of the Wild
    GIFT_WILD = { level = 50, ids = { 21849, 21850 } }, -- Gift of the Wild
    THORNS = { level = 6, ids = { 467, 782, 1075, 8914, 9756, 9910 } }, -- Thorns
    MOONKIN = { level = 0, ids = { 24858 } }, -- Moonkin Form
    BEAR = { level = 10, ids = { 5487 } }, -- Bear Form
    DIRE_BEAR = { level = 40, ids = { 9634 } }, -- Dire Bear Form
    CAT = { level = 20, ids = { 768 } }, -- Cat Form
    VANISH = { level = 22, ids = { 1856, 1857 } }, -- Vanish
    BLIND = { level = 34, ids = { 2094 } }, -- Blind
    DEFENSIVE_STANCE = { level = 10, ids = { 71 } }, -- Defensive Stance
    SACRIFICE_BUFFS = { level = 0, ids = { 18789, 18790, 18791, 18792 } }, -- Demonic Sacrifice effects (Burning Wish, Fel Stamina, Touch of Shadow, Fel Energy)
}
