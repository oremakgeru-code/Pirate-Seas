
-- PIRATE SEA - POWER SHOP
-- ServerScriptService

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DataStoreService = game:GetService("DataStoreService")

local powerStore = DataStoreService:GetDataStore("PirateSea_Powers_V1")

local buyPower = ReplicatedStorage:WaitForChild("BuyPower")
local equipPower = ReplicatedStorage:WaitForChild("EquipPower")

local powers = {
    Inferno = {
        Price = 500,
        Description = "Control the power of fire."
    },
    Frost = {
        Price = 750,
        Description = "Control the power of ice."
    },
    Void = {
        Price = 1200,
        Description = "Control the power of darkness."
    }
}

local function getGold(player)
    local leaderstats = player:FindFirstChild("leaderstats")
    if not leaderstats then return nil end

    return leaderstats:FindFirstChild("Gold")
end

local function savePowers(player)
    if player:GetAttribute("PowerDataLoaded") ~= true then
        return
    end

    local inventory = player:FindFirstChild("PowerInventory")
    local equipped = player:FindFirstChild("EquippedPower")
    if not inventory or not equipped then return end

    local owned = {}

    for _, power in ipairs(inventory:GetChildren()) do
        if power:IsA("BoolValue") and power.Value then
            owned[power.Name] = true
        end
    end

    local data = {
        Owned = owned,
        EquippedPower = equipped.Value
    }

    local success, err = pcall(function()
        powerStore:SetAsync(player.UserId, data)
    end)

    if not success then
        warn("Could not save powers for " .. player.Name .. ": " .. tostring(err))
    end
end

local function setupPlayer(player)
    player:SetAttribute("PowerDataLoaded", false)

    local inventory = Instance.new("Folder")
    inventory.Name = "PowerInventory"
    inventory.Parent = player

    local equipped = Instance.new("StringValue")
    equipped.Name = "EquippedPower"
    equipped.Value = "Inferno"
    equipped.Parent = player

    local starter = Instance.new("BoolValue")
    starter.Name = "Inferno"
    starter.Value = true
    starter.Parent = inventory

    local success, data = pcall(function()
        return powerStore:GetAsync(player.UserId)
    end)

    if not success then
        player:SetAttribute("PowerDataLoadFailed", true)
        warn("Could not load powers for " .. player.Name)
        return
    end

    if type(data) == "table" then
        if type(data.Owned) == "table" then
            for powerName, isOwned in pairs(data.Owned) do
                if powers[powerName] and isOwned == true then
                    local value = inventory:FindFirstChild(powerName)

                    if not value then
                        value = Instance.new("BoolValue")
                        value.Name = powerName
                        value.Parent = inventory
                    end

                    value.Value = true
                end
            end
        end

        if type(data.EquippedPower) == "string"
            and powers[data.EquippedPower]
            and inventory:FindFirstChild(data.EquippedPower) then

            equipped.Value = data.EquippedPower
        end
    end

    player:SetAttribute("PowerDataLoaded", true)
end

buyPower.OnServerInvoke = function(player, powerName)
    if player:GetAttribute("PlayerDataLoaded") ~= true then
        return false, "Player data is still loading!"
    end

    if player:GetAttribute("PowerDataLoaded") ~= true then
        return false, "Power data is still loading!"
    end

    local power = powers[powerName]
    if not power then
        return false, "Invalid power!"
    end

    local inventory = player:FindFirstChild("PowerInventory")
    if not inventory then
        return false, "Inventory not found!"
    end

    if inventory:FindFirstChild(powerName) then
        return false, "You already own this power!"
    end

    local gold = getGold(player)
    if not gold then
        return false, "Gold not found!"
    end

    if gold.Value < power.Price then
        return false, "Not enough Gold!"
    end

    gold.Value = gold.Value - power.Price

    local owned = Instance.new("BoolValue")
    owned.Name = powerName
    owned.Value = true
    owned.Parent = inventory

    savePowers(player)

    return true, "Successfully bought " .. powerName .. "!"
end

equipPower.OnServerInvoke = function(player, powerName)
    if player:GetAttribute("PlayerDataLoaded") ~= true then
        return false, "Player data is still loading!"
    end

    if player:GetAttribute("PowerDataLoaded") ~= true then
        return false, "Power data is still loading!"
    end

    local inventory = player:FindFirstChild("PowerInventory")
    local equipped = player:FindFirstChild("EquippedPower")

    if not inventory or not equipped then
        return false, "Inventory not found!"
    end

    local owned = inventory:FindFirstChild(powerName)

    if not owned or not owned.Value then
        return false, "You don't own this power!"
    end

    equipped.Value = powerName
    savePowers(player)

    return true, "Equipped " .. powerName .. "!"
end

Players.PlayerAdded:Connect(setupPlayer)

Players.PlayerRemoving:Connect(savePowers)

game:BindToClose(function()
    for _, player in ipairs(Players:GetPlayers()) do
        savePowers(player)
    end
end)
