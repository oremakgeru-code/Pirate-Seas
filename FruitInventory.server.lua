
-- PIRATE SEA
-- FruitInventory.server.lua

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local function getRemote(name)
    local remote = ReplicatedStorage:FindFirstChild(name)

    if not remote then
        remote = Instance.new("RemoteFunction")
        remote.Name = name
        remote.Parent = ReplicatedStorage
    end

    return remote
end

local getInventory = getRemote("GetFruitInventory")
local equipFruit = getRemote("EquipFruit")
local unequipFruit = getRemote("UnequipFruit")

local function setupPlayer(player)
    local inventory = player:FindFirstChild("FruitInventory")

    if not inventory then
        inventory = Instance.new("Folder")
        inventory.Name = "FruitInventory"
        inventory.Parent = player
    end

    local equipped = player:FindFirstChild("EquippedFruit")

    if not equipped then
        equipped = Instance.new("StringValue")
        equipped.Name = "EquippedFruit"
        equipped.Value = ""
        equipped.Parent = player
    end
end

Players.PlayerAdded:Connect(setupPlayer)

for _, player in ipairs(Players:GetPlayers()) do
    setupPlayer(player)
end

-- Return inventory
getInventory.OnServerInvoke = function(player)
    local inventory = player:FindFirstChild("FruitInventory")

    if not inventory then
        return {}
    end

    local result = {}

    for _, fruit in ipairs(inventory:GetChildren()) do
        if fruit:IsA("StringValue") then
            table.insert(result, {
                Name = fruit.Name,
                Rarity = fruit.Value
            })
        end
    end

    return result
end

-- Equip fruit
equipFruit.OnServerInvoke = function(player, fruitName)
    if typeof(fruitName) ~= "string" then
        return false, "Invalid fruit!"
    end

    local inventory = player:FindFirstChild("FruitInventory")
    local equipped = player:FindFirstChild("EquippedFruit")

    if not inventory or not equipped then
        return false, "Inventory unavailable!"
    end

    local fruit = inventory:FindFirstChild(fruitName)

    if not fruit or not fruit:IsA("StringValue") then
        return false, "You don't own this fruit!"
    end

    equipped.Value = fruitName

    return true, "Equipped " .. fruitName .. "!"
end

-- Unequip fruit
unequipFruit.OnServerInvoke = function(player)
    local equipped = player:FindFirstChild("EquippedFruit")

    if not equipped then
        return false, "No equipped fruit!"
    end

    equipped.Value = ""

    return true, "Fruit unequipped!"
end

print("Pirate Sea Fruit Inventory Loaded!")

