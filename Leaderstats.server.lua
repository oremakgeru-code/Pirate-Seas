
-- PIRATE SEA - PLAYER DATA SAVING

local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")

local playerStore = DataStoreService:GetDataStore("PirateSea_PlayerData_V1")

local function savePlayer(player)
    local leaderstats = player:FindFirstChild("leaderstats")
    if not leaderstats then return end

    local data = {
        Level = leaderstats.Level.Value,
        Gold = leaderstats.Gold.Value,
        Bounty = leaderstats.Bounty.Value
    }

    local success, err = pcall(function()
        playerStore:UpdateAsync("Player_" .. player.UserId, function()
            return data
        end)
    end)

    if not success then
        warn("Could not save " .. player.Name .. ": " .. tostring(err))
    else
        print("Saved data for " .. player.Name)
    end
end

Players.PlayerAdded:Connect(function(player)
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

    if success and type(data) == "table" then
        level.Value = tonumber(data.Level) or 1
        gold.Value = tonumber(data.Gold) or 500
        bounty.Value = tonumber(data.Bounty) or 0
    elseif not success then
        warn("Could not load data for " .. player.Name)
    end

    print(player.Name .. " joined Pirate Sea!")
end)

Players.PlayerRemoving:Connect(savePlayer)

game:BindToClose(function()
    for _, player in ipairs(Players:GetPlayers()) do
        savePlayer(player)
    end
end)
