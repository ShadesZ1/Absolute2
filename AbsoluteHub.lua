--[[
    ============================================================================
       ABSOLUTE HUB v2.0 — Complete Automation & UX/UI Suite
       Built specifically from Paradise / Shadow-style Game Architecture
    ============================================================================
    Features:
      - Auto Join Jujutsu Raid & All Raids (Solo City, Ninja Village, Jujutsu High)
      - Auto Farm Inside Raid (Smart Barrier Handling, Room Bypass, Boss Priority)
      - Auto Farm All Worlds (All 9 Worlds + Infinite Castle + Lobby) with Warp & Attack
      - Full Priority System (Activity Priority Queue, Target Priority, Raid Priority)
      - All Gamemodes (Time Trial, Tower, Invasion/Defense, Global Boss, Heian Boss, Demon King)
      - All QoL Systems (Auto Drops, Quests, Claims, Potions, Ranks, Merchants, Stars, Best Team)
      - Custom Glassmorphic UX/UI with ON/OFF Toggles for Every Single System
      - Config Save / Load & Anti-AFK & FPS Booster
]]

if not game:IsLoaded() then
    game.Loaded:Wait()
end

--// Services
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local CollectionService = game:GetService("CollectionService")
local VirtualUser = game:GetService("VirtualUser")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

--// Cleanup existing instance on re-execution
local CORE_UI_NAME = "AbsoluteHub_ScreenGui"
pcall(function()
    if getgenv and getgenv().AbsoluteHubCleanup then
        getgenv().AbsoluteHubCleanup()
    end
end)
local function destroyExistingUI(parent)
    if not parent then return end
    local old = parent:FindFirstChild(CORE_UI_NAME)
    if old then old:Destroy() end
end
pcall(function()
    if gethui then destroyExistingUI(gethui()) end
end)
pcall(function()
    destroyExistingUI(game:GetService("CoreGui"))
end)
destroyExistingUI(PlayerGui)

--// Game References & Safe Client Hook
local Remotes = ReplicatedStorage:WaitForChild("Remotes", 15)
local Bridge = Remotes and Remotes:WaitForChild("Bridge", 15)
local GamemodesFolder = ReplicatedStorage:FindFirstChild("Gamemodes")
local SharedFolder = ReplicatedStorage:FindFirstChild("Shared")

local ParadiseClient = nil
pcall(function()
    local ps = LocalPlayer:FindFirstChild("PlayerScripts")
    local pc = ps and ps:FindFirstChild("Paradise_Client")
    if pc and require then
        ParadiseClient = require(pc)
    end
end)

local function safeRequireShared(name)
    if ParadiseClient and ParadiseClient.Shared and ParadiseClient.Shared[name] then
        return ParadiseClient.Shared[name]
    end
    if SharedFolder then
        local mod = SharedFolder:FindFirstChild(name)
        if mod then
            local ok, res = pcall(require, mod)
            if ok and type(res) == "table" then
                return res
            end
        end
    end
    return nil
end

local SharedMaps = safeRequireShared("Maps")
local SharedEnemies = safeRequireShared("Enemies")
local SharedRaid = safeRequireShared("Raid")
local SharedQuestData = safeRequireShared("Quest_Data")
local SharedQuestUtils = safeRequireShared("Quest_Utils")
local SharedGlobalBoss = safeRequireShared("Global_Boss")
local SharedHeianBoss = safeRequireShared("Heian_Boss")
local SharedDefense = safeRequireShared("Defense")
local SharedTrialDiff = safeRequireShared("Trial_Difficulties")
local SharedMerchant = safeRequireShared("Merchant")
local SharedSlayerMerchant = safeRequireShared("Slayer_Merchant")
local SharedStars = safeRequireShared("Stars")
local SharedDemonKing = safeRequireShared("Demon_King")
local SharedRangeStats = safeRequireShared("Range_Stats")

--// Complete World & Enemy Catalog (Verified from ReplicatedStorage.Shared)
local WorldOrder = {
    "Solo City",
    "Ninja Village",
    "Dragon World",
    "Marine Island",
    "Shinigami World",
    "Slayer Island",
    "Tokyo City",
    "Jujutsu High",
    "Hunter Island",
    "Infinite Castle",
    "Lobby",
}

local WorldData = {
    ["Solo City"] = {
        Index = 1, Price = "0", QuestNpc = "SoloCityQuestGiver", SecretNpc = "SoloCitySecretMission",
        GlobalBoss = "Andares",
        Enemies = {
            {Id = "Ant", Name = "Ant (Easy)", Tier = "Easy"},
            {Id = "Kangi", Name = "Kangi (Medium)", Tier = "Medium"},
            {Id = "Tuski", Name = "Tuski (Hard)", Tier = "Hard"},
            {Id = "Igros", Name = "Igros (Impossible)", Tier = "Impossible"},
            {Id = "AntiKingi", Name = "Anti Kingi (Boss)", Tier = "Boss"},
            {Id = "Sung", Name = "Sung (Secret Boss)", Tier = "Secret Boss"},
            {Id = "Andares", Name = "Andares (Global Boss)", Tier = "Global Boss"},
        },
    },
    ["Ninja Village"] = {
        Index = 2, Price = "25K", QuestNpc = "NinjaVillageQuestGiver", SecretNpc = "NinjaVillageSecretMission",
        GlobalBoss = "Kaguia",
        Enemies = {
            {Id = "Zabuze", Name = "Zabuze (Easy)", Tier = "Easy"},
            {Id = "Hedan", Name = "Hedan (Medium)", Tier = "Medium"},
            {Id = "Sasore", Name = "Sasore (Hard)", Tier = "Hard"},
            {Id = "Paim", Name = "Paim (Impossible)", Tier = "Impossible"},
            {Id = "Orochemaro", Name = "Orochemaro (Boss)", Tier = "Boss"},
            {Id = "Madare", Name = "Madare (Secret Boss)", Tier = "Secret Boss"},
            {Id = "Kaguia", Name = "Kaguia (Global Boss)", Tier = "Global Boss"},
        },
    },
    ["Dragon World"] = {
        Index = 3, Price = "625K", QuestNpc = "DragonWorldQuestGiver", SecretNpc = "DragonWorldSecretMission",
        GlobalBoss = "Biluxis",
        Enemies = {
            {Id = "Gran", Name = "Gran (Easy)", Tier = "Easy"},
            {Id = "Boo", Name = "Boo (Medium)", Tier = "Medium"},
            {Id = "GokoBlack", Name = "Goko Black (Hard)", Tier = "Hard"},
            {Id = "Frieza", Name = "Frieza (Impossible)", Tier = "Impossible"},
            {Id = "Jeren", Name = "Jeren (Boss)", Tier = "Boss"},
            {Id = "Brole", Name = "Brole (Secret Boss)", Tier = "Secret Boss"},
            {Id = "Biluxis", Name = "Biluxis (Global Boss)", Tier = "Global Boss"},
        },
    },
    ["Marine Island"] = {
        Index = 4, Price = "7.5M", QuestNpc = "MarineIslandQuestGiver", SecretNpc = "MarineIslandSecretMission",
        GlobalBoss = "Rogeri",
        Enemies = {
            {Id = "Buggi", Name = "Buggi (Easy)", Tier = "Easy"},
            {Id = "Luzano", Name = "Luzano (Medium)", Tier = "Medium"},
            {Id = "Zawu", Name = "Zawu (Hard)", Tier = "Hard"},
            {Id = "Akainwu", Name = "Akainwu (Impossible)", Tier = "Impossible"},
            {Id = "BlackBode", Name = "BlackBode (Boss)", Tier = "Boss"},
            {Id = "Crocodele", Name = "Crocodele (Raid Boss)", Tier = "Raid Boss"},
            {Id = "LuffiGearFive", Name = "Luffi Gear 5 (Secret Boss)", Tier = "Secret Boss"},
            {Id = "Rogeri", Name = "Rogeri (Global Boss)", Tier = "Global Boss"},
        },
    },
    ["Shinigami World"] = {
        Index = 5, Price = "300M", QuestNpc = "ShinigamiWorldQuestGiver", SecretNpc = "ShinigamiWorldSecretMission",
        GlobalBoss = "Yiwaxhi",
        Enemies = {
            {Id = "Haribol", Name = "Haribol (Easy)", Tier = "Easy"},
            {Id = "Grimmjew", Name = "Grimmjew (Medium)", Tier = "Medium"},
            {Id = "Coyoti", Name = "Coyoti (Hard)", Tier = "Hard"},
            {Id = "HollowIchigu", Name = "Hollow Ichigu (Impossible)", Tier = "Impossible"},
            {Id = "Yhwache", Name = "Yhwache (Boss)", Tier = "Boss"},
            {Id = "Ichigu", Name = "Ichigu (Secret Boss)", Tier = "Secret Boss"},
            {Id = "Yiwaxhi", Name = "Yiwaxhi (Global Boss)", Tier = "Global Boss"},
        },
    },
    ["Slayer Island"] = {
        Index = 6, Price = "15B", QuestNpc = "SlayerIslandQuest", SecretNpc = "SlayerIslandSecretMission",
        GlobalBoss = "Mugen",
        Enemies = {
            {Id = "Enmo", Name = "Enmo (Easy)", Tier = "Easy"},
            {Id = "Ruih", Name = "Ruih (Medium)", Tier = "Medium"},
            {Id = "Hantego", Name = "Hantego (Hard)", Tier = "Hard"},
            {Id = "Dhoma", Name = "Dhoma (Impossible)", Tier = "Impossible"},
            {Id = "Kokoshibo", Name = "Kokoshibo (Boss)", Tier = "Boss"},
            {Id = "TanjiruFinalForm", Name = "Tanjiru Final Form (Secret Boss)", Tier = "Secret Boss"},
            {Id = "Mugen", Name = "Mugen (Global Boss)", Tier = "Global Boss"},
        },
    },
    ["Tokyo City"] = {
        Index = 7, Price = "300B", QuestNpc = "TokyoCityQuest", SecretNpc = "TokyoCitySecretMission",
        GlobalBoss = "Tatara",
        Enemies = {
            {Id = "Hamon", Name = "Hamon (Easy)", Tier = "Easy"},
            {Id = "Hayato", Name = "Hayato (Medium)", Tier = "Medium"},
            {Id = "Noro", Name = "Noro (Hard)", Tier = "Hard"},
            {Id = "Aogiri", Name = "Aogiri (Impossible)", Tier = "Impossible"},
            {Id = "Shuu", Name = "Shuu (Boss)", Tier = "Boss"},
            {Id = "Furuta", Name = "Furuto (Secret Boss)", Tier = "Secret Boss"},
            {Id = "Tatara", Name = "Tatara (Global Boss)", Tier = "Global Boss"},
        },
    },
    ["Jujutsu High"] = {
        Index = 8, Price = "7.5T", QuestNpc = "JujutsuHighQuest", SecretNpc = "JujutsuHighSecretMission",
        GlobalBoss = "Mazorage",
        Enemies = {
            {Id = "White", Name = "White (Easy)", Tier = "Easy"},
            {Id = "Jego", Name = "Jego (Medium)", Tier = "Medium"},
            {Id = "Honami", Name = "Honami (Hard)", Tier = "Hard"},
            {Id = "Mohite", Name = "Mohite (Impossible)", Tier = "Impossible"},
            {Id = "Chose", Name = "Chose (Boss)", Tier = "Boss"},
            {Id = "ItadoriFinal", Name = "Itadori Final (Secret Boss)", Tier = "Secret Boss"},
            {Id = "Mazorage", Name = "Mazorage (Global Boss)", Tier = "Global Boss"},
            {Id = "SokonaHeian", Name = "Heian Sokona (Paradise Boss)", Tier = "Paradise Boss"},
        },
    },
    ["Hunter Island"] = {
        Index = 9, Price = "25T", QuestNpc = "HunterIslandQuest", SecretNpc = nil,
        GlobalBoss = "GomEvolved Shiny",
        Enemies = {
            {Id = "Biscoit", Name = "Biscoit (Easy)", Tier = "Easy"},
            {Id = "Kito", Name = "Kito (Medium)", Tier = "Medium"},
            {Id = "Shizo", Name = "Shizo (Hard)", Tier = "Hard"},
            {Id = "Ilomi", Name = "Ilomi (Impossible)", Tier = "Impossible"},
            {Id = "King of Ants", Name = "King of Ants (Boss)", Tier = "Boss"},
            {Id = "GomEvolved Shiny", Name = "Serious Gon (Global Boss)", Tier = "Global Boss"},
        },
    },
    ["Infinite Castle"] = {
        Index = 999, Price = "0", QuestNpc = nil, SecretNpc = nil,
        Enemies = {
            {Id = "Susamaro", Name = "Susamaro (Raid Boss)", Tier = "Raid Boss"},
            {Id = "Dake", Name = "Dake (Raid Boss)", Tier = "Raid Boss"},
            {Id = "Gyutaru", Name = "Gyutaru (Raid Boss)", Tier = "Raid Boss"},
            {Id = "Akazha", Name = "Akazha (Raid Boss)", Tier = "Raid Boss"},
        },
    },
    ["Lobby"] = {
        Index = 0, Price = "0", QuestNpc = nil, SecretNpc = nil,
        Enemies = {
            {Id = "DummyTest", Name = "Dummy Test (Test)", Tier = "Test"},
        },
    },
}

-- Dynamically merge any future Worlds/Enemies added in Shared.Maps / Shared.Enemies
if SharedMaps then
    for mapName, mapInfo in pairs(SharedMaps) do
        if type(mapInfo) == "table" and not WorldData[mapName] then
            table.insert(WorldOrder, mapName)
            WorldData[mapName] = {
                Index = mapInfo.Index or 50,
                Price = mapInfo.Price or "0",
                Enemies = {},
            }
        end
    end
end
if SharedEnemies then
    for worldName, mobTable in pairs(SharedEnemies) do
        if type(mobTable) == "table" and WorldData[worldName] then
            local existing = {}
            for _, e in ipairs(WorldData[worldName].Enemies) do
                existing[e.Id] = true
            end
            for mobId, mobInfo in pairs(mobTable) do
                if type(mobInfo) == "table" and not existing[mobId] then
                    table.insert(WorldData[worldName].Enemies, {
                        Id = mobId,
                        Name = (mobInfo.Name or mobId) .. " (" .. (mobInfo.Difficult or "Mob") .. ")",
                        Tier = mobInfo.Difficult or "Easy",
                    })
                end
            end
        end
    end
end

--// Complete Raid Catalog
local RaidCatalog = {
    ["Jujutsu High"] = {
        Id = "Jujutsu High",
        Display = "Jujutsu Raid",
        Key = "StationKey",
        KeyName = "Station Key",
        CreatorPaysOnly = true,
        Boss = "Mazorage",
        Bosses = {Mazorage = true},
    },
    ["Ninja Village"] = {
        Id = "Ninja Village",
        Display = "Ninja Village Raid",
        Key = "RaidKey",
        KeyName = "Ninja Key",
        CreatorPaysOnly = false,
        Boss = "Madare",
        Bosses = {Paim = true, Madare = true},
    },
    ["Solo City"] = {
        Id = "Solo City",
        Display = "Solo City Raid",
        Key = "SoloKey",
        KeyName = "Solo Key",
        CreatorPaysOnly = false,
        Boss = "SoloCityBoss",
        Bosses = {AntiKingi = true, SoloCityBoss = true},
    },
}

if SharedRaid and SharedRaid.Raids then
    for raidId, info in pairs(SharedRaid.Raids) do
        if type(info) == "table" and not RaidCatalog[raidId] then
            local bosses = {}
            if info.Boss then bosses[info.Boss] = true end
            if info.Final_Boss then bosses[info.Final_Boss] = true end
            RaidCatalog[raidId] = {
                Id = raidId,
                Display = info.Display or raidId,
                Key = info.Entry_Item,
                KeyName = info.Entry_Item or "Key",
                CreatorPaysOnly = info.Creator_Pays_Only == true,
                Boss = info.Final_Boss or info.Boss or "Boss",
                Bosses = bosses,
            }
        end
    end
end

--// Default Config & State
local CONFIG_FOLDER = "AbsoluteHub"
local CONFIG_FILE = CONFIG_FOLDER .. "/ParadiseConfig.json"

