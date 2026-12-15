
-- PIRATE SEA - FRUIT ROLL SYSTEM

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local rollFruit = ReplicatedStorage:WaitForChild("RollFruit")
local getFruitStock = ReplicatedStorage:WaitForChild("GetFruitStock")

local ROLL_PRICE = 500
local REFRESH_TIME = 1800

local fruits = {
    {Name = "Flame", Rarity = "Common", Weight = 45},
    {Name = "Smoke", Rarity = "Common", Weight = 30},
    {Name = "Light", Rarity = "Rare", Weight = 15},
    {Name = "Magma", Rarity = "Legendary", Weight = 8},
    {Name = "Dragon", Rarity = "Mythical", Weight = 2}
}

local currentStock = {}
local nextRefresh = 0

local function refreshStock()
    currentStock = {}

    local available = table.clone(fruits)

    for i = #available, 2, -1 do
        local j = math.random(i)
        available[i], available[j] = available[j], available[i]
    end

    for i = 1, math.min(3, #available) do
        table.insert(currentStock, available[i])
    end

    nextRefresh = os.time() + REFRESH_TIME
end

local function checkStock()
    if os.time() >= nextRefresh then
        refreshStock()
    end
end

local function chooseFruit()
    local totalWeight = 0

    for _, fruit in ipairs(currentStock) do
        totalWeight += fruit.Weight
    end

    if totalWeight <= 0 then
        return nil
    end

    local roll = math.random(1, totalWeight)

    for _, fruit in ipairs(currentStock) do
        roll -= fruit.Weight

        if roll <= 0 then
            return fruit
        end
    end

    return nil
end

refreshStock()

getFruitStock.OnServerInvoke = function(player)
    checkStock()
    return currentStock, nextRefresh
end

rollFruit.OnServerInvoke = function(player)
    checkStock()

    if player:GetAttribute("FruitDataLoaded") ~= true then
        return false, "Your fruit inventory is still loading!"
    end

    local leaderstats = player:FindFirstChild("leaderstats")
    local gold = leaderstats and leaderstats:FindFirstChild("Gold")

    if not gold or gold.Value < ROLL_PRICE then
        return false, "Not enough Gold!"
    end

    local inventory = player:FindFirstChild("FruitInventory")

    if not inventory then
        return false, "Inventory not found!"
    end

    local fruit = chooseFruit()

    if not fruit then
        return false, "No fruits in stock!"
    end

    gold.Value -= ROLL_PRICE

    local item = Instance.new("StringValue")
    item.Name = fruit.Name .. "_" .. tostring(os.time()) .. "_" .. tostring(math.random(1000, 9999))
    item.Value = fruit.Rarity
    item:SetAttribute("FruitName", fruit.Name)
    item.Parent = inventory

    return true, fruit.Name, fruit.Rarity
end
