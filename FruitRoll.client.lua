
-- PIRATE SEA
-- FruitRoll.client.lua

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local rollFruit = ReplicatedStorage:WaitForChild("RollFruit")

local gui = Instance.new("ScreenGui")
gui.Name = "FruitRollGui"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local openButton = Instance.new("TextButton")
openButton.Size = UDim2.new(0, 140, 0, 45)
openButton.Position = UDim2.new(0, 15, 0.5, 35)
openButton.Text = "🍈 FRUIT ROLL"
openButton.TextScaled = true
openButton.BackgroundColor3 = Color3.fromRGB(35, 100, 65)
openButton.TextColor3 = Color3.new(1, 1, 1)
openButton.Parent = gui

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0.8, 0, 0.65, 0)
frame.Position = UDim2.new(0.1, 0, 0.175, 0)
frame.BackgroundColor3 = Color3.fromRGB(20, 23, 35)
frame.Visible = false
frame.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 16)
corner.Parent = frame

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -50, 0, 50)
title.Position = UDim2.new(0, 10, 0, 5)
title.BackgroundTransparency = 1
title.Text = "🏴‍☠️ FRUIT DEALER"
title.TextColor3 = Color3.fromRGB(255, 205, 75)
title.TextScaled = true
title.Font = Enum.Font.GothamBold
title.Parent = frame

local closeButton = Instance.new("TextButton")
closeButton.Size = UDim2.new(0, 40, 0, 40)
closeButton.Position = UDim2.new(1, -45, 0, 5)
closeButton.Text = "X"
closeButton.TextScaled = true
closeButton.BackgroundColor3 = Color3.fromRGB(160, 45, 45)
closeButton.TextColor3 = Color3.new(1, 1, 1)
closeButton.Parent = frame

local goldLabel = Instance.new("TextLabel")
goldLabel.Size = UDim2.new(1, 0, 0, 35)
goldLabel.Position = UDim2.new(0, 0, 0, 60)
goldLabel.BackgroundTransparency = 1
goldLabel.TextColor3 = Color3.fromRGB(255, 215, 75)
goldLabel.TextScaled = true
goldLabel.Parent = frame

local result = Instance.new("TextLabel")
result.Size = UDim2.new(0.9, 0, 0, 90)
result.Position = UDim2.new(0.05, 0, 0.32, 0)
result.BackgroundColor3 = Color3.fromRGB(35, 40, 55)
result.Text = "Your next adventure awaits..."
result.TextColor3 = Color3.new(1, 1, 1)
result.TextScaled = true
result.Font = Enum.Font.GothamBold
result.Parent = frame

local resultCorner = Instance.new("UICorner")
resultCorner.CornerRadius = UDim.new(0, 12)
resultCorner.Parent = result

local rollButton = Instance.new("TextButton")
rollButton.Size = UDim2.new(0.65, 0, 0, 55)
rollButton.Position = UDim2.new(0.175, 0, 0.75, 0)
rollButton.BackgroundColor3 = Color3.fromRGB(190, 135, 35)
rollButton.TextColor3 = Color3.new(1, 1, 1)
rollButton.Text = "ROLL FRUIT - 500 GOLD"
rollButton.TextScaled = true
rollButton.Font = Enum.Font.GothamBold
rollButton.Parent = frame

local rolling = false

local function updateGold()
    local stats = player:FindFirstChild("leaderstats")
    local gold = stats and stats:FindFirstChild("Gold")
    goldLabel.Text = "💰 Gold: " .. (gold and gold.Value or 0)
end

openButton.MouseButton1Click:Connect(function()
    frame.Visible = not frame.Visible
    updateGold()
end)

closeButton.MouseButton1Click:Connect(function()
    frame.Visible = false
end)

rollButton.MouseButton1Click:Connect(function()
    if rolling then return end

    rolling = true
    rollButton.Text = "ROLLING..."
    result.Text = "🎲 Rolling your fruit..."

    local success, fruitName, rarity = pcall(function()
        return rollFruit:InvokeServer()
    end)

    if success and fruitName then
        result.Text = "🍈 " .. fruitName .. "\n" .. rarity:upper() .. "!"
    elseif success then
        result.Text = tostring(fruitName)
    else
        result.Text = "Something went wrong!"
    end

    updateGold()
    rollButton.Text = "ROLL FRUIT - 500 GOLD"
    rolling = false
end)

task.spawn(function()
    local stats = player:WaitForChild("leaderstats")
    local gold = stats:WaitForChild("Gold")
    gold.Changed:Connect(updateGold)
    updateGold()
end)

print("🏴‍☠️ Pirate Sea Fruit Roll UI Loaded!")

