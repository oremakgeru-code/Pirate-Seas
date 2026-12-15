
-- PIRATE SEA - FRUIT INVENTORY + DATA SAVING

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DataStoreService = game:GetService("DataStoreService")

local fruitStore = DataStoreService:GetDataStore("PirateSea_Fruits_V1")

local getInventory = ReplicatedStorage:WaitForChild("GetFruitInventory")
local equipFruit = ReplicatedStorage:WaitForChild("EquipFruit")
local unequipFruit = ReplicatedStorage:WaitForChild("UnequipFruit")

local function setupPlayer(player)
    player:SetAttribute("FruitDataLoaded", false)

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
        equipped.Parent = player
    end

    local success, data = pcall(function()
        return fruitStore:GetAsync("Player_" .. player.UserId)
    end)

    if not success then
        warn("Could not load fruits for " .. player.Name)
        player:SetAttribute("FruitDataLoadFailed", true)
        return
    end

    if type(data) == "table" then
        equipped.Value = tostring(data.EquippedFruit or "")

        if type(data.Fruits) == "table" then
            for _, savedFruit in ipairs(data.Fruits) do
                if type(savedFruit) == "table"
                    and type(savedFruit.Id) == "string"
                    and type(savedFruit.Name) == "string"
                    and type(savedFruit.Rarity) == "string" then

                    local item = Instance.new("StringValue")
                    item.Name = savedFruit.Id
                    item.Value = savedFruit.Rarity
                    item:SetAttribute("FruitName", savedFruit.Name)
                    item.Parent = inventory
                end
            end
        end
    end

    player:SetAttribute("FruitDataLoaded", true)
    print("Fruit data loaded for " .. player.Name)
end

local function savePlayer(player)
    if not player:GetAttribute("FruitDataLoaded") then
        warn("Skipped fruit save because data was not loaded: " .. player.Name)
        return
    end

    local inventory = player:FindFirstChild("FruitInventory")
    local equipped = player:FindFirstChild("EquippedFruit")

    if not inventory or not equipped then return end

    local fruits = {}

    for _, item in ipairs(inventory:GetChildren()) do
        if item:IsA("StringValue") then
            table.insert(fruits, {
                Id = item.Name,
                Name = item:GetAttribute("FruitName")
                    or item.Name:match("^(.-)_")
                    or item.Name,
                Rarity = item.Value
            })
        end
    end

    local data = {
        Fruits = fruits,
        EquippedFruit = equipped.Value
    }

    local success, err = pcall(function()
        fruitStore:SetAsync("Player_" .. player.UserId, data)
    end)

    if not success then
        warn("Fruit save failed: " .. tostring(err))
    else
        print("Fruit data saved for " .. player.Name)
    end
end

Players.PlayerAdded:Connect(setupPlayer)

Players.PlayerRemoving:Connect(savePlayer)

getInventory.OnServerInvoke = function(player)
    if not player:GetAttribute("FruitDataLoaded") then
        return {}
    end

    local inventory = player:FindFirstChild("FruitInventory")
    local fruits = {}

    if not inventory then return fruits end

    for _, item in ipairs(inventory:GetChildren()) do
        if item:IsA("StringValue") then
            table.insert(fruits, {
                Id = item.Name,
                Name = item:GetAttribute("FruitName")
                    or item.Name:match("^(.-)_")
                    or item.Name,
                Rarity = item.Value
            })
        end
    end

    return fruits
end

equipFruit.OnServerInvoke = function(player, fruitId)
    if not player:GetAttribute("FruitDataLoaded") then
        return false, "Fruit data is still loading!"
    end

    if typeof(fruitId) ~= "string" then
        return false, "Invalid fruit!"
    end

    local inventory = player:FindFirstChild("FruitInventory")
    local fruit = inventory and inventory:FindFirstChild(fruitId)

    if not fruit or not fruit:IsA("StringValue") then
        return false, "Fruit not found!"
    end

    local equipped = player:FindFirstChild("EquippedFruit")

    if not equipped then return false, "Missing equipped fruit!" end

    equipped.Value = fruit:GetAttribute("FruitName")
        or fruit.Name:match("^(.-)_")
        or fruit.Name

    return true, equipped.Value
end

unequipFruit.OnServerInvoke = function(player)
    local equipped = player:FindFirstChild("EquippedFruit")

    if equipped then
        equipped.Value = ""
    end

    return true
end

game:BindToClose(function()
    for _, player in ipairs(Players:GetPlayers()) do
        savePlayer(player)
    end
end)
