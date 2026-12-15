-- PIRATE SEA - FRUIT INVENTORY

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local getInventory = ReplicatedStorage:WaitForChild("GetFruitInventory")
local equipFruit = ReplicatedStorage:WaitForChild("EquipFruit")
local unequipFruit = ReplicatedStorage:WaitForChild("UnequipFruit")

local function getInventoryFolder(player)
    local inventory = player:FindFirstChild("FruitInventory")

    if not inventory then
        inventory = Instance.new("Folder")
        inventory.Name = "FruitInventory"
        inventory.Parent = player
    end

    return inventory
end

getInventory.OnServerInvoke = function(player)
    local inventory = getInventoryFolder(player)
    local fruits = {}

    for _, item in ipairs(inventory:GetChildren()) do
        if item:IsA("StringValue") then
            table.insert(fruits, {
                Id = item.Name,
                Name = item.Name:match("^(.-)_") or item.Name,
                Rarity = item.Value
            })
        end
    end

    return fruits
end

equipFruit.OnServerInvoke = function(player, fruitId)
    if typeof(fruitId) ~= "string" then
        return false, "Invalid fruit!"
    end

    local inventory = getInventoryFolder(player)
    local fruit = inventory:FindFirstChild(fruitId)

    if not fruit or not fruit:IsA("StringValue") then
        return false, "Fruit not found!"
    end

    local equipped = player:FindFirstChild("EquippedFruit")

    if not equipped then
        equipped = Instance.new("StringValue")
        equipped.Name = "EquippedFruit"
        equipped.Parent = player
    end

    equipped.Value = fruit.Name:match("^(.-)_") or fruit.Name

    return true, equipped.Value
end

unequipFruit.OnServerInvoke = function(player)
    local equipped = player:FindFirstChild("EquippedFruit")

    if equipped then
        equipped.Value = ""
    end

    return true
end
