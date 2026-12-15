
-- PIRATE SEA
-- PowerShop.client.lua

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local buyPower = ReplicatedStorage:WaitForChild("BuyPower")
local equipPower = ReplicatedStorage:WaitForChild("EquipPower")

local powers = {
    {Name = "Inferno", Price = 500, Emoji = "🔥"},
    {Name = "Frost", Price = 750, Emoji = "❄️"},
    {Name = "Void", Price = 1200, Emoji = "🌑"}
}

local gui = Instance.new("ScreenGui")
gui.Name = "PowerShopGui"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local openButton = Instance.new("TextButton")
openButton.Size = UDim2.new(0, 120, 0, 45)
openButton.Position = UDim2.new(0, 15, 0.5, -22)
openButton.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
openButton.TextColor3 = Color3.fromRGB(255, 200, 70)
openButton.Text = "⚡ POWERS"
openButton.TextScaled = true
openButton.Parent = gui

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0.75, 0, 0.65, 0)
frame.Position = UDim2.new(0.125, 0, 0.175, 0)
frame.BackgroundColor3 = Color3.fromRGB(18, 20, 30)
frame.Visible = false
frame.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 15)
corner.Parent = frame

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -50, 0, 50)
title.Position = UDim2.new(0, 10, 0, 5)
title.BackgroundTransparency = 1
title.Text = "🏴‍☠️ POWER SHOP"
title.TextColor3 = Color3.fromRGB(255, 200, 70)
title.TextScaled = true
title.Font = Enum.Font.GothamBold
title.Parent = frame

local closeButton = Instance.new("TextButton")
closeButton.Size = UDim2.new(0, 40, 0, 40)
closeButton.Position = UDim2.new(1, -45, 0, 5)
closeButton.Text = "X"
closeButton.TextScaled = true
closeButton.BackgroundColor3 = Color3.fromRGB(150, 35, 35)
closeButton.TextColor3 = Color3.new(1, 1, 1)
closeButton.Parent = frame

local goldLabel = Instance.new("TextLabel")
goldLabel.Size = UDim2.new(1, 0, 0, 30)
goldLabel.Position = UDim2.new(0, 0, 0, 55)
goldLabel.BackgroundTransparency = 1
goldLabel.TextColor3 = Color3.fromRGB(255, 210, 70)
goldLabel.TextScaled = true
goldLabel.Parent = frame

local list = Instance.new("UIListLayout")
list.Padding = UDim.new(0, 10)
list.Parent = frame

-- Keep layout below the title and gold counter
list.SortOrder = Enum.SortOrder.LayoutOrder

local cards = Instance.new("Frame")
cards.Size = UDim2.new(1, -20, 1, -105)
cards.Position = UDim2.new(0, 10, 0, 95)
cards.BackgroundTransparency = 1
cards.Parent = frame

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 8)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = cards

local function updateGold()
    local stats = player:FindFirstChild("leaderstats")
    local gold = stats and stats:FindFirstChild("Gold")
    goldLabel.Text = "💰 Gold: " .. (gold and gold.Value or 0)
end

local function refresh()
    updateGold()

    for _, child in ipairs(cards:GetChildren()) do
        if child:IsA("Frame") then
            child:Destroy()
        end
    end

    for index, power in ipairs(powers) do
        local card = Instance.new("Frame")
        card.Size = UDim2.new(1, -5, 0, 65)
        card.BackgroundColor3 = Color3.fromRGB(35, 38, 52)
        card.LayoutOrder = index
        card.Parent = cards

        local nameLabel = Instance.new("TextLabel")
        nameLabel.Size = UDim2.new(0.55, 0, 1, 0)
        nameLabel.BackgroundTransparency = 1
        nameLabel.Text = power.Emoji .. " " .. power.Name ..
            "  |  " .. power.Price .. " Gold"
        nameLabel.TextColor3 = Color3.new(1, 1, 1)
        nameLabel.TextScaled = true
        nameLabel.Parent = card

        local action = Instance.new("TextButton")
        action.Size = UDim2.new(0.4, 0, 0.75, 0)
        action.Position = UDim2.new(0.58, 0, 0.125, 0)
        action.TextScaled = true
        action.TextColor3 = Color3.new(1, 1, 1)
        action.BackgroundColor3 = Color3.fromRGB(190, 130, 35)
        action.Parent = card

        local inventory = player:WaitForChild("PowerInventory")
        local owned = inventory:FindFirstChild(power.Name)

        if owned and owned.Value then
            action.Text = "EQUIP"
            action.BackgroundColor3 = Color3.fromRGB(35, 145, 85)
        else
            action.Text = "BUY"
        end

        action.MouseButton1Click:Connect(function()
            if owned and owned.Value then
                local success, message = equipPower:InvokeServer(power.Name)
                print(message)
            else
                local success, message = buyPower:InvokeServer(power.Name)
                print(message)
            end

            task.wait(0.2)
            refresh()
        end)
    end
end

openButton.MouseButton1Click:Connect(function()
    frame.Visible = not frame.Visible
    if frame.Visible then
        refresh()
    end
end)

closeButton.MouseButton1Click:Connect(function()
    frame.Visible = false
end)

task.spawn(function()
    local stats = player:WaitForChild("leaderstats")
    local gold = stats:WaitForChild("Gold")
    gold.Changed:Connect(updateGold)
end)

print("🏴‍☠️ Pirate Sea Power Shop UI Loaded!")

