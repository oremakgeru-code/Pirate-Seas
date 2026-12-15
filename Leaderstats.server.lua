
-- PIRATE SEA - PLAYER DATA SAVING

local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")

local playerStore = DataStoreService:GetDataStore("PirateSea_PlayerData_V1")

local function setupPlayer(player)
    player:SetAttribute("PlayerDataLoaded", false)

    local leaderstats = Instance.new("Folder")
    leaderstats.Name = "leaderstats"
    leaderstats.Parent = player

    local level = Instance.new("IntValue")
    level.Name = "Level"
    level.Value = 1
    level.Parent = leaderstats

    local gold = Instance.new("IntValue")
    gold.Name = "Gold"
    gold.Value = 500
    gold.Parent = leaderstats

    local bounty = Instance.new("IntValue")
    bounty.Name = "Bounty"
    bounty.Value = 0
    bounty.Parent = leaderstats

    local success, data = pcall(function()
        return playerStore:GetAsync("Player_" .. player.UserId)
    end)

    if not success then
        warn("Could not load data for " .. player.Name)
        player:SetAttribute("PlayerDataLoadFailed", true)
        return
    end

    if type(data) == "table" then
        level.Value = tonumber(data.Level) or 1
        gold.Value = tonumber(data.Gold) or 500
        bounty.Value = tonumber(data.Bounty) or 0
    end

    player:SetAttribute("PlayerDataLoaded", true)
    print("Player data loaded for " .. player.Name)
end

local function savePlayer(player)
    if player:GetAttribute("PlayerDataLoaded") ~= true then
        warn("Skipped save: player data was not loaded")
        return
    end

    local leaderstats = player:FindFirstChild("leaderstats")
    if not leaderstats then return end

    local level = leaderstats:FindFirstChild("Level")
    local gold = leaderstats:FindFirstChild("Gold")
    local bounty = leaderstats:FindFirstChild("Bounty")

    if not level or not gold or not bounty then return end

    local data = {
        Level = level.Value,
        Gold = gold.Value,
        Bounty = bounty.Value
    }

    local success, err = pcall(function()
        playerStore:SetAsync("Player_" .. player.UserId, data)
    end)

    if not success then
        warn("Could not save " .. player.Name .. ": " .. tostring(err))
    else
        print("Saved data for " .. player.Name)
    end
end

Players.PlayerAdded:Connect(setupPlayer)
Players.PlayerRemoving:Connect(savePlayer)

for _, player in ipairs(Players:GetPlayers()) do
    task.spawn(setupPlayer, player)
end

game:BindToClose(function()
    for _, player in ipairs(Players:GetPlayers()) do
        savePlayer(player)
    end
end)
