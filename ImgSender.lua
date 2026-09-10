local ADDON_NAME = ...
local PREFIX = "EXRTADD"
local MAX_MESSAGE_IMAGES = 3
local MAX_CUSTOM_ICONS = 48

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
    -- The thirteen class icons, then the specialisations. These are the
    -- client's own ClassIcon_* textures: six of them used to be an ability icon
    -- that merely reminded somebody of the class, so the Classes tab showed a
    -- cat for druid, Bloodlust for shaman, and Stealth for rogue.
    { name = "Class Warrior", path = 626008, group = "classes" },
    { name = "Class Paladin", path = 626003, group = "classes" },
    { name = "Class Hunter", path = 626000, group = "classes" },
    { name = "Class Rogue", path = 626005, group = "classes" },
    { name = "Class Priest", path = 626004, group = "classes" },
    { name = "Class Death Knight", path = 625998, group = "classes" },
    { name = "Class Shaman", path = 626006, group = "classes" },
    { name = "Class Mage", path = 626001, group = "classes" },
    { name = "Class Warlock", path = 626007, group = "classes" },
    { name = "Class Monk", path = 626002, group = "classes" },
    { name = "Class Druid", path = 625999, group = "classes" },
    { name = "Class Demon Hunter", path = 1260827, group = "classes" },
    { name = "Class Evoker", path = 4574311, group = "classes" },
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
    { name = "Question Mark", path = 134400 },
    { name = "Rune", path = 252269 },
    { name = "Coin", path = 133785 },
    { name = "Ring", path = 133346 },
    { name = "Amulet", path = 133279 },
    { name = "Necklace", path = 133309 },
    { name = "Glyph", path = 5926319 },
    { name = "Void Core", path = 7658125 },
    -- Animals: the hunter pet families first, because thirty creatures drawn
    -- for one purpose look like a set, and companions after them. Every file ID
    -- here was read out of IconCatalog.lua rather than remembered.
    { name = "Bat", path = 132182, group = "animals" },
    { name = "Bear", path = 132183, group = "animals" },
    { name = "Boar", path = 132184, group = "animals" },
    { name = "Cat", path = 132185, group = "animals" },
    { name = "Chimaera", path = 236190, group = "animals" },
    { name = "Core Hound", path = 236191, group = "animals" },
    { name = "Crab", path = 132186, group = "animals" },
    { name = "Crocolisk", path = 132187, group = "animals" },
    { name = "Devilsaur", path = 236192, group = "animals" },
    { name = "Dragonhawk", path = 132188, group = "animals" },
    { name = "Gorilla", path = 132189, group = "animals" },
    { name = "Hyena", path = 132190, group = "animals" },
    { name = "Moth", path = 236193, group = "animals" },
    { name = "Nether Ray", path = 132191, group = "animals" },
    { name = "Owl", path = 132192, group = "animals" },
    { name = "Raptor", path = 132193, group = "animals" },
    { name = "Ravager", path = 132194, group = "animals" },
    { name = "Rhino", path = 236194, group = "animals" },
    { name = "Scorpid", path = 132195, group = "animals" },
    { name = "Silithid", path = 236195, group = "animals" },
    { name = "Spider", path = 132196, group = "animals" },
    { name = "Sporebat", path = 132197, group = "animals" },
    { name = "Tallstrider", path = 132198, group = "animals" },
    { name = "Turtle", path = 132199, group = "animals" },
    { name = "Vulture", path = 132200, group = "animals" },
    { name = "Warp Stalker", path = 132201, group = "animals" },
    { name = "Wasp", path = 236196, group = "animals" },
    { name = "Wind Serpent", path = 132202, group = "animals" },
    { name = "Wolf", path = 132203, group = "animals" },
    { name = "Worm", path = 236197, group = "animals" },
    { name = "Bear Cub", path = 446127, group = "animals" },
    { name = "Butterfly", path = 2029341, group = "animals" },
    { name = "Deer Fawn", path = 1383844, group = "animals" },
    { name = "Eagle", path = 7651623, group = "animals" },
    { name = "Fish", path = 133890, group = "animals" },
    { name = "Fox Kit", path = 3072467, group = "animals" },
    { name = "Kitten", path = 656578, group = "animals" },
    { name = "Maggot", path = 648918, group = "animals" },
    { name = "Mana Wyrm", path = 7301942, group = "animals" },
    { name = "Monkey", path = 877482, group = "animals" },
    { name = "Mouse", path = 647701, group = "animals" },
    { name = "Otter", path = 645906, group = "animals" },
    { name = "Penguin", path = 655866, group = "animals" },
    { name = "Pig", path = 1721030, group = "animals" },
    { name = "Piglet", path = 1721029, group = "animals" },
    { name = "Rabbit", path = 254857, group = "animals" },
    { name = "Raccoon", path = 646059, group = "animals" },
    { name = "Toad", path = 804969, group = "animals" },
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
    -- Landscape 16:9. The composer keeps a fixed-width column on the left; the
    -- icon picker takes the rest and absorbs every pixel the user resizes into.
    frameWidth = 1280,
    frameHeight = 720,
    minFrameWidth = 1240,
    minFrameHeight = 720,
    maxFrameWidth = 2560,
    maxFrameHeight = 1600,
    edgePad = 18,
    sectionPad = 16,
    columnLeft = 18,
    columnLeftWidth = 760,
    columnRight = 794,
    contentTop = -60,
    contentBottomInset = 60,
    panel = { r = 0.025, g = 0.027, b = 0.031, a = 0.97 },
    panelSoft = { r = 0.040, g = 0.043, b = 0.049, a = 0.96 },
    panelRaised = { r = 0.070, g = 0.075, b = 0.084, a = 0.98 },
    panelGlass = { r = 0.038, g = 0.041, b = 0.047, a = 0.94 },
    panelDeep = { r = 0.012, g = 0.014, b = 0.018, a = 0.98 },
    field = { r = 0.014, g = 0.016, b = 0.020, a = 0.98 },
    border = { r = 0.210, g = 0.220, b = 0.240, a = 0.95 },
    borderSoft = { r = 0.125, g = 0.135, b = 0.155, a = 0.9 },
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
    muted = { r = 0.650, g = 0.675, b = 0.720, a = 1 },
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
local resultButtons = {}
local searchResults = {}
local searchPage = 1
local pickerMode = "all"
local pickerModeButtons = {}
local pickerSelectionSuppressed = false
local pickerQuery = ""
local pickerQueryPending
local pickerQueryTimerActive = false
local pickerResultsDirty = true
local iconKeyCache = {}
local catalogNames = {}
local catalogSearch = {}
local catalogIds = {}
local catalogCount = 0
local catalogState = "idle"
local catalogChunkIndex = 0
local catalogClientIDs
local catalogClaimed
local catalogTicker
local catalogProgressPercent = -1
local pickerSearchTextCache = {}
local pickerSeen = {}
local pickerSeenGeneration = 0
local pickerRankBuckets = { {}, {}, {}, {} }
local pickerRankCounts = { 0, 0, 0, 0 }
local pickerRenderedMode
local pickerRenderedPage
local pickerRenderedCapacity
local pickerRenderedSelectionKey
local pickerRenderedSelectionSuppressed
local CLIENT_ICON_ENUMERATOR_NAMES = {
    "GetMacroIcons",
    "GetMacroItemIcons",
    "GetLooseMacroIcons",
    "GetLooseMacroItemIcons",
}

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
    local function copyDefault(value)
        local result
        if type(value) ~= "table" then
            return value
        end
        result = {}
        for tableKey, tableValue in pairs(value) do
            result[tableKey] = copyDefault(tableValue)
        end
        return result
    end

    local db = {}
    for key, value in pairs(DEFAULTS) do
        db[key] = copyDefault(value)
    end
    return db
end

function EnsureDB()
    if type(ImgSenderDB) ~= "table" then
        ImgSenderDB = CopyDefaults()
    end

    local hadIconWidth = ImgSenderDB.iconWidth ~= nil
    local hadIconHeight = ImgSenderDB.iconHeight ~= nil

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

    local cleanIcons = {}
    local seenIcons = {}
    for _, savedIcon in ipairs(ImgSenderDB.icons) do
        local iconValue
        local iconKey
        local numericIcon = type(savedIcon) == "number"
            or (type(savedIcon) == "string" and string.match(savedIcon, "^%s*%-?%d+%s*$") ~= nil)
        if ((type(savedIcon) == "string" and strtrim(savedIcon) ~= "") or type(savedIcon) == "number")
            and (not numericIcon or (savedIcon == savedIcon and tonumber(savedIcon) > 0 and tonumber(savedIcon) ~= math.huge)) then
            iconValue = GetCompactTextureValue(savedIcon)
            if type(iconValue) == "number" and (iconValue ~= iconValue or iconValue <= 0 or iconValue == math.huge) then
                iconValue = nil
            end
            iconKey = Normalize(iconValue)
            if iconValue and iconKey ~= "" and not seenIcons[iconKey] then
                seenIcons[iconKey] = true
                cleanIcons[#cleanIcons + 1] = iconValue
                if #cleanIcons >= MAX_CUSTOM_ICONS then
                    break
                end
            end
        end
    end
    ImgSenderDB.icons = cleanIcons

    if type(ImgSenderDB.assets) ~= "table" then
        ImgSenderDB.assets = {}
    end

    for assetIndex = #ImgSenderDB.assets, 1, -1 do
        if type(ImgSenderDB.assets[assetIndex]) ~= "table" then
            table.remove(ImgSenderDB.assets, assetIndex)
        end
    end

    if type(ImgSenderDB.savedMessages) ~= "table" then
        ImgSenderDB.savedMessages = {}
    end

    if type(ImgSenderDB.customSenders) ~= "table" then
        ImgSenderDB.customSenders = {}
    end

    local usedSenderKeys = {}
    local senderIndex = 1
    while senderIndex <= #ImgSenderDB.customSenders do
        local index = senderIndex
        local sender = ImgSenderDB.customSenders[index]
        if type(sender) ~= "table" then
            table.remove(ImgSenderDB.customSenders, index)
        else
            sender.key = strtrim(tostring(sender.key or ("custom_" .. index)))
            sender.label = strtrim(tostring(sender.label or "Custom sender " .. index))
            sender.prefix = strtrim(tostring(sender.prefix or ""))
            sender.template = string.sub(tostring(sender.template or ""), 1, 255)
            if sender.key == "" or sender.label == "" or sender.prefix == ""
                or #sender.prefix > 16 or not string.match(sender.prefix, "^[A-Za-z0-9_%-]+$")
                or not string.find(sender.template, "{{image}}", 1, true) then
                table.remove(ImgSenderDB.customSenders, index)
            else
                local keyBase = sender.key
                local key = keyBase
                local suffix = 2
                while usedSenderKeys[key] do
                    key = keyBase .. "_" .. suffix
                    suffix = suffix + 1
                end
                sender.key = key
                usedSenderKeys[key] = true
                sender.transport = "template"
                senderIndex = senderIndex + 1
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

    for assetIndex, asset in ipairs(ImgSenderDB.assets) do
        ImgSenderDB.assets[assetIndex] = CopyAsset(asset)
    end

    SaveDraftAsset(NormalizeAsset(ImgSenderDB))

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
        or mode == "animals"
end

function GetPickerGroupLabel(group)
    if group == "classes" then
        return "Classes"
    elseif group == "markers" then
        return "Markers"
    elseif group == "animals" then
        return "Animals"
    elseif group == "catalog" then
        return "Game icon"
    elseif group == "direct" then
        return "Typed icon"
    end
    return "All"
end

-- A curated tab shows what the library says belongs in it, and nothing else.
--
-- This used to guess from the icon's name, and the guesses are worth writing
-- down because every one of them was on screen: "moon" put a Silvermoon tabard
-- and a Darkmoon inscription in with the eight raid markers, "cat" put a
-- Cataclysm offhand in Animals along with a fishing coin ("fish") and three
-- mounts ("mount"), and "class " and "core" and "ring" swept up whatever was
-- left. A tab called Markers containing 10 icons, 2 of which are markers, is
-- worse than no tab at all -- and the guessing was never needed, because the
-- library states the group for everything a tab is meant to show.
--
-- Anything with no group is All-only: still in the grid, still searchable, just
-- not claimed by a tab it does not belong to.
function GetIconGroup(icon)
    group = icon and icon.group
    if IsValidPickerMode(group) and group ~= "all" then
        return group
    end
    return nil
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
    local definitions = {}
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
    local loader = C_AddOns and C_AddOns.LoadAddOn or LoadAddOn
    if type(loader) ~= "function" then
        return false, "LoadAddOn unavailable"
    end
    local ok, loaded, reason = pcall(loader, addonName)
    if ok and (loaded == true or loaded == 1) then
        return true
    end
    if ok and C_AddOns and C_AddOns.IsAddOnLoaded and C_AddOns.IsAddOnLoaded(addonName) then
        return true
    end
    return false, tostring(reason or loaded or "not loaded")
end

function GetLibStubLibrary(name)
    if type(LibStub) ~= "function" and type(LibStub) ~= "table" then
        return nil, "LibStub unavailable"
    end
    local ok, lib = pcall(function()
        if type(LibStub) == "table" and type(LibStub.GetLibrary) == "function" then
            return LibStub:GetLibrary(name, true)
        end
        return LibStub(name, true)
    end)
    if ok and lib then
        return lib
    end
    return nil, tostring(lib or "not found")
end

function GetAceCommLibrary(addonName)
    if addonName then
        TryLoadAddonCompat(addonName)
    end
    local aceComm, err = GetLibStubLibrary("AceComm-3.0")
    if not aceComm or type(aceComm.SendCommMessage) ~= "function" then
        return nil, "AceComm-3.0 unavailable: " .. tostring(err)
    end
    return aceComm
end

function GetCommCodecLibs(addonName)
    if addonName then
        TryLoadAddonCompat(addonName)
    end
    local aceComm, aceErr = GetAceCommLibrary()
    if not aceComm then
        return nil, aceErr
    end
    local deflate, deflateErr = GetLibStubLibrary("LibDeflate")
    if not deflate or type(deflate.CompressDeflate) ~= "function" or type(deflate.EncodeForWoWAddonChannel) ~= "function" then
        return nil, "LibDeflate unavailable: " .. tostring(deflateErr)
    end
    local serializer, serializerErr = GetLibStubLibrary("LibSerialize")
    if not serializer or type(serializer.Serialize) ~= "function" then
        return nil, "LibSerialize unavailable: " .. tostring(serializerErr)
    end
    return aceComm, nil, deflate, serializer
end

function ClampIconSize(value)
    value = tonumber(value) or DEFAULTS.iconWidth
    if value ~= value then value = DEFAULTS.iconWidth end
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
    if value ~= value then value = 0 end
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
    if value ~= value then value = 255 end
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
    if value ~= value then value = DEFAULTS.iconZoom end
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

    local cropWidth = width * 100 / zoom
    local cropHeight = height * 100 / zoom
    local left = (width - cropWidth) / 2
    local right = left + cropWidth
    local top = (height - cropHeight) / 2
    local bottom = top + cropHeight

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
        local normalizedIcon = icon:lower()
        local fileDataID = normalizedIcon:match("^%s*filedata%s+id%s*:?%s*(%d+)%s*$")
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

    R.textureIDCache = R.textureIDCache or {}
    local cached = R.textureIDCache[icon]
    if cached ~= nil then
        return cached or icon
    end
    local candidates = {
        icon,
        icon:gsub("\\", "/"),
        (icon:gsub("/", "\\")),
    }

    for _, candidate in ipairs(candidates) do
        local ok, fileDataID = pcall(GetFileIDFromPath, candidate)
        if ok and type(fileDataID) == "number" and fileDataID > 0 then
            R.textureIDCache[icon] = fileDataID
            return fileDataID
        end
    end

    R.textureIDCache[icon] = false
    return icon
end

function NormalizeAsset(asset)
    local iconValue
    local numericIcon
    local width
    local height
    local zoom
    local transform
    local left
    local right
    local top
    local bottom

    if type(asset) ~= "table" then
        asset = {}
    end
    iconValue = asset.icon
    if type(iconValue) == "number" then
        numericIcon = iconValue
    elseif type(iconValue) == "string" then
        if strtrim(iconValue) == "" then
            iconValue = DEFAULTS.icon
        else
            numericIcon = tonumber(iconValue)
        end
    else
        iconValue = DEFAULTS.icon
    end
    if numericIcon and (numericIcon ~= numericIcon or numericIcon <= 0 or numericIcon == math.huge) then
        iconValue = DEFAULTS.icon
    end
    iconValue = GetCompactTextureValue(iconValue)
    if type(iconValue) == "number" and (iconValue ~= iconValue or iconValue <= 0 or iconValue == math.huge) then
        iconValue = DEFAULTS.icon
    elseif type(iconValue) ~= "string" and type(iconValue) ~= "number" then
        iconValue = DEFAULTS.icon
    end
    width = ClampIconSize(asset.width or asset.iconWidth or DEFAULTS.iconWidth)
    height = ClampIconSize(asset.height or asset.iconHeight or DEFAULTS.iconHeight)
    zoom = ClampZoom(asset.zoom or asset.iconZoom or DEFAULTS.iconZoom)
    transform = ClampTransform(asset.transform or asset.iconTransform or asset.rotation or asset.iconRotation or DEFAULTS.iconTransform)
    left, right, top, bottom = GetZoomCoordinates(width, height, zoom, transform)

    return {
        icon = iconValue,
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
        locked = false,
    }
end

function GetAssetFromBoxes()
    local iconText = R.iconBox and strtrim(R.iconBox:GetText() or "") or ""
    local selectedAsset = selectedAssetIndex and ImgSenderDB.assets and ImgSenderDB.assets[selectedAssetIndex]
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
        visible = selectedAsset and selectedAsset.visible ~= false,
        locked = selectedAsset and selectedAsset.locked == true,
    })
end