local DefaultConfig = {
    -- Master Control
    MasterPaused = false,
    UIKeybind = "RightShift",

    -- Priority System (Activity Queue)
    ActivityPriorityEnabled = false,
    LeaveLowerModeForPriority = false,
    ActivityPriorities = {
        {Id = "JujutsuRaid", Name = "Jujutsu Raid (Station)", Enabled = false},
        {Id = "AllRaids", Name = "Other Raids (Ninja / Solo)", Enabled = false},
        {Id = "GlobalBoss", Name = "Global Boss (All Unlocked Worlds)", Enabled = false},
        {Id = "HeianBoss", Name = "Heian Boss (SokonaHeian)", Enabled = false},
        {Id = "DemonKing", Name = "Demon King / Infinite Castle", Enabled = false},
        {Id = "Invasion", Name = "Invasion (Aizen Defense)", Enabled = false},
        {Id = "TimeTrial", Name = "Time Trial (Easy / Medium)", Enabled = false},
        {Id = "Tower", Name = "Tower Climb", Enabled = false},
        {Id = "WorldFarm", Name = "World Auto Farm & Quests", Enabled = false},
    },
    TargetPriorities = {
        {Id = "GlobalBoss", Name = "Global / Paradise Boss", Enabled = false},
        {Id = "SecretBoss", Name = "Secret Boss", Enabled = false},
        {Id = "RaidBoss", Name = "Raid Boss / World Boss", Enabled = false},
        {Id = "QuestTarget", Name = "Active Quest Target", Enabled = false},
        {Id = "Nearest", Name = "Nearest Enemy", Enabled = false},
        {Id = "LowestHP", Name = "Lowest HP Enemy", Enabled = false},
    },
    RaidPriorities = {
        {Id = "Jujutsu High", Name = "Jujutsu Raid (Jujutsu High)", Enabled = false},
        {Id = "Ninja Village", Name = "Ninja Village Raid", Enabled = false},
        {Id = "Solo City", Name = "Solo City Raid", Enabled = false},
    },

    -- Raid Automation
    AutoJoinJujutsuRaid = false,
    AutoJoinAllRaids = false,
    AutoJoinOpenRooms = false,
    AutoCreateRaid = false,
    RaidEnabled = {
        ["Jujutsu High"] = false,
        ["Ninja Village"] = false,
        ["Solo City"] = false,
    },
    AutoFarmRaid = false,
    RaidBarrierBypass = false,
    RaidPrioritizeBoss = false, -- false = clear barrier mobs first, true = attack boss immediately when unbarriered
    AutoLeaveRaidOnEnd = false,

    -- World Auto Farm
    AutoFarmWorld = false,
    SelectedWorld = "Jujutsu High",
    AutoUseCurrentWorld = false,
    AutoWorldTeleport = false,
    AutoBuyNextWorld = false,
    FarmAllMobsInWorld = false,
    SelectedMobs = {}, -- [worldName] = { [mobId] = false }

    -- Quests
    AutoQuestWorld = false,
    AutoQuestSecret = false,
    AutoQuestSpecial = false, -- Kenjaku & Rayleigh
    PrioritizeQuestMob = false,

    -- Movement & Combat
    MoveMode = "Instant", -- "Instant" | "Tween"
    TweenSpeed = 280,
    AttackOffsetZ = 5,
    AttackOffsetY = 0,
    AutoAttackShadows = false,
    AutoClick = false,
    UseDoDamageBoost = false,
    AutoRetreatStuck = false,
    NoClip = false,
    AntiVoid = false,
    AttackDelay = 0.12,

    -- Other Gamemodes
    AutoJoinTrialEasy = false,
    AutoJoinTrialMedium = false,
    AutoFarmTrial = false,
    TrialAutoLeaveWave = 0,

    AutoCreateTower = false,
    AutoJoinTower = false,
    AutoFarmTower = false,
    TowerAutoLeaveWave = 0,

    AutoOpenDefense = false,
    AutoJoinDefense = false,
    AutoFarmDefense = false,
    AutoSkipDefenseWave = false,

    AutoFarmGlobalBoss = false,
    AutoSummonHeianBoss = false,
    AutoFarmHeianBoss = false,
    AutoFarmDemonKing = false,
    AutoFarmInfiniteCastle = false,

    -- QoL Automation
    AutoCollectDrops = false,
    AutoClaimDaily = false,
    AutoClaimLevel = false,
    AutoClaimTowerPass = false,
    AutoClaimAchievements = false,
    AutoClaimMail = false,
    AutoDeleteMail = false,
    AutoCollectCrates = false,
    AutoVerify = false,

    AutoUsePotions = false,
    PotionList = {
        CoinsPotion = false,
        DamagePotion = false,
        LuckPotion = false,
        ExpPotion = false,
    },

    AutoRankUpNinja = false,
    AutoRankUpGhoul = false,
    AutoRankUpExorcism = false,
    AutoRankUpHunter = false,
    AutoUpgradeRange = false,

    AutoBuyMerchant = false,
    MerchantSlots = {
        Slot1 = false, Slot2 = false, Slot3 = false, Slot4 = false,
        Slot5 = false, Slot6 = false, Slot7 = false, Slot8 = false, Slot9 = false,
    },
    AutoBuySlayerMerchant = false,

    AutoSummonStar = false,
    StarWorld = "Jujutsu High",
    StarUseCurrentWorld = false,
    AutoSkipStarAnim = false,

    AutoEquipBest = false,
    AutoBestStat = "Damage", -- "Damage" | "Coins" | "Exp" | "Luck" | "Drop"
    AutoEquipBestInterval = 30,

    AutoToggleHaki = false,
    AutoUseMount = false,

    -- Misc & Performance
    AntiAFK = false,
    FPSBoost = false,
    HideUltimates = false,
    Disable3DRendering = false,
}

local function deepCopy(t)
    if type(t) ~= "table" then return t end
    local res = {}
    for k, v in pairs(t) do
        res[k] = deepCopy(v)
    end
    return res
end

local Config = deepCopy(DefaultConfig)

-- Pre-populate SelectedMobs for every world (default all false)
for _, wName in ipairs(WorldOrder) do
    if not Config.SelectedMobs[wName] then
        Config.SelectedMobs[wName] = {}
        local wd = WorldData[wName]
        if wd and wd.Enemies then
            for _, mob in ipairs(wd.Enemies) do
                Config.SelectedMobs[wName][mob.Id] = false
            end
        end
    end
end

--// Config Persistence
local function saveConfig()
    if not (writefile and makefolder and isfolder) then return false, "Executor does not support writefile" end
    local ok, err = pcall(function()
        if not isfolder(CONFIG_FOLDER) then makefolder(CONFIG_FOLDER) end
        writefile(CONFIG_FILE, HttpService:JSONEncode(Config))
    end)
    return ok, err
end

local function loadConfig()
    if not (readfile and isfile) then return false, "Executor does not support readfile" end
    local ok, err = pcall(function()
        if isfile(CONFIG_FILE) then
            local decoded = HttpService:JSONDecode(readfile(CONFIG_FILE))
            if type(decoded) == "table" then
                for k, v in pairs(decoded) do
                    if type(v) == "table" and type(Config[k]) == "table" and k ~= "ActivityPriorities" and k ~= "TargetPriorities" and k ~= "RaidPriorities" then
                        for subK, subV in pairs(v) do
                            Config[k][subK] = subV
                        end
                    else
                        Config[k] = v
                    end
                end
            end
        end
    end)
    return ok, err
end

loadConfig()

--// Runtime State & Signals
local Running = true
local Connections = {}
local StatusState = {
    ActiveActivity = "Idle",
    CurrentWorld = "Unknown",
    CurrentMode = "World",
    TargetName = "None",
    RaidStatus = "Scanning...",
    DropsCollected = 0,
    KillsEstimate = 0,
}

local function addConnection(conn)
    table.insert(Connections, conn)
    return conn
end

local function fireBridge(...)
    if not Bridge then return false end
    local args = {...}
    local ok = pcall(function()
        Bridge:FireServer(table.unpack(args))
    end)
    return ok
end

local function fireSelf(...)
    if ParadiseClient and ParadiseClient.Bridge and ParadiseClient.Bridge.FireSelf then
        local args = {...}
        pcall(function()
            ParadiseClient.Bridge:FireSelf(table.unpack(args))
        end)
    end
end

local function getData()
    if ParadiseClient and type(ParadiseClient.Data) == "table" then
        return ParadiseClient.Data
    end
    return nil
end

local function getChar()
    local char = LocalPlayer.Character
    if not char or not char.Parent then return nil end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum or hum.Health <= 0 then return nil end
    return char, hrp, hum
end

local function getCurrentMode()
    return LocalPlayer:GetAttribute("Mode")
end

local function getCurrentMap()
    local data = getData()
    if data and type(data.Map) == "string" and data.Map ~= "" then
        return data.Map
    end
    local attrMap = LocalPlayer:GetAttribute("Map")
    if type(attrMap) == "string" and attrMap ~= "" then
        return attrMap
    end
    local client = Workspace:FindFirstChild("Client")
    local maps = client and client:FindFirstChild("Maps")
    if maps then
        for _, child in ipairs(maps:GetChildren()) do
            return child.Name
        end
    end
    return "Solo City"
end

local function isMapUnlocked(worldName)
    if worldName == "Solo City" or worldName == "Lobby" then return true end
    local data = getData()
    if data and type(data.Maps_Unlocked) == "table" then
        return data.Maps_Unlocked[worldName] == true
    end
    return true -- fallback if data inaccessible
end

local function getInventoryCount(itemId)
    local data = getData()
    if data and type(data.Inventory) == "table" then
        return tonumber(data.Inventory[itemId]) or 0
    end
    return 0
end

--// Movement & Warp Helper
local activeTween = nil
local lastTeleportWorldTime = 0

local function cancelTween()
    if activeTween then
        pcall(function() activeTween:Cancel() end)
        activeTween = nil
    end
end

local function warpToCFrame(targetCF)
    local char, hrp = getChar()
    if not char or not hrp then return false end
    if typeof(targetCF) ~= "CFrame" then return false end

    local destCF = targetCF * CFrame.new(0, Config.AttackOffsetY or 0, Config.AttackOffsetZ or 5)

    -- Face the enemy cleanly
    destCF = CFrame.lookAt(destCF.Position, Vector3.new(targetCF.Position.X, destCF.Position.Y, targetCF.Position.Z))

    if (hrp.Position - destCF.Position).Magnitude < 3.5 then
        return true
    end

    if Config.MoveMode == "Tween" then
        local dist = (hrp.Position - destCF.Position).Magnitude
        local duration = math.clamp(dist / math.max(Config.TweenSpeed or 250, 50), 0.05, 2.5)
        cancelTween()
        activeTween = TweenService:Create(hrp, TweenInfo.new(duration, Enum.EasingStyle.Linear), {CFrame = destCF})
        activeTween:Play()
        return true
    else
        cancelTween()
        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.AssemblyAngularVelocity = Vector3.zero
        char:PivotTo(destCF)
        return true
    end
end

local function teleportToWorld(worldName)
    if not worldName or worldName == "" then return false end
    if getCurrentMode() ~= nil then return false end
    if getCurrentMap() == worldName then return true end
    if os.clock() - lastTeleportWorldTime < 2.5 then return false end

    lastTeleportWorldTime = os.clock()
    if not isMapUnlocked(worldName) then
        if Config.AutoBuyNextWorld then
            fireBridge("General", "Portal", "Buy", worldName)
            task.wait(0.4)
        else
            return false
        end
    end
    fireBridge("General", "Portal", "Teleport", worldName)
    pcall(function() LocalPlayer:SetAttribute("Night_Mode", nil) end)
    return true
end

--// Shadow Combat Helper
local lastAttackDispatch = 0
local lastClickDispatch = 0
local lastDamageDispatch = {}

local function getMyShadows()
    local server = Workspace:FindFirstChild("Server")
    local shadowsFolder = server and server:FindFirstChild("Shadows")
    local myFolder = shadowsFolder and shadowsFolder:FindFirstChild(tostring(LocalPlayer.UserId))
    if not myFolder then return {} end

    local list = {}
    for _, v in ipairs(myFolder:GetChildren()) do
        if v:FindFirstChild("Target_Enemy") then
            table.insert(list, v)
        end
    end
    return list
end

local function attackTarget(modeClass, enemyPart)
    if not enemyPart or not enemyPart.Parent then return end
    if enemyPart:GetAttribute("Died") or enemyPart:GetAttribute("Barrier") then return end

    local now = os.clock()
    local shadows = getMyShadows()
    local needDispatch = false

    for _, sh in ipairs(shadows) do
        local te = sh:FindFirstChild("Target_Enemy")
        if te and te.Value ~= enemyPart then
            needDispatch = true
            break
        end
    end

    if Config.AutoAttackShadows and (needDispatch or now - lastAttackDispatch >= 0.45) then
        lastAttackDispatch = now
        local attackClass = enemyPart:GetAttribute("Class") or modeClass or "World"
        fireBridge("Shadows", "Attack", "Attack_All", attackClass, enemyPart)

        -- Fallback individual shadow dispatch if needed
        for _, sh in ipairs(shadows) do
            local te = sh:FindFirstChild("Target_Enemy")
            if te and te.Value ~= enemyPart then
                fireBridge("Shadows", "Attack", "Attack", attackClass, enemyPart, sh.Name)
            end
        end
    end

    if Config.UseDoDamageBoost then
        for _, sh in ipairs(shadows) do
            local te = sh:FindFirstChild("Target_Enemy")
            if te and te.Value == enemyPart then
                local lastD = lastDamageDispatch[sh.Name] or 0
                if now - lastD >= 0.25 then
                    lastDamageDispatch[sh.Name] = now
                    fireBridge("Shadows", "Attack", "Do_Damage", sh.Name)
                end
            end
        end
    end

    if Config.AutoClick and now - lastClickDispatch >= 0.08 then
        lastClickDispatch = now
        fireBridge("Shadows", "Attack", "Click")
    end

    if Config.AutoRetreatStuck then
        local _, hrp = getChar()
        local clientShadows = Workspace:FindFirstChild("Client")
        local scFolder = clientShadows and clientShadows:FindFirstChild("Shadows")
        local myModels = scFolder and scFolder:FindFirstChild(tostring(LocalPlayer.UserId))
        for _, sh in ipairs(shadows) do
            local te = sh:FindFirstChild("Target_Enemy")
            local tv = te and te.Value
            if tv and (not tv.Parent or tv:GetAttribute("Died")) then
                fireBridge("Shadows", "Attack", "Retreat", sh.Name)
            elseif myModels and hrp then
                local mdl = myModels:FindFirstChild(sh.Name)
                local mRoot = mdl and mdl:FindFirstChild("HumanoidRootPart")
                if mRoot and (mRoot.Position - hrp.Position).Magnitude > 175 then
                    fireBridge("Shadows", "Attack", "Retreat", sh.Name)
                end
            end
        end
    end
end

--// Enemy Scanning & Target Priority Engine
local function getEnemyTier(worldName, enemyPart)
    local wd = WorldData[worldName]
    if wd then
        for _, e in ipairs(wd.Enemies) do
            if e.Id == enemyPart.Name then
                return e.Tier
            end
        end
    end
    if SharedEnemies and SharedEnemies[worldName] and SharedEnemies[worldName][enemyPart.Name] then
        return SharedEnemies[worldName][enemyPart.Name].Difficult or "Easy"
    end
    return "Easy"
end

local function getActiveQuestEnemyForWorld(worldName)
    local data = getData()
    if not data or not SharedQuestData or not SharedQuestUtils then return nil end

    -- Check storyline quest
    if SharedQuestData.Npcs then
        for npcName, qWorld in pairs(SharedQuestData.Npcs) do
            if qWorld == worldName then
                local qInfo, _, qStatus = SharedQuestUtils:Status(data, npcName)
                if qStatus == "active" and qInfo and qInfo.Enemy then
                    return qInfo.Enemy, npcName, qStatus
                elseif qStatus == "available" or qStatus == "complete" then
                    return nil, npcName, qStatus
                end
            end
        end
    end
    return nil
end

local function selectBestTarget(candidates, worldName, questEnemyId)
    if #candidates == 0 then return nil end
    local _, hrp = getChar()
    if not hrp then return candidates[1] end

    local enabledOrder = {}
    for _, p in ipairs(Config.TargetPriorities) do
        if p.Enabled then
            table.insert(enabledOrder, p.Id)
        end
    end

    local function scoreEnemy(part)
        local tier = getEnemyTier(worldName, part)
        local hp = tonumber(part:GetAttribute("Health")) or 0
        local dist = (part.Position - hrp.Position).Magnitude

        local bucket = 100
        for idx, pId in ipairs(enabledOrder) do
            if pId == "GlobalBoss" and (tier == "Global Boss" or tier == "Paradise Boss") then
                bucket = idx
                break
            elseif pId == "SecretBoss" and tier == "Secret Boss" then
                bucket = idx
                break
            elseif pId == "RaidBoss" and (tier == "Raid Boss" or tier == "Boss") then
                bucket = idx
                break
            elseif pId == "QuestTarget" and questEnemyId and part.Name == questEnemyId then
                bucket = idx
                break
            elseif pId == "Nearest" or pId == "LowestHP" then
                bucket = math.min(bucket, idx)
                break
            end
        end

        local tieBreaker = dist
        for _, pId in ipairs(enabledOrder) do
            if pId == "LowestHP" then
                tieBreaker = hp
                break
            elseif pId == "Nearest" then
                tieBreaker = dist
                break
            end
        end

        return bucket, tieBreaker
    end

    table.sort(candidates, function(a, b)
        local ba, ta = scoreEnemy(a)
        local bb, tb = scoreEnemy(b)
        if ba ~= bb then return ba < bb end
        return ta < tb
    end)

    return candidates[1]
end

--// Raid Scanning & Join Helpers
local function getRaidRoomsFolder()
    local raid = GamemodesFolder and GamemodesFolder:FindFirstChild("Raid")
    return raid and raid:FindFirstChild("Rooms"), raid
end

local function isRaidCooldownReady(raidId)
    local data = getData()
    if not data or type(data.Raid_Cooldowns) ~= "table" then return true end
    local readyAt = tonumber(data.Raid_Cooldowns[raidId]) or 0
    return Workspace:GetServerTimeNow() >= readyAt
end

