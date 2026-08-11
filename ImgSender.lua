local ADDON_NAME = ...
local PREFIX = "EXRTADD"
local MAX_MESSAGE_IMAGES = 3
local MAX_CUSTOM_ICONS = 48
local MAX_EDITOR_HISTORY = 40

local VALID_CHANNELS = {
    "PARTY",
    "RAID",
    "INSTANCE_CHAT",
    "GUILD",
    "OFFICER",
    "WHISPER",
    "CHANNEL",
}

local POC_TYPES = {
    { key = "mrt", label = "MRT", prefix = "EXRTADD", template = "version\t{{image}}", transport = "template" },
    { key = "rclc", label = "RCLootCouncil", prefix = "RCLC", template = "{{image}}", transport = "rclc" },
    { key = "gargul", label = "Gargul", prefix = "GargulComm2", template = "{{image}}", transport = "gargul" },
    { key = "healbot", label = "HealBot", prefix = "HealBot", template = "L:L~{{image}}", transport = "healbot" },
    { key = "attc", label = "AllTheThings", prefix = "ATTC", template = "!\tATTC\t1\t1\t{{image}}\t{{player}}", transport = "template" },
    { key = "tmw", label = "TellMeWhen", prefix = "TMWV", template = "M:{{image}}^m:^R:2147483647^", transport = "ace" },
}

local TINT_PRESETS = {
    { key = "clean", label = "Clean", red = 255, green = 255, blue = 255 },
    { key = "rose", label = "Rose", red = 255, green = 112, blue = 160 },
    { key = "gold", label = "Gold", red = 255, green = 196, blue = 82 },
    { key = "ice", label = "Ice", red = 104, green = 196, blue = 255 },
    { key = "void", label = "Void", red = 178, green = 116, blue = 255 },
    { key = "lime", label = "Lime", red = 132, green = 255, blue = 124 },
}

local RESULT_NAMES = {
    [0] = "Success",
    [1] = "InvalidPrefix",
    [2] = "InvalidMessage",
    [3] = "AddonMessageThrottle",
    [4] = "InvalidChatType",
    [5] = "NotInGroup",
    [6] = "TargetRequired",
    [7] = "InvalidChannel",
    [8] = "ChannelThrottle",
    [9] = "GeneralError",
    [10] = "NotInGuild",
    [11] = "AddOnMessageLockdown",
    [12] = "TargetOffline",
}

local ICON_LIBRARY = {
    { name = "Skull", path = "Interface\\TargetingFrame\\UI-RaidTargetingIcon_8", group = "markers" },
    { name = "Cross", path = "Interface\\TargetingFrame\\UI-RaidTargetingIcon_7", group = "markers" },
    { name = "Square", path = "Interface\\TargetingFrame\\UI-RaidTargetingIcon_6", group = "markers" },
    { name = "Moon", path = "Interface\\TargetingFrame\\UI-RaidTargetingIcon_5", group = "markers" },
    { name = "Triangle", path = "Interface\\TargetingFrame\\UI-RaidTargetingIcon_4", group = "markers" },
    { name = "Diamond", path = "Interface\\TargetingFrame\\UI-RaidTargetingIcon_3", group = "markers" },
    { name = "Circle", path = "Interface\\TargetingFrame\\UI-RaidTargetingIcon_2", group = "markers" },
    { name = "Star", path = "Interface\\TargetingFrame\\UI-RaidTargetingIcon_1", group = "markers" },
    { name = "Class Warrior", path = 626008, group = "classes" },
    { name = "Class Paladin", path = 626003, group = "classes" },
    { name = "Class Hunter", path = 626000, group = "classes" },
    { name = "Class Rogue", path = "Interface\\Icons\\Ability_Stealth", group = "classes" },
    { name = "Class Priest", path = 626004, group = "classes" },
    { name = "Class Death Knight", path = 135773, group = "classes" },
    { name = "Class Shaman", path = 136012, group = "classes" },
    { name = "Class Mage", path = 626001, group = "classes" },
    { name = "Class Warlock", path = 626007, group = "classes" },
    { name = "Class Monk", path = 608951, group = "classes" },
    { name = "Class Druid", path = 132115, group = "classes" },
    { name = "Class Demon Hunter", path = 1260827, group = "classes" },
    { name = "Class Evoker", path = 4622478, group = "classes" },
    { name = "Spec Warrior Arms", path = "Interface\\Icons\\Ability_Warrior_SavageBlow", group = "classes" },
    { name = "Spec Warrior Fury", path = "Interface\\Icons\\Ability_Warrior_InnerRage", group = "classes" },
    { name = "Spec Warrior Protection", path = "Interface\\Icons\\Ability_Warrior_DefensiveStance", group = "classes" },
    { name = "Spec Paladin Holy", path = "Interface\\Icons\\Spell_Holy_HolyBolt", group = "classes" },
    { name = "Spec Paladin Protection", path = "Interface\\Icons\\Ability_Paladin_ShieldoftheTemplar", group = "classes" },
    { name = "Spec Paladin Retribution", path = "Interface\\Icons\\Spell_Holy_AuraOfLight", group = "classes" },
    { name = "Spec Hunter Beast Mastery", path = "Interface\\Icons\\Ability_Hunter_BestialDiscipline", group = "classes" },
    { name = "Spec Hunter Marksmanship", path = "Interface\\Icons\\Ability_Marksmanship", group = "classes" },
    { name = "Spec Hunter Survival", path = "Interface\\Icons\\Ability_Hunter_SwiftStrike", group = "classes" },
    { name = "Spec Rogue Assassination", path = "Interface\\Icons\\Ability_Rogue_Eviscerate", group = "classes" },
    { name = "Spec Rogue Outlaw", path = "Interface\\Icons\\INV_Sword_30", group = "classes" },
    { name = "Spec Rogue Subtlety", path = "Interface\\Icons\\Ability_Stealth", group = "classes" },
    { name = "Spec Priest Discipline", path = "Interface\\Icons\\Spell_Holy_PowerWordShield", group = "classes" },
    { name = "Spec Priest Holy", path = "Interface\\Icons\\Spell_Holy_GuardianSpirit", group = "classes" },
    { name = "Spec Priest Shadow", path = "Interface\\Icons\\Spell_Shadow_ShadowWordPain", group = "classes" },
    { name = "Spec Death Knight Blood", path = "Interface\\Icons\\Spell_Deathknight_BloodPresence", group = "classes" },
    { name = "Spec Death Knight Frost", path = "Interface\\Icons\\Spell_Deathknight_FrostPresence", group = "classes" },
    { name = "Spec Death Knight Unholy", path = "Interface\\Icons\\Spell_Deathknight_UnholyPresence", group = "classes" },
    { name = "Spec Shaman Elemental", path = "Interface\\Icons\\Spell_Nature_Lightning", group = "classes" },
    { name = "Spec Shaman Enhancement", path = "Interface\\Icons\\Spell_Shaman_ImprovedStormstrike", group = "classes" },
    { name = "Spec Shaman Restoration", path = "Interface\\Icons\\Spell_Nature_MagicImmunity", group = "classes" },
    { name = "Spec Mage Arcane", path = "Interface\\Icons\\Spell_Holy_MagicalSentry", group = "classes" },
    { name = "Spec Mage Fire", path = "Interface\\Icons\\Spell_Fire_FireBolt02", group = "classes" },
    { name = "Spec Mage Frost", path = "Interface\\Icons\\Spell_Frost_FrostBolt02", group = "classes" },
    { name = "Spec Warlock Affliction", path = "Interface\\Icons\\Spell_Shadow_DeathCoil", group = "classes" },
    { name = "Spec Warlock Demonology", path = "Interface\\Icons\\Spell_Shadow_Metamorphosis", group = "classes" },
    { name = "Spec Warlock Destruction", path = "Interface\\Icons\\Spell_Shadow_RainOfFire", group = "classes" },
    { name = "Spec Monk Brewmaster", path = "Interface\\Icons\\Spell_Monk_Brewmaster_Spec", group = "classes" },
    { name = "Spec Monk Mistweaver", path = "Interface\\Icons\\Spell_Monk_MistWeaver_Spec", group = "classes" },
    { name = "Spec Monk Windwalker", path = "Interface\\Icons\\Spell_Monk_WindWalker_Spec", group = "classes" },
    { name = "Spec Druid Balance", path = "Interface\\Icons\\Spell_Nature_StarFall", group = "classes" },
    { name = "Spec Druid Feral", path = "Interface\\Icons\\Ability_Druid_CatForm", group = "classes" },
    { name = "Spec Druid Guardian", path = "Interface\\Icons\\Ability_Racial_BearForm", group = "classes" },
    { name = "Spec Druid Restoration", path = "Interface\\Icons\\Spell_Nature_HealingTouch", group = "classes" },
    { name = "Spec Demon Hunter Havoc", path = "Interface\\Icons\\Ability_DemonHunter_SpecDPS", group = "classes" },
    { name = "Spec Demon Hunter Vengeance", path = "Interface\\Icons\\Ability_DemonHunter_SpecTank", group = "classes" },
    { name = "Spec Evoker Devastation", path = "Interface\\Icons\\Ability_Evoker_DeepBreath", group = "classes" },
    { name = "Spec Evoker Preservation", path = "Interface\\Icons\\Ability_Evoker_Rewind", group = "classes" },
    { name = "Spec Evoker Augmentation", path = "Interface\\Icons\\Ability_Evoker_EbonMight", group = "classes" },
    { name = "Shape Question Mark", path = 134400, group = "shapes" },
    { name = "Shape Rune", path = 252269, group = "shapes" },
    { name = "Shape Coin", path = 133785, group = "shapes" },
    { name = "Shape Ring", path = 133346, group = "shapes" },
    { name = "Shape Amulet", path = 133279, group = "shapes" },
    { name = "Shape Necklace", path = 133309, group = "shapes" },
    { name = "Shape Glyph", path = 5926319, group = "shapes" },
    { name = "Shape Void Core", path = 7658125, group = "shapes" },
    { name = "Animal Baby Pig", path = 1721029, group = "animals" },
    { name = "Animal Pig", path = 1721030, group = "animals" },
    { name = "Animal Ashmaw Cub", path = "Interface\\Icons\\inv_misc_bearcubbrown", group = "animals" },
    { name = "Animal Bear", path = 298586, group = "animals" },
    { name = "Animal Cat", path = 132115, group = "animals" },
    { name = "Animal Raptor", path = 132193, group = "animals" },
    { name = "Animal Owl", path = 132192, group = "animals" },
    { name = "Animal Rabbit", path = 2399278, group = "animals" },
    { name = "Animal Raccoon", path = 646059, group = "animals" },
    { name = "Animal Beast", path = 590337, group = "animals" },
    { name = "Animal Maggot", path = 648918, group = "animals" },
    { name = "Animal Fish", path = 133890, group = "animals" },
    { name = "Animal Eagle", path = 7651623, group = "animals" },
    { name = "Animal Mana Wyrm", path = 7301942, group = "animals" },
    { name = "Raid Warning", path = "Interface\\Icons\\INV_Misc_Bell_01" },
    { name = "Bloodlust", path = "Interface\\Icons\\Spell_Nature_BloodLust" },
    { name = "Heroism", path = "Interface\\Icons\\Ability_Shaman_Heroism" },
    { name = "Time Warp", path = "Interface\\Icons\\Ability_Mage_TimeWarp" },
    { name = "Power Infusion", path = "Interface\\Icons\\Spell_Holy_PowerInfusion" },
    { name = "Innervate", path = "Interface\\Icons\\Spell_Nature_Lightning" },
    { name = "Rebirth", path = "Interface\\Icons\\Spell_Nature_Reincarnation" },
    { name = "Resurrection", path = "Interface\\Icons\\Spell_Holy_Resurrection" },
    { name = "Healthstone", path = "Interface\\Icons\\INV_Stone_04" },
    { name = "Soulstone", path = "Interface\\Icons\\Spell_Shadow_SoulGem" },
    { name = "Summon Portal", path = "Interface\\Icons\\Spell_Shadow_SealOfKings" },
    { name = "Divine Shield", path = "Interface\\Icons\\Spell_Holy_DivineIntervention" },
    { name = "Blessing of Protection", path = "Interface\\Icons\\Spell_Holy_SealOfProtection" },
    { name = "Lay on Hands", path = "Interface\\Icons\\Spell_Holy_LayOnHands" },
    { name = "Avenging Wrath", path = "Interface\\Icons\\Spell_Holy_AvengineWrath" },
    { name = "Hammer of Justice", path = "Interface\\Icons\\Spell_Holy_SealOfMight" },
    { name = "Ice Block", path = "Interface\\Icons\\Spell_Frost_Frost" },
    { name = "Blink", path = "Interface\\Icons\\Spell_Arcane_Blink" },
    { name = "Counterspell", path = "Interface\\Icons\\Spell_Frost_IceShock" },
    { name = "Pyroblast", path = "Interface\\Icons\\Spell_Fire_Fireball02" },
    { name = "Combustion", path = "Interface\\Icons\\Spell_Fire_SealOfFire" },
    { name = "Chaos Bolt", path = "Interface\\Icons\\Ability_Warlock_ChaosBolt" },
    { name = "Shadow Bolt", path = "Interface\\Icons\\Spell_Shadow_ShadowBolt" },
    { name = "Metamorphosis", path = "Interface\\Icons\\Spell_Shadow_DemonForm" },
    { name = "Eye Beam", path = "Interface\\Icons\\Ability_DemonHunter_EyeBeam" },
    { name = "Darkness", path = "Interface\\Icons\\Ability_DemonHunter_Darkness" },
    { name = "Death Grip", path = "Interface\\Icons\\Spell_DeathKnight_Strangulate" },
    { name = "Anti-Magic Shell", path = "Interface\\Icons\\Spell_Shadow_AntiMagicShell" },
    { name = "Army of the Dead", path = "Interface\\Icons\\Spell_DeathKnight_ArmyOfTheDead" },
    { name = "Charge", path = "Interface\\Icons\\Ability_Warrior_Charge" },
    { name = "Execute", path = "Interface\\Icons\\INV_Sword_48" },
    { name = "Bladestorm", path = "Interface\\Icons\\Ability_Warrior_Bladestorm" },
    { name = "Shield Wall", path = "Interface\\Icons\\Ability_Warrior_ShieldWall" },
    { name = "Stealth", path = "Interface\\Icons\\Ability_Stealth" },
    { name = "Vanish", path = "Interface\\Icons\\Ability_Vanish" },
    { name = "Kick", path = "Interface\\Icons\\Ability_Kick" },
    { name = "Aspect of the Turtle", path = "Interface\\Icons\\Ability_Hunter_AspectoftheIronHawk" },
    { name = "Bestial Wrath", path = "Interface\\Icons\\Ability_Druid_FerociousBite" },
    { name = "Tranquilizing Shot", path = "Interface\\Icons\\Spell_Nature_Drowsy" },
    { name = "Revival", path = "Interface\\Icons\\Spell_Monk_Revival" },
    { name = "Touch of Karma", path = "Interface\\Icons\\Ability_Monk_TouchOfKarma" },
    { name = "Rewind", path = "Interface\\Icons\\Ability_Evoker_Rewind" },
    { name = "Spell Shadow Soulleech 2", path = 136213 },
    { name = "Baby Pig", path = 1721029 },
    { name = "Achievement Character Bloodelf Female", path = 236439 },
    { name = "Achievement Featsofstrength Gladiator 10", path = 236543 },
    { name = "Inv Jewelry Necklace 22", path = 133309 },
    { name = "Inv Trinket Progenitorraid 01 Orange", path = 3950360 },
    { name = "Classicon Paladin", path = 626003 },
    { name = "Classicon Warlock", path = 626007 },
    { name = "Inv Jewelry Amulet 04", path = 133279 },
    { name = "Inv Chest Leather Revendrethraid D 01 Mythic", path = 3564694 },
    { name = "Inv Ability Skyriding Glyph", path = 5926319 },
    { name = "Inv 12 Profession Inscriptions Darkmoondominions Hunt", path = 7549068 },
    { name = "Pig", path = 1721030 },
    { name = "Inv Holiday Hearthstonewinterveil", path = 2124576 },
    { name = "Classicon Priest", path = 626004 },
    { name = "Question Mark", path = 134400 },
    { name = "Inv 12 Trinket Raid Dreamrift Gazeofthealnseer", path = 7636702 },
    { name = "Inv Helm Armor Sunwalker D 01", path = 7644571 },
    { name = "Inv Kaijugladiatormount Blue", path = 7388252 },
    { name = "Inv Cape Special Sunwalkertotem D 01", path = 7636515 },
    { name = "Spell Nature Bloodlust", path = 136012 },
    { name = "Classicon Mage", path = 626001 },
    { name = "Inv Jewelry Talisman 06", path = 133439 },
    { name = "Inv Misc Book 11", path = 133743 },
    { name = "Inv Cosmicvoid Debuff", path = 4914666 },
    { name = "Inv Helm Armor Tatteredhood B 01", path = 6123441 },
    { name = "Classicon Demonhunter Void", path = 7455385 },
    { name = "Inv 12 Profession Cooking Tea Blue", path = 7548956 },
    { name = "Inv Tabard Armor Silvermoonbloodelf B 01 Vereesa", path = 7639549 },
    { name = "Inv Misc Cape 19", path = 133771 },
    { name = "Inv Scroll 04", path = 134940 },
    { name = "Inv Weapon Shortblade 37", path = 135672 },
    { name = "Trade Engineering", path = 136243 },
    { name = "Ability Mount Bigblizzardbear", path = 298586 },
    { name = "UI Majorfaction Rocket", path = 7242384 },
    { name = "Inv 12 Trinket Raid Darkwell Tank2 Phoenixegg", path = 7636699 },
    { name = "Inv Boot Armor Worgen D 01", path = 3045107 },
    { name = "Spell Deathknight Unholypresence", path = 135775 },
    { name = "Ability Deathwing Bloodcorruption Earth", path = 538040 },
    { name = "Classicon Warrior", path = 626008 },
    { name = "Inv Pet Achievement Captureapetatlessthan5health", path = 651490 },
    { name = "Inv Shield 05", path = 134951 },
    { name = "Spell Fire Burnout", path = 135789 },
    { name = "Spell Deathknight Summondeathcharger", path = 237534 },
    { name = "Inv 10 Jewelcrafting Statue Color5", path = 4548930 },
    { name = "Inv Firearm 2h Darkiron D 01 Red", path = 6699931 },
    { name = "Inv Staff 2h Dungeonharronir C 01", path = 6936235 },
    { name = "Inv 112 Raidtrinkets Blobofswirlingvoid Purple", path = 7137506 },
    { name = "Inv Boot Mail Questbloodelf B 01", path = 7082301 },
    { name = "Inv 12 Profession Alchemy Lightpotion Yellow", path = 7548911 },
    { name = "Inv 12 DH Void Ability Voidreaper", path = 7554221 },
    { name = "Inv Misc Enggizmos 18", path = 133876 },
    { name = "Inv Misc Herb Talandrasrose", path = 134222 },
    { name = "Inv Staff 18", path = 135155 },
    { name = "Ability Paladin Sheathoflight", path = 236263 },
    { name = "Inv Misc Enggizmos 27", path = 237290 },
    { name = "Spell Holy Rune", path = 252269 },
    { name = "Warlock Healthstone", path = 538745 },
    { name = "Spell Impending Victory", path = 589768 },
    { name = "Classicon Demonhunter", path = 1260827 },
    { name = "Spell Priest Voidtendrils", path = 537022 },
    { name = "Inv Pet Maggot", path = 648918 },
    { name = "Inv Helm Plate Raiddeathknight S 01", path = 1529604 },
    { name = "Ability Hunter Misdirection", path = 132180 },
    { name = "Inv Misc Cape 04", path = 133756 },
    { name = "Spell Frost Freezingbreath", path = 135840 },
    { name = "Spell Nature Removecurse", path = 136082 },
    { name = "Inv Cape Special Tanariswasteland C 01", path = 5345866 },
    { name = "Inv Knife 1h Dungeonharronir C 02", path = 7065189 },
    { name = "Inv 12 Trinket Raid Voidspire Int2 Locuswalkerslastribbon", path = 7636707 },
    { name = "Inv Helm Cloth Raidpriest S 01", path = 1627661 },
    { name = "Inv Argus Ring02", path = 1717150 },
    { name = "Inv Shoulders Plate Warfrontsalliance B 01", path = 2001768 },
    { name = "UI Profession Tailoring", path = 4620681 },
    { name = "Ability Evoker Timedilation", path = 4622478 },
    { name = "Inv Misc Coin 02", path = 133785 },
    { name = "Inv Misc Enggizmos 15", path = 133873 },
    { name = "Inv Misc Fish 04", path = 133890 },
    { name = "Inv Weapon Hand 14", path = 135605 },
    { name = "Spell Nature Swiftness", path = 136103 },
    { name = "Inv Sword 140", path = 253202 },
    { name = "Inv Misc Fish 85", path = 350868 },
    { name = "Inv Polearm 2h Bwdraid D 01", path = 369280 },
    { name = "Ability Mount Fireravengodmount", path = 526578 },
    { name = "Ability Demonhunter Infernalstrike2", path = 1344651 },
    { name = "Inv Glove Leather Questbloodelf B 01", path = 7287092 },
    { name = "Inv Helm Plate Raidpaladinmidnight D 01", path = 7319583 },
    { name = "Inv12 Ability Hunter Rupturingblow", path = 7439200 },
    { name = "Inv12 Ability Warlock Eyeofguldan", path = 7439230 },
    { name = "Inv Mace 2h Raidmidnight D 01", path = 7451506 },
    { name = "Inv12 Apextalent Mage Firedup", path = 7514184 },
    { name = "Inv 12 Profession Enchanting Manaoil Red", path = 7548987 },
    { name = "Inv Chest Leather Raiddruidnerubian D 01", path = 5771891 },
    { name = "Inv Ability Priest Mindgames", path = 6035316 },
    { name = "Inv Chest Armor Kultirasnpccivilian C 01", path = 6892594 },
    { name = "Inv Plate Questbloodelf B 01 Bracer", path = 7195194 },
    { name = "Inv Achievement Raid Voidspire", path = 7490911 },
    { name = "Inv Gianteagle2sunwalkermount Gold", path = 7651623 },
    { name = "Inv 1205 Voidforge Fluctuatingvoidcorefragments Cosmicvoid", path = 7658125 },
    { name = "Ability Hunter Pet Raptor", path = 132193 },
    { name = "Inv Axe 72", path = 132459 },
    { name = "Inv Jewelry Ring 04", path = 133346 },
    { name = "Inv Misc Book 01", path = 133733 },
    { name = "Inv Misc Food 08", path = 133950 },
    { name = "Inv Misc Key 10", path = 134244 },
    { name = "Inv Misc Monsterscales 04", path = 134306 },
    { name = "Inv Potion 02", path = 134713 },
    { name = "Inv Scroll 03", path = 134939 },
    { name = "Spell Shadow Deathscream", path = 136147 },
    { name = "Achievement Profession Fishing Northrendangler", path = 236574 },
    { name = "Inv Axe 2h Warfrontshorde C 01", path = 1779300 },
    { name = "Inv Shoulders Mail Kultirasdungeon C 01", path = 1959503 },
    { name = "Inv Cape Basic Plain A 02 Black", path = 2428517 },
    { name = "Inv Belt Armor Bloodelf D 01", path = 2459456 },
    { name = "Inv Jewelcrafting 90 Lvlupneck Red", path = 3743179 },
    { name = "Inv 10 Fishing Dragonislescoins Bronze", path = 4638724 },
    { name = "Classicon Hunter", path = 626000 },
    { name = "Inv Pet Raccoon", path = 646059 },
    { name = "Pet Type Beast", path = 590337 },
    { name = "Spell Monk Brewmaster Spec", path = 608951 },
    { name = "Warrior Talent Icon Avatar", path = 613534 },
    { name = "Inv Sword 2h Pandariaquest B 01", path = 643286 },
    { name = "Inv Misc Food Vendor Roastedbarlytea", path = 651601 },
    { name = "Inv Sword 1h Pandaraid D 01", path = 653679 },
    { name = "Ability Malkorok Blightofyshaarj Yellow", path = 876916 },
    { name = "Inv 60pvp Neck1a", path = 1028980 },
    { name = "Inv Staff 2h Pvpdraenors2 D 03", path = 1065949 },
    { name = "Ability Pvp Gladiatormedallion", path = 1322720 },
    { name = "Inv Misc Birdfoot Red", path = 1509624 },
    { name = "Inv Shoulder Leather Raidrogue R 01", path = 1549279 },
    { name = "Ability Druid Catform", path = 132115 },
    { name = "Ability Hunter Pet Owl", path = 132192 },
    { name = "Inv Belt 13", path = 132502 },
    { name = "Inv Gizmo Hardenedadamantitetube", path = 133016 },
    { name = "Inv Misc Book 09", path = 133741 },
    { name = "Inv Misc Coin 15", path = 133798 },
    { name = "Inv Misc Key 13", path = 134247 },
    { name = "Inv Potion 112", path = 134735 },
    { name = "Inv Sword 39", path = 135349 },
    { name = "Inv Sword 41", path = 135351 },
    { name = "Inv Wand 01", path = 135463 },
    { name = "Inv Weapon Glave 01", path = 135561 },
    { name = "Spell Deathknight Frostpresence", path = 135773 },
    { name = "Spell Fire Burningspeed", path = 135788 },
    { name = "Spell Holy Unyieldingfaith", path = 135984 },
    { name = "Spell Shadow Darksummoning", path = 136142 },
    { name = "Spell Shadow Spectralsight", path = 136215 },
    { name = "Achievement Featsofstrength Gladiator 07", path = 236540 },
    { name = "Inv Misc Tabard Dragonmawclan", path = 456565 },
    { name = "Inv Offhand 1h Pvpcataclysms3 C 01", path = 528948 },
    { name = "Inv Axe 2h Dwarvengold B 01", path = 5244595 },
    { name = "Inv Cloth Outdoorarathor D 01 Belt", path = 5660118 },
    { name = "Inv Armor Opulent D 01 Belt", path = 6251900 },
    { name = "Inv Bracer Leather Raidrogueethereal D 01", path = 6839596 },
    { name = "Inv Staff 2h Domanaar B 01", path = 6994496 },
    { name = "Inv Helm Armor Winter D 01", path = 7210328 },
    { name = "Void Baby Mana Wyrm", path = 7301942 },
    { name = "Inv Belt Mail Raidshamanmidnight D 01", path = 7384530 },
    { name = "Inv Helm Leather Raiddemonhuntermidnight D 01", path = 7388207 },
    { name = "Inv 12 Profession Alchemy Voidpotion Red", path = 7548916 },
    { name = "Inv 12 Profession Blacksmithing Tailorstoolkit Blue", path = 7548933 },
    { name = "Inv 12 Profession Jewelcrafting Ring4 Gold", path = 7549155 },
    { name = "Inv Achievement Zone Meta", path = 7549804 },
    { name = "Inv 12 Trinket Raid Voidspire Int1 Voiddragoneye", path = 7636706 },
    { name = "Inv Glove Mail Raidshaman R 01", path = 1550418 },
    { name = "Inv Misc Hearthstonecard Legendary", path = 1551372 },
    { name = "Inv Shield 1h Warfrontsalliance C 01", path = 1696791 },
    { name = "Inv Leather Warfrontsalliance D 01 Shoulder", path = 1805940 },
    { name = "Rabbit", path = 2399278 },
    { name = "Inv Glove Cloth Nazjatar C 01", path = 2973328 },
}

local CHAT_PREVIEW_FALLBACK_COLORS = {
    PARTY = { r = 0.67, g = 0.67, b = 1 },
    RAID = { r = 1, g = 0.5, b = 0 },
    INSTANCE_CHAT = { r = 1, g = 0.5, b = 0 },
    GUILD = { r = 0.25, g = 1, b = 0.25 },
    OFFICER = { r = 0.25, g = 0.75, b = 0.25 },
    WHISPER = { r = 1, g = 0.5, b = 1 },
    CHANNEL = { r = 1, g = 0.75, b = 0.75 },
    ADDON = { r = 0.75, g = 0.55, b = 1 },
}

local CHAT_PREVIEW_LABELS = {
    PARTY = "Party",
    RAID = "Raid",
    INSTANCE_CHAT = "Instance",
    GUILD = "Guild",
    OFFICER = "Officer",
    WHISPER = "Whisper",
    CHANNEL = "Channel",
}

local DEFAULTS = {
    channel = "PARTY",
    pocType = "mrt",
    target = "",
    icon = "Interface\\Icons\\Spell_Holy_PowerInfusion",
    iconWidth = 64,
    iconHeight = 64,
    iconOffsetX = 0,
    iconOffsetY = 0,
    iconTexWidth = 64,
    iconTexHeight = 64,
    iconLeft = 0,
    iconRight = 64,
    iconTop = 0,
    iconBottom = 64,
    iconZoom = 100,
    iconTransform = "normal",
    iconRed = 255,
    iconGreen = 255,
    iconBlue = 255,
    sizeLocked = false,
    assets = {},
    icons = {},
    savedMessages = {},
    customSenders = {},
}

-- Design tokens. One accent carries interaction; everything else is neutral, and
-- colour is reserved for meaning (ready / warning / blocked).
local UI = {
    frameWidth = 860,
    frameHeight = 900,
    panel = { r = 0.055, g = 0.06, b = 0.072, a = 0.97 },
    panelSoft = { r = 0.078, g = 0.086, b = 0.102, a = 0.96 },
    panelRaised = { r = 0.125, g = 0.137, b = 0.163, a = 0.98 },
    panelGlass = { r = 0.086, g = 0.094, b = 0.112, a = 0.94 },
    panelDeep = { r = 0.043, g = 0.047, b = 0.057, a = 0.98 },
    field = { r = 0.043, g = 0.047, b = 0.057, a = 0.98 },
    border = { r = 0.216, g = 0.239, b = 0.286, a = 0.95 },
    borderSoft = { r = 0.157, g = 0.173, b = 0.208, a = 0.9 },
    divider = { r = 1, g = 1, b = 1, a = 0.055 },
    -- accent2 / accent3 are kept as named roles rather than extra brand colours:
    -- accent2 means "needs attention", accent3 means "secondary, informational".
    accent = { r = 0.353, g = 0.588, b = 1, a = 1 },
    accent2 = { r = 0.945, g = 0.714, b = 0.31, a = 1 },
    accent3 = { r = 0.494, g = 0.545, b = 0.647, a = 1 },
    success = { r = 0.286, g = 0.788, b = 0.494, a = 1 },
    danger = { r = 0.937, g = 0.384, b = 0.404, a = 1 },
    shadow = { r = 0, g = 0, b = 0, a = 0.3 },
    text = { r = 0.914, g = 0.925, b = 0.949, a = 1 },
    muted = { r = 0.565, g = 0.6, b = 0.667, a = 1 },
}

local R = {}
local filterButtons = {}
local nudgeButtons = {}
local sizePresetButtons = {}
local zoomPresetButtons = {}
local inspectorChips = {}
local assetButtons = {}
local selectedAssetIndex
local styleClipboard
local undoStack = {}
local redoStack = {}
local restoringEditorHistory = false
local resultButtons = {}
local searchResults = {}
local searchPage = 1
local pickerMode = "all"
local pickerModeButtons = {}
local pickerSelectionSuppressed = false

local addonEnv = {}
setmetatable(addonEnv, {
    __index = _G,
    __newindex = function(tableRef, key, value)
        if key == "ImgSenderDB" or key == "SLASH_IMGSENDER1" then
            _G[key] = value
        else
            rawset(tableRef, key, value)
        end
    end,
})
setfenv(1, addonEnv)

function CopyDefaults()
    db = {}
    for key, value in pairs(DEFAULTS) do
        if type(value) == "table" then
            db[key] = {}
            for tableKey, tableValue in pairs(value) do
                db[key][tableKey] = tableValue
            end
        else
            db[key] = value
        end
    end
    return db
end

function EnsureDB()
    if type(ImgSenderDB) ~= "table" then
        ImgSenderDB = CopyDefaults()
    end

    hadIconWidth = ImgSenderDB.iconWidth ~= nil
    hadIconHeight = ImgSenderDB.iconHeight ~= nil

    for key, value in pairs(DEFAULTS) do
        if ImgSenderDB[key] == nil then
            if type(value) == "table" then
                ImgSenderDB[key] = {}
            else
                ImgSenderDB[key] = value
            end
        end
    end

    if ImgSenderDB.iconRotation == 180 then
        ImgSenderDB.iconTransform = "flip180"
        ImgSenderDB.iconRotation = "flip180"
    end

    if type(ImgSenderDB.icons) ~= "table" then
        ImgSenderDB.icons = {}
    end

    if type(ImgSenderDB.assets) ~= "table" then
        ImgSenderDB.assets = {}
    end

    if type(ImgSenderDB.savedMessages) ~= "table" then
        ImgSenderDB.savedMessages = {}
    end

    if type(ImgSenderDB.customSenders) ~= "table" then
        ImgSenderDB.customSenders = {}
    end

    for index, sender in ipairs(ImgSenderDB.customSenders) do
        if type(sender) ~= "table" then
            table.remove(ImgSenderDB.customSenders, index)
        else
            sender.key = tostring(sender.key or ("custom_" .. index))
            sender.label = strtrim(tostring(sender.label or "Custom sender " .. index))
            sender.prefix = strtrim(tostring(sender.prefix or "")):upper()
            sender.template = tostring(sender.template or "{{image}}")
            if sender.label == "" then
                sender.label = "Custom sender " .. index
            end
        end
    end

    ImgSenderDB.sizeLocked = false

    if not IsValidPocType(ImgSenderDB.pocType) then
        ImgSenderDB.pocType = DEFAULTS.pocType
    end

    while #ImgSenderDB.assets > MAX_MESSAGE_IMAGES do
        table.remove(ImgSenderDB.assets)
    end

    if ImgSenderDB.iconTexWidth == 0 and ImgSenderDB.iconTexHeight == 0 and ImgSenderDB.iconRight == 1 and ImgSenderDB.iconBottom == 1 then
        ImgSenderDB.iconTexWidth = DEFAULTS.iconTexWidth
        ImgSenderDB.iconTexHeight = DEFAULTS.iconTexHeight
        ImgSenderDB.iconRight = DEFAULTS.iconRight
        ImgSenderDB.iconBottom = DEFAULTS.iconBottom
    end

    for _, asset in ipairs(ImgSenderDB.assets) do
        if asset.texWidth == 0 and asset.texHeight == 0 and asset.right == 1 and asset.bottom == 1 then
            asset.texWidth = DEFAULTS.iconTexWidth
            asset.texHeight = DEFAULTS.iconTexHeight
            asset.right = DEFAULTS.iconRight
            asset.bottom = DEFAULTS.iconBottom
        end
    end

    if ImgSenderDB.iconSize and not hadIconWidth then
        ImgSenderDB.iconWidth = ImgSenderDB.iconSize
    end

    if ImgSenderDB.iconSize and not hadIconHeight then
        ImgSenderDB.iconHeight = ImgSenderDB.iconSize
    end

    NormalizeSavedMessages()
end

function Print(message)
    DEFAULT_CHAT_FRAME:AddMessage("|cff66ccffImgSender:|r " .. message)
end

function Normalize(text)
    text = tostring(text or ""):lower()
    text = text:gsub("[_%-/\\]", " ")
    text = text:gsub("%s+", " ")
    return text
end

function IsValidPickerMode(mode)
    return mode == "all"
        or mode == "classes"
        or mode == "markers"
        or mode == "shapes"
        or mode == "animals"
        or mode == "other"
end

function GetPickerGroupLabel(group)
    if group == "classes" then
        return "Classes"
    elseif group == "markers" then
        return "Markers"
    elseif group == "shapes" then
        return "Shapes"
    elseif group == "animals" then
        return "Animals"
    elseif group == "other" then
        return "Other"
    end
    return "All"
end

