
-- PIRATE SEA
-- PowerShop.server.lua

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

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

-- Create RemoteFunction
local buyPower = ReplicatedStorage:FindFirstChild("BuyPower")

if not buyPower then
    buyPower = Instance.new("RemoteFunction")
    buyPower.Name = "BuyPower"
    buyPower.Parent = ReplicatedStorage
end

local equipPower = ReplicatedStorage:FindFirstChild("EquipPower")

if not equipPower then
    equipPower = Instance.new("RemoteFunction")
    equipPower.Name = "EquipPower"
    equipPower.Parent = ReplicatedStorage
end

local function getGold(player)
    local leaderstats = player:FindFirstChild("leaderstats")
    if not leaderstats then return nil end

    return leaderstats:FindFirstChild("Gold")
end

local function setupPlayer(player)
    local inventory = player:FindFirstChild("PowerInventory")

    if not inventory then
        inventory = Instance.new("Folder")
        inventory.Name = "PowerInventory"
        inventory.Parent = player
    end

    local starterPower = inventory:FindFirstChild("Inferno")

    if not starterPower then
        starterPower = Instance.new("BoolValue")
        starterPower.Name = "Inferno"
        starterPower.Value = true
        starterPower.Parent = inventory
    end

    if not player:FindFirstChild("EquippedPower") then
        local equipped = Instance.new("StringValue")
        equipped.Name = "EquippedPower"
        equipped.Value = "Inferno"
        equipped.Parent = player
    end
end

Players.PlayerAdded:Connect(setupPlayer)

for _, player in ipairs(Players:GetPlayers()) do
    setupPlayer(player)
end

buyPower.OnServerInvoke = function(player, powerName)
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
    local inventory = player:FindFirstChild("PowerInventory")
    local equipped = player:FindFirstChild("EquippedPower")

    if not inventory or not equipped then
        return false, "Inventory not ready!"
    end

    local owned = inventory:FindFirstChild(powerName)

    if not owned or not owned.Value then
        return false, "You don't own this power!"
    end

    if not powers[powerName] then
        return false, "Invalid power!"
    end

    equipped.Value = powerName

    return true, "Equipped " .. powerName .. "!"
end

print("🏴‍☠️ Pirate Sea Power Shop Loaded!")