local function findOpenRaidRoom(targetRaidId)
    local roomsFolder = getRaidRoomsFolder()
    if not roomsFolder then return nil end

    local bestRoom = nil
    local bestTimer = -1

    for _, room in ipairs(roomsFolder:GetChildren()) do
        local rId = room:GetAttribute("Raid")
        local status = room:GetAttribute("Status")
        local timer = tonumber(room:GetAttribute("Timer")) or 0
        local playersCount = tonumber(room:GetAttribute("Players")) or 0
        local ownerId = room:GetAttribute("OwnerUserId")

        if status == "Queue" and timer > 3 and ownerId ~= LocalPlayer.UserId then
            local matches = false
            if targetRaidId then
                matches = (rId == targetRaidId)
            else
                matches = (Config.RaidEnabled[rId] == true)
            end

            if matches and isMapUnlocked(rId) and isRaidCooldownReady(rId) then
                local rInfo = SharedRaid and SharedRaid:Get(rId)
                local maxP = rInfo and rInfo.Max_Players
                if not maxP or playersCount < maxP then
                    if timer > bestTimer then
                        bestTimer = timer
                        bestRoom = room
                    end
                end
            end
        end
    end

    return bestRoom
end

local lastRaidJoinAttempt = 0
local function tryJoinOrCreateRaid(raidFilter)
    if getCurrentMode() ~= nil then return false end
    if os.clock() - lastRaidJoinAttempt < 2.2 then return false end

    -- 1. Try joining an open room first (free for Jujutsu Raid!)
    if Config.AutoJoinOpenRooms then
        local room = findOpenRaidRoom(raidFilter)
        if room then
            lastRaidJoinAttempt = os.clock()
            StatusState.RaidStatus = "Joining " .. tostring(room:GetAttribute("Raid")) .. " (" .. tostring(room:GetAttribute("OwnerName") or "Room") .. ")"
            fireBridge("Gamemodes", "Raid", "Join", room.Name)
            return true
        end
    end

    -- 2. Try creating a room if enabled and key available
    if Config.AutoCreateRaid then
        if os.clock() - lastRaidJoinAttempt < 6 then return false end
        local tryList = {}
        if raidFilter then
            table.insert(tryList, raidFilter)
        else
            for _, rp in ipairs(Config.RaidPriorities) do
                if rp.Enabled and Config.RaidEnabled[rp.Id] then
                    table.insert(tryList, rp.Id)
                end
            end
        end

        for _, rId in ipairs(tryList) do
            local catalog = RaidCatalog[rId]
            local keyId = catalog and catalog.Key
            local hasKey = (not keyId) or (getInventoryCount(keyId) >= 1) or (getData() == nil)
            if isMapUnlocked(rId) and isRaidCooldownReady(rId) and hasKey then
                lastRaidJoinAttempt = os.clock()
                StatusState.RaidStatus = "Creating " .. (catalog and catalog.Display or rId)
                fireBridge("Gamemodes", "Raid", "Create", rId)
                return true
            end
        end
    end

    return false
end

--// Global Boss & Gamemode Availability Checks
local function findActiveGlobalBossWorld()
    if SharedGlobalBoss and SharedGlobalBoss.Get_Schedule then
        local isOpen = SharedGlobalBoss:Get_Schedule(Workspace:GetServerTimeNow())
        if not isOpen then return nil end
    end
    local server = Workspace:FindFirstChild("Server")
    local enemies = server and server:FindFirstChild("Enemies")
    if not enemies then return nil end

    for _, wName in ipairs(WorldOrder) do
        local wd = WorldData[wName]
        if wd and wd.GlobalBoss and isMapUnlocked(wName) then
            local wf = enemies:FindFirstChild(wName)
            if wf then
                for _, mob in ipairs(wf:GetChildren()) do
                    if mob.Name == wd.GlobalBoss and not mob:GetAttribute("Died") then
                        return wName, mob
                    end
                end
            end
        end
    end
    return nil
end

local function isHeianBossActive()
    local hb = GamemodesFolder and GamemodesFolder:FindFirstChild("Heian_Boss")
    return hb and hb:GetAttribute("Active") == true
end

local function isDemonKingActive()
    local dk = GamemodesFolder and GamemodesFolder:FindFirstChild("Demon_King")
    return dk and dk:GetAttribute("Active") == true
end

local function isTrialOpen(diff)
    local name = (diff == "Medium") and "Trial_Medium" or "Trial"
    local folder = GamemodesFolder and GamemodesFolder:FindFirstChild(name)
    local openVal = folder and folder:FindFirstChild("Open")
    local timerVal = folder and folder:FindFirstChild("Timer")
    if openVal and openVal.Value == true then
        if not timerVal or timerVal.Value > 3 then
            return true
        end
    end
    return false
end

--// Barrier Bypass inside Raid
local function applyRaidBarrierBypass(enable)
    pcall(function()
        for _, part in ipairs(CollectionService:GetTagged("Raid_Barrier")) do
            if part:IsA("BasePart") then
                part.CanCollide = not enable
            end
        end
    end)
end

--// Individual Mode Farm Execution
local function runRaidFarm()
    local raidRoom = LocalPlayer:GetAttribute("RaidRoom")
    if not raidRoom then return false end

    if Config.RaidBarrierBypass then
        applyRaidBarrierBypass(true)
    end

    local server = Workspace:FindFirstChild("Server")
    local raidFolder = server and server:FindFirstChild("Raid")
    local enemies = raidFolder and raidFolder:FindFirstChild("Enemies")
    if not enemies then return false end

    local candidates = {}
    local bossCandidates = {}

    for _, enemy in ipairs(enemies:GetChildren()) do
        if enemy:IsA("BasePart") and enemy:GetAttribute("RaidRoom") == raidRoom and not enemy:GetAttribute("Died") then
            if not enemy:GetAttribute("Barrier") then
                local raidId = LocalPlayer:GetAttribute("RaidId") or enemy:GetAttribute("Raid")
                local rInfo = raidId and RaidCatalog[raidId]
                if rInfo and ((rInfo.Bosses and rInfo.Bosses[enemy.Name]) or enemy.Name == rInfo.Boss) then
                    table.insert(bossCandidates, enemy)
                else
                    table.insert(candidates, enemy)
                end
            end
        end
    end

    local targetList = (#candidates > 0 and not Config.RaidPrioritizeBoss) and candidates or (#bossCandidates > 0 and bossCandidates or candidates)
    if Config.RaidPrioritizeBoss and #bossCandidates > 0 then
        targetList = bossCandidates
    elseif #candidates > 0 then
        targetList = candidates
    elseif #bossCandidates > 0 then
        targetList = bossCandidates
    end

    local _, hrp = getChar()
    if #targetList == 0 or not hrp then
        StatusState.TargetName = "Waiting next Raid wave..."
        return true
    end

    table.sort(targetList, function(a, b)
        return (a.Position - hrp.Position).Magnitude < (b.Position - hrp.Position).Magnitude
    end)

    local target = targetList[1]
    StatusState.TargetName = "[RAID] " .. target.Name
    warpToCFrame(target.CFrame)
    attackTarget("Raid", target)
    return true
end

local function runGenericGamemodeFarm(modeName)
    local server = Workspace:FindFirstChild("Server")
    if not server then return false end
    local enemies = nil

    if modeName == "Tower" then
        local tower = server:FindFirstChild("Tower")
        local activeRooms = tower and tower:FindFirstChild("ActiveRooms")
        local roomId = LocalPlayer:GetAttribute("TowerRoom")
        local room = activeRooms and roomId and activeRooms:FindFirstChild(roomId)
        enemies = room and room:FindFirstChild("Enemies")
    elseif modeName == "Trial" then
        local trial = server:FindFirstChild("Trial")
        enemies = trial and trial:FindFirstChild("Enemies")
    elseif modeName == "Defense" then
        local def = server:FindFirstChild("Defense")
        enemies = def and def:FindFirstChild("Enemies")
    end

    if not enemies then return false end
    local _, hrp = getChar()
    if not hrp then return false end

    local best = nil
    local bestDist = math.huge
    for _, enemy in ipairs(enemies:GetChildren()) do
        if enemy:IsA("BasePart") and not enemy:GetAttribute("Died") and not enemy:GetAttribute("Barrier") then
            local d = (enemy.Position - hrp.Position).Magnitude
            if d < bestDist then
                bestDist = d
                best = enemy
            end
        end
    end

    if not best then
        StatusState.TargetName = "Waiting " .. modeName .. " wave..."
        return true
    end

    StatusState.TargetName = "[" .. modeName:upper() .. "] " .. best.Name
    warpToCFrame(best.CFrame)
    attackTarget(modeName, best)
    return true
end

local function runWorldFarm(targetWorldOverride, forceMobId)
    local worldName = targetWorldOverride or (Config.AutoUseCurrentWorld and getCurrentMap() or Config.SelectedWorld)
    if not worldName or worldName == "" then return false end

    if getCurrentMode() ~= nil then return false end

    if getCurrentMap() ~= worldName then
        if Config.AutoWorldTeleport then
            StatusState.TargetName = "Teleporting to " .. worldName
            teleportToWorld(worldName)
            return true
        else
            return false
        end
    end

    local server = Workspace:FindFirstChild("Server")
    local enemiesRoot = server and server:FindFirstChild("Enemies")
    local worldEnemies = enemiesRoot and enemiesRoot:FindFirstChild(worldName)
    if not worldEnemies then
        StatusState.TargetName = "No enemy folder in " .. worldName
        return false
    end

    local questEnemyId = nil
    if Config.PrioritizeQuestMob and not forceMobId then
        questEnemyId = getActiveQuestEnemyForWorld(worldName)
    end

    local candidates = {}
    local mobFilter = Config.SelectedMobs[worldName] or {}

    for _, enemy in ipairs(worldEnemies:GetChildren()) do
        if enemy:IsA("BasePart") and enemy:GetAttribute("ID") and not enemy:GetAttribute("Died") and not enemy:GetAttribute("Barrier") then
            if forceMobId then
                if enemy.Name == forceMobId then
                    table.insert(candidates, enemy)
                end
            elseif Config.FarmAllMobsInWorld or mobFilter[enemy.Name] or (questEnemyId and enemy.Name == questEnemyId) then
                table.insert(candidates, enemy)
            end
        end
    end

    local target = selectBestTarget(candidates, worldName, questEnemyId)
    if not target then
        StatusState.TargetName = "Waiting respawn in " .. worldName
        return true
    end

    StatusState.TargetName = target.Name .. " (" .. worldName .. ")"
    warpToCFrame(target.CFrame)
    attackTarget("World", target)
    return true
end

--// Priority Scheduler Loop
local lastPrioritySwitch = 0
local function stepPriorityScheduler()
    if Config.MasterPaused then
        StatusState.ActiveActivity = "PAUSED"
        return
    end

    local mode = getCurrentMode()
    StatusState.CurrentMode = mode or "World"
    StatusState.CurrentWorld = getCurrentMap()

    -- 1. If already inside a Gamemode, farm it!
    if mode == "Raid" then
        StatusState.ActiveActivity = "Farming Raid"
        if Config.AutoFarmRaid then
            runRaidFarm()
        end
        if Config.AutoSkipDefenseWave then
            fireBridge("Gamemodes", "Raid", "Skip")
        end
        return
    elseif mode == "Trial" then
        StatusState.ActiveActivity = "Farming Trial"
        if Config.AutoFarmTrial then
            runGenericGamemodeFarm("Trial")
        end
        if Config.AutoSkipDefenseWave then
            fireBridge("Gamemodes", "Trial", "Skip")
        end
        if Config.TrialAutoLeaveWave and Config.TrialAutoLeaveWave > 0 then
            local diff = LocalPlayer:GetAttribute("Trial_Difficulty") or "Easy"
            local folder = GamemodesFolder and GamemodesFolder:FindFirstChild(diff == "Medium" and "Trial_Medium" or "Trial")
            local wave = folder and folder:FindFirstChild("Wave")
            if wave and wave.Value > Config.TrialAutoLeaveWave then
                fireBridge("Gamemodes", "Trial", "Leave")
            end
        end
        return
    elseif mode == "Tower" then
        StatusState.ActiveActivity = "Farming Tower"
        if Config.AutoFarmTower then
            runGenericGamemodeFarm("Tower")
        end
        if Config.AutoSkipDefenseWave then
            fireBridge("Gamemodes", "Tower", "Skip")
        end
        if Config.TowerAutoLeaveWave and Config.TowerAutoLeaveWave > 0 then
            local tower = GamemodesFolder and GamemodesFolder:FindFirstChild("Tower")
            local rooms = tower and tower:FindFirstChild("Rooms")
            local myRoom = rooms and rooms:FindFirstChild(LocalPlayer:GetAttribute("TowerRoom") or "")
            local wave = myRoom and myRoom:GetAttribute("Wave")
            if wave and wave > Config.TowerAutoLeaveWave then
                fireBridge("Gamemodes", "Tower", "Leave")
            end
        end
        return
    elseif mode == "Defense" then
        StatusState.ActiveActivity = "Farming Invasion"
        if Config.AutoFarmDefense then
            runGenericGamemodeFarm("Defense")
        end
        if Config.AutoSkipDefenseWave then
            fireBridge("Gamemodes", "Defense", "Skip")
        end
        return
    end

    -- 2. In World Mode: evaluate Activity Priority Queue OR Direct Toggles
    if Config.ActivityPriorityEnabled then
        for _, act in ipairs(Config.ActivityPriorities) do
            if act.Enabled then
                if act.Id == "JujutsuRaid" and Config.AutoJoinJujutsuRaid then
                    if tryJoinOrCreateRaid("Jujutsu High") then
                        StatusState.ActiveActivity = "Joining Jujutsu Raid"
                        return
                    end
                elseif act.Id == "AllRaids" and Config.AutoJoinAllRaids then
                    for _, rp in ipairs(Config.RaidPriorities) do
                        if rp.Enabled and Config.RaidEnabled[rp.Id] and rp.Id ~= "Jujutsu High" then
                            if tryJoinOrCreateRaid(rp.Id) then
                                StatusState.ActiveActivity = "Joining " .. rp.Id .. " Raid"
                                return
                            end
                        end
                    end
                elseif act.Id == "GlobalBoss" and Config.AutoFarmGlobalBoss then
                    local gbWorld, gbMob = findActiveGlobalBossWorld()
                    if gbWorld and gbMob then
                        StatusState.ActiveActivity = "Global Boss (" .. gbWorld .. ")"
                        runWorldFarm(gbWorld, gbMob.Name)
                        return
                    end
                elseif act.Id == "HeianBoss" and (Config.AutoFarmHeianBoss or Config.AutoSummonHeianBoss) then
                    if isMapUnlocked("Jujutsu High") then
                        if Config.AutoSummonHeianBoss and not isHeianBossActive() and getInventoryCount("HeianKey") >= 1 then
                            fireBridge("General", "Heian_Boss", "Summon")
                        end
                        if Config.AutoFarmHeianBoss and isHeianBossActive() then
                            StatusState.ActiveActivity = "Heian Boss (SokonaHeian)"
                            runWorldFarm("Jujutsu High", "SokonaHeian")
                            return
                        end
                    end
                elseif act.Id == "DemonKing" and Config.AutoFarmDemonKing then
                    if isMapUnlocked("Slayer Island") and isDemonKingActive() then
                        StatusState.ActiveActivity = "Infinite Castle"
                        if getCurrentMap() ~= "Infinite Castle" then
                            fireBridge("General", "InfiniteCastle", "Enter")
                            return
                        else
                            runWorldFarm("Infinite Castle")
                            return
                        end
                    end
                elseif act.Id == "Invasion" and (Config.AutoJoinDefense or Config.AutoOpenDefense) then
                    local defFolder = GamemodesFolder and GamemodesFolder:FindFirstChild("Defense")
                    local status = defFolder and defFolder:GetAttribute("Status")
                    if status == "Queue" and Config.AutoJoinDefense then
                        StatusState.ActiveActivity = "Joining Invasion"
                        fireBridge("Gamemodes", "Defense", "Join")
                        return
                    elseif status == "Closed" and Config.AutoOpenDefense and getInventoryCount("HollowKey") >= 1 then
                        fireBridge("Gamemodes", "Defense", "Auto_Open")
                    end
                elseif act.Id == "TimeTrial" and (Config.AutoJoinTrialEasy or Config.AutoJoinTrialMedium) then
                    if Config.AutoJoinTrialMedium and isTrialOpen("Medium") then
                        StatusState.ActiveActivity = "Joining Trial Medium"
                        fireBridge("Gamemodes", "Trial", "Join", "Medium")
                        return
                    elseif Config.AutoJoinTrialEasy and isTrialOpen("Easy") then
                        StatusState.ActiveActivity = "Joining Trial Easy"
                        fireBridge("Gamemodes", "Trial", "Join", "Easy")
                        return
                    end
                elseif act.Id == "Tower" and (Config.AutoJoinTower or Config.AutoCreateTower) then
                    local tower = GamemodesFolder and GamemodesFolder:FindFirstChild("Tower")
                    local rooms = tower and tower:FindFirstChild("Rooms")
                    if Config.AutoJoinTower and rooms then
                        for _, rm in ipairs(rooms:GetChildren()) do
                            if rm:GetAttribute("Status") == "Queue" and (tonumber(rm:GetAttribute("Timer")) or 0) > 3 then
                                StatusState.ActiveActivity = "Joining Tower"
                                fireBridge("Gamemodes", "Tower", "Join", rm.Name)
                                return
                            end
                        end
                    end
                    if Config.AutoCreateTower and getInventoryCount("TowerKey") >= 1 then
                        StatusState.ActiveActivity = "Creating Tower"
                        fireBridge("Gamemodes", "Tower", "Create", true)
                        return
                    end
                elseif act.Id == "WorldFarm" and Config.AutoFarmWorld then
                    StatusState.ActiveActivity = "Farming " .. (Config.AutoUseCurrentWorld and getCurrentMap() or Config.SelectedWorld)
                    runWorldFarm()
                    return
                end
            end
        end
    else
        -- Direct non-prioritized fallback
        if Config.AutoJoinJujutsuRaid and tryJoinOrCreateRaid("Jujutsu High") then
            StatusState.ActiveActivity = "Joining Jujutsu Raid"
            return
        end
        if Config.AutoJoinAllRaids and tryJoinOrCreateRaid(nil) then
            StatusState.ActiveActivity = "Joining Raid"
            return
        end
        if Config.AutoFarmWorld then
            StatusState.ActiveActivity = "Farming " .. (Config.AutoUseCurrentWorld and getCurrentMap() or Config.SelectedWorld)
            runWorldFarm()
            return
        end
    end

    StatusState.ActiveActivity = "Idle / Scanning"
    StatusState.TargetName = "None"
end

--// QoL Automation Loop (Drops, Quests, Claims, Potions, Ranks, Merchants, Stars)
local lastQoLTick = 0
local KnownCodes = {
    "UPDATE5", "UPDATE4", "UPDATE3", "UPDATE2", "UPDATE1",
    "RELEASE", "SORRYFORSHUTDOWN", "SORRYFORBUGS", "100KFAVS",
    "120KFAVORITES", "5MVISITS", "JUJUTSU", "HUNTER", "SOLO",
}

local function stepQoL()
    if Config.MasterPaused then return end

    -- Fast Drop Collection (every tick)
    if Config.AutoCollectDrops then
        local client = Workspace:FindFirstChild("Client")
        local drops = client and client:FindFirstChild("Drops")
        if drops then
            for _, drop in ipairs(drops:GetChildren()) do
                fireBridge("General", "Drops", "Collect", drop.Name)
                StatusState.DropsCollected = StatusState.DropsCollected + 1
            end
        end
    end

    local now = os.clock()
    if now - lastQoLTick < 2.5 then return end
    lastQoLTick = now

    local data = getData()

    -- Auto Quests
    if Config.AutoQuestWorld then
        if SharedQuestData and SharedQuestUtils and data then
            for npcName, qWorld in pairs(SharedQuestData.Npcs or {}) do
                local _, _, status = SharedQuestUtils:Status(data, npcName)
                if status == "complete" then
                    fireBridge("General", "Quest", "Complete", npcName)
                elseif status == "available" and (qWorld == getCurrentMap() or qWorld == Config.SelectedWorld) then
                    fireBridge("General", "Quest", "Accept", npcName)
                end
            end
        else
            local wd = WorldData[getCurrentMap()] or WorldData[Config.SelectedWorld]
            if wd and wd.QuestNpc then
                fireBridge("General", "Quest", "Complete", wd.QuestNpc)
                fireBridge("General", "Quest", "Accept", wd.QuestNpc)
            end
        end
    end

    if Config.AutoQuestSecret and SharedQuestData and SharedQuestUtils and data then
        for sideKey, _ in pairs(SharedQuestData.SideQuests or {}) do
            if sideKey:find("SecretMission") then
                local _, _, status = SharedQuestUtils:Status(data, sideKey)
                if status == "complete" then
                    fireBridge("General", "Quest", "Complete", sideKey)
                elseif status == "available" then
                    fireBridge("General", "Quest", "Accept", sideKey)
                end
            end
        end
    end

    if Config.AutoQuestSpecial and SharedQuestUtils and data then
        for _, sp in ipairs({"QuestlineEternalPrison", "RayleighHakiQuest"}) do
            local _, _, status = SharedQuestUtils:Status(data, sp)
            if status == "complete" then
                fireBridge("General", "Quest", "Complete", sp)
            elseif status == "available" then
                fireBridge("General", "Quest", "Accept", sp)
            end
        end
    end

    -- Auto Claims
    if Config.AutoClaimDaily then
        for day = 1, 7 do
            if not data or not data.DailyRewards or not data.DailyRewards.Claimed or not data.DailyRewards.Claimed["Day" .. day] then
                if not data or not data.DailyRewards or data.DailyRewards.Streak == day then
                    fireBridge("General", "DailyRewards", "Claim", day)
                end
            end
        end
    end

    if Config.AutoClaimLevel then
        local lvl = data and data.Level or 1
        local claimed = data and data.LevelRewards and data.LevelRewards.Claimed
        for i = 1, math.min(lvl, 60) do
            if not claimed or not claimed["Level" .. i] then
                fireBridge("General", "LevelRewards", "Claim", i)
            end
        end
    end

    if Config.AutoClaimTowerPass then
        local wave = data and data.Stats and data.Stats["Tower Wave"] or 0
        local claimed = data and data.TowerPass and data.TowerPass.Claimed
        for i = 1, math.min(wave, 50) do
            if not claimed or not claimed["Reward" .. i] then
                fireBridge("General", "TowerPass", "Claim", i)
            end
        end
    end

    if Config.AutoClaimAchievements then
        if data and data.Achievements and data.Settings and data.Settings["Auto Claim Achievements"] ~= true then
            fireBridge("General", "Achievements", "ToggleAutoClaim")
        end
    end

    if Config.AutoClaimMail then
        fireBridge("General", "Mail", "ClaimAll")
        if Config.AutoDeleteMail then
            fireBridge("General", "Mail", "DeleteAll")
        end
    end

    if Config.AutoCollectCrates then
        fireBridge("General", "Crates", "Daily")
        fireBridge("General", "Crates", "Group")
    end

    if Config.AutoVerify then
        fireBridge("General", "Verify", "CheckAll")
    end

    -- Auto Potions
    if Config.AutoUsePotions and data then
        local used = data.Potions_Used or {}
        for potId, enabled in pairs(Config.PotionList) do
            if enabled and (tonumber(used[potId]) or 0) <= 0 and getInventoryCount(potId) >= 1 then
                fireBridge("General", "Potions", "Use", potId, 1)
            end
        end
    end

    -- Auto Rank Upgrades
    if Config.AutoRankUpNinja then
        fireBridge("General", "NinjaRanks", "RankUp")
    end
    if Config.AutoRankUpGhoul then
        fireBridge("General", "GhoulRanks", "RankUp")
    end
    if Config.AutoRankUpExorcism then
        fireBridge("General", "Exorcism", "Promote")
    end
    if Config.AutoRankUpHunter then
        fireBridge("General", "Hunter_License", "Promote")
    end
    if Config.AutoUpgradeRange then
        fireBridge("General", "RangeUpgrade", "Upgrade")
    end

    -- Auto Merchant
    if Config.AutoBuyMerchant then
        for slotName, enabled in pairs(Config.MerchantSlots) do
            if enabled then
                fireBridge("General", "Merchant", "Buy", slotName)
            end
        end
    end
    if Config.AutoBuySlayerMerchant then
        for i = 1, 8 do
            fireBridge("General", "Slayer_Merchant", "Buy", i)
        end
    end

    -- Auto Summon Star
    if Config.AutoSummonStar then
        local targetStar = Config.StarUseCurrentWorld and getCurrentMap() or Config.StarWorld
        if targetStar and targetStar ~= "Lobby" and targetStar ~= "Infinite Castle" then
            fireBridge("General", "Stars", "Multi", targetStar)
        end
    end

    -- Auto Haki & Mount
    if Config.AutoToggleHaki then
        local char = LocalPlayer.Character
        if char and not char:GetAttribute("Haki_Active") and data and data.Haki and data.Haki.Unlocked then
            fireBridge("General", "Haki", "Toggle")
        end
    end
    if Config.AutoUseMount then
        local char = LocalPlayer.Character
        if char and not char:GetAttribute("Mount_Loaded") and getCurrentMode() == nil then
            fireBridge("General", "Mounts", "Use")
        end
    end
end

-- Auto Equip Best loop (separate slower timer)
local lastEquipBest = 0
local function stepEquipBest()
    if Config.MasterPaused or not Config.AutoEquipBest then return end
    local now = os.clock()
    if now - lastEquipBest < (Config.AutoEquipBestInterval or 30) then return end
    lastEquipBest = now
    fireBridge("General", "AutoBest", "Equip", Config.AutoBestStat or "Damage")
end

--// NoClip & Anti-Void Heartbeat
addConnection(RunService.Stepped:Connect(function()
    if not Running or Config.MasterPaused then return end
    local char, hrp = getChar()
    if not char or not hrp then return end

    local isFarming = Config.AutoFarmWorld or Config.AutoFarmRaid or Config.AutoFarmTrial or Config.AutoFarmTower or Config.AutoFarmDefense or Config.AutoFarmGlobalBoss or Config.AutoFarmHeianBoss
    if Config.NoClip and isFarming then
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") and part.CanCollide then
                part.CanCollide = false
            end
        end
    end

    if isFarming and (Config.AttackOffsetY or 0) > 1 then
        hrp.AssemblyLinearVelocity = Vector3.zero
    end

    if Config.AntiVoid and hrp.Position.Y < -120 then
        local server = Workspace:FindFirstChild("Server")
        local spawns = server and server:FindFirstChild("Maps_Spawns")
        local sp = spawns and spawns:FindFirstChild(getCurrentMap())
        if sp then
            hrp.AssemblyLinearVelocity = Vector3.zero
            char:PivotTo(sp.CFrame + Vector3.new(0, 5, 0))
        end
    end
end))

--// Anti-AFK
addConnection(LocalPlayer.Idled:Connect(function()
    if Config.AntiAFK then
        pcall(function()
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2.new())
        end)
    end
end))