function InferPickerGroup(icon)
    if icon and IsValidPickerMode(icon.group) and icon.group ~= "all" then
        return icon.group
    end

    iconText = Normalize((icon and icon.name or "") .. " " .. tostring(icon and icon.path or ""))
    if iconText:find("ui raidtargetingicon", 1, true)
        or iconText:find("raid target", 1, true)
        or iconText:find("skull", 1, true)
        or iconText:find("cross", 1, true)
        or iconText:find("moon", 1, true)
        or iconText:find("triangle", 1, true)
        or iconText:find("diamond", 1, true)
        or iconText:find("circle", 1, true)
        or iconText:find("star", 1, true) then
        return "markers"
    end
    if iconText:find("classicon", 1, true) or iconText:find("class ", 1, true) then
        return "classes"
    end
    if iconText:find("pig", 1, true)
        or iconText:find("bear", 1, true)
        or iconText:find("cat", 1, true)
        or iconText:find("raptor", 1, true)
        or iconText:find("owl", 1, true)
        or iconText:find("rabbit", 1, true)
        or iconText:find("raccoon", 1, true)
        or iconText:find("beast", 1, true)
        or iconText:find("maggot", 1, true)
        or iconText:find("fish", 1, true)
        or iconText:find("eagle", 1, true)
        or iconText:find("wyrm", 1, true)
        or iconText:find("bird", 1, true)
        or iconText:find("pet ", 1, true)
        or iconText:find("mount", 1, true) then
        return "animals"
    end
    if iconText:find("question", 1, true)
        or iconText:find("rune", 1, true)
        or iconText:find("coin", 1, true)
        or iconText:find("ring", 1, true)
        or iconText:find("amulet", 1, true)
        or iconText:find("necklace", 1, true)
        or iconText:find("talisman", 1, true)
        or iconText:find("glyph", 1, true)
        or iconText:find("jewel", 1, true)
        or iconText:find("statue", 1, true)
        or iconText:find("core", 1, true) then
        return "shapes"
    end
    return "other"
end

function IsValidChannel(channel)
    for _, validChannel in ipairs(VALID_CHANNELS) do
        if validChannel == channel then
            return true
        end
    end
    return false
end

function IsValidPocType(pocType)
    for _, validPocType in ipairs(GetSenderDefinitions()) do
        if validPocType.key == pocType then
            return true
        end
    end
    return false
end

function GetPocTypeLabel(pocType)
    for _, validPocType in ipairs(GetSenderDefinitions()) do
        if validPocType.key == pocType then
            return validPocType.label
        end
    end
    return tostring(pocType or "")
end

