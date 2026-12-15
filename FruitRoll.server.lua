
-- PIRATE SEA - FRUIT ROLL SYSTEM

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local rollFruit = ReplicatedStorage:WaitForChild("RollFruit")
local getFruitStock = ReplicatedStorage:WaitForChild("GetFruitStock")

local ROLL_PRICE = 500
local STOCK_REFRESH_TIME = 1800

local fruits = {
    {Name = "Flame", Rarity = "Common", Weight = 45},
    {Name = "Smoke", Rarity = "Common", Weight = 30},
    {Name = "Light", Rarity = "Rare", Weight = 15},
    {Name = "Magma", Rarity = "Legendary", Weight = 8},
    {Name = "Dragon", Rarity = "Mythical", Weight = 2}
}

local currentStock = {}
local lastRefresh = 0

local function refreshStock()
    currentStock = {}

    local shuffled = table.clone(fruits)

    for i = #shuffled, 2, -1 do
        local j = math.random(i)
        shuffled[i], shuffled[j] = shuffled[j], shuffled[i]
    end

    for i = 1, 3 do
        table.insert(currentStock, shuffled[i])
    end

    lastRefresh = os.time()
    print("Pirate Sea fruit stock refreshed!")
end

local function updateStock()
    if os.time() - lastRefresh >= STOCK_REFRESH_TIME then
        refreshStock()
    end
end

local function chooseFruit()
    local totalWeight = 0

    for _, fruit in ipairs(currentStock) do
        totalWeight = totalWeight + fruit.Weight
    end

    if totalWeight <= 0 then
        return nil
    end

    local roll = math.random() * totalWeight

    for _, fruit in ipairs(currentStock) do
        roll = roll - fruit.Weight

        if roll <= 0 then
            return fruit
        end
    end

    return currentStock[#currentStock]
end

local function getGold(player)
    local leaderstats = player:FindFirstChild("leaderstats")
    if not leaderstats then return nil end

    return leaderstats:FindFirstChild("Gold")
end

local function getInventory(player)
    return player:FindFirstChild("FruitInventory")
end

refreshStock()

getFruitStock.OnServerInvoke = function(player)
    updateStock()

    local stock = {}

    for _, fruit in ipairs(currentStock) do
        table.insert(stock, {
            Name = fruit.Name,
            Rarity = fruit.Rarity
        })
    end

    return stock, STOCK_REFRESH_TIME - (os.time() - lastRefresh)
end

rollFruit.OnServerInvoke = function(player)
    if player:GetAttribute("PlayerDataLoaded") ~= true then
        return false, "Player data is still loading!"
    end

    if player:GetAttribute("FruitDataLoaded") ~= true then
        return false, "Fruit inventory is still loading!"
    end

    updateStock()

    local gold = getGold(player)
    if not gold then
        return false, "Gold not found!"
    end

    if gold.Value < ROLL_PRICE then
        return false, "You need 500 Gold!"
    end

    local inventory = getInventory(player)
    if not inventory then
        return false, "Fruit inventory not found!"
    end

    local fruit = chooseFruit()
    if not fruit then
        return false, "No fruits are currently in stock!"
    end

    gold.Value = gold.Value - ROLL_PRICE

    local fruitItem = Instance.new("StringValue")
    fruitItem.Name = fruit.Name .. "_" .. os.time() .. "_" .. math.random(1000, 9999)
    fruitItem.Value = fruit.Rarity
    fruitItem:SetAttribute("FruitName", fruit.Name)
    fruitItem.Parent = inventory

    return true, fruit.Name, fruit.Rarity
end