--// FPS Booster
local function applyFPSBoost(enabled)
    pcall(function()
        Lighting.GlobalShadows = not enabled
        Lighting.FogEnd = enabled and 9e9 or 100000
        for _, v in ipairs(Workspace:GetDescendants()) do
            if v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Smoke") or v:IsA("Fire") or v:IsA("Sparkles") then
                v.Enabled = not enabled
            elseif enabled and (v:IsA("Decal") or v:IsA("Texture")) then
                v.Transparency = 1
            end
        end
    end)
end

--// Main Automation Loops
task.spawn(function()
    while Running do
        local ok, err = pcall(stepPriorityScheduler)
        if not ok then
            StatusState.ActiveActivity = "Err: " .. tostring(err):sub(1, 35)
        end
        task.wait(math.max(Config.AttackDelay or 0.12, 0.05))
    end
end)

task.spawn(function()
    while Running do
        pcall(stepQoL)
        pcall(stepEquipBest)
        task.wait(0.25)
    end
end)

-- ============================================================================
--   UX / UI ENGINE: ABSOLUTE HUB (Dark Purple + Black Premium)
-- ============================================================================
local COLORS = {
    bg = Color3.fromRGB(9, 8, 15),
    panel = Color3.fromRGB(17, 14, 27),
    panel2 = Color3.fromRGB(24, 19, 38),
    panel3 = Color3.fromRGB(31, 23, 49),
    purple = Color3.fromRGB(153, 75, 255),
    purple2 = Color3.fromRGB(105, 45, 195),
    purpleSoft = Color3.fromRGB(191, 145, 255),
    white = Color3.fromRGB(245, 240, 255),
    muted = Color3.fromRGB(159, 148, 180),
    green = Color3.fromRGB(72, 220, 143),
    red = Color3.fromRGB(255, 99, 120),
    yellow = Color3.fromRGB(251, 191, 36),
    border = Color3.fromRGB(70, 48, 102),
}

local function make(className, props, parent)
    local obj = Instance.new(className)
    for k, v in pairs(props or {}) do obj[k] = v end
    obj.Parent = parent
    return obj
end

local function corner(parent, radius)
    return make("UICorner", {CornerRadius = UDim.new(0, radius or 10)}, parent)
end

local function stroke(parent, color, transparency, thickness)
    return make("UIStroke", {
        Color = color or COLORS.border,
        Transparency = transparency or 0.35,
        Thickness = thickness or 1,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    }, parent)
end

local function padding(parent, t, b, l, r)
    return make("UIPadding", {
        PaddingTop = UDim.new(0, t or 8),
        PaddingBottom = UDim.new(0, b or 8),
        PaddingLeft = UDim.new(0, l or 10),
        PaddingRight = UDim.new(0, r or 10),
    }, parent)
end

local function label(parent, text, size, color, font)
    return make("TextLabel", {
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = color or COLORS.white,
        TextSize = size or 14,
        Font = font or Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        TextWrapped = true,
    }, parent)
end

local GuiParent = PlayerGui
pcall(function()
    if gethui then
        GuiParent = gethui()
    elseif game:GetService("CoreGui") then
        GuiParent = game:GetService("CoreGui")
    end
end)

local ScreenGui = make("ScreenGui", {
    Name = CORE_UI_NAME,
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    IgnoreGuiInset = true,
}, GuiParent)

-- Toast Notification Container
local ToastHolder = make("Frame", {
    Size = UDim2.new(0, 310, 1, -40),
    Position = UDim2.new(1, -326, 0, 20),
    BackgroundTransparency = 1,
}, ScreenGui)
make("UIListLayout", {
    VerticalAlignment = Enum.VerticalAlignment.Bottom,
    Padding = UDim.new(0, 8),
}, ToastHolder)

local function notify(title, msg, accent)
    task.spawn(function()
        if not ToastHolder or not ToastHolder.Parent then return end
        local card = make("Frame", {
            Size = UDim2.new(1, 0, 0, 58),
            BackgroundColor3 = COLORS.panel,
            BackgroundTransparency = 0.04,
            BorderSizePixel = 0,
        }, ToastHolder)
        corner(card, 10)
        stroke(card, accent or COLORS.purple, 0.18, 1.2)

        local bar = make("Frame", {
            Size = UDim2.new(0, 4, 1, -14),
            Position = UDim2.fromOffset(7, 7),
            BackgroundColor3 = accent or COLORS.purple,
            BorderSizePixel = 0,
        }, card)
        corner(bar, 2)

        local tLbl = label(card, title, 13, COLORS.white, Enum.Font.GothamBold)
        tLbl.Position = UDim2.fromOffset(18, 7)
        tLbl.Size = UDim2.new(1, -26, 0, 18)

        local mLbl = label(card, msg, 11, COLORS.muted, Enum.Font.Gotham)
        mLbl.Position = UDim2.fromOffset(18, 27)
        mLbl.Size = UDim2.new(1, -26, 0, 22)
        mLbl.TextWrapped = false
        mLbl.TextTruncate = Enum.TextTruncate.AtEnd

        task.wait(3)
        if card and card.Parent then
            TweenService:Create(card, TweenInfo.new(0.25), {BackgroundTransparency = 1}):Play()
            task.wait(0.25)
            card:Destroy()
        end
    end)
end

-- Main Window
local vp = Workspace.CurrentCamera and Workspace.CurrentCamera.ViewportSize or Vector2.new(1920, 1080)
local initW = (vp.X > 0) and math.clamp(vp.X - 60, 780, 1120) or 1120
local initH = (vp.Y > 0) and math.clamp(vp.Y - 60, 520, 720) or 720
local normalSize = UDim2.fromOffset(initW, initH)
local normalPos = UDim2.new(0.5, -math.floor(initW / 2), 0.5, -math.floor(initH / 2))

local window = make("Frame", {
    Name = "MainWindow",
    Size = normalSize,
    Position = normalPos,
    BackgroundColor3 = COLORS.bg,
    BorderSizePixel = 0,
    ClipsDescendants = true,
}, ScreenGui)
corner(window, 16)
stroke(window, COLORS.purple, 0.12, 1.5)

-- Topbar
local topbar = make("Frame", {
    Size = UDim2.new(1, 0, 0, 62),
    BackgroundColor3 = COLORS.panel,
    BorderSizePixel = 0,
}, window)
make("Frame", {
    Position = UDim2.new(0, 0, 1, -2),
    Size = UDim2.new(1, 0, 0, 2),
    BackgroundColor3 = COLORS.purple,
    BorderSizePixel = 0,
}, topbar)

local brand = label(topbar, "✦  ABSOLUTE HUB", 21, COLORS.purpleSoft, Enum.Font.GothamBold)
brand.Position = UDim2.fromOffset(22, 0)
brand.Size = UDim2.new(0, 200, 1, 0)

local subtitle = label(topbar, "ANIME PARADISE  •  v2.0", 10, COLORS.muted, Enum.Font.GothamMedium)
subtitle.Position = UDim2.fromOffset(226, 3)
subtitle.Size = UDim2.new(0, 175, 1, 0)

-- Live Status Pill in Topbar
local StatusPill = make("Frame", {
    AnchorPoint = Vector2.new(0, 0.5),
    Position = UDim2.new(0, 408, 0.5, 0),
    Size = UDim2.new(1, -686, 0, 32),
    BackgroundColor3 = COLORS.panel2,
    BorderSizePixel = 0,
}, topbar)
corner(StatusPill, 15)
stroke(StatusPill, COLORS.border, 0.35, 1)

local StatusDot = make("Frame", {
    Size = UDim2.fromOffset(8, 8),
    Position = UDim2.new(0, 12, 0.5, -4),
    BackgroundColor3 = COLORS.green,
    BorderSizePixel = 0,
}, StatusPill)
corner(StatusDot, 4)

local StatusPillText = label(StatusPill, "Idle / Scanning", 11, COLORS.white, Enum.Font.GothamMedium)
StatusPillText.Position = UDim2.fromOffset(26, 0)
StatusPillText.Size = UDim2.new(1, -34, 1, 0)
StatusPillText.TextWrapped = false
StatusPillText.TextTruncate = Enum.TextTruncate.AtEnd

