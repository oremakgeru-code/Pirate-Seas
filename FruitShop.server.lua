
-- PIRATE SEAS | FRUIT SHOP SERVER

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local REFRESH_TIME = 4 * 60 * 60
local ROLL_PRICE = 2500
local STOCK_SLOTS = 5

local fruits = {
	{Name="Blast",Price=500,Rarity="Common"},
	{Name="Tornado",Price=750,Rarity="Common"},
	{Name="Slash",Price=1000,Rarity="Common"},
	{Name="Inferno",Price=2500,Rarity="Uncommon"},
	{Name="Frost",Price=3000,Rarity="Uncommon"},
	{Name="Dune",Price=3500,Rarity="Uncommon"},
	{Name="Abyss",Price=5000,Rarity="Rare"},
	{Name="Crystal",Price=6000,Rarity="Rare"},
	{Name="Radiance",Price=10000,Rarity="Rare"},
	{Name="Lava",Price=12000,Rarity="Rare"},
	{Name="Phantom",Price=15000,Rarity="Rare"},
	{Name="Thunder",Price=25000,Rarity="Legendary"},
	{Name="Rift",Price=30000,Rarity="Legendary"},
	{Name="Mochi",Price=40000,Rarity="Legendary"},
	{Name="Nightfall",Price=50000,Rarity="Legendary"},
	{Name="Toxic",Price=65000,Rarity="Legendary"},
	{Name="Soul",Price=80000,Rarity="Mythical"},
	{Name="Wyrm",Price=100000,Rarity="Mythical"},
	{Name="Void",Price=150000,Rarity="Mythical"},
	{Name="Galaxy",Price=200000,Rarity="Mythical"},
	{Name="Time",Price=250000,Rarity="Mythical"},
	{Name="Storm",Price=300000,Rarity="Mythical"},
	{Name="Celestial",Price=500000,Rarity="Mythical"}
}

local chances = {
	{Rarity="Common",Weight=40},
	{Rarity="Uncommon",Weight=25},
	{Rarity="Rare",Weight=18},
	{Rarity="Legendary",Weight=12},
	{Rarity="Mythical",Weight=5}
}

local function getRemote(name)
	local remote = ReplicatedStorage:FindFirstChild(name)

	if remote and not remote:IsA("RemoteFunction") then
		remote:Destroy()
		remote = nil
	end

	if not remote then
		remote = Instance.new("RemoteFunction")
		remote.Name = name
		remote.Parent = ReplicatedStorage
	end

	return remote
end

local getData = getRemote("GetFruitData")
local buyFruit = getRemote("BuyFruit")
local rollFruit = getRemote("RollFruit")

local inventory = {}
local stock = {}
local nextRefresh = 0

local function getFruit(name)
	for _, fruit in ipairs(fruits) do
		if fruit.Name == name then
			return fruit
		end
	end
end

local function giveFruit(player, fruitName)
	local folder = inventory[player.UserId]

	if not folder then
		return false
	end

	local item = folder:FindFirstChild(fruitName)

	if not item then
		item = Instance.new("IntValue")
		item.Name = fruitName
		item.Value = 0
		item.Parent = folder
	end

	item.Value += 1
	return true
end

local function chooseRarity()
	local number = math.random(1,100)
	local total = 0

	for _, entry in ipairs(chances) do
		total += entry.Weight

		if number <= total then
			return entry.Rarity
		end
	end

	return "Common"
end

local function randomFruit(rarity)
	local available = {}

	for _, fruit in ipairs(fruits) do
		if fruit.Rarity == rarity then
			table.insert(available, fruit)
		end
	end

	if #available == 0 then
		return nil
	end

	return available[math.random(1,#available)]
end

local function refreshStock()
	stock = {}
	local used = {}

	for i = 1, STOCK_SLOTS do
		local selected

		for attempt = 1, 100 do
			local rarity = chooseRarity()
			local candidate = randomFruit(rarity)

			if candidate and not used[candidate.Name] then
				selected = candidate
				break
			end
		end

		if selected then
			used[selected.Name] = true

			table.insert(stock, {
				Name = selected.Name,
				Price = selected.Price,
				Rarity = selected.Rarity,
				Amount = 1
			})
		end
	end

	nextRefresh = os.time() + REFRESH_TIME
	print("Pirate Seas fruit stock refreshed!")
end

local function checkStock()
	if os.time() >= nextRefresh then
		refreshStock()
	end
end

Players.PlayerAdded:Connect(function(player)
	local folder = Instance.new("Folder")
	folder.Name = "FruitInventory"
	folder.Parent = player

	inventory[player.UserId] = folder
end)

Players.PlayerRemoving:Connect(function(player)
	inventory[player.UserId] = nil
end)

for _, player in ipairs(Players:GetPlayers()) do
	local folder = Instance.new("Folder")
	folder.Name = "FruitInventory"
	folder.Parent = player
	inventory[player.UserId] = folder
end

refreshStock()

getData.OnServerInvoke = function(player)
	checkStock()

	return {
		Stock = stock,
		RollPrice = ROLL_PRICE,
		NextRefresh = nextRefresh
	}
end

buyFruit.OnServerInvoke = function(player, fruitName)
	checkStock()

	if typeof(fruitName) ~= "string" then
		return false, "Invalid fruit."
	end

	local selected

	for _, item in ipairs(stock) do
		if item.Name == fruitName then
			selected = item
			break
		end
	end

	if not selected or selected.Amount <= 0 then
		return false, "Fruit is out of stock!"
	end

	local stats = player:FindFirstChild("leaderstats")
	local gold = stats and stats:FindFirstChild("Gold")

	if not gold then
		return false, "Gold not found."
	end

	if gold.Value < selected.Price then
		return false, "Not enough Gold!"
	end

	gold.Value -= selected.Price
	selected.Amount -= 1

	giveFruit(player, fruitName)

	return true, "You bought " .. fruitName .. "!"
end

rollFruit.OnServerInvoke = function(player)
	local stats = player:FindFirstChild("leaderstats")
	local gold = stats and stats:FindFirstChild("Gold")

	if not gold then
		return false, "Gold not found."
	end

	if gold.Value < ROLL_PRICE then
		return false, "You need 2,500 Gold to roll!"
	end

	gold.Value -= ROLL_PRICE

	local rarity = chooseRarity()
	local fruit = randomFruit(rarity)

	if not fruit then
		gold.Value += ROLL_PRICE
		return false, "Roll unavailable. Try again."
	end

	giveFruit(player, fruit.Name)

	return true, fruit.Name, fruit.Rarity
end

print("Pirate Seas Fruit System Loaded!")

