
-- PIRATE SEA
-- FruitRoll.client.lua

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local rollFruit = ReplicatedStorage:WaitForChild("RollFruit")

local gui = Instance.new("ScreenGui")
gui.Name = "FruitRollGui"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local openButton = Instance.new("TextButton")
openButton.Size = UDim2.new(0, 140, 0, 45)
openButton.Position = UDim2.new(0, 15, 0.5, 35)
openButton.Text = "FRUIT ROLL"
openButton.TextScaled = true
openButton.Parent = gui

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0.8, 0, 0.6, 0)
frame.Position = UDim2.new(0.1, 0, 0.2, 0)
frame.BackgroundColor3 = Color3.fromRGB(20, 23, 35)
frame.Visible = false
frame.Parent = gui

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 50)
title.BackgroundTransparency = 1
title.Text = "PIRATE SEA FRUIT DEALER"
title.TextColor3 = Color3.fromRGB(255, 205, 75)
title.TextScaled = true
title.Parent = frame

local goldLabel = Instance.new("TextLabel")
goldLabel.Size = UDim2.new(1, 0, 0, 35)
goldLabel.Position = UDim2.new(0, 0, 0, 55)
goldLabel.BackgroundTransparency = 1
goldLabel.TextColor3 = Color3.fromRGB(255, 215, 75)
goldLabel.TextScaled = true
goldLabel.Parent = frame

local result = Instance.new("TextLabel")
result.Size = UDim2.new(0.9, 0, 0, 100)
result.Position = UDim2.new(0.05, 0, 0.32, 0)
result.BackgroundColor3 = Color3.fromRGB(35, 40, 55)
result.Text = "Ready to roll?"
result.TextColor3 = Color3.new(1, 1, 1)
result.TextScaled = true
result.Parent = frame

local rollButton = Instance.new("TextButton")
rollButton.Size = UDim2.new(0.7, 0, 0, 55)
rollButton.Position = UDim2.new(0.15, 0, 0.78, 0)
rollButton.BackgroundColor3 = Color3.fromRGB(190, 135, 35)
rollButton.TextColor3 = Color3.new(1, 1, 1)
rollButton.Text = "ROLL - 500 GOLD"
rollButton.TextScaled = true
rollButton.Parent = frame

local closeButton = Instance.new("TextButton")
closeButton.Size = UDim2.new(0, 40, 0, 40)
closeButton.Position = UDim2.new(1, -45, 0, 5)
closeButton.Text = "X"
closeButton.Parent = frame

local rolling = false

local function updateGold()
    local stats = player:FindFirstChild("leaderstats")
    local gold = stats and stats:FindFirstChild("Gold")

    goldLabel.Text = "Gold: " .. (gold and gold.Value or 0)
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
    result.Text = "Your fruit is being selected..."

    local callOK, success, fruitName, rarity = pcall(function()
        return rollFruit:InvokeServer()
    end)

    if not callOK then
        result.Text = "Connection error. Try again!"
    elseif success then
        result.Text = "YOU GOT:\n" ..
            tostring(fruitName) .. "\n" ..
            tostring(rarity):upper() .. "!"
    else
        result.Text = tostring(fruitName)
    end

    updateGold()

    rollButton.Text = "ROLL - 500 GOLD"
    rolling = false
end)

task.spawn(function()
    local stats = player:WaitForChild("leaderstats")
    local gold = stats:WaitForChild("Gold")
    gold.Changed:Connect(updateGold)
    updateGold()
end)

print("Pirate Sea Fruit Roll UI Fixed!")