-- Topbar Master Pause Button
local MasterPauseBtn = make("TextButton", {
    AnchorPoint = Vector2.new(1, 0.5),
    Position = UDim2.new(1, -140, 0.5, 0),
    Size = UDim2.fromOffset(118, 32),
    BackgroundColor3 = Config.MasterPaused and COLORS.yellow or COLORS.panel2,
    BorderSizePixel = 0,
    Font = Enum.Font.GothamBold,
    TextSize = 11,
    TextColor3 = Config.MasterPaused and Color3.new(0, 0, 0) or COLORS.white,
    Text = Config.MasterPaused and "▶ RESUME" or "⏸ PAUSE ALL",
    AutoButtonColor = false,
}, topbar)
corner(MasterPauseBtn, 8)
stroke(MasterPauseBtn, COLORS.border, 0.35, 1)

-- Window Control Buttons
local windowButtons = make("Frame", {
    BackgroundTransparency = 1,
    AnchorPoint = Vector2.new(1, 0.5),
    Position = UDim2.new(1, -16, 0.5, 0),
    Size = UDim2.fromOffset(112, 34),
}, topbar)

local function titleButton(text, color, x)
    local b = make("TextButton", {
        Text = text,
        Font = Enum.Font.GothamBold,
        TextSize = 16,
        TextColor3 = color,
        BackgroundColor3 = COLORS.panel2,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(x, 0),
        Size = UDim2.fromOffset(32, 32),
        AutoButtonColor = true,
    }, windowButtons)
    corner(b, 8)
    stroke(b, COLORS.border, 0.45, 1)
    return b
end

local minimize = titleButton("—", COLORS.white, 0)
local maximize = titleButton("□", COLORS.purpleSoft, 38)
local close = titleButton("×", COLORS.red, 76)

-- Sidebar
local sidebar = make("Frame", {
    Position = UDim2.fromOffset(0, 62),
    Size = UDim2.new(0, 224, 1, -62),
    BackgroundColor3 = COLORS.panel,
    BorderSizePixel = 0,
}, window)
make("Frame", {
    AnchorPoint = Vector2.new(1, 0),
    Position = UDim2.new(1, 0, 0, 0),
    Size = UDim2.new(0, 1, 1, 0),
    BackgroundColor3 = COLORS.border,
    BackgroundTransparency = 0.35,
    BorderSizePixel = 0,
}, sidebar)

local sideHeading = label(sidebar, "WORKSPACE", 10, COLORS.muted, Enum.Font.GothamBold)
sideHeading.Position = UDim2.fromOffset(18, 18)
sideHeading.Size = UDim2.new(1, -36, 0, 22)

local nav = make("ScrollingFrame", {
    Position = UDim2.fromOffset(10, 48),
    Size = UDim2.new(1, -20, 1, -104),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = COLORS.purple,
    CanvasSize = UDim2.new(),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
}, sidebar)
make("UIListLayout", {
    Padding = UDim.new(0, 6),
    SortOrder = Enum.SortOrder.LayoutOrder,
}, nav)

local sideFoot = label(
    sidebar,
    (Config.MasterPaused and "●  PAUSED  •  " or "●  ACTIVE  •  ") .. (Config.UIKeybind or "RightShift"),
    10,
    Config.MasterPaused and COLORS.yellow or COLORS.green,
    Enum.Font.GothamBold
)
sideFoot.Position = UDim2.new(0, 18, 1, -40)
sideFoot.Size = UDim2.new(1, -30, 0, 24)

local function syncPauseVisuals()
    MasterPauseBtn.BackgroundColor3 = Config.MasterPaused and COLORS.yellow or COLORS.panel2
    MasterPauseBtn.TextColor3 = Config.MasterPaused and Color3.new(0, 0, 0) or COLORS.white
    MasterPauseBtn.Text = Config.MasterPaused and "▶ RESUME" or "⏸ PAUSE ALL"
    sideFoot.Text = (Config.MasterPaused and "●  PAUSED  •  " or "●  ACTIVE  •  ") .. (Config.UIKeybind or "RightShift")
    sideFoot.TextColor3 = Config.MasterPaused and COLORS.yellow or COLORS.green
end

MasterPauseBtn.MouseButton1Click:Connect(function()
    Config.MasterPaused = not Config.MasterPaused
    syncPauseVisuals()
    notify("Absolute Hub", Config.MasterPaused and "All automation PAUSED" or "Automation RESUMED", Config.MasterPaused and COLORS.yellow or COLORS.green)
end)

-- Content Area
local content = make("Frame", {
    Position = UDim2.fromOffset(224, 62),
    Size = UDim2.new(1, -224, 1, -62),
    BackgroundTransparency = 1,
}, window)

local pageHeader = make("Frame", {
    Position = UDim2.fromOffset(24, 18),
    Size = UDim2.new(1, -48, 0, 62),
    BackgroundTransparency = 1,
}, content)

local pageTitle = label(pageHeader, "Dashboard", 25, COLORS.white, Enum.Font.GothamBold)
pageTitle.Size = UDim2.new(1, 0, 0, 34)
local pageDesc = label(pageHeader, "Overview", 12, COLORS.muted)
pageDesc.Position = UDim2.fromOffset(0, 34)
pageDesc.Size = UDim2.new(1, 0, 0, 22)

local pageBodyHolder = make("Frame", {
    Position = UDim2.fromOffset(24, 94),
    Size = UDim2.new(1, -48, 1, -116),
    BackgroundTransparency = 1,
}, content)

-- Resize Grip
local grip = make("TextButton", {
    Name = "ResizeGrip",
    AnchorPoint = Vector2.new(1, 1),
    Position = UDim2.new(1, -5, 1, -5),
    Size = UDim2.fromOffset(22, 22),
    BackgroundColor3 = COLORS.purple2,
    BorderSizePixel = 0,
    Text = "◢",
    TextColor3 = COLORS.white,
    TextSize = 13,
    Font = Enum.Font.GothamBold,
    ZIndex = 20,
}, window)
corner(grip, 6)

-- Window Drag / Resize / Min / Max / Close / Keybind
local minimized = false
local maximized = false

local function applyChromeVisibility()
    sidebar.Visible = not minimized
    content.Visible = not minimized
    grip.Visible = (not minimized) and (not maximized)
    subtitle.Visible = not minimized
    StatusPill.Visible = not minimized
    MasterPauseBtn.Visible = not minimized
end

local dragging, dragStart, startPosition = false, nil, nil
topbar.InputBegan:Connect(function(input)
    if (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) and not maximized then
        dragging = true
        dragStart = input.Position
        startPosition = window.Position
    end
end)
addConnection(UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        local nextPos = UDim2.new(
            startPosition.X.Scale, startPosition.X.Offset + delta.X,
            startPosition.Y.Scale, startPosition.Y.Offset + delta.Y
        )
        window.Position = nextPos
        if not minimized and not maximized then
            normalPos = nextPos
        end
    end
end))
addConnection(UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end))

local resizing, resizeStart, startSize = false, nil, nil
grip.InputBegan:Connect(function(input)
    if (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) and not minimized and not maximized then
        resizing = true
        resizeStart = input.Position
        startSize = window.AbsoluteSize
    end
end)
addConnection(UserInputService.InputChanged:Connect(function(input)
    if resizing and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - resizeStart
        local w = math.clamp(startSize.X + delta.X, 780, 1500)
        local h = math.clamp(startSize.Y + delta.Y, 520, 1000)
        normalSize = UDim2.fromOffset(w, h)
        window.Size = normalSize
    end
end))
addConnection(UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        resizing = false
    end
end))

minimize.MouseButton1Click:Connect(function()
    if not minimized and not maximized then
        normalSize = window.Size
        normalPos = window.Position
    end
    minimized = not minimized
    applyChromeVisibility()
    if minimized then
        window.Size = UDim2.fromOffset(420, 62)
    elseif maximized then
        window.Size = UDim2.new(1, -40, 1, -40)
        window.Position = UDim2.fromOffset(20, 20)
    else
        window.Size = normalSize
        window.Position = normalPos
    end
end)

maximize.MouseButton1Click:Connect(function()
    if not maximized and not minimized then
        normalSize = window.Size
        normalPos = window.Position
    end
    maximized = not maximized
    minimized = false
    applyChromeVisibility()
    if maximized then
        window.Size = UDim2.new(1, -40, 1, -40)
        window.Position = UDim2.fromOffset(20, 20)
    else
        window.Size = normalSize
        window.Position = normalPos
    end
end)

local function fullUnload()
    Running = false
    Config.MasterPaused = true
    cancelTween()
    applyRaidBarrierBypass(false)
    for _, c in ipairs(Connections) do
        pcall(function() c:Disconnect() end)
    end
    table.clear(Connections)
    if ScreenGui and ScreenGui.Parent then
        ScreenGui:Destroy()
    end
end

if getgenv then
    getgenv().AbsoluteHubCleanup = fullUnload
end

close.MouseButton1Click:Connect(fullUnload)

addConnection(UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    local ok, kc = pcall(function() return Enum.KeyCode[Config.UIKeybind] end)
    if ok and kc and input.KeyCode == kc then
        window.Visible = not window.Visible
    end
end))

--// UI Component Builder Library (Dark Purple + Black Premium Style)
local Tabs = {}
local TabButtons = {}
local ActiveTabName = nil
local UIRefreshCallbacks = {}

local function registerRefresh(fn, aliveObj)
    table.insert(UIRefreshCallbacks, {Fn = fn, Alive = aliveObj})
end

local function refreshAllUI(skipFn)
    for i = #UIRefreshCallbacks, 1, -1 do
        local entry = UIRefreshCallbacks[i]
        if entry.Alive and not entry.Alive.Parent then
            table.remove(UIRefreshCallbacks, i)
        elseif entry.Fn ~= skipFn then
            pcall(entry.Fn)
        end
    end
end

local function createTab(name, icon, descText, order)
    local page = make("ScrollingFrame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 4,
        ScrollBarImageColor3 = COLORS.purple,
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Visible = false,
    }, pageBodyHolder)
    make("UIListLayout", {
        Padding = UDim.new(0, 12),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, page)
    padding(page, 0, 8, 0, 6)

    local btn = make("TextButton", {
        Size = UDim2.new(1, 0, 0, 46),
        BackgroundColor3 = COLORS.panel,
        BorderSizePixel = 0,
        Text = "",
        LayoutOrder = order or (#Tabs + 1),
        AutoButtonColor = true,
    }, nav)
    corner(btn, 9)

    local iconLbl = label(btn, icon or "✦", 19, COLORS.purpleSoft, Enum.Font.GothamBold)
    iconLbl.Position = UDim2.fromOffset(12, 0)
    iconLbl.Size = UDim2.fromOffset(28, 46)

    local nameLbl = label(btn, name, 12, COLORS.white, Enum.Font.GothamBold)
    nameLbl.Position = UDim2.fromOffset(46, 4)
    nameLbl.Size = UDim2.new(1, -52, 0, 20)
    nameLbl.TextWrapped = false
    nameLbl.TextTruncate = Enum.TextTruncate.AtEnd

    local descLbl = label(btn, descText or "", 9, COLORS.muted)
    descLbl.Position = UDim2.fromOffset(46, 23)
    descLbl.Size = UDim2.new(1, -52, 0, 16)
    descLbl.TextWrapped = false
    descLbl.TextTruncate = Enum.TextTruncate.AtEnd

    Tabs[name] = {Page = page, Desc = descText or ""}
    TabButtons[name] = btn

    btn.MouseButton1Click:Connect(function()
        for tName, info in pairs(Tabs) do
            info.Page.Visible = (tName == name)
            local b = TabButtons[tName]
            if b then
                TweenService:Create(b, TweenInfo.new(0.15), {
                    BackgroundColor3 = (tName == name) and COLORS.purple2 or COLORS.panel
                }):Play()
            end
        end
        ActiveTabName = name
        pageTitle.Text = name
        pageDesc.Text = descText or ""
    end)

    if not ActiveTabName then
        ActiveTabName = name
        page.Visible = true
        btn.BackgroundColor3 = COLORS.purple2
        pageTitle.Text = name
        pageDesc.Text = descText or ""
    end

    return page
end

local function createSection(parent, title, sub)
    local card = make("Frame", {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = COLORS.panel,
        BorderSizePixel = 0,
    }, parent)
    corner(card, 12)
    stroke(card, COLORS.border, 0.55, 1)
    padding(card, 14, 14, 16, 16)

    make("UIListLayout", {
        Padding = UDim.new(0, 8),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, card)

    local headerBox = make("Frame", {
        Size = UDim2.new(1, 0, 0, sub and 42 or 24),
        BackgroundTransparency = 1,
        LayoutOrder = 0,
    }, card)

    local tLbl = label(headerBox, title, 15, COLORS.white, Enum.Font.GothamBold)
    tLbl.Size = UDim2.new(1, 0, 0, 22)

    if sub then
        local sLbl = label(headerBox, sub, 11, COLORS.muted, Enum.Font.Gotham)
        sLbl.Position = UDim2.fromOffset(0, 22)
        sLbl.Size = UDim2.new(1, 0, 0, 18)
        sLbl.TextWrapped = false
        sLbl.TextTruncate = Enum.TextTruncate.AtEnd
    end

    return card
end

local function createToggle(parent, titleText, descText, getter, setter)
    local card = make("Frame", {
        Size = UDim2.new(1, 0, 0, descText and 62 or 48),
        BackgroundColor3 = COLORS.panel2,
        BorderSizePixel = 0,
    }, parent)
    corner(card, 10)
    stroke(card, COLORS.border, 0.62, 1)

    local tLbl = label(card, titleText, 13, COLORS.white, Enum.Font.GothamMedium)
    tLbl.Position = UDim2.fromOffset(15, descText and 8 or 0)
    tLbl.Size = UDim2.new(1, -104, 0, descText and 20 or 48)
    tLbl.TextWrapped = false
    tLbl.TextTruncate = Enum.TextTruncate.AtEnd

    if descText then
        local dLbl = label(card, descText, 11, COLORS.muted, Enum.Font.Gotham)
        dLbl.Position = UDim2.fromOffset(15, 29)
        dLbl.Size = UDim2.new(1, -104, 0, 24)
        dLbl.TextWrapped = false
        dLbl.TextTruncate = Enum.TextTruncate.AtEnd
    end

    local switch = make("TextButton", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -14, 0.5, 0),
        Size = UDim2.fromOffset(68, 30),
        BackgroundColor3 = COLORS.panel3,
        BorderSizePixel = 0,
        Text = "OFF",
        TextColor3 = COLORS.white,
        TextSize = 11,
        Font = Enum.Font.GothamBold,
        AutoButtonColor = true,
    }, card)
    corner(switch, 15)

    local function sync(anim)
        local val = getter() == true
        switch.Text = val and "ON" or "OFF"
        local targetColor = val and COLORS.purple or COLORS.panel3
        if anim then
            TweenService:Create(switch, TweenInfo.new(0.15), {BackgroundColor3 = targetColor}):Play()
        else
            switch.BackgroundColor3 = targetColor
        end
    end

    sync(false)
    local syncRef = function() sync(false) end
    registerRefresh(syncRef, card)

    switch.MouseButton1Click:Connect(function()
        local nextVal = not (getter() == true)
        setter(nextVal)
        sync(true)
        refreshAllUI(syncRef)
    end)

    return card, sync
end

local function createButton(parent, labelText, color, callback)
    local btn = make("TextButton", {
        Size = UDim2.new(1, 0, 0, 38),
        BackgroundColor3 = color or COLORS.purple2,
        BorderSizePixel = 0,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextColor3 = COLORS.white,
        Text = labelText,
        AutoButtonColor = false,
    }, parent)
    corner(btn, 10)
    stroke(btn, COLORS.border, 0.5, 1)

    btn.MouseEnter:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.12), {BackgroundTransparency = 0.15}):Play()
    end)
    btn.MouseLeave:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.12), {BackgroundTransparency = 0}):Play()
    end)
    btn.MouseButton1Click:Connect(function()
        pcall(callback)
    end)
    return btn
end

local function createStepper(parent, titleText, minVal, maxVal, step, getter, setter, suffix)
    local row = make("Frame", {
        Size = UDim2.new(1, 0, 0, 48),
        BackgroundColor3 = COLORS.panel2,
        BorderSizePixel = 0,
    }, parent)
    corner(row, 10)
    stroke(row, COLORS.border, 0.62, 1)

    local lbl = label(row, titleText, 13, COLORS.white, Enum.Font.GothamMedium)
    lbl.Position = UDim2.fromOffset(15, 0)
    lbl.Size = UDim2.new(1, -165, 1, 0)
    lbl.TextWrapped = false
    lbl.TextTruncate = Enum.TextTruncate.AtEnd

    local minusBtn = make("TextButton", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -116, 0.5, 0),
        Size = UDim2.fromOffset(30, 28),
        BackgroundColor3 = COLORS.panel3,
        BorderSizePixel = 0,
        Font = Enum.Font.GothamBold,
        TextSize = 15,
        TextColor3 = COLORS.white,
        Text = "-",
    }, row)
    corner(minusBtn, 8)

    local valLbl = make("TextLabel", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -48, 0.5, 0),
        Size = UDim2.fromOffset(64, 28),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextColor3 = COLORS.purpleSoft,
        TextXAlignment = Enum.TextXAlignment.Center,
        TextYAlignment = Enum.TextYAlignment.Center,
    }, row)

    local plusBtn = make("TextButton", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -14, 0.5, 0),
        Size = UDim2.fromOffset(30, 28),
        BackgroundColor3 = COLORS.panel3,
        BorderSizePixel = 0,
        Font = Enum.Font.GothamBold,
        TextSize = 15,
        TextColor3 = COLORS.white,
        Text = "+",
    }, row)
    corner(plusBtn, 8)

    local function sync()
        local v = tonumber(getter()) or minVal
        valLbl.Text = string.format("%g", math.floor(v * 100 + 0.5) / 100) .. (suffix or "")
    end
    sync()
    registerRefresh(sync, row)

    minusBtn.MouseButton1Click:Connect(function()
        local v = math.clamp((tonumber(getter()) or minVal) - step, minVal, maxVal)
        setter(v)
        sync()
    end)
    plusBtn.MouseButton1Click:Connect(function()
        local v = math.clamp((tonumber(getter()) or minVal) + step, minVal, maxVal)
        setter(v)
        sync()
    end)
    return row