function SaveDraftAsset(asset)
    local normalizedAsset = NormalizeAsset(asset)
    asset = normalizedAsset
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
    local savedMessage
    local cleanAssets
    local asset
    local selectedIndex

    if type(ImgSenderDB.savedMessages) ~= "table" then
        ImgSenderDB.savedMessages = {}
    end

    for savedIndex = #ImgSenderDB.savedMessages, 1, -1 do
        savedMessage = ImgSenderDB.savedMessages[savedIndex]
        if type(savedMessage) ~= "table" then
            table.remove(ImgSenderDB.savedMessages, savedIndex)
        else
            cleanAssets = {}
            if type(savedMessage.assets) == "table" then
                for assetIndex = 1, #savedMessage.assets do
                    asset = savedMessage.assets[assetIndex]
                    if type(asset) == "table" then
                        cleanAssets[#cleanAssets + 1] = CopyAsset(asset)
                        if #cleanAssets >= MAX_MESSAGE_IMAGES then
                            break
                        end
                    end
                end
            end
            if #cleanAssets == 0 then
                cleanAssets[1] = CopyAsset(savedMessage.draft or ImgSenderDB)
            end
            savedMessage.assets = cleanAssets
            savedMessage.draft = CopyAsset(savedMessage.draft or cleanAssets[1] or ImgSenderDB)
            selectedIndex = tonumber(savedMessage.selectedAssetIndex)
            if not selectedIndex or selectedIndex ~= math.floor(selectedIndex) then
                selectedIndex = 1
            end
            savedMessage.selectedAssetIndex = selectedIndex
            if savedMessage.selectedAssetIndex < 1 or savedMessage.selectedAssetIndex > #cleanAssets then
                savedMessage.selectedAssetIndex = 1
            end
            savedMessage.sizeLocked = false
            savedMessage.name = type(savedMessage.name) == "string" and strtrim(savedMessage.name) or ""
            savedMessage.name = string.sub(savedMessage.name, 1, 48)
            if savedMessage.name == "" then
                savedMessage.name = "Saved " .. savedIndex
            end
            savedMessage.createdAt = tonumber(savedMessage.createdAt) or 0
        end
    end

    while #ImgSenderDB.savedMessages > 12 do
        table.remove(ImgSenderDB.savedMessages)
    end
end

function EncodeShareText(text)
    local value = tostring(text or "")
    return (value:gsub("([^%w%-%._~])", function(char)
        return string.format("%%%02X", string.byte(char))
    end))
end

function DecodeShareText(text)
    local value = tostring(text or "")
    local bytes = {}
    local index = 1
    while index <= #value do
        local char = string.sub(value, index, index)
        if char == "%" then
            local hex = string.sub(value, index + 1, index + 2)
            if #hex ~= 2 or not string.match(hex, "^[0-9A-Fa-f][0-9A-Fa-f]$") then
                return nil
            end
            bytes[#bytes + 1] = string.char(tonumber(hex, 16))
            index = index + 3
        else
            bytes[#bytes + 1] = char
            index = index + 1
        end
    end
    return table.concat(bytes)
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
    local normalizedAsset = NormalizeAsset(asset)
    asset = normalizedAsset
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
    local fields = {}
    local value = tostring(text or "")
    local start = 1
    local comma
    local icon
    local transform
    local number
    local numericIcon

    while true do
        comma = string.find(value, ",", start, true)
        if comma then
            fields[#fields + 1] = string.sub(value, start, comma - 1)
            start = comma + 1
        else
            fields[#fields + 1] = string.sub(value, start)
            break
        end
    end
    if #fields ~= 12 then
        return nil
    end

    icon = DecodeShareText(fields[1])
    transform = DecodeShareText(fields[7])
    if not icon or icon == "" or not transform or transform == "" then
        return nil
    end
    numericIcon = tonumber(icon)
    if numericIcon and (numericIcon ~= numericIcon or numericIcon <= 0 or numericIcon == math.huge) then
        return nil
    end
    for _, fieldIndex in ipairs({ 2, 3, 4, 5, 6, 8, 9, 10 }) do
        number = tonumber(fields[fieldIndex])
        if not number or number ~= number or number == math.huge or number == -math.huge then
            return nil
        end
    end
    if (fields[11] ~= "0" and fields[11] ~= "1" and fields[11] ~= "true" and fields[11] ~= "false")
        or (fields[12] ~= "0" and fields[12] ~= "1" and fields[12] ~= "true" and fields[12] ~= "false") then
        return nil
    end

    return NormalizeAsset({
        icon = icon,
        width = fields[2],
        height = fields[3],
        offsetX = fields[4],
        offsetY = fields[5],
        zoom = fields[6],
        transform = transform,
        red = fields[8],
        green = fields[9],
        blue = fields[10],
        visible = DecodeShareBool(fields[11], true),
        locked = DecodeShareBool(fields[12], false),
    })
end

function SerializeSavedMessage(savedMessage)
    local parts = {}
    local assets
    local normalizedMessage

    if type(savedMessage) ~= "table" then
        savedMessage = CaptureSavedMessage()
    end
    normalizedMessage = savedMessage
    assets = type(normalizedMessage.assets) == "table" and normalizedMessage.assets or {}
    parts = {
        "IMGSENDER_SAVE_V1",
        "name=" .. EncodeShareText(normalizedMessage.name or "Saved message"),
        "selected=" .. tostring(normalizedMessage.selectedAssetIndex or 1),
        "lock=" .. EncodeShareBool(false),
        "draft=" .. SerializeSharedAsset(normalizedMessage.draft or ImgSenderDB),
    }
    for index, asset in ipairs(assets) do
        if index <= MAX_MESSAGE_IMAGES then
            parts[#parts + 1] = "asset=" .. SerializeSharedAsset(asset)
        end
    end
    return table.concat(parts, "|")
end

function DeserializeSavedMessage(text)
    local message
    local parts = {}
    local part
    local key
    local value
    local fieldStart = 1
    local separator
    local nameSeen = false
    local selectedSeen = false
    local draftSeen = false
    local asset
    local selected

    if type(text) ~= "string" or text == "" or #text > 32768 then
        return nil
    end

    while true do
        separator = string.find(text, "|", fieldStart, true)
        if separator then
            parts[#parts + 1] = string.sub(text, fieldStart, separator - 1)
            fieldStart = separator + 1
        else
            parts[#parts + 1] = string.sub(text, fieldStart)
            break
        end
    end
    if parts[1] ~= "IMGSENDER_SAVE_V1" then
        return nil
    end

    message = {
        name = "Imported message",
        createdAt = time and time() or 0,
        assets = {},
        selectedAssetIndex = 1,
        sizeLocked = false,
    }

    for partIndex = 2, #parts do
        part = parts[partIndex]
        key, value = string.match(part, "^([^=]+)=(.*)$")
        if not key or value == nil then
            return nil
        elseif key == "name" then
            if nameSeen then
                return nil
            end
            nameSeen = true
            value = DecodeShareText(value)
            if value == nil then
                return nil
            end
            message.name = string.sub(strtrim(value), 1, 48)
        elseif key == "selected" then
            if selectedSeen then
                return nil
            end
            selectedSeen = true
            selected = tonumber(value)
            if not selected or selected ~= math.floor(selected) or selected < 1 or selected > MAX_MESSAGE_IMAGES then
                return nil
            end
            message.selectedAssetIndex = selected
        elseif key == "lock" then
            if value ~= "0" and value ~= "false" and value ~= "1" and value ~= "true" then
                return nil
            end
            message.sizeLocked = false
        elseif key == "draft" then
            if draftSeen then
                return nil
            end
            draftSeen = true
            message.draft = DeserializeSharedAsset(value)
            if not message.draft then
                return nil
            end
        elseif key == "asset" then
            asset = DeserializeSharedAsset(value)
            if not asset then
                return nil
            end
            if #message.assets < MAX_MESSAGE_IMAGES then
                message.assets[#message.assets + 1] = asset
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
        local name = strtrim(R.savedNameBox:GetText() or "")
        if name ~= "" then
            return string.sub(name, 1, 48)
        end
    end
    return nil
end

function CaptureSavedMessage(nameOverride)
    local message = {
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
    local name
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
    local fieldsValid
    local fieldGuidance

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
    local requestedIndex = tonumber(savedIndex)
    local savedMessage
    local loadedAssets = {}
    local loadedIndex

    EnsureDB()
    NormalizeSavedMessages()
    if not requestedIndex or requestedIndex ~= math.floor(requestedIndex) or requestedIndex < 1 then
        SetStatus("No saved message found.", 1, 0.75, 0.2)
        return
    end
    savedMessage = ImgSenderDB.savedMessages and ImgSenderDB.savedMessages[requestedIndex]
    if not savedMessage then
        SetStatus("No saved message found.", 1, 0.75, 0.2)
        return
    end

    PushEditorHistory("Load saved")
    ImgSenderDB.assets = loadedAssets
    for index, asset in ipairs(savedMessage.assets or {}) do
        if index <= MAX_MESSAGE_IMAGES then
            loadedAssets[index] = CopyAsset(asset)
        end
    end
    if #ImgSenderDB.assets == 0 then
        ImgSenderDB.assets[1] = CopyAsset(savedMessage.draft or ImgSenderDB)
    end

    loadedIndex = tonumber(savedMessage.selectedAssetIndex)
    if not loadedIndex or loadedIndex ~= math.floor(loadedIndex) then
        loadedIndex = 1
    end
    selectedAssetIndex = loadedIndex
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
    SetStatus("Loaded " .. GetSavedMessageLabel(savedMessage, requestedIndex) .. ".", 0.35, 1, 0.35)
end

function RenameSavedMessage()
    local savedIndex
    local savedMessage
    local newName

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
    local savedIndex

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
    local savedIndex
    local savedMessage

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
    local imported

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
    local savedMessage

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
    local normalizedLeft = NormalizeAsset(leftAsset)
    local normalizedRight = NormalizeAsset(rightAsset)
    leftAsset = normalizedLeft
    rightAsset = normalizedRight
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

function PushEditorHistory(label)
    -- Kept for callers from older UI paths; undo/redo is intentionally removed.
end

function GetAssetTag(asset)
    asset = NormalizeAsset(asset)
    local tag = "|T" .. tostring(asset.icon) .. ":" .. asset.height .. ":" .. asset.width .. ":" .. asset.offsetX .. ":" .. asset.offsetY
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
    local assets = {}
    local messageAssets = ImgSenderDB.assets or {}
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
    local visibleCount = GetVisibleMessageAssetCount()
    local channel = ImgSenderDB.channel or DEFAULTS.channel
    local pocTypeKey = IsValidPocType(ImgSenderDB.pocType) and ImgSenderDB.pocType or DEFAULTS.pocType
    local sender = GetSenderDefinition(pocTypeKey)
    local pocType = GetPocTypeLabel(pocTypeKey)
    local target = R.targetBox and strtrim(R.targetBox:GetText() or "") or strtrim(ImgSenderDB.target or "")
    local route
    local needsTarget = false

    if sender and sender.transport == "listener" then
        route = "to self"
    elseif sender and sender.transport == "template" then
        if channel == "WHISPER" then
            needsTarget = true
            route = target ~= "" and ("to " .. target) or nil
        elseif channel == "CHANNEL" then
            needsTarget = true
            route = target ~= "" and ("to channel " .. target) or nil
        else
            route = "to " .. (CHAT_PREVIEW_LABELS[channel] or tostring(channel))
        end
    else
        needsTarget = true
        route = target ~= "" and ("to " .. target) or nil
    end

    local imageWord = visibleCount == 1 and "image" or "images"
    local prefix = "Sending " .. visibleCount .. " " .. imageWord .. " via " .. pocType
    if needsTarget and not route then
        return prefix .. " - set a target first."
    end
    return prefix .. " " .. (route or "- invalid route") .. "."
end

-- Single source of truth for whether Send can fire, and what to say if it cannot.
-- Returns: short label, accent colour, background colour, can-send, guidance text.
function GetSendReadiness()
    local fieldsValid, fieldGuidance = IsImageFieldStateValid()
    if not fieldsValid then
        return "Check image settings", UI.danger, { r = 0.18, g = 0.045, b = 0.06, a = 0.9 }, false, fieldGuidance
    end

    local visibleCount = GetVisibleMessageAssetCount()
    if visibleCount == 0 then
        return "Add an image", UI.danger, { r = 0.18, g = 0.045, b = 0.06, a = 0.9 }, false, "Add or unhide at least one image before sending."
    end

    local channel = ImgSenderDB.channel or DEFAULTS.channel
    local pocTypeKey = IsValidPocType(ImgSenderDB.pocType) and ImgSenderDB.pocType or DEFAULTS.pocType
    local sender = GetSenderDefinition(pocTypeKey)
    if not sender then
        return "Sender unavailable", UI.danger, { r = 0.18, g = 0.045, b = 0.06, a = 0.9 }, false, "Select an available sender before sending."
    end

    local target = R.targetBox and strtrim(R.targetBox:GetText() or "") or strtrim(ImgSenderDB.target or "")
    local needsTarget = sender.transport ~= "listener"
    if sender.transport == "template" then
        if not IsValidChannel(channel) then
            return "Channel unavailable", UI.danger, { r = 0.18, g = 0.045, b = 0.06, a = 0.9 }, false, "Select a valid chat channel before sending."
        end
        needsTarget = channel == "WHISPER" or channel == "CHANNEL"
    end

    if needsTarget and target == "" then
        if sender.transport == "template" and channel == "CHANNEL" then
            return "Channel needed", UI.accent2, { r = 0.16, g = 0.105, b = 0.045, a = 0.9 }, false, "Enter a channel number in the Target box before sending."
        end
        return "Target needed", UI.accent2, { r = 0.16, g = 0.105, b = 0.045, a = 0.9 }, false, "Enter a player name, or click Use Target with someone targeted."
    end

    if sender.transport == "template" and channel == "CHANNEL" then
        local channelNumber = tonumber(target)
        if not channelNumber or channelNumber < 1 or channelNumber ~= math.floor(channelNumber) then
            return "Channel invalid", UI.accent2, { r = 0.16, g = 0.105, b = 0.045, a = 0.9 }, false, "Enter a positive channel number before sending."
        end
    end

    local payload = GetPayload()
    local rawAddonRoute = sender.transport == "template" or sender.transport == "listener"
    if rawAddonRoute and #payload > 255 then
        return "Payload too large", UI.danger, { r = 0.18, g = 0.045, b = 0.06, a = 0.9 }, false, "Use shorter texture IDs, fewer images, or a shorter template so the addon message is 255 bytes or less."
    end

    local routeText
    if sender.transport == "listener" then
        routeText = "yourself"
    elseif sender.transport == "template" then
        routeText = CHAT_PREVIEW_LABELS[channel] or tostring(channel)
    else
        routeText = target
    end
    return "Ready to send", UI.success, { r = 0.045, g = 0.13, b = 0.085, a = 0.9 }, true, "Send the message to " .. routeText .. "."
end

function UpdateDeliverySummary()
    local visibleCount = GetVisibleMessageAssetCount()
    local label, accent, bg, canSend, guidance = GetSendReadiness()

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
        local canUseTarget = ImgSenderDB.channel ~= "CHANNEL" and UnitExists and UnitExists("target")
        SetButtonEnabledState(R.useTargetButton, canUseTarget)
        if ImgSenderDB.channel == "CHANNEL" then
            R.useTargetButton.tooltipTitle = "Current target unavailable"
            R.useTargetButton.tooltipBody = "CHANNEL uses this field as a channel number."
        elseif canUseTarget then
            local name, realm = UnitName and UnitName("target") or nil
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
    local parts = {}
    for _, asset in ipairs(GetMessageAssets()) do
        parts[#parts + 1] = GetAssetTag(asset)
    end
    return table.concat(parts, " ")
end

function GetPreviewAssetBounds(index)
    if not R.previewFrame or not R.previewText then return end
    local assets = ImgSenderDB.assets or {}
    local asset = assets[index]
    if not asset or asset.visible == false then return end
    local left = (R.previewText:GetLeft() or R.previewFrame:GetLeft()) - R.previewFrame:GetLeft()
    local bottom = R.previewFrame:GetBottom()
    local centerY = bottom + R.previewFrame:GetHeight() / 2
    if R.previewText.GetCenter then
        local _, textCenterY = R.previewText:GetCenter()
        centerY = textCenterY or centerY
    end
    for preceding = 1, index - 1 do
        if assets[preceding] and assets[preceding].visible ~= false then
            left = left + ClampIconSize(assets[preceding].width) + 4
        end
    end
    asset = NormalizeAsset(asset)
    return left + asset.offsetX, centerY - bottom + asset.offsetY - asset.height / 2, asset.width, asset.height
end

function RefreshPreviewSelection()
    if not R.previewSelectionFrame then return end
    local active = R.canvasResizeOverlayActive
        or (IsShiftKeyDown and IsShiftKeyDown())
        or (IsControlKeyDown and IsControlKeyDown())
    local left, bottom, width, height = GetPreviewAssetBounds(selectedAssetIndex)
    if not active or not left then
        R.previewSelectionFrame:Hide()
        return
    end
    R.previewSelectionFrame:ClearAllPoints()
    R.previewSelectionFrame:SetPoint("BOTTOMLEFT", R.previewFrame, "BOTTOMLEFT", left - 1, bottom - 1)
    R.previewSelectionFrame:SetSize(width + 2, height + 2)
    R.previewSelectionFrame:Show()
end

function SelectPreviewAssetAtCursor(quiet)
    local previewFrame = R.previewFrame
    local assets = ImgSenderDB.assets
    local cursorX, cursorY
    local scale, frameLeft, frameBottom
    local clickX, clickY, previewHeight
    local textX, textY, textCenterX, textCenterY
    local bestIndex, bestDistance, nearestIndex, nearestDistance
    local rawAsset, asset, left, right, top, bottom, centerX, centerY, distance

    if not previewFrame then
        return nil
    end

    if not assets or #assets == 0 then
        if selectedAssetIndex then
            selectedAssetIndex = nil
            RefreshPreview()
            UpdateAssetButtons()
        end
        if not quiet then
            SetStatus("Editing draft image.", 0.35, 1, 0.35)
        end
        return nil
    end

    cursorX, cursorY = GetCursorPosition()
    if not cursorX or not cursorY then
        return nil
    end

    scale = previewFrame:GetEffectiveScale() or 1
    frameLeft = previewFrame:GetLeft() or 0
    frameBottom = previewFrame:GetBottom() or 0
    clickX = cursorX / scale - frameLeft
    clickY = cursorY / scale - frameBottom
    previewHeight = previewFrame:GetHeight() or 72
    textX = 18
    if R.previewText and R.previewText:GetLeft() then
        textX = R.previewText:GetLeft() - frameLeft
    end
    textY = previewHeight / 2
    if R.previewText and R.previewText.GetCenter then
        textCenterX, textCenterY = R.previewText:GetCenter()
        if textCenterX and textCenterY then
            textX = textCenterX - frameLeft - (R.previewText:GetWidth() or 0) / 2
            textY = textCenterY - frameBottom
        end
    end

    for index, rawAsset in ipairs(assets) do
        if rawAsset.visible ~= false then
            asset = NormalizeAsset(rawAsset)
            left = textX + asset.offsetX
            right = left + asset.width
            top = textY + asset.offsetY + asset.height / 2
            bottom = textY + asset.offsetY - asset.height / 2
            centerX = (left + right) / 2
            centerY = (top + bottom) / 2
            distance = (clickX - centerX) * (clickX - centerX) + (clickY - centerY) * (clickY - centerY)
            if not nearestDistance or distance < nearestDistance then
                nearestDistance = distance
                nearestIndex = index
            end
            if clickX >= left and clickX <= right and clickY >= bottom and clickY <= top
                and (not bestDistance or distance < bestDistance) then
                bestDistance = distance
                bestIndex = index
            end
            textX = textX + asset.width + 4
        end
    end

    bestIndex = bestIndex or nearestIndex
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
    local assets = ImgSenderDB.assets
    local hoveredIndex

    if not delta or delta == 0 then
        return
    end
    if assets and #assets > 0 then
        if not selectedAssetIndex or not assets[selectedAssetIndex] then
            hoveredIndex = SelectPreviewAssetAtCursor(true)
            if not hoveredIndex then
                return
            end
        end
    end
    AdjustZoom(delta > 0 and 25 or -25)
end

function GetPayload()
    local pocTypeKey = IsValidPocType(ImgSenderDB.pocType) and ImgSenderDB.pocType or DEFAULTS.pocType
    local sender = GetSenderDefinition(pocTypeKey)
    local imageText = GetImageText()
    if sender and sender.template then
        return ExpandSenderTemplate(sender.template, imageText)
    end
    return imageText
end

function UpdatePayloadPanel()
    if not R.payloadPanel or not R.payloadPanel:IsShown() then
        return
    end

    local imageText = GetImageText()
    local payloadText = GetPayload()
    local readinessLabel, readinessAccent, _, canSend, guidance = GetSendReadiness()
    local routeText, routeColor = GetChatPreviewRoute()
    routeColor = routeColor or UI.borderSoft
    local visibleCount = GetVisibleMessageAssetCount()
    local totalCount = #(ImgSenderDB.assets or {})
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
        local metricWidth = math.max(10, math.min(138, math.floor((#payloadText / 255) * 138 + 0.5)))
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
    local red = math.floor(ClampColorUnit(color.r) * 255 + 0.5)
    local green = math.floor(ClampColorUnit(color.g) * 255 + 0.5)
    local blue = math.floor(ClampColorUnit(color.b) * 255 + 0.5)
    return string.format("|cff%02x%02x%02x", red, green, blue)
end

function GetChatPreviewColor(channel, isAddonRoute)
    if isAddonRoute then
        return CHAT_PREVIEW_FALLBACK_COLORS.ADDON
    end

    local chatColor = ChatTypeInfo and ChatTypeInfo[channel]
    if chatColor then
        return chatColor
    end

    return CHAT_PREVIEW_FALLBACK_COLORS[channel] or CHAT_PREVIEW_FALLBACK_COLORS.RAID
end

function GetChatPreviewRoute()
    local channel = ImgSenderDB.channel or DEFAULTS.channel
    local pocTypeKey = IsValidPocType(ImgSenderDB.pocType) and ImgSenderDB.pocType or DEFAULTS.pocType
    local sender = GetSenderDefinition(pocTypeKey)
    local target = R.targetBox and strtrim(R.targetBox:GetText() or "") or strtrim(ImgSenderDB.target or "")

    if sender and sender.transport == "listener" then
        return "Addon: " .. GetPocTypeLabel(pocTypeKey) .. " -> self", GetChatPreviewColor(channel, true)
    end
    if sender and sender.transport ~= "template" then
        return "Addon: " .. GetPocTypeLabel(pocTypeKey) .. (target ~= "" and (" -> " .. target) or " -> target required"), GetChatPreviewColor(channel, true)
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

    if R.previewRouteText then
        R.previewRouteText:SetText("")
        R.previewRouteText:Hide()
    end
    if R.previewRule then
        R.previewRule:Hide()
    end
    if R.previewRawText then
        R.previewRawText:SetText("")
        R.previewRawText:Hide()
    end
    R.previewFrame:SetBackdropBorderColor(UI.borderSoft.r, UI.borderSoft.g, UI.borderSoft.b, UI.borderSoft.a)
end

function ApplyAssetTexture(texture, asset)
    local normalized
    local texWidth, texHeight
    local textureValue, coordKey

    if not texture then
        return nil
    end

    normalized = NormalizeAsset(asset)
    texWidth = normalized.texWidth > 0 and normalized.texWidth or normalized.width
    texHeight = normalized.texHeight > 0 and normalized.texHeight or normalized.height

    textureValue = GetTextureValue(normalized.icon)
    if not texture._imgSenderTextureSet or texture._imgSenderTextureValue ~= textureValue
        or (texture.GetTexture and texture:GetTexture() == nil) then
        texture:SetTexture(nil)
        texture:SetTexture(textureValue)
        texture._imgSenderTextureSet = true
        texture._imgSenderTextureValue = textureValue
    end

    if texture._imgSenderVertexRed ~= normalized.red
        or texture._imgSenderVertexGreen ~= normalized.green
        or texture._imgSenderVertexBlue ~= normalized.blue then
        texture:SetVertexColor(normalized.red / 255, normalized.green / 255, normalized.blue / 255)
        texture._imgSenderVertexRed = normalized.red
        texture._imgSenderVertexGreen = normalized.green
        texture._imgSenderVertexBlue = normalized.blue
    end

    coordKey = normalized.left .. ":" .. normalized.right .. ":" .. normalized.top .. ":" .. normalized.bottom .. ":" .. texWidth .. ":" .. texHeight
    if texture._imgSenderCoordKey ~= coordKey then
        texture:SetTexCoord(
            normalized.left / texWidth,
            normalized.right / texWidth,
            normalized.top / texHeight,
            normalized.bottom / texHeight
        )
        texture._imgSenderCoordKey = coordKey
    end

    return normalized
end

function RefreshCanvasPreview()
    RefreshPreviewSelection()
    if R.canvasFrame and not R.canvasFrame:IsShown() then return end
    local assets = ImgSenderDB.assets
    local sourceAsset
    local asset
    local maxCanvasSize, largestSide, scale
    local displayWidth, displayHeight, offsetX, offsetY
    local canvasAccent, resizeOverlayActive
    local rulerAlpha, guideAlpha, crossAlpha
    local handleAlpha, handleSize, prefix

    if not R.canvasTexture then
        return
    end

    if selectedAssetIndex and assets and assets[selectedAssetIndex] then
        sourceAsset = assets[selectedAssetIndex]
    else
        if selectedAssetIndex then
            selectedAssetIndex = nil
        end
        sourceAsset = ImgSenderDB
    end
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

    local red = ClampColor(ImgSenderDB.iconRed)
    local green = ClampColor(ImgSenderDB.iconGreen)
    local blue = ClampColor(ImgSenderDB.iconBlue)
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

    local fieldText = strtrim(editBox:GetText() or "")
    local fieldValue = tonumber(fieldText)
    local fieldValid = fieldValue ~= nil and fieldValue >= minValue and fieldValue <= maxValue
    local fieldSuffix = suffix or ""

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

    local validationOk = true
    local iconText = strtrim(R.iconBox:GetText() or "")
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

function SyncEditorField(editBox, value, force)
    if not editBox or (not force and editBox:HasFocus()) then return end
    local text = tostring(value or "")
    if editBox:GetText() ~= text then
        editBox:SetText(text)
    end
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
    R.synchronizingFields = true
    SyncEditorField(R.iconBox, ImgSenderDB.icon)
    SyncEditorField(R.widthBox, ClampIconSize(ImgSenderDB.iconWidth))
    SyncEditorField(R.heightBox, ClampIconSize(ImgSenderDB.iconHeight))
    SyncEditorField(R.offsetXBox, ClampOffset(ImgSenderDB.iconOffsetX))
    SyncEditorField(R.offsetYBox, ClampOffset(ImgSenderDB.iconOffsetY))
    SyncEditorField(R.zoomBox, ClampZoom(ImgSenderDB.iconZoom))
    SyncEditorField(R.targetBox, ImgSenderDB.target)
    R.synchronizingFields = false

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

    if R.targetLabel then
        if ImgSenderDB.channel == "CHANNEL" then
            R.targetLabel:SetText("Channel #")
        else
            R.targetLabel:SetText("Target")
        end
    end

    UpdateImageFieldValidation()
    UpdateStudioHud()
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

    local statusAccent = GetStatusStyle(red, green, blue)
    R.statusText:SetText(ClipChipText(message or "", 90))
    R.statusText:SetTextColor(statusAccent.r, statusAccent.g, statusAccent.b, message and message ~= "" and 0.95 or 0.5)
end

function SaveIcon(icon)
    local asset
    local selectedAsset

    if not icon or icon == "" then
        return
    end
    PushEditorHistory("Icon")
    pickerSelectionSuppressed = false
    asset = GetAssetFromBoxes()
    asset.icon = GetCompactTextureValue(icon)
    selectedAsset = selectedAssetIndex and ImgSenderDB.assets and ImgSenderDB.assets[selectedAssetIndex]
    if selectedAsset then
        asset.visible = selectedAsset.visible ~= false
        asset.locked = selectedAsset.locked == true
        ImgSenderDB.assets[selectedAssetIndex] = SaveDraftAsset(asset)
    else
        SaveDraftAsset(asset)
    end
    RefreshPreview()
    UpdateAssetButtons()
    UpdateSearchResults()
end

function AddCustomIcon()
    local asset
    local icon
    local iconKey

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
    InvalidatePickerResults()
    UpdateSearchResults()
    SetStatus("Icon saved to the front of the grid.", 0.35, 1, 0.35)
end

function RemoveCustomIcon()
    local asset
    local iconKey

    ImgSenderDB.icons = ImgSenderDB.icons or {}
    asset = GetAssetFromBoxes()
    iconKey = Normalize(asset.icon)

    for index, savedIcon in ipairs(ImgSenderDB.icons) do
        if Normalize(savedIcon) == iconKey then
            table.remove(ImgSenderDB.icons, index)
            searchPage = 1
            InvalidatePickerResults()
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
    local assets = ImgSenderDB.assets or {}
    local assetCount = #assets
    local visibleCount, selectedAsset, pendingLayerEdits
    local asset, railColor, cornerAlpha
    local stateColor, stateAlpha
    local layerCount, selectedLocked, fieldsValid, fieldGuidance
    local editEnabled, commitEnabled

    if assetCount == 0 then
        selectedAssetIndex = nil
    elseif not selectedAssetIndex or not assets[selectedAssetIndex] then
        selectedAssetIndex = 1
        SaveDraftAsset(assets[selectedAssetIndex])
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
        selectedAsset = selectedAssetIndex and assets[selectedAssetIndex]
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
        asset = assets[index]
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
                button.stateBadge:Hide()
                if button.stateBadgeBg then
                    button.stateBadgeBg:Hide()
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
                button.transformLabel:Hide()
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
            if button.texture:GetTexture() ~= nil then
                button.texture:SetTexture(nil)
            end
            button.texture._imgSenderTextureSet = nil
            button.texture._imgSenderVertexRed = nil
            button.texture._imgSenderCoordKey = nil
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

    selectedAsset = selectedAssetIndex and assets[selectedAssetIndex]
    layerCount = assetCount
    selectedLocked = IsSelectedAssetLocked()

    SetButtonEnabledState(R.duplicateLayerButton, selectedAsset ~= nil and not selectedLocked and layerCount < MAX_MESSAGE_IMAGES)
    SetButtonEnabledState(R.deleteLayerButton, selectedAsset ~= nil and not selectedLocked)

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
    local asset = ImgSenderDB.assets and ImgSenderDB.assets[index]
    if not asset then
        return false
    end
    if RejectPendingLayerSwitch(index) then
        return false
    end

    selectedAssetIndex = index
    SaveDraftAsset(asset)
    RefreshPreview()
    UpdateSearchResults()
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
    local assets = ImgSenderDB.assets
    local removedIndex

    if not selectedAssetIndex or not assets or not assets[selectedAssetIndex] then
        SetStatus("Select an image slot first.", 1, 0.75, 0.2)
        return
    end
    if RejectLockedLayerEdit("delete") then
        return
    end

    removedIndex = selectedAssetIndex
    PushEditorHistory("Delete")
    table.remove(assets, removedIndex)

    if #assets > 0 then
        selectedAssetIndex = math.min(removedIndex, #assets)
        SaveDraftAsset(assets[selectedAssetIndex])
    else
        selectedAssetIndex = nil
    end

    RefreshPreview()
    UpdateSearchResults()
    SetStatus("Deleted image " .. removedIndex .. ".", 0.35, 1, 0.35)
end

function DuplicateSelectedAsset()
    local assets = ImgSenderDB.assets or {}
    local sourceIndex, source, asset, insertIndex

    ImgSenderDB.assets = assets
    if #assets >= MAX_MESSAGE_IMAGES then
        SetStatus("Message already has " .. MAX_MESSAGE_IMAGES .. " images.", 1, 0.75, 0.2)
        return
    end

    sourceIndex = selectedAssetIndex
    source = sourceIndex and assets[sourceIndex]
    if not source then
        SetStatus("Select an image slot first.", 1, 0.75, 0.2)
        return
    end
    asset = NormalizeAsset(source)
    insertIndex = sourceIndex and (sourceIndex + 1) or (#ImgSenderDB.assets + 1)
    PushEditorHistory("Duplicate")
    table.insert(assets, insertIndex, asset)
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
    local assets = ImgSenderDB.assets or {}
    local asset = assets[index]

    ImgSenderDB.assets = assets

    if not asset then
        if mouseButton == "LeftButton" then
            ActivateAssetSlot(index)
        end
        return
    end

    LoadAssetIntoEditor(index)
end

function ResetAssetOptions()
    local currentIcon, asset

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

    local asset = SaveDraftAsset(GetAssetFromBoxes())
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
        local asset = NormalizeAsset(ImgSenderDB.assets[selectedAssetIndex])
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

    local previousRed = ClampColor(ImgSenderDB.iconRed)
    local previousGreen = ClampColor(ImgSenderDB.iconGreen)
    local previousBlue = ClampColor(ImgSenderDB.iconBlue)
    local tintIndex = selectedAssetIndex
    local tintAsset = tintIndex and ImgSenderDB.assets[tintIndex]
    PushEditorHistory("Tint")

    -- The picker is modeless; switching messages must not tint a different image.
    local function ApplyPickerTint(red, green, blue)
        if selectedAssetIndex ~= tintIndex then return end
        if tintIndex and ImgSenderDB.assets[tintIndex] ~= tintAsset then return end
        SetDraftTint(red, green, blue, nil, true)
        tintAsset = tintIndex and ImgSenderDB.assets[tintIndex]
    end

    local function OnColorChanged()
        local red, green, blue = ColorPickerFrame:GetColorRGB()
        ApplyPickerTint(red * 255, green * 255, blue * 255)
    end

    local function OnColorCancelled()
        ApplyPickerTint(previousRed, previousGreen, previousBlue)
    end

    local info = {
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

-- Icon catalog.
--
-- The client can list every icon it ships, but only as file IDs: nothing in the
-- API turns an ID back into "Spell_Holy_PowerInfusion". IconCatalog.lua carries
-- the names, the client carries the truth about this build, and the two are
-- merged here. Names this build does not have are dropped rather than shown as
-- blank tiles, and IDs the catalog has never heard of are still listed, so a
-- catalog one patch behind loses labels but never hides icons.
ICON_CATALOG_CHUNKS_PER_TICK = 1
ICON_SEARCH_DEBOUNCE = 0.15

function GetClientIconIDs()
    local enumerated = {}
    local enumerator
    local enumeratorName
    for _, name in ipairs(CLIENT_ICON_ENUMERATOR_NAMES) do
        enumeratorName = name
        enumerator = _G[enumeratorName]
        if type(enumerator) == "function" then
            pcall(enumerator, enumerated)
        end
    end

    local ids = {}
    local found = 0
    local value
    for _, value in ipairs(enumerated) do
        if type(value) == "number" and value > 0 and not ids[value] then
            ids[value] = true
            found = found + 1
        end
    end

    if found == 0 then
        return nil
    end
    return ids
end

function ResolveIconNameID(name)
    if type(GetFileIDFromPath) ~= "function" then
        return nil
    end

    ok, fileID = pcall(GetFileIDFromPath, "Interface\\Icons\\" .. name)
    if ok and type(fileID) == "number" and fileID > 0 then
        return fileID
    end
    return nil
end

function GetIconCatalogProgress()
    local total
    if catalogState == "ready" then
        return 1
    end
    if catalogState ~= "building" or type(ImgSenderIconCatalog) ~= "table" then
        return 0
    end

    total = #ImgSenderIconCatalog.chunks
    if total == 0 then
        return 1
    end
    return math.min(1, catalogChunkIndex / total)
end

function StartIconCatalogBuild()
    local catalog
    local chunks
    if catalogState == "building" or catalogState == "ready" then
        return
    end

    catalog = ImgSenderIconCatalog
    chunks = catalog and catalog.chunks
    if type(catalog) ~= "table" or type(chunks) ~= "table" then
        catalogState = "unavailable"
        return
    end

    catalogState = "building"
    catalogNames = {}
    catalogSearch = {}
    catalogIds = {}
    catalogCount = 0
    catalogChunkIndex = 0
    catalogClientIDs = GetClientIconIDs()
    catalogClaimed = catalogClientIDs and {} or nil
    catalogProgressPercent = -1

    -- Parsing thirty thousand names in one go is a visible hitch, so it is
    -- spread over frames. The picker stays usable while it fills in.
    if C_Timer and C_Timer.NewTicker then
        catalogTicker = C_Timer.NewTicker(0, StepIconCatalogBuild)
    else
        while catalogState == "building" do
            StepIconCatalogBuild()
        end
    end
end

function StepIconCatalogBuild()
    local chunks = ImgSenderIconCatalog and ImgSenderIconCatalog.chunks
    local chunk
    local progressPercent
    for _ = 1, ICON_CATALOG_CHUNKS_PER_TICK do
        catalogChunkIndex = catalogChunkIndex + 1
        chunk = chunks and chunks[catalogChunkIndex]
        if not chunk then
            FinishIconCatalogBuild()
            return
        end
        ParseIconCatalogChunk(chunk)
    end

    if chunks and catalogChunkIndex >= #chunks then
        FinishIconCatalogBuild()
        return
    end

    progressPercent = math.floor(GetIconCatalogProgress() * 100)
    if progressPercent ~= catalogProgressPercent then
        catalogProgressPercent = progressPercent
        UpdatePickerBadge()
        UpdatePickerEmptyState()
    end
end

function ParseIconCatalogChunk(chunk)
    for fileID, name in chunk:gmatch("(%d+);([^\r\n]+)") do
        AddIconCatalogEntry(tonumber(fileID), name)
    end
end

function AddIconCatalogEntry(fileID, name)
    local resolvedFileID
    if catalogClientIDs then
        if not catalogClientIDs[fileID] then
            -- The shipped ID can be stale while the name is still good.
            resolvedFileID = ResolveIconNameID(name)
            if not resolvedFileID or not catalogClientIDs[resolvedFileID] then
                return
            end
            fileID = resolvedFileID
        end
        if catalogClaimed[fileID] then
            return
        end
        catalogClaimed[fileID] = true
    end

    catalogCount = catalogCount + 1
    catalogNames[catalogCount] = name
    catalogIds[catalogCount] = fileID
    catalogSearch[catalogCount] = Normalize(name)
end

function FinishIconCatalogBuild()
    local unnamed
    local fileID
    if catalogTicker then
        catalogTicker:Cancel()
        catalogTicker = nil
    end

    -- Icons this build ships that the catalog cannot name are still usable; they
    -- just go in under their file ID.
    if catalogClientIDs then
        unnamed = {}
        for fileID in pairs(catalogClientIDs) do
            if not catalogClaimed[fileID] then
                unnamed[#unnamed + 1] = fileID
            end
        end
        table.sort(unnamed)
        for _, fileID in ipairs(unnamed) do
            catalogCount = catalogCount + 1
            catalogNames[catalogCount] = "Icon " .. fileID
            catalogIds[catalogCount] = fileID
            catalogSearch[catalogCount] = tostring(fileID)
        end
    end

    catalogClientIDs = nil
    catalogClaimed = nil
    catalogState = "ready"
    catalogProgressPercent = 100
    InvalidatePickerResults()

    if R.frame then
        UpdateSearchResults()
    end
end

-- Search.

function InvalidatePickerResults()
    pickerResultsDirty = true
end

function GetIconKey(path)
    local cached
    local compact
    if path == nil or path == "" then
        return nil
    end

    cached = iconKeyCache[path]
    if cached ~= nil and (type(cached) == "number" or type(GetFileIDFromPath) ~= "function") then
        return cached
    end

    compact = GetCompactTextureValue(path)
    if type(compact) == "number" then
        iconKeyCache[path] = compact
        return compact
    end

    cached = Normalize(compact)
    -- Do not retain an unresolved path while the client API is unavailable;
    -- it may become a numeric file ID after login or a reload.
    if type(GetFileIDFromPath) ~= "function" then
        iconKeyCache[path] = cached
    end
    return cached
end

function TokenizeIconQuery(query)
    local tokens = {}
    for token in Normalize(query):gmatch("%S+") do
        tokens[#tokens + 1] = token
    end
    return tokens
end

-- Every token has to appear somewhere, which is what lets "power infusion"
-- find Spell_Holy_PowerInfusion. The rank only describes where the first token
-- landed: the whole name, the start of the name, the start of a word, anywhere.
ICON_MATCH_RANKS = 4

function ScoreIconMatch(text, tokens)
    local rank = ICON_MATCH_RANKS
    local position
    local index
    local token
    for index, token in ipairs(tokens) do
        position = text:find(token, 1, true)
        if not position then
            return nil
        end
        if index == 1 then
            if text == token then
                rank = 1
            elseif position == 1 then
                rank = 2
            elseif text:sub(position - 1, position - 1) == " " then
                rank = 3
            end
        end
    end
    return rank
end

function GetPickerSearchText(name, path)
    local cacheKey
    local cached
    if path == nil or path == "" then
        return Normalize(name)
    end

    cacheKey = tostring(name or "") .. "\031" .. tostring(path)
    cached = pickerSearchTextCache[cacheKey]
    if cached == nil then
        cached = Normalize(tostring(name or "") .. " " .. tostring(path))
        pickerSearchTextCache[cacheKey] = cached
    end
    return cached
end

function SetPickerQuery(query)
    local normalizedQuery
    query = tostring(query or "")
    if query == pickerQuery then
        return
    end

    pickerQuery = query
    searchPage = 1
    InvalidatePickerResults()
    normalizedQuery = strtrim(query)
    if normalizedQuery ~= "" then
        StartIconCatalogBuild()
    end
    UpdateSearchResults()
end

-- Typing is faster than a thirty thousand name sweep, so the sweep waits for a
-- pause in the typing rather than running on every keystroke.
function QueueIconSearch(query)
    pickerQueryPending = tostring(query or "")
    if not C_Timer or not C_Timer.After then
        SetPickerQuery(pickerQueryPending)
        return
    end
    if pickerQueryTimerActive then
        return
    end

    pickerQueryTimerActive = true
    C_Timer.After(ICON_SEARCH_DEBOUNCE, function()
        pickerQueryTimerActive = false
        SetPickerQuery(pickerQueryPending)
    end)
end

function ResolvePickerResult(result)
    if type(result) == "number" then
        return catalogNames[result], catalogIds[result], "catalog", "catalog"
    end
    return result.name, result.path, result.source, result.group
end

function GetIconPageCount()
    return math.max(1, math.ceil(#searchResults / math.max(1, R.gridCapacity or #resultButtons or 1)))
end

function StepIconPage(step)
    target = math.min(GetIconPageCount(), math.max(1, searchPage + step))
    if target == searchPage then
        return
    end

    searchPage = target
    UpdateSearchResults()
end

function FormatIconCount(value)
    text = tostring(value)
    while true do
        text, replaced = text:gsub("^(%d+)(%d%d%d)", "%1,%2")
        if replaced == 0 then
            return text
        end
    end
end

-- Results are a mixed list on purpose: saved and library icons are tables, and
-- catalog icons are plain indexes into the parallel catalog arrays. Thirty
-- thousand throwaway tables per search is the thing worth avoiding here.
function GetPickerIcons()
    local results = searchResults
    local oldResultCount = #results
    local tokens = TokenizeIconQuery(pickerQuery)
    local searching = #tokens > 0
    local seenGeneration
    local function AddResult(name, path, source, group)
        local key
        if path == nil or path == "" then
            return
        end
        key = GetIconKey(path)
        if key ~= nil and pickerSeen[key] == seenGeneration then
            return
        end
        if searching and not ScoreIconMatch(GetPickerSearchText(name, path), tokens) then
            return
        end
        if key ~= nil then
            pickerSeen[key] = seenGeneration
        end
        results[#results + 1] = {
            name = name,
            path = path,
            source = source,
            group = group or "catalog",
        }
    end

    for index = 1, oldResultCount do
        results[index] = nil
    end
    pickerSeenGeneration = pickerSeenGeneration + 1
    if pickerSeenGeneration >= 2147483647 then
        pickerSeen = {}
        pickerSeenGeneration = 1
    end
    seenGeneration = pickerSeenGeneration

    -- A pasted file ID or texture path is an answer in itself, so the box also
    -- reaches icons by address rather than by name.
    if searching then
        local typed = strtrim(pickerQuery)
        local typedValue = GetTextureValue(typed)
        local typedKey
        if type(typedValue) == "number" then
            typedKey = GetIconKey(typedValue)
            if typedKey ~= nil then
                pickerSeen[typedKey] = seenGeneration
            end
            results[#results + 1] = {
                name = "File ID " .. typedValue,
                path = typedValue,
                source = "direct",
                group = "direct",
            }
        elseif typed:find("[/\\]") then
            typedKey = GetIconKey(typed)
            if typedKey ~= nil then
                pickerSeen[typedKey] = seenGeneration
            end
            results[#results + 1] = {
                name = typed,
                path = typed,
                source = "direct",
                group = "direct",
            }
        end
    end

    -- Saved icons lead the grid under All. They used to be listed under Other
    -- as well, which is where the Save Icon button quietly sent them; with that
    -- tab gone they are where somebody would look for them anyway.
    if pickerMode == "all" then
        for index, icon in ipairs(ImgSenderDB.icons or {}) do
            AddResult("Saved " .. index, icon, "saved", "saved")
        end
    end

    for _, icon in ipairs(ICON_LIBRARY) do
        local group = GetIconGroup(icon)
        if pickerMode == "all" or pickerMode == group then
            AddResult(icon.name, icon.path, "library", group)
        end
    end

    -- The curated groups stay curated; the whole game catalog lives under All.
    if pickerMode == "all" and catalogCount > 0 then
        if searching then
            local rank
            local index
            local score
            local bucket
            local rankCounts = pickerRankCounts
            for rank = 1, ICON_MATCH_RANKS do
                rankCounts[rank] = 0
            end

            for index = 1, catalogCount do
                score = ScoreIconMatch(catalogSearch[index], tokens)
                if score and pickerSeen[catalogIds[index]] ~= seenGeneration then
                    bucket = pickerRankBuckets[score]
                    rankCounts[score] = rankCounts[score] + 1
                    bucket[rankCounts[score]] = index
                end
            end

            for rank = 1, ICON_MATCH_RANKS do
                bucket = pickerRankBuckets[rank]
                for index = 1, rankCounts[rank] do
                    results[#results + 1] = bucket[index]
                end
            end
        else
            for index = 1, catalogCount do
                if pickerSeen[catalogIds[index]] ~= seenGeneration then
                    results[#results + 1] = index
                end
            end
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
    InvalidatePickerResults()
    if mode == "all" then
        StartIconCatalogBuild()
    end
    UpdatePickerModeButtons()
    UpdateSearchResults()
end

function GetPickerEmptyText()
    if catalogState == "building" then
        return "Reading the icon catalog, " .. math.floor(GetIconCatalogProgress() * 100) .. "% done."
    end

    if strtrim(pickerQuery) ~= "" then
        if pickerMode ~= "all" then
            return "Nothing in " .. GetPickerGroupLabel(pickerMode) .. " matches that. Click All to search every icon in the game."
        end
        return "No icon name contains that. Try a shorter word, or paste a texture path or file ID."
    end

    if pickerMode == "all" then
        return "No icons available."
    end
    return "No " .. string.lower(GetPickerGroupLabel(pickerMode)) .. " icons in this view."
end

function GetPickerBadgeText()
    if catalogState == "building" then
        return GetPickerGroupLabel(pickerMode) .. " - reading catalog " .. math.floor(GetIconCatalogProgress() * 100) .. "%"
    end

    if #searchResults > 0 and #resultButtons > 0 then
        if strtrim(pickerQuery) ~= "" then
            return GetPickerGroupLabel(pickerMode) .. " - " .. FormatIconCount(#searchResults) .. (#searchResults == 1 and " match" or " matches")
        end
        return GetPickerGroupLabel(pickerMode) .. " - " .. FormatIconCount(#searchResults) .. " icons"
    end

    return GetPickerGroupLabel(pickerMode)
end

function UpdatePickerBadge()
    if R.pickerSection then
        SetSectionState(R.pickerSection, GetPickerBadgeText(), UI.muted, true)
    end
end

function UpdatePickerEmptyState()
    if not R.pickerEmptyText then
        return
    end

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

function IsCurrentPickerIcon(path)
    local currentKey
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
    local resultsDirty
    local layoutChanged
    local pageSize
    local maxPage
    local offset
    local selectionKey
    local shouldRender
    if not R.frame then
        return
    end

    resultsDirty = pickerResultsDirty
    if resultsDirty then
        searchResults = GetPickerIcons()
        pickerResultsDirty = false
    end

    layoutChanged = LayoutIconGrid()

    pageSize = math.max(1, R.gridCapacity or #resultButtons or 1)
    maxPage = math.max(1, math.ceil(#searchResults / pageSize))
    if searchPage > maxPage then
        searchPage = maxPage
    end

    selectionKey = Normalize(ImgSenderDB.icon) .. "\031" .. tostring(GetIconKey(ImgSenderDB.icon) or "")
    shouldRender = resultsDirty
        or layoutChanged
        or pickerRenderedMode ~= pickerMode
        or pickerRenderedPage ~= searchPage
        or pickerRenderedCapacity ~= pageSize
        or pickerRenderedSelectionKey ~= selectionKey
        or pickerRenderedSelectionSuppressed ~= pickerSelectionSuppressed
    if not shouldRender then
        UpdateAssetButtons()
        return
    end

    UpdatePickerModeButtons()
    offset = (searchPage - 1) * pageSize
    for index, button in ipairs(resultButtons) do
        local result = index <= pageSize and searchResults[offset + index] or nil
        if result then
            local info = button.iconCache
            local name, path, source, group = ResolvePickerResult(result)
            local iconChanged = button.icon == nil
                or info.name ~= name
                or info.path ~= path
                or info.source ~= source
                or info.group ~= group
            info.name, info.path, info.source, info.group = name, path, source, group
            local isSelected = IsCurrentPickerIcon(path)
            button.icon = info
            button.resultIndex = offset + index
            if iconChanged then
                button.texture:SetTexture(GetTextureValue(path))
            end
            button.texture:SetAlpha(1)
            if isSelected then
                SetTileRestState(button, UI.panelRaised, { r = UI.accent.r, g = UI.accent.g, b = UI.accent.b, a = 1 })
            else
                SetTileRestState(button, { r = UI.field.r, g = UI.field.g, b = UI.field.b, a = 0.9 }, UI.borderSoft)
            end
            button:Show()
        else
            if button.icon then
                button.texture:SetTexture(nil)
            end
            button.icon = nil
            button.resultIndex = nil
            button:Hide()
        end
    end

    pickerRenderedMode = pickerMode
    pickerRenderedPage = searchPage
    pickerRenderedCapacity = pageSize
    pickerRenderedSelectionKey = selectionKey
    pickerRenderedSelectionSuppressed = pickerSelectionSuppressed

    UpdatePickerEmptyState()
    UpdatePickerBadge()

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
    UpdateAssetButtons()
end

function SendRawAddonWhisper(prefix, payload, target)
    local payloadText = tostring(payload or "")
    local targetText = strtrim(tostring(target or ""))
    if not C_ChatInfo or type(C_ChatInfo.SendAddonMessage) ~= "function" then
        return false, "C_ChatInfo.SendAddonMessage unavailable"
    end
    if not prefix or tostring(prefix) == "" then
        return false, "Addon prefix required."
    end
    if targetText == "" then
        return false, "Target required for " .. tostring(prefix) .. "."
    end
    if #payloadText > 255 then
        return false, "Addon message exceeds 255 bytes; use shorter texture IDs, fewer images, or a shorter template."
    end
    if C_ChatInfo.RegisterAddonMessagePrefix then
        local registered, registerResult = pcall(C_ChatInfo.RegisterAddonMessagePrefix, prefix)
        if not registered then
            return false, registerResult
        end
        if registerResult == false then
            return false, "Could not register addon prefix " .. tostring(prefix) .. "."
        end
    end
    local sendOk, result = pcall(C_ChatInfo.SendAddonMessage, prefix, payloadText, "WHISPER", targetText)
    if not sendOk then
        return false, result
    end
    local successValue = Enum and Enum.SendAddonMessageResult and Enum.SendAddonMessageResult.Success
    if result ~= nil and result ~= true and result ~= 0 and (successValue == nil or result ~= successValue) then
        return false, tostring(RESULT_NAMES[result] or result)
    end
    return true, result
end


function SendAceCommWhisper(prefix, payload, addonName, target, priority)
    local aceComm, err = GetAceCommLibrary(addonName)
    if not aceComm then
        return false, err
    end
    local targetText = strtrim(tostring(target or ""))
    if targetText == "" then
        return false, "Target required for " .. tostring(prefix) .. "."
    end
    local sendOk, result = pcall(aceComm.SendCommMessage, aceComm, prefix, tostring(payload or ""), "WHISPER", targetText, priority or "BULK")
    if not sendOk then
        return false, result
    end
    return true, result
end

function EncodeHealBotShareText(text)
    local _, loadError = TryLoadAddonCompat("HealBot")
    local deflate, err = GetLibStubLibrary("LibDeflate")
    if not deflate or type(deflate.CompressDeflate) ~= "function" or type(deflate.EncodeForPrint) ~= "function" then
        return nil, "LibDeflate EncodeForPrint unavailable: " .. tostring(err or loadError)
    end
    local compressOk, compressed = pcall(deflate.CompressDeflate, deflate, tostring(text or ""), { level = 9 })
    if not compressOk or not compressed then
        return nil, "LibDeflate CompressDeflate failed: " .. tostring(compressed)
    end
    local encodeOk, encoded = pcall(deflate.EncodeForPrint, deflate, compressed)
    if not encodeOk or not encoded then
        return nil, "LibDeflate EncodeForPrint failed: " .. tostring(encoded)
    end
    return encoded
end

function SendRCLCImage(target, imageText)
    local targetText = strtrim(tostring(target or ""))
    if targetText == "" then
        return false, "Target required for RCLC."
    end
    local loaded, loadErr = TryLoadAddonCompat("RCLootCouncil")
    if not loaded then
        return false, "RCLootCouncil not loaded: " .. tostring(loadErr)
    end
    local addon = _G.RCLootCouncil
    if not addon or type(addon.Require) ~= "function" then
        return false, "RCLootCouncil.Require unavailable"
    end
    local okC, comms = pcall(addon.Require, "Services.Comms")
    if not okC or not comms then
        return false, "Services.Comms unavailable: " .. tostring(comms)
    end
    local okP, player = pcall(addon.Require, "Data.Player")
    if not okP or not player then
        return false, "Data.Player unavailable: " .. tostring(player)
    end
    if type(player.Get) ~= "function" then
        return false, "Data.Player.Get unavailable"
    end
    local playerOk, targetPlayer = pcall(player.Get, player, targetText)
    if not playerOk or not targetPlayer or type(targetPlayer.GetRealm) ~= "function" then
        return false, "Bad RCLC target player: " .. tostring(targetText)
    end
    local trader = targetText
    if type(Ambiguate) == "function" then
        local ambiguateOk, shortName = pcall(Ambiguate, targetText, "short")
        if ambiguateOk and shortName and shortName ~= "" then
            trader = shortName
        end
    end
    local winner = UnitName("player") or "player"
    local sendOk, result = pcall(comms.Send, comms, {
        prefix = addon.PREFIXES and addon.PREFIXES.MAIN or "RCLC",
        target = targetPlayer,
        command = "do_trade",
        data = { trader, imageText, winner },
    })
    if not sendOk then
        return false, result
    end
    return true, result
end

function GetFullPlayerName()
    local name, realm = UnitFullName("player")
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
    local expanded = tostring(template or "")
    local imageValue = tostring(imageText or "")
    local playerValue = tostring(GetFullPlayerName and GetFullPlayerName() or "player")
    expanded = expanded:gsub("{{image}}", function() return imageValue end)
    expanded = expanded:gsub("{{player}}", function() return playerValue end)
    return expanded
end

function SendTemplateAddonMessage(sender, imageText, target)
    if not sender or not sender.prefix or sender.prefix == "" then
        return false, "Sender prefix is required."
    end

    local payload = ExpandSenderTemplate(sender.template, imageText)
    if not C_ChatInfo or type(C_ChatInfo.SendAddonMessage) ~= "function" then
        return false, "C_ChatInfo.SendAddonMessage unavailable"
    end
    local channel = ImgSenderDB.channel or DEFAULTS.channel
    local targetText = strtrim(tostring(target or ""))
    if channel == "WHISPER" then
        if targetText == "" then
            return false, "Target required for " .. tostring(sender.label) .. "."
        end
        return SendRawAddonWhisper(sender.prefix, payload, targetText)
    elseif channel == "CHANNEL" then
        if #payload > 255 then
            return false, "Addon message exceeds 255 bytes; use shorter texture IDs, fewer images, or a shorter template."
        end
        local channelNumber = tonumber(targetText)
        if not channelNumber or channelNumber < 1 or channelNumber ~= math.floor(channelNumber) then
            return false, "Channel number required for CHANNEL."
        end
        if C_ChatInfo.RegisterAddonMessagePrefix then
            local registered, registerResult = pcall(C_ChatInfo.RegisterAddonMessagePrefix, sender.prefix)
            if not registered then
                return false, registerResult
            end
            if registerResult == false then
                return false, "Could not register addon prefix " .. tostring(sender.prefix) .. "."
            end
        end
        local sendOk, result = pcall(C_ChatInfo.SendAddonMessage, sender.prefix, payload, channel, channelNumber)
        if not sendOk then
            return false, result
        end
        local successValue = Enum and Enum.SendAddonMessageResult and Enum.SendAddonMessageResult.Success
        if result ~= nil and result ~= true and result ~= 0 and (successValue == nil or result ~= successValue) then
            return false, tostring(RESULT_NAMES[result] or result)
        end
        return true, result
    end

    if #payload > 255 then
        return false, "Addon message exceeds 255 bytes; use shorter texture IDs, fewer images, or a shorter template."
    end
    if C_ChatInfo.RegisterAddonMessagePrefix then
        local registered, registerResult = pcall(C_ChatInfo.RegisterAddonMessagePrefix, sender.prefix)
        if not registered then
            return false, registerResult
        end
        if registerResult == false then
            return false, "Could not register addon prefix " .. tostring(sender.prefix) .. "."
        end
    end
    local sendOk, result = pcall(C_ChatInfo.SendAddonMessage, sender.prefix, payload, channel)
    if not sendOk then
        return false, result
    end
    local successValue = Enum and Enum.SendAddonMessageResult and Enum.SendAddonMessageResult.Success
    if result == nil or result == true or result == 0 or (successValue ~= nil and result == successValue) then
        return true, result
    end
    return false, tostring(RESULT_NAMES[result] or result)
end

function SendGargulImage(target, imageText)
    local targetText = strtrim(tostring(target or ""))
    if targetText == "" then
        return false, "Target required for Gargul."
    end
    local aceComm, err, deflate, serializer = GetCommCodecLibs("Gargul")
    if not aceComm then
        return false, err
    end
    local content = {
        checksum = "ImgSender-" .. tostring(time and time() or 0),
        itemLink = imageText,
        itemID = 19019,
        awardedTo = targetText,
        timestamp = time and time() or 0,
    }
    local payload = {
        a = 1,
        b = content,
        c = GetFullPlayerName(),
        d = "ImgSender." .. tostring(time and time() or 0),
        m = "7.7.19",
        v = "999.0.0",
        r = targetText,
    }
    local serializeOk, raw = pcall(serializer.Serialize, serializer, payload)
    if not serializeOk or not raw then
        return false, "LibSerialize Serialize failed: " .. tostring(raw)
    end
    local compressOk, compressed = pcall(deflate.CompressDeflate, deflate, raw, { level = 5 })
    if not compressOk or not compressed then
        return false, "LibDeflate CompressDeflate failed: " .. tostring(compressed)
    end
    local encodeOk, encoded = pcall(deflate.EncodeForWoWAddonChannel, deflate, compressed)
    if not encodeOk or not encoded then
        return false, "LibDeflate EncodeForWoWAddonChannel failed: " .. tostring(encoded)
    end
    local sendOk, result = pcall(aceComm.SendCommMessage, aceComm, "GargulComm2", encoded, "WHISPER", targetText, "BULK")
    if not sendOk then
        return false, result
    end
    return true, result
end

function SendPocMessage(pocType, imageText, target)
    local selectedType = IsValidPocType(pocType) and pocType or DEFAULTS.pocType
    local sender = GetSenderDefinition(selectedType)
    if not sender then
        return false, "Sender unavailable."
    end

    if sender and sender.transport == "template" then
        return SendTemplateAddonMessage(sender, imageText, target)
    end

    if selectedType == "rclc" then
        return SendRCLCImage(target, imageText)
    end
    if selectedType == "gargul" then
        return SendGargulImage(target, imageText)
    end
    if selectedType == "healbot" then
        local encoded, err = EncodeHealBotShareText(imageText)
        if not encoded then
            return false, err
        end
        return SendRawAddonWhisper("HealBot", "L:L~" .. encoded, target)
    end
    if selectedType == "tmw" then
        return SendAceCommWhisper(sender.prefix, ExpandSenderTemplate(sender.template, imageText), "TellMeWhen", target, "NORMAL")
    end

    return false, "Unsupported sender transport."
end

function SendMessage()
    if RejectInvalidImageFields() then
        return
    end

    ImgSenderDB.channel = ImgSenderDB.channel or DEFAULTS.channel
    ImgSenderDB.pocType = IsValidPocType(ImgSenderDB.pocType) and ImgSenderDB.pocType or DEFAULTS.pocType
    ImgSenderDB.target = R.targetBox and strtrim(R.targetBox:GetText() or "") or strtrim(ImgSenderDB.target or "")
    local draftAsset = SaveDraftAsset(GetAssetFromBoxes())
    if selectedAssetIndex and ImgSenderDB.assets and ImgSenderDB.assets[selectedAssetIndex] then
        if ImgSenderDB.assets[selectedAssetIndex].locked == true then
            draftAsset = SaveDraftAsset(ImgSenderDB.assets[selectedAssetIndex])
        else
            ImgSenderDB.assets[selectedAssetIndex] = draftAsset
        end
    end

    local readinessLabel, _, _, canSend, guidance = GetSendReadiness()
    if not canSend then
        SetStatus(guidance or readinessLabel, 1, 0.75, 0.2)
        return
    end

    local target = strtrim(ImgSenderDB.target or "")
    local imageText = GetImageText()
    local assetCount = GetVisibleMessageAssetCount()

    if assetCount == 0 or imageText == "" then
        SetStatus("No visible images to send.", 1, 0.75, 0.2)
        RefreshPreview()
        UpdateAssetButtons()
        return
    end

    local ok, pocResult = SendPocMessage(ImgSenderDB.pocType, imageText, target)
    if ok then
        SetStatus("Sent " .. assetCount .. " image(s) via " .. GetPocTypeLabel(ImgSenderDB.pocType) .. ".", 0.35, 1, 0.35)
    else
        SetStatus("Send failed: " .. tostring(pocResult), 1, 0.75, 0.2)
    end
end

function RefreshAssetPropertiesFromBoxes()
    local draftAsset

    if RejectLockedLayerEdit("edit") then
        return
    end

    draftAsset = GetAssetFromBoxes()
    if DoAssetsMatchForApply(ImgSenderDB, draftAsset) then
        UpdateImageFieldValidation()
        return
    end

    PushEditorHistory("Fields")
    SaveDraftAsset(draftAsset)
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
    UpdateSearchResults()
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

    R.synchronizingFields = true
    SyncEditorField(R.offsetXBox, offsetX, true)
    SyncEditorField(R.offsetYBox, offsetY, true)
    R.synchronizingFields = false

    local asset = SaveDraftAsset(GetAssetFromBoxes())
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

function ApplyCanvasDragSize(width, height, offsetX, offsetY)
    width = ClampIconSize(width)
    height = ClampIconSize(height)

    R.synchronizingFields = true
    SyncEditorField(R.widthBox, width, true)
    SyncEditorField(R.heightBox, height, true)
    if offsetX ~= nil then SyncEditorField(R.offsetXBox, ClampOffset(offsetX), true) end
    if offsetY ~= nil then SyncEditorField(R.offsetYBox, ClampOffset(offsetY), true) end
    R.synchronizingFields = false

    local asset = SaveDraftAsset(GetAssetFromBoxes())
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
    local cursorX, cursorY
    local frameScale, dragScale, deltaX, deltaY
    local resizeModifierActive, controlDown, shiftDown
    local sizeDelta, width, height, baseWidth, baseHeight
    local dominantBase, scaleFactor
    local offsetX, offsetY

    if not R.canvasDragging then
        return
    end
    if IsMouseButtonDown and not IsMouseButtonDown("LeftButton") then
        EndCanvasDrag()
        return
    end

    cursorX, cursorY = GetCursorPosition()
    if not cursorX or not cursorY then
        return
    end
    frameScale = R.canvasDragPixelScale or 1
    dragScale = R.canvasActiveDragScale or R.canvasDragScale or 1
    if dragScale <= 0 then
        dragScale = 1
    end

    deltaX = (cursorX - R.canvasDragStartX) / frameScale / dragScale
    deltaY = (cursorY - R.canvasDragStartY) / frameScale / dragScale
    controlDown = IsControlKeyDown and IsControlKeyDown() or false
    shiftDown = IsShiftKeyDown and IsShiftKeyDown() or false
    resizeModifierActive = controlDown or shiftDown
    if (R.canvasResizeOverlayActive == true) ~= (resizeModifierActive == true) then
        R.canvasResizeOverlayActive = resizeModifierActive == true
        RefreshCanvasPreview()
    end

    if controlDown then
        R.canvasResizeOverlayActive = true
        sizeDelta = math.abs(deltaX) >= math.abs(deltaY) and deltaX or deltaY
        baseWidth = math.max(1, R.canvasDragStartWidth or DEFAULTS.iconWidth)
        baseHeight = math.max(1, R.canvasDragStartHeight or DEFAULTS.iconHeight)
        if math.abs(deltaX) >= math.abs(deltaY) then
            dominantBase = baseWidth
        else
            dominantBase = baseHeight
        end
        scaleFactor = math.max(math.max(1 / baseWidth, 1 / baseHeight),
            math.min(math.min(512 / baseWidth, 512 / baseHeight), 1 + sizeDelta / dominantBase))
        width = ClampIconSize(baseWidth * scaleFactor)
        height = ClampIconSize(baseHeight * scaleFactor)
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
    elseif shiftDown then
        R.canvasResizeOverlayActive = true
        offsetX, offsetY = R.canvasDragStartOffsetX, R.canvasDragStartOffsetY
        if math.abs(deltaX) >= math.abs(deltaY) then
            width = ClampIconSize(R.canvasDragStartWidth + deltaX * (R.canvasDragSideX or 1))
            height = R.canvasDragStartHeight
            if R.canvasDragSideX == -1 then
                offsetX = offsetX + R.canvasDragStartWidth - width
            end
            R.canvasDragMode = "Width"
        else
            width = R.canvasDragStartWidth
            height = ClampIconSize(R.canvasDragStartHeight + deltaY * (R.canvasDragSideY or 1))
            offsetY = offsetY + (height - R.canvasDragStartHeight) / 2 * (R.canvasDragSideY or 1)
            R.canvasDragMode = "Height"
        end

        if width == R.canvasLastWidth and height == R.canvasLastHeight then
            return
        end

        R.canvasLastWidth = width
        R.canvasLastHeight = height
        R.canvasLastOffsetX, R.canvasLastOffsetY = ClampOffset(offsetX), ClampOffset(offsetY)
        ApplyCanvasDragSize(width, height, offsetX, offsetY)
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
    local dragSource, dragLabel, dragMode

    if not R.canvasDragging then
        return
    end

    dragSource = R.canvasDragSource
    dragLabel = R.canvasDragSourceLabel or "Offset"
    R.canvasDragging = false
    R.canvasDragSource = nil
    R.canvasDragSourceLabel = nil
    R.canvasActiveDragScale = nil
    R.canvasDragPixelScale = nil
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
    local cursorX, cursorY
    local dragSource = sourceFrame or R.canvasFrame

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
    if not cursorX or not cursorY then
        return
    end
    R.canvasDragging = true
    R.canvasDragSource = dragSource
    R.canvasDragSourceLabel = sourceLabel or "Offset"
    R.canvasActiveDragScale = sourceScale or R.canvasDragScale or 1
    R.canvasDragPixelScale = dragSource and dragSource.GetEffectiveScale and dragSource:GetEffectiveScale() or 1
    R.canvasDragSideX, R.canvasDragSideY = 1, 1
    if dragSource == R.previewFrame then
        local left, bottom, width, height = GetPreviewAssetBounds(selectedAssetIndex)
        if left then
            local localX = cursorX / R.canvasDragPixelScale - R.previewFrame:GetLeft()
            local localY = cursorY / R.canvasDragPixelScale - R.previewFrame:GetBottom()
            R.canvasDragSideX = localX < left + width / 2 and -1 or 1
            R.canvasDragSideY = localY < bottom + height / 2 and -1 or 1
        end
    end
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
    local name, realm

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

-- Section panels sit above the window backdrop, so a font string created straight
-- on the window is drawn behind them and washes out. Route that text onto the
-- overlay layer instead, keeping the anchor on the original frame.
function OverlayTextParent(parent)
    if parent == R.frame and R.textLayer then
        return R.textLayer
    end
    return parent
end

function MakeLabel(parent, text, x, y)
    local label = OverlayTextParent(parent):CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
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
    local shadow = target:CreateTexture(nil, "BACKGROUND", nil, -8)
    shadow:SetPoint("TOPLEFT", target, "TOPLEFT", offset, -offset)
    shadow:SetPoint("BOTTOMRIGHT", target, "BOTTOMRIGHT", offset, -offset)
    shadow:SetColorTexture(UI.shadow.r, UI.shadow.g, UI.shadow.b, alpha or UI.shadow.a)
    target.softShadow = shadow
    target.softShadowAlpha = alpha or UI.shadow.a
    return shadow
end

function GetSavedFrameSize()
    local width = tonumber(ImgSenderDB and ImgSenderDB.frameWidth) or UI.frameWidth
    local height = tonumber(ImgSenderDB and ImgSenderDB.frameHeight) or UI.frameHeight
    width = math.max(UI.minFrameWidth, math.min(UI.maxFrameWidth, width))
    height = math.max(UI.minFrameHeight, math.min(UI.maxFrameHeight, height))
    return width, height
end

-- Keep the deliberately dense desktop layout usable on smaller UIParent sizes.
-- The internal coordinates stay stable so resizing and the picker grid remain
-- predictable; only the rendered frame is scaled to fit the available viewport.
function ApplyFrameScale(frame)
    if not frame or not UIParent or not UIParent.GetWidth or not UIParent.GetHeight then
        return
    end

    local frameWidth = math.max(1, frame:GetWidth() or UI.frameWidth)
    local frameHeight = math.max(1, frame:GetHeight() or UI.frameHeight)
    local viewportWidth = UIParent:GetWidth() or 0
    local viewportHeight = UIParent:GetHeight() or 0
    local scale = 1
    if viewportWidth > 0 then
        scale = math.min(scale, math.max(0.1, (viewportWidth - 24) / frameWidth))
    end
    if viewportHeight > 0 then
        scale = math.min(scale, math.max(0.1, (viewportHeight - 24) / frameHeight))
    end
    frame:SetScale(math.min(1, scale))
end

function ApplyFrameResizeBounds(frame)
    if frame.SetResizeBounds then
        frame:SetResizeBounds(UI.minFrameWidth, UI.minFrameHeight, UI.maxFrameWidth, UI.maxFrameHeight)
        return
    end

    -- Pre-10.x clients split the bounds across two calls.
    if frame.SetMinResize then
        frame:SetMinResize(UI.minFrameWidth, UI.minFrameHeight)
    end
    if frame.SetMaxResize then
        frame:SetMaxResize(UI.maxFrameWidth, UI.maxFrameHeight)
    end
end

function SaveFrameSize()
    if not R.frame or not ImgSenderDB then
        return
    end

    ImgSenderDB.frameWidth = math.floor(R.frame:GetWidth() + 0.5)
    ImgSenderDB.frameHeight = math.floor(R.frame:GetHeight() + 0.5)
end

function ResetFrameSize()
    if not R.frame then
        return
    end

    R.frame:SetSize(UI.frameWidth, UI.frameHeight)
    SaveFrameSize()
    if LayoutIconGrid() then
        UpdateSearchResults()
    end
    SetStatus("Window size reset.", 0.35, 1, 0.35)
end

function CreateResizeGrip(parent)
    grip = CreateFrame("Button", nil, parent)
    RaiseFrameAboveChrome(grip, parent, 60)
    grip:SetSize(16, 16)
    grip:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", -3, 3)
    grip:EnableMouse(true)
    grip:RegisterForClicks("LeftButtonUp", "RightButtonUp")

    -- Three stacked hairlines read as a grip without needing an art asset.
    grip.lines = {}
    for index = 1, 3 do
        line = grip:CreateTexture(nil, "ARTWORK")
        line:SetPoint("BOTTOMRIGHT", grip, "BOTTOMRIGHT", -1, 1 + (index - 1) * 4)
        line:SetSize(13 - (index - 1) * 4, 1)
        line:SetColorTexture(UI.muted.r, UI.muted.g, UI.muted.b, 0.45)
        grip.lines[index] = line
    end

    grip:SetScript("OnEnter", function(self)
        for _, line in ipairs(self.lines) do
            line:SetColorTexture(UI.accent.r, UI.accent.g, UI.accent.b, 0.95)
        end
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        GameTooltip:SetText("Resize")
        GameTooltip:AddLine("Drag to resize the window. Right-click to reset it to the default size.", 0.8, 0.8, 0.8, true)
        GameTooltip:Show()
    end)

    grip:SetScript("OnLeave", function(self)
        for _, line in ipairs(self.lines) do
            line:SetColorTexture(UI.muted.r, UI.muted.g, UI.muted.b, 0.45)
        end
        GameTooltip:Hide()
    end)

    grip:SetScript("OnMouseDown", function(_, button)
        if button == "LeftButton" then
            parent:StartSizing("BOTTOMRIGHT")
        end
    end)

    grip:SetScript("OnMouseUp", function(_, button)
        parent:StopMovingOrSizing()
        if button == "RightButton" then
            ResetFrameSize()
        else
            SaveFrameSize()
        end
    end)

    return grip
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
    local section = CreateFrame("Frame", nil, parent, "BackdropTemplate")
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
    local editBox = CreateFrame("EditBox", nil, parent, "BackdropTemplate")
    RaiseFrameAboveChrome(editBox, parent, 35)
    editBox:SetSize(width, height)
    editBox:SetAutoFocus(false)
    editBox:SetFontObject(ChatFontNormal)
    local inset = width < 50 and 5 or 9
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
        if self.validationKind and UpdateImageFieldValidation and not R.synchronizingFields and not self.validationUpdateBusy then
            self.validationUpdateBusy = true
            UpdateImageFieldValidation()
            if UpdateAssetButtons then
                UpdateAssetButtons()
            end
            self.validationUpdateBusy = nil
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
    local button = CreateFrame("Button", nil, parent, "BackdropTemplate")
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
    local capsule = CreateFrame("Frame", nil, parent, "BackdropTemplate")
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
        local color = enabled and UI.text or UI.muted
        button.label:SetTextColor(color.r, color.g, color.b, enabled and color.a or 0.62)
        button.label:SetAlpha(1)
    end
    button:EnableMouse(true)
    if not button.disabledHelpFrame then
        local helpFrame = CreateFrame("Frame", nil, button)
        helpFrame:SetAllPoints(button)
        helpFrame:SetFrameLevel((button:GetFrameLevel() or 0) + 1)
        helpFrame:EnableMouse(true)
        helpFrame:SetScript("OnEnter", function()
            GameTooltip:SetOwner(helpFrame, "ANCHOR_RIGHT")
            GameTooltip:SetText(button.tooltipTitle or button:GetText() or "Unavailable")
            if button.tooltipBody and button.tooltipBody ~= "" then
                GameTooltip:AddLine(button.tooltipBody, 0.8, 0.8, 0.8, true)
            end
            GameTooltip:Show()
        end)
        helpFrame:SetScript("OnLeave", function()
            GameTooltip:Hide()
        end)
        button.disabledHelpFrame = helpFrame
    end
    if enabled then
        button.disabledHelpFrame:Hide()
    else
        button.disabledHelpFrame:Show()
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
    local chip = CreateFrame("Frame", nil, parent, "BackdropTemplate")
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
    local chip = CreateFrame("Frame", nil, parent, "BackdropTemplate")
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
    local readinessLabel, readinessAccent, _, canSend = GetSendReadiness()

    local totalCount = #(ImgSenderDB.assets or {})
    local visibleCount = GetVisibleMessageAssetCount()
    local messageAccent = UI.muted
    if totalCount > 0 and visibleCount == 0 then
        messageAccent = UI.danger
    elseif totalCount >= MAX_MESSAGE_IMAGES then
        messageAccent = UI.accent2
    end

    local payloadLength = #GetPayload()
    local payloadAccent = UI.muted
    if payloadLength >= 240 then
        payloadAccent = UI.danger
    elseif payloadLength >= 180 then
        payloadAccent = UI.accent2
    end
    if R.payloadHudChip then
        SetInfoChip(R.payloadHudChip, payloadLength .. " B", payloadAccent)
        R.payloadHudChip.tooltipTitle = "Message size"
        R.payloadHudChip.tooltipBody = "Current route payload: " .. payloadLength .. " bytes. Raw addon routes use their delivery limit; AceComm routes may fragment. Image geometry does not necessarily shorten a texture tag."
    end
    UpdatePayloadPanel()

    local selectedAsset = selectedAssetIndex and ImgSenderDB.assets and ImgSenderDB.assets[selectedAssetIndex]
    local imageBadge = selectedAssetIndex and ("Editing image " .. selectedAssetIndex) or "Editing draft"
    local imageAccent = UI.muted
    if selectedAsset and selectedAsset.visible == false then
        imageBadge = imageBadge .. " (hidden)"
        imageAccent = UI.danger
    elseif selectedAsset and selectedAsset.locked then
        imageBadge = imageBadge .. " (locked)"
        imageAccent = UI.accent2
    end
    local fieldsValid, fieldGuidance = IsImageFieldStateValid()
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

    local messageBadge
    if totalCount == 0 then
        messageBadge = "No images added yet"
    elseif visibleCount == totalCount then
        messageBadge = totalCount .. " of " .. MAX_MESSAGE_IMAGES .. " images"
    else
        messageBadge = visibleCount .. " of " .. totalCount .. " shown"
    end

    SetSectionState(R.deliverySection, readinessLabel, canSend and UI.success or readinessAccent, true)
    SetSectionState(R.imageSection, imageBadge, imageAccent, true)
    SetSectionState(R.messageSection, messageBadge, messageAccent, totalCount > 0)
    SetSectionState(R.pickerSection, GetPickerBadgeText(), UI.muted, true)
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
    local button = MakeButton(parent, text, width, 26)
    StyleButton(button, "quiet")

    button.selectAccent = UI.accent

    -- A small dot on the left carries the route colour; the label is left-aligned
    -- like a real select control, with a caret pinned to the right edge.
    button.selectDot = button:CreateTexture(nil, "OVERLAY")
    button.selectDot:SetPoint("LEFT", button, "LEFT", 10, 0)
    button.selectDot:SetSize(6, 6)
    button.selectDot:SetColorTexture(UI.accent.r, UI.accent.g, UI.accent.b, 1)

    local function AnchorLabel(yOffset)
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
    button:RegisterForClicks("LeftButtonUp")
    button:EnableMouse(true)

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
    local button = MakeSelectButton(parent, ImgSenderDB.channel or DEFAULTS.channel, 178)
    ApplySelectAccent(button, GetChatPreviewColor(ImgSenderDB.channel or DEFAULTS.channel, false))
    local menu = CreateFrame("Frame", ADDON_NAME .. "ChannelDropDown", button, "UIDropDownMenuTemplate")
    RaiseFrameAboveChrome(menu, button, 80)
    menu:SetFrameStrata("DIALOG")
    menu:SetPoint("TOPLEFT", button, "BOTTOMLEFT", -16, 0)
    menu:Hide()
    button.menu = menu
    UIDropDownMenu_SetWidth(menu, 150)

    UIDropDownMenu_Initialize(menu, function(self, level)
        for _, channel in ipairs(VALID_CHANNELS) do
            local color = GetChatPreviewColor(channel, false)
            local info = UIDropDownMenu_CreateInfo()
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
    local button = MakeSelectButton(parent, GetPocTypeLabel(ImgSenderDB.pocType or DEFAULTS.pocType), 206)
    ApplySelectAccent(button, (ImgSenderDB.pocType or DEFAULTS.pocType) == "mrt" and UI.accent or UI.accent3)
    local menu = CreateFrame("Frame", ADDON_NAME .. "PocTypeDropDown", button, "UIDropDownMenuTemplate")
    RaiseFrameAboveChrome(menu, button, 80)
    menu:SetFrameStrata("DIALOG")
    menu:SetPoint("TOPLEFT", button, "BOTTOMLEFT", -16, 0)
    menu:Hide()
    button.menu = menu
    UIDropDownMenu_SetWidth(menu, 175)

    UIDropDownMenu_Initialize(menu, function(self, level)
        for _, pocType in ipairs(GetSenderDefinitions()) do
            local color = pocType.key == "mrt" and UI.accent or UI.accent3
            local info = UIDropDownMenu_CreateInfo()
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
    local button = MakeSelectButton(parent, "Saved", 124)
    ApplySelectAccent(button, UI.accent3)
    AddTooltip(button, "Saved messages", "Save the current image message or load a saved message.")
    local menu = CreateFrame("Frame", ADDON_NAME .. "SavedMessageDropDown", button, "UIDropDownMenuTemplate")
    RaiseFrameAboveChrome(menu, button, 80)
    menu:SetFrameStrata("DIALOG")
    menu:SetPoint("TOPLEFT", button, "BOTTOMLEFT", -16, 0)
    menu:Hide()
    button.menu = menu
    UIDropDownMenu_SetWidth(menu, 205)

    UIDropDownMenu_Initialize(menu, function(self, level)
        NormalizeSavedMessages()
        local info = UIDropDownMenu_CreateInfo()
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
    local button = MakeSelectButton(parent, "New sender", 190)
    local menu = CreateFrame("Frame", ADDON_NAME .. "CustomSenderDropDown", button, "UIDropDownMenuTemplate")
    RaiseFrameAboveChrome(menu, button, 80)
    menu:SetFrameStrata("DIALOG")
    menu:SetPoint("TOPLEFT", button, "BOTTOMLEFT", -16, 0)
    menu:Hide()
    button.menu = menu
    UIDropDownMenu_SetWidth(menu, 205)
    UIDropDownMenu_Initialize(menu, function(self, level)
        local info = UIDropDownMenu_CreateInfo()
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
    local name = strtrim(R.customSenderNameBox and R.customSenderNameBox:GetText() or "")
    local prefix = strtrim(R.customSenderPrefixBox and R.customSenderPrefixBox:GetText() or "")
    local template = tostring(R.customSenderTemplateBox and R.customSenderTemplateBox:GetText() or "")
    if name == "" or prefix == "" or template == "" then
        SetStatus("Enter a sender name, prefix, and message.", 1, 0.75, 0.2)
        return
    end
    if not string.match(prefix, "^[A-Za-z0-9_%-]+$") or #prefix > 16 then
        SetStatus("Prefix must be 1-16 letters, numbers, _ or -.", 1, 0.75, 0.2)
        return
    end
    if not string.find(template, "{{image}}", 1, true) then
        SetStatus("Message must contain {{image}}.", 1, 0.75, 0.2)
        return
    end

    if #template > 255 then
        SetStatus("Template must be 255 characters or fewer.", 1, 0.75, 0.2)
        return
    end
    ImgSenderDB.customSenders = ImgSenderDB.customSenders or {}
    local senderIndex = GetCustomSenderIndex()
    local sender = senderIndex and ImgSenderDB.customSenders[senderIndex]
    if C_ChatInfo and C_ChatInfo.RegisterAddonMessagePrefix then
        local registered, registerResult = pcall(C_ChatInfo.RegisterAddonMessagePrefix, prefix)
        if not registered then
            SetStatus("Could not register addon prefix: " .. tostring(registerResult), 1, 0.75, 0.2)
            return
        end
        if registerResult == false then
            SetStatus("Could not register addon prefix " .. prefix .. ".", 1, 0.75, 0.2)
            return
        end
    end
    if not sender then
        if #ImgSenderDB.customSenders >= 24 then
            SetStatus("Custom sender limit reached.", 1, 0.75, 0.2)
            return
        end
        local nextKey = 1
        for _, existingSender in ipairs(ImgSenderDB.customSenders) do
            local existingKey = type(existingSender) == "table" and tostring(existingSender.key or "") or ""
            local existingNumber = tonumber(string.match(existingKey, "^custom_(%d+)$"))
            if existingNumber and existingNumber >= nextKey then
                nextKey = existingNumber + 1
            end
        end
        senderIndex = #ImgSenderDB.customSenders + 1
        sender = { key = "custom_" .. tostring(nextKey) }
        ImgSenderDB.customSenders[senderIndex] = sender
        R.customSenderIndex = senderIndex
    elseif not sender.key or sender.key == "" then
        sender.key = "custom_sender_" .. tostring(senderIndex)
    end
    sender.label = string.sub(name, 1, 48)
    sender.prefix = prefix
    sender.template = template
    sender.transport = "template"
    local currentPocType = tostring(ImgSenderDB.pocType or "")
    if not IsValidPocType(ImgSenderDB.pocType) or string.sub(currentPocType, 1, 7) == "custom_" then
        ImgSenderDB.pocType = sender.key
    end
    RefreshCustomSenderManager()
    RefreshPocTypeDropdown()
    UpdateDeliverySummary()
    SetStatus("Saved custom sender.", 0.35, 1, 0.35)
end

function DeleteCustomSender()
    local senderIndex = GetCustomSenderIndex()
    if not senderIndex then
        SetStatus("Select a custom sender first.", 1, 0.75, 0.2)
        return
    end
    local sender = ImgSenderDB.customSenders and ImgSenderDB.customSenders[senderIndex]
    if not sender then
        R.customSenderIndex = nil
        RefreshCustomSenderManager()
        return
    end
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

-- Grid tiles are pooled rather than fixed: the window is resizable, so the number
-- of columns and rows is whatever fits the picker section at its current size.
ICON_TILE_SIZE = 36
ICON_TILE_GAP_X = 11
ICON_TILE_GAP_Y = 8
ICON_GRID_TOP = -142
ICON_GRID_MAX_TILES = 600

function AcquireResultButton(index)
    if resultButtons[index] then
        return resultButtons[index]
    end

    local gridParent = R.pickerSection
    local button = CreateFrame("Button", nil, gridParent, "BackdropTemplate")
    RaiseFrameAboveChrome(button, gridParent, 40)
    button:SetSize(ICON_TILE_SIZE, ICON_TILE_SIZE)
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

    -- Filled in on every repaint rather than replaced, because a page of the
    -- catalog would otherwise allocate a table per tile per keystroke.
    button.iconCache = {}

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
        GameTooltip:AddLine(self.icon.source == "saved" and "Saved icon" or GetPickerGroupLabel(self.icon.group), 0.9, 0.75, 0.45, true)
        if self.icon.source == "catalog" then
            GameTooltip:AddLine("Interface\\Icons\\" .. self.icon.name, 0.8, 0.8, 0.8, true)
        end
        GameTooltip:AddLine(tostring(self.icon.path), 0.8, 0.8, 0.8, true)
        GameTooltip:Show()
    end)

    button:SetScript("OnLeave", function(self)
        RestoreTileRestState(self)
        GameTooltip:Hide()
    end)

    resultButtons[index] = button
    return button
end

-- Returns true when the grid shape changed, so callers know to repaint it.
function LayoutIconGrid()
    if not R.frame or not R.pickerSection then
        return false
    end

    -- Derive from the window rather than the section: during the first layout the
    -- section's own size has not been resolved yet.
    local gridAvailable = R.frame:GetWidth() - UI.columnRight - UI.edgePad - UI.sectionPad * 2
    local gridHeight = R.frame:GetHeight() + UI.contentTop - UI.contentBottomInset + ICON_GRID_TOP - UI.sectionPad

    local columns = math.max(1, math.floor((gridAvailable + ICON_TILE_GAP_X) / (ICON_TILE_SIZE + ICON_TILE_GAP_X)))
    local rows = math.max(1, math.floor((gridHeight + ICON_TILE_GAP_Y) / (ICON_TILE_SIZE + ICON_TILE_GAP_Y)))
    while rows > 1 and columns * rows > ICON_GRID_MAX_TILES do
        rows = rows - 1
    end

    if columns == R.gridColumns and rows == R.gridRows then
        return false
    end

    R.gridColumns = columns
    R.gridRows = rows
    R.gridCapacity = columns * rows

    -- Centre whatever slack is left over so the grid does not hug one edge.
    local gridSpanned = columns * ICON_TILE_SIZE + (columns - 1) * ICON_TILE_GAP_X
    local gridStartX = UI.sectionPad + math.max(0, math.floor((gridAvailable - gridSpanned) / 2))

    for index = 1, R.gridCapacity do
        local button = AcquireResultButton(index)
        local column = (index - 1) % columns
        local row = math.floor((index - 1) / columns)
        button:ClearAllPoints()
        button:SetPoint("TOPLEFT", R.pickerSection, "TOPLEFT",
            gridStartX + column * (ICON_TILE_SIZE + ICON_TILE_GAP_X),
            ICON_GRID_TOP - row * (ICON_TILE_SIZE + ICON_TILE_GAP_Y))
    end

    for index = R.gridCapacity + 1, #resultButtons do
        resultButtons[index]:Hide()
    end

    return true
end

function CreateResultGrid(parent)
    LayoutIconGrid()

    R.pickerEmptyFrame = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    RaiseFrameAboveChrome(R.pickerEmptyFrame, parent, 10)
    R.pickerEmptyFrame:SetPoint("TOP", parent, "TOP", 0, ICON_GRID_TOP - 40)
    R.pickerEmptyFrame:SetSize(380, 44)
    R.pickerEmptyFrame:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Buttons\\WHITE8X8",
        edgeSize = 1,
        insets = { left = 1, right = 1, top = 1, bottom = 1 },
    })
    R.pickerEmptyFrame:SetBackdropColor(UI.field.r, UI.field.g, UI.field.b, 0.8)
    R.pickerEmptyFrame:SetBackdropBorderColor(UI.borderSoft.r, UI.borderSoft.g, UI.borderSoft.b, UI.borderSoft.a)
    R.pickerEmptyFrame:Hide()

    R.pickerEmptyText = R.pickerEmptyFrame:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    R.pickerEmptyText:SetPoint("CENTER", R.pickerEmptyFrame, "CENTER", 0, 0)
    R.pickerEmptyText:SetWidth(352)
    R.pickerEmptyText:SetJustifyH("CENTER")
    R.pickerEmptyText:SetTextColor(UI.muted.r, UI.muted.g, UI.muted.b, UI.muted.a)
    R.pickerEmptyText:Hide()
end

function CreateAssetSlots(parent)
    local startX = 16
    local startY = 12
    local size = 40
    local spacing = 10

    for index = 1, MAX_MESSAGE_IMAGES do
        local button = CreateFrame("Button", nil, parent, "BackdropTemplate")
        RaiseFrameAboveChrome(button, parent, 40)
        button.transparentSlot = true
        button:SetSize(size, size)
        button:SetPoint("BOTTOMLEFT", parent, "BOTTOMLEFT", startX + (index - 1) * (size + spacing), startY)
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
        button.labelBorder:SetSize(18, 18)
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
        button.labelFrame:SetSize(18, 18)
        button.labelFrame:EnableMouse(false)

        button.labelBg = button.labelFrame:CreateTexture(nil, "BACKGROUND")
        button.labelBg:SetPoint("TOPLEFT", button.labelFrame, "TOPLEFT", 1, -1)
        button.labelBg:SetPoint("BOTTOMRIGHT", button.labelFrame, "BOTTOMRIGHT", -1, 1)
        button.labelBg:SetColorTexture(0, 0, 0, 0.96)

        button.label = button.labelFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        if button.label.SetDrawLayer then
            button.label:SetDrawLayer("OVERLAY", 7)
        end
        button.label:SetPoint("CENTER", button.labelBg, "CENTER", 0, 0)
        button.label:SetText(index)
        button.label:SetWidth(16)
        button.label:SetJustifyH("CENTER")
        button.label:SetShadowColor(0, 0, 0, 0.9)
        button.label:SetShadowOffset(1, -1)
        button.labelBorder:Show()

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
    R.frame:SetSize(GetSavedFrameSize())
    ApplyFrameScale(R.frame)
    if R.frame.SetClampedToScreen then
        R.frame:SetClampedToScreen(true)
    end
    R.frame:SetPoint("CENTER")
    R.frame:SetMovable(true)
    R.frame:SetResizable(true)
    ApplyFrameResizeBounds(R.frame)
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
    R.frame:RegisterEvent("UI_SCALE_CHANGED")
    R.frame:RegisterEvent("DISPLAY_SIZE_CHANGED")
    R.frame:SetScript("OnEvent", function(self)
        ApplyFrameScale(self)
        if LayoutIconGrid() then
            UpdateSearchResults()
        end
    end)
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
    -- Labels and helper text live here, above the section panels, so nothing
    -- draws over them. Editboxes (+35) and buttons (+40) still sit on top.
    R.textLayer = CreateFrame("Frame", nil, R.frame)
    RaiseFrameAboveChrome(R.textLayer, R.frame, 12)
    R.textLayer:SetAllPoints(R.frame)
    R.textLayer:EnableMouse(false)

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
    R.subtitleText:SetText("Image composer")
    R.subtitleText:SetTextColor(UI.muted.r, UI.muted.g, UI.muted.b, UI.muted.a)

    inspectorChips = {}

    R.closeButton = MakeButton(R.frame, "Close", 58, 24)
    StyleButton(R.closeButton, "quiet")
    AddTooltip(R.closeButton, "Close", "Hide the ImgSender window. Reopen it with /img.")
    R.closeButton:SetPoint("TOPRIGHT", R.frame, "TOPRIGHT", -20, -16)
    R.closeButton:SetScript("OnClick", function()
        R.frame:Hide()
    end)

    -- Left column: the composer, fixed width because it is a form. Its last
    -- section and the picker column are pinned to the frame bottom, so height
    -- the user drags in goes to the two panels that can actually use it.
    R.deliverySection = MakeSection(R.frame, "Send to", 18, -60, 760, 98)
    R.imageSection = MakeSection(R.frame, "Image", 18, -174, 760, 200)
    -- The preview and the slots are one panel: the preview is the message, and
    -- the slots are the images in it. Splitting them drew a divider through a
    -- single idea and spent a header row saying so.
    R.messageSection = MakeSection(R.frame, "Message", 18, -390, 760, 270)
    R.messageSection:SetPoint("BOTTOMRIGHT", R.frame, "BOTTOMLEFT", 778, UI.contentBottomInset)

    R.pickerSection = MakeSection(R.frame, "Icons", UI.columnRight, -60, 468, 600)
    R.pickerSection:SetPoint("BOTTOMRIGHT", R.frame, "BOTTOMRIGHT", -UI.edgePad, UI.contentBottomInset)

    MakeLabel(R.frame, "Channel", 34, -94)
    R.channelDropdown = CreateChannelDropdown(R.frame)
    R.channelDropdown:SetPoint("TOPLEFT", R.frame, "TOPLEFT", 34, -110)
    AddTooltip(R.channelDropdown, "Channel", "Which chat channel the message travels through.")

    MakeLabel(R.frame, "Addon", 224, -94)
    R.pocTypeDropdown = CreatePocTypeDropdown(R.frame)
    R.pocTypeDropdown:SetPoint("TOPLEFT", R.frame, "TOPLEFT", 224, -110)
    AddTooltip(R.pocTypeDropdown, "Receiving addon", "Which addon's message format to use, so the receiver renders the image.")

    R.customSenderButton = MakeButton(R.frame, "Custom...", 76, 26)
    StyleButton(R.customSenderButton, "quiet")
    AddTooltip(R.customSenderButton, "Custom senders", "Add your own addon prefix and message template using {{image}}.")
    R.customSenderButton:SetPoint("TOPLEFT", R.frame, "TOPLEFT", 436, -110)
    R.customSenderButton:SetScript("OnClick", function()
        ToggleCustomSenderManager()
    end)

    R.deliverySummaryText = R.textLayer:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    R.deliverySummaryText:SetPoint("TOPLEFT", R.frame, "TOPLEFT", 34, -140)
    R.deliverySummaryText:SetWidth(500)
    R.deliverySummaryText:SetJustifyH("LEFT")
    R.deliverySummaryText:SetTextColor(UI.muted.r, UI.muted.g, UI.muted.b, UI.muted.a)

    R.targetLabel = MakeLabel(R.frame, "Target", 528, -94)
    R.targetBox = MakeEditBox(R.frame, 148, 26, "player or channel")
    R.targetBox.ownerSection = R.deliverySection
    R.targetBox:SetPoint("TOPLEFT", R.frame, "TOPLEFT", 528, -110)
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
    R.useTargetButton:SetPoint("TOPLEFT", R.frame, "TOPLEFT", 684, -110)
    R.useTargetButton:SetScript("OnClick", SetTargetToCurrentTarget)

    -- Capsules sit 10px inside the section on both sides; their controls keep a
    -- 6px inner margin, so every row ends flush at x = 762.
    R.iconPropertyCapsule = MakeToolbarCapsule(R.frame, 28, -224, 740, 38)
    R.geometryPropertyCapsule = MakeToolbarCapsule(R.frame, 28, -284, 740, 38)
    R.stylePropertyCapsule = MakeToolbarCapsule(R.frame, 28, -328, 740, 34)

    MakeLabel(R.frame, "Icon", 34, -208)
    R.iconBox = MakeEditBox(R.frame, 456, 26, "Pick an icon below, or paste a texture path or file ID")
    R.iconBox.ownerSection = R.imageSection
    R.iconBox.validationKind = "icon"
    R.iconBox:SetPoint("TOPLEFT", R.frame, "TOPLEFT", 34, -230)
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
    R.applyAssetButton:SetPoint("TOPLEFT", R.frame, "TOPLEFT", 498, -230)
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
    R.addAssetButton:SetPoint("TOPLEFT", R.frame, "TOPLEFT", 590, -230)
    R.addAssetButton:SetScript("OnClick", function()
        if AddMessageAsset() then
            SetStatus("Added image " .. selectedAssetIndex .. ".", 0.35, 1, 0.35)
        end
    end)

    R.clearButton = MakeButton(R.frame, "Clear", 82, 26)
    StyleButton(R.clearButton, "quiet")
    AddTooltip(R.clearButton, "Clear unavailable", "Add an image before clearing the message.")
    R.clearButton:SetPoint("TOPLEFT", R.frame, "TOPLEFT", 680, -230)
    R.clearButton:SetScript("OnClick", function()
        ClearMessageAssets()
        SetStatus("Message cleared.", 0.35, 1, 0.35)
    end)

    MakeLabel(R.frame, "Width", 34, -268)
    R.widthBox = MakeEditBox(R.frame, 58, 26, "64")
    R.widthBox.ownerSection = R.imageSection
    R.widthBox.validationKind = "size"
    R.widthBox:SetPoint("TOPLEFT", R.frame, "TOPLEFT", 34, -290)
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
        local value = ClampIconSize((tonumber(R.widthBox:GetText()) or ImgSenderDB.iconWidth or DEFAULTS.iconWidth) + direction * GetWheelStep(1, 8))
        R.widthBox:SetText(tostring(value))
        RefreshSizeFromBox("width")
    end)

    MakeLabel(R.frame, "Height", 124, -268)
    R.heightBox = MakeEditBox(R.frame, 58, 26, "64")
    R.heightBox.ownerSection = R.imageSection
    R.heightBox.validationKind = "size"
    R.heightBox:SetPoint("TOPLEFT", R.frame, "TOPLEFT", 124, -290)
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
        local value = ClampIconSize((tonumber(R.heightBox:GetText()) or ImgSenderDB.iconHeight or DEFAULTS.iconHeight) + direction * GetWheelStep(1, 8))
        R.heightBox:SetText(tostring(value))
        RefreshSizeFromBox("height")
    end)

    MakeLabel(R.frame, "X", 214, -268)
    R.offsetXBox = MakeEditBox(R.frame, 42, 26, "0")
    R.offsetXBox.ownerSection = R.imageSection
    R.offsetXBox.validationKind = "offset"
    R.offsetXBox:SetPoint("TOPLEFT", R.frame, "TOPLEFT", 214, -290)
    R.offsetXBox:SetScript("OnEnterPressed", function(self)
        RefreshAssetPropertiesFromBoxes()
        self:ClearFocus()
    end)
    R.offsetXBox:SetScript("OnEditFocusLost", RefreshAssetPropertiesFromBoxes)
    AttachPropertyWheel(R.offsetXBox, "Offset X", "Type a horizontal offset for the active image.", function(direction)
        local step = GetWheelStep(1, 5)
        local offsetX = (tonumber(R.offsetXBox:GetText()) or ImgSenderDB.iconOffsetX or DEFAULTS.iconOffsetX) + direction * step
        local offsetY = tonumber(R.offsetYBox and R.offsetYBox:GetText()) or ImgSenderDB.iconOffsetY or DEFAULTS.iconOffsetY
        SetOffsetValues(offsetX, offsetY)
    end)

    local nudgeLeftButton = MakeButton(R.frame, "<", 24, 26)
    StyleButton(nudgeLeftButton, "quiet")
    AddTooltip(nudgeLeftButton, "Nudge left", "Move the image 1 pixel left.")
    nudgeLeftButton:SetPoint("TOPLEFT", R.frame, "TOPLEFT", 264, -290)
    nudgeLeftButton:SetScript("OnClick", function()
        NudgeOffset(-1, 0)
    end)
    nudgeButtons[#nudgeButtons + 1] = nudgeLeftButton

    local nudgeRightButton = MakeButton(R.frame, ">", 24, 26)
    StyleButton(nudgeRightButton, "quiet")
    AddTooltip(nudgeRightButton, "Nudge right", "Move the image 1 pixel right.")
    nudgeRightButton:SetPoint("TOPLEFT", R.frame, "TOPLEFT", 294, -290)
    nudgeRightButton:SetScript("OnClick", function()
        NudgeOffset(1, 0)
    end)
    nudgeButtons[#nudgeButtons + 1] = nudgeRightButton

    MakeLabel(R.frame, "Y", 340, -268)
    R.offsetYBox = MakeEditBox(R.frame, 42, 26, "0")
    R.offsetYBox.ownerSection = R.imageSection
    R.offsetYBox.validationKind = "offset"
    R.offsetYBox:SetPoint("TOPLEFT", R.frame, "TOPLEFT", 340, -290)
    R.offsetYBox:SetScript("OnEnterPressed", function(self)
        RefreshAssetPropertiesFromBoxes()
        self:ClearFocus()
    end)
    R.offsetYBox:SetScript("OnEditFocusLost", RefreshAssetPropertiesFromBoxes)
    AttachPropertyWheel(R.offsetYBox, "Offset Y", "Type a vertical offset for the active image.", function(direction)
        local step = GetWheelStep(1, 5)
        local offsetX = tonumber(R.offsetXBox and R.offsetXBox:GetText()) or ImgSenderDB.iconOffsetX or DEFAULTS.iconOffsetX
        local offsetY = (tonumber(R.offsetYBox:GetText()) or ImgSenderDB.iconOffsetY or DEFAULTS.iconOffsetY) + direction * step
        SetOffsetValues(offsetX, offsetY)
    end)

    local nudgeUpButton = MakeButton(R.frame, "^", 24, 26)
    StyleButton(nudgeUpButton, "quiet")
    AddTooltip(nudgeUpButton, "Nudge up", "Move the image 1 pixel up.")
    nudgeUpButton:SetPoint("TOPLEFT", R.frame, "TOPLEFT", 390, -290)
    nudgeUpButton:SetScript("OnClick", function()
        NudgeOffset(0, 1)
    end)
    nudgeButtons[#nudgeButtons + 1] = nudgeUpButton

    local nudgeDownButton = MakeButton(R.frame, "v", 24, 26)
    StyleButton(nudgeDownButton, "quiet")
    AddTooltip(nudgeDownButton, "Nudge down", "Move the image 1 pixel down.")
    nudgeDownButton:SetPoint("TOPLEFT", R.frame, "TOPLEFT", 420, -290)
    nudgeDownButton:SetScript("OnClick", function()
        NudgeOffset(0, -1)
    end)
    nudgeButtons[#nudgeButtons + 1] = nudgeDownButton

    local centerOffsetButton = MakeButton(R.frame, "0", 24, 26)
    StyleButton(centerOffsetButton, "quiet")
    AddTooltip(centerOffsetButton, "Center offset", "Reset X and Y offsets to 0.")
    centerOffsetButton:SetPoint("TOPLEFT", R.frame, "TOPLEFT", 450, -290)
    centerOffsetButton:SetScript("OnClick", ResetOffset)
    nudgeButtons[#nudgeButtons + 1] = centerOffsetButton

    MakeLabel(R.frame, "Zoom", 504, -268)
    R.zoomBox = MakeEditBox(R.frame, 46, 26, "100")
    R.zoomBox.ownerSection = R.imageSection
    R.zoomBox.validationKind = "zoom"
    R.zoomBox:SetPoint("TOPLEFT", R.frame, "TOPLEFT", 504, -290)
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

    MakeLabel(R.frame, "Flip", 562, -268)
    R.transformButtons = {}
    local transformX = 562
    for _, transformSpec in ipairs({
        { value = "normal", text = "None", width = 44, title = "No flip", body = "Show the image the right way round." },
        { value = "flipH", text = "H", width = 22, title = "Flip horizontally", body = "Mirror the image left to right." },
        { value = "flipV", text = "V", width = 22, title = "Flip vertically", body = "Mirror the image top to bottom." },
        { value = "flip180", text = "180", width = 32, title = "Rotate 180", body = "Mirror the image both ways, as if turned upside down." },
    }) do
        local transformButton = MakeButton(R.frame, transformSpec.text, transformSpec.width, 26)
        StyleButton(transformButton, "quiet")
        transformButton.transformValue = transformSpec.value
        transformButton:SetPoint("TOPLEFT", R.frame, "TOPLEFT", transformX, -290)
        AddTooltip(transformButton, transformSpec.title, transformSpec.body)
        transformButton:SetScript("OnClick", function(self)
            SetAssetTransform(self.transformValue, "Transform")
        end)
        R.transformButtons[#R.transformButtons + 1] = transformButton
        transformX = transformX + transformSpec.width + 4
    end

    MakeLabel(R.frame, "Tint", 708, -268)
    R.tintSwatchFrame = CreateFrame("Button", nil, R.frame, "BackdropTemplate")
    RaiseFrameAboveChrome(R.tintSwatchFrame, R.frame, 40)
    -- Reads as a colour bar rather than a lone chip, and squares off the row.
    R.tintSwatchFrame:SetSize(54, 26)
    R.tintSwatchFrame:SetPoint("TOPLEFT", R.frame, "TOPLEFT", 708, -290)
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

    R.colorButton = MakeButton(R.frame, "Custom...", 74, 22)
    StyleButton(R.colorButton, "quiet")
    AddTooltip(R.colorButton, "Custom tint", "Open the game colour picker to choose any tint.")
    R.colorButton:SetPoint("TOPLEFT", R.frame, "TOPLEFT", 380, -334)
    R.colorButton:SetScript("OnClick", OpenTintColorPicker)

    R.resetAssetButton = MakeButton(R.frame, "Reset Image", 84, 22)
    StyleButton(R.resetAssetButton, "quiet")
    AddTooltip(R.resetAssetButton, "Reset image", "Put size, offset, zoom, flip, and tint back to their defaults.")
    R.resetAssetButton:SetPoint("TOPLEFT", R.frame, "TOPLEFT", 678, -334)
    R.resetAssetButton:SetScript("OnClick", function()
        ResetAssetOptions()
        SetStatus("Options reset.", 0.35, 1, 0.35)
    end)

    -- "Tint" above names the current tint; this row is the preset shortcuts.
    MakeLabel(R.frame, "Presets", 34, -338)
    filterButtons = {}
    for index, preset in ipairs(TINT_PRESETS) do
        local filterButton = MakeSwatchButton(R.frame, preset, 24, 22)
        filterButton:SetPoint("TOPLEFT", R.frame, "TOPLEFT", 90 + (index - 1) * 30, -334)
        filterButtons[#filterButtons + 1] = filterButton
    end

    R.filterStateText = R.textLayer:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    R.filterStateText:SetPoint("TOPLEFT", R.frame, "TOPLEFT", 278, -338)
    R.filterStateText:SetWidth(90)
    R.filterStateText:SetJustifyH("LEFT")

    local quickZoom100Button = MakeButton(R.frame, "100%", 44, 22)
    StyleButton(quickZoom100Button, "quiet")
    quickZoom100Button.presetZoom = 100
    AddTooltip(quickZoom100Button, "Zoom 100%", "Show the whole icon, uncropped.")
    quickZoom100Button:SetPoint("TOPLEFT", R.frame, "TOPLEFT", 480, -334)
    quickZoom100Button:SetScript("OnClick", function()
        SetZoomPreset(100)
    end)
    zoomPresetButtons[#zoomPresetButtons + 1] = quickZoom100Button

    local quickZoom200Button = MakeButton(R.frame, "200%", 44, 22)
    StyleButton(quickZoom200Button, "quiet")
    quickZoom200Button.presetZoom = 200
    AddTooltip(quickZoom200Button, "Zoom 200%", "Crop into the middle of the icon, trimming its border.")
    quickZoom200Button:SetPoint("TOPLEFT", R.frame, "TOPLEFT", 532, -334)
    quickZoom200Button:SetScript("OnClick", function()
        SetZoomPreset(200)
    end)
    zoomPresetButtons[#zoomPresetButtons + 1] = quickZoom200Button

    local quickFitButton = MakeButton(R.frame, "Fit to Chat", 74, 22)
    StyleButton(quickFitButton, "quiet")
    AddTooltip(quickFitButton, "Fit to chat", "Set a chat-friendly 64x64 at 100% zoom with no offset.")
    quickFitButton:SetPoint("TOPLEFT", R.frame, "TOPLEFT", 584, -334)
    quickFitButton:SetScript("OnClick", FitAssetToChat)
    nudgeButtons[#nudgeButtons + 1] = quickFitButton

    R.canvasFrame = CreateFrame("Frame", nil, R.frame, "BackdropTemplate")
    RaiseFrameAboveChrome(R.canvasFrame, R.frame, 35)
    R.canvasFrame:SetPoint("TOPLEFT", R.frame, "TOPLEFT", 34, -437)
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
            local checker = R.canvasFrame:CreateTexture(nil, "BACKGROUND")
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
        local topTick = R.canvasFrame:CreateTexture(nil, "ARTWORK")
        topTick:SetPoint("TOPLEFT", R.canvasFrame, "TOPLEFT", 12 + (index - 1) * 11, -4)
        topTick:SetSize(index == 1 and 1 or 2, index == 1 and 8 or 5)
        R.canvasRulerTicks[#R.canvasRulerTicks + 1] = topTick

        local leftTick = R.canvasFrame:CreateTexture(nil, "ARTWORK")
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
    -- Anchored on all four corners, so the height the user drags in goes to the
    -- preview rather than to empty panel.
    R.previewFrame:SetPoint("TOPLEFT", R.messageSection, "TOPLEFT", 16, -42)
    R.previewFrame:SetPoint("BOTTOMRIGHT", R.messageSection, "BOTTOMRIGHT", -16, 58)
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
    R.previewRouteText:Hide()

    R.previewRule = R.previewFrame:CreateTexture(nil, "ARTWORK")
    R.previewRule:SetPoint("TOPLEFT", R.previewFrame, "TOPLEFT", 14, -24)
    R.previewRule:SetPoint("TOPRIGHT", R.previewFrame, "TOPRIGHT", -14, -24)
    R.previewRule:SetHeight(1)
    R.previewRule:SetColorTexture(UI.divider.r, UI.divider.g, UI.divider.b, UI.divider.a)
    R.previewRule:Hide()

    R.previewText = R.previewFrame:CreateFontString(nil, "ARTWORK", "ChatFontNormal")
    R.previewText:SetPoint("TOPLEFT", R.previewFrame, "TOPLEFT", 16, -10)
    R.previewText:SetPoint("BOTTOMRIGHT", R.previewFrame, "BOTTOMRIGHT", -16, 10)
    R.previewText:SetJustifyH("LEFT")
    R.previewText:SetJustifyV("MIDDLE")
    if R.previewText.SetWordWrap then
        R.previewText:SetWordWrap(false)
    end

    R.previewSelectionFrame = CreateFrame("Frame", nil, R.previewFrame, "BackdropTemplate")
    RaiseFrameAboveChrome(R.previewSelectionFrame, R.previewFrame, 2)
    R.previewSelectionFrame:EnableMouse(false)
    R.previewSelectionFrame:SetBackdrop({ edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 1 })
    R.previewSelectionFrame:SetBackdropBorderColor(UI.accent.r, UI.accent.g, UI.accent.b, 1)
    R.previewSelectionDots = {}
    for _, corner in ipairs({ "TOPLEFT", "TOPRIGHT", "BOTTOMLEFT", "BOTTOMRIGHT" }) do
        local dot = R.previewSelectionFrame:CreateTexture(nil, "OVERLAY", nil, 7)
        dot:SetPoint("CENTER", R.previewSelectionFrame, corner, 0, 0)
        dot:SetSize(5, 5)
        dot:SetColorTexture(UI.accent.r, UI.accent.g, UI.accent.b, 1)
        R.previewSelectionDots[#R.previewSelectionDots + 1] = dot
    end
    R.previewSelectionFrame:Hide()

    R.previewRawText = R.previewFrame:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    R.previewRawText:SetPoint("BOTTOMLEFT", R.previewFrame, "BOTTOMLEFT", 14, 7)
    R.previewRawText:SetPoint("RIGHT", R.previewFrame, "RIGHT", -12, 0)
    R.previewRawText:SetJustifyH("LEFT")
    R.previewRawText:SetTextColor(UI.muted.r, UI.muted.g, UI.muted.b, 0.58)
    if R.previewRawText.SetWordWrap then
        R.previewRawText:SetWordWrap(false)
    end
    R.previewRawText:Hide()

    CreateAssetSlots(R.messageSection)

    R.slotHintText = R.textLayer:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    R.slotHintText:SetPoint("BOTTOMLEFT", R.messageSection, "BOTTOMLEFT", 166, 16)
    R.slotHintText:SetWidth(190)
    R.slotHintText:SetJustifyH("LEFT")
    R.slotHintText:SetText("")
    R.slotHintText:Hide()
    R.slotHintText:SetTextColor(UI.muted.r, UI.muted.g, UI.muted.b, 0.85)

    R.duplicateLayerButton = MakeButton(R.frame, "Duplicate", 96, 24)
    RaiseFrameAboveChrome(R.duplicateLayerButton, R.frame, 70)
    StyleButton(R.duplicateLayerButton, "quiet")
    AddTooltip(R.duplicateLayerButton, "Duplicate image", "Copy the selected image into the next free slot.")
    R.duplicateLayerButton:SetPoint("BOTTOMLEFT", R.messageSection, "BOTTOMLEFT", 382, 18)
    R.duplicateLayerButton:SetScript("OnClick", DuplicateSelectedAsset)

    R.deleteLayerButton = MakeButton(R.frame, "Remove", 82, 24)
    RaiseFrameAboveChrome(R.deleteLayerButton, R.frame, 70)
    StyleButton(R.deleteLayerButton, "quiet")
    AddTooltip(R.deleteLayerButton, "Remove image", "Take the selected image out of the message.")
    R.deleteLayerButton:SetPoint("LEFT", R.duplicateLayerButton, "RIGHT", 10, 0)
    R.deleteLayerButton:SetScript("OnClick", DeleteSelectedAsset)

    R.savedMessageDropdown = CreateSavedMessageDropdown(R.frame)
    R.savedMessageDropdown:SetPoint("BOTTOMRIGHT", R.messageSection, "BOTTOMRIGHT", -16, 17)
    R.savedManagerPanel = CreateSavedManagerPanel(R.frame)
    R.customSenderPanel = CreateCustomSenderPanel(R.frame)

    -- Icons column. Everything here anchors to the section, not the window, so it
    -- follows when the section stretches into whatever width the user drags out.
    R.pickerControls = {}
    pickerModeButtons = {}

    -- Four tabs: everything, and the three groups worth curating. Shapes and
    -- Other are gone. Shapes was eight jewellery icons under a name that
    -- promised squares and circles, and Other was defined as "everything else",
    -- which is a tab that can only ever be a worse All.
    --
    -- Laid out end to end from one cursor rather than from typed-in offsets, so
    -- adding or removing a tab cannot leave a gap in the row again.
    local pickerModeButtonSpecs = {
        { mode = "all", text = "All", w = 44, title = "All icons", body = "Your saved icons, the curated groups, and every icon in the game. Searching here searches the whole catalog." },
        { mode = "classes", text = "Classes", w = 66, title = "Class icons", body = "The thirteen class icons and every specialisation." },
        { mode = "markers", text = "Markers", w = 66, title = "Marker icons", body = "The eight raid target markers: skull, cross, square, moon, triangle, diamond, circle, star." },
        { mode = "animals", text = "Animals", w = 68, title = "Animal icons", body = "The hunter pet families and companion pets." },
    }
    local modeButtonX = 16
    for _, modeSpec in ipairs(pickerModeButtonSpecs) do
        local modeButton = MakeButton(R.pickerSection, modeSpec.text, modeSpec.w, 24)
        StyleButton(modeButton, "quiet")
        AddTooltip(modeButton, modeSpec.title, modeSpec.body)
        modeButton:SetPoint("TOPLEFT", R.pickerSection, "TOPLEFT", modeButtonX, -42)
        modeButtonX = modeButtonX + modeSpec.w + 4
        modeButton:SetScript("OnClick", function(self)
            SetPickerMode(self.pickerMode)
        end)
        modeButton.pickerMode = modeSpec.mode
        pickerModeButtons[modeSpec.mode] = modeButton
        R.pickerControls[#R.pickerControls + 1] = modeButton
    end

    -- The search box owns its own row and stretches with the section, because it
    -- is the control that reaches the other thirty thousand icons.
    R.iconSearchBox = MakeEditBox(R.pickerSection, 200, 24, "Search every icon in the game")
    R.iconSearchBox:SetPoint("TOPLEFT", R.pickerSection, "TOPLEFT", 16, -74)
    R.iconSearchBox:SetPoint("TOPRIGHT", R.pickerSection, "TOPRIGHT", -74, -74)
    AddTooltip(R.iconSearchBox, "Search icons", "Search every icon in the game by name. Several words all have to match, so \"holy power\" finds Spell_Holy_PowerInfusion. A texture path or file ID pasted here is offered as a result of its own.")
    R.iconSearchBox:HookScript("OnTextChanged", function(self)
        QueueIconSearch(self:GetText())
    end)
    R.iconSearchBox:SetScript("OnEnterPressed", function(self)
        SetPickerQuery(self:GetText())
        self:ClearFocus()
    end)
    R.iconSearchBox:SetScript("OnEscapePressed", function(self)
        self:SetText("")
        SetPickerQuery("")
        self:ClearFocus()
    end)
    R.pickerControls[#R.pickerControls + 1] = R.iconSearchBox

    R.iconSearchClearButton = MakeButton(R.pickerSection, "Clear", 52, 24)
    StyleButton(R.iconSearchClearButton, "quiet")
    AddTooltip(R.iconSearchClearButton, "Clear search", "Empty the search box and show the whole grid again.")
    R.iconSearchClearButton:SetPoint("TOPRIGHT", R.pickerSection, "TOPRIGHT", -16, -74)
    R.iconSearchClearButton:SetScript("OnClick", function()
        R.iconSearchBox:SetText("")
        SetPickerQuery("")
    end)
    R.pickerControls[#R.pickerControls + 1] = R.iconSearchClearButton

    local saveIconButton = MakeButton(R.pickerSection, "Save Icon", 76, 24)
    StyleButton(saveIconButton, "quiet")
    AddTooltip(saveIconButton, "Save icon", "Keep the current icon at the front of the grid so it is easy to find again.")
    saveIconButton:SetPoint("TOPLEFT", R.pickerSection, "TOPLEFT", 16, -106)
    saveIconButton:SetScript("OnClick", AddCustomIcon)
    R.pickerControls[#R.pickerControls + 1] = saveIconButton

    local removeIconButton = MakeButton(R.pickerSection, "Forget Icon", 84, 24)
    StyleButton(removeIconButton, "quiet")
    AddTooltip(removeIconButton, "Forget icon", "Remove the current icon from your saved icons.")
    removeIconButton:SetPoint("LEFT", saveIconButton, "RIGHT", 6, 0)
    removeIconButton:SetScript("OnClick", RemoveCustomIcon)
    R.pickerControls[#R.pickerControls + 1] = removeIconButton

    R.nextPageButton = MakeButton(R.pickerSection, ">", 30, 24)
    StyleButton(R.nextPageButton, "quiet")
    AddTooltip(R.nextPageButton, "Next page", "Show the next page of icons.")
    R.nextPageButton:SetPoint("TOPRIGHT", R.pickerSection, "TOPRIGHT", -16, -106)
    R.nextPageButton:SetScript("OnClick", function()
        StepIconPage(1)
    end)
    R.pickerControls[#R.pickerControls + 1] = R.nextPageButton

    R.searchPageChip = MakeInfoChip(R.pickerSection, 56, 24)
    R.searchPageChip:SetPoint("RIGHT", R.nextPageButton, "LEFT", -6, 0)
    AddTooltip(R.searchPageChip, "Page", "Which page of icons you are on.")
    R.searchPageText = R.searchPageChip.text
    R.searchPageText:SetJustifyH("CENTER")
    R.pickerControls[#R.pickerControls + 1] = R.searchPageChip

    R.previousPageButton = MakeButton(R.pickerSection, "<", 30, 24)
    StyleButton(R.previousPageButton, "quiet")
    AddTooltip(R.previousPageButton, "Previous page", "Show the previous page of icons.")
    R.previousPageButton:SetPoint("RIGHT", R.searchPageChip, "LEFT", -6, 0)
    R.previousPageButton:SetScript("OnClick", function()
        StepIconPage(-1)
    end)
    R.pickerControls[#R.pickerControls + 1] = R.previousPageButton

    R.pickerSection:EnableMouseWheel(true)
    R.pickerSection:SetScript("OnMouseWheel", function(_, delta)
        StepIconPage(delta > 0 and -1 or 1)
    end)

    CreateResultGrid(R.pickerSection)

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
    R.payloadHudChip:SetPoint("BOTTOMRIGHT", R.frame, "BOTTOMRIGHT", -136, 20)

    R.sendButton = MakeButton(R.frame, "Send", 96, 28)
    StyleButton(R.sendButton, "primary")
    R.sendButton:SetPoint("BOTTOMRIGHT", R.frame, "BOTTOMRIGHT", -30, 18)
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

    R.resizeGrip = CreateResizeGrip(R.frame)

    -- Only the icon grid reflows, and only when its shape actually changes, so
    -- dragging the grip does not rebuild the layout on every mouse move.
    R.frame:SetScript("OnSizeChanged", function()
        ApplyFrameScale(R.frame)
        if LayoutIconGrid() then
            UpdateSearchResults()
        end
        RefreshPreviewSelection()
    end)

    StartIconCatalogBuild()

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
    local chatInfo = C_ChatInfo
    if not chatInfo or type(chatInfo.RegisterAddonMessagePrefix) ~= "function" then
        return false, "C_ChatInfo.RegisterAddonMessagePrefix unavailable"
    end

    local prefixes = { PREFIX }
    local seenPrefixes = { [PREFIX] = true }
    for _, sender in ipairs(ImgSenderDB.customSenders or {}) do
        if type(sender) == "table" and type(sender.prefix) == "string" and sender.prefix ~= "" and not seenPrefixes[sender.prefix] then
            prefixes[#prefixes + 1] = sender.prefix
            seenPrefixes[sender.prefix] = true
        end
    end
    for _, prefix in ipairs(prefixes) do
        local registered, registerResult = pcall(chatInfo.RegisterAddonMessagePrefix, prefix)
        if not registered then
            return false, registerResult
        end
        if registerResult == false then
            return false, "Could not register addon prefix " .. tostring(prefix) .. "."
        end
    end
    return true
end


eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("ADDON_LOADED")
eventFrame:RegisterEvent("PLAYER_LOGIN")
eventFrame:RegisterEvent("PLAYER_TARGET_CHANGED")
eventFrame:RegisterEvent("MODIFIER_STATE_CHANGED")
eventFrame:SetScript("OnEvent", function(_, event, arg1, arg2, arg3, arg4)
    if event == "PLAYER_TARGET_CHANGED" then
        if R.frame and R.frame:IsShown() then
            UpdateDeliverySummary()
        end
    elseif event == "MODIFIER_STATE_CHANGED" then
        if R.frame and R.frame:IsShown() then
            RefreshPreviewSelection()
        end
    elseif event == "ADDON_LOADED" and arg1 == ADDON_NAME then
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

