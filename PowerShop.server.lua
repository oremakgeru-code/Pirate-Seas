
-- PIRATE SEA - POWER SHOP + DATA SAVING

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DataStoreService = game:GetService("DataStoreService")

local powerStore = DataStoreService:GetDataStore("PirateSea_Powers_V1")

local powers = {
    Inferno = {
        Price = 500,
        Description = "Control the power of fire!"
    },

    Frost = {
        Price = 750,
        Description = "Master the power of ice!"
    },

    Void = {
        Price = 1200,
        Description = "Control the power of darkness!"
    }
}

local function getRemote(name)
    local remote = ReplicatedStorage:FindFirstChild(name)

    if not remote then
        remote = Instance.new("RemoteFunction")
        remote.Name = name
        remote.Parent = ReplicatedStorage
    end

    return remote
end

local buyPower = getRemote("BuyPower")
local equipPower = getRemote("EquipPower")

local function getGold(player)
    local leaderstats = player:FindFirstChild("leaderstats")
    return leaderstats and leaderstats:FindFirstChild("Gold")
end

local function setupPlayer(player)
    player:SetAttribute("PowerDataLoaded", false)

    local inventory = player:FindFirstChild("PowerInventory")

    if not inventory then
        inventory = Instance.new("Folder")
        inventory.Name = "PowerInventory"
        inventory.Parent = player
    end

    local equipped = player:FindFirstChild("EquippedPower")

    if not equipped then
        equipped = Instance.new("StringValue")
        equipped.Name = "EquippedPower"
        equipped.Parent = player
    end

    local success, data = pcall(function()
        return powerStore:GetAsync("Player_" .. player.UserId)
    end)

    if not success then
        warn("Could not load powers for " .. player.Name)
        return
    end

    if type(data) == "table" and type(data.Owned) == "table" then
        for powerName, isOwned in pairs(data.Owned) do
            if powers[powerName] and isOwned == true then
                local owned = inventory:FindFirstChild(powerName)

                if not owned then
                    owned = Instance.new("BoolValue")
                    owned.Name = powerName
                    owned.Parent = inventory
                end

                owned.Value = true
            end
        end
    end

    -- Inferno is the starter power.
    local starter = inventory:FindFirstChild("Inferno")

    if not starter then
        starter = Instance.new("BoolValue")
        starter.Name = "Inferno"
        starter.Parent = inventory
    end

    starter.Value = true

    if type(data) == "table"
        and type(data.EquippedPower) == "string"
        and powers[data.EquippedPower]
        and inventory:FindFirstChild(data.EquippedPower) then

        equipped.Value = data.EquippedPower
    else
        equipped.Value = "Inferno"
    end

    player:SetAttribute("PowerDataLoaded", true)

    print("Power data loaded for " .. player.Name)
end

local function savePlayer(player)
    if player:GetAttribute("PowerDataLoaded") ~= true then
        warn("Skipped power save: data not loaded for " .. player.Name)
        return
    end

    local inventory = player:FindFirstChild("PowerInventory")
    local equipped = player:FindFirstChild("EquippedPower")

    if not inventory or not equipped then
        return
    end

    local ownedPowers = {}

    for _, item in ipairs(inventory:GetChildren()) do
        if item:IsA("BoolValue") and item.Value and powers[item.Name] then
            ownedPowers[item.Name] = true
        end
    end

    local data = {
        Owned = ownedPowers,
        EquippedPower = equipped.Value
    }

    local success, err = pcall(function()
        powerStore:SetAsync("Player_" .. player.UserId, data)
    end)

    if not success then
        warn("Power save failed for " .. player.Name .. ": " .. tostring(err))
    else
        print("Power data saved for " .. player.Name)
    end
end

Players.PlayerAdded:Connect(setupPlayer)
Players.PlayerRemoving:Connect(savePlayer)

for _, player in ipairs(Players:GetPlayers()) do
    task.spawn(setupPlayer, player)
end

buyPower.OnServerInvoke = function(player, powerName)
    if player:GetAttribute("PowerDataLoaded") ~= true then
        return false, "Power data is still loading!"
    end

    local power = powers[powerName]

    if not power then
        return false, "Invalid power!"
    end

    local inventory = player:FindFirstChild("PowerInventory")
    local gold = getGold(player)

    if not inventory or not gold then
        return false, "Player data not ready!"
    end

    if inventory:FindFirstChild(powerName) then
        return false, "You already own this power!"
    end

    if gold.Value < power.Price then
        return false, "Not enough Gold!"
    end

    gold.Value -= power.Price

    local owned = Instance.new("BoolValue")
    owned.Name = powerName
    owned.Value = true
    owned.Parent = inventory

    return true, "You bought " .. powerName .. "!"
end

equipPower.OnServerInvoke = function(player, powerName)
    if player:GetAttribute("PowerDataLoaded") ~= true then
        return false, "Power data is still loading!"
    end

    local inventory = player:FindFirstChild("PowerInventory")
    local equipped = player:FindFirstChild("EquippedPower")

    if not inventory or not equipped then
        return false, "Inventory not ready!"
    end

    if not powers[powerName] then
        return false, "Invalid power!"
    end

    local owned = inventory:FindFirstChild(powerName)

    if not owned or not owned.Value then
        return false, "You don't own this power!"
    end

    equipped.Value = powerName

    return true, "Equipped " .. powerName .. "!"
end

game:BindToClose(function()
    for _, player in ipairs(Players:GetPlayers()) do
        savePlayer(player)
    end
end)

print("Pirate Sea Power Shop and Saving Loaded!")