end

local function createDropdown(parent, titleText, options, getter, setter, onChanged)
    local holder = make("Frame", {
        Size = UDim2.new(1, 0, 0, 48),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = COLORS.panel2,
        BorderSizePixel = 0,
    }, parent)
    corner(holder, 10)
    stroke(holder, COLORS.border, 0.62, 1)

    local topBtn = make("TextButton", {
        Size = UDim2.new(1, 0, 0, 48),
        BackgroundTransparency = 1,
        Text = "",
    }, holder)

    local tLbl = label(topBtn, titleText, 13, COLORS.white, Enum.Font.GothamMedium)
    tLbl.Position = UDim2.fromOffset(15, 0)
    tLbl.Size = UDim2.new(0.55, -15, 1, 0)
    tLbl.TextWrapped = false
    tLbl.TextTruncate = Enum.TextTruncate.AtEnd

    local selLbl = label(topBtn, tostring(getter()) .. "  ▾", 12, COLORS.purpleSoft, Enum.Font.GothamBold)
    selLbl.Position = UDim2.new(0.55, 0, 0, 0)
    selLbl.Size = UDim2.new(0.45, -16, 1, 0)
    selLbl.TextXAlignment = Enum.TextXAlignment.Right
    selLbl.TextWrapped = false
    selLbl.TextTruncate = Enum.TextTruncate.AtEnd

    local listFrame = make("Frame", {
        Size = UDim2.new(1, -16, 0, 0),
        Position = UDim2.fromOffset(8, 50),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        Visible = false,
    }, holder)
    make("UIListLayout", {
        Padding = UDim.new(0, 5),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, listFrame)
    padding(listFrame, 0, 10, 0, 0)

    local function highlightSelected()
        local cur = tostring(getter())
        for _, ch in ipairs(listFrame:GetChildren()) do
            if ch:IsA("TextButton") then
                local isSel = (ch.Text == cur)
                ch.BackgroundColor3 = isSel and COLORS.purple2 or COLORS.panel3
                ch.TextColor3 = COLORS.white
            end
        end
    end

    local function buildOptions(newOpts)
        for _, ch in ipairs(listFrame:GetChildren()) do
            if ch:IsA("TextButton") then ch:Destroy() end
        end
        for i, opt in ipairs(newOpts) do
            local isSel = (getter() == opt)
            local ob = make("TextButton", {
                Size = UDim2.new(1, 0, 0, 32),
                BackgroundColor3 = isSel and COLORS.purple2 or COLORS.panel3,
                BorderSizePixel = 0,
                Font = Enum.Font.GothamMedium,
                TextSize = 12,
                TextColor3 = COLORS.white,
                Text = tostring(opt),
                LayoutOrder = i,
            }, listFrame)
            corner(ob, 8)

            ob.MouseButton1Click:Connect(function()
                setter(opt)
                selLbl.Text = tostring(opt) .. "  ▾"
                listFrame.Visible = false
                highlightSelected()
                if onChanged then pcall(onChanged, opt) end
            end)
        end
    end

    buildOptions(options)
    registerRefresh(function()
        selLbl.Text = tostring(getter()) .. (listFrame.Visible and "  ▴" or "  ▾")
        highlightSelected()
    end, holder)

    topBtn.MouseButton1Click:Connect(function()
        listFrame.Visible = not listFrame.Visible
        selLbl.Text = tostring(getter()) .. (listFrame.Visible and "  ▴" or "  ▾")
        highlightSelected()
    end)

    return holder, buildOptions
end

-- ============================================================================
--   BUILD ALL TABS (13 Categories — All Original Features Preserved)
-- ============================================================================
local TabDash = createTab("Dashboard", "⌂", "Overview & live telemetry", 1)
local TabPriorities = createTab("Priority Manager", "✥", "Activity, raid & target order", 2)
local TabRaids = createTab("Raid Manager", "◈", "Auto join & farm raids", 3)
local TabWorlds = createTab("World Manager", "◎", "All worlds & monster filter", 4)
local TabQuests = createTab("Quest Manager", "▣", "Story, secret & special quests", 5)
local TabCombatMove = createTab("Movement & Combat", "⚔", "Shadow combat & warp settings", 6)
local TabGamemodes = createTab("Gamemodes", "✧", "Bosses, trials, tower & defense", 7)
local TabQoL = createTab("QoL Manager", "◇", "Drops, claims, codes & potions", 8)
local TabRankMerch = createTab("Rank & Merchant", "♜", "Ranks, range & merchants", 9)
local TabCharacter = createTab("Character Manager", "♧", "Stars, best team, haki & mount", 10)
local TabTeleport = createTab("Teleport", "❖", "Instant world & mode warps", 11)
local TabPerformance = createTab("Performance", "◉", "Anti-AFK, FPS & rendering", 12)
local TabSettings = createTab("Settings", "⚙", "Keybinds, window & config", 13)

--// 1. DASHBOARD
local DashStatusSec = createSection(TabDash, "Live Telemetry & Master Status", "ภาพรวมการทำงานของระบบทั้งหมดในขณะนี้")
local DashInfoCard = make("Frame", {
    Size = UDim2.new(1, 0, 0, 68),
    AutomaticSize = Enum.AutomaticSize.Y,
    BackgroundColor3 = COLORS.panel2,
    BorderSizePixel = 0,
}, DashStatusSec)
corner(DashInfoCard, 10)
stroke(DashInfoCard, COLORS.border, 0.5, 1)
padding(DashInfoCard, 10, 10, 14, 14)

local DashInfoLbl = label(DashInfoCard, "Initializing telemetry...", 12, COLORS.white, Enum.Font.GothamMedium)
DashInfoLbl.Size = UDim2.new(1, 0, 0, 48)
DashInfoLbl.AutomaticSize = Enum.AutomaticSize.Y

local DashQuickSec = createSection(TabDash, "Quick Switches (สวิตช์เปิด-ปิดระบบหลัก)", "เปิดหรือปิดระบบสำคัญได้ทันทีจากหน้านี้ (ซิงค์กับแท็บหลักอัตโนมัติ)")
createToggle(DashQuickSec, "Auto Join Jujutsu Raid (ออโต้จอยดันจุจุตสึ)", "สแกนหาห้อง Jujutsu Raid ที่กำลังรอและเข้าร่วมอัตโนมัติ (ฟรีไม่เสียคีย์)", function() return Config.AutoJoinJujutsuRaid end, function(v) Config.AutoJoinJujutsuRaid = v end)
createToggle(DashQuickSec, "Auto Join All Raids (ออโต้จอยทุก Raid)", "เข้าทุก Raid ที่เปิดอยู่ตามลำดับ Priorities", function() return Config.AutoJoinAllRaids end, function(v) Config.AutoJoinAllRaids = v end)
createToggle(DashQuickSec, "Auto Farm Inside Raid (ออโต้ฟาร์มใน Raid)", "วาปตีมอนใน Raid + ทะลุบาเรีย + จัดการบอสอัตโนมัติ", function() return Config.AutoFarmRaid end, function(v) Config.AutoFarmRaid = v end)
createToggle(DashQuickSec, "Auto Farm Selected World (ออโต้ฟาร์มแมพ)", "วาปตีมอนตาม World ที่เลือกอัตโนมัติ", function() return Config.AutoFarmWorld end, function(v) Config.AutoFarmWorld = v end)
createToggle(DashQuickSec, "Priority Scheduler (ระบบจัดลำดับความสำคัญ)", "สลับไปทำกิจกรรมที่ Priority สูงกว่าอัตโนมัติ", function() return Config.ActivityPriorityEnabled end, function(v) Config.ActivityPriorityEnabled = v end)
createToggle(DashQuickSec, "Auto Collect Drops (เก็บของตกอัตโนมัติ)", "เก็บไอเทม/เหรียญ/Shards ที่ดรอปทันที", function() return Config.AutoCollectDrops end, function(v) Config.AutoCollectDrops = v end)

--// 2. PRIORITY MANAGER
local PrioGeneralSec = createSection(TabPriorities, "Priority Scheduler Control (ระบบจัดลำดับความสำคัญ)", "ตัวควบคุมว่าจะให้บอททำอะไรก่อน-หลัง เมื่อมีหลายกิจกรรมเปิดพร้อมกัน")
createToggle(PrioGeneralSec, "Enable Priority Scheduler", "เปิดใช้ระบบจัดคิวงานตามลำดับ Priority 1 -> 9", function() return Config.ActivityPriorityEnabled end, function(v) Config.ActivityPriorityEnabled = v end)

local ActivityPrioSec = createSection(TabPriorities, "1. Activity Priority Order (ลำดับความสำคัญกิจกรรม)", "กด ▲ / ▼ เพื่อเรียงลำดับความสำคัญ และเปิด/ปิดทีละรายการ")
local ActivityPrioList = make("Frame", {
    Size = UDim2.new(1, 0, 0, 0),
    AutomaticSize = Enum.AutomaticSize.Y,
    BackgroundTransparency = 1,
}, ActivityPrioSec)
make("UIListLayout", {Padding = UDim.new(0, 6)}, ActivityPrioList)

local RaidPrioSec = createSection(TabPriorities, "2. Raid Priority Order (ลำดับความสำคัญของ Raid)", "เรียงลำดับ Raid ที่จะเลือกเข้าก่อนเมื่อเปิดพร้อมกัน")
local RaidPrioList = make("Frame", {
    Size = UDim2.new(1, 0, 0, 0),
    AutomaticSize = Enum.AutomaticSize.Y,
    BackgroundTransparency = 1,
}, RaidPrioSec)
make("UIListLayout", {Padding = UDim.new(0, 6)}, RaidPrioList)

local TargetPrioSec = createSection(TabPriorities, "3. Target Priority Order (ลำดับความสำคัญมอนสเตอร์)", "เรียงลำดับเป้าหมายที่จะตีใน World")
local TargetPrioList = make("Frame", {
    Size = UDim2.new(1, 0, 0, 0),
    AutomaticSize = Enum.AutomaticSize.Y,
    BackgroundTransparency = 1,
}, TargetPrioSec)
make("UIListLayout", {Padding = UDim.new(0, 6)}, TargetPrioList)

local function renderPriorityList(container, listTable)
    for _, ch in ipairs(container:GetChildren()) do
        if not ch:IsA("UIListLayout") then ch:Destroy() end
    end

    for idx, item in ipairs(listTable) do
        local row = make("Frame", {
            Size = UDim2.new(1, 0, 0, 46),
            BackgroundColor3 = COLORS.panel2,
            BorderSizePixel = 0,
            LayoutOrder = idx,
        }, container)
        corner(row, 10)
        stroke(row, COLORS.border, 0.62, 1)

        local rankBadge = make("TextLabel", {
            Size = UDim2.fromOffset(30, 26),
            Position = UDim2.new(0, 10, 0.5, -13),
            BackgroundColor3 = idx == 1 and COLORS.purple or COLORS.panel3,
            BorderSizePixel = 0,
            Font = Enum.Font.GothamBold,
            TextSize = 11,
            TextColor3 = COLORS.white,
            Text = "#" .. idx,
        }, row)
        corner(rankBadge, 7)

        local nameLbl = label(row, item.Name, 13, item.Enabled and COLORS.white or COLORS.muted, Enum.Font.GothamMedium)
        nameLbl.Position = UDim2.fromOffset(48, 0)
        nameLbl.Size = UDim2.new(1, -206, 1, 0)
        nameLbl.TextWrapped = false
        nameLbl.TextTruncate = Enum.TextTruncate.AtEnd

        local upBtn = make("TextButton", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -122, 0.5, 0),
            Size = UDim2.fromOffset(28, 28),
            BackgroundColor3 = COLORS.panel3,
            BorderSizePixel = 0,
            Font = Enum.Font.GothamBold,
            TextSize = 11,
            TextColor3 = idx > 1 and COLORS.white or COLORS.muted,
            Text = "▲",
        }, row)
        corner(upBtn, 7)

        local downBtn = make("TextButton", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -90, 0.5, 0),
            Size = UDim2.fromOffset(28, 28),
            BackgroundColor3 = COLORS.panel3,
            BorderSizePixel = 0,
            Font = Enum.Font.GothamBold,
            TextSize = 11,
            TextColor3 = idx < #listTable and COLORS.white or COLORS.muted,
            Text = "▼",
        }, row)
        corner(downBtn, 7)

        local togBtn = make("TextButton", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -12, 0.5, 0),
            Size = UDim2.fromOffset(68, 30),
            BackgroundColor3 = item.Enabled and COLORS.purple or COLORS.panel3,
            BorderSizePixel = 0,
            Font = Enum.Font.GothamBold,
            TextSize = 11,
            TextColor3 = COLORS.white,
            Text = item.Enabled and "ON" or "OFF",
        }, row)
        corner(togBtn, 15)

        upBtn.MouseButton1Click:Connect(function()
            if idx > 1 then
                listTable[idx], listTable[idx - 1] = listTable[idx - 1], listTable[idx]
                renderPriorityList(container, listTable)
            end
        end)
        downBtn.MouseButton1Click:Connect(function()
            if idx < #listTable then
                listTable[idx], listTable[idx + 1] = listTable[idx + 1], listTable[idx]
                renderPriorityList(container, listTable)
            end
        end)
        togBtn.MouseButton1Click:Connect(function()
            item.Enabled = not item.Enabled
            renderPriorityList(container, listTable)
        end)
    end
end

renderPriorityList(ActivityPrioList, Config.ActivityPriorities)
renderPriorityList(RaidPrioList, Config.RaidPriorities)
renderPriorityList(TargetPrioList, Config.TargetPriorities)

--// 3. RAID MANAGER
local RaidJoinSec = createSection(TabRaids, "Auto Join Raid (ระบบออโต้จอยทุก Raid)", "รองรับ Jujutsu Raid (StationKey), Ninja Village Raid และ Solo City Raid")
createToggle(RaidJoinSec, "Auto Join Jujutsu Raid", "เข้าร่วมห้อง Jujutsu High ทันทีที่มีคนเปิด (Creator_Pays_Only = ฟรี)", function() return Config.AutoJoinJujutsuRaid end, function(v) Config.AutoJoinJujutsuRaid = v end)
createToggle(RaidJoinSec, "Auto Join All Enabled Raids", "เข้าร่วมทุก Raid ด้านล่างที่เปิดใช้งานอยู่", function() return Config.AutoJoinAllRaids end, function(v) Config.AutoJoinAllRaids = v end)
createToggle(RaidJoinSec, "Auto Join Open Rooms", "สแกนห้อง Queue ใน ReplicatedStorage.Gamemodes.Raid.Rooms", function() return Config.AutoJoinOpenRooms end, function(v) Config.AutoJoinOpenRooms = v end)
createToggle(RaidJoinSec, "Auto Create Room (ใช้ Key สร้างห้องเอง)", "สร้างห้องอัตโนมัติหากไม่มีห้องเปิดอยู่และมีกุญแจ (StationKey/RaidKey/SoloKey)", function() return Config.AutoCreateRaid end, function(v) Config.AutoCreateRaid = v end)

local RaidSelectSec = createSection(TabRaids, "Enable / Disable Specific Raids (เลือกเปิดปิดราย Raid)", "เลือกว่าต้องการให้ออโต้จอย Raid ไหนบ้าง")
local seenRaidIds = {}
for _, rId in ipairs({"Jujutsu High", "Ninja Village", "Solo City"}) do
    local info = RaidCatalog[rId]
    if info then
        seenRaidIds[rId] = true
        createToggle(RaidSelectSec, info.Display .. " (" .. rId .. ")", "Key: " .. (info.KeyName or "None") .. (info.CreatorPaysOnly and " | Join Free" or ""), function() return Config.RaidEnabled[rId] == true end, function(v) Config.RaidEnabled[rId] = v end)
    end
end
for rId, info in pairs(RaidCatalog) do
    if not seenRaidIds[rId] then
        createToggle(RaidSelectSec, (info.Display or rId) .. " (" .. rId .. ")", "Key: " .. (info.KeyName or "None") .. (info.CreatorPaysOnly and " | Join Free" or ""), function() return Config.RaidEnabled[rId] == true end, function(v) Config.RaidEnabled[rId] = v end)
    end
end

local RaidFarmSec = createSection(TabRaids, "Auto Farm Inside Raid (ระบบฟาร์มและตีมอนใน Raid)", "ทำงานทันทีเมื่อเข้าสู่โหมด Raid")
createToggle(RaidFarmSec, "Auto Farm Raid Enemies", "วาปตีมอนทุก Room (Room1 -> Room2 -> Room3) จนจบ Raid", function() return Config.AutoFarmRaid end, function(v) Config.AutoFarmRaid = v end)
createToggle(RaidFarmSec, "Bypass Raid Barriers", "ปิดการชนของบาเรีย Raid อัตโนมัติ ไม่ติดกำแพงระหว่างห้อง", function() return Config.RaidBarrierBypass end, function(v) Config.RaidBarrierBypass = v applyRaidBarrierBypass(v) end)
createToggle(RaidFarmSec, "Prioritize Raid Boss (ตีบอสก่อนเมื่อบาเรียแตก)", "โฟกัสบอส (Mazorage / Madare / SoloCityBoss) ทันทีที่ปลดล็อก", function() return Config.RaidPrioritizeBoss end, function(v) Config.RaidPrioritizeBoss = v end)

