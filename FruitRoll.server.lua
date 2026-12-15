
-- PIRATE SEA
-- FruitRoll.server.lua

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ROLL_PRICE = 500
local STOCK_REFRESH = 1800

local fruits = {
    {
        Name = "Flame",
        Rarity = "Common",
        Weight = 45
    },
    {
        Name = "Smoke",
        Rarity = "Common",
        Weight = 30
    },
    {
        Name = "Light",
        Rarity = "Rare",
        Weight = 15
    },
    {
        Name = "Magma",
        Rarity = "Legendary",
        Weight = 8
    },
    {
        Name = "Dragon",
        Rarity = "Mythical",
        Weight = 2
    }
}

local random = Random.new()

-- Create remote functions
local function getRemote(name)
    local remote = ReplicatedStorage:FindFirstChild(name)

    if not remote then
        remote = Instance.new("RemoteFunction")
        remote.Name = name
        remote.Parent = ReplicatedStorage
    end

    return remote
end

local rollFruit = getRemote("RollFruit")
local getStock = getRemote("GetFruitStock")

-- Fruit inventory
local function setupPlayer(player)
    local inventory = player:FindFirstChild("FruitInventory")

    if not inventory then
        inventory = Instance.new("Folder")
        inventory.Name = "FruitInventory"
        inventory.Parent = player
    end
end

Players.PlayerAdded:Connect(setupPlayer)

for _, player in ipairs(Players:GetPlayers()) do
    setupPlayer(player)
end

-- Rotating stock
local stock = {}
local nextRefresh = 0

local function refreshStock()
    stock = {}

    for _, fruit in ipairs(fruits) do
        table.insert(stock, fruit.Name)
    end

    -- Shuffle stock
    for i = #stock, 2, -1 do
        local j = random:NextInteger(1, i)
        stock[i], stock[j] = stock[j], stock[i]
    end

    -- Only 3 fruits available
    while #stock > 3 do
        table.remove(stock)
    end

    nextRefresh = os.time() + STOCK_REFRESH

    print("Pirate Sea fruit stock refreshed!")
end

refreshStock()

task.spawn(function()
    while true do
        task.wait(STOCK_REFRESH)
        refreshStock()
    end
end)

getStock.OnServerInvoke = function(player)
    return stock, nextRefresh
end

-- Weighted random fruit roll
local function chooseFruit()
    local totalWeight = 0

    for _, fruit in ipairs(fruits) do
        totalWeight += fruit.Weight
    end

    local choice = random:NextNumber(0, totalWeight)

    for _, fruit in ipairs(fruits) do
        choice -= fruit.Weight

        if choice <= 0 then
            return fruit
        end
    end

    return fruits[1]
end

-- Roll system
rollFruit.OnServerInvoke = function(player)
    local leaderstats = player:FindFirstChild("leaderstats")
    local gold = leaderstats and leaderstats:FindFirstChild("Gold")

    if not gold then
        return false, "Gold data unavailable!"
    end

    if gold.Value < ROLL_PRICE then
        return false, "Not enough Gold!"
    end

    gold.Value -= ROLL_PRICE

    local fruit = chooseFruit()

    local inventory = player:FindFirstChild("FruitInventory")

    if not inventory then
        return false, "Inventory unavailable!"
    end

    local owned = Instance.new("StringValue")
    owned.Name = fruit.Name
    owned.Value = fruit.Rarity
    owned.Parent = inventory

    print(player.Name .. " rolled " .. fruit.Name)

    return true, fruit.Name, fruit.Rarity
end

print("🏴‍☠️ Pirate Sea Fruit Rolling System Loaded!")

