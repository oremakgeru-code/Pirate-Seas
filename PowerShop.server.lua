
-- PIRATE SEA - POWER SHOP
-- Place later in ServerScriptService

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local buyPower = ReplicatedStorage:FindFirstChild("BuyPower")

if not buyPower then
    buyPower = Instance.new("RemoteFunction")
    buyPower.Name = "BuyPower"
    buyPower.Parent = ReplicatedStorage
end

local powers = {
    Blast = 500,
    Tornado = 750,
    Slash = 1000,
    Inferno = 2500,
    Frost = 3000,
    Dune = 3500,
    Abyss = 5000,
    Crystal = 6000,
    Radiance = 10000,
    Lava = 12000,
    Phantom = 15000,
    Thunder = 25000,
    Rift = 30000,
    Mochi = 40000,
    Nightfall = 50000,
    Toxic = 65000,
    Soul = 80000,
    Wyrm = 100000,
    Void = 150000,
    Galaxy = 200000,
    Time = 250000,
    Storm = 300000,
    Celestial = 500000
}

local inventories = {}

Players.PlayerAdded:Connect(function(player)
    inventories[player.UserId] = {}
end)

Players.PlayerRemoving:Connect(function(player)
    inventories[player.UserId] = nil
end)

buyPower.OnServerInvoke = function(player, powerName)
    if typeof(powerName) ~= "string" then
        return false, "Invalid power."
    end

    local price = powers[powerName]
    if not price then
        return false, "Power not found."
    end

    local stats = player:FindFirstChild("leaderstats")
    local gold = stats and stats:FindFirstChild("Gold")

    if not gold then
        return false, "Gold stat not found."
    end

    if inventories[player.UserId][powerName] then
        return false, "You already own this power."
    end

    if gold.Value < price then
        return false, "Not enough Gold."
    end

    gold.Value -= price
    inventories[player.UserId][powerName] = true

    return true, "You bought " .. powerName .. "!"
end