local RaidActionSec = createSection(TabRaids, "Manual Raid Actions & Live Rooms", "ดูห้องที่เปิดอยู่ตอนนี้หรือกดเข้า-ออกด้วยตัวเอง")
local LiveRoomsCard = make("Frame", {
    Size = UDim2.new(1, 0, 0, 52),
    AutomaticSize = Enum.AutomaticSize.Y,
    BackgroundColor3 = COLORS.panel2,
    BorderSizePixel = 0,
}, RaidActionSec)
corner(LiveRoomsCard, 10)
stroke(LiveRoomsCard, COLORS.border, 0.55, 1)
padding(LiveRoomsCard, 10, 10, 14, 14)

local LiveRoomsLbl = label(LiveRoomsCard, "Scanning active Raid rooms...", 11, COLORS.muted, Enum.Font.Gotham)
LiveRoomsLbl.Size = UDim2.new(1, 0, 0, 32)
LiveRoomsLbl.AutomaticSize = Enum.AutomaticSize.Y

createButton(RaidActionSec, "⚡ Scan & Join Jujutsu Raid Now", COLORS.purple, function()
    local rm = findOpenRaidRoom("Jujutsu High")
    if rm then
        fireBridge("Gamemodes", "Raid", "Join", rm.Name)
        notify("Jujutsu Raid", "Joining room by " .. tostring(rm:GetAttribute("OwnerName")), COLORS.green)
    else
        notify("Jujutsu Raid", "No open Jujutsu Raid queue rooms right now", COLORS.yellow)
    end
end)
createButton(RaidActionSec, "🔑 Create Jujutsu Raid Room (1x Station Key)", COLORS.purple2, function()
    fireBridge("Gamemodes", "Raid", "Create", "Jujutsu High")
    notify("Jujutsu Raid", "Sent Create Jujutsu Raid request", COLORS.purpleSoft)
end)
createButton(RaidActionSec, "🚪 Leave Current Raid", COLORS.red, function()
    fireBridge("Gamemodes", "Raid", "Leave")
end)

--// 4. WORLD MANAGER
local WorldFarmSec = createSection(TabWorlds, "All Worlds Auto Farm (ระบบวาปตีมอนทุก World)", "รองรับครบทั้ง 9 World หลัก + Infinite Castle + Lobby")
createToggle(WorldFarmSec, "Enable World Auto Farm", "วาปตีมอนตาม World และรายชื่อมอนสเตอร์ที่เลือกไว้", function() return Config.AutoFarmWorld end, function(v) Config.AutoFarmWorld = v end)
createToggle(WorldFarmSec, "Auto Use Current World (ฟาร์มแมพที่ยืนอยู่)", "ไม่ต้องสลับ World อัตโนมัติ ฟาร์มเฉพาะแมพที่อยู่ตอนนี้", function() return Config.AutoUseCurrentWorld end, function(v) Config.AutoUseCurrentWorld = v end)
createToggle(WorldFarmSec, "Auto Teleport to Selected World", "วาปไปยัง World ที่เลือกให้อัตโนมัติเมื่ออยู่นอกโหมด", function() return Config.AutoWorldTeleport end, function(v) Config.AutoWorldTeleport = v end)
createToggle(WorldFarmSec, "Auto Buy/Unlock Selected World", "ซื้อปลดล็อก World อัตโนมัติถ้าเงินพอ", function() return Config.AutoBuyNextWorld end, function(v) Config.AutoBuyNextWorld = v end)
createToggle(WorldFarmSec, "Farm All Mobs in World (ตีมอนทุกตัวในแมพ)", "หากปิด สามารถติ๊กเลือกมอนสเตอร์เฉพาะตัวด้านล่างได้", function() return Config.FarmAllMobsInWorld end, function(v) Config.FarmAllMobsInWorld = v end)

local MobChecklistSec = createSection(TabWorlds, "World & Monster Selector (เลือก World และมอนสเตอร์)", "เลือก World แล้วติ๊กเปิด-ปิดมอนสเตอร์ที่ต้องการฟาร์มได้เลย")

local MobBulkToolbar = make("Frame", {
    Size = UDim2.new(1, 0, 0, 44),
    BackgroundColor3 = COLORS.panel2,
    BorderSizePixel = 0,
    LayoutOrder = 2,
}, MobChecklistSec)
corner(MobBulkToolbar, 10)
stroke(MobBulkToolbar, COLORS.border, 0.62, 1)

local mobBulkLbl = label(MobBulkToolbar, "SELECTED WORLD MOBS", 11, COLORS.purpleSoft, Enum.Font.GothamBold)
mobBulkLbl.Position = UDim2.fromOffset(14, 0)
mobBulkLbl.Size = UDim2.new(1, -184, 1, 0)

local mobAllOnBtn = make("TextButton", {
    AnchorPoint = Vector2.new(1, 0.5),
    Position = UDim2.new(1, -94, 0.5, 0),
    Size = UDim2.fromOffset(78, 28),
    Text = "ALL ON",
    TextColor3 = COLORS.white,
    TextSize = 10,
    Font = Enum.Font.GothamBold,
    BackgroundColor3 = COLORS.purple2,
    BorderSizePixel = 0,
}, MobBulkToolbar)
corner(mobAllOnBtn, 8)

local mobAllOffBtn = make("TextButton", {
    AnchorPoint = Vector2.new(1, 0.5),
    Position = UDim2.new(1, -10, 0.5, 0),
    Size = UDim2.fromOffset(78, 28),
    Text = "ALL OFF",
    TextColor3 = COLORS.white,
    TextSize = 10,
    Font = Enum.Font.GothamBold,
    BackgroundColor3 = COLORS.panel3,
    BorderSizePixel = 0,
}, MobBulkToolbar)
corner(mobAllOffBtn, 8)

local MobChecklistContainer = make("Frame", {
    Size = UDim2.new(1, 0, 0, 0),
    AutomaticSize = Enum.AutomaticSize.Y,
    BackgroundTransparency = 1,
    LayoutOrder = 5,
}, MobChecklistSec)
make("UIListLayout", {Padding = UDim.new(0, 6)}, MobChecklistContainer)

local function rebuildMobChecklist(worldName)
    for _, ch in ipairs(MobChecklistContainer:GetChildren()) do
        if not ch:IsA("UIListLayout") then ch:Destroy() end
    end
    local wd = WorldData[worldName]
    if not wd then return end
    if not Config.SelectedMobs[worldName] then Config.SelectedMobs[worldName] = {} end

    for _, mob in ipairs(wd.Enemies) do
        createToggle(MobChecklistContainer, mob.Name, "Internal ID: " .. mob.Id, function()
            return Config.SelectedMobs[worldName][mob.Id] == true
        end, function(v)
            Config.SelectedMobs[worldName][mob.Id] = v
        end)
    end
end

mobAllOnBtn.MouseButton1Click:Connect(function()
    local wd = WorldData[Config.SelectedWorld]
    if wd then
        Config.SelectedMobs[Config.SelectedWorld] = Config.SelectedMobs[Config.SelectedWorld] or {}
        for _, mob in ipairs(wd.Enemies) do
            Config.SelectedMobs[Config.SelectedWorld][mob.Id] = true
        end
        rebuildMobChecklist(Config.SelectedWorld)
    end
end)

mobAllOffBtn.MouseButton1Click:Connect(function()
    local wd = WorldData[Config.SelectedWorld]
    if wd then
        Config.SelectedMobs[Config.SelectedWorld] = Config.SelectedMobs[Config.SelectedWorld] or {}
        for _, mob in ipairs(wd.Enemies) do
            Config.SelectedMobs[Config.SelectedWorld][mob.Id] = false
        end
        rebuildMobChecklist(Config.SelectedWorld)
    end
end)

local worldDrop = createDropdown(MobChecklistSec, "Select Target World", WorldOrder, function() return Config.SelectedWorld end, function(v)
    Config.SelectedWorld = v
end, function(newWorld)
    rebuildMobChecklist(newWorld)
end)
worldDrop.LayoutOrder = 1
rebuildMobChecklist(Config.SelectedWorld)

--// 5. QUEST MANAGER
local WorldQuestSec = createSection(TabQuests, "Auto Quest System (รับ-ส่งเควสอัตโนมัติทุก World)", "รับเควสเนื้อเรื่องหลัก เควสลับ Secret Boss และเควสพิเศษ")
createToggle(WorldQuestSec, "Auto Storyline Quests (เควสหลักทุก World)", "รับและส่งเควสประจำ World อัตโนมัติ", function() return Config.AutoQuestWorld end, function(v) Config.AutoQuestWorld = v end)
createToggle(WorldQuestSec, "Prioritize Active Quest Target", "ตีมอนตามเควสที่กำลังทำอยู่เป็นอันดับแรก", function() return Config.PrioritizeQuestMob end, function(v) Config.PrioritizeQuestMob = v end)
createToggle(WorldQuestSec, "Auto Secret Boss Missions", "รับและส่งเควส Secret Boss ประจำทุก World", function() return Config.AutoQuestSecret end, function(v) Config.AutoQuestSecret = v end)
createToggle(WorldQuestSec, "Auto Special Quests (Kenjaku / Rayleigh Haki)", "รับและส่งเควส Eternal Prison และ Haki Quest อัตโนมัติ", function() return Config.AutoQuestSpecial end, function(v) Config.AutoQuestSpecial = v end)

--// 6. MOVEMENT & COMBAT
local CombatSec = createSection(TabCombatMove, "Shadow Combat Automation (ระบบสั่ง Shadow สู้)", "ควบคุมการโจมตี การคลิก และการดึง Shadow กลับ")
createToggle(CombatSec, "Auto Attack Shadows (สั่ง Shadow ตีอัตโนมัติ)", "ส่งคำสั่ง Attack_All + Attack อัตโนมัติ", function() return Config.AutoAttackShadows end, function(v) Config.AutoAttackShadows = v end)
createToggle(CombatSec, "Auto Click (คลิกโจมตีความเร็วสูง)", "ยิง Remote Click ช่วยเพิ่ม DPS ตลอดเวลา", function() return Config.AutoClick end, function(v) Config.AutoClick = v end)
createToggle(CombatSec, "Do_Damage Boost (เร่งดาเมจ Shadow)", "ยิง Shadow Do_Damage ต่อเนื่อง", function() return Config.UseDoDamageBoost end, function(v) Config.UseDoDamageBoost = v end)
createToggle(CombatSec, "Auto Retreat Stuck Shadows", "ดึง Shadow กลับอัตโนมัติเมื่อมอนตายหรือหลุดระยะ", function() return Config.AutoRetreatStuck end, function(v) Config.AutoRetreatStuck = v end)

local MoveSec = createSection(TabCombatMove, "Movement & Warp Settings (ตั้งค่าการวาปตีมอน)", "ปรับรูปแบบการวาป ระยะห่างจากมอนสเตอร์ และระบบป้องกัน")
createDropdown(MoveSec, "Warp Mode", {"Instant", "Tween"}, function() return Config.MoveMode end, function(v) Config.MoveMode = v end)
createStepper(MoveSec, "Tween Speed", 60, 600, 20, function() return Config.TweenSpeed end, function(v) Config.TweenSpeed = v end)
createStepper(MoveSec, "Attack Offset Z (Distance Behind)", -15, 25, 1, function() return Config.AttackOffsetZ end, function(v) Config.AttackOffsetZ = v end)
createStepper(MoveSec, "Attack Offset Y (Height)", -10, 25, 1, function() return Config.AttackOffsetY end, function(v) Config.AttackOffsetY = v end)
createStepper(MoveSec, "Loop Delay (Seconds)", 0.05, 1.0, 0.05, function() return Config.AttackDelay end, function(v) Config.AttackDelay = v end, "s")
createToggle(MoveSec, "NoClip While Farming", "เดินทะลุสิ่งกีดขวางขณะฟาร์ม", function() return Config.NoClip end, function(v) Config.NoClip = v end)
createToggle(MoveSec, "Anti-Void Protection", "ดึงตัวกลับ Spawn หากตกแมพ", function() return Config.AntiVoid end, function(v) Config.AntiVoid = v end)

--// 7. GAMEMODES
local BossSec = createSection(TabGamemodes, "Global Boss / Heian Boss / Demon King", "ล่าบอสโลกทุก World, บอส SokonaHeian และ Infinite Castle")
createToggle(BossSec, "Auto Farm Global Boss (ทุก World ที่ปลดล็อก)", "เมื่อ Global Boss เกิดจะวาปไปตีให้อัตโนมัติ", function() return Config.AutoFarmGlobalBoss end, function(v) Config.AutoFarmGlobalBoss = v end)
createToggle(BossSec, "Auto Summon Heian Boss (ใช้ HeianKey)", "ซัมมอนบอส Heian Sokona ที่ Jujutsu High อัตโนมัติ", function() return Config.AutoSummonHeianBoss end, function(v) Config.AutoSummonHeianBoss = v end)
createToggle(BossSec, "Auto Farm Heian Boss (SokonaHeian)", "วาปไปตี Heian Sokona ทันทีที่เปิดอยู่", function() return Config.AutoFarmHeianBoss end, function(v) Config.AutoFarmHeianBoss = v end)
createToggle(BossSec, "Auto Farm Infinite Castle (Demon King)", "เข้า Infinite Castle อัตโนมัติเมื่ออีเวนต์เปิด", function() return Config.AutoFarmDemonKing end, function(v) Config.AutoFarmDemonKing = v end)

local TrialSec = createSection(TabGamemodes, "Time Trial (Easy & Medium)", "ออโต้จอย ฟาร์ม และออกตาม Wave ที่กำหนด")
createToggle(TrialSec, "Auto Join Trial Easy", "เข้าร่วม Time Trial (Easy) เมื่อเปิด", function() return Config.AutoJoinTrialEasy end, function(v) Config.AutoJoinTrialEasy = v end)
createToggle(TrialSec, "Auto Join Trial Medium", "เข้าร่วม Time Trial (Medium) เมื่อเปิด", function() return Config.AutoJoinTrialMedium end, function(v) Config.AutoJoinTrialMedium = v end)
createToggle(TrialSec, "Auto Farm Inside Trial", "วาปตีมอนใน Time Trial อัตโนมัติ", function() return Config.AutoFarmTrial end, function(v) Config.AutoFarmTrial = v end)
createStepper(TrialSec, "Auto Leave Trial at Wave (0 = Disabled)", 0, 100, 5, function() return Config.TrialAutoLeaveWave end, function(v) Config.TrialAutoLeaveWave = v end)

local TowerSec = createSection(TabGamemodes, "Tower Climb (หอคอย)", "ออโต้สร้าง/จอย และฟาร์มหอคอย")
createToggle(TowerSec, "Auto Create Tower (ใช้ TowerKey)", "สร้างห้อง Tower อัตโนมัติเมื่อมีกุญแจ", function() return Config.AutoCreateTower end, function(v) Config.AutoCreateTower = v end)
createToggle(TowerSec, "Auto Join Open Tower", "เข้าร่วมห้อง Tower ที่คนอื่นเปิดไว้", function() return Config.AutoJoinTower end, function(v) Config.AutoJoinTower = v end)
createToggle(TowerSec, "Auto Farm Inside Tower", "วาปตีมอนใน Tower อัตโนมัติ", function() return Config.AutoFarmTower end, function(v) Config.AutoFarmTower = v end)
createStepper(TowerSec, "Auto Leave Tower at Wave (0 = Disabled)", 0, 100, 5, function() return Config.TowerAutoLeaveWave end, function(v) Config.TowerAutoLeaveWave = v end)

local DefSec = createSection(TabGamemodes, "Invasion / Aizen Defense", "ออโต้เปิด/เข้าร่วม และป้องกันฐาน")
createToggle(DefSec, "Auto Open Invasion (ใช้ HollowKey)", "เปิดโหมด Aizen Defense อัตโนมัติ", function() return Config.AutoOpenDefense end, function(v) Config.AutoOpenDefense = v end)
createToggle(DefSec, "Auto Join Invasion", "เข้าร่วม Invasion เมื่อเปิดให้เข้า", function() return Config.AutoJoinDefense end, function(v) Config.AutoJoinDefense = v end)
createToggle(DefSec, "Auto Farm Inside Invasion", "วาปตีมอนบุกฐานอัตโนมัติ", function() return Config.AutoFarmDefense end, function(v) Config.AutoFarmDefense = v end)
createToggle(DefSec, "Auto Skip Wave (ทุกโหมด)", "กดข้ามช่วงรอ Wave ใน Raid / Trial / Tower / Invasion", function() return Config.AutoSkipDefenseWave end, function(v) Config.AutoSkipDefenseWave = v end)