function GetSenderDefinitions()
    definitions = {}
    for _, sender in ipairs(POC_TYPES) do
        definitions[#definitions + 1] = sender
    end
    for _, sender in ipairs(ImgSenderDB and ImgSenderDB.customSenders or {}) do
        if type(sender) == "table" and sender.key and sender.label then
            definitions[#definitions + 1] = sender
        end
    end
    return definitions
end

function GetSenderDefinition(senderKey)
    for _, sender in ipairs(GetSenderDefinitions()) do
        if sender.key == senderKey then
            return sender
        end
    end
    return nil
end

function TryLoadAddonCompat(addonName)
    if not addonName or addonName == "" then
        return true
    end
    if C_AddOns and C_AddOns.IsAddOnLoaded and C_AddOns.IsAddOnLoaded(addonName) then
        return true
    end
    R.loadAttemptOk = false
    R.loadAttemptResult = "not loaded"
    R.loadAttemptError = nil
    if C_AddOns and C_AddOns.LoadAddOn then
        R.loadAttemptOk, R.loadAttemptError = pcall(function()
            R.loadAttemptResult = C_AddOns.LoadAddOn(addonName)
        end)
    elseif type(LoadAddOn) == "function" then
        R.loadAttemptOk, R.loadAttemptError = pcall(function()
            R.loadAttemptResult = LoadAddOn(addonName)
        end)
    else
        return false, "LoadAddOn unavailable"
    end
    if not R.loadAttemptOk and R.loadAttemptError then
        R.loadAttemptResult = R.loadAttemptError
    end
    if R.loadAttemptOk and (R.loadAttemptResult == true or R.loadAttemptResult == 1) then
        return true
    end
    if R.loadAttemptOk and C_AddOns and C_AddOns.IsAddOnLoaded and C_AddOns.IsAddOnLoaded(addonName) then
        return true
    end
    return false, tostring(R.loadAttemptResult or R.loadAttemptOk or "not loaded")
end

function GetLibStubLibrary(name)
    if type(LibStub) ~= "function" then
        return nil, "LibStub unavailable"
    end
    ok, lib = pcall(LibStub, name, true)
    if ok and lib then
        return lib
    end
    return nil, tostring(lib or "not found")
end

function GetAceCommLibrary(addonName)
    if addonName then
        TryLoadAddonCompat(addonName)
    end
    aceComm, err = GetLibStubLibrary("AceComm-3.0")
    if not aceComm or type(aceComm.SendCommMessage) ~= "function" then
        return nil, "AceComm-3.0 unavailable: " .. tostring(err)
    end
    return aceComm
end

function GetCommCodecLibs(addonName)
    if addonName then
        TryLoadAddonCompat(addonName)
    end
    aceComm, aceErr = GetAceCommLibrary()
    if not aceComm then
        return nil, aceErr
    end
    deflate, deflateErr = GetLibStubLibrary("LibDeflate")
    if not deflate or type(deflate.CompressDeflate) ~= "function" or type(deflate.EncodeForWoWAddonChannel) ~= "function" then
        return nil, "LibDeflate unavailable: " .. tostring(deflateErr)
    end
    serializer, serializerErr = GetLibStubLibrary("LibSerialize")
    if not serializer or type(serializer.Serialize) ~= "function" then
        return nil, "LibSerialize unavailable: " .. tostring(serializerErr)
    end
    return aceComm, nil, deflate, serializer
end

function ClampIconSize(value)
    value = tonumber(value) or DEFAULTS.iconWidth
    value = math.floor(value + 0.5)
    if value < 1 then
        return 1
    end
    if value > 512 then
        return 512
    end
    return value
end

function ClampOffset(value)
    value = tonumber(value) or 0
    value = math.floor(value + 0.5)
    if value < -512 then
        return -512
    end
    if value > 512 then
        return 512
    end
    return value
end

function ClampColor(value)
    value = tonumber(value) or 255
    value = math.floor(value + 0.5)
    if value < 0 then
        return 0
    end
    if value > 255 then
        return 255
    end
    return value
end

function ClampZoom(value)
    value = tonumber(value) or DEFAULTS.iconZoom
    value = math.floor(value + 0.5)
    if value < 100 then
        return 100
    end
    if value > 800 then
        return 800
    end
    return value
end

function ClampTransform(value)
    if value == "flipH" or value == "flipV" or value == "flip180" then
        return value
    end

    value = tonumber(value) or 0
    if value == 180 then
        return "flip180"
    end
    return "normal"
end

function GetTransformLabel(transform)
    transform = ClampTransform(transform)
    if transform == "flipH" then
        return "Flip H"
    end
    if transform == "flipV" then
        return "Flip V"
    end
    if transform == "flip180" then
        return "Flip 180"
    end
    return "Normal"
end

function GetTransformShortLabel(transform)
    transform = ClampTransform(transform)
    if transform == "flipH" then
        return "FH"
    end
    if transform == "flipV" then
        return "FV"
    end
    if transform == "flip180" then
        return "F180"
    end
    return "N"
end

function GetNextTransform(transform)
    transform = ClampTransform(transform)
    if transform == "normal" then
        return "flipH"
    end
    if transform == "flipH" then
        return "flipV"
    end
    if transform == "flipV" then
        return "flip180"
    end
    return "normal"
end

function GetZoomCoordinates(width, height, zoom, transform)
    width = ClampIconSize(width)
    height = ClampIconSize(height)
    zoom = ClampZoom(zoom)
    transform = ClampTransform(transform)

    cropWidth = width * 100 / zoom
    cropHeight = height * 100 / zoom
    left = (width - cropWidth) / 2
    right = left + cropWidth
    top = (height - cropHeight) / 2
    bottom = top + cropHeight

    if transform == "flipH" or transform == "flip180" then
        left, right = right, left
    end

    if transform == "flipV" or transform == "flip180" then
        top, bottom = bottom, top
    end

    return left, right, top, bottom
end

function FormatNumber(value)
    value = tonumber(value) or 0
    if value == math.floor(value) then
        return tostring(value)
    end
    return tostring(value):gsub("0+$", ""):gsub("%.$", "")
end

function FormatPayloadLength(value)
    value = tonumber(value) or 0
    if value >= 1000 then
        return string.format("%.1fk", value / 1000):gsub("%.0k$", "k")
    end
    return tostring(value)
end

function FormatCoord(value)
    value = tonumber(value) or 0
    value = math.floor((value * 10000) + 0.5) / 10000
    return FormatNumber(value)
end

function GetTextureValue(icon)
    if type(icon) == "string" then
        normalizedIcon = icon:lower()
        fileDataID = normalizedIcon:match("^%s*filedata%s+id%s*:?%s*(%d+)%s*$")
            or normalizedIcon:match("^%s*filedataid%s*:?%s*(%d+)%s*$")
            or normalizedIcon:match("^%s*(%d+)%s*$")
        if fileDataID then
            return tonumber(fileDataID)
        end
    end
    return icon
end

function GetCompactTextureValue(icon)
    icon = GetTextureValue(icon)
    if type(icon) == "number" then
        return icon
    end

    if type(icon) ~= "string" or type(GetFileIDFromPath) ~= "function" then
        return icon
    end

    candidates = {
        icon,
        icon:gsub("\\", "/"),
        icon:gsub("/", "\\"),
    }

    for _, candidate in ipairs(candidates) do
        ok, fileDataID = pcall(GetFileIDFromPath, candidate)
        if ok and type(fileDataID) == "number" and fileDataID > 0 then
            return fileDataID
        end
    end

    return icon
end

function NormalizeAsset(asset)
    asset = asset or {}
    width = ClampIconSize(asset.width or asset.iconWidth or DEFAULTS.iconWidth)
    height = ClampIconSize(asset.height or asset.iconHeight or DEFAULTS.iconHeight)
    zoom = ClampZoom(asset.zoom or asset.iconZoom or DEFAULTS.iconZoom)
    transform = ClampTransform(asset.transform or asset.iconTransform or asset.rotation or asset.iconRotation or DEFAULTS.iconTransform)
    left, right, top, bottom = GetZoomCoordinates(width, height, zoom, transform)

    return {
        icon = GetCompactTextureValue(asset.icon or DEFAULTS.icon),
        width = width,
        height = height,
        offsetX = ClampOffset(asset.offsetX or asset.iconOffsetX or 0),
        offsetY = ClampOffset(asset.offsetY or asset.iconOffsetY or 0),
        texWidth = width,
        texHeight = height,
        left = left,
        right = right,
        top = top,
        bottom = bottom,
        zoom = zoom,
        transform = transform,
        red = ClampColor(asset.red or asset.r or asset.iconRed or 255),
        green = ClampColor(asset.green or asset.g or asset.iconGreen or 255),
        blue = ClampColor(asset.blue or asset.b or asset.iconBlue or 255),
        visible = asset.visible ~= false,
        locked = asset.locked == true,
    }
end

function GetAssetFromBoxes()
    iconText = R.iconBox and strtrim(R.iconBox:GetText() or "") or ""
    if iconText == "" then
        iconText = ImgSenderDB.icon or DEFAULTS.icon
    end

    return NormalizeAsset({
        icon = iconText,
        width = R.widthBox and R.widthBox:GetText() or ImgSenderDB.iconWidth,
        height = R.heightBox and R.heightBox:GetText() or ImgSenderDB.iconHeight,
        offsetX = R.offsetXBox and R.offsetXBox:GetText() or ImgSenderDB.iconOffsetX,
        offsetY = R.offsetYBox and R.offsetYBox:GetText() or ImgSenderDB.iconOffsetY,
        zoom = R.zoomBox and R.zoomBox:GetText() or ImgSenderDB.iconZoom,
        transform = ImgSenderDB.iconTransform or ImgSenderDB.iconRotation,
        red = ImgSenderDB.iconRed,
        green = ImgSenderDB.iconGreen,
        blue = ImgSenderDB.iconBlue,
        visible = selectedAssetIndex and ImgSenderDB.assets and ImgSenderDB.assets[selectedAssetIndex] and ImgSenderDB.assets[selectedAssetIndex].visible ~= false,
        locked = selectedAssetIndex and ImgSenderDB.assets and ImgSenderDB.assets[selectedAssetIndex] and ImgSenderDB.assets[selectedAssetIndex].locked == true,
    })
end

function SaveDraftAsset(asset)
    asset = NormalizeAsset(asset)
    ImgSenderDB.icon = asset.icon
    ImgSenderDB.iconWidth = asset.width
    ImgSenderDB.iconHeight = asset.height
    ImgSenderDB.iconOffsetX = asset.offsetX
    ImgSenderDB.iconOffsetY = asset.offsetY
    ImgSenderDB.iconTexWidth = asset.texWidth
    ImgSenderDB.iconTexHeight = asset.texHeight
    ImgSenderDB.iconLeft = asset.left
    ImgSenderDB.iconRight = asset.right
    ImgSenderDB.iconTop = asset.top
    ImgSenderDB.iconBottom = asset.bottom
    ImgSenderDB.iconZoom = asset.zoom
    ImgSenderDB.iconTransform = asset.transform
    ImgSenderDB.iconRotation = asset.transform
    ImgSenderDB.iconRed = asset.red
    ImgSenderDB.iconGreen = asset.green
    ImgSenderDB.iconBlue = asset.blue
    return asset
end

function CopyAsset(asset)
    return NormalizeAsset(asset)
end

function NormalizeSavedMessages()
    if type(ImgSenderDB.savedMessages) ~= "table" then
        ImgSenderDB.savedMessages = {}
    end

    for savedIndex = #ImgSenderDB.savedMessages, 1, -1 do
        savedMessage = ImgSenderDB.savedMessages[savedIndex]
        if type(savedMessage) ~= "table" then
            table.remove(ImgSenderDB.savedMessages, savedIndex)
        else
            if type(savedMessage.assets) ~= "table" then
                savedMessage.assets = {}
            end
            for assetIndex = #savedMessage.assets, 1, -1 do
                if assetIndex > MAX_MESSAGE_IMAGES then
                    table.remove(savedMessage.assets, assetIndex)
                else
                    savedMessage.assets[assetIndex] = CopyAsset(savedMessage.assets[assetIndex])
                end
            end
            savedMessage.draft = CopyAsset(savedMessage.draft or savedMessage.assets[1] or ImgSenderDB)
            savedMessage.selectedAssetIndex = tonumber(savedMessage.selectedAssetIndex) or 1
            if savedMessage.selectedAssetIndex < 1 or savedMessage.selectedAssetIndex > #savedMessage.assets then
                savedMessage.selectedAssetIndex = #savedMessage.assets > 0 and 1 or nil
            end
            savedMessage.sizeLocked = false
            if type(savedMessage.name) ~= "string" or savedMessage.name == "" then
                savedMessage.name = "Saved " .. savedIndex
            end
        end
    end

    while #ImgSenderDB.savedMessages > 12 do
        table.remove(ImgSenderDB.savedMessages)
    end
end

function EncodeShareText(text)
    text = tostring(text or "")
    return text:gsub("([^%w%-%_%.])", function(char)
        return string.format("%%%02X", string.byte(char))
    end)
end

function DecodeShareText(text)
    text = tostring(text or "")
    return text:gsub("%%(%x%x)", function(hex)
        return string.char(tonumber(hex, 16) or 32)
    end)
end

function EncodeShareBool(value)
    return value and "1" or "0"
end

function DecodeShareBool(value, defaultValue)
    if value == "1" or value == "true" then
        return true
    end
    if value == "0" or value == "false" then
        return false
    end
    return defaultValue
end

function SerializeSharedAsset(asset)
    asset = NormalizeAsset(asset)
    return table.concat({
        EncodeShareText(asset.icon),
        asset.width,
        asset.height,
        asset.offsetX,
        asset.offsetY,
        asset.zoom,
        EncodeShareText(asset.transform),
        asset.red,
        asset.green,
        asset.blue,
        EncodeShareBool(asset.visible ~= false),
        EncodeShareBool(asset.locked == true),
    }, ",")
end

function DeserializeSharedAsset(text)
    fields = {}
    for field in string.gmatch(tostring(text or ""), "([^,]+)") do
        fields[#fields + 1] = field
    end
    if #fields < 10 then
        return nil
    end
    return NormalizeAsset({
        icon = DecodeShareText(fields[1]),
        width = fields[2],
        height = fields[3],
        offsetX = fields[4],
        offsetY = fields[5],
        zoom = fields[6],
        transform = DecodeShareText(fields[7]),
        red = fields[8],
        green = fields[9],
        blue = fields[10],
        visible = DecodeShareBool(fields[11], true),
        locked = DecodeShareBool(fields[12], false),
    })
end

function SerializeSavedMessage(savedMessage)
    savedMessage = savedMessage or CaptureSavedMessage()
    parts = {
        "IMGSENDER_SAVE_V1",
        "name=" .. EncodeShareText(savedMessage.name or "Saved message"),
        "selected=" .. tostring(savedMessage.selectedAssetIndex or 1),
        "lock=" .. EncodeShareBool(false),
        "draft=" .. SerializeSharedAsset(savedMessage.draft or ImgSenderDB),
    }
    for index, asset in ipairs(savedMessage.assets or {}) do
        if index <= MAX_MESSAGE_IMAGES then
            parts[#parts + 1] = "asset=" .. SerializeSharedAsset(asset)
        end
    end
    return table.concat(parts, "|")
end

function DeserializeSavedMessage(text)
    if type(text) ~= "string" or text == "" then
        return nil
    end

    message = {
        name = "Imported message",
        createdAt = time and time() or 0,
        assets = {},
        selectedAssetIndex = 1,
        sizeLocked = false,
    }

    for part in string.gmatch(text, "([^|]+)") do
        if part ~= "IMGSENDER_SAVE_V1" then
            key, value = string.match(part, "^([^=]+)=(.*)$")
            if key == "name" then
                message.name = DecodeShareText(value)
            elseif key == "selected" then
                message.selectedAssetIndex = tonumber(value) or 1
            elseif key == "lock" then
                message.sizeLocked = false
            elseif key == "draft" then
                message.draft = DeserializeSharedAsset(value)
            elseif key == "asset" then
                asset = DeserializeSharedAsset(value)
                if asset and #message.assets < MAX_MESSAGE_IMAGES then
                    message.assets[#message.assets + 1] = asset
                end
            end
        end
    end

    if #message.assets == 0 then
        return nil
    end
    message.draft = CopyAsset(message.draft or message.assets[1])
    if not message.assets[message.selectedAssetIndex] then
        message.selectedAssetIndex = 1
    end
    return message
end

function GetSavedManagerName()
    if R.savedNameBox then
        name = strtrim(R.savedNameBox:GetText() or "")
        if name ~= "" then
            return string.sub(name, 1, 48)
        end
    end
    return nil
end

function CaptureSavedMessage(nameOverride)
    message = {
        name = nameOverride or (date and date("%m/%d %H:%M") or ("Saved " .. tostring(#(ImgSenderDB.savedMessages or {}) + 1))),
        createdAt = time and time() or 0,
        draft = CopyAsset(ImgSenderDB),
        assets = {},
        selectedAssetIndex = selectedAssetIndex,
        sizeLocked = false,
    }

    for index, asset in ipairs(ImgSenderDB.assets or {}) do
        if index <= MAX_MESSAGE_IMAGES then
            message.assets[index] = CopyAsset(asset)
        end
    end
    if #message.assets == 0 then
        message.assets[1] = CopyAsset(ImgSenderDB)
        message.selectedAssetIndex = 1
    elseif not message.selectedAssetIndex or not message.assets[message.selectedAssetIndex] then
        message.selectedAssetIndex = 1
    end

    return message
end

function GetSavedMessageLabel(savedMessage, index)
    savedMessage = savedMessage or {}
    name = strtrim(tostring(savedMessage.name or ""))
    if name ~= "" then
        return name
    end
    return "Saved " .. tostring(index or "")
end

function RefreshSavedMessageDropdown()
    if not R.savedMessageDropdown then
        return
    end

    NormalizeSavedMessages()
    R.savedMessageDropdown:SetText("Saved")
    R.savedMessageDropdown.tooltipTitle = "Saved messages"
    R.savedMessageDropdown.tooltipBody = "Save, load, rename, delete, export, or import saved image messages."
end

function SaveCurrentMessage()
    EnsureDB()
    NormalizeSavedMessages()
    fieldsValid, fieldGuidance = IsImageFieldStateValid()
    if not fieldsValid then
        SetStatus(fieldGuidance or "Fix image fields before saving.", 1, 0.75, 0.2)
        return
    end
    if selectedAssetIndex and ImgSenderDB.assets and ImgSenderDB.assets[selectedAssetIndex] and not IsSelectedAssetLocked() then
        ImgSenderDB.assets[selectedAssetIndex] = SaveDraftAsset(GetAssetFromBoxes())
        RefreshPreview()
        UpdateAssetButtons()
    end
    table.insert(ImgSenderDB.savedMessages, 1, CaptureSavedMessage(GetSavedManagerName()))
    R.savedManagerIndex = 1
    while #ImgSenderDB.savedMessages > 12 do
        table.remove(ImgSenderDB.savedMessages)
    end
    RefreshSavedMessageDropdown()
    RefreshSavedManager()
    SetStatus("Saved current message.", 0.35, 1, 0.35)
end

function LoadSavedMessage(savedIndex)
    EnsureDB()
    NormalizeSavedMessages()
    savedMessage = ImgSenderDB.savedMessages and ImgSenderDB.savedMessages[savedIndex]
    if not savedMessage then
        SetStatus("No saved message found.", 1, 0.75, 0.2)
        return
    end

    PushEditorHistory("Load saved")
    ImgSenderDB.assets = {}
    for index, asset in ipairs(savedMessage.assets or {}) do
        if index <= MAX_MESSAGE_IMAGES then
            ImgSenderDB.assets[index] = CopyAsset(asset)
        end
    end
    if #ImgSenderDB.assets == 0 then
        ImgSenderDB.assets[1] = CopyAsset(savedMessage.draft or ImgSenderDB)
    end

    selectedAssetIndex = savedMessage.selectedAssetIndex or 1
    if not ImgSenderDB.assets[selectedAssetIndex] then
        selectedAssetIndex = #ImgSenderDB.assets > 0 and 1 or nil
    end
    ImgSenderDB.sizeLocked = false
    pickerSelectionSuppressed = true
    SaveDraftAsset(ImgSenderDB.assets[selectedAssetIndex] or savedMessage.draft or ImgSenderDB)
    RefreshPreview()
    UpdateAssetButtons()
    UpdateSearchResults()
    if UpdateSizeLockButton then
        UpdateSizeLockButton()
    end
    RefreshSavedMessageDropdown()
    RefreshSavedManager()
    SetStatus("Loaded " .. GetSavedMessageLabel(savedMessage, savedIndex) .. ".", 0.35, 1, 0.35)
end

function RenameSavedMessage()
    EnsureDB()
    NormalizeSavedMessages()
    savedIndex = R.savedManagerIndex or 1
    savedMessage = ImgSenderDB.savedMessages and ImgSenderDB.savedMessages[savedIndex]
    newName = GetSavedManagerName()
    if not savedMessage then
        SetStatus("Pick a saved message to rename.", 1, 0.75, 0.2)
        return
    end
    if not newName then
        SetStatus("Enter a save name first.", 1, 0.75, 0.2)
        return
    end
    savedMessage.name = newName
    RefreshSavedMessageDropdown()
    RefreshSavedManager()
    SetStatus("Renamed saved message.", 0.35, 1, 0.35)
end

function DeleteSavedMessage()
    EnsureDB()
    NormalizeSavedMessages()
    savedIndex = R.savedManagerIndex or 1
    if not ImgSenderDB.savedMessages or not ImgSenderDB.savedMessages[savedIndex] then
        SetStatus("Pick a saved message to delete.", 1, 0.75, 0.2)
        return
    end
    table.remove(ImgSenderDB.savedMessages, savedIndex)
    if savedIndex > #(ImgSenderDB.savedMessages or {}) then
        savedIndex = #(ImgSenderDB.savedMessages or {})
    end
    R.savedManagerIndex = savedIndex > 0 and savedIndex or nil
    RefreshSavedMessageDropdown()
    RefreshSavedManager()
    SetStatus("Deleted saved message.", 0.35, 1, 0.35)
end

function ExportSavedMessage()
    EnsureDB()
    NormalizeSavedMessages()
    savedIndex = R.savedManagerIndex or 1
    savedMessage = ImgSenderDB.savedMessages and ImgSenderDB.savedMessages[savedIndex]
    if not savedMessage then
        SetStatus("Pick a saved message to export.", 1, 0.75, 0.2)
        return
    end
    if R.savedShareBox then
        R.savedShareBox:SetText(SerializeSavedMessage(savedMessage))
        R.savedShareBox:SetFocus()
        R.savedShareBox:HighlightText()
    end
    SetStatus("Export text selected.", 0.35, 1, 0.35)
end

function ImportSavedMessage()
    EnsureDB()
    NormalizeSavedMessages()
    if not R.savedShareBox then
        return
    end
    imported = DeserializeSavedMessage(strtrim(R.savedShareBox:GetText() or ""))
    if not imported then
        SetStatus("Paste a valid ImgSender save first.", 1, 0.75, 0.2)
        return
    end
    table.insert(ImgSenderDB.savedMessages, 1, imported)
    while #ImgSenderDB.savedMessages > 12 do
        table.remove(ImgSenderDB.savedMessages)
    end
    R.savedManagerIndex = 1
    RefreshSavedMessageDropdown()
    RefreshSavedManager()
    SetStatus("Imported saved message.", 0.35, 1, 0.35)
end

function RefreshSavedManager()
    if not R.savedManagerPanel then
        return
    end
    NormalizeSavedMessages()
    if #(ImgSenderDB.savedMessages or {}) == 0 then
        R.savedManagerIndex = nil
    elseif not R.savedManagerIndex or not ImgSenderDB.savedMessages[R.savedManagerIndex] then
        R.savedManagerIndex = 1
    end
    savedMessage = R.savedManagerIndex and ImgSenderDB.savedMessages[R.savedManagerIndex]
    if R.savedManagerSelect then
        R.savedManagerSelect:SetText(savedMessage and ClipChipText(GetSavedMessageLabel(savedMessage, R.savedManagerIndex), 22) or "No saves")
    end
    if R.savedNameBox then
        R.savedNameBox:SetText(savedMessage and tostring(savedMessage.name or "") or "")
    end
    if R.savedManagerCountText then
        R.savedManagerCountText:SetText(#(ImgSenderDB.savedMessages or {}) .. "/12 saves")
    end
end

function ToggleSavedManager(forceHide)
    if not R.savedManagerPanel then
        return
    end
    if forceHide or R.savedManagerPanel:IsShown() then
        R.savedManagerPanel:Hide()
    else
        R.savedManagerPanel:Show()
        RefreshSavedManager()
    end
end

function DoAssetsMatchForApply(leftAsset, rightAsset)
    leftAsset = NormalizeAsset(leftAsset)
    rightAsset = NormalizeAsset(rightAsset)
    return leftAsset.icon == rightAsset.icon
        and leftAsset.width == rightAsset.width
        and leftAsset.height == rightAsset.height
        and leftAsset.offsetX == rightAsset.offsetX
        and leftAsset.offsetY == rightAsset.offsetY
        and leftAsset.zoom == rightAsset.zoom
        and leftAsset.transform == rightAsset.transform
        and leftAsset.red == rightAsset.red
        and leftAsset.green == rightAsset.green
        and leftAsset.blue == rightAsset.blue
end

function DoEditorStatesMatch(leftState, rightState)
    if not leftState or not rightState then
        return false
    end

    if leftState.selectedAssetIndex ~= rightState.selectedAssetIndex then
        return false
    end

    if (leftState.sizeLocked ~= false) ~= (rightState.sizeLocked ~= false) then
        return false
    end

    if not DoAssetsMatchForApply(leftState.draft, rightState.draft) then
        return false
    end

    if #(leftState.assets or {}) ~= #(rightState.assets or {}) then
        return false
    end

    for index = 1, MAX_MESSAGE_IMAGES do
        leftAsset = leftState.assets and leftState.assets[index]
        rightAsset = rightState.assets and rightState.assets[index]
        if (leftAsset ~= nil) ~= (rightAsset ~= nil) then
            return false
        end
        if leftAsset and not DoAssetsMatchForApply(leftAsset, rightAsset) then
            return false
        end
        if leftAsset and (leftAsset.visible ~= false) ~= (rightAsset.visible ~= false) then
            return false
        end
        if leftAsset and (leftAsset.locked == true) ~= (rightAsset.locked == true) then
            return false
        end
    end

    return true
end

function HasPendingLayerEdits()
    if not selectedAssetIndex or not ImgSenderDB.assets or not ImgSenderDB.assets[selectedAssetIndex] then
        return false
    end
    if IsSelectedAssetLocked() then
        return false
    end
    return not DoAssetsMatchForApply(ImgSenderDB.assets[selectedAssetIndex], GetAssetFromBoxes())
end

function RejectPendingLayerSwitch(nextIndex)
    if not HasPendingLayerEdits() then
        return false
    end
    if nextIndex == selectedAssetIndex then
        return false
    end
    if IsShiftKeyDown and IsShiftKeyDown() then
        return false
    end

    PulseAssetSlot(selectedAssetIndex, UI.accent2)
    SetStatus("Apply or discard your changes before switching images.", 1, 0.75, 0.2)
    return true
end

function CaptureEditorState(label)
    state = {
        label = label or "Edit",
        draft = CopyAsset(ImgSenderDB),
        assets = {},
        selectedAssetIndex = selectedAssetIndex,
        sizeLocked = false,
    }

    for index, asset in ipairs(ImgSenderDB.assets or {}) do
        if index <= MAX_MESSAGE_IMAGES then
            state.assets[index] = CopyAsset(asset)
        end
    end

    return state
end

function RestoreEditorState(state)
    if not state then
        return
    end

    restoringEditorHistory = true
    ImgSenderDB.assets = {}
    for index, asset in ipairs(state.assets or {}) do
        if index <= MAX_MESSAGE_IMAGES then
            ImgSenderDB.assets[index] = CopyAsset(asset)
        end
    end
    selectedAssetIndex = state.selectedAssetIndex
    if selectedAssetIndex and not ImgSenderDB.assets[selectedAssetIndex] then
        selectedAssetIndex = nil
    end
    ImgSenderDB.sizeLocked = false
    SaveDraftAsset(state.draft or ImgSenderDB)
    restoringEditorHistory = false

    RefreshPreview()
    UpdateAssetButtons()
    if UpdateSizeLockButton then
        UpdateSizeLockButton()
    end
end

function PushEditorHistory(label)
    if restoringEditorHistory then
        return
    end

    state = CaptureEditorState(label)
    if undoStack[#undoStack] and DoEditorStatesMatch(undoStack[#undoStack], state) then
        return
    end

    undoStack[#undoStack + 1] = state
    while #undoStack > MAX_EDITOR_HISTORY do
        table.remove(undoStack, 1)
    end
    redoStack = {}
end

function GetAssetTag(asset)
    asset = NormalizeAsset(asset)
    tag = "|T" .. tostring(asset.icon) .. ":" .. asset.height .. ":" .. asset.width .. ":" .. asset.offsetX .. ":" .. asset.offsetY
    if asset.zoom ~= DEFAULTS.iconZoom or asset.transform ~= DEFAULTS.iconTransform
        or asset.red ~= 255 or asset.green ~= 255 or asset.blue ~= 255 then
        tag = tag .. ":" .. asset.texWidth .. ":" .. asset.texHeight
            .. ":" .. FormatCoord(asset.left) .. ":" .. FormatCoord(asset.right)
            .. ":" .. FormatCoord(asset.top) .. ":" .. FormatCoord(asset.bottom)
        if asset.red ~= 255 or asset.green ~= 255 or asset.blue ~= 255 then
            tag = tag .. ":" .. asset.red .. ":" .. asset.green .. ":" .. asset.blue
        end
    end
    return tag .. "|t"
end

function GetMessageAssets()
    assets = {}
    messageAssets = ImgSenderDB.assets or {}
    for _, asset in ipairs(messageAssets) do
        if #assets < MAX_MESSAGE_IMAGES and asset.visible ~= false then
            assets[#assets + 1] = NormalizeAsset(asset)
        end
    end
    if #assets == 0 and #messageAssets == 0 then
        assets[1] = NormalizeAsset(ImgSenderDB)
    end
    return assets
end

function GetVisibleMessageAssetCount()
    return #GetMessageAssets()
end

function GetDeliverySummaryText()
    visibleCount = GetVisibleMessageAssetCount()
    channel = ImgSenderDB.channel or DEFAULTS.channel
    pocTypeKey = IsValidPocType(ImgSenderDB.pocType) and ImgSenderDB.pocType or DEFAULTS.pocType
    pocType = GetPocTypeLabel(pocTypeKey)
    target = R.targetBox and strtrim(R.targetBox:GetText() or "") or strtrim(ImgSenderDB.target or "")

    route = "to " .. (CHAT_PREVIEW_LABELS[channel] or channel)
    if pocTypeKey ~= "mrt" or channel == "WHISPER" then
        route = target ~= "" and ("to " .. target) or nil
    elseif channel == "CHANNEL" then
        route = target ~= "" and ("to channel " .. target) or nil
    end

    imageWord = visibleCount == 1 and "image" or "images"
    prefix = "Sending " .. visibleCount .. " " .. imageWord .. " via " .. pocType
    if not route then
        return prefix .. " - set a target first."
    end
    return prefix .. " " .. route .. "."
end

-- Single source of truth for whether Send can fire, and what to say if it cannot.
-- Returns: short label, accent colour, background colour, can-send, guidance text.
function GetSendReadiness()
    fieldsValid, fieldGuidance = IsImageFieldStateValid()
    if not fieldsValid then
        return "Check image settings", UI.danger, { r = 0.18, g = 0.045, b = 0.06, a = 0.9 }, false, fieldGuidance
    end

    visibleCount = GetVisibleMessageAssetCount()
    if visibleCount == 0 then
        return "Add an image", UI.danger, { r = 0.18, g = 0.045, b = 0.06, a = 0.9 }, false, "Add or unhide at least one image before sending."
    end

    channel = ImgSenderDB.channel or DEFAULTS.channel
    pocTypeKey = IsValidPocType(ImgSenderDB.pocType) and ImgSenderDB.pocType or DEFAULTS.pocType
    target = R.targetBox and strtrim(R.targetBox:GetText() or "") or strtrim(ImgSenderDB.target or "")
    needsTarget = (pocTypeKey ~= "mrt") or channel == "WHISPER" or channel == "CHANNEL"

    if needsTarget and target == "" then
        if channel == "CHANNEL" then
            return "Channel needed", UI.accent2, { r = 0.16, g = 0.105, b = 0.045, a = 0.9 }, false, "Enter a channel number in the Target box before sending."
        end
        return "Target needed", UI.accent2, { r = 0.16, g = 0.105, b = 0.045, a = 0.9 }, false, "Enter a player name, or click Use Target with someone targeted."
    end

    return "Ready to send", UI.success, { r = 0.045, g = 0.13, b = 0.085, a = 0.9 }, true, "Send the message to " .. (CHAT_PREVIEW_LABELS[channel] or channel) .. "."
end

function UpdateDeliverySummary()
    visibleCount = GetVisibleMessageAssetCount()
    label, accent, bg, canSend, guidance = GetSendReadiness()

    if R.deliverySummaryText then
        R.deliverySummaryText:SetText(GetDeliverySummaryText())
        if visibleCount == 0 then
            R.deliverySummaryText:SetTextColor(1, 0.35, 0.35, 1)
        else
            R.deliverySummaryText:SetTextColor(UI.muted.r, UI.muted.g, UI.muted.b, UI.muted.a)
        end
    end

    if R.sendButton then
        R.sendButton.tooltipTitle = canSend and "Send" or ("Cannot send yet: " .. label)
        R.sendButton.tooltipBody = guidance
        SetButtonEnabledState(R.sendButton, canSend)
    end

    if R.useTargetButton then
        canUseTarget = ImgSenderDB.channel ~= "CHANNEL" and UnitExists and UnitExists("target")
        SetButtonEnabledState(R.useTargetButton, canUseTarget)
        if ImgSenderDB.channel == "CHANNEL" then
            R.useTargetButton.tooltipTitle = "Current target unavailable"
            R.useTargetButton.tooltipBody = "CHANNEL uses this field as a channel number."
        elseif canUseTarget then
            name, realm = UnitName and UnitName("target") or nil
            if realm and realm ~= "" then
                name = name .. "-" .. realm
            end
            R.useTargetButton.tooltipTitle = "Use current target"
            R.useTargetButton.tooltipBody = "Set target to " .. tostring(name or "current target") .. "."
        else
            R.useTargetButton.tooltipTitle = "No current target"
            R.useTargetButton.tooltipBody = "Target a player before using this button."
        end
    end

    if UpdateStudioHud then
        UpdateStudioHud()
    end
end

function GetImageText()
    parts = {}
    for _, asset in ipairs(GetMessageAssets()) do
        parts[#parts + 1] = GetAssetTag(asset)
    end
    return table.concat(parts, " ")
end

function SelectPreviewAssetAtCursor(quiet)
    if not R.previewFrame then
        return nil
    end

    if not ImgSenderDB.assets or #ImgSenderDB.assets == 0 then
        selectedAssetIndex = nil
        RefreshPreview()
        UpdateAssetButtons()
        if not quiet then
            SetStatus("Editing draft image.", 0.35, 1, 0.35)
        end
        return nil
    end

    cursorX, cursorY = GetCursorPosition()
    if not cursorX or not cursorY then
        return nil
    end

    scale = R.previewFrame:GetEffectiveScale() or 1
    frameLeft = R.previewFrame:GetLeft() or 0
    frameBottom = R.previewFrame:GetBottom() or 0
    clickX = cursorX / scale - frameLeft
    clickY = cursorY / scale - frameBottom
    previewHeight = R.previewFrame:GetHeight() or 72
    textX = 18
    if R.previewText and R.previewText:GetLeft() then
        textX = R.previewText:GetLeft() - frameLeft
    end
    textY = previewHeight / 2
    bestIndex = nil
    bestDistance = nil

    for index, rawAsset in ipairs(ImgSenderDB.assets or {}) do
        if rawAsset.visible ~= false then
            asset = NormalizeAsset(rawAsset)
            centerX = textX + asset.width / 2 + asset.offsetX
            centerY = textY + asset.offsetY
            distance = (clickX - centerX) * (clickX - centerX) + (clickY - centerY) * (clickY - centerY)
            if not bestDistance or distance < bestDistance then
                bestDistance = distance
                bestIndex = index
            end
            textX = textX + asset.width + 4
        end
    end

    if bestIndex then
        if LoadAssetIntoEditor(bestIndex) then
            if not quiet then
                SetStatus("Selected image " .. bestIndex .. " from preview.", 0.35, 1, 0.35)
            end
            return bestIndex
        end
    else
        if not quiet then
            SetStatus("No visible preview image.", 1, 0.75, 0.2)
        end
    end
    return nil
end

function StartPreviewDrag()
    if SelectPreviewAssetAtCursor(true) then
        StartCanvasDrag(R.previewFrame, "Preview drag", 1)
    end
end

function HandlePreviewMouseWheel(_, delta)
    if not delta or delta == 0 then
        return
    end
    if ImgSenderDB.assets and #ImgSenderDB.assets > 0 and (not selectedAssetIndex or not ImgSenderDB.assets[selectedAssetIndex]) then
        SelectPreviewAssetAtCursor(true)
    end
    AdjustZoom(delta > 0 and 25 or -25)
end

function GetPayload()
    return "version\t" .. GetImageText()
end

function UpdatePayloadPanel()
    if not R.payloadPanel or not R.payloadPanel:IsShown() then
        return
    end

    imageText = GetImageText()
    payloadText = GetPayload()
    readinessLabel, readinessAccent, _, canSend, guidance = GetSendReadiness()
    routeText, routeColor = GetChatPreviewRoute()
    routeColor = routeColor or UI.borderSoft
    visibleCount = GetVisibleMessageAssetCount()
    totalCount = #(ImgSenderDB.assets or {})
    if totalCount == 0 and imageText ~= "" then
        totalCount = 1
    end

    if R.payloadPanelRail then
        R.payloadPanelRail:SetColorTexture(routeColor.r, routeColor.g, routeColor.b, 0.9)
    end
    ApplyPopoverAccent(R.payloadPanel, readinessAccent)
    if R.payloadPanelStatusDot then
        R.payloadPanelStatusDot:SetColorTexture(readinessAccent.r, readinessAccent.g, readinessAccent.b, 0.95)
    end
    if R.payloadPanelStatusGlow then
        R.payloadPanelStatusGlow:SetColorTexture(readinessAccent.r, readinessAccent.g, readinessAccent.b, canSend and 0.18 or 0.28)
    end
    if R.payloadPanelMetricFrame and R.payloadPanelMetricFrame.innerGlow then
        R.payloadPanelMetricFrame.innerGlow:SetColorTexture(readinessAccent.r, readinessAccent.g, readinessAccent.b, canSend and 0.08 or 0.14)
    end
    if R.payloadPanelTitle then
        R.payloadPanelTitle:SetText(canSend and "EXPORT READY" or "EXPORT BLOCKED")
        R.payloadPanelTitle:SetTextColor(readinessAccent.r, readinessAccent.g, readinessAccent.b, 1)
    end
    if R.payloadPanelBody then
        R.payloadPanelBody:SetText(
            "Route: " .. routeText ..
            "\nWrapper: " .. GetPocTypeLabel(ImgSenderDB.pocType or DEFAULTS.pocType) ..
            "\nState: " .. readinessLabel
        )
        R.payloadPanelBody:SetTextColor(UI.muted.r, UI.muted.g, UI.muted.b, UI.muted.a)
    end
    if R.payloadPanelMetrics then
        R.payloadPanelMetrics:SetText(
            "Images " .. visibleCount .. "/" .. totalCount .. "   Image " .. FormatPayloadLength(#imageText) ..
            "\nPayload " .. FormatPayloadLength(#payloadText) .. " chars"
        )
        R.payloadPanelMetrics:SetTextColor(UI.text.r, UI.text.g, UI.text.b, 0.88)
    end
    if R.payloadPanelMetricBar then
        metricWidth = math.max(10, math.min(138, math.floor((#payloadText / 255) * 138 + 0.5)))
        R.payloadPanelMetricBar:SetWidth(metricWidth)
        R.payloadPanelMetricBar:SetColorTexture(readinessAccent.r, readinessAccent.g, readinessAccent.b, 0.42)
    end
    if R.payloadPanelTextBox then
        R.payloadPanelTextBox:SetText(payloadText)
        R.payloadPanelTextBox:SetCursorPosition(0)
        if R.payloadPanelTextBox:HasFocus() then
            R.payloadPanelTextBox:HighlightText()
        end
    end
    if R.payloadPanelGuidance then
        R.payloadPanelGuidance:SetText(guidance or "")
        R.payloadPanelGuidance:SetTextColor(canSend and UI.success.r or UI.accent2.r, canSend and UI.success.g or UI.accent2.g, canSend and UI.success.b or UI.accent2.b, 0.95)
    end
end

function TogglePayloadPanel(forceHide)
    if not R.payloadPanel then
        return
    end

    if forceHide or R.payloadPanel:IsShown() then
        R.payloadPanel:Hide()
    else
        R.payloadPanel:Show()
        UpdatePayloadPanel()
    end
end

function SelectPayloadText()
    if not R.payloadPanel then
        return
    end
    if not R.payloadPanel:IsShown() then
        TogglePayloadPanel()
    else
        UpdatePayloadPanel()
    end
    if R.payloadPanelTextBox then
        R.payloadPanelTextBox:SetFocus()
        R.payloadPanelTextBox:HighlightText()
    end
    SetStatus("Message text selected - press Ctrl-C to copy.", 0.35, 1, 0.35)
end

function ClampColorUnit(value)
    return math.max(0, math.min(1, tonumber(value) or 1))
end

function GetColorCode(color)
    color = color or {}
    red = math.floor(ClampColorUnit(color.r) * 255 + 0.5)
    green = math.floor(ClampColorUnit(color.g) * 255 + 0.5)
    blue = math.floor(ClampColorUnit(color.b) * 255 + 0.5)
    return string.format("|cff%02x%02x%02x", red, green, blue)
end

function GetChatPreviewColor(channel, isAddonRoute)
    if isAddonRoute then
        return CHAT_PREVIEW_FALLBACK_COLORS.ADDON
    end

    chatColor = ChatTypeInfo and ChatTypeInfo[channel]
    if chatColor then
        return chatColor
    end

    return CHAT_PREVIEW_FALLBACK_COLORS[channel] or CHAT_PREVIEW_FALLBACK_COLORS.RAID
end

function GetChatPreviewRoute()
    channel = ImgSenderDB.channel or DEFAULTS.channel
    pocTypeKey = IsValidPocType(ImgSenderDB.pocType) and ImgSenderDB.pocType or DEFAULTS.pocType
    target = R.targetBox and strtrim(R.targetBox:GetText() or "") or strtrim(ImgSenderDB.target or "")

    if pocTypeKey ~= "mrt" then
        route = "Addon: " .. GetPocTypeLabel(pocTypeKey)
        if target ~= "" then
            route = route .. " -> " .. target
        end
        return route, GetChatPreviewColor(channel, true)
    end

    if channel == "WHISPER" and target ~= "" then
        return "Whisper -> " .. target, GetChatPreviewColor(channel)
    end
    if channel == "CHANNEL" and target ~= "" then
        return "Channel " .. target, GetChatPreviewColor(channel)
    end

    return CHAT_PREVIEW_LABELS[channel] or tostring(channel), GetChatPreviewColor(channel)
end

function GetChatPreviewText()
    return GetImageText()
end

function GetChatPreviewMetaText()
    return ""
end

function EscapeFontStringLiteral(text)
    return (tostring(text or "")):gsub("|", "||")
end

function GetChatPreviewRawText()
    return ""
end

function UpdateChatPreviewChrome()
    if not R.previewFrame then
        return
    end

    -- Name the destination above the preview so it is obvious where this goes.
    route, routeColor = GetChatPreviewRoute()
    routeColor = routeColor or UI.muted
    if R.previewRouteText then
        R.previewRouteText:SetText(route or "")
        R.previewRouteText:SetTextColor(routeColor.r, routeColor.g, routeColor.b, 0.95)
        R.previewRouteText:Show()
    end
    if R.previewRule then
        R.previewRule:Show()
    end
    if R.previewRawText then
        R.previewRawText:SetText("")
        R.previewRawText:Hide()
    end
    R.previewFrame:SetBackdropBorderColor(UI.borderSoft.r, UI.borderSoft.g, UI.borderSoft.b, UI.borderSoft.a)
end

function ApplyAssetTexture(texture, asset)
    if not texture then
        return nil
    end

    asset = NormalizeAsset(asset)
    texWidth = asset.texWidth > 0 and asset.texWidth or asset.width
    texHeight = asset.texHeight > 0 and asset.texHeight or asset.height

    texture:SetTexture(nil)
    texture:SetTexture(GetTextureValue(asset.icon))
    texture:SetVertexColor(asset.red / 255, asset.green / 255, asset.blue / 255)
    texture:SetTexCoord(
        asset.left / texWidth,
        asset.right / texWidth,
        asset.top / texHeight,
        asset.bottom / texHeight
    )

    return asset
end

function RefreshCanvasPreview()
    if not R.canvasTexture then
        return
    end

    sourceAsset = selectedAssetIndex and ImgSenderDB.assets and ImgSenderDB.assets[selectedAssetIndex] or ImgSenderDB
    asset = ApplyAssetTexture(R.canvasTexture, sourceAsset)
    if not asset then
        return
    end

    maxCanvasSize = 44
    largestSide = math.max(asset.width, asset.height, 1)
    scale = math.min(1, maxCanvasSize / largestSide)
    displayWidth = math.max(8, math.floor(asset.width * scale + 0.5))
    displayHeight = math.max(8, math.floor(asset.height * scale + 0.5))
    offsetX = math.floor(asset.offsetX * scale + 0.5)
    offsetY = math.floor(asset.offsetY * scale + 0.5)
    R.canvasDragScale = scale

    R.canvasTexture:SetSize(displayWidth, displayHeight)
    R.canvasTexture:ClearAllPoints()
    R.canvasTexture:SetPoint("CENTER", R.canvasFrame, "CENTER", offsetX, offsetY + 6)
    R.canvasTexture:SetAlpha(sourceAsset and sourceAsset.visible == false and 0.36 or 1)

    canvasAccent = UI.accent3
    if sourceAsset and sourceAsset.visible == false then
        canvasAccent = UI.danger
    elseif sourceAsset and sourceAsset.locked == true then
        canvasAccent = UI.accent2
    elseif asset.transform ~= "normal" or asset.zoom ~= 100 then
        canvasAccent = UI.accent
    elseif asset.red ~= 255 or asset.green ~= 255 or asset.blue ~= 255 then
        canvasAccent = { r = asset.red / 255, g = asset.green / 255, b = asset.blue / 255, a = 0.95 }
    end
    if R.canvasAccentRail then
        R.canvasAccentRail:SetColorTexture(canvasAccent.r, canvasAccent.g, canvasAccent.b, sourceAsset and sourceAsset.visible == false and 0.28 or 0.64)
    end
    if R.canvasGlow then
        R.canvasGlow:SetColorTexture(canvasAccent.r, canvasAccent.g, canvasAccent.b, sourceAsset and sourceAsset.visible == false and 0.04 or 0.12)
    end
    if R.canvasBottomMeter then
        R.canvasBottomMeter:SetColorTexture(canvasAccent.r, canvasAccent.g, canvasAccent.b, sourceAsset and sourceAsset.visible == false and 0.24 or 0.82)
        R.canvasBottomMeter:SetWidth(asset.zoom ~= 100 and 42 or 24)
    end
    if R.canvasStateDot then
        R.canvasStateDot:SetColorTexture(canvasAccent.r, canvasAccent.g, canvasAccent.b, sourceAsset and sourceAsset.visible == false and 0.48 or 0.96)
    end
    resizeOverlayActive = R.canvasResizeOverlayActive == true
    if R.canvasCropBorder then
        R.canvasCropBorder:ClearAllPoints()
        R.canvasCropBorder:SetPoint("TOPLEFT", R.canvasTexture, "TOPLEFT", resizeOverlayActive and -4 or -2, resizeOverlayActive and 4 or 2)
        R.canvasCropBorder:SetPoint("BOTTOMRIGHT", R.canvasTexture, "BOTTOMRIGHT", resizeOverlayActive and 4 or 2, resizeOverlayActive and -4 or -2)
        R.canvasCropBorder:SetColorTexture(canvasAccent.r, canvasAccent.g, canvasAccent.b, resizeOverlayActive and 0.92 or (sourceAsset and sourceAsset.visible == false and 0.08 or 0.16))
        if resizeOverlayActive or not R.canvasDragging then
            R.canvasCropBorder:Show()
        else
            R.canvasCropBorder:Hide()
        end
    end

    if R.canvasRulerTicks then
        rulerAlpha = sourceAsset and sourceAsset.visible == false and 0.16 or 0.48
        for index, tick in ipairs(R.canvasRulerTicks) do
            tick:SetColorTexture(canvasAccent.r, canvasAccent.g, canvasAccent.b, rulerAlpha)
            tick:Show()
        end
    end

    if R.canvasGuideLines then
        guideAlpha = sourceAsset and sourceAsset.visible == false and 0.12 or (asset.zoom ~= 100 and 0.4 or 0.24)
        for index, line in ipairs(R.canvasGuideLines) do
            line:ClearAllPoints()
            if index <= 2 then
                line:SetWidth(1)
                line:SetHeight(displayHeight)
                line:SetPoint("TOP", R.canvasTexture, "TOPLEFT", math.floor(displayWidth * index / 3 + 0.5), 0)
            else
                line:SetWidth(displayWidth)
                line:SetHeight(1)
                line:SetPoint("LEFT", R.canvasTexture, "TOPLEFT", 0, -math.floor(displayHeight * (index - 2) / 3 + 0.5))
            end
            line:SetColorTexture(1, 1, 1, guideAlpha)
            line:Show()
        end
    end

    if R.canvasCenterX and R.canvasCenterY then
        crossAlpha = sourceAsset and sourceAsset.visible == false and 0.16 or 0.48
        R.canvasCenterX:ClearAllPoints()
        R.canvasCenterX:SetPoint("CENTER", R.canvasTexture, "CENTER", 0, 0)
        R.canvasCenterX:SetSize(math.max(12, math.floor(displayWidth * 0.42)), 1)
        R.canvasCenterX:SetColorTexture(UI.accent2.r, UI.accent2.g, UI.accent2.b, crossAlpha)
        R.canvasCenterX:Show()

        R.canvasCenterY:ClearAllPoints()
        R.canvasCenterY:SetPoint("CENTER", R.canvasTexture, "CENTER", 0, 0)
        R.canvasCenterY:SetSize(1, math.max(12, math.floor(displayHeight * 0.42)))
        R.canvasCenterY:SetColorTexture(UI.accent2.r, UI.accent2.g, UI.accent2.b, crossAlpha)
        R.canvasCenterY:Show()
    end

    if R.canvasHandleTL then
        handleAlpha = resizeOverlayActive and 1 or (sourceAsset and sourceAsset.visible == false and 0.34 or 0.28)
        handleSize = resizeOverlayActive and 8 or 6
        R.canvasHandleTL:ClearAllPoints()
        R.canvasHandleTL:SetPoint("CENTER", R.canvasTexture, "TOPLEFT", 0, 0)
        R.canvasHandleTR:ClearAllPoints()
        R.canvasHandleTR:SetPoint("CENTER", R.canvasTexture, "TOPRIGHT", 0, 0)
        R.canvasHandleBL:ClearAllPoints()
        R.canvasHandleBL:SetPoint("CENTER", R.canvasTexture, "BOTTOMLEFT", 0, 0)
        R.canvasHandleBR:ClearAllPoints()
        R.canvasHandleBR:SetPoint("CENTER", R.canvasTexture, "BOTTOMRIGHT", 0, 0)
        R.canvasHandleTL:SetSize(handleSize, handleSize)
        R.canvasHandleTR:SetSize(handleSize, handleSize)
        R.canvasHandleBL:SetSize(handleSize, handleSize)
        R.canvasHandleBR:SetSize(handleSize, handleSize)
        R.canvasHandleTL:SetColorTexture(canvasAccent.r, canvasAccent.g, canvasAccent.b, handleAlpha)
        R.canvasHandleTR:SetColorTexture(canvasAccent.r, canvasAccent.g, canvasAccent.b, handleAlpha)
        R.canvasHandleBL:SetColorTexture(canvasAccent.r, canvasAccent.g, canvasAccent.b, handleAlpha)
        R.canvasHandleBR:SetColorTexture(canvasAccent.r, canvasAccent.g, canvasAccent.b, handleAlpha)
        if resizeOverlayActive then
            R.canvasHandleTL:Show()
            R.canvasHandleTR:Show()
            R.canvasHandleBL:Show()
            R.canvasHandleBR:Show()
        else
            R.canvasHandleTL:Hide()
            R.canvasHandleTR:Hide()
            R.canvasHandleBL:Hide()
            R.canvasHandleBR:Hide()
        end
    end

    if R.canvasMetaText then
        prefix = selectedAssetIndex and ("L" .. selectedAssetIndex) or "Draft"
        R.canvasMetaText:SetText(prefix .. " " .. asset.width .. "x" .. asset.height)
        R.canvasMetaText:SetTextColor(UI.muted.r, UI.muted.g, UI.muted.b, UI.muted.a)
    end
    if R.canvasTransformText then
        R.canvasTransformText:SetText(asset.zoom .. "%")
        R.canvasTransformText:SetTextColor(asset.transform == "normal" and UI.muted.r or UI.accent2.r, asset.transform == "normal" and UI.muted.g or UI.accent2.g, asset.transform == "normal" and UI.muted.b or UI.accent2.b, 0.92)
    end
    if R.canvasOffsetText then
        R.canvasOffsetText:SetText(asset.transform == "normal" and (asset.offsetX .. "," .. asset.offsetY) or GetTransformShortLabel(asset.transform))
        R.canvasOffsetText:SetTextColor((asset.offsetX ~= 0 or asset.offsetY ~= 0) and UI.accent.r or UI.muted.r, (asset.offsetX ~= 0 or asset.offsetY ~= 0) and UI.accent.g or UI.muted.g, (asset.offsetX ~= 0 or asset.offsetY ~= 0) and UI.accent.b or UI.muted.b, 0.9)
    end
end

function GetTintPresetLabel(red, green, blue)
    for _, preset in ipairs(TINT_PRESETS) do
        if preset.red == red and preset.green == green and preset.blue == blue then
            return preset.label
        end
    end
    return "Custom"
end

function UpdateTintWell()
    if not R.tintSwatch then
        return
    end

    red = ClampColor(ImgSenderDB.iconRed)
    green = ClampColor(ImgSenderDB.iconGreen)
    blue = ClampColor(ImgSenderDB.iconBlue)
    R.tintSwatch:SetColorTexture(red / 255, green / 255, blue / 255)

    if R.tintSwatchFrame then
        R.tintSwatchFrame.tintTitle = "Tint: " .. GetTintPresetLabel(red, green, blue)
        R.tintSwatchFrame.tintBody = "RGB " .. red .. ", " .. green .. ", " .. blue .. ". Click to pick any colour."
        R.tintSwatchFrame:SetBackdropBorderColor(red / 255, green / 255, blue / 255, 0.92)
    end
end

function SetFieldValidation(editBox, isValid, title, body)
    if not editBox then
        return
    end

    editBox.validationValid = isValid ~= false
    editBox.tooltipTitle = title
    editBox.tooltipBody = body

    if editBox.enabledState == false then
        return
    end

    if isValid == false then
        ApplyEditBoxVisualState(editBox, "invalid")
        return
    end

    if editBox:HasFocus() then
        ApplyEditBoxVisualState(editBox, "focus")
    else
        ApplyEditBoxVisualState(editBox, "rest")
    end
end

function ValidateNumberField(editBox, title, minValue, maxValue, suffix)
    if not editBox then
        return true
    end

    fieldText = strtrim(editBox:GetText() or "")
    fieldValue = tonumber(fieldText)
    fieldValid = fieldValue ~= nil and fieldValue >= minValue and fieldValue <= maxValue
    fieldSuffix = suffix or ""

    if fieldValid then
        SetFieldValidation(editBox, true, title, title .. " accepts " .. minValue .. "-" .. maxValue .. fieldSuffix .. ".")
    else
        SetFieldValidation(editBox, false, title .. " out of range", "Use " .. minValue .. "-" .. maxValue .. fieldSuffix .. ".")
    end

    return fieldValid
end

function UpdateImageFieldValidation()
    if not R.iconBox then
        return true
    end

    validationOk = true
    iconText = strtrim(R.iconBox:GetText() or "")
    if iconText == "" then
        validationOk = false
        SetFieldValidation(R.iconBox, false, "Icon missing", "Enter a texture path or FileData ID before sending.")
    else
        SetFieldValidation(R.iconBox, true, "Icon", "Texture path or FileData ID.")
    end

    validationOk = ValidateNumberField(R.widthBox, "Width", 1, 512, " px") and validationOk
    validationOk = ValidateNumberField(R.heightBox, "Height", 1, 512, " px") and validationOk
    validationOk = ValidateNumberField(R.offsetXBox, "Offset X", -512, 512, " px") and validationOk
    validationOk = ValidateNumberField(R.offsetYBox, "Offset Y", -512, 512, " px") and validationOk
    validationOk = ValidateNumberField(R.zoomBox, "Zoom", 100, 800, "%") and validationOk

    return validationOk
end

function IsImageFieldStateValid()
    if not R.iconBox then
        return true, "Image fields are valid."
    end

    if R.iconBox.validationValid == false then
        return false, "Fix the icon field before continuing."
    end
    if R.widthBox and R.widthBox.validationValid == false then
        return false, "Fix the width field before continuing."
    end
    if R.heightBox and R.heightBox.validationValid == false then
        return false, "Fix the height field before continuing."
    end
    if R.offsetXBox and R.offsetXBox.validationValid == false then
        return false, "Fix offset X before continuing."
    end
    if R.offsetYBox and R.offsetYBox.validationValid == false then
        return false, "Fix offset Y before continuing."
    end
    if R.zoomBox and R.zoomBox.validationValid == false then
        return false, "Fix the zoom field before continuing."
    end

    return true, "Image fields are valid."
end

function RefreshPreview()
    if not R.previewText then
        return
    end

    R.previewText:SetText(GetChatPreviewText())
    if R.previewRouteText then
        R.previewRouteText:SetText("")
    end
    if R.previewRawText then
        R.previewRawText:SetText("")
    end
    UpdateChatPreviewChrome()
    RefreshCanvasPreview()
    UpdateInspectorChips()
    UpdateStudioHud()

    if R.iconBox and not R.iconBox:HasFocus() then
        R.iconBox:SetText(tostring(ImgSenderDB.icon or ""))
    end

    if R.widthBox and not R.widthBox:HasFocus() then
        R.widthBox:SetText(tostring(ClampIconSize(ImgSenderDB.iconWidth)))
    end

    if R.heightBox and not R.heightBox:HasFocus() then
        R.heightBox:SetText(tostring(ClampIconSize(ImgSenderDB.iconHeight)))
    end

    if R.offsetXBox and not R.offsetXBox:HasFocus() then
        R.offsetXBox:SetText(tostring(ClampOffset(ImgSenderDB.iconOffsetX)))
    end

    if R.offsetYBox and not R.offsetYBox:HasFocus() then
        R.offsetYBox:SetText(tostring(ClampOffset(ImgSenderDB.iconOffsetY)))
    end

    if R.zoomBox and not R.zoomBox:HasFocus() then
        R.zoomBox:SetText(tostring(ClampZoom(ImgSenderDB.iconZoom)))
    end

    if UpdateTransformButtons then
        UpdateTransformButtons()
    end

    if UpdateSizeLockButton then
        UpdateSizeLockButton()
    end

    UpdateTintWell()

    if UpdateTintPresetButtons then
        UpdateTintPresetButtons()
    end

    if R.targetBox and not R.targetBox:HasFocus() then
        R.targetBox:SetText(ImgSenderDB.target or "")
    end

    if R.targetLabel then
        if ImgSenderDB.channel == "CHANNEL" then
            R.targetLabel:SetText("Channel #")
        else
            R.targetLabel:SetText("Target")
        end
    end

    UpdateImageFieldValidation()
end

function GetStatusStyle(red, green, blue)
    red = red or 1
    green = green or 0.82
    blue = blue or 0

    if red >= 0.85 and green <= 0.45 then
        return UI.danger, { r = 0.18, g = 0.045, b = 0.06, a = 0.94 }, "ERR", "Error"
    end
    if green >= 0.85 and red <= 0.55 then
        return UI.success, { r = 0.045, g = 0.13, b = 0.085, a = 0.94 }, "OK", "Success"
    end
    return UI.accent2, { r = 0.16, g = 0.105, b = 0.045, a = 0.94 }, "WARN", "Notice"
end

-- The footer line that tells the player what just happened. Errors read red,
-- warnings amber, and everything else stays quiet.
function SetStatus(message, red, green, blue)
    if not R.statusText then
        return
    end

    statusAccent = GetStatusStyle(red, green, blue)
    R.statusText:SetText(ClipChipText(message or "", 90))
    R.statusText:SetTextColor(statusAccent.r, statusAccent.g, statusAccent.b, message and message ~= "" and 0.95 or 0.5)
end

function SaveIcon(icon)
    if not icon or icon == "" then
        return
    end
    PushEditorHistory("Icon")
    pickerSelectionSuppressed = false
    asset = GetAssetFromBoxes()
    asset.icon = GetCompactTextureValue(icon)
    if selectedAssetIndex and ImgSenderDB.assets and ImgSenderDB.assets[selectedAssetIndex] then
        asset.visible = ImgSenderDB.assets[selectedAssetIndex].visible ~= false
        asset.locked = ImgSenderDB.assets[selectedAssetIndex].locked == true
        ImgSenderDB.assets[selectedAssetIndex] = SaveDraftAsset(asset)
    else
        SaveDraftAsset(asset)
    end
    RefreshPreview()
    UpdateAssetButtons()
    UpdateSearchResults()
end

function AddCustomIcon()
    ImgSenderDB.icons = ImgSenderDB.icons or {}
    asset = SaveDraftAsset(GetAssetFromBoxes())
    icon = asset.icon
    iconKey = Normalize(icon)

    for index, savedIcon in ipairs(ImgSenderDB.icons) do
        if Normalize(savedIcon) == iconKey then
            table.remove(ImgSenderDB.icons, index)
            break
        end
    end

    table.insert(ImgSenderDB.icons, 1, icon)
    while #ImgSenderDB.icons > MAX_CUSTOM_ICONS do
        table.remove(ImgSenderDB.icons)
    end

    searchPage = 1
    UpdateSearchResults()
    SetStatus("Icon saved to the front of the grid.", 0.35, 1, 0.35)
end

function RemoveCustomIcon()
    ImgSenderDB.icons = ImgSenderDB.icons or {}
    asset = GetAssetFromBoxes()
    iconKey = Normalize(asset.icon)

    for index, savedIcon in ipairs(ImgSenderDB.icons) do
        if Normalize(savedIcon) == iconKey then
            table.remove(ImgSenderDB.icons, index)
            searchPage = 1
            UpdateSearchResults()
            SetStatus("Icon removed from your saved icons.", 0.35, 1, 0.35)
            return
        end
    end

    SetStatus("That icon is not in your saved icons.", 1, 0.75, 0.2)
end

function GetLayerSummaryText(asset, index)
    asset = NormalizeAsset(asset or ImgSenderDB)
    label = index and ("L" .. index) or "Draft"
    summary = label .. " " .. asset.width .. "x" .. asset.height .. " " .. asset.zoom .. "%"
    if asset.visible == false then
        summary = label .. " off " .. asset.width .. "x" .. asset.height
    elseif asset.locked then
        summary = label .. " lock " .. asset.width .. "x" .. asset.height
    end
    return summary
end

function IsSelectedAssetSoloed()
    if not selectedAssetIndex or not ImgSenderDB.assets or not ImgSenderDB.assets[selectedAssetIndex] then
        return false
    end

    hasHidden = false
    for index, asset in ipairs(ImgSenderDB.assets) do
        if index == selectedAssetIndex then
            if asset.visible == false then
                return false
            end
        elseif asset.visible ~= false then
            return false
        else
            hasHidden = true
        end
    end
    return hasHidden
end

function HasHiddenMessageAssets()
    for _, asset in ipairs(ImgSenderDB.assets or {}) do
        if asset.visible == false then
            return true
        end
    end
    return false
end

function IsSelectedAssetLocked()
    return false
end

function RejectLockedLayerEdit(action)
    return false
end

function RejectInvalidImageFields()
    UpdateImageFieldValidation()
    fieldsValid, fieldGuidance = IsImageFieldStateValid()
    if fieldsValid then
        return false
    end

    SetStatus(fieldGuidance, 1, 0.2, 0.2)
    UpdateAssetButtons()
    return true
end

function PulseAssetSlot(index, accent)
    button = assetButtons and assetButtons[index]
    if not button or not button.pulseOverlay then
        return
    end

    accent = accent or UI.accent
    button.pulseUntil = (GetTime and GetTime() or 0) + 0.36
    button.pulseOverlay:SetColorTexture(accent.r, accent.g, accent.b, 0.34)
    button.pulseOverlay:SetAlpha(1)
    button.pulseOverlay:Show()
    button:SetScript("OnUpdate", function(self)
        now = GetTime and GetTime() or 0
        remaining = (self.pulseUntil or 0) - now
        if remaining <= 0 then
            self.pulseOverlay:Hide()
            self:SetScript("OnUpdate", nil)
            return
        end
        self.pulseOverlay:SetAlpha(math.max(0, math.min(1, remaining / 0.36)))
    end)
end

function UpdateAssetButtons()
    assetCount = #(ImgSenderDB.assets or {})
    if assetCount > 0 and (not selectedAssetIndex or not ImgSenderDB.assets[selectedAssetIndex]) then
        selectedAssetIndex = 1
        SaveDraftAsset(ImgSenderDB.assets[selectedAssetIndex])
    end
    if R.assetCountText then
        visibleCount = GetVisibleMessageAssetCount()
        if assetCount > 0 then
            R.assetCountText:SetText(visibleCount .. "v/" .. assetCount)
        else
            R.assetCountText:SetText("Draft")
        end
        if assetCount > 0 and visibleCount == 0 then
            if R.assetCountChip then
                SetInfoChip(R.assetCountChip, R.assetCountText:GetText(), UI.danger)
            end
            R.assetCountText:SetTextColor(1, 0.35, 0.35, 1)
        elseif assetCount >= MAX_MESSAGE_IMAGES then
            if R.assetCountChip then
                SetInfoChip(R.assetCountChip, R.assetCountText:GetText(), UI.accent2)
            end
            R.assetCountText:SetTextColor(UI.accent2.r, UI.accent2.g, UI.accent2.b, 1)
        else
            if R.assetCountChip then
                SetInfoChip(R.assetCountChip, R.assetCountText:GetText(), assetCount > 0 and UI.accent3 or UI.borderSoft)
            end
            R.assetCountText:SetTextColor(UI.muted.r, UI.muted.g, UI.muted.b, UI.muted.a)
        end
    end

    UpdateDeliverySummary()
    RefreshSavedMessageDropdown()

    if R.layerSummaryText then
        selectedAsset = selectedAssetIndex and ImgSenderDB.assets and ImgSenderDB.assets[selectedAssetIndex]
        pendingLayerEdits = HasPendingLayerEdits()
        R.layerSummaryText:SetText((pendingLayerEdits and "* " or "") .. GetLayerSummaryText(selectedAsset or ImgSenderDB, selectedAsset and selectedAssetIndex or nil))
        if pendingLayerEdits then
            if R.layerSummaryChip then
                SetInfoChip(R.layerSummaryChip, R.layerSummaryText:GetText(), UI.accent)
            end
            R.layerSummaryText:SetTextColor(UI.accent.r, UI.accent.g, UI.accent.b, 1)
        elseif selectedAsset then
            if R.layerSummaryChip then
                SetInfoChip(R.layerSummaryChip, R.layerSummaryText:GetText(), UI.accent2)
            end
            R.layerSummaryText:SetTextColor(UI.accent2.r, UI.accent2.g, UI.accent2.b, 1)
        else
            if R.layerSummaryChip then
                SetInfoChip(R.layerSummaryChip, R.layerSummaryText:GetText(), UI.borderSoft)
            end
            R.layerSummaryText:SetTextColor(UI.muted.r, UI.muted.g, UI.muted.b, UI.muted.a)
        end
    end

    for index, button in ipairs(assetButtons) do
        asset = ImgSenderDB.assets and ImgSenderDB.assets[index]
        button.assetIndex = index
        if asset then
            asset = NormalizeAsset(asset)
            ApplyAssetTexture(button.texture, asset)
            button.texture:SetAlpha(asset.visible ~= false and 1 or 0.32)
            button.label:SetText(index)
            button.label:SetTextColor(1, 1, 1, 1)
            button.label:Show()
            if button.labelFrame then
                button.labelFrame:SetAlpha(1)
                button.labelFrame:Show()
            end
            if button.labelBg then
                button.labelBg:SetColorTexture(0, 0, 0, 0.96)
                button.labelBg:Show()
            end
            if button.labelBorder then
                button.labelBorder:Hide()
            end
            if button.metaLabel then
                button.metaLabel:Hide()
            end
            if button.tintDot then
                button.tintDot:SetColorTexture((asset.red or 255) / 255, (asset.green or 255) / 255, (asset.blue or 255) / 255, 0.95)
                if asset.red ~= 255 or asset.green ~= 255 or asset.blue ~= 255 then
                    button.tintDot:Show()
                else
                    button.tintDot:Hide()
                end
            end
            if button.stateBadge then
                stateText = nil
                stateAccent = UI.accent
                if selectedAssetIndex == index and HasPendingLayerEdits() then
                    stateText = "MOD"
                    stateAccent = UI.accent
                elseif asset.visible == false then
                    stateText = "H"
                    stateAccent = UI.danger
                elseif asset.locked then
                    stateText = "L"
                    stateAccent = UI.accent2
                elseif selectedAssetIndex == index then
                    stateText = "SEL"
                    stateAccent = UI.accent
                end
                if stateText then
                    button.stateBadge:SetText(stateText)
                    button.stateBadge:SetTextColor(1, 1, 1, 0.96)
                    button.stateBadge:Show()
                    if button.stateBadgeBg then
                        button.stateBadgeBg:SetColorTexture(stateAccent.r, stateAccent.g, stateAccent.b, 0.82)
                        button.stateBadgeBg:Show()
                    end
                else
                    button.stateBadge:Hide()
                    if button.stateBadgeBg then
                        button.stateBadgeBg:Hide()
                    end
                end
            end
            if button.stackRail then
                railColor = selectedAssetIndex == index and UI.accent or UI.accent3
                if asset.visible == false then
                    railColor = UI.danger
                elseif asset.locked then
                    railColor = UI.accent2
                end
                button.stackRail:SetColorTexture(railColor.r, railColor.g, railColor.b, selectedAssetIndex == index and 0.9 or 0.58)
                button.stackRail:Show()
                if button.layerGlow then
                    button.layerGlow:SetColorTexture(railColor.r, railColor.g, railColor.b, selectedAssetIndex == index and 0.18 or 0.08)
                end
                if button.layerInnerFrame then
                    button.layerInnerFrame:SetColorTexture(1, 1, 1, selectedAssetIndex == index and 0.08 or 0.032)
                end
                if button.layerMeter then
                    button.layerMeter:SetColorTexture(railColor.r, railColor.g, railColor.b, selectedAssetIndex == index and 0.88 or 0.36)
                    button.layerMeter:SetWidth(selectedAssetIndex == index and 22 or 12)
                    button.layerMeter:Show()
                end
                if button.cornerTL and button.cornerTR then
                    cornerAlpha = asset.visible == false and 0.22 or (selectedAssetIndex == index and 0.78 or 0.42)
                    button.cornerTL:SetColorTexture(railColor.r, railColor.g, railColor.b, cornerAlpha)
                    button.cornerTR:SetColorTexture(railColor.r, railColor.g, railColor.b, cornerAlpha)
                    if button.cornerBL then
                        button.cornerBL:SetColorTexture(railColor.r, railColor.g, railColor.b, cornerAlpha * 0.72)
                    end
                end
            end
            if button.transformLabel then
                if asset.zoom ~= 100 or asset.transform ~= "normal" then
                    transformText = asset.zoom ~= 100 and (asset.zoom .. "%") or GetTransformShortLabel(asset.transform)
                    if asset.transform ~= "normal" and asset.zoom ~= 100 then
                        transformText = asset.zoom .. " " .. GetTransformShortLabel(asset.transform)
                    end
                    button.transformLabel:SetText(transformText)
                    button.transformLabel:SetTextColor(asset.transform ~= "normal" and UI.accent2.r or UI.muted.r, asset.transform ~= "normal" and UI.accent2.g or UI.muted.g, asset.transform ~= "normal" and UI.accent2.b or UI.muted.b, asset.visible ~= false and 0.9 or 0.42)
                    button.transformLabel:Show()
                else
                    button.transformLabel:Hide()
                end
            end
            if button.emptyLabel then
                button.emptyLabel:Hide()
            end
            button:Show()
            if selectedAssetIndex == index then
                SetTileRestState(button, { r = 0.034, g = 0.037, b = 0.05, a = 0.94 }, { r = UI.accent.r, g = UI.accent.g, b = UI.accent.b, a = 1 })
            else
                SetTileRestState(button, { r = 0.025, g = 0.027, b = 0.035, a = 0.88 }, UI.border)
            end
            if button.stateBar then
                stateColor = UI.success
                stateAlpha = 0.88
                if asset.visible == false then
                    stateColor = UI.danger
                    stateAlpha = 0.82
                elseif asset.locked then
                    stateColor = UI.accent2
                    stateAlpha = 0.9
                elseif selectedAssetIndex == index then
                    stateColor = UI.accent
                    stateAlpha = 0.95
                end
                button.stateBar:SetColorTexture(stateColor.r, stateColor.g, stateColor.b, stateAlpha)
            end
            HideAssetSlotChrome(button)
            if selectedAssetIndex == index then
                ShowAssetSlotSelection(button, UI.accent)
            else
                HideAssetSlotSelection(button)
            end
        else
            button.texture:SetTexture(nil)
            button.texture:SetVertexColor(1, 1, 1, 1)
            button.texture:SetTexCoord(0, 1, 0, 1)
            button.texture:SetAlpha(1)
            button.label:SetText(index)
            button.label:SetTextColor(1, 1, 1, 1)
            button.label:Show()
            if button.labelFrame then
                button.labelFrame:SetAlpha(1)
                button.labelFrame:Show()
            end
            if button.labelBg then
                button.labelBg:SetColorTexture(0, 0, 0, 0.96)
                button.labelBg:Show()
            end
            if button.labelBorder then
                button.labelBorder:Hide()
            end
            if button.metaLabel then
                button.metaLabel:Hide()
            end
            if button.tintDot then
                button.tintDot:Hide()
            end
            if button.stateBadge then
                button.stateBadge:Hide()
            end
            if button.stateBadgeBg then
                button.stateBadgeBg:Hide()
            end
            if button.stackRail then
                button.stackRail:SetColorTexture(UI.borderSoft.r, UI.borderSoft.g, UI.borderSoft.b, 0.34)
                button.stackRail:Show()
            end
            if button.layerGlow then
                button.layerGlow:SetColorTexture(UI.borderSoft.r, UI.borderSoft.g, UI.borderSoft.b, 0.04)
            end
            if button.layerInnerFrame then
                button.layerInnerFrame:SetColorTexture(1, 1, 1, 0.022)
            end
            if button.layerMeter then
                button.layerMeter:Hide()
            end
            if button.cornerTL and button.cornerTR then
                button.cornerTL:SetColorTexture(UI.borderSoft.r, UI.borderSoft.g, UI.borderSoft.b, 0.28)
                button.cornerTR:SetColorTexture(UI.borderSoft.r, UI.borderSoft.g, UI.borderSoft.b, 0.28)
                if button.cornerBL then
                    button.cornerBL:SetColorTexture(UI.borderSoft.r, UI.borderSoft.g, UI.borderSoft.b, 0.16)
                end
            end
            if button.transformLabel then
                button.transformLabel:Hide()
            end
            if button.emptyLabel then
                button.emptyLabel:Hide()
            end
            button:Show()
            SetTileRestState(button, { r = 0.025, g = 0.027, b = 0.035, a = 0.88 }, UI.borderSoft)
            if button.stateBar then
                button.stateBar:SetColorTexture(UI.borderSoft.r, UI.borderSoft.g, UI.borderSoft.b, 0.46)
            end
            HideAssetSlotChrome(button)
            if selectedAssetIndex == index then
                ShowAssetSlotSelection(button, UI.accent)
            else
                HideAssetSlotSelection(button)
            end
        end
    end

    selectedAsset = selectedAssetIndex and ImgSenderDB.assets and ImgSenderDB.assets[selectedAssetIndex]
    layerCount = #(ImgSenderDB.assets or {})
    selectedLocked = false

    SetButtonEnabledState(R.duplicateLayerButton, selectedAsset and layerCount < MAX_MESSAGE_IMAGES)
    SetButtonEnabledState(R.deleteLayerButton, selectedAsset ~= nil)

    fieldsValid, fieldGuidance = IsImageFieldStateValid()
    pendingLayerEdits = HasPendingLayerEdits()
    editEnabled = not selectedLocked
    commitEnabled = editEnabled and fieldsValid
    SetButtonEnabledState(R.applyAssetButton, commitEnabled)
    if R.applyAssetButton then
        R.applyAssetButton:SetText(pendingLayerEdits and "Apply*" or "Apply")
        if not fieldsValid then
            R.applyAssetButton.tooltipTitle = "Check image settings"
            R.applyAssetButton.tooltipBody = fieldGuidance
        elseif pendingLayerEdits then
            R.applyAssetButton.tooltipTitle = "Apply pending edits"
            R.applyAssetButton.tooltipBody = "Save your unsaved changes to the selected image."
        else
            R.applyAssetButton.tooltipTitle = "Apply"
            R.applyAssetButton.tooltipBody = selectedAsset and "Nothing to apply - the selected image is up to date." or "Save the current settings."
        end
    end
    SetButtonEnabledState(R.addAssetButton, assetCount < MAX_MESSAGE_IMAGES and fieldsValid)
    if R.addAssetButton then
        if not fieldsValid then
            R.addAssetButton.tooltipTitle = "Check image settings"
            R.addAssetButton.tooltipBody = fieldGuidance
        elseif assetCount < MAX_MESSAGE_IMAGES then
            R.addAssetButton.tooltipTitle = "Add image"
            R.addAssetButton.tooltipBody = "Add the image you have set up to the message."
        else
            R.addAssetButton.tooltipTitle = "Message is full"
            R.addAssetButton.tooltipBody = "A message can hold at most " .. MAX_MESSAGE_IMAGES .. " images. Remove one to add another."
        end
    end
    if UpdateTransformButtons then
        UpdateTransformButtons()
    end
    SetButtonEnabledState(R.colorButton, editEnabled)
    SetButtonEnabledState(R.resetAssetButton, editEnabled)
    SetButtonEnabledState(R.resetAssetButton, editEnabled)
    SetButtonEnabledState(R.clearButton, assetCount > 0)
    if R.clearButton then
        R.clearButton.tooltipTitle = assetCount > 0 and "Clear message" or "Nothing to clear"
        R.clearButton.tooltipBody = assetCount > 0 and "Remove all images from the current message." or "Add an image before clearing the message."
    end
    SetEditBoxEnabledState(R.iconBox, editEnabled)
    SetEditBoxEnabledState(R.widthBox, editEnabled)
    SetEditBoxEnabledState(R.heightBox, editEnabled)
    SetEditBoxEnabledState(R.offsetXBox, editEnabled)
    SetEditBoxEnabledState(R.offsetYBox, editEnabled)
    SetEditBoxEnabledState(R.zoomBox, editEnabled)
    if editEnabled then
        UpdateImageFieldValidation()
    end
    if R.tintSwatchFrame then
        R.tintSwatchFrame:SetAlpha(editEnabled and 1 or 0.35)
    elseif R.tintSwatch then
        R.tintSwatch:SetAlpha(editEnabled and 1 or 0.35)
    end
    for _, button in ipairs(nudgeButtons) do
        SetButtonEnabledState(button, editEnabled)
    end
    for _, button in ipairs(sizePresetButtons) do
        SetButtonEnabledState(button, editEnabled)
    end
    for _, button in ipairs(zoomPresetButtons) do
        SetButtonEnabledState(button, editEnabled)
    end
    for _, button in ipairs(filterButtons) do
        SetButtonEnabledState(button, editEnabled)
    end
end

function LoadAssetIntoEditor(index)
    asset = ImgSenderDB.assets and ImgSenderDB.assets[index]
    if not asset then
        return false
    end
    if RejectPendingLayerSwitch(index) then
        return false
    end

    selectedAssetIndex = index
    SaveDraftAsset(asset)
    RefreshPreview()
    UpdateAssetButtons()
    PulseAssetSlot(index, UI.accent)
    SetStatus("Editing image " .. index .. ".", 0.35, 1, 0.35)
    return true
end

function AddMessageAsset()
    if RejectInvalidImageFields() then
        return false
    end

    ImgSenderDB.assets = ImgSenderDB.assets or {}
    if #ImgSenderDB.assets >= MAX_MESSAGE_IMAGES then
        SetStatus("Message already has " .. MAX_MESSAGE_IMAGES .. " images.", 1, 0.75, 0.2)
        return false
    end

    PushEditorHistory("Add")
    asset = GetAssetFromBoxes()
    asset.visible = true
    asset.locked = false
    asset = SaveDraftAsset(asset)
    ImgSenderDB.assets[#ImgSenderDB.assets + 1] = asset
    selectedAssetIndex = #ImgSenderDB.assets
    RefreshPreview()
    UpdateAssetButtons()
    PulseAssetSlot(selectedAssetIndex, UI.success)
    return true
end

function ActivateAssetSlot(index)
    ImgSenderDB.assets = ImgSenderDB.assets or {}
    if ImgSenderDB.assets[index] then
        LoadAssetIntoEditor(index)
        return
    end

    if RejectInvalidImageFields() then
        return
    end

    if #ImgSenderDB.assets >= MAX_MESSAGE_IMAGES then
        SetStatus("Message already has " .. MAX_MESSAGE_IMAGES .. " images.", 1, 0.75, 0.2)
        return
    end

    PushEditorHistory("Add")
    asset = GetAssetFromBoxes()
    asset.visible = true
    asset.locked = false
    asset = SaveDraftAsset(asset)
    insertIndex = math.min(index, #ImgSenderDB.assets + 1)
    table.insert(ImgSenderDB.assets, insertIndex, asset)
    selectedAssetIndex = insertIndex
    RefreshPreview()
    UpdateAssetButtons()
    PulseAssetSlot(selectedAssetIndex, UI.success)
    SetStatus("Added image " .. selectedAssetIndex .. ".", 0.35, 1, 0.35)
end

function ApplyMessageAsset()
    if RejectLockedLayerEdit("apply changes") then
        return false
    end

    if RejectInvalidImageFields() then
        return false
    end

    if selectedAssetIndex and ImgSenderDB.assets and ImgSenderDB.assets[selectedAssetIndex] and not HasPendingLayerEdits() then
        SetStatus("Nothing to apply - no changes were made.", 1, 0.75, 0.2)
        UpdateAssetButtons()
        return false
    end

    PushEditorHistory("Apply")
    asset = SaveDraftAsset(GetAssetFromBoxes())
    if selectedAssetIndex and ImgSenderDB.assets and ImgSenderDB.assets[selectedAssetIndex] then
        ImgSenderDB.assets[selectedAssetIndex] = asset
        RefreshPreview()
        UpdateAssetButtons()
        return true
    end

    RefreshPreview()
    UpdateAssetButtons()
    return false
end

function ClearMessageAssets()
    if ImgSenderDB.assets and #ImgSenderDB.assets > 0 then
        PushEditorHistory("Clear")
    end
    ImgSenderDB.assets = {}
    selectedAssetIndex = nil
    RefreshPreview()
    UpdateAssetButtons()
end

function IsImgSenderTextInputFocused()
    if GetCurrentKeyBoardFocus and GetCurrentKeyBoardFocus() then
        return true
    end
    if R.payloadPanelTextBox and R.payloadPanelTextBox.HasFocus and R.payloadPanelTextBox:HasFocus() then
        return true
    end
    if R.targetBox and R.targetBox.HasFocus and R.targetBox:HasFocus() then
        return true
    end
    if R.iconBox and R.iconBox.HasFocus and R.iconBox:HasFocus() then
        return true
    end
    if R.widthBox and R.widthBox.HasFocus and R.widthBox:HasFocus() then
        return true
    end
    if R.heightBox and R.heightBox.HasFocus and R.heightBox:HasFocus() then
        return true
    end
    if R.offsetXBox and R.offsetXBox.HasFocus and R.offsetXBox:HasFocus() then
        return true
    end
    if R.offsetYBox and R.offsetYBox.HasFocus and R.offsetYBox:HasFocus() then
        return true
    end
    if R.zoomBox and R.zoomBox.HasFocus and R.zoomBox:HasFocus() then
        return true
    end
    return false
end

function HandleFrameKeyDown(self, key)
    if self.SetPropagateKeyboardInput then
        self:SetPropagateKeyboardInput(true)
    end
    if key ~= "BACKSPACE" or IsImgSenderTextInputFocused() then
        return
    end

    if R.backspaceDeleteHeld then
        if self.SetPropagateKeyboardInput then
            self:SetPropagateKeyboardInput(false)
        end
        return
    end

    R.backspaceDeleteHeld = true
    DeleteSelectedAsset()
    if self.SetPropagateKeyboardInput then
        self:SetPropagateKeyboardInput(false)
    end
end

function HandleFrameKeyUp(self, key)
    if key == "BACKSPACE" then
        R.backspaceDeleteHeld = false
    end
    if self.SetPropagateKeyboardInput then
        self:SetPropagateKeyboardInput(true)
    end
end

function DeleteSelectedAsset()
    if not selectedAssetIndex or not ImgSenderDB.assets or not ImgSenderDB.assets[selectedAssetIndex] then
        SetStatus("Select an image slot first.", 1, 0.75, 0.2)
        return
    end
    if RejectLockedLayerEdit("delete") then
        return
    end

    removedIndex = selectedAssetIndex
    PushEditorHistory("Delete")
    table.remove(ImgSenderDB.assets, removedIndex)

    if #ImgSenderDB.assets > 0 then
        selectedAssetIndex = math.min(removedIndex, #ImgSenderDB.assets)
        SaveDraftAsset(ImgSenderDB.assets[selectedAssetIndex])
    else
        selectedAssetIndex = nil
    end

    RefreshPreview()
    UpdateAssetButtons()
    SetStatus("Deleted image " .. removedIndex .. ".", 0.35, 1, 0.35)
end

function DuplicateSelectedAsset()
    ImgSenderDB.assets = ImgSenderDB.assets or {}
    if #ImgSenderDB.assets >= MAX_MESSAGE_IMAGES then
        SetStatus("Message already has " .. MAX_MESSAGE_IMAGES .. " images.", 1, 0.75, 0.2)
        return
    end

    sourceIndex = selectedAssetIndex
    source = sourceIndex and ImgSenderDB.assets[sourceIndex] or GetAssetFromBoxes()
    if not source then
        SetStatus("Nothing to duplicate.", 1, 0.75, 0.2)
        return
    end

    asset = NormalizeAsset(source)
    insertIndex = sourceIndex and (sourceIndex + 1) or (#ImgSenderDB.assets + 1)
    PushEditorHistory("Duplicate")
    table.insert(ImgSenderDB.assets, insertIndex, asset)
    selectedAssetIndex = insertIndex
    SaveDraftAsset(asset)
    RefreshPreview()
    UpdateAssetButtons()
    SetStatus("Duplicated image " .. selectedAssetIndex .. ".", 0.35, 1, 0.35)
end

function MoveSelectedAsset(direction)
    if not selectedAssetIndex or not ImgSenderDB.assets or not ImgSenderDB.assets[selectedAssetIndex] then
        SetStatus("Select an image slot first.", 1, 0.75, 0.2)
        return
    end

    nextIndex = selectedAssetIndex + direction
    if nextIndex < 1 or nextIndex > #ImgSenderDB.assets then
        return
    end

    PushEditorHistory("Move")
    ImgSenderDB.assets[selectedAssetIndex], ImgSenderDB.assets[nextIndex] = ImgSenderDB.assets[nextIndex], ImgSenderDB.assets[selectedAssetIndex]
    selectedAssetIndex = nextIndex
    SaveDraftAsset(ImgSenderDB.assets[selectedAssetIndex])
    RefreshPreview()
    UpdateAssetButtons()
    SetStatus("Moved image to slot " .. selectedAssetIndex .. ".", 0.35, 1, 0.35)
end

function ToggleSelectedAssetVisibility()
    if not selectedAssetIndex or not ImgSenderDB.assets or not ImgSenderDB.assets[selectedAssetIndex] then
        SetStatus("Select an image slot first.", 1, 0.75, 0.2)
        return
    end

    PushEditorHistory("Visibility")
    asset = NormalizeAsset(ImgSenderDB.assets[selectedAssetIndex])
    asset.visible = asset.visible == false
    ImgSenderDB.assets[selectedAssetIndex] = asset
    SaveDraftAsset(asset)
    RefreshPreview()
    UpdateAssetButtons()
    PulseAssetSlot(selectedAssetIndex, asset.visible == false and UI.danger or UI.success)
    SetStatus((asset.visible == false and "Hid" or "Showed") .. " image " .. selectedAssetIndex .. ".", 0.35, 1, 0.35)
end

function ToggleAssetSlotVisibility(index)
    ImgSenderDB.assets = ImgSenderDB.assets or {}
    asset = ImgSenderDB.assets[index]
    if not asset then
        SetStatus("No image in slot " .. tostring(index) .. ".", 1, 0.75, 0.2)
        return
    end

    PushEditorHistory("Visibility")
    asset = NormalizeAsset(asset)
    asset.visible = asset.visible == false
    ImgSenderDB.assets[index] = asset
    if selectedAssetIndex == index then
        SaveDraftAsset(asset)
    end
    RefreshPreview()
    UpdateAssetButtons()
    PulseAssetSlot(index, asset.visible == false and UI.danger or UI.success)
    SetStatus((asset.visible == false and "Hid" or "Showed") .. " image " .. index .. ".", 0.35, 1, 0.35)
end

function ShowAllMessageAssets()
    if not ImgSenderDB.assets or #ImgSenderDB.assets == 0 then
        SetStatus("No message images.", 1, 0.75, 0.2)
        return
    end

    if not HasHiddenMessageAssets() then
        SetStatus("All images already visible.", 1, 0.75, 0.2)
        return
    end

    PushEditorHistory("Show All")
    for index, asset in ipairs(ImgSenderDB.assets) do
        asset = NormalizeAsset(asset)
        asset.visible = true
        ImgSenderDB.assets[index] = asset
    end
    if selectedAssetIndex and ImgSenderDB.assets[selectedAssetIndex] then
        SaveDraftAsset(ImgSenderDB.assets[selectedAssetIndex])
    end
    RefreshPreview()
    UpdateAssetButtons()
    SetStatus("All images visible.", 0.35, 1, 0.35)
end

function ToggleSelectedAssetSolo()
    if not selectedAssetIndex or not ImgSenderDB.assets or not ImgSenderDB.assets[selectedAssetIndex] then
        SetStatus("Select an image slot first.", 1, 0.75, 0.2)
        return
    end

    if #ImgSenderDB.assets <= 1 then
        SetStatus("Add a second image before showing one on its own.", 1, 0.75, 0.2)
        return
    end

    restoreAll = IsSelectedAssetSoloed()
    PushEditorHistory("Solo")
    for index, asset in ipairs(ImgSenderDB.assets) do
        asset = NormalizeAsset(asset)
        asset.visible = restoreAll or index == selectedAssetIndex
        ImgSenderDB.assets[index] = asset
    end
    SaveDraftAsset(ImgSenderDB.assets[selectedAssetIndex])
    RefreshPreview()
    UpdateAssetButtons()
    PulseAssetSlot(selectedAssetIndex, restoreAll and UI.success or UI.accent)
    SetStatus(restoreAll and "All images visible." or ("Soloed image " .. selectedAssetIndex .. "."), 0.35, 1, 0.35)
end

function IsAssetSlotSoloed(index)
    if not index or not ImgSenderDB.assets or not ImgSenderDB.assets[index] then
        return false
    end

    if ImgSenderDB.assets[index].visible == false then
        return false
    end

    for assetIndex, asset in ipairs(ImgSenderDB.assets) do
        if assetIndex ~= index and asset.visible ~= false then
            return false
        end
    end
    return #ImgSenderDB.assets > 1
end

function ToggleAssetSlotSolo(index)
    ImgSenderDB.assets = ImgSenderDB.assets or {}
    if not ImgSenderDB.assets[index] then
        SetStatus("No image in slot " .. tostring(index) .. ".", 1, 0.75, 0.2)
        return
    end
    if #ImgSenderDB.assets <= 1 then
        SetStatus("Add a second image before showing one on its own.", 1, 0.75, 0.2)
        return
    end

    restoreAll = IsAssetSlotSoloed(index)
    PushEditorHistory("Solo")
    for assetIndex, asset in ipairs(ImgSenderDB.assets) do
        asset = NormalizeAsset(asset)
        asset.visible = restoreAll or assetIndex == index
        ImgSenderDB.assets[assetIndex] = asset
    end
    if selectedAssetIndex and ImgSenderDB.assets[selectedAssetIndex] then
        SaveDraftAsset(ImgSenderDB.assets[selectedAssetIndex])
    end
    RefreshPreview()
    UpdateAssetButtons()
    PulseAssetSlot(index, restoreAll and UI.success or UI.accent)
    SetStatus(restoreAll and "All images visible." or ("Soloed image " .. index .. "."), 0.35, 1, 0.35)
end

function ToggleSelectedAssetLock()
    if not selectedAssetIndex or not ImgSenderDB.assets or not ImgSenderDB.assets[selectedAssetIndex] then
        SetStatus("Select an image slot first.", 1, 0.75, 0.2)
        return
    end

    PushEditorHistory("Lock")
    asset = NormalizeAsset(ImgSenderDB.assets[selectedAssetIndex])
    asset.locked = not asset.locked
    ImgSenderDB.assets[selectedAssetIndex] = asset
    SaveDraftAsset(asset)
    RefreshPreview()
    UpdateAssetButtons()
    PulseAssetSlot(selectedAssetIndex, asset.locked and UI.accent2 or UI.success)
    SetStatus((asset.locked and "Locked" or "Unlocked") .. " image " .. selectedAssetIndex .. ".", 0.35, 1, 0.35)
end

function ToggleAssetSlotLock(index)
    ImgSenderDB.assets = ImgSenderDB.assets or {}
    asset = ImgSenderDB.assets[index]
    if not asset then
        SetStatus("No image in slot " .. tostring(index) .. ".", 1, 0.75, 0.2)
        return
    end

    PushEditorHistory("Lock")
    asset = NormalizeAsset(asset)
    asset.locked = not asset.locked
    ImgSenderDB.assets[index] = asset
    if selectedAssetIndex == index then
        SaveDraftAsset(asset)
    end
    RefreshPreview()
    UpdateAssetButtons()
    PulseAssetSlot(index, asset.locked and UI.accent2 or UI.success)
    SetStatus((asset.locked and "Locked" or "Unlocked") .. " image " .. index .. ".", 0.35, 1, 0.35)
end

function HandleAssetSlotClick(index, mouseButton)
    ImgSenderDB.assets = ImgSenderDB.assets or {}
    asset = ImgSenderDB.assets[index]

    if not asset then
        if mouseButton == "LeftButton" then
            ActivateAssetSlot(index)
        end
        return
    end

    LoadAssetIntoEditor(index)
end

function ResetAssetOptions()
    if RejectLockedLayerEdit("reset") then
        return
    end

    currentIcon = ImgSenderDB.icon or DEFAULTS.icon
    PushEditorHistory("Reset")
    asset = SaveDraftAsset({
        icon = currentIcon,
        width = DEFAULTS.iconWidth,
        height = DEFAULTS.iconHeight,
        offsetX = DEFAULTS.iconOffsetX,
        offsetY = DEFAULTS.iconOffsetY,
        zoom = DEFAULTS.iconZoom,
        transform = DEFAULTS.iconTransform,
        red = DEFAULTS.iconRed,
        green = DEFAULTS.iconGreen,
        blue = DEFAULTS.iconBlue,
        visible = selectedAssetIndex and ImgSenderDB.assets and ImgSenderDB.assets[selectedAssetIndex] and ImgSenderDB.assets[selectedAssetIndex].visible ~= false,
    })
    if selectedAssetIndex and ImgSenderDB.assets and ImgSenderDB.assets[selectedAssetIndex] then
        ImgSenderDB.assets[selectedAssetIndex] = asset
    end
    RefreshPreview()
    UpdateAssetButtons()
end

function ResetAssetGroup(group)
    if RejectLockedLayerEdit("reset") then
        return
    end

    if group == "all" then
        ResetAssetOptions()
        SetStatus("Options reset.", 0.35, 1, 0.35)
        return
    end

    asset = GetAssetFromBoxes()
    historyLabel = "Reset"
    statusText = "Reset."

    if group == "size" then
        asset.width = DEFAULTS.iconWidth
        asset.height = DEFAULTS.iconHeight
        historyLabel = "Reset Size"
        statusText = "Size reset."
    elseif group == "offset" then
        asset.offsetX = DEFAULTS.iconOffsetX
        asset.offsetY = DEFAULTS.iconOffsetY
        historyLabel = "Reset Offset"
        statusText = "Offset reset."
    elseif group == "zoom" then
        asset.zoom = DEFAULTS.iconZoom
        historyLabel = "Reset Zoom"
        statusText = "Zoom reset."
    elseif group == "transform" then
        asset.transform = DEFAULTS.iconTransform
        historyLabel = "Reset Transform"
        statusText = "Transform reset."
    elseif group == "tint" then
        asset.red = DEFAULTS.iconRed
        asset.green = DEFAULTS.iconGreen
        asset.blue = DEFAULTS.iconBlue
        historyLabel = "Reset Tint"
        statusText = "Tint reset."
    else
        return
    end

    if R.widthBox then
        R.widthBox:SetText(tostring(asset.width))
    end
    if R.heightBox then
        R.heightBox:SetText(tostring(asset.height))
    end
    if R.offsetXBox then
        R.offsetXBox:SetText(tostring(asset.offsetX))
    end
    if R.offsetYBox then
        R.offsetYBox:SetText(tostring(asset.offsetY))
    end
    if R.zoomBox then
        R.zoomBox:SetText(tostring(asset.zoom))
    end
    ImgSenderDB.iconTransform = asset.transform
    ImgSenderDB.iconRotation = asset.transform

    CommitEditorAsset(asset, historyLabel)
    SetStatus(statusText, 0.35, 1, 0.35)
end

function CycleAssetTransform()
    SetAssetTransform(GetNextTransform(ImgSenderDB.iconTransform or ImgSenderDB.iconRotation), "Transform")
end

function SetAssetTransform(transform, historyLabel)
    if RejectLockedLayerEdit("transform") then
        return
    end

    transform = ClampTransform(transform)
    if ClampTransform(ImgSenderDB.iconTransform or ImgSenderDB.iconRotation) == transform then
        UpdateTransformButtons()
        return
    end

    PushEditorHistory(historyLabel or "Transform")
    ImgSenderDB.iconTransform = transform
    ImgSenderDB.iconRotation = ImgSenderDB.iconTransform

    asset = SaveDraftAsset(GetAssetFromBoxes())
    if selectedAssetIndex and ImgSenderDB.assets and ImgSenderDB.assets[selectedAssetIndex] then
        ImgSenderDB.assets[selectedAssetIndex] = asset
    end
    RefreshPreview()
    UpdateAssetButtons()
    SetStatus("Transform set to " .. GetTransformLabel(ImgSenderDB.iconTransform) .. ".", 0.35, 1, 0.35)
end

function SetDraftTint(red, green, blue, historyLabel, skipHistory)
    if RejectLockedLayerEdit("tint") then
        return
    end

    if not skipHistory then
        PushEditorHistory(historyLabel or "Tint")
    end
    ImgSenderDB.iconRed = ClampColor(red)
    ImgSenderDB.iconGreen = ClampColor(green)
    ImgSenderDB.iconBlue = ClampColor(blue)
    if selectedAssetIndex and ImgSenderDB.assets and ImgSenderDB.assets[selectedAssetIndex] then
        asset = NormalizeAsset(ImgSenderDB.assets[selectedAssetIndex])
        asset.red = ImgSenderDB.iconRed
        asset.green = ImgSenderDB.iconGreen
        asset.blue = ImgSenderDB.iconBlue
        ImgSenderDB.assets[selectedAssetIndex] = asset
    end
    RefreshPreview()
    UpdateAssetButtons()
end

function OpenTintColorPicker()
    if not ColorPickerFrame then
        SetStatus("Color picker unavailable.", 1, 0.75, 0.2)
        return
    end

    previousRed = ClampColor(ImgSenderDB.iconRed)
    previousGreen = ClampColor(ImgSenderDB.iconGreen)
    previousBlue = ClampColor(ImgSenderDB.iconBlue)
    PushEditorHistory("Tint")

    function OnColorChanged()
        red, green, blue = ColorPickerFrame:GetColorRGB()
        SetDraftTint(red * 255, green * 255, blue * 255, nil, true)
    end

    function OnColorCancelled()
        SetDraftTint(previousRed, previousGreen, previousBlue, nil, true)
    end

    info = {
        r = previousRed / 255,
        g = previousGreen / 255,
        b = previousBlue / 255,
        swatchFunc = OnColorChanged,
        cancelFunc = OnColorCancelled,
        hasOpacity = false,
    }

    if ColorPickerFrame.SetupColorPickerAndShow then
        ColorPickerFrame:SetupColorPickerAndShow(info)
    else
        ColorPickerFrame.hasOpacity = false
        ColorPickerFrame.previousValues = { r = info.r, g = info.g, b = info.b }
        ColorPickerFrame.func = OnColorChanged
        ColorPickerFrame.cancelFunc = OnColorCancelled
        ColorPickerFrame:SetColorRGB(info.r, info.g, info.b)
        ColorPickerFrame:Show()
    end
end

function ApplyTintPreset(preset)
    if not preset then
        return
    end

    SetDraftTint(preset.red, preset.green, preset.blue, "Filter")
    SetStatus("Filter set to " .. preset.label .. ".", 0.35, 1, 0.35)
end

function GetPickerIcons()
    results = {}
    seen = {}

    function AddResult(name, path, source, group)
        if path == nil or path == "" then
            return
        end
        key = Normalize(path)
        if seen[key] then
            return
        end
        seen[key] = true
        results[#results + 1] = { name = name, path = path, source = source, group = group or "other" }
    end

    if pickerMode == "all" or pickerMode == "other" then
        for index, icon in ipairs(ImgSenderDB.icons or {}) do
            AddResult("Saved " .. index, icon, "saved", "other")
        end
    end

    for _, icon in ipairs(ICON_LIBRARY) do
        group = InferPickerGroup(icon)
        if pickerMode == "all" or pickerMode == group then
            AddResult(icon.name, icon.path, "library", group)
        end
    end

    return results
end

function UpdatePickerModeButtons()
    for mode, button in pairs(pickerModeButtons) do
        active = pickerMode == mode
        button.isActive = active
        if active then
            button.normalBg = {
                r = math.min(1, UI.accent.r * 0.3 + UI.panelRaised.r),
                g = math.min(1, UI.accent.g * 0.3 + UI.panelRaised.g),
                b = math.min(1, UI.accent.b * 0.3 + UI.panelRaised.b),
                a = 0.96,
            }
            button.normalBorder = UI.accent
            button.hoverBorder = UI.accent
            button:SetBackdropColor(button.normalBg.r, button.normalBg.g, button.normalBg.b, button.normalBg.a)
            button:SetBackdropBorderColor(UI.accent.r, UI.accent.g, UI.accent.b, 1)
            if button.label then
                button.label:SetTextColor(UI.text.r, UI.text.g, UI.text.b, UI.text.a)
            end
        else
            button.normalBg = { r = UI.panelRaised.r, g = UI.panelRaised.g, b = UI.panelRaised.b, a = 0.85 }
            button.normalBorder = UI.borderSoft
            button.hoverBorder = UI.accent
            button:SetBackdropColor(button.normalBg.r, button.normalBg.g, button.normalBg.b, button.normalBg.a)
            button:SetBackdropBorderColor(UI.borderSoft.r, UI.borderSoft.g, UI.borderSoft.b, UI.borderSoft.a)
            if button.label then
                button.label:SetTextColor(UI.muted.r, UI.muted.g, UI.muted.b, UI.muted.a)
            end
        end
    end
end

function SetPickerMode(mode)
    if not IsValidPickerMode(mode) then
        return
    end

    pickerMode = mode
    searchPage = 1
    UpdatePickerModeButtons()
    UpdateSearchResults()
end

function GetPickerEmptyText()
    if pickerMode == "all" then
        return "No icons available."
    end
    return "No " .. string.lower(GetPickerGroupLabel(pickerMode)) .. " icons in this view."
end

function IsCurrentPickerIcon(path)
    if pickerSelectionSuppressed then
        return false
    end
    currentKey = Normalize(ImgSenderDB.icon)
    if currentKey == "" then
        return false
    end

    if Normalize(path) == currentKey then
        return true
    end

    return Normalize(GetCompactTextureValue(path)) == currentKey
end

function UpdateSearchResults()
    if not R.frame then
        return
    end

    searchResults = GetPickerIcons()
    UpdatePickerModeButtons()

    pageSize = #resultButtons
    maxPage = math.max(1, math.ceil(#searchResults / pageSize))
    if searchPage > maxPage then
        searchPage = maxPage
    end

    offset = (searchPage - 1) * pageSize
    for index, button in ipairs(resultButtons) do
        result = searchResults[offset + index]
        if result then
            isSelected = IsCurrentPickerIcon(result.path)
            button.icon = result
            button.resultIndex = offset + index
            button.texture:SetTexture(nil)
            button.texture:SetTexture(GetTextureValue(result.path))
            button.texture:SetAlpha(1)
            if isSelected then
                SetTileRestState(button, UI.panelRaised, { r = UI.accent.r, g = UI.accent.g, b = UI.accent.b, a = 1 })
            else
                SetTileRestState(button, { r = UI.field.r, g = UI.field.g, b = UI.field.b, a = 0.9 }, UI.borderSoft)
            end
            button:Show()
        else
            button.icon = nil
            button.resultIndex = nil
            button.texture:SetTexture(nil)
            button:Hide()
        end
    end

    if R.pickerEmptyText then
        if #searchResults == 0 then
            R.pickerEmptyText:SetText(GetPickerEmptyText())
            if R.pickerEmptyFrame then
                R.pickerEmptyFrame:Show()
            end
            R.pickerEmptyText:Show()
        else
            if R.pickerEmptyFrame then
                R.pickerEmptyFrame:Hide()
            end
            R.pickerEmptyText:Hide()
        end
    end

    if R.searchPageText then
        R.searchPageText:SetText(searchPage .. "/" .. maxPage)
    end
    if R.previousPageButton then
        SetButtonEnabledState(R.previousPageButton, searchPage > 1 and #searchResults > 0)
        R.previousPageButton.tooltipTitle = searchPage > 1 and "Previous page" or "First page"
        R.previousPageButton.tooltipBody = searchPage > 1 and "Show the previous page of icon results." or "Already on the first icon page."
    end
    if R.nextPageButton then
        SetButtonEnabledState(R.nextPageButton, searchPage < maxPage and #searchResults > 0)
        R.nextPageButton.tooltipTitle = searchPage < maxPage and "Next page" or "Last page"
        R.nextPageButton.tooltipBody = searchPage < maxPage and "Show the next page of icon results." or "Already on the last icon page."
    end
    if R.savedIconCountText then
        R.savedIconCountText:SetText("P " .. #(ImgSenderDB.icons or {}) .. "/" .. MAX_CUSTOM_ICONS)
    end
    if R.libraryIconCountText then
        R.libraryIconCountText:SetText(tostring(#searchResults))
    end

    UpdateAssetButtons()
end

function SendRawAddonWhisper(prefix, payload, target)
    if not C_ChatInfo or type(C_ChatInfo.SendAddonMessage) ~= "function" then
        return false, "C_ChatInfo.SendAddonMessage unavailable"
    end
    if not target or target == "" then
        return false, "Target required for " .. tostring(prefix) .. "."
    end
    if C_ChatInfo.RegisterAddonMessagePrefix then
        pcall(C_ChatInfo.RegisterAddonMessagePrefix, prefix)
    end
    ok, result = pcall(C_ChatInfo.SendAddonMessage, prefix, tostring(payload or ""), "WHISPER", target)
    if not ok then
        return false, result
    end
    successValue = Enum and Enum.SendAddonMessageResult and Enum.SendAddonMessageResult.Success
    if result ~= nil and result ~= true and result ~= 0 and (successValue == nil or result ~= successValue) then
        return false, tostring(RESULT_NAMES[result] or result)
    end
    return true, result
end

function SendAceCommWhisper(prefix, payload, addonName, target, priority)
    aceComm, err = GetAceCommLibrary(addonName)
    if not aceComm then
        return false, err
    end
    if not target or target == "" then
        return false, "Target required for " .. tostring(prefix) .. "."
    end
    ok, result = pcall(aceComm.SendCommMessage, aceComm, prefix, tostring(payload or ""), "WHISPER", target, priority or "BULK")
    if not ok then
        return false, result
    end
    return true, result
end

function EncodeHealBotShareText(text)
    TryLoadAddonCompat("HealBot")
    deflate, err = GetLibStubLibrary("LibDeflate")
    if not deflate or type(deflate.CompressDeflate) ~= "function" or type(deflate.EncodeForPrint) ~= "function" then
        return nil, "LibDeflate EncodeForPrint unavailable: " .. tostring(err)
    end
    compressed = deflate:CompressDeflate(tostring(text or ""), { level = 9 })
    if not compressed then
        return nil, "LibDeflate CompressDeflate failed"
    end
    encoded = deflate:EncodeForPrint(compressed)
    if not encoded then
        return nil, "LibDeflate EncodeForPrint failed"
    end
    return encoded
end

function SendRCLCImage(target, imageText)
    if not target or target == "" then
        return false, "Target required for RCLC."
    end
    loaded, loadErr = TryLoadAddonCompat("RCLootCouncil")
    if not loaded then
        return false, "RCLootCouncil not loaded: " .. tostring(loadErr)
    end
    addon = _G.RCLootCouncil
    if not addon or type(addon.Require) ~= "function" then
        return false, "RCLootCouncil.Require unavailable"
    end
    okC, comms = pcall(addon.Require, "Services.Comms")
    if not okC or not comms then
        return false, "Services.Comms unavailable: " .. tostring(comms)
    end
    okP, player = pcall(addon.Require, "Data.Player")
    if not okP or not player then
        return false, "Data.Player unavailable: " .. tostring(player)
    end
    p = player:Get(target)
    if not p or type(p.GetRealm) ~= "function" then
        return false, "Bad RCLC target player: " .. tostring(target)
    end
    trader = target
    if type(Ambiguate) == "function" then
        trader = Ambiguate(target, "short")
    end
    winner = UnitName("player") or "player"
    ok, result = pcall(comms.Send, comms, {
        prefix = addon.PREFIXES and addon.PREFIXES.MAIN or "RCLC",
        target = p,
        command = "do_trade",
        data = { trader, imageText, winner },
    })
    if not ok then
        return false, result
    end
    return true, result
end

function GetFullPlayerName()
    name, realm = UnitFullName("player")
    name = name or UnitName("player") or "player"
    if realm and realm ~= "" then
        return name .. "-" .. realm
    end
    if type(GetNormalizedRealmName) == "function" then
        realm = GetNormalizedRealmName()
        if realm and realm ~= "" then
            return name .. "-" .. realm
        end
    end
    return name
end

function ExpandSenderTemplate(template, imageText)
    template = tostring(template or "")
    template = template:gsub("{{image}}", tostring(imageText or ""))
    template = template:gsub("{{player}}", tostring(GetFullPlayerName and GetFullPlayerName() or "player"))
    return template
end

function SendTemplateAddonMessage(sender, imageText, target)
    if not sender or not sender.prefix or sender.prefix == "" then
        return false, "Sender prefix is required."
    end

    payload = ExpandSenderTemplate(sender.template, imageText)
    if not C_ChatInfo or type(C_ChatInfo.SendAddonMessage) ~= "function" then
        return false, "C_ChatInfo.SendAddonMessage unavailable"
    end

    pcall(C_ChatInfo.RegisterAddonMessagePrefix, sender.prefix)
    channel = ImgSenderDB.channel or DEFAULTS.channel
    if channel == "WHISPER" then
        if not target or target == "" then
            return false, "Target required for " .. tostring(sender.label) .. "."
        end
        result = C_ChatInfo.SendAddonMessage(sender.prefix, payload, channel, target)
    elseif channel == "CHANNEL" then
        if not target or target == "" then
            return false, "Channel number required for CHANNEL."
        end
        result = C_ChatInfo.SendAddonMessage(sender.prefix, payload, channel, tonumber(target) or target)
    else
        result = C_ChatInfo.SendAddonMessage(sender.prefix, payload, channel)
    end

    successValue = Enum and Enum.SendAddonMessageResult and Enum.SendAddonMessageResult.Success
    if result == true or result == 0 or (successValue ~= nil and result == successValue) then
        return true, result
    end
    return false, tostring(RESULT_NAMES[result] or result)
end

function SendGargulImage(target, imageText)
    if not target or target == "" then
        return false, "Target required for Gargul."
    end
    aceComm, err, deflate, serializer = GetCommCodecLibs("Gargul")
    if not aceComm then
        return false, err
    end
    content = {
        checksum = "ImgSender-" .. tostring(time and time() or 0),
        itemLink = imageText,
        itemID = 19019,
        awardedTo = target,
        timestamp = time and time() or 0,
    }
    payload = {
        a = 1,
        b = content,
        c = GetFullPlayerName(),
        d = "ImgSender." .. tostring(time and time() or 0),
        m = "7.7.19",
        v = "999.0.0",
        r = target,
    }
    raw = serializer:Serialize(payload)
    compressed = deflate:CompressDeflate(raw, { level = 5 })
    if not compressed then
        return false, "LibDeflate CompressDeflate failed"
    end
    encoded = deflate:EncodeForWoWAddonChannel(compressed)
    if not encoded then
        return false, "LibDeflate EncodeForWoWAddonChannel failed"
    end
    ok, result = pcall(aceComm.SendCommMessage, aceComm, "GargulComm2", encoded, "WHISPER", target, "BULK")
    if not ok then
        return false, result
    end
    return true, result
end

function SendPocMessage(pocType, imageText, target)
    pocType = IsValidPocType(pocType) and pocType or DEFAULTS.pocType
    sender = GetSenderDefinition(pocType)

    if sender and (sender.transport == "template" or sender.transport == "listener") then
        return SendTemplateAddonMessage(sender, imageText, target)
    end

    if pocType == "rclc" then
        return SendRCLCImage(target, imageText)
    end
    if pocType == "gargul" then
        return SendGargulImage(target, imageText)
    end
    if pocType == "healbot" then
        encoded, err = EncodeHealBotShareText(imageText)
        if not encoded then
            return false, err
        end
        return SendRawAddonWhisper("HealBot", "L:L~" .. encoded, target)
    end
    if pocType == "tmw" then
        return SendAceCommWhisper(sender.prefix, ExpandSenderTemplate(sender.template, imageText), "TellMeWhen", target, "NORMAL")
    end

    return nil, nil
end

function SendMessage()
    if RejectInvalidImageFields() then
        return
    end

    ImgSenderDB.channel = ImgSenderDB.channel or DEFAULTS.channel
    ImgSenderDB.pocType = IsValidPocType(ImgSenderDB.pocType) and ImgSenderDB.pocType or DEFAULTS.pocType
    ImgSenderDB.target = R.targetBox and R.targetBox:GetText() or ImgSenderDB.target or ""
    draftAsset = SaveDraftAsset(GetAssetFromBoxes())
    if selectedAssetIndex and ImgSenderDB.assets and ImgSenderDB.assets[selectedAssetIndex] then
        if ImgSenderDB.assets[selectedAssetIndex].locked == true then
            draftAsset = SaveDraftAsset(ImgSenderDB.assets[selectedAssetIndex])
        else
            ImgSenderDB.assets[selectedAssetIndex] = draftAsset
        end
    end

    if not IsValidChannel(ImgSenderDB.channel) then
        SetStatus("Invalid channel.", 1, 0.2, 0.2)
        return
    end

    target = strtrim(ImgSenderDB.target or "")
    result = nil
    imageText = GetImageText()
    assetCount = GetVisibleMessageAssetCount()

    if assetCount == 0 or imageText == "" then
        SetStatus("No visible images to send.", 1, 0.75, 0.2)
        RefreshPreview()
        UpdateAssetButtons()
        return
    end

    payload = GetPayload()

    ok, pocResult = SendPocMessage(ImgSenderDB.pocType, imageText, target)
    if ok then
        SetStatus("Sent " .. assetCount .. " image(s) via " .. GetPocTypeLabel(ImgSenderDB.pocType) .. ".", 0.35, 1, 0.35)
    else
        SetStatus("Send failed: " .. tostring(pocResult), 1, 0.75, 0.2)
    end
end

function RefreshAssetPropertiesFromBoxes()
    if RejectLockedLayerEdit("edit") then
        return
    end

    PushEditorHistory("Fields")
    SaveDraftAsset(GetAssetFromBoxes())
    RefreshPreview()
end

function RefreshSizeFromBox(source)
    RefreshAssetPropertiesFromBoxes()
end

function CommitEditorAsset(asset, historyLabel)
    if RejectLockedLayerEdit("edit") then
        return GetAssetFromBoxes()
    end

    PushEditorHistory(historyLabel or "Edit")
    asset = SaveDraftAsset(asset or GetAssetFromBoxes())
    if selectedAssetIndex and ImgSenderDB.assets and ImgSenderDB.assets[selectedAssetIndex] then
        ImgSenderDB.assets[selectedAssetIndex] = asset
    end
    RefreshPreview()
    UpdateAssetButtons()
    return asset
end

function CopyAssetStyle()
    asset = GetAssetFromBoxes()
    styleClipboard = {
        width = asset.width,
        height = asset.height,
        offsetX = asset.offsetX,
        offsetY = asset.offsetY,
        zoom = asset.zoom,
        transform = asset.transform,
        red = asset.red,
        green = asset.green,
        blue = asset.blue,
    }
    UpdateAssetButtons()
    SetStatus("Style copied.", 0.35, 1, 0.35)
end

function PasteAssetStyle()
    if not styleClipboard then
        SetStatus("No copied style.", 1, 0.75, 0.2)
        return
    end

    current = GetAssetFromBoxes()
    CommitEditorAsset({
        icon = current.icon,
        width = styleClipboard.width,
        height = styleClipboard.height,
        offsetX = styleClipboard.offsetX,
        offsetY = styleClipboard.offsetY,
        zoom = styleClipboard.zoom,
        transform = styleClipboard.transform,
        red = styleClipboard.red,
        green = styleClipboard.green,
        blue = styleClipboard.blue,
        visible = current.visible,
    }, "Style")
    SetStatus("Style pasted.", 0.35, 1, 0.35)
end

function SetSizePreset(width, height)
    width = ClampIconSize(width)
    height = ClampIconSize(height or width)
    if R.widthBox then
        R.widthBox:SetText(tostring(width))
    end
    if R.heightBox then
        R.heightBox:SetText(tostring(height))
    end
    CommitEditorAsset(GetAssetFromBoxes(), "Size")
    SetStatus("Size set to " .. width .. "x" .. height .. ".", 0.35, 1, 0.35)
end

function ToggleSizeLock()
    ImgSenderDB.sizeLocked = false
end

function SetZoomPreset(zoom)
    zoom = ClampZoom(zoom)
    if R.zoomBox then
        R.zoomBox:SetText(tostring(zoom))
    end
    CommitEditorAsset(GetAssetFromBoxes(), "Zoom")
    SetStatus("Zoom set to " .. zoom .. "%.", 0.35, 1, 0.35)
end

function AdjustZoom(delta)
    zoom = ClampZoom((tonumber(R.zoomBox and R.zoomBox:GetText()) or ImgSenderDB.iconZoom or DEFAULTS.iconZoom) + delta)
    SetZoomPreset(zoom)
end

function SetOffsetValues(offsetX, offsetY)
    offsetX = ClampOffset(offsetX)
    offsetY = ClampOffset(offsetY)
    if R.offsetXBox then
        R.offsetXBox:SetText(tostring(offsetX))
    end
    if R.offsetYBox then
        R.offsetYBox:SetText(tostring(offsetY))
    end
    CommitEditorAsset(GetAssetFromBoxes(), "Offset")
    SetStatus("Offset set to " .. offsetX .. ", " .. offsetY .. ".", 0.35, 1, 0.35)
end

function NudgeOffset(deltaX, deltaY)
    offsetX = tonumber(R.offsetXBox and R.offsetXBox:GetText()) or ImgSenderDB.iconOffsetX or DEFAULTS.iconOffsetX
    offsetY = tonumber(R.offsetYBox and R.offsetYBox:GetText()) or ImgSenderDB.iconOffsetY or DEFAULTS.iconOffsetY
    SetOffsetValues(offsetX + deltaX, offsetY + deltaY)
end

function ResetOffset()
    SetOffsetValues(DEFAULTS.iconOffsetX, DEFAULTS.iconOffsetY)
end

function ApplyCanvasDragOffset(offsetX, offsetY)
    offsetX = ClampOffset(offsetX)
    offsetY = ClampOffset(offsetY)

    if R.offsetXBox then
        R.offsetXBox:SetText(tostring(offsetX))
    end
    if R.offsetYBox then
        R.offsetYBox:SetText(tostring(offsetY))
    end

    asset = SaveDraftAsset(GetAssetFromBoxes())
    if selectedAssetIndex and ImgSenderDB.assets and ImgSenderDB.assets[selectedAssetIndex] then
        ImgSenderDB.assets[selectedAssetIndex] = asset
    end

    if R.previewText then
        R.previewText:SetText(GetChatPreviewText())
    end
    if R.previewRawText then
        R.previewRawText:SetText("")
    end
    RefreshCanvasPreview()
    UpdateInspectorChips()
    UpdateStudioHud()
end

function ApplyCanvasDragSize(width, height)
    width = ClampIconSize(width)
    height = ClampIconSize(height)

    if R.widthBox then
        R.widthBox:SetText(tostring(width))
    end
    if R.heightBox then
        R.heightBox:SetText(tostring(height))
    end

    asset = SaveDraftAsset(GetAssetFromBoxes())
    if selectedAssetIndex and ImgSenderDB.assets and ImgSenderDB.assets[selectedAssetIndex] then
        ImgSenderDB.assets[selectedAssetIndex] = asset
    end

    if R.previewText then
        R.previewText:SetText(GetChatPreviewText())
    end
    if R.previewRawText then
        R.previewRawText:SetText("")
    end
    RefreshCanvasPreview()
    UpdateInspectorChips()
    UpdateStudioHud()
end

function SnapOffset(value, step)
    step = step or 8
    value = tonumber(value) or 0
    return math.floor((value / step) + 0.5) * step
end

function UpdateCanvasDrag()
    if not R.canvasDragging then
        return
    end
    if IsMouseButtonDown and not IsMouseButtonDown("LeftButton") then
        EndCanvasDrag()
        return
    end

    cursorX, cursorY = GetCursorPosition()
    uiScale = UIParent and UIParent.GetEffectiveScale and UIParent:GetEffectiveScale() or 1
    dragScale = R.canvasActiveDragScale or R.canvasDragScale or 1
    if dragScale <= 0 then
        dragScale = 1
    end

    deltaX = (cursorX - R.canvasDragStartX) / uiScale / dragScale
    deltaY = (cursorY - R.canvasDragStartY) / uiScale / dragScale
    resizeModifierActive = (IsControlKeyDown and IsControlKeyDown()) or (IsShiftKeyDown and IsShiftKeyDown())
    if (R.canvasResizeOverlayActive == true) ~= (resizeModifierActive == true) then
        R.canvasResizeOverlayActive = resizeModifierActive == true
        RefreshCanvasPreview()
    end

    if IsControlKeyDown and IsControlKeyDown() then
        R.canvasResizeOverlayActive = true
        sizeDelta = math.abs(deltaX) >= math.abs(deltaY) and deltaX or deltaY
        width = ClampIconSize(R.canvasDragStartWidth + sizeDelta)
        height = ClampIconSize(R.canvasDragStartHeight + sizeDelta)
        R.canvasDragMode = "Scale"

        if width == R.canvasLastWidth and height == R.canvasLastHeight then
            return
        end

        R.canvasLastWidth = width
        R.canvasLastHeight = height
        ApplyCanvasDragSize(width, height)
        if R.canvasOffsetText then
            R.canvasOffsetText:SetText("Scale " .. width .. "x" .. height)
            R.canvasOffsetText:SetTextColor(UI.accent.r, UI.accent.g, UI.accent.b, 0.95)
        end
        return
    elseif IsShiftKeyDown and IsShiftKeyDown() then
        R.canvasResizeOverlayActive = true
        if math.abs(deltaX) >= math.abs(deltaY) then
            width = ClampIconSize(R.canvasDragStartWidth + deltaX)
            height = R.canvasDragStartHeight
            R.canvasDragMode = "Width"
        else
            width = R.canvasDragStartWidth
            height = ClampIconSize(R.canvasDragStartHeight + deltaY)
            R.canvasDragMode = "Height"
        end

        if width == R.canvasLastWidth and height == R.canvasLastHeight then
            return
        end

        R.canvasLastWidth = width
        R.canvasLastHeight = height
        ApplyCanvasDragSize(width, height)
        if R.canvasOffsetText then
            R.canvasOffsetText:SetText((R.canvasDragMode or "Size") .. " " .. width .. "x" .. height)
            R.canvasOffsetText:SetTextColor(UI.accent.r, UI.accent.g, UI.accent.b, 0.95)
        end
        return
    else
        if R.canvasResizeOverlayActive then
            R.canvasResizeOverlayActive = false
            RefreshCanvasPreview()
        end
        R.canvasDragMode = "Free"
    end

    offsetX = R.canvasDragStartOffsetX + deltaX
    offsetY = R.canvasDragStartOffsetY + deltaY
    offsetX = ClampOffset(offsetX)
    offsetY = ClampOffset(offsetY)

    if offsetX == R.canvasLastOffsetX and offsetY == R.canvasLastOffsetY then
        return
    end

    R.canvasLastOffsetX = offsetX
    R.canvasLastOffsetY = offsetY
    ApplyCanvasDragOffset(offsetX, offsetY)
    if R.canvasOffsetText then
        R.canvasOffsetText:SetText((R.canvasDragMode or "Drag") .. " " .. offsetX .. "," .. offsetY)
        R.canvasOffsetText:SetTextColor(UI.accent.r, UI.accent.g, UI.accent.b, 0.95)
    end
end

function EndCanvasDrag()
    if not R.canvasDragging then
        return
    end

    dragSource = R.canvasDragSource
    dragLabel = R.canvasDragSourceLabel or "Offset"
    R.canvasDragging = false
    R.canvasDragSource = nil
    R.canvasDragSourceLabel = nil
    R.canvasActiveDragScale = nil
    R.canvasResizeOverlayActive = false
    dragMode = R.canvasDragMode
    if dragSource then
        dragSource:SetScript("OnUpdate", nil)
        if dragSource ~= R.canvasFrame and dragSource.SetBackdropBorderColor then
            dragSource:SetBackdropBorderColor(UI.borderSoft.r, UI.borderSoft.g, UI.borderSoft.b, UI.borderSoft.a)
        end
    end
    if R.canvasFrame then
        R.canvasFrame:SetScript("OnUpdate", nil)
        R.canvasFrame:SetBackdropBorderColor(UI.borderSoft.r, UI.borderSoft.g, UI.borderSoft.b, UI.borderSoft.a)
    end
    RefreshPreview()
    UpdateAssetButtons()
    if dragMode == "Scale" or dragMode == "Width" or dragMode == "Height" then
        SetStatus("Size set to " .. tostring(R.canvasLastWidth or ImgSenderDB.iconWidth) .. "x" .. tostring(R.canvasLastHeight or ImgSenderDB.iconHeight) .. " (" .. dragMode .. ").", 0.35, 1, 0.35)
    else
        SetStatus(dragLabel .. " set to " .. tostring(R.canvasLastOffsetX or ImgSenderDB.iconOffsetX) .. ", " .. tostring(R.canvasLastOffsetY or ImgSenderDB.iconOffsetY) .. ".", 0.35, 1, 0.35)
    end
    R.canvasDragMode = nil
end

function StartCanvasDrag(sourceFrame, sourceLabel, sourceScale)
    if RejectLockedLayerEdit("drag") then
        return
    end
    if RejectInvalidImageFields() then
        return
    end
    if not GetCursorPosition then
        return
    end

    cursorX, cursorY = GetCursorPosition()
    R.canvasDragging = true
    R.canvasDragSource = sourceFrame or R.canvasFrame
    R.canvasDragSourceLabel = sourceLabel or "Offset"
    R.canvasActiveDragScale = sourceScale or R.canvasDragScale or 1
    R.canvasDragStartX = cursorX
    R.canvasDragStartY = cursorY
    R.canvasDragStartOffsetX = tonumber(R.offsetXBox and R.offsetXBox:GetText()) or ImgSenderDB.iconOffsetX or DEFAULTS.iconOffsetX
    R.canvasDragStartOffsetY = tonumber(R.offsetYBox and R.offsetYBox:GetText()) or ImgSenderDB.iconOffsetY or DEFAULTS.iconOffsetY
    R.canvasDragStartWidth = tonumber(R.widthBox and R.widthBox:GetText()) or ImgSenderDB.iconWidth or DEFAULTS.iconWidth
    R.canvasDragStartHeight = tonumber(R.heightBox and R.heightBox:GetText()) or ImgSenderDB.iconHeight or DEFAULTS.iconHeight
    R.canvasLastOffsetX = R.canvasDragStartOffsetX
    R.canvasLastOffsetY = R.canvasDragStartOffsetY
    R.canvasLastWidth = R.canvasDragStartWidth
    R.canvasLastHeight = R.canvasDragStartHeight
    PushEditorHistory(sourceLabel or "Drag")

    if R.canvasDragSource then
        if R.canvasDragSource.SetBackdropBorderColor then
            R.canvasDragSource:SetBackdropBorderColor(UI.accent.r, UI.accent.g, UI.accent.b, 1)
        end
        R.canvasDragSource:SetScript("OnUpdate", UpdateCanvasDrag)
    end
end

function FitAssetToChat()
    asset = GetAssetFromBoxes()
    asset.width = DEFAULTS.iconWidth
    asset.height = DEFAULTS.iconHeight
    asset.offsetX = DEFAULTS.iconOffsetX
    asset.offsetY = DEFAULTS.iconOffsetY
    asset.zoom = DEFAULTS.iconZoom

    if R.widthBox then
        R.widthBox:SetText(tostring(asset.width))
    end
    if R.heightBox then
        R.heightBox:SetText(tostring(asset.height))
    end
    if R.offsetXBox then
        R.offsetXBox:SetText(tostring(asset.offsetX))
    end
    if R.offsetYBox then
        R.offsetYBox:SetText(tostring(asset.offsetY))
    end
    if R.zoomBox then
        R.zoomBox:SetText(tostring(asset.zoom))
    end

    CommitEditorAsset(asset, "Fit")
    SetStatus("Fit to 64x64 centered.", 0.35, 1, 0.35)
end

function SetTargetToCurrentTarget()
    if not UnitExists or not UnitExists("target") then
        SetStatus("No current target.", 1, 0.75, 0.2)
        return
    end

    name, realm = UnitName("target")
    if not name or name == "" then
        SetStatus("No current target.", 1, 0.75, 0.2)
        return
    end

    if realm and realm ~= "" then
        name = name .. "-" .. realm
    end

    ImgSenderDB.target = name
    if R.targetBox then
        R.targetBox:SetText(name)
    end
    UpdateDeliverySummary()
    RefreshPreview()
    SetStatus("Target set to " .. name .. ".", 0.35, 1, 0.35)
end

function MakeLabel(parent, text, x, y)
    label = parent:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    label:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)
    label:SetText(text)
    label:SetTextColor(UI.muted.r, UI.muted.g, UI.muted.b, UI.muted.a)
    return label
end

function AddSoftShadow(target, offset, alpha)
    if not target then
        return nil
    end

    offset = offset or 4
    shadow = target:CreateTexture(nil, "BACKGROUND", nil, -8)
    shadow:SetPoint("TOPLEFT", target, "TOPLEFT", offset, -offset)
    shadow:SetPoint("BOTTOMRIGHT", target, "BOTTOMRIGHT", offset, -offset)
    shadow:SetColorTexture(UI.shadow.r, UI.shadow.g, UI.shadow.b, alpha or UI.shadow.a)
    target.softShadow = shadow
    target.softShadowAlpha = alpha or UI.shadow.a
    return shadow
end

function RaiseFrameAboveChrome(frame, parent, lift)
    if frame and frame.SetFrameLevel and parent and parent.GetFrameLevel then
        frame:SetFrameLevel(parent:GetFrameLevel() + (lift or 20))
    end
end

function SetTileRestState(tile, bg, border)
    if not tile then
        return
    end

    tile.restBg = bg
    tile.restBorder = border
    if tile.transparentSlot then
        tile:SetBackdropColor(0, 0, 0, 0)
        tile:SetBackdropBorderColor(0, 0, 0, 0)
        if tile.softShadow then
            tile.softShadow:SetColorTexture(UI.shadow.r, UI.shadow.g, UI.shadow.b, 0)
        end
        return
    end
    if bg then
        tile:SetBackdropColor(bg.r, bg.g, bg.b, bg.a)
    end
    if border then
        tile:SetBackdropBorderColor(border.r, border.g, border.b, border.a)
    end
end

function SetTileHoverState(tile)
    if not tile then
        return
    end

    if tile.transparentSlot then
        tile:SetBackdropColor(0, 0, 0, 0)
        tile:SetBackdropBorderColor(0, 0, 0, 0)
        return
    end
    tile:SetBackdropColor(UI.panelRaised.r, UI.panelRaised.g, UI.panelRaised.b, 0.98)
    tile:SetBackdropBorderColor(UI.accent.r, UI.accent.g, UI.accent.b, 1)
    if tile.softShadow then
        tile.softShadow:SetColorTexture(UI.shadow.r, UI.shadow.g, UI.shadow.b, math.min(0.42, (tile.softShadowAlpha or UI.shadow.a) + 0.16))
    end
end

function RestoreTileRestState(tile)
    if not tile then
        return
    end

    if tile.transparentSlot then
        tile:SetBackdropColor(0, 0, 0, 0)
        tile:SetBackdropBorderColor(0, 0, 0, 0)
        if tile.softShadow then
            tile.softShadow:SetColorTexture(UI.shadow.r, UI.shadow.g, UI.shadow.b, 0)
        end
        return
    end
    bg = tile.restBg or { r = 0.025, g = 0.027, b = 0.035, a = 0.88 }
    border = tile.restBorder or UI.borderSoft
    tile:SetBackdropColor(bg.r, bg.g, bg.b, bg.a)
    tile:SetBackdropBorderColor(border.r, border.g, border.b, border.a)
    if tile.softShadow then
        tile.softShadow:SetColorTexture(UI.shadow.r, UI.shadow.g, UI.shadow.b, tile.softShadowAlpha or UI.shadow.a)
    end
end

function HideAssetSlotChrome(button)
    if not button or not button.transparentSlot then
        return
    end

    button:SetBackdropColor(0, 0, 0, 0)
    button:SetBackdropBorderColor(0, 0, 0, 0)
    if button.softShadow then
        button.softShadow:SetColorTexture(UI.shadow.r, UI.shadow.g, UI.shadow.b, 0)
    end

    for _, texture in ipairs({
        button.layerGlow,
        button.layerInnerFrame,
        button.layerSheen,
        button.layerDepth,
        button.stackRail,
        button.stateBar,
        button.layerMeter,
        button.cornerTL,
        button.cornerTR,
        button.cornerBL,
    }) do
        if texture then
            texture:SetColorTexture(0, 0, 0, 0)
            if texture.Hide then
                texture:Hide()
            end
        end
    end

    for _, fontString in ipairs({
        button.emptyLabel,
        button.metaLabel,
        button.transformLabel,
        button.stateBadge,
    }) do
        if fontString then
            fontString:Hide()
        end
    end
    if button.stateBadgeBg then
        button.stateBadgeBg:Hide()
    end
end

function ShowAssetSlotSelection(button, accent)
    if not button then
        return
    end

    accent = accent or UI.accent
    for _, texture in ipairs({
        button.selectionTop,
        button.selectionBottom,
        button.selectionLeft,
        button.selectionRight,
    }) do
        if texture then
            texture:SetColorTexture(accent.r, accent.g, accent.b, 0.98)
            texture:Show()
        end
    end
end

function HideAssetSlotSelection(button)
    if not button then
        return
    end

    for _, texture in ipairs({
        button.selectionTop,
        button.selectionBottom,
        button.selectionLeft,
        button.selectionRight,
    }) do
        if texture then
            texture:Hide()
        end
    end
end

function MakeSection(parent, name, x, y, width, height)
    section = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    RaiseFrameAboveChrome(section, parent, 1)
    section:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)
    section:SetSize(width, height)
    section:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Buttons\\WHITE8X8",
        edgeSize = 1,
        insets = { left = 1, right = 1, top = 1, bottom = 1 },
    })
    section:SetBackdropColor(UI.panelGlass.r, UI.panelGlass.g, UI.panelGlass.b, UI.panelGlass.a)
    section:SetBackdropBorderColor(UI.borderSoft.r, UI.borderSoft.g, UI.borderSoft.b, UI.borderSoft.a)

    section.tooltipTitle = name or ""
    section.tooltipBody = ""
    section:EnableMouse(false)
    section:SetScript("OnEnter", function(self)
        if self.tooltipTitle and self.tooltipTitle ~= "" then
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText(self.tooltipTitle)
            if self.tooltipBody and self.tooltipBody ~= "" then
                GameTooltip:AddLine(self.tooltipBody, 0.8, 0.8, 0.8, true)
            end
            GameTooltip:Show()
        end
    end)
    section:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)

    if name and name ~= "" then
        section.title = section:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
        section.title:SetPoint("TOPLEFT", section, "TOPLEFT", 16, -11)
        section.title:SetText(string.upper(name))
        section.title:SetTextColor(UI.text.r, UI.text.g, UI.text.b, UI.text.a)

        section.badge = section:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
        section.badge:SetPoint("TOPRIGHT", section, "TOPRIGHT", -16, -11)
        section.badge:SetWidth(220)
        section.badge:SetJustifyH("RIGHT")
        section.badge:SetTextColor(UI.muted.r, UI.muted.g, UI.muted.b, UI.muted.a)

        -- A single hairline separates the section header from its controls.
        section.headerRule = section:CreateTexture(nil, "ARTWORK")
        section.headerRule:SetPoint("TOPLEFT", section, "TOPLEFT", 16, -29)
        section.headerRule:SetPoint("TOPRIGHT", section, "TOPRIGHT", -16, -29)
        section.headerRule:SetHeight(1)
        section.headerRule:SetColorTexture(UI.divider.r, UI.divider.g, UI.divider.b, UI.divider.a)
    end

    return section
end

function MakeEditBox(parent, width, height, placeholder)
    editBox = CreateFrame("EditBox", nil, parent, "BackdropTemplate")
    RaiseFrameAboveChrome(editBox, parent, 35)
    editBox:SetSize(width, height)
    editBox:SetAutoFocus(false)
    editBox:SetFontObject(ChatFontNormal)
    inset = width < 50 and 5 or 9
    editBox:SetTextInsets(inset, inset, 0, 0)
    editBox:SetTextColor(UI.text.r, UI.text.g, UI.text.b, UI.text.a)
    editBox:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Buttons\\WHITE8X8",
        edgeSize = 1,
        insets = { left = 1, right = 1, top = 1, bottom = 1 },
    })
    editBox:SetBackdropColor(UI.field.r, UI.field.g, UI.field.b, UI.field.a)
    editBox:SetBackdropBorderColor(UI.borderSoft.r, UI.borderSoft.g, UI.borderSoft.b, UI.borderSoft.a)

    if placeholder and placeholder ~= "" then
        editBox.placeholder = editBox:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
        editBox.placeholder:SetPoint("LEFT", editBox, "LEFT", inset, 0)
        editBox.placeholder:SetPoint("RIGHT", editBox, "RIGHT", -inset, 0)
        editBox.placeholder:SetJustifyH("LEFT")
        editBox.placeholder:SetText(placeholder)
        editBox.placeholder:SetTextColor(UI.muted.r, UI.muted.g, UI.muted.b, 0.58)
        editBox.placeholder:Show()
    end

    editBox:HookScript("OnEditFocusGained", function(self)
        if self.enabledState == false then
            return
        end
        ApplyEditBoxVisualState(self, self.validationValid == false and "invalid" or "focus")
        SetFocusedSection(self.ownerSection, true)
        if self.placeholder then
            self.placeholder:Hide()
        end
    end)
    editBox:HookScript("OnEditFocusLost", function(self)
        if self.enabledState == false then
            return
        end
        ApplyEditBoxVisualState(self, self.validationValid == false and "invalid" or "rest")
        SetFocusedSection(self.ownerSection, false)
        if self.placeholder then
            if strtrim(self:GetText() or "") == "" then
                self.placeholder:Show()
            else
                self.placeholder:Hide()
            end
        end
    end)
    editBox:HookScript("OnTextChanged", function(self)
        if self.placeholder then
            if strtrim(self:GetText() or "") == "" and not self:HasFocus() then
                self.placeholder:Show()
            else
                self.placeholder:Hide()
            end
        end
        if self.validationKind and UpdateImageFieldValidation then
            UpdateImageFieldValidation()
            if UpdateAssetButtons then
                UpdateAssetButtons()
            end
        end
    end)
    return editBox
end

function ApplyEditBoxVisualState(editBox, state)
    if not editBox then
        return
    end

    if editBox.enabledState == false then
        state = "disabled"
    end

    if state == "invalid" then
        editBox:SetBackdropColor(0.145, 0.078, 0.086, 0.98)
        editBox:SetBackdropBorderColor(UI.danger.r, UI.danger.g, UI.danger.b, 0.9)
    elseif state == "focus" then
        editBox:SetBackdropColor(UI.panelRaised.r, UI.panelRaised.g, UI.panelRaised.b, 0.98)
        editBox:SetBackdropBorderColor(UI.accent.r, UI.accent.g, UI.accent.b, 0.95)
    elseif state == "disabled" then
        editBox:SetBackdropColor(UI.field.r, UI.field.g, UI.field.b, 0.6)
        editBox:SetBackdropBorderColor(UI.borderSoft.r, UI.borderSoft.g, UI.borderSoft.b, 0.4)
    else
        editBox:SetBackdropColor(UI.field.r, UI.field.g, UI.field.b, UI.field.a)
        editBox:SetBackdropBorderColor(UI.borderSoft.r, UI.borderSoft.g, UI.borderSoft.b, UI.borderSoft.a)
    end
end

function MakeButton(parent, text, width, height)
    button = CreateFrame("Button", nil, parent, "BackdropTemplate")
    RaiseFrameAboveChrome(button, parent, 40)
    button:SetSize(width, height)
    button:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Buttons\\WHITE8X8",
        edgeSize = 1,
        insets = { left = 1, right = 1, top = 1, bottom = 1 },
    })
    button.normalBg = UI.panelRaised
    button.normalBorder = UI.border
    button.hoverBg = { r = 0.176, g = 0.196, b = 0.235, a = 0.98 }
    button.hoverBorder = UI.accent
    button:SetBackdropColor(button.normalBg.r, button.normalBg.g, button.normalBg.b, button.normalBg.a)
    button:SetBackdropBorderColor(button.normalBorder.r, button.normalBorder.g, button.normalBorder.b, button.normalBorder.a)

    button.label = button:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    button.label:SetPoint("CENTER")
    button.label:SetTextColor(UI.text.r, UI.text.g, UI.text.b, UI.text.a)

    button.SetText = function(self, value)
        self.label:SetText(value or "")
    end
    button.GetText = function(self)
        return self.label:GetText()
    end
    button:SetText(text)

    button:SetScript("OnEnter", function(self)
        ApplyButtonVisualState(self, "hover")
    end)
    button:SetScript("OnLeave", function(self)
        ApplyButtonVisualState(self, "rest")
    end)
    button:SetScript("OnMouseDown", function(self)
        if self.enabledState == false then
            return
        end
        ApplyButtonVisualState(self, "pressed")
        LayoutButtonLabel(self, true)
    end)
    button:SetScript("OnMouseUp", function(self)
        if self.enabledState == false then
            return
        end
        ApplyButtonVisualState(self, "hover")
        LayoutButtonLabel(self, false)
    end)
    return button
end

function LayoutButtonLabel(button, pressed)
    if not button or not button.label then
        return
    end

    button.label:ClearAllPoints()
    button.label:SetPoint("CENTER", 0, pressed and -1 or 0)
end

function ApplyButtonVisualState(button, state)
    if not button then
        return
    end

    button.normalBg = button.normalBg or UI.panelRaised
    button.normalBorder = button.normalBorder or UI.borderSoft
    button.hoverBg = button.hoverBg or { r = 0.176, g = 0.196, b = 0.235, a = 0.98 }
    button.hoverBorder = button.hoverBorder or UI.accent

    if button.enabledState == false then
        state = "disabled"
    end

    if state == "hover" then
        button:SetBackdropColor(button.hoverBg.r, button.hoverBg.g, button.hoverBg.b, button.hoverBg.a)
        button:SetBackdropBorderColor(button.hoverBorder.r, button.hoverBorder.g, button.hoverBorder.b, button.hoverBorder.a)
    elseif state == "pressed" then
        button:SetBackdropColor(
            math.max(0, button.hoverBg.r * 0.82),
            math.max(0, button.hoverBg.g * 0.82),
            math.max(0, button.hoverBg.b * 0.82),
            button.hoverBg.a
        )
        button:SetBackdropBorderColor(button.hoverBorder.r, button.hoverBorder.g, button.hoverBorder.b, 1)
    elseif state == "disabled" then
        button:SetBackdropColor(UI.panelRaised.r, UI.panelRaised.g, UI.panelRaised.b, 0.5)
        button:SetBackdropBorderColor(UI.borderSoft.r, UI.borderSoft.g, UI.borderSoft.b, 0.35)
    else
        button:SetBackdropColor(button.normalBg.r, button.normalBg.g, button.normalBg.b, button.normalBg.a)
        button:SetBackdropBorderColor(button.normalBorder.r, button.normalBorder.g, button.normalBorder.b, button.normalBorder.a)
    end
end

-- Three button weights: "primary" for the one action a screen is about,
-- "quiet" for everything else, and the default for neutral controls.
function StyleButton(button, variant)
    if not button then
        return
    end

    if variant == "primary" then
        button.normalBg = { r = UI.accent.r * 0.82, g = UI.accent.g * 0.82, b = UI.accent.b * 0.82, a = 1 }
        button.normalBorder = { r = UI.accent.r, g = UI.accent.g, b = UI.accent.b, a = 1 }
        button.hoverBg = { r = UI.accent.r, g = UI.accent.g, b = UI.accent.b, a = 1 }
        button.hoverBorder = { r = 0.62, g = 0.76, b = 1, a = 1 }
    elseif variant == "danger" then
        button.normalBg = { r = UI.panelRaised.r, g = UI.panelRaised.g, b = UI.panelRaised.b, a = 0.9 }
        button.normalBorder = { r = UI.danger.r, g = UI.danger.g, b = UI.danger.b, a = 0.75 }
        button.hoverBg = { r = UI.danger.r * 0.4, g = UI.danger.g * 0.25, b = UI.danger.b * 0.25, a = 1 }
        button.hoverBorder = UI.danger
    elseif variant == "success" then
        button.normalBg = { r = UI.panelRaised.r, g = UI.panelRaised.g, b = UI.panelRaised.b, a = 0.9 }
        button.normalBorder = { r = UI.success.r, g = UI.success.g, b = UI.success.b, a = 0.75 }
        button.hoverBg = { r = UI.success.r * 0.28, g = UI.success.g * 0.4, b = UI.success.b * 0.3, a = 1 }
        button.hoverBorder = UI.success
    elseif variant == "quiet" then
        button.normalBg = { r = UI.panelRaised.r, g = UI.panelRaised.g, b = UI.panelRaised.b, a = 0.85 }
        button.normalBorder = UI.borderSoft
        button.hoverBg = { r = 0.176, g = 0.196, b = 0.235, a = 0.98 }
        button.hoverBorder = UI.accent
    else
        button.normalBg = UI.panelRaised
        button.normalBorder = UI.border
        button.hoverBg = { r = 0.176, g = 0.196, b = 0.235, a = 0.98 }
        button.hoverBorder = UI.accent
    end

    ApplyButtonVisualState(button, "rest")
end

-- A quiet inset that groups one row of controls inside a section.
function MakeToolbarCapsule(parent, x, y, width, height)
    capsule = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    capsule:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)
    capsule:SetSize(width, height)
    capsule:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Buttons\\WHITE8X8",
        edgeSize = 1,
        insets = { left = 1, right = 1, top = 1, bottom = 1 },
    })
    capsule:SetBackdropColor(UI.panelDeep.r, UI.panelDeep.g, UI.panelDeep.b, 0.55)
    capsule:SetBackdropBorderColor(UI.borderSoft.r, UI.borderSoft.g, UI.borderSoft.b, 0.32)
    return capsule
end

function StylePopoverPanel(panel, accent)
    if not panel then
        return
    end

    ApplyPopoverAccent(panel, accent)
end

function ApplyPopoverAccent(panel, accent)
    if not panel then
        return
    end

    accent = accent or UI.border
    panel:SetBackdropBorderColor(accent.r, accent.g, accent.b, 0.7)
end

function SetButtonEnabledState(button, enabled)
    if not button then
        return
    end

    enabled = enabled == true
    if button.SetEnabled then
        button:SetEnabled(enabled)
    elseif enabled and button.Enable then
        button:Enable()
    elseif not enabled and button.Disable then
        button:Disable()
    end
    button.enabledState = enabled
    ApplyButtonVisualState(button, enabled and "rest" or "disabled")
    button:SetAlpha(enabled and 1 or 0.74)
    if button.label then
        color = enabled and UI.text or UI.muted
        button.label:SetTextColor(color.r, color.g, color.b, enabled and color.a or 0.62)
    end
end

function SetLayerToggleButtonState(button, active, enabled, accent)
    if not button then
        return
    end

    accent = accent or UI.accent
    active = active == true
    enabled = enabled == true

    -- Selected toggles read as filled; the rest stay quiet.
    if active then
        button.normalBg = {
            r = math.min(1, accent.r * 0.3 + UI.panelRaised.r),
            g = math.min(1, accent.g * 0.3 + UI.panelRaised.g),
            b = math.min(1, accent.b * 0.3 + UI.panelRaised.b),
            a = 0.96,
        }
        button.normalBorder = accent
        button.hoverBg = {
            r = math.min(1, accent.r * 0.42 + UI.panelRaised.r),
            g = math.min(1, accent.g * 0.42 + UI.panelRaised.g),
            b = math.min(1, accent.b * 0.42 + UI.panelRaised.b),
            a = 1,
        }
        button.hoverBorder = accent
    else
        button.normalBg = { r = UI.panelRaised.r, g = UI.panelRaised.g, b = UI.panelRaised.b, a = 0.85 }
        button.normalBorder = UI.borderSoft
        button.hoverBg = { r = 0.176, g = 0.196, b = 0.235, a = 0.98 }
        button.hoverBorder = UI.accent
    end

    button:SetBackdropColor(button.normalBg.r, button.normalBg.g, button.normalBg.b, button.normalBg.a)
    button:SetBackdropBorderColor(button.normalBorder.r, button.normalBorder.g, button.normalBorder.b, active and 1 or (button.normalBorder.a or 0.78))

    SetButtonEnabledState(button, enabled)
    if active and enabled and button.label then
        button.label:SetTextColor(UI.text.r, UI.text.g, UI.text.b, UI.text.a)
    end
end

function SetEditBoxEnabledState(editBox, enabled)
    if not editBox then
        return
    end

    enabled = enabled == true
    editBox.enabledState = enabled
    if editBox.SetEnabled then
        editBox:SetEnabled(enabled)
    elseif enabled and editBox.Enable then
        editBox:Enable()
    elseif not enabled and editBox.Disable then
        editBox:Disable()
    end

    editBox:SetAlpha(enabled and 1 or 0.76)
    if enabled then
        editBox:SetTextColor(UI.text.r, UI.text.g, UI.text.b, UI.text.a)
        ApplyEditBoxVisualState(editBox, editBox.validationValid == false and "invalid" or "rest")
        if editBox.placeholder then
            editBox.placeholder:SetTextColor(UI.muted.r, UI.muted.g, UI.muted.b, 0.58)
            if strtrim(editBox:GetText() or "") == "" then
                editBox.placeholder:Show()
            else
                editBox.placeholder:Hide()
            end
        end
    else
        editBox:ClearFocus()
        editBox:SetTextColor(UI.muted.r, UI.muted.g, UI.muted.b, 0.82)
        ApplyEditBoxVisualState(editBox, "disabled")
        if editBox.placeholder then
            editBox.placeholder:SetTextColor(UI.muted.r, UI.muted.g, UI.muted.b, 0.34)
            editBox.placeholder:Hide()
        end
    end
end

function AddTooltip(owner, title, body)
    if not owner then
        return
    end

    owner:HookScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(self.tooltipTitle or title)
        if (self.tooltipBody or body) and (self.tooltipBody or body) ~= "" then
            GameTooltip:AddLine(self.tooltipBody or body, 0.8, 0.8, 0.8, true)
        end
        GameTooltip:Show()
    end)
    owner:HookScript("OnLeave", function()
        GameTooltip:Hide()
    end)
end

function GetWheelStep(normalStep, shiftedStep)
    if IsShiftKeyDown and IsShiftKeyDown() then
        return shiftedStep or normalStep
    end
    return normalStep
end

function AttachPropertyWheel(editBox, title, body, onWheel)
    if not editBox then
        return
    end

    if editBox.EnableMouseWheel then
        editBox:EnableMouseWheel(true)
    end
    editBox:HookScript("OnMouseWheel", function(_, delta)
        if not onWheel or delta == 0 then
            return
        end
        onWheel(delta > 0 and 1 or -1)
    end)
    AddTooltip(editBox, title, body)
end

function MakeInspectorChip(parent, width)
    chip = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    RaiseFrameAboveChrome(chip, parent, 25)
    chip:SetSize(width, 20)
    chip:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Buttons\\WHITE8X8",
        edgeSize = 1,
        insets = { left = 1, right = 1, top = 1, bottom = 1 },
    })
    chip:SetBackdropColor(UI.panelRaised.r, UI.panelRaised.g, UI.panelRaised.b, 0.82)
    chip:SetBackdropBorderColor(UI.borderSoft.r, UI.borderSoft.g, UI.borderSoft.b, UI.borderSoft.a)

    chip.label = chip:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    chip.label:SetPoint("CENTER")
    chip.label:SetWidth(width - 10)
    chip.label:SetJustifyH("CENTER")
    chip.label:SetTextColor(UI.text.r, UI.text.g, UI.text.b, UI.text.a)

    return chip
end

function MakeInfoChip(parent, width, height)
    chip = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    RaiseFrameAboveChrome(chip, parent, 25)
    chip:SetSize(width, height or 20)
    chip:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Buttons\\WHITE8X8",
        edgeSize = 1,
        insets = { left = 1, right = 1, top = 1, bottom = 1 },
    })
    chip:SetBackdropColor(UI.panelRaised.r, UI.panelRaised.g, UI.panelRaised.b, 0.72)
    chip:SetBackdropBorderColor(UI.borderSoft.r, UI.borderSoft.g, UI.borderSoft.b, 0.72)

    chip.text = chip:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    chip.text:SetPoint("LEFT", chip, "LEFT", 8, 0)
    chip.text:SetPoint("RIGHT", chip, "RIGHT", -8, 0)
    chip.text:SetJustifyH("CENTER")
    chip.text:SetTextColor(UI.muted.r, UI.muted.g, UI.muted.b, UI.muted.a)

    return chip
end

function SetInfoChip(chip, text, accent)
    if not chip then
        return
    end

    accent = accent or UI.muted
    chip.text:SetText(text or "")
    chip.text:SetTextColor(accent.r, accent.g, accent.b, 0.95)
    chip:SetBackdropBorderColor(accent.r, accent.g, accent.b, 0.45)
    chip:SetBackdropColor(UI.panelRaised.r, UI.panelRaised.g, UI.panelRaised.b, 0.72)
end

function IsAttentionAccent(accent)
    return accent == UI.danger or accent == UI.accent2
end

-- Sections stay visually neutral; the badge text carries state, and the border
-- only lights up when a section actually needs the player's attention.
function SetSectionState(section, badgeText, accent, active)
    if not section then
        return
    end

    accent = accent or UI.muted
    if IsAttentionAccent(accent) then
        section:SetBackdropBorderColor(accent.r, accent.g, accent.b, 0.7)
    else
        section:SetBackdropBorderColor(UI.borderSoft.r, UI.borderSoft.g, UI.borderSoft.b, UI.borderSoft.a)
    end
    if section.title then
        section.title:SetTextColor(UI.text.r, UI.text.g, UI.text.b, active and 1 or 0.7)
    end
    if section.badge then
        section.badge:SetText(badgeText or "")
        section.badge:SetTextColor(accent.r or UI.muted.r, accent.g or UI.muted.g, accent.b or UI.muted.b, active and 0.95 or 0.7)
    end
end

function SetFocusedSection(section, focused)
    if not section then
        return
    end

    if not focused and UpdateStudioHud then
        UpdateStudioHud()
    end
end

function ClipChipText(text, maxLength)
    text = tostring(text or "")
    if #text <= maxLength then
        return text
    end
    return string.sub(text, 1, math.max(1, maxLength - 3)) .. "..."
end

function SetInspectorChip(index, text, accent)
    chip = inspectorChips[index]
    if not chip then
        return
    end

    chip.label:SetText(text or "")
    accent = accent or UI.muted
    chip.label:SetTextColor(accent.r, accent.g, accent.b, 0.95)
    chip:SetBackdropBorderColor(accent.r, accent.g, accent.b, 0.45)
    chip:SetBackdropColor(UI.panelRaised.r, UI.panelRaised.g, UI.panelRaised.b, 0.82)
end

-- Keeps every "what is going on right now" readout in sync: the section badges,
-- the payload counter in the footer, and the payload popout.
function UpdateStudioHud()
    readinessLabel, readinessAccent, _, canSend = GetSendReadiness()

    totalCount = #(ImgSenderDB.assets or {})
    visibleCount = GetVisibleMessageAssetCount()
    messageAccent = UI.muted
    if totalCount > 0 and visibleCount == 0 then
        messageAccent = UI.danger
    elseif totalCount >= MAX_MESSAGE_IMAGES then
        messageAccent = UI.accent2
    end

    payloadLength = #GetPayload()
    payloadAccent = UI.muted
    if payloadLength >= 240 then
        payloadAccent = UI.danger
    elseif payloadLength >= 180 then
        payloadAccent = UI.accent2
    end
    if R.payloadHudChip then
        SetInfoChip(R.payloadHudChip, payloadLength .. " / 255", payloadAccent)
        R.payloadHudChip.tooltipTitle = "Message size"
        R.payloadHudChip.tooltipBody = "Addon messages are limited to 255 characters. Fewer or smaller images keep you under the limit."
    end
    UpdatePayloadPanel()

    selectedAsset = selectedAssetIndex and ImgSenderDB.assets and ImgSenderDB.assets[selectedAssetIndex]
    imageBadge = selectedAssetIndex and ("Editing image " .. selectedAssetIndex) or "Editing draft"
    imageAccent = UI.muted
    if selectedAsset and selectedAsset.visible == false then
        imageBadge = imageBadge .. " (hidden)"
        imageAccent = UI.danger
    elseif selectedAsset and selectedAsset.locked then
        imageBadge = imageBadge .. " (locked)"
        imageAccent = UI.accent2
    end
    fieldsValid, fieldGuidance = IsImageFieldStateValid()
    if not fieldsValid then
        imageBadge = "Check the highlighted field"
        imageAccent = UI.danger
        if R.imageSection then
            R.imageSection.tooltipTitle = "Fix image fields"
            R.imageSection.tooltipBody = fieldGuidance
        end
    elseif R.imageSection then
        R.imageSection.tooltipTitle = "Image"
        R.imageSection.tooltipBody = "Current image properties are valid."
    end

    if totalCount == 0 then
        messageBadge = "No images added yet"
    elseif visibleCount == totalCount then
        messageBadge = totalCount .. " of " .. MAX_MESSAGE_IMAGES .. " images"
    else
        messageBadge = visibleCount .. " of " .. totalCount .. " shown"
    end

    pickerBadge = GetPickerGroupLabel(pickerMode)
    if #searchResults > 0 and #resultButtons > 0 then
        pickerBadge = pickerBadge .. " - " .. #searchResults .. " icons"
    end

    SetSectionState(R.deliverySection, readinessLabel, canSend and UI.success or readinessAccent, true)
    SetSectionState(R.imageSection, imageBadge, imageAccent, true)
    SetSectionState(R.previewSection, "", UI.muted, true)
    SetSectionState(R.messageSection, messageBadge, messageAccent, totalCount > 0)
    SetSectionState(R.pickerSection, pickerBadge, UI.muted, true)
end

function UpdateInspectorChips()
    if not inspectorChips[1] then
        return
    end

    selectedAsset = selectedAssetIndex and ImgSenderDB.assets and ImgSenderDB.assets[selectedAssetIndex]
    asset = NormalizeAsset(selectedAsset or ImgSenderDB)
    layerLabel = selectedAssetIndex and ("L" .. selectedAssetIndex) or "Draft"
    stateAccent = selectedAsset and UI.accent2 or UI.accent3

    if selectedAsset and selectedAsset.visible == false then
        layerLabel = layerLabel .. " Off"
        stateAccent = UI.danger
    elseif selectedAsset and selectedAsset.locked then
        layerLabel = layerLabel .. " Lock"
        stateAccent = UI.accent2
    end

    SetInspectorChip(1, layerLabel, stateAccent)
    SetInspectorChip(2, asset.width .. "x" .. asset.height, UI.borderSoft)
    SetInspectorChip(3, asset.zoom .. "%", asset.zoom == 100 and UI.borderSoft or UI.accent)
    SetInspectorChip(4, GetTransformLabel(asset.transform), asset.transform == "normal" and UI.borderSoft or UI.accent2)
end

function UpdateSizeLockButton()
    locked = ImgSenderDB.sizeLocked ~= false
    editEnabled = not IsSelectedAssetLocked()
    width = ClampIconSize(ImgSenderDB.iconWidth)
    height = ClampIconSize(ImgSenderDB.iconHeight)
    zoom = ClampZoom(ImgSenderDB.iconZoom)

    if R.sizeLockButton then
        R.sizeLockButton:SetText(locked and "Lock" or "Free")
        if locked then
            R.sizeLockButton.normalBorder = { r = UI.accent2.r, g = UI.accent2.g, b = UI.accent2.b, a = 0.95 }
            R.sizeLockButton:SetBackdropBorderColor(UI.accent2.r, UI.accent2.g, UI.accent2.b, 0.95)
            R.sizeLockButton:SetAlpha(1)
        else
            R.sizeLockButton.normalBorder = UI.borderSoft
            R.sizeLockButton:SetBackdropBorderColor(UI.borderSoft.r, UI.borderSoft.g, UI.borderSoft.b, UI.borderSoft.a)
            R.sizeLockButton:SetAlpha(0.82)
        end
    end

    for _, button in ipairs(sizePresetButtons) do
        active = button.presetWidth == width and button.presetHeight == height
        SetLayerToggleButtonState(button, active, editEnabled, UI.accent)
    end

    for _, button in ipairs(zoomPresetButtons) do
        if button.presetZoom then
            SetLayerToggleButtonState(button, button.presetZoom == zoom, editEnabled, UI.accent)
        else
            SetButtonEnabledState(button, editEnabled)
        end
    end
end

function UpdateTransformButtons()
    activeTransform = ClampTransform(ImgSenderDB.iconTransform or ImgSenderDB.iconRotation)
    editEnabled = not IsSelectedAssetLocked()

    for _, button in ipairs(R.transformButtons or {}) do
        SetLayerToggleButtonState(button, button.transformValue == activeTransform, editEnabled, UI.accent)
    end
end

function UpdateTintPresetButtons()
    red = ClampColor(ImgSenderDB.iconRed)
    green = ClampColor(ImgSenderDB.iconGreen)
    blue = ClampColor(ImgSenderDB.iconBlue)
    activeLabel = nil

    for _, button in ipairs(filterButtons) do
        preset = button.preset
        isActive = preset and preset.red == red and preset.green == green and preset.blue == blue
        button.isActive = isActive
        if isActive then
            activeLabel = preset.label
            -- A white ring reads as "selected" against any swatch colour.
            button:SetBackdropBorderColor(UI.text.r, UI.text.g, UI.text.b, 1)
        else
            button:SetBackdropBorderColor(UI.borderSoft.r, UI.borderSoft.g, UI.borderSoft.b, UI.borderSoft.a)
        end
        button:SetBackdropColor(UI.field.r, UI.field.g, UI.field.b, UI.field.a)
        if button.activeCheck then
            if isActive then
                button.activeCheck:Show()
            else
                button.activeCheck:Hide()
            end
        end
    end

    if R.filterStateText then
        R.filterStateText:SetText(activeLabel or "Custom")
        R.filterStateText:SetTextColor(UI.muted.r, UI.muted.g, UI.muted.b, UI.muted.a)
    end
end

function ToggleResetPanel(forceHide)
    if not R.resetPanel then
        return
    end

    if forceHide or R.resetPanel:IsShown() then
        R.resetPanel:Hide()
        if R.resetMenuButton then
            SetLayerToggleButtonState(R.resetMenuButton, false, not IsSelectedAssetLocked(), UI.accent2)
        end
    else
        R.resetPanel:Show()
        if R.resetMenuButton then
            SetLayerToggleButtonState(R.resetMenuButton, true, not IsSelectedAssetLocked(), UI.accent2)
        end
    end
end

function MakeSwatchButton(parent, preset, width, height)
    button = CreateFrame("Button", nil, parent, "BackdropTemplate")
    RaiseFrameAboveChrome(button, parent, 40)
    button.preset = preset
    button.isActive = false
    button:SetSize(width, height)
    button:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Buttons\\WHITE8X8",
        edgeSize = 1,
        insets = { left = 1, right = 1, top = 1, bottom = 1 },
    })
    button:SetBackdropColor(UI.field.r, UI.field.g, UI.field.b, UI.field.a)
    button:SetBackdropBorderColor(UI.borderSoft.r, UI.borderSoft.g, UI.borderSoft.b, UI.borderSoft.a)

    button.swatch = button:CreateTexture(nil, "ARTWORK")
    button.swatch:SetPoint("TOPLEFT", button, "TOPLEFT", 3, -3)
    button.swatch:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", -3, 3)
    button.swatch:SetColorTexture(preset.red / 255, preset.green / 255, preset.blue / 255, 1)

    button.activeCheck = button:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    button.activeCheck:SetPoint("CENTER", button, "CENTER", 0, 0)
    button.activeCheck:SetText("|cff000000*|r")
    button.activeCheck:Hide()

    button:SetScript("OnClick", function()
        ApplyTintPreset(preset)
    end)
    button:HookScript("OnEnter", function(self)
        self:SetBackdropBorderColor(UI.text.r, UI.text.g, UI.text.b, 1)
    end)
    button:HookScript("OnLeave", function(self)
        if self.isActive then
            self:SetBackdropBorderColor(UI.text.r, UI.text.g, UI.text.b, 1)
        else
            self:SetBackdropBorderColor(UI.borderSoft.r, UI.borderSoft.g, UI.borderSoft.b, UI.borderSoft.a)
        end
    end)
    AddTooltip(button, preset.label, "Tint the image " .. string.lower(preset.label) .. ".")

    return button
end

function RefreshDropdown()
    if R.channelDropdown and R.channelDropdown.menu then
        UIDropDownMenu_SetSelectedValue(R.channelDropdown.menu, ImgSenderDB.channel)
        R.channelDropdown:SetText(ImgSenderDB.channel)
        if R.channelDropdown.selectRail then
            color = GetChatPreviewColor(ImgSenderDB.channel, false)
            ApplySelectAccent(R.channelDropdown, color)
        end
    elseif R.channelDropdown and R.channelDropdown.SetText then
        R.channelDropdown:SetText(ImgSenderDB.channel)
    end
end

function RefreshPocTypeDropdown()
    if R.pocTypeDropdown and R.pocTypeDropdown.menu then
        UIDropDownMenu_SetSelectedValue(R.pocTypeDropdown.menu, ImgSenderDB.pocType)
        R.pocTypeDropdown:SetText(GetPocTypeLabel(ImgSenderDB.pocType))
        if R.pocTypeDropdown.selectRail then
            color = ImgSenderDB.pocType == "mrt" and UI.accent or UI.accent3
            ApplySelectAccent(R.pocTypeDropdown, color)
        end
    elseif R.pocTypeDropdown and R.pocTypeDropdown.SetText then
        R.pocTypeDropdown:SetText(GetPocTypeLabel(ImgSenderDB.pocType))
    end
end

function MakeSelectButton(parent, text, width)
    button = MakeButton(parent, text, width, 26)
    StyleButton(button, "quiet")

    button.selectAccent = UI.accent

    -- A small dot on the left carries the route colour; the label is left-aligned
    -- like a real select control, with a caret pinned to the right edge.
    button.selectDot = button:CreateTexture(nil, "OVERLAY")
    button.selectDot:SetPoint("LEFT", button, "LEFT", 10, 0)
    button.selectDot:SetSize(6, 6)
    button.selectDot:SetColorTexture(UI.accent.r, UI.accent.g, UI.accent.b, 1)

    function AnchorLabel(yOffset)
        button.label:ClearAllPoints()
        button.label:SetPoint("LEFT", button, "LEFT", 24, yOffset or 0)
        button.label:SetPoint("RIGHT", button, "RIGHT", -24, yOffset or 0)
        button.label:SetJustifyH("LEFT")
    end
    AnchorLabel()

    button.caret = button:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    button.caret:SetPoint("RIGHT", button, "RIGHT", -10, 0)
    button.caret:SetText("v")
    button.caret:SetTextColor(UI.muted.r, UI.muted.g, UI.muted.b, 1)
    button:SetScript("OnEnter", function(self)
        ApplyButtonVisualState(self, "hover")
    end)
    button:SetScript("OnLeave", function(self)
        ApplyButtonVisualState(self, "rest")
    end)
    button:SetScript("OnMouseDown", function(self)
        ApplyButtonVisualState(self, "pressed")
        AnchorLabel(-1)
    end)
    button:SetScript("OnMouseUp", function(self)
        ApplyButtonVisualState(self, "hover")
        AnchorLabel(0)
    end)

    return button
end

function ApplySelectAccent(button, accent)
    if not button then
        return
    end

    accent = accent or UI.accent
    button.selectAccent = accent
    if button.selectDot then
        button.selectDot:SetColorTexture(accent.r, accent.g, accent.b, 1)
    end
end

function CreateChannelDropdown(parent)
    button = MakeSelectButton(parent, ImgSenderDB.channel or DEFAULTS.channel, 178)
    ApplySelectAccent(button, GetChatPreviewColor(ImgSenderDB.channel or DEFAULTS.channel, false))
    menu = CreateFrame("Frame", ADDON_NAME .. "ChannelDropDown", button, "UIDropDownMenuTemplate")
    RaiseFrameAboveChrome(menu, button, 80)
    menu:SetFrameStrata("DIALOG")
    menu:SetPoint("TOPLEFT", button, "BOTTOMLEFT", -16, 0)
    menu:Hide()
    button.menu = menu
    UIDropDownMenu_SetWidth(menu, 150)

    UIDropDownMenu_Initialize(menu, function(self, level)
        for _, channel in ipairs(VALID_CHANNELS) do
            color = GetChatPreviewColor(channel, false)
            info = UIDropDownMenu_CreateInfo()
            info.text = GetColorCode(color) .. channel .. "|r"
            info.value = channel
            info.checked = ImgSenderDB.channel == channel
            info.tooltipTitle = channel
            info.tooltipText = "Send through the " .. channel .. " route."
            info.func = function()
                ImgSenderDB.channel = channel
                RefreshDropdown()
                RefreshPreview()
                UpdateDeliverySummary()
            end
            UIDropDownMenu_AddButton(info, level)
        end
    end)

    button:SetScript("OnClick", function(self)
        ToggleDropDownMenu(1, nil, self.menu, self, 0, 0)
    end)

    return button
end

function CreatePocTypeDropdown(parent)
    button = MakeSelectButton(parent, GetPocTypeLabel(ImgSenderDB.pocType or DEFAULTS.pocType), 206)
    ApplySelectAccent(button, (ImgSenderDB.pocType or DEFAULTS.pocType) == "mrt" and UI.accent or UI.accent3)
    menu = CreateFrame("Frame", ADDON_NAME .. "PocTypeDropDown", button, "UIDropDownMenuTemplate")
    RaiseFrameAboveChrome(menu, button, 80)
    menu:SetFrameStrata("DIALOG")
    menu:SetPoint("TOPLEFT", button, "BOTTOMLEFT", -16, 0)
    menu:Hide()
    button.menu = menu
    UIDropDownMenu_SetWidth(menu, 175)

    UIDropDownMenu_Initialize(menu, function(self, level)
        for _, pocType in ipairs(GetSenderDefinitions()) do
            color = pocType.key == "mrt" and UI.accent or UI.accent3
            info = UIDropDownMenu_CreateInfo()
            info.text = GetColorCode(color) .. pocType.label .. "|r"
            info.value = pocType.key
            info.checked = ImgSenderDB.pocType == pocType.key
            info.tooltipTitle = pocType.label
            if pocType.key == "mrt" then
                info.tooltipText = "Use the normal EXRTADD version payload."
            else
                info.tooltipText = "Wrap the image in this addon-message bridge shape."
            end
            info.func = function()
                ImgSenderDB.pocType = pocType.key
                RefreshPocTypeDropdown()
                RefreshPreview()
                UpdateDeliverySummary()
            end
            UIDropDownMenu_AddButton(info, level)
        end
    end)

    button:SetScript("OnClick", function(self)
        ToggleDropDownMenu(1, nil, self.menu, self, 0, 0)
    end)

    return button
end

function CreateSavedMessageDropdown(parent)
    button = MakeSelectButton(parent, "Saved", 124)
    ApplySelectAccent(button, UI.accent3)
    AddTooltip(button, "Saved messages", "Save the current image message or load a saved message.")
    menu = CreateFrame("Frame", ADDON_NAME .. "SavedMessageDropDown", button, "UIDropDownMenuTemplate")
    RaiseFrameAboveChrome(menu, button, 80)
    menu:SetFrameStrata("DIALOG")
    menu:SetPoint("TOPLEFT", button, "BOTTOMLEFT", -16, 0)
    menu:Hide()
    button.menu = menu
    UIDropDownMenu_SetWidth(menu, 205)

    UIDropDownMenu_Initialize(menu, function(self, level)
        NormalizeSavedMessages()
        info = UIDropDownMenu_CreateInfo()
        info.text = GetColorCode(UI.success) .. "Save current message|r"
        info.tooltipTitle = "Save current message"
        info.tooltipText = "Save all current image slots and their properties."
        info.func = SaveCurrentMessage
        UIDropDownMenu_AddButton(info, level)

        info = UIDropDownMenu_CreateInfo()
        info.text = GetColorCode(UI.accent3) .. "Manage saves...|r"
        info.tooltipTitle = "Manage saves"
        info.tooltipText = "Rename, delete, export, or import saved image messages."
        info.func = function()
            ToggleSavedManager()
        end
        UIDropDownMenu_AddButton(info, level)

        if #(ImgSenderDB.savedMessages or {}) == 0 then
            info = UIDropDownMenu_CreateInfo()
            info.text = GetColorCode(UI.muted) .. "No saved messages|r"
            info.disabled = true
            UIDropDownMenu_AddButton(info, level)
            return
        end

        for index, savedMessage in ipairs(ImgSenderDB.savedMessages or {}) do
            info = UIDropDownMenu_CreateInfo()
            info.text = GetColorCode(UI.accent3) .. GetSavedMessageLabel(savedMessage, index) .. "|r"
            info.arg1 = index
            info.tooltipTitle = "Load saved message"
            info.tooltipText = "Replace the current image slots with this saved message."
            info.func = function(_, savedIndex)
                LoadSavedMessage(savedIndex)
            end
            UIDropDownMenu_AddButton(info, level)
        end
    end)

    button:SetScript("OnClick", function(self)
        ToggleDropDownMenu(1, nil, self.menu, self, 0, 0)
    end)

    return button
end

function CreateSavedManagerDropdown(parent)
    button = MakeSelectButton(parent, "No saves", 210)
    ApplySelectAccent(button, UI.accent3)
    AddTooltip(button, "Saved message", "Pick the save to load, rename, delete, or export.")
    menu = CreateFrame("Frame", ADDON_NAME .. "SavedManagerDropDown", button, "UIDropDownMenuTemplate")
    RaiseFrameAboveChrome(menu, button, 80)
    menu:SetFrameStrata("DIALOG")
    menu:SetPoint("TOPLEFT", button, "BOTTOMLEFT", -16, 0)
    menu:Hide()
    button.menu = menu
    UIDropDownMenu_SetWidth(menu, 230)

    UIDropDownMenu_Initialize(menu, function(self, level)
        NormalizeSavedMessages()
        if #(ImgSenderDB.savedMessages or {}) == 0 then
            info = UIDropDownMenu_CreateInfo()
            info.text = GetColorCode(UI.muted) .. "No saved messages|r"
            info.disabled = true
            UIDropDownMenu_AddButton(info, level)
            return
        end

        for index, savedMessage in ipairs(ImgSenderDB.savedMessages or {}) do
            info = UIDropDownMenu_CreateInfo()
            info.text = GetColorCode(index == R.savedManagerIndex and UI.accent2 or UI.accent3) .. GetSavedMessageLabel(savedMessage, index) .. "|r"
            info.arg1 = index
            info.checked = index == R.savedManagerIndex
            info.tooltipTitle = "Select save"
            info.tooltipText = "Choose this saved message for manager actions."
            info.func = function(_, savedIndex)
                R.savedManagerIndex = savedIndex
                RefreshSavedManager()
            end
            UIDropDownMenu_AddButton(info, level)
        end
    end)

    button:SetScript("OnClick", function(self)
        ToggleDropDownMenu(1, nil, self.menu, self, 0, 0)
    end)

    return button
end

function CreateSavedManagerPanel(parent)
    panel = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    RaiseFrameAboveChrome(panel, parent, 90)
    panel:SetSize(620, 184)
    panel:SetPoint("BOTTOM", parent, "BOTTOM", 0, 96)
    panel:SetFrameStrata("DIALOG")
    panel:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Buttons\\WHITE8X8",
        edgeSize = 1,
        insets = { left = 1, right = 1, top = 1, bottom = 1 },
    })
    panel:SetBackdropColor(UI.panel.r, UI.panel.g, UI.panel.b, 1)
    panel:SetBackdropBorderColor(UI.border.r, UI.border.g, UI.border.b, 1)
    AddSoftShadow(panel, 6, 0.34)

    panel.title = panel:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    panel.title:SetPoint("TOPLEFT", panel, "TOPLEFT", 16, -14)
    panel.title:SetText("Saved Messages")
    panel.title:SetTextColor(UI.text.r, UI.text.g, UI.text.b, 1)

    R.savedManagerCountText = panel:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    R.savedManagerCountText:SetPoint("TOPRIGHT", panel, "TOPRIGHT", -48, -16)
    R.savedManagerCountText:SetTextColor(UI.muted.r, UI.muted.g, UI.muted.b, UI.muted.a)

    closeButton = MakeButton(panel, "X", 24, 22)
    StyleButton(closeButton, "quiet")
    closeButton:SetPoint("TOPRIGHT", panel, "TOPRIGHT", -14, -12)
    closeButton:SetScript("OnClick", function()
        ToggleSavedManager(true)
    end)

    R.savedManagerSelect = CreateSavedManagerDropdown(panel)
    R.savedManagerSelect:SetPoint("TOPLEFT", panel, "TOPLEFT", 16, -44)

    loadButton = MakeButton(panel, "Load", 58, 24)
    StyleButton(loadButton, "quiet")
    AddTooltip(loadButton, "Load save", "Replace the current message with the selected save.")
    loadButton:SetPoint("LEFT", R.savedManagerSelect, "RIGHT", 10, 0)
    loadButton:SetScript("OnClick", function()
        LoadSavedMessage(R.savedManagerIndex or 1)
    end)

    exportButton = MakeButton(panel, "Export", 70, 24)
    StyleButton(exportButton, "quiet")
    AddTooltip(exportButton, "Export save", "Put the selected saved message into the share text box.")
    exportButton:SetPoint("LEFT", loadButton, "RIGHT", 8, 0)
    exportButton:SetScript("OnClick", ExportSavedMessage)

    deleteButton = MakeButton(panel, "Delete", 70, 24)
    StyleButton(deleteButton, "danger")
    AddTooltip(deleteButton, "Delete save", "Remove the selected saved message.")
    deleteButton:SetPoint("LEFT", exportButton, "RIGHT", 8, 0)
    deleteButton:SetScript("OnClick", DeleteSavedMessage)

    MakeLabel(panel, "Name", 16, -76)
    R.savedNameBox = MakeEditBox(panel, 350, 26, "save name")
    R.savedNameBox:SetPoint("TOPLEFT", panel, "TOPLEFT", 16, -92)
    R.savedNameBox:SetScript("OnEnterPressed", function(self)
        RenameSavedMessage()
        self:ClearFocus()
    end)

    saveButton = MakeButton(panel, "Save New", 86, 26)
    StyleButton(saveButton, "success")
    AddTooltip(saveButton, "Save new", "Save the current full message using the name field.")
    saveButton:SetPoint("LEFT", R.savedNameBox, "RIGHT", 10, 0)
    saveButton:SetScript("OnClick", SaveCurrentMessage)

    renameButton = MakeButton(panel, "Rename", 82, 26)
    StyleButton(renameButton, "quiet")
    AddTooltip(renameButton, "Rename save", "Rename the selected saved message.")
    renameButton:SetPoint("LEFT", saveButton, "RIGHT", 8, 0)
    renameButton:SetScript("OnClick", RenameSavedMessage)

    MakeLabel(panel, "Share / Import", 16, -124)
    R.savedShareBox = MakeEditBox(panel, 460, 28, "export text or paste import text")
    R.savedShareBox:SetPoint("TOPLEFT", panel, "TOPLEFT", 16, -140)
    AddTooltip(R.savedShareBox, "Share text", "Export selects this text. Paste a shared save here, then press Import.")

    importButton = MakeButton(panel, "Import", 72, 28)
    StyleButton(importButton, "quiet")
    AddTooltip(importButton, "Import save", "Import the shared save text from the box.")
    importButton:SetPoint("LEFT", R.savedShareBox, "RIGHT", 10, 0)
    importButton:SetScript("OnClick", ImportSavedMessage)

    panel:Hide()
    return panel
end

function GetCustomSenderIndex()
    if not R.customSenderIndex then
        return nil
    end
    if ImgSenderDB.customSenders and ImgSenderDB.customSenders[R.customSenderIndex] then
        return R.customSenderIndex
    end
    return nil
end

function RefreshCustomSenderManager()
    if not R.customSenderPanel then
        return
    end
    senderIndex = GetCustomSenderIndex()
    sender = senderIndex and ImgSenderDB.customSenders[senderIndex]
    if R.customSenderSelect then
        R.customSenderSelect:SetText(sender and sender.label or "New sender")
    end
    if R.customSenderNameBox then
        R.customSenderNameBox:SetText(sender and sender.label or "")
    end
    if R.customSenderPrefixBox then
        R.customSenderPrefixBox:SetText(sender and sender.prefix or "")
    end
    if R.customSenderTemplateBox then
        R.customSenderTemplateBox:SetText(sender and sender.template or "{{image}}")
    end
    if R.customSenderCountText then
        R.customSenderCountText:SetText(#(ImgSenderDB.customSenders or {}) .. "/24 custom senders")
    end
end

function CreateCustomSenderDropdown(parent)
    button = MakeSelectButton(parent, "New sender", 190)
    menu = CreateFrame("Frame", ADDON_NAME .. "CustomSenderDropDown", button, "UIDropDownMenuTemplate")
    RaiseFrameAboveChrome(menu, button, 80)
    menu:SetFrameStrata("DIALOG")
    menu:SetPoint("TOPLEFT", button, "BOTTOMLEFT", -16, 0)
    menu:Hide()
    button.menu = menu
    UIDropDownMenu_SetWidth(menu, 205)
    UIDropDownMenu_Initialize(menu, function(self, level)
        info = UIDropDownMenu_CreateInfo()
        info.text = GetColorCode(UI.success) .. "New sender|r"
        info.func = function()
            R.customSenderIndex = nil
            RefreshCustomSenderManager()
        end
        UIDropDownMenu_AddButton(info, level)
        for index, sender in ipairs(ImgSenderDB.customSenders or {}) do
            info = UIDropDownMenu_CreateInfo()
            info.text = GetColorCode(index == R.customSenderIndex and UI.accent2 or UI.accent3) .. tostring(sender.label) .. "|r"
            info.checked = index == R.customSenderIndex
            info.func = function()
                R.customSenderIndex = index
                RefreshCustomSenderManager()
            end
            UIDropDownMenu_AddButton(info, level)
        end
    end)
    button:SetScript("OnClick", function(self)
        ToggleDropDownMenu(1, nil, self.menu, self, 0, 0)
    end)
    return button
end

function SaveCustomSender()
    name = strtrim(R.customSenderNameBox and R.customSenderNameBox:GetText() or "")
    prefix = strtrim(R.customSenderPrefixBox and R.customSenderPrefixBox:GetText() or ""):upper()
    template = tostring(R.customSenderTemplateBox and R.customSenderTemplateBox:GetText() or "")
    if name == "" or prefix == "" or template == "" then
        SetStatus("Enter a sender name, prefix, and message.", 1, 0.75, 0.2)
        return
    end
    if not string.match(prefix, "^[A-Z0-9_%-]+$") or #prefix > 16 then
        SetStatus("Prefix must be 1-16 letters, numbers, _ or -.", 1, 0.75, 0.2)
        return
    end
    if not string.find(template, "{{image}}", 1, true) then
        SetStatus("Message must contain {{image}}.", 1, 0.75, 0.2)
        return
    end
    senderIndex = GetCustomSenderIndex()
    sender = senderIndex and ImgSenderDB.customSenders[senderIndex]
    if not sender then
        if #(ImgSenderDB.customSenders or {}) >= 24 then
            SetStatus("Custom sender limit reached.", 1, 0.75, 0.2)
            return
        end
        senderIndex = #(ImgSenderDB.customSenders or {}) + 1
        sender = { key = "custom_" .. tostring(senderIndex) }
        ImgSenderDB.customSenders[senderIndex] = sender
        R.customSenderIndex = senderIndex
    end
    sender.label = string.sub(name, 1, 48)
    sender.prefix = prefix
    sender.template = string.sub(template, 1, 255)
    sender.transport = "template"
    if C_ChatInfo and C_ChatInfo.RegisterAddonMessagePrefix then
        pcall(C_ChatInfo.RegisterAddonMessagePrefix, sender.prefix)
    end
    if IsValidPocType(ImgSenderDB.pocType) == false or string.sub(ImgSenderDB.pocType, 1, 7) == "custom_" then
        ImgSenderDB.pocType = sender.key
    end
    RefreshCustomSenderManager()
    RefreshPocTypeDropdown()
    UpdateDeliverySummary()
    SetStatus("Saved custom sender.", 0.35, 1, 0.35)
end

function DeleteCustomSender()
    senderIndex = GetCustomSenderIndex()
    if not senderIndex then
        SetStatus("Select a custom sender first.", 1, 0.75, 0.2)
        return
    end
    sender = ImgSenderDB.customSenders[senderIndex]
    if ImgSenderDB.pocType == sender.key then
        ImgSenderDB.pocType = DEFAULTS.pocType
    end
    table.remove(ImgSenderDB.customSenders, senderIndex)
    R.customSenderIndex = nil
    RefreshCustomSenderManager()
    RefreshPocTypeDropdown()
    UpdateDeliverySummary()
    SetStatus("Deleted custom sender.", 0.35, 1, 0.35)
end

function ToggleCustomSenderManager(forceHide)
    if not R.customSenderPanel then
        return
    end
    if forceHide or R.customSenderPanel:IsShown() then
        R.customSenderPanel:Hide()
    else
        RefreshCustomSenderManager()
        R.customSenderPanel:Show()
    end
end

function CreateCustomSenderPanel(parent)
    panel = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    panel:SetSize(610, 250)
    panel:SetPoint("CENTER", parent, "CENTER", 0, 0)
    panel:SetFrameStrata("DIALOG")
    panel:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 1, insets = { left = 1, right = 1, top = 1, bottom = 1 } })
    panel:SetBackdropColor(UI.panel.r, UI.panel.g, UI.panel.b, 1)
    panel:SetBackdropBorderColor(UI.border.r, UI.border.g, UI.border.b, 1)
    panel.title = panel:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    panel.title:SetPoint("TOPLEFT", panel, "TOPLEFT", 16, -14)
    panel.title:SetText("Custom Senders")
    panel.title:SetTextColor(UI.text.r, UI.text.g, UI.text.b, 1)
    R.customSenderCountText = panel:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    R.customSenderCountText:SetPoint("TOPRIGHT", panel, "TOPRIGHT", -48, -16)
    R.customSenderCountText:SetTextColor(UI.muted.r, UI.muted.g, UI.muted.b, 1)
    closeButton = MakeButton(panel, "X", 24, 22)
    StyleButton(closeButton, "quiet")
    closeButton:SetPoint("TOPRIGHT", panel, "TOPRIGHT", -14, -12)
    closeButton:SetScript("OnClick", function() ToggleCustomSenderManager(true) end)
    R.customSenderSelect = CreateCustomSenderDropdown(panel)
    R.customSenderSelect:SetPoint("TOPLEFT", panel, "TOPLEFT", 16, -44)
    MakeLabel(panel, "Name", 16, -80)
    R.customSenderNameBox = MakeEditBox(panel, 180, 26, "sender name")
    R.customSenderNameBox:SetPoint("TOPLEFT", panel, "TOPLEFT", 16, -96)
    MakeLabel(panel, "Prefix", 210, -80)
    R.customSenderPrefixBox = MakeEditBox(panel, 150, 26, "ADDONPREFIX")
    R.customSenderPrefixBox:SetPoint("TOPLEFT", panel, "TOPLEFT", 210, -96)
    MakeLabel(panel, "Message template", 16, -128)
    R.customSenderTemplateBox = MakeEditBox(panel, 560, 28, "message containing {{image}}")
    R.customSenderTemplateBox:SetPoint("TOPLEFT", panel, "TOPLEFT", 16, -144)
    helpText = panel:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    helpText:SetPoint("TOPLEFT", panel, "TOPLEFT", 16, -180)
    helpText:SetText("Use {{image}} for the generated texture text. Optional: {{player}} for your player name.")
    helpText:SetTextColor(UI.muted.r, UI.muted.g, UI.muted.b, 1)
    saveButton = MakeButton(panel, "Save", 76, 26)
    StyleButton(saveButton, "success")
    saveButton:SetPoint("BOTTOMLEFT", panel, "BOTTOMLEFT", 16, 16)
    saveButton:SetScript("OnClick", SaveCustomSender)
    deleteButton = MakeButton(panel, "Delete", 76, 26)
    StyleButton(deleteButton, "danger")
    deleteButton:SetPoint("LEFT", saveButton, "RIGHT", 8, 0)
    deleteButton:SetScript("OnClick", DeleteCustomSender)
    panel:Hide()
    return panel
end

function CreateResultGrid(parent)
    startX = 34
    startY = -704
    size = 36
    spacing = 8
    columns = 17
    rows = 3

    for row = 1, rows do
        for column = 1, columns do
            button = CreateFrame("Button", nil, parent, "BackdropTemplate")
            RaiseFrameAboveChrome(button, parent, 40)
            button:SetSize(size, size)
            button:SetPoint("TOPLEFT", parent, "TOPLEFT", startX + (column - 1) * (size + spacing), startY - (row - 1) * (size + spacing))
            button:SetBackdrop({
                bgFile = "Interface\\Buttons\\WHITE8X8",
                edgeFile = "Interface\\Buttons\\WHITE8X8",
                edgeSize = 1,
                insets = { left = 1, right = 1, top = 1, bottom = 1 },
            })
            SetTileRestState(button, { r = UI.field.r, g = UI.field.g, b = UI.field.b, a = 0.9 }, UI.borderSoft)

            button.texture = button:CreateTexture(nil, "ARTWORK")
            button.texture:SetPoint("TOPLEFT", button, "TOPLEFT", 3, -3)
            button.texture:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", -3, 3)

            button:SetScript("OnClick", function(self)
                if self.icon then
                    SaveIcon(self.icon.path)
                    SetStatus("Selected " .. self.icon.name .. ".", 0.35, 1, 0.35)
                end
            end)

            button:SetScript("OnEnter", function(self)
                if not self.icon then
                    return
                end
                SetTileHoverState(self)
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                GameTooltip:SetText(self.icon.name)
                GameTooltip:AddLine(self.icon.source == "saved" and "Pinned icon" or GetPickerGroupLabel(self.icon.group), 0.9, 0.75, 0.45, true)
                GameTooltip:AddLine(tostring(self.icon.path), 0.8, 0.8, 0.8, true)
                GameTooltip:Show()
            end)

            button:SetScript("OnLeave", function(self)
                RestoreTileRestState(self)
                GameTooltip:Hide()
            end)

            resultButtons[#resultButtons + 1] = button
        end
    end

    R.pickerEmptyFrame = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    RaiseFrameAboveChrome(R.pickerEmptyFrame, parent, 10)
    R.pickerEmptyFrame:SetPoint("TOP", parent, "TOP", 0, -732)
    R.pickerEmptyFrame:SetSize(300, 32)
    R.pickerEmptyFrame:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Buttons\\WHITE8X8",
        edgeSize = 1,
        insets = { left = 1, right = 1, top = 1, bottom = 1 },
    })
    R.pickerEmptyFrame:SetBackdropColor(UI.field.r, UI.field.g, UI.field.b, 0.8)
    R.pickerEmptyFrame:SetBackdropBorderColor(UI.borderSoft.r, UI.borderSoft.g, UI.borderSoft.b, UI.borderSoft.a)
    R.pickerEmptyFrame:Hide()

    R.pickerEmptyText = parent:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    R.pickerEmptyText:SetPoint("CENTER", R.pickerEmptyFrame, "CENTER", 0, 0)
    R.pickerEmptyText:SetWidth(500)
    R.pickerEmptyText:SetJustifyH("CENTER")
    R.pickerEmptyText:SetTextColor(UI.muted.r, UI.muted.g, UI.muted.b, UI.muted.a)
    R.pickerEmptyText:Hide()
end

function CreateAssetSlots(parent)
    startX = 34
    startY = -563
    size = 36
    spacing = 10

    for index = 1, MAX_MESSAGE_IMAGES do
        button = CreateFrame("Button", nil, parent, "BackdropTemplate")
        RaiseFrameAboveChrome(button, parent, 40)
        button.transparentSlot = true
        button:SetSize(size, size)
        button:SetPoint("TOPLEFT", parent, "TOPLEFT", startX + (index - 1) * (size + spacing), startY)
        AddSoftShadow(button, 2, 0.18)
        button:SetBackdrop({
            bgFile = "Interface\\Buttons\\WHITE8X8",
            edgeFile = "Interface\\Buttons\\WHITE8X8",
            edgeSize = 1,
            insets = { left = 1, right = 1, top = 1, bottom = 1 },
        })
        button:SetBackdropColor(0, 0, 0, 0)
        button:SetBackdropBorderColor(0, 0, 0, 0)
        if button.softShadow then
            button.softShadow:SetColorTexture(UI.shadow.r, UI.shadow.g, UI.shadow.b, 0)
        end

        button.layerGlow = button:CreateTexture(nil, "BORDER")
        button.layerGlow:SetPoint("TOPLEFT", button, "TOPLEFT", 3, -3)
        button.layerGlow:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", -3, 3)
        button.layerGlow:SetColorTexture(0, 0, 0, 0)

        button.texture = button:CreateTexture(nil, "ARTWORK")
        button.texture:SetPoint("TOPLEFT", button, "TOPLEFT", 3, -3)
        button.texture:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", -3, 3)

        button.layerInnerFrame = button:CreateTexture(nil, "OVERLAY")
        button.layerInnerFrame:SetPoint("TOPLEFT", button, "TOPLEFT", 5, -5)
        button.layerInnerFrame:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", -5, 5)
        button.layerInnerFrame:SetColorTexture(0, 0, 0, 0)

        button.layerSheen = button:CreateTexture(nil, "OVERLAY")
        button.layerSheen:SetPoint("TOPLEFT", button, "TOPLEFT", 4, -4)
        button.layerSheen:SetPoint("TOPRIGHT", button, "TOPRIGHT", -4, -4)
        button.layerSheen:SetHeight(8)
        button.layerSheen:SetColorTexture(0, 0, 0, 0)

        button.layerDepth = button:CreateTexture(nil, "OVERLAY")
        button.layerDepth:SetPoint("BOTTOMLEFT", button, "BOTTOMLEFT", 6, 6)
        button.layerDepth:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", -6, 6)
        button.layerDepth:SetHeight(1)
        button.layerDepth:SetColorTexture(0, 0, 0, 0)

        button.pulseOverlay = button:CreateTexture(nil, "OVERLAY")
        button.pulseOverlay:SetPoint("TOPLEFT", button, "TOPLEFT", 3, -3)
        button.pulseOverlay:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", -3, 3)
        button.pulseOverlay:SetColorTexture(UI.accent.r, UI.accent.g, UI.accent.b, 0.34)
        button.pulseOverlay:Hide()

        button.selectionTop = button:CreateTexture(nil, "OVERLAY", nil, 7)
        button.selectionTop:SetPoint("TOPLEFT", button, "TOPLEFT", 1, -1)
        button.selectionTop:SetPoint("TOPRIGHT", button, "TOPRIGHT", -1, -1)
        button.selectionTop:SetHeight(2)
        button.selectionTop:Hide()
        button.selectionBottom = button:CreateTexture(nil, "OVERLAY", nil, 7)
        button.selectionBottom:SetPoint("BOTTOMLEFT", button, "BOTTOMLEFT", 1, 1)
        button.selectionBottom:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", -1, 1)
        button.selectionBottom:SetHeight(2)
        button.selectionBottom:Hide()
        button.selectionLeft = button:CreateTexture(nil, "OVERLAY", nil, 7)
        button.selectionLeft:SetPoint("TOPLEFT", button, "TOPLEFT", 1, -1)
        button.selectionLeft:SetPoint("BOTTOMLEFT", button, "BOTTOMLEFT", 1, 1)
        button.selectionLeft:SetWidth(2)
        button.selectionLeft:Hide()
        button.selectionRight = button:CreateTexture(nil, "OVERLAY", nil, 7)
        button.selectionRight:SetPoint("TOPRIGHT", button, "TOPRIGHT", -1, -1)
        button.selectionRight:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", -1, 1)
        button.selectionRight:SetWidth(2)
        button.selectionRight:Hide()

        button.stackRail = button:CreateTexture(nil, "OVERLAY")
        button.stackRail:SetPoint("TOPLEFT", button, "TOPLEFT", 4, -4)
        button.stackRail:SetPoint("BOTTOMLEFT", button, "BOTTOMLEFT", 4, 5)
        button.stackRail:SetWidth(2)
        button.stackRail:SetColorTexture(0, 0, 0, 0)

        button.stateBar = button:CreateTexture(nil, "OVERLAY")
        button.stateBar:SetPoint("BOTTOMLEFT", button, "BOTTOMLEFT", 5, 4)
        button.stateBar:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", -5, 4)
        button.stateBar:SetHeight(3)
        button.stateBar:SetColorTexture(0, 0, 0, 0)

        button.layerMeter = button:CreateTexture(nil, "OVERLAY")
        button.layerMeter:SetPoint("BOTTOM", button, "BOTTOM", 0, 8)
        button.layerMeter:SetSize(12, 2)
        button.layerMeter:SetColorTexture(0, 0, 0, 0)
        button.layerMeter:Hide()

        button.cornerTL = button:CreateTexture(nil, "OVERLAY")
        button.cornerTL:SetPoint("TOPLEFT", button, "TOPLEFT", 7, -7)
        button.cornerTL:SetSize(7, 1)
        button.cornerTL:SetColorTexture(0, 0, 0, 0)
        button.cornerTR = button:CreateTexture(nil, "OVERLAY")
        button.cornerTR:SetPoint("TOPRIGHT", button, "TOPRIGHT", -7, -7)
        button.cornerTR:SetSize(7, 1)
        button.cornerTR:SetColorTexture(0, 0, 0, 0)
        button.cornerBL = button:CreateTexture(nil, "OVERLAY")
        button.cornerBL:SetPoint("BOTTOMLEFT", button, "BOTTOMLEFT", 7, 7)
        button.cornerBL:SetSize(7, 1)
        button.cornerBL:SetColorTexture(0, 0, 0, 0)

        button.emptyLabel = button:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
        button.emptyLabel:SetPoint("CENTER")
        button.emptyLabel:SetText("+")
        button.emptyLabel:SetTextColor(UI.muted.r, UI.muted.g, UI.muted.b, 0.8)

        button.metaLabel = button:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        button.metaLabel:SetPoint("TOPLEFT", button, "TOPLEFT", 5, -4)
        button.metaLabel:SetWidth(28)
        button.metaLabel:SetJustifyH("LEFT")
        button.metaLabel:SetTextColor(UI.text.r, UI.text.g, UI.text.b, 0.88)
        button.metaLabel:SetShadowColor(0, 0, 0, 0.9)
        button.metaLabel:SetShadowOffset(1, -1)
        button.metaLabel:Hide()

        button.tintDot = button:CreateTexture(nil, "OVERLAY")
        button.tintDot:SetPoint("TOPRIGHT", button, "TOPRIGHT", -5, -5)
        button.tintDot:SetSize(7, 7)
        button.tintDot:SetColorTexture(1, 1, 1, 0.95)
        button.tintDot:Hide()

        button.transformLabel = button:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        button.transformLabel:SetPoint("TOPRIGHT", button, "TOPRIGHT", -4, -14)
        button.transformLabel:SetWidth(28)
        button.transformLabel:SetJustifyH("RIGHT")
        button.transformLabel:SetShadowColor(0, 0, 0, 0.9)
        button.transformLabel:SetShadowOffset(1, -1)
        button.transformLabel:Hide()

        button.stateBadgeBg = button:CreateTexture(nil, "OVERLAY")
        button.stateBadgeBg:SetPoint("BOTTOMLEFT", button, "BOTTOMLEFT", 5, 8)
        button.stateBadgeBg:SetSize(22, 11)
        button.stateBadgeBg:SetColorTexture(UI.accent.r, UI.accent.g, UI.accent.b, 0.82)
        button.stateBadgeBg:Hide()

        button.stateBadge = button:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        button.stateBadge:SetPoint("CENTER", button.stateBadgeBg, "CENTER", 0, 0)
        button.stateBadge:SetWidth(22)
        button.stateBadge:SetJustifyH("CENTER")
        button.stateBadge:SetTextColor(1, 1, 1, 0.96)
        button.stateBadge:SetShadowColor(0, 0, 0, 0.9)
        button.stateBadge:SetShadowOffset(1, -1)
        button.stateBadge:Hide()

        button.labelBorder = CreateFrame("Frame", nil, button, "BackdropTemplate")
        RaiseFrameAboveChrome(button.labelBorder, button, 2)
        button.labelBorder:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", -1, 1)
        button.labelBorder:SetSize(15, 15)
        button.labelBorder:SetBackdrop({
            bgFile = "Interface\\Buttons\\WHITE8X8",
            edgeFile = "Interface\\Buttons\\WHITE8X8",
            edgeSize = 1,
            insets = { left = 1, right = 1, top = 1, bottom = 1 },
        })
        button.labelBorder:SetBackdropColor(UI.panelDeep.r, UI.panelDeep.g, UI.panelDeep.b, 0.95)
        button.labelBorder:SetBackdropBorderColor(UI.borderSoft.r, UI.borderSoft.g, UI.borderSoft.b, 0.82)
        button.labelBorder:Hide()

        button.labelFrame = CreateFrame("Frame", nil, button)
        RaiseFrameAboveChrome(button.labelFrame, button, 24)
        button.labelFrame:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", -1, 1)
        button.labelFrame:SetSize(15, 15)
        button.labelFrame:EnableMouse(false)

        button.labelBg = button.labelFrame:CreateTexture(nil, "BACKGROUND")
        button.labelBg:SetPoint("BOTTOMRIGHT", button.labelFrame, "BOTTOMRIGHT", -1, 1)
        button.labelBg:SetSize(13, 13)
        button.labelBg:SetColorTexture(0, 0, 0, 0.96)

        button.label = button.labelFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        if button.label.SetDrawLayer then
            button.label:SetDrawLayer("OVERLAY", 7)
        end
        button.label:SetPoint("CENTER", button.labelBg, "CENTER", 0, 0)
        button.label:SetText(index)
        button.label:SetWidth(13)
        button.label:SetJustifyH("CENTER")
        button.label:SetShadowColor(0, 0, 0, 0.9)
        button.label:SetShadowOffset(1, -1)

        button:RegisterForClicks("AnyUp")
        button:SetScript("OnClick", function(self, mouseButton)
            HandleAssetSlotClick(self.assetIndex, mouseButton)
        end)

        button:SetScript("OnEnter", function(self)
            SetTileHoverState(self)
        end)

        button:SetScript("OnLeave", function(self)
            RestoreTileRestState(self)
            GameTooltip:Hide()
        end)

        HideAssetSlotChrome(button)
        assetButtons[#assetButtons + 1] = button
    end
end

function CreateUI()
    if R.frame then
        return
    end

    R.frame = CreateFrame("Frame", "ImgSenderFrame", UIParent, "BackdropTemplate")
    R.frame:SetSize(UI.frameWidth, UI.frameHeight)
    R.frame:SetPoint("CENTER")
    R.frame:SetMovable(true)
    R.frame:EnableMouse(true)
    R.frame:EnableKeyboard(true)
    if R.frame.SetPropagateKeyboardInput then
        R.frame:SetPropagateKeyboardInput(true)
    end
    R.frame:RegisterForDrag("LeftButton")
    R.frame:SetScript("OnDragStart", R.frame.StartMoving)
    R.frame:SetScript("OnDragStop", R.frame.StopMovingOrSizing)
    R.frame:SetScript("OnKeyDown", HandleFrameKeyDown)
    R.frame:SetScript("OnKeyUp", HandleFrameKeyUp)
    R.frame:SetScript("OnHide", function()
        R.backspaceDeleteHeld = false
        if R.frame.SetPropagateKeyboardInput then
            R.frame:SetPropagateKeyboardInput(true)
        end
    end)
    R.frame:Hide()
    if R.frame.SetBackdrop then
        R.frame:SetBackdrop({
            bgFile = "Interface\\Buttons\\WHITE8X8",
            edgeFile = "Interface\\Buttons\\WHITE8X8",
            edgeSize = 1,
            insets = { left = 1, right = 1, top = 1, bottom = 1 },
        })
        R.frame:SetBackdropColor(UI.panel.r, UI.panel.g, UI.panel.b, UI.panel.a)
        R.frame:SetBackdropBorderColor(UI.border.r, UI.border.g, UI.border.b, UI.border.a)
    end
    AddSoftShadow(R.frame, 7, 0.28)
    if R.frame.Inset then
        R.frame.Inset:Hide()
    end
    if R.frame.CloseButton then
        R.frame.CloseButton:Hide()
        R.frame.CloseButton:SetScript("OnClick", nil)
    end

    if R.frame.TitleText then
        R.frame.TitleText:SetText("")
    end

    -- Header: title on the left, close on the right, one hairline underneath.
    R.headerBand = R.frame:CreateTexture(nil, "BACKGROUND")
    R.headerBand:SetPoint("TOPLEFT", R.frame, "TOPLEFT", 2, -2)
    R.headerBand:SetPoint("TOPRIGHT", R.frame, "TOPRIGHT", -2, -2)
    R.headerBand:SetHeight(50)
    R.headerBand:SetColorTexture(UI.panelDeep.r, UI.panelDeep.g, UI.panelDeep.b, 0.9)

    R.headerHairline = R.frame:CreateTexture(nil, "BORDER")
    R.headerHairline:SetPoint("TOPLEFT", R.frame, "TOPLEFT", 2, -52)
    R.headerHairline:SetPoint("TOPRIGHT", R.frame, "TOPRIGHT", -2, -52)
    R.headerHairline:SetHeight(1)
    R.headerHairline:SetColorTexture(UI.divider.r, UI.divider.g, UI.divider.b, UI.divider.a)

    R.titleText = R.frame:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    R.titleText:SetPoint("TOPLEFT", R.frame, "TOPLEFT", 22, -17)
    R.titleText:SetText("ImgSender")
    R.titleText:SetTextColor(UI.text.r, UI.text.g, UI.text.b, UI.text.a)

    R.subtitleText = R.frame:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    R.subtitleText:SetPoint("LEFT", R.titleText, "RIGHT", 10, -1)
    R.subtitleText:SetText("Build an image message and send it to your group")
    R.subtitleText:SetTextColor(UI.muted.r, UI.muted.g, UI.muted.b, UI.muted.a)

    inspectorChips = {}

    R.closeButton = MakeButton(R.frame, "Close", 58, 24)
    StyleButton(R.closeButton, "quiet")
    AddTooltip(R.closeButton, "Close", "Hide the ImgSender window. Reopen it with /img.")
    R.closeButton:SetPoint("TOPRIGHT", R.frame, "TOPRIGHT", -20, -16)
    R.closeButton:SetScript("OnClick", function()
        R.frame:Hide()
    end)

    R.deliverySection = MakeSection(R.frame, "Send to", 18, -60, 824, 98)
    R.imageSection = MakeSection(R.frame, "Image", 18, -174, 824, 184)
    R.previewSection = MakeSection(R.frame, "Preview", 18, -374, 824, 130)
    R.messageSection = MakeSection(R.frame, "Message", 18, -520, 824, 92)
    R.pickerSection = MakeSection(R.frame, "Icons", 18, -628, 824, 216)

    MakeLabel(R.frame, "Channel", 34, -88)
    R.channelDropdown = CreateChannelDropdown(R.frame)
    R.channelDropdown:SetPoint("TOPLEFT", R.frame, "TOPLEFT", 34, -106)
    AddTooltip(R.channelDropdown, "Channel", "Which chat channel the message travels through.")

    MakeLabel(R.frame, "Addon", 224, -88)
    R.pocTypeDropdown = CreatePocTypeDropdown(R.frame)
    R.pocTypeDropdown:SetPoint("TOPLEFT", R.frame, "TOPLEFT", 224, -106)
    AddTooltip(R.pocTypeDropdown, "Receiving addon", "Which addon's message format to use, so the receiver renders the image.")

    R.customSenderButton = MakeButton(R.frame, "Custom...", 76, 26)
    StyleButton(R.customSenderButton, "quiet")
    AddTooltip(R.customSenderButton, "Custom senders", "Add your own addon prefix and message template using {{image}}.")
    R.customSenderButton:SetPoint("TOPLEFT", R.frame, "TOPLEFT", 436, -106)
    R.customSenderButton:SetScript("OnClick", function()
        ToggleCustomSenderManager()
    end)

    R.deliverySummaryText = R.frame:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    R.deliverySummaryText:SetPoint("TOPLEFT", R.frame, "TOPLEFT", 34, -140)
    R.deliverySummaryText:SetWidth(500)
    R.deliverySummaryText:SetJustifyH("LEFT")
    R.deliverySummaryText:SetTextColor(UI.muted.r, UI.muted.g, UI.muted.b, UI.muted.a)

    R.targetLabel = MakeLabel(R.frame, "Target", 548, -88)
    R.targetBox = MakeEditBox(R.frame, 170, 26, "player or channel")
    R.targetBox.ownerSection = R.deliverySection
    R.targetBox:SetPoint("TOPLEFT", R.frame, "TOPLEFT", 548, -106)
    R.targetBox:SetScript("OnEnterPressed", function(self)
        ImgSenderDB.target = self:GetText()
        UpdateDeliverySummary()
        RefreshPreview()
        self:ClearFocus()
    end)
    R.targetBox:SetScript("OnEditFocusLost", function(self)
        ImgSenderDB.target = self:GetText()
        UpdateDeliverySummary()
        RefreshPreview()
    end)

    R.useTargetButton = MakeButton(R.frame, "Use Target", 78, 26)
    StyleButton(R.useTargetButton, "quiet")
    AddTooltip(R.useTargetButton, "No current target", "Target a player before using this button.")
    R.useTargetButton:SetPoint("TOPLEFT", R.frame, "TOPLEFT", 730, -106)
    R.useTargetButton:SetScript("OnClick", SetTargetToCurrentTarget)

    R.iconPropertyCapsule = MakeToolbarCapsule(R.frame, 28, -216, 802, 38)
    R.geometryPropertyCapsule = MakeToolbarCapsule(R.frame, 28, -276, 632, 38)
    R.colorPropertyCapsule = MakeToolbarCapsule(R.frame, 668, -276, 162, 38)
    R.stylePropertyCapsule = MakeToolbarCapsule(R.frame, 28, -316, 802, 34)

    MakeLabel(R.frame, "Icon", 34, -206)
    R.iconBox = MakeEditBox(R.frame, 520, 26, "Pick an icon below, or paste a texture path or file ID")
    R.iconBox.ownerSection = R.imageSection
    R.iconBox.validationKind = "icon"
    R.iconBox:SetPoint("TOPLEFT", R.frame, "TOPLEFT", 34, -222)
    AddTooltip(R.iconBox, "Icon", "The texture to send. Pick one from the Icons grid below, or paste a texture path or file ID.")
    R.iconBox:SetScript("OnEnterPressed", function(self)
        RefreshAssetPropertiesFromBoxes()
        self:ClearFocus()
        SetStatus("Icon applied.", 0.35, 1, 0.35)
    end)
    R.iconBox:SetScript("OnEditFocusLost", RefreshAssetPropertiesFromBoxes)

    R.applyAssetButton = MakeButton(R.frame, "Apply", 84, 26)
    StyleButton(R.applyAssetButton, "quiet")
    AddTooltip(R.applyAssetButton, "Apply changes", "Save the current settings to the selected image.")
    R.applyAssetButton:SetPoint("TOPLEFT", R.frame, "TOPLEFT", 564, -222)
    R.applyAssetButton:SetScript("OnClick", function()
        if ApplyMessageAsset() then
            SetStatus("Updated image " .. selectedAssetIndex .. ".", 0.35, 1, 0.35)
        else
            SetStatus("Draft updated.", 0.35, 1, 0.35)
        end
    end)

    R.addAssetButton = MakeButton(R.frame, "Add Image", 82, 26)
    StyleButton(R.addAssetButton, "primary")
    AddTooltip(R.addAssetButton, "Add image", "Add the image you have set up to the message. Up to " .. MAX_MESSAGE_IMAGES .. " images per message.")
    R.addAssetButton:SetPoint("TOPLEFT", R.frame, "TOPLEFT", 656, -222)
    R.addAssetButton:SetScript("OnClick", function()
        if AddMessageAsset() then
            SetStatus("Added image " .. selectedAssetIndex .. ".", 0.35, 1, 0.35)
        end
    end)

    R.clearButton = MakeButton(R.frame, "Clear", 82, 26)
    StyleButton(R.clearButton, "quiet")
    AddTooltip(R.clearButton, "Clear unavailable", "Add an image before clearing the message.")
    R.clearButton:SetPoint("TOPLEFT", R.frame, "TOPLEFT", 746, -222)
    R.clearButton:SetScript("OnClick", function()
        ClearMessageAssets()
        SetStatus("Message cleared.", 0.35, 1, 0.35)
    end)

    MakeLabel(R.frame, "Width", 34, -266)
    R.widthBox = MakeEditBox(R.frame, 58, 26, "64")
    R.widthBox.ownerSection = R.imageSection
    R.widthBox.validationKind = "size"
    R.widthBox:SetPoint("TOPLEFT", R.frame, "TOPLEFT", 34, -282)
    R.widthBox:SetNumeric(true)
    R.widthBox:SetMaxLetters(3)
    R.widthBox:SetScript("OnEnterPressed", function(self)
        RefreshSizeFromBox("width")
        self:ClearFocus()
    end)
    R.widthBox:SetScript("OnEditFocusLost", function()
        RefreshSizeFromBox("width")
    end)
    AttachPropertyWheel(R.widthBox, "Width", "Type a width or use the size buttons.", function(direction)
        value = ClampIconSize((tonumber(R.widthBox:GetText()) or ImgSenderDB.iconWidth or DEFAULTS.iconWidth) + direction * GetWheelStep(1, 8))
        R.widthBox:SetText(tostring(value))
        RefreshSizeFromBox("width")
    end)

    MakeLabel(R.frame, "Height", 116, -266)
    R.heightBox = MakeEditBox(R.frame, 58, 26, "64")
    R.heightBox.ownerSection = R.imageSection
    R.heightBox.validationKind = "size"
    R.heightBox:SetPoint("TOPLEFT", R.frame, "TOPLEFT", 116, -282)
    R.heightBox:SetNumeric(true)
    R.heightBox:SetMaxLetters(3)
    R.heightBox:SetScript("OnEnterPressed", function(self)
        RefreshSizeFromBox("height")
        self:ClearFocus()
    end)
    R.heightBox:SetScript("OnEditFocusLost", function()
        RefreshSizeFromBox("height")
    end)
    AttachPropertyWheel(R.heightBox, "Height", "Type a height or use the size buttons.", function(direction)
        value = ClampIconSize((tonumber(R.heightBox:GetText()) or ImgSenderDB.iconHeight or DEFAULTS.iconHeight) + direction * GetWheelStep(1, 8))
        R.heightBox:SetText(tostring(value))
        RefreshSizeFromBox("height")
    end)

    MakeLabel(R.frame, "X", 204, -266)
    R.offsetXBox = MakeEditBox(R.frame, 42, 26, "0")
    R.offsetXBox.ownerSection = R.imageSection
    R.offsetXBox.validationKind = "offset"
    R.offsetXBox:SetPoint("TOPLEFT", R.frame, "TOPLEFT", 204, -282)
    R.offsetXBox:SetScript("OnEnterPressed", function(self)
        RefreshAssetPropertiesFromBoxes()
        self:ClearFocus()
    end)
    R.offsetXBox:SetScript("OnEditFocusLost", RefreshAssetPropertiesFromBoxes)
    AttachPropertyWheel(R.offsetXBox, "Offset X", "Type a horizontal offset for the active image.", function(direction)
        step = GetWheelStep(1, 5)
        offsetX = (tonumber(R.offsetXBox:GetText()) or ImgSenderDB.iconOffsetX or DEFAULTS.iconOffsetX) + direction * step
        offsetY = tonumber(R.offsetYBox and R.offsetYBox:GetText()) or ImgSenderDB.iconOffsetY or DEFAULTS.iconOffsetY
        SetOffsetValues(offsetX, offsetY)
    end)

    nudgeLeftButton = MakeButton(R.frame, "<", 24, 26)
    StyleButton(nudgeLeftButton, "quiet")
    AddTooltip(nudgeLeftButton, "Nudge left", "Move the image 1 pixel left.")
    nudgeLeftButton:SetPoint("TOPLEFT", R.frame, "TOPLEFT", 254, -282)
    nudgeLeftButton:SetScript("OnClick", function()
        NudgeOffset(-1, 0)
    end)
    nudgeButtons[#nudgeButtons + 1] = nudgeLeftButton

    nudgeRightButton = MakeButton(R.frame, ">", 24, 26)
    StyleButton(nudgeRightButton, "quiet")
    AddTooltip(nudgeRightButton, "Nudge right", "Move the image 1 pixel right.")
    nudgeRightButton:SetPoint("TOPLEFT", R.frame, "TOPLEFT", 284, -282)
    nudgeRightButton:SetScript("OnClick", function()
        NudgeOffset(1, 0)
    end)
    nudgeButtons[#nudgeButtons + 1] = nudgeRightButton

    MakeLabel(R.frame, "Y", 326, -266)
    R.offsetYBox = MakeEditBox(R.frame, 42, 26, "0")
    R.offsetYBox.ownerSection = R.imageSection
    R.offsetYBox.validationKind = "offset"
    R.offsetYBox:SetPoint("TOPLEFT", R.frame, "TOPLEFT", 326, -282)
    R.offsetYBox:SetScript("OnEnterPressed", function(self)
        RefreshAssetPropertiesFromBoxes()
        self:ClearFocus()
    end)
    R.offsetYBox:SetScript("OnEditFocusLost", RefreshAssetPropertiesFromBoxes)
    AttachPropertyWheel(R.offsetYBox, "Offset Y", "Type a vertical offset for the active image.", function(direction)
        step = GetWheelStep(1, 5)
        offsetX = tonumber(R.offsetXBox and R.offsetXBox:GetText()) or ImgSenderDB.iconOffsetX or DEFAULTS.iconOffsetX
        offsetY = (tonumber(R.offsetYBox:GetText()) or ImgSenderDB.iconOffsetY or DEFAULTS.iconOffsetY) + direction * step
        SetOffsetValues(offsetX, offsetY)
    end)

    nudgeUpButton = MakeButton(R.frame, "^", 24, 26)
    StyleButton(nudgeUpButton, "quiet")
    AddTooltip(nudgeUpButton, "Nudge up", "Move the image 1 pixel up.")
    nudgeUpButton:SetPoint("TOPLEFT", R.frame, "TOPLEFT", 376, -282)
    nudgeUpButton:SetScript("OnClick", function()
        NudgeOffset(0, 1)
    end)
    nudgeButtons[#nudgeButtons + 1] = nudgeUpButton

    nudgeDownButton = MakeButton(R.frame, "v", 24, 26)
    StyleButton(nudgeDownButton, "quiet")
    AddTooltip(nudgeDownButton, "Nudge down", "Move the image 1 pixel down.")
    nudgeDownButton:SetPoint("TOPLEFT", R.frame, "TOPLEFT", 406, -282)
    nudgeDownButton:SetScript("OnClick", function()
        NudgeOffset(0, -1)
    end)
    nudgeButtons[#nudgeButtons + 1] = nudgeDownButton

    centerOffsetButton = MakeButton(R.frame, "0", 24, 26)
    StyleButton(centerOffsetButton, "quiet")
    AddTooltip(centerOffsetButton, "Center offset", "Reset X and Y offsets to 0.")
    centerOffsetButton:SetPoint("TOPLEFT", R.frame, "TOPLEFT", 436, -282)
    centerOffsetButton:SetScript("OnClick", ResetOffset)
    nudgeButtons[#nudgeButtons + 1] = centerOffsetButton

    MakeLabel(R.frame, "Zoom", 486, -266)
    R.zoomBox = MakeEditBox(R.frame, 46, 26, "100")
    R.zoomBox.ownerSection = R.imageSection
    R.zoomBox.validationKind = "zoom"
    R.zoomBox:SetPoint("TOPLEFT", R.frame, "TOPLEFT", 486, -282)
    R.zoomBox:SetNumeric(true)
    R.zoomBox:SetMaxLetters(3)
    R.zoomBox:SetScript("OnEnterPressed", function(self)
        RefreshAssetPropertiesFromBoxes()
        self:ClearFocus()
    end)
    R.zoomBox:SetScript("OnEditFocusLost", RefreshAssetPropertiesFromBoxes)
    AttachPropertyWheel(R.zoomBox, "Zoom", "Type a zoom percentage or use the zoom buttons.", function(direction)
        AdjustZoom(direction * GetWheelStep(5, 25))
    end)

    MakeLabel(R.frame, "Flip", 548, -266)
    R.transformButtons = {}
    transformX = 548
    for _, transformSpec in ipairs({
        { value = "normal", text = "None", width = 34, title = "No flip", body = "Show the image the right way round." },
        { value = "flipH", text = "H", width = 20, title = "Flip horizontally", body = "Mirror the image left to right." },
        { value = "flipV", text = "V", width = 20, title = "Flip vertically", body = "Mirror the image top to bottom." },
        { value = "flip180", text = "180", width = 26, title = "Rotate 180", body = "Mirror the image both ways, as if turned upside down." },
    }) do
        transformButton = MakeButton(R.frame, transformSpec.text, transformSpec.width, 26)
        StyleButton(transformButton, "quiet")
        transformButton.transformValue = transformSpec.value
        transformButton:SetPoint("TOPLEFT", R.frame, "TOPLEFT", transformX, -282)
        AddTooltip(transformButton, transformSpec.title, transformSpec.body)
        transformButton:SetScript("OnClick", function(self)
            SetAssetTransform(self.transformValue, "Transform")
        end)
        R.transformButtons[#R.transformButtons + 1] = transformButton
        transformX = transformX + transformSpec.width + 4
    end

    MakeLabel(R.frame, "Tint", 674, -266)
    R.tintSwatchFrame = CreateFrame("Button", nil, R.frame, "BackdropTemplate")
    RaiseFrameAboveChrome(R.tintSwatchFrame, R.frame, 40)
    R.tintSwatchFrame:SetSize(26, 26)
    R.tintSwatchFrame:SetPoint("TOPLEFT", R.frame, "TOPLEFT", 674, -282)
    R.tintSwatchFrame:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Buttons\\WHITE8X8",
        edgeSize = 1,
        insets = { left = 1, right = 1, top = 1, bottom = 1 },
    })
    R.tintSwatchFrame:SetBackdropColor(UI.field.r, UI.field.g, UI.field.b, UI.field.a)
    R.tintSwatchFrame:SetBackdropBorderColor(UI.borderSoft.r, UI.borderSoft.g, UI.borderSoft.b, UI.borderSoft.a)
    R.tintSwatchFrame:EnableMouse(true)
    R.tintSwatch = R.tintSwatchFrame:CreateTexture(nil, "ARTWORK")
    R.tintSwatch:SetPoint("TOPLEFT", R.tintSwatchFrame, "TOPLEFT", 3, -3)
    R.tintSwatch:SetPoint("BOTTOMRIGHT", R.tintSwatchFrame, "BOTTOMRIGHT", -3, 3)
    R.tintSwatchFrame:SetScript("OnEnter", function(self)
        self:SetBackdropBorderColor(UI.accent.r, UI.accent.g, UI.accent.b, 1)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(self.tintTitle or "Tint")
        GameTooltip:AddLine(self.tintBody or "Click to open the game color picker.", 0.8, 0.8, 0.8, true)
        GameTooltip:Show()
    end)
    R.tintSwatchFrame:SetScript("OnLeave", function(self)
        self:SetBackdropBorderColor(UI.borderSoft.r, UI.borderSoft.g, UI.borderSoft.b, UI.borderSoft.a)
        GameTooltip:Hide()
    end)
    R.tintSwatchFrame:SetScript("OnClick", function()
        if RejectLockedLayerEdit("tint") then
            return
        end
        OpenTintColorPicker()
    end)

    R.colorButton = MakeButton(R.frame, "Custom...", 74, 26)
    StyleButton(R.colorButton, "quiet")
    AddTooltip(R.colorButton, "Custom tint", "Open the game colour picker to choose any tint.")
    R.colorButton:SetPoint("TOPLEFT", R.frame, "TOPLEFT", 706, -282)
    R.colorButton:SetScript("OnClick", OpenTintColorPicker)

    R.resetAssetButton = MakeButton(R.frame, "Reset Image", 84, 22)
    StyleButton(R.resetAssetButton, "quiet")
    AddTooltip(R.resetAssetButton, "Reset image", "Put size, offset, zoom, flip, and tint back to their defaults.")
    R.resetAssetButton:SetPoint("TOPLEFT", R.frame, "TOPLEFT", 746, -322)
    R.resetAssetButton:SetScript("OnClick", function()
        ResetAssetOptions()
        SetStatus("Options reset.", 0.35, 1, 0.35)
    end)

    MakeLabel(R.frame, "Tint", 34, -326)
    filterButtons = {}
    for index, preset in ipairs(TINT_PRESETS) do
        filterButton = MakeSwatchButton(R.frame, preset, 24, 22)
        filterButton:SetPoint("TOPLEFT", R.frame, "TOPLEFT", 104 + (index - 1) * 30, -322)
        filterButtons[#filterButtons + 1] = filterButton
    end

    R.filterStateText = R.frame:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    R.filterStateText:SetPoint("TOPLEFT", R.frame, "TOPLEFT", 292, -326)
    R.filterStateText:SetWidth(90)
    R.filterStateText:SetJustifyH("LEFT")

    quickZoom100Button = MakeButton(R.frame, "100%", 38, 22)
    StyleButton(quickZoom100Button, "quiet")
    quickZoom100Button.presetZoom = 100
    AddTooltip(quickZoom100Button, "Zoom 100%", "Show the whole icon, uncropped.")
    quickZoom100Button:SetPoint("TOPLEFT", R.frame, "TOPLEFT", 430, -322)
    quickZoom100Button:SetScript("OnClick", function()
        SetZoomPreset(100)
    end)
    zoomPresetButtons[#zoomPresetButtons + 1] = quickZoom100Button

    quickZoom200Button = MakeButton(R.frame, "200%", 38, 22)
    StyleButton(quickZoom200Button, "quiet")
    quickZoom200Button.presetZoom = 200
    AddTooltip(quickZoom200Button, "Zoom 200%", "Crop into the middle of the icon, trimming its border.")
    quickZoom200Button:SetPoint("TOPLEFT", R.frame, "TOPLEFT", 474, -322)
    quickZoom200Button:SetScript("OnClick", function()
        SetZoomPreset(200)
    end)
    zoomPresetButtons[#zoomPresetButtons + 1] = quickZoom200Button

    quickFitButton = MakeButton(R.frame, "Fit to Chat", 74, 22)
    StyleButton(quickFitButton, "quiet")
    AddTooltip(quickFitButton, "Fit to chat", "Set a chat-friendly 64x64 at 100% zoom with no offset.")
    quickFitButton:SetPoint("TOPLEFT", R.frame, "TOPLEFT", 518, -322)
    quickFitButton:SetScript("OnClick", FitAssetToChat)
    nudgeButtons[#nudgeButtons + 1] = quickFitButton

    R.canvasFrame = CreateFrame("Frame", nil, R.frame, "BackdropTemplate")
    RaiseFrameAboveChrome(R.canvasFrame, R.frame, 35)
    R.canvasFrame:SetPoint("TOPLEFT", R.frame, "TOPLEFT", 34, -430)
    R.canvasFrame:SetSize(76, 56)
    AddSoftShadow(R.canvasFrame, 3, 0.2)
    R.canvasFrame:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Buttons\\WHITE8X8",
        edgeSize = 1,
        insets = { left = 1, right = 1, top = 1, bottom = 1 },
    })
    R.canvasFrame:SetBackdropColor(UI.field.r, UI.field.g, UI.field.b, 0.92)
    R.canvasFrame:SetBackdropBorderColor(UI.borderSoft.r, UI.borderSoft.g, UI.borderSoft.b, UI.borderSoft.a)
    R.canvasFrame:EnableMouse(true)
    AddTooltip(R.canvasFrame, "Live asset", "Drag to reposition offsets.")
    R.canvasFrame:SetScript("OnMouseDown", function(_, button)
        if button == "LeftButton" then
            StartCanvasDrag()
        end
    end)
    R.canvasFrame:SetScript("OnMouseUp", function()
        EndCanvasDrag()
    end)
    R.canvasFrame:SetScript("OnHide", function()
        EndCanvasDrag()
    end)

    R.canvasGlow = R.canvasFrame:CreateTexture(nil, "BORDER")
    R.canvasGlow:SetPoint("TOPLEFT", R.canvasFrame, "TOPLEFT", 5, -5)
    R.canvasGlow:SetPoint("BOTTOMRIGHT", R.canvasFrame, "BOTTOMRIGHT", -5, 5)
    R.canvasGlow:SetColorTexture(UI.accent3.r, UI.accent3.g, UI.accent3.b, 0.08)

    R.canvasBottomShade = R.canvasFrame:CreateTexture(nil, "BORDER")
    R.canvasBottomShade:SetPoint("BOTTOMLEFT", R.canvasFrame, "BOTTOMLEFT", 6, 6)
    R.canvasBottomShade:SetPoint("BOTTOMRIGHT", R.canvasFrame, "BOTTOMRIGHT", -6, 6)
    R.canvasBottomShade:SetHeight(16)
    R.canvasBottomShade:SetColorTexture(0, 0, 0, 0.18)

    R.canvasTopStrip = R.canvasFrame:CreateTexture(nil, "ARTWORK")
    R.canvasTopStrip:SetPoint("TOPLEFT", R.canvasFrame, "TOPLEFT", 6, -5)
    R.canvasTopStrip:SetPoint("TOPRIGHT", R.canvasFrame, "TOPRIGHT", -6, -5)
    R.canvasTopStrip:SetHeight(13)
    R.canvasTopStrip:SetColorTexture(0.025, 0.027, 0.036, 0.86)

    R.canvasStateDot = R.canvasFrame:CreateTexture(nil, "OVERLAY")
    R.canvasStateDot:SetPoint("TOPLEFT", R.canvasFrame, "TOPLEFT", 10, -8)
    R.canvasStateDot:SetSize(6, 6)
    R.canvasStateDot:SetColorTexture(UI.accent3.r, UI.accent3.g, UI.accent3.b, 0.9)

    R.canvasAccentRail = R.canvasFrame:CreateTexture(nil, "ARTWORK")
    R.canvasAccentRail:SetPoint("TOPRIGHT", R.canvasFrame, "TOPRIGHT", -5, -8)
    R.canvasAccentRail:SetPoint("BOTTOMRIGHT", R.canvasFrame, "BOTTOMRIGHT", -5, 8)
    R.canvasAccentRail:SetWidth(2)
    R.canvasAccentRail:SetColorTexture(UI.accent3.r, UI.accent3.g, UI.accent3.b, 0.42)

    R.canvasBottomMeterBg = R.canvasFrame:CreateTexture(nil, "BORDER")
    R.canvasBottomMeterBg:SetPoint("BOTTOMLEFT", R.canvasFrame, "BOTTOMLEFT", 16, 7)
    R.canvasBottomMeterBg:SetSize(42, 2)
    R.canvasBottomMeterBg:SetColorTexture(UI.borderSoft.r, UI.borderSoft.g, UI.borderSoft.b, 0.22)

    R.canvasBottomMeter = R.canvasFrame:CreateTexture(nil, "ARTWORK")
    R.canvasBottomMeter:SetPoint("LEFT", R.canvasBottomMeterBg, "LEFT", 0, 0)
    R.canvasBottomMeter:SetSize(24, 2)
    R.canvasBottomMeter:SetColorTexture(UI.accent3.r, UI.accent3.g, UI.accent3.b, 0.62)

    R.canvasCropBorder = R.canvasFrame:CreateTexture(nil, "OVERLAY")
    R.canvasCropBorder:SetColorTexture(UI.accent3.r, UI.accent3.g, UI.accent3.b, 0.22)
    R.canvasCropBorder:Hide()

    for row = 0, 3 do
        for col = 0, 3 do
            checker = R.canvasFrame:CreateTexture(nil, "BACKGROUND")
            checker:SetPoint("TOPLEFT", R.canvasFrame, "TOPLEFT", 6 + col * 16, -5 - row * 12)
            checker:SetSize(16, 12)
            if (row + col) % 2 == 0 then
                checker:SetColorTexture(0.095, 0.101, 0.125, 0.9)
            else
                checker:SetColorTexture(0.052, 0.056, 0.073, 0.9)
            end
        end
    end

    R.canvasTexture = R.canvasFrame:CreateTexture(nil, "ARTWORK")
    R.canvasTexture:SetPoint("CENTER")
    R.canvasTexture:SetSize(46, 46)

    R.canvasRulerTicks = {}
    for index = 1, 5 do
        topTick = R.canvasFrame:CreateTexture(nil, "ARTWORK")
        topTick:SetPoint("TOPLEFT", R.canvasFrame, "TOPLEFT", 12 + (index - 1) * 11, -4)
        topTick:SetSize(index == 1 and 1 or 2, index == 1 and 8 or 5)
        R.canvasRulerTicks[#R.canvasRulerTicks + 1] = topTick

        leftTick = R.canvasFrame:CreateTexture(nil, "ARTWORK")
        leftTick:SetPoint("TOPLEFT", R.canvasFrame, "TOPLEFT", 4, -10 - (index - 1) * 8)
        leftTick:SetSize(index == 1 and 8 or 5, index == 1 and 1 or 2)
        R.canvasRulerTicks[#R.canvasRulerTicks + 1] = leftTick
    end

    R.canvasGuideLines = {}
    for index = 1, 4 do
        R.canvasGuideLines[index] = R.canvasFrame:CreateTexture(nil, "OVERLAY")
        R.canvasGuideLines[index]:Hide()
    end

    R.canvasCenterX = R.canvasFrame:CreateTexture(nil, "OVERLAY")
    R.canvasCenterX:Hide()
    R.canvasCenterY = R.canvasFrame:CreateTexture(nil, "OVERLAY")
    R.canvasCenterY:Hide()

    R.canvasHandleTL = R.canvasFrame:CreateTexture(nil, "OVERLAY")
    R.canvasHandleTL:SetSize(6, 6)
    R.canvasHandleTL:SetColorTexture(UI.accent3.r, UI.accent3.g, UI.accent3.b, 0.92)
    R.canvasHandleTL:Hide()

    R.canvasHandleTR = R.canvasFrame:CreateTexture(nil, "OVERLAY")
    R.canvasHandleTR:SetSize(6, 6)
    R.canvasHandleTR:SetColorTexture(UI.accent3.r, UI.accent3.g, UI.accent3.b, 0.92)
    R.canvasHandleTR:Hide()

    R.canvasHandleBL = R.canvasFrame:CreateTexture(nil, "OVERLAY")
    R.canvasHandleBL:SetSize(6, 6)
    R.canvasHandleBL:SetColorTexture(UI.accent3.r, UI.accent3.g, UI.accent3.b, 0.92)
    R.canvasHandleBL:Hide()

    R.canvasHandleBR = R.canvasFrame:CreateTexture(nil, "OVERLAY")
    R.canvasHandleBR:SetSize(6, 6)
    R.canvasHandleBR:SetColorTexture(UI.accent3.r, UI.accent3.g, UI.accent3.b, 0.92)
    R.canvasHandleBR:Hide()

    R.canvasMetaText = R.canvasFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    R.canvasMetaText:SetPoint("BOTTOM", R.canvasFrame, "BOTTOM", 0, 4)
    R.canvasMetaText:SetWidth(62)
    R.canvasMetaText:SetJustifyH("CENTER")

    R.canvasTransformText = R.canvasFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    R.canvasTransformText:SetPoint("TOPRIGHT", R.canvasFrame, "TOPRIGHT", -7, -5)
    R.canvasTransformText:SetWidth(36)
    R.canvasTransformText:SetJustifyH("RIGHT")

    R.canvasOffsetText = R.canvasFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    R.canvasOffsetText:SetPoint("TOPLEFT", R.canvasFrame, "TOPLEFT", 8, -17)
    R.canvasOffsetText:SetWidth(48)
    R.canvasOffsetText:SetJustifyH("LEFT")
    R.canvasFrame:Hide()

    R.previewFrame = CreateFrame("Frame", nil, R.frame, "BackdropTemplate")
    RaiseFrameAboveChrome(R.previewFrame, R.frame, 5)
    R.previewFrame:SetPoint("TOPLEFT", R.frame, "TOPLEFT", 34, -430)
    R.previewFrame:SetSize(792, 72)
    R.previewFrame:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Buttons\\WHITE8X8",
        edgeSize = 1,
        insets = { left = 1, right = 1, top = 1, bottom = 1 },
    })
    R.previewFrame:SetBackdropColor(0, 0, 0, 0.55)
    R.previewFrame:SetBackdropBorderColor(UI.borderSoft.r, UI.borderSoft.g, UI.borderSoft.b, UI.borderSoft.a)
    R.previewFrame:EnableMouse(true)
    if R.previewFrame.EnableMouseWheel then
        R.previewFrame:EnableMouseWheel(true)
    end
    AddTooltip(R.previewFrame, "Preview", "This is how the message will look in chat. Click an icon to edit it, drag to move it, scroll to zoom.")
    R.previewFrame:SetScript("OnMouseDown", function(_, button)
        if button == "LeftButton" then
            StartPreviewDrag()
        end
    end)
    R.previewFrame:SetScript("OnMouseUp", function()
        EndCanvasDrag()
    end)
    R.previewFrame:SetScript("OnHide", function()
        EndCanvasDrag()
    end)
    R.previewFrame:SetScript("OnMouseWheel", HandlePreviewMouseWheel)

    R.previewRouteText = R.previewFrame:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    R.previewRouteText:SetPoint("TOPLEFT", R.previewFrame, "TOPLEFT", 14, -8)
    R.previewRouteText:SetPoint("RIGHT", R.previewFrame, "RIGHT", -14, 0)
    R.previewRouteText:SetJustifyH("LEFT")
    R.previewRouteText:SetTextColor(UI.muted.r, UI.muted.g, UI.muted.b, 0.92)

    R.previewRule = R.previewFrame:CreateTexture(nil, "ARTWORK")
    R.previewRule:SetPoint("TOPLEFT", R.previewFrame, "TOPLEFT", 14, -24)
    R.previewRule:SetPoint("TOPRIGHT", R.previewFrame, "TOPRIGHT", -14, -24)
    R.previewRule:SetHeight(1)
    R.previewRule:SetColorTexture(UI.divider.r, UI.divider.g, UI.divider.b, UI.divider.a)

    R.previewText = R.previewFrame:CreateFontString(nil, "ARTWORK", "ChatFontNormal")
    R.previewText:SetPoint("LEFT", R.previewFrame, "LEFT", 18, -8)
    R.previewText:SetPoint("RIGHT", R.previewFrame, "RIGHT", -18, -8)
    R.previewText:SetJustifyH("LEFT")
    R.previewText:SetJustifyV("MIDDLE")
    if R.previewText.SetWordWrap then
        R.previewText:SetWordWrap(false)
    end

    R.previewRawText = R.previewFrame:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    R.previewRawText:SetPoint("BOTTOMLEFT", R.previewFrame, "BOTTOMLEFT", 14, 7)
    R.previewRawText:SetPoint("RIGHT", R.previewFrame, "RIGHT", -12, 0)
    R.previewRawText:SetJustifyH("LEFT")
    R.previewRawText:SetTextColor(UI.muted.r, UI.muted.g, UI.muted.b, 0.58)
    if R.previewRawText.SetWordWrap then
        R.previewRawText:SetWordWrap(false)
    end
    R.previewRawText:Hide()

    CreateAssetSlots(R.frame)

    R.slotHintText = R.frame:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    R.slotHintText:SetPoint("TOPLEFT", R.frame, "TOPLEFT", 200, -574)
    R.slotHintText:SetWidth(240)
    R.slotHintText:SetJustifyH("LEFT")
    R.slotHintText:SetText("Click a slot above to edit that image.")
    R.slotHintText:SetTextColor(UI.muted.r, UI.muted.g, UI.muted.b, 0.85)

    R.duplicateLayerButton = MakeButton(R.frame, "Duplicate", 96, 24)
    RaiseFrameAboveChrome(R.duplicateLayerButton, R.frame, 70)
    StyleButton(R.duplicateLayerButton, "quiet")
    AddTooltip(R.duplicateLayerButton, "Duplicate image", "Copy the selected image into the next free slot.")
    R.duplicateLayerButton:SetPoint("TOPLEFT", R.frame, "TOPLEFT", 470, -572)
    R.duplicateLayerButton:SetScript("OnClick", DuplicateSelectedAsset)

    R.deleteLayerButton = MakeButton(R.frame, "Remove", 82, 24)
    RaiseFrameAboveChrome(R.deleteLayerButton, R.frame, 70)
    StyleButton(R.deleteLayerButton, "quiet")
    AddTooltip(R.deleteLayerButton, "Remove image", "Take the selected image out of the message.")
    R.deleteLayerButton:SetPoint("LEFT", R.duplicateLayerButton, "RIGHT", 10, 0)
    R.deleteLayerButton:SetScript("OnClick", DeleteSelectedAsset)

    R.savedMessageDropdown = CreateSavedMessageDropdown(R.frame)
    R.savedMessageDropdown:SetPoint("TOPLEFT", R.frame, "TOPLEFT", 700, -572)
    R.savedManagerPanel = CreateSavedManagerPanel(R.frame)
    R.customSenderPanel = CreateCustomSenderPanel(R.frame)

    -- Icons toolbar: category tabs on the left, save/remove and paging on the right.
    R.pickerControls = {}
    pickerModeButtons = {}

    pickerModeButtonSpecs = {
        { mode = "all", text = "All", x = 34, w = 44, title = "All icons", body = "Show your saved icons plus every group." },
        { mode = "classes", text = "Classes", x = 82, w = 66, title = "Class icons", body = "Class and specialisation icons." },
        { mode = "markers", text = "Markers", x = 152, w = 66, title = "Marker icons", body = "Raid target markers such as skull and star." },
        { mode = "shapes", text = "Shapes", x = 222, w = 62, title = "Shape icons", body = "Simple glyphs, rings, runes, and coins." },
        { mode = "animals", text = "Animals", x = 288, w = 68, title = "Animal icons", body = "Pets, beasts, mounts, and other animals." },
        { mode = "other", text = "Other", x = 360, w = 56, title = "Other icons", body = "Your saved icons plus everything else." },
    }
    for _, modeSpec in ipairs(pickerModeButtonSpecs) do
        modeButton = MakeButton(R.frame, modeSpec.text, modeSpec.w, 24)
        StyleButton(modeButton, "quiet")
        AddTooltip(modeButton, modeSpec.title, modeSpec.body)
        modeButton:SetPoint("TOPLEFT", R.frame, "TOPLEFT", modeSpec.x, -666)
        modeButton:SetScript("OnClick", function(self)
            SetPickerMode(self.pickerMode)
        end)
        modeButton.pickerMode = modeSpec.mode
        pickerModeButtons[modeSpec.mode] = modeButton
        R.pickerControls[#R.pickerControls + 1] = modeButton
    end

    saveIconButton = MakeButton(R.frame, "Save Icon", 76, 24)
    StyleButton(saveIconButton, "quiet")
    AddTooltip(saveIconButton, "Save icon", "Keep the current icon at the front of the grid so it is easy to find again.")
    saveIconButton:SetPoint("TOPLEFT", R.frame, "TOPLEFT", 448, -666)
    saveIconButton:SetScript("OnClick", AddCustomIcon)
    R.pickerControls[#R.pickerControls + 1] = saveIconButton

    removeIconButton = MakeButton(R.frame, "Forget Icon", 84, 24)
    StyleButton(removeIconButton, "quiet")
    AddTooltip(removeIconButton, "Forget icon", "Remove the current icon from your saved icons.")
    removeIconButton:SetPoint("TOPLEFT", R.frame, "TOPLEFT", 530, -666)
    removeIconButton:SetScript("OnClick", RemoveCustomIcon)
    R.pickerControls[#R.pickerControls + 1] = removeIconButton

    CreateResultGrid(R.frame)

    R.previousPageButton = MakeButton(R.frame, "<", 30, 24)
    StyleButton(R.previousPageButton, "quiet")
    AddTooltip(R.previousPageButton, "Previous page", "Show the previous page of icons.")
    R.previousPageButton:SetPoint("TOPLEFT", R.frame, "TOPLEFT", 700, -666)
    R.previousPageButton:SetScript("OnClick", function()
        if searchPage > 1 then
            searchPage = searchPage - 1
            UpdateSearchResults()
        end
    end)
    R.pickerControls[#R.pickerControls + 1] = R.previousPageButton

    R.searchPageChip = MakeInfoChip(R.frame, 56, 24)
    R.searchPageChip:SetPoint("LEFT", R.previousPageButton, "RIGHT", 6, 0)
    AddTooltip(R.searchPageChip, "Page", "Which page of icons you are on.")
    R.searchPageText = R.searchPageChip.text
    R.searchPageText:SetJustifyH("CENTER")
    R.pickerControls[#R.pickerControls + 1] = R.searchPageChip

    R.nextPageButton = MakeButton(R.frame, ">", 30, 24)
    StyleButton(R.nextPageButton, "quiet")
    AddTooltip(R.nextPageButton, "Next page", "Show the next page of icons.")
    R.nextPageButton:SetPoint("LEFT", R.searchPageChip, "RIGHT", 6, 0)
    R.nextPageButton:SetScript("OnClick", function()
        maxPage = math.max(1, math.ceil(#searchResults / #resultButtons))
        if searchPage < maxPage then
            searchPage = searchPage + 1
            UpdateSearchResults()
        end
    end)
    R.pickerControls[#R.pickerControls + 1] = R.nextPageButton

    -- Footer: what just happened on the left, the one primary action on the right.
    R.footerRule = R.frame:CreateTexture(nil, "ARTWORK")
    R.footerRule:SetPoint("BOTTOMLEFT", R.frame, "BOTTOMLEFT", 18, 52)
    R.footerRule:SetPoint("BOTTOMRIGHT", R.frame, "BOTTOMRIGHT", -18, 52)
    R.footerRule:SetHeight(1)
    R.footerRule:SetColorTexture(UI.divider.r, UI.divider.g, UI.divider.b, UI.divider.a)

    R.statusText = R.frame:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    R.statusText:SetPoint("BOTTOMLEFT", R.frame, "BOTTOMLEFT", 22, 26)
    R.statusText:SetWidth(560)
    R.statusText:SetJustifyH("LEFT")
    R.statusText:SetTextColor(UI.muted.r, UI.muted.g, UI.muted.b, UI.muted.a)

    R.payloadHudChip = MakeInfoChip(R.frame, 108, 24)
    R.payloadHudChip:SetPoint("BOTTOMRIGHT", R.frame, "BOTTOMRIGHT", -128, 20)

    R.sendButton = MakeButton(R.frame, "Send", 96, 28)
    StyleButton(R.sendButton, "primary")
    R.sendButton:SetPoint("BOTTOMRIGHT", R.frame, "BOTTOMRIGHT", -22, 18)
    R.sendButton:SetScript("OnClick", SendMessage)
    R.sendButton:HookScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(self.tooltipTitle or "Send")
        GameTooltip:AddLine(self.tooltipBody or "Send the current image message.", 0.8, 0.8, 0.8, true)
        GameTooltip:Show()
    end)
    R.sendButton:HookScript("OnLeave", function()
        GameTooltip:Hide()
    end)

    SetStatus("Ready. Pick an icon, then Add Image and Send.", 0.35, 1, 0.35)
    RefreshDropdown()
    RefreshPocTypeDropdown()
    RefreshPreview()
    UpdateAssetButtons()
    UpdateSearchResults()
end

function ToggleUI()
    CreateUI()
    if R.frame:IsShown() then
        R.frame:Hide()
    else
        R.frame:Show()
        RefreshDropdown()
        RefreshPocTypeDropdown()
        RefreshPreview()
        UpdateAssetButtons()
        UpdateSearchResults()
    end
end

function RegisterAddonMessagePrefixes()
    if C_ChatInfo and C_ChatInfo.RegisterAddonMessagePrefix then
        C_ChatInfo.RegisterAddonMessagePrefix(PREFIX)
        for _, sender in ipairs(ImgSenderDB.customSenders or {}) do
            if sender.prefix and sender.prefix ~= "" then
                C_ChatInfo.RegisterAddonMessagePrefix(sender.prefix)
            end
        end
    end
end

eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("ADDON_LOADED")
eventFrame:RegisterEvent("PLAYER_LOGIN")
eventFrame:SetScript("OnEvent", function(_, event, arg1, arg2, arg3, arg4)
    if event == "ADDON_LOADED" and arg1 == ADDON_NAME then
        EnsureDB()
    elseif event == "PLAYER_LOGIN" then
        EnsureDB()
        RegisterAddonMessagePrefixes()
        Print("loaded. Type /img to open.")
    end
end)

SLASH_IMGSENDER1 = "/img"
SlashCmdList.IMGSENDER = function(message)
    message = strtrim(message or "")
    if message == "send" then
        EnsureDB()
        CreateUI()
        SendMessage()
    else
        EnsureDB()
        ToggleUI()
    end
end