--// 8. QOL MANAGER
local ClaimSec = createSection(TabQoL, "Drops & Auto Claim Rewards (เก็บของและรับรางวัลอัตโนมัติ)", "เก็บของตก รางวัลรายวัน เลเวล จดหมาย กล่อง และ Achievement")
createToggle(ClaimSec, "Auto Collect All Drops (เก็บของอัตโนมัติ)", "เก็บ Coins, Shards, Keys, Relics ทันทีที่เกิด", function() return Config.AutoCollectDrops end, function(v) Config.AutoCollectDrops = v end)
createToggle(ClaimSec, "Auto Claim Daily Rewards", "รับของรางวัลล็อกอินรายวันอัตโนมัติ", function() return Config.AutoClaimDaily end, function(v) Config.AutoClaimDaily = v end)
createToggle(ClaimSec, "Auto Claim Level Rewards", "รับของรางวัลเลเวลอัพอัตโนมัติ", function() return Config.AutoClaimLevel end, function(v) Config.AutoClaimLevel = v end)
createToggle(ClaimSec, "Auto Claim Tower Pass", "รับรางวัล Tower Pass ตาม Wave สูงสุด", function() return Config.AutoClaimTowerPass end, function(v) Config.AutoClaimTowerPass = v end)
createToggle(ClaimSec, "Auto Claim Achievements", "เปิด Auto Claim Achievements อัตโนมัติ", function() return Config.AutoClaimAchievements end, function(v) Config.AutoClaimAchievements = v end)
createToggle(ClaimSec, "Auto Claim All Mail", "กดรับของใน Mailbox ทั้งหมดอัตโนมัติ", function() return Config.AutoClaimMail end, function(v) Config.AutoClaimMail = v end)
createToggle(ClaimSec, "Auto Delete Claimed Mail", "ลบจดหมายที่รับของแล้วอัตโนมัติ", function() return Config.AutoDeleteMail end, function(v) Config.AutoDeleteMail = v end)
createToggle(ClaimSec, "Auto Collect Crates (Daily & Group)", "เก็บกล่องสุ่มฟรี Daily และ Group Crate", function() return Config.AutoCollectCrates end, function(v) Config.AutoCollectCrates = v end)
createToggle(ClaimSec, "Auto Verify Bonuses", "กด Verify All เพื่อรับบัฟ Verify อัตโนมัติ", function() return Config.AutoVerify end, function(v) Config.AutoVerify = v end)
createButton(ClaimSec, "🎁 Redeem All Known Promo Codes", COLORS.purple, function()
    for _, code in ipairs(KnownCodes) do
        fireBridge("General", "Codes", "Redeem", code)
        task.wait(0.08)
    end
    notify("Codes", "Attempted to redeem " .. #KnownCodes .. " codes!", COLORS.green)
end)

local PotionSec = createSection(TabQoL, "Auto Use Potions (กดน้ำยาบัฟอัตโนมัติ)", "กดใช้น้ำยาอัตโนมัติเมื่อหมดเวลา")
createToggle(PotionSec, "Enable Auto Potions", "เปิดระบบกดใช้น้ำยาอัตโนมัติ", function() return Config.AutoUsePotions end, function(v) Config.AutoUsePotions = v end)
createToggle(PotionSec, "Use Coins Potion", "ใช้ Coins Potion (1.5x Coins)", function() return Config.PotionList.CoinsPotion end, function(v) Config.PotionList.CoinsPotion = v end)
createToggle(PotionSec, "Use Damage Potion", "ใช้ Damage Potion (1.5x Damage)", function() return Config.PotionList.DamagePotion end, function(v) Config.PotionList.DamagePotion = v end)
createToggle(PotionSec, "Use Luck Potion", "ใช้ Luck Potion (+1 Luck)", function() return Config.PotionList.LuckPotion end, function(v) Config.PotionList.LuckPotion = v end)
createToggle(PotionSec, "Use Exp Potion", "ใช้ Exp Potion (1.5x Exp)", function() return Config.PotionList.ExpPotion end, function(v) Config.PotionList.ExpPotion = v end)

--// 9. RANK & MERCHANT
local RankSec = createSection(TabRankMerch, "Auto Rank Up & Range Upgrade (อัปเกรดแรงค์และระยะโจมตี)", "อัปแรงค์อัตโนมัติเมื่อทรัพยากรเพียงพอ")
createToggle(RankSec, "Auto Ninja Ranks (Ninja Village)", "อัปเกรด Ninja Rank อัตโนมัติ", function() return Config.AutoRankUpNinja end, function(v) Config.AutoRankUpNinja = v end)
createToggle(RankSec, "Auto Ghoul Ranks (Tokyo City)", "อัปเกรด Ghoul Rank ด้วย RC Cells อัตโนมัติ", function() return Config.AutoRankUpGhoul end, function(v) Config.AutoRankUpGhoul = v end)
createToggle(RankSec, "Auto Exorcism Grade (Jujutsu High)", "เลื่อนขั้น Exorcism Grade อัตโนมัติ", function() return Config.AutoRankUpExorcism end, function(v) Config.AutoRankUpExorcism = v end)
createToggle(RankSec, "Auto Hunter License (Hunter Island)", "เลื่อนขั้น Hunter License อัตโนมัติ", function() return Config.AutoRankUpHunter end, function(v) Config.AutoRankUpHunter = v end)
createToggle(RankSec, "Auto Upgrade Attack Range", "อัปเกรดระยะ Auto Attack ด้วย Red Shard", function() return Config.AutoUpgradeRange end, function(v) Config.AutoUpgradeRange = v end)

local MerchSec = createSection(TabRankMerch, "Auto Merchant & Slayer Merchant", "ซื้อไอเทมจากร้านค้าอัตโนมัติ")
createToggle(MerchSec, "Auto Buy Lobby Merchant", "ซื้อของจาก Merchant (Slot ที่เปิดไว้ด้านล่าง)", function() return Config.AutoBuyMerchant end, function(v) Config.AutoBuyMerchant = v end)
local MerchantNames = {
    Slot1 = "Coins Potion (500)", Slot2 = "Damage Potion (500)", Slot3 = "Exp Potion (500)",
    Slot4 = "Luck Potion (800)", Slot5 = "Trait Reroll (100)", Slot6 = "Talent Reroll (75)",
    Slot7 = "Tower Key (1000)", Slot8 = "Ninja Key (1000)", Slot9 = "Solo Key (1000)",
}
for i = 1, 9 do
    local sKey = "Slot" .. i
    createToggle(MerchSec, MerchantNames[sKey], "Auto buy " .. sKey, function() return Config.MerchantSlots[sKey] end, function(v) Config.MerchantSlots[sKey] = v end)
end
createToggle(MerchSec, "Auto Buy Slayer Merchant", "ซื้อไอเทมจาก Slayer Merchant (InfiniteShard)", function() return Config.AutoBuySlayerMerchant end, function(v) Config.AutoBuySlayerMerchant = v end)

--// 10. CHARACTER MANAGER
local TeamStarSec = createSection(TabCharacter, "Auto Summon & Auto Best Team", "สุ่มกาชา Star และจัดทีม Shadow ที่ดีที่สุดอัตโนมัติ")
createToggle(TeamStarSec, "Auto Summon Star (Multi)", "สุ่ม Star Multi อัตโนมัติ", function() return Config.AutoSummonStar end, function(v) Config.AutoSummonStar = v end)
createToggle(TeamStarSec, "Summon Current World Star", "สุ่ม Star ของแมพที่ยืนอยู่ปัจจุบัน", function() return Config.StarUseCurrentWorld end, function(v) Config.StarUseCurrentWorld = v end)
createDropdown(TeamStarSec, "Or Select Star World", {"Solo City", "Ninja Village", "Dragon World", "Marine Island", "Shinigami World", "Slayer Island", "Tokyo City", "Jujutsu High", "Hunter Island"}, function() return Config.StarWorld end, function(v) Config.StarWorld = v end)
createToggle(TeamStarSec, "Auto Equip Best Team", "จัดทีม Shadow ที่ดีที่สุดตามค่าที่เลือกทุกๆ ช่วงเวลา", function() return Config.AutoEquipBest end, function(v) Config.AutoEquipBest = v end)
createDropdown(TeamStarSec, "Best Team Stat Priority", {"Damage", "Coins", "Exp", "Luck", "Drop"}, function() return Config.AutoBestStat end, function(v) Config.AutoBestStat = v end)
createButton(TeamStarSec, "⚔️ Equip Best Team Now", COLORS.purple, function()
    fireBridge("General", "AutoBest", "Equip", Config.AutoBestStat or "Damage")
    notify("Auto Best", "Equipped best team for " .. (Config.AutoBestStat or "Damage"), COLORS.green)
end)

local BuffSec = createSection(TabCharacter, "Character Buffs & Mount", "เปิดใช้ Haki และพาหนะอัตโนมัติ")
createToggle(BuffSec, "Auto Toggle Haki", "เปิดใช้ Haki อัตโนมัติเมื่อปลดล็อกแล้ว", function() return Config.AutoToggleHaki end, function(v) Config.AutoToggleHaki = v end)
createToggle(BuffSec, "Auto Use Mount", "ขี่พาหนะอัตโนมัติขณะเดินใน World", function() return Config.AutoUseMount end, function(v) Config.AutoUseMount = v end)

--// 11. TELEPORT
local TPWorldSec = createSection(TabTeleport, "Instant World Teleport (วาปไปทุก World)", "กดปุ่มเพื่อวาปไปยัง World ต่างๆ ทันที")
for _, wName in ipairs(WorldOrder) do
    local wd = WorldData[wName]
    if wName ~= "Infinite Castle" then
        createButton(TPWorldSec, "🌀 Teleport -> " .. wName .. "  (Price: " .. (wd and wd.Price or "0") .. ")", COLORS.panel2, function()
            fireBridge("General", "Portal", "Teleport", wName)
            notify("Teleport", "Warping to " .. wName, COLORS.purpleSoft)
        end)
    else
        createButton(TPWorldSec, "🏯 Enter Infinite Castle", COLORS.panel2, function()
            fireBridge("General", "InfiniteCastle", "Enter")
        end)
    end
end

local TPRemoteSec = createSection(TabTeleport, "Quick UI & Mode Shortcuts", "เปิดหน้าต่าง UI หรือเข้าโหมดต่างๆ แบบรวดเร็ว")
createButton(TPRemoteSec, "⚔️ Open Jujutsu Raid Panel", COLORS.purple2, function()
    fireSelf("UserInterface", "Raid_Info", "Open", "Jujutsu High")
end)
createButton(TPRemoteSec, "🏯 Teleport to Time Trial Lobby", COLORS.panel2, function()
    fireBridge("Gamemodes", "Trial", "Enter")
end)
createButton(TPRemoteSec, "🛡️ Teleport to Invasion (Aizen)", COLORS.panel2, function()
    fireBridge("Gamemodes", "Defense", "Teleport")
end)
createButton(TPRemoteSec, "👹 Talk to Heian Boss (Kenjaku)", COLORS.panel2, function()
    fireSelf("UserInterface", "Heian_Boss", "Talk")
end)

--// 12. PERFORMANCE
local PerfSec = createSection(TabPerformance, "Anti-AFK & Performance (กันหลุด & เพิ่ม FPS)", "ช่วยให้เปิดบอทยาวๆ ได้ลื่นไหลและประหยัดทรัพยากร")
createToggle(PerfSec, "Anti-AFK (ป้องกันการเตะ AFK)", "จำลองการคลิกเมื่อระบบตรวจพบ Idle", function() return Config.AntiAFK end, function(v) Config.AntiAFK = v end)
createToggle(PerfSec, "FPS Booster (ลดเอฟเฟกต์/เงา)", "ปิด GlobalShadows และ Particle เพื่อลดอาการแลค", function() return Config.FPSBoost end, function(v) Config.FPSBoost = v applyFPSBoost(v) end)
createToggle(PerfSec, "Hide Ultimates (ซ่อนสกิลอัลติ)", "ซ่อนเอฟเฟกต์อัลติของตัวเองและผู้เล่นอื่นเพื่อลดแลค", function() return Config.HideUltimates end, function(v)
    Config.HideUltimates = v
    local data = getData()
    if data and data.Settings then
        if data.Settings["Hide My Ultimates"] ~= v then
            fireBridge("General", "Settings", "Change", "Hide My Ultimates")
        end
        if data.Settings["Hide Other Ultimates"] ~= v then
            fireBridge("General", "Settings", "Change", "Hide Other Ultimates")
        end
    end
end)
createToggle(PerfSec, "Disable 3D Rendering (ประหยัด CPU/GPU สุดๆ)", "ปิดการเรนเดอร์ภาพ 3D สำหรับปล่อย AFK ยาว", function() return Config.Disable3DRendering end, function(v)
    Config.Disable3DRendering = v
    pcall(function() RunService:Set3dRenderingEnabled(not v) end)
end)

--// 13. SETTINGS
local KeybindWinSec = createSection(TabSettings, "UI Keybind & Window Controls", "ตั้งค่าปุ่มซ่อน/แสดงหน้าต่างและรีเซ็ตขนาด")
createDropdown(KeybindWinSec, "Toggle UI Keybind", {"RightShift", "LeftControl", "Insert", "F1", "F4", "RightControl"}, function() return Config.UIKeybind end, function(v)
    Config.UIKeybind = v
    syncPauseVisuals()
end)
createButton(KeybindWinSec, "↺ Reset Window Size & Position", COLORS.panel2, function()
    minimized = false
    maximized = false
    normalSize = UDim2.fromOffset(initW, initH)
    normalPos = UDim2.new(0.5, -math.floor(initW / 2), 0.5, -math.floor(initH / 2))
    window.Size = normalSize
    window.Position = normalPos
    applyChromeVisibility()
    notify("Window", "Reset window size and position", COLORS.purpleSoft)
end)

local ConfigSec = createSection(TabSettings, "Configuration (บันทึกการตั้งค่า)", "บันทึกการตั้งค่าทั้งหมดไว้ใช้ครั้งถัดไป")
createButton(ConfigSec, "💾 Save Configuration", COLORS.green, function()
    local ok, err = saveConfig()
    notify("Config", ok and "Saved settings successfully!" or ("Save failed: " .. tostring(err)), ok and COLORS.green or COLORS.red)
end)
createButton(ConfigSec, "📂 Load Configuration", COLORS.purple2, function()
    local ok, err = loadConfig()
    syncPauseVisuals()
    refreshAllUI()
    renderPriorityList(ActivityPrioList, Config.ActivityPriorities)
    renderPriorityList(RaidPrioList, Config.RaidPriorities)
    renderPriorityList(TargetPrioList, Config.TargetPriorities)
    rebuildMobChecklist(Config.SelectedWorld)
    applyFPSBoost(Config.FPSBoost)
    applyRaidBarrierBypass(Config.RaidBarrierBypass)
    notify("Config", ok and "Loaded settings!" or ("Load failed: " .. tostring(err)), ok and COLORS.green or COLORS.red)
end)
createButton(ConfigSec, "🔄 Reset to Default Settings", COLORS.red, function()
    Config = deepCopy(DefaultConfig)
    for _, wName in ipairs(WorldOrder) do
        Config.SelectedMobs[wName] = {}
        local wd = WorldData[wName]
        if wd and wd.Enemies then
            for _, mob in ipairs(wd.Enemies) do
                Config.SelectedMobs[wName][mob.Id] = false
            end
        end
    end
    syncPauseVisuals()
    refreshAllUI()
    renderPriorityList(ActivityPrioList, Config.ActivityPriorities)
    renderPriorityList(RaidPrioList, Config.RaidPriorities)
    renderPriorityList(TargetPrioList, Config.TargetPriorities)
    rebuildMobChecklist(Config.SelectedWorld)
    applyFPSBoost(Config.FPSBoost)
    applyRaidBarrierBypass(Config.RaidBarrierBypass)
    notify("Config", "Reset all settings to defaults", COLORS.yellow)
end)

--// Live UI Telemetry Updater
task.spawn(function()
    while Running do
        StatusPillText.Text = string.format("%s  •  %s", StatusState.ActiveActivity, StatusState.TargetName)
        StatusDot.BackgroundColor3 = Config.MasterPaused and COLORS.yellow or COLORS.green

        local hbText = isHeianBossActive() and "ALIVE" or "Inactive"
        local dkText = isDemonKingActive() and "OPEN" or "Closed"
        DashInfoLbl.Text = string.format(
            "World: %s   |   Mode: %s   |   Drops Collected: %d\nActivity: %s   |   Target: %s\nHeian Boss: %s   |   Demon King: %s   |   StationKeys: %d",
            tostring(StatusState.CurrentWorld),
            tostring(StatusState.CurrentMode),
            StatusState.DropsCollected,
            tostring(StatusState.ActiveActivity),
            tostring(StatusState.TargetName),
            hbText,
            dkText,
            getInventoryCount("StationKey")
        )

        local roomsFolder = getRaidRoomsFolder()
        if roomsFolder then
            local lines = {}
            for _, rm in ipairs(roomsFolder:GetChildren()) do
                local st = rm:GetAttribute("Status")
                if st == "Queue" then
                    table.insert(lines, string.format("• %s | @%s | %ds | %s players",
                        tostring(rm:GetAttribute("Raid")),
                        tostring(rm:GetAttribute("OwnerName") or "?"),
                        tonumber(rm:GetAttribute("Timer")) or 0,
                        tostring(rm:GetAttribute("Players") or 1)
                    ))
                end
            end
            LiveRoomsLbl.Text = #lines > 0 and table.concat(lines, "\n") or "No open Raid queue rooms right now."
        end

        task.wait(0.5)
    end
end)

if Config.FPSBoost then applyFPSBoost(true) end
if Config.Disable3DRendering then pcall(function() RunService:Set3dRenderingEnabled(false) end) end
notify("Absolute Hub v2.0", "Loaded! Press " .. (Config.UIKeybind or "RightShift") .. " to toggle UI.", COLORS.purpleSoft)
