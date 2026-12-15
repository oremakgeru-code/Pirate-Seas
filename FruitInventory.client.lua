
-- PIRATE SEA
-- FruitInventory.client.lua

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer

local getInventory = ReplicatedStorage:WaitForChild("GetFruitInventory")
local equipFruit = ReplicatedStorage:WaitForChild("EquipFruit")
local unequipFruit = ReplicatedStorage:WaitForChild("UnequipFruit")

local gui = Instance.new("ScreenGui")
gui.Name = "FruitInventoryGui"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local openButton = Instance.new("TextButton")
openButton.Size = UDim2.new(0, 150, 0, 45)
openButton.Position = UDim2.new(0, 15, 0.5, 85)
openButton.Text = "🎒 FRUITS"
openButton.TextScaled = true
openButton.BackgroundColor3 = Color3.fromRGB(35, 75, 120)
openButton.TextColor3 = Color3.new(1, 1, 1)
openButton.Parent = gui

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0.8, 0, 0.7, 0)
frame.Position = UDim2.new(0.1, 0, 0.15, 0)
frame.BackgroundColor3 = Color3.fromRGB(20, 23, 35)
frame.Visible = false
frame.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 15)
corner.Parent = frame

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -55, 0, 50)
title.Position = UDim2.new(0, 10, 0, 5)
title.BackgroundTransparency = 1
title.Text = "🎒 FRUIT INVENTORY"
title.TextColor3 = Color3.fromRGB(255, 205, 75)
title.TextScaled = true
title.Font = Enum.Font.GothamBold
title.Parent = frame

local closeButton = Instance.new("TextButton")
closeButton.Size = UDim2.new(0, 40, 0, 40)
closeButton.Position = UDim2.new(1, -45, 0, 5)
closeButton.Text = "X"
closeButton.TextScaled = true
closeButton.BackgroundColor3 = Color3.fromRGB(150, 40, 40)
closeButton.TextColor3 = Color3.new(1, 1, 1)
closeButton.Parent = frame

local equippedLabel = Instance.new("TextLabel")
equippedLabel.Size = UDim2.new(1, -20, 0, 35)
equippedLabel.Position = UDim2.new(0, 10, 0, 55)
equippedLabel.BackgroundTransparency = 1
equippedLabel.TextColor3 = Color3.fromRGB(100, 220, 150)
equippedLabel.TextScaled = true
equippedLabel.Parent = frame

local list = Instance.new("ScrollingFrame")
list.Size = UDim2.new(1, -20, 1, -145)
list.Position = UDim2.new(0, 10, 0, 100)
list.BackgroundTransparency = 1
list.BorderSizePixel = 0
list.ScrollBarThickness = 6
list.CanvasSize = UDim2.new(0, 0, 0, 0)
list.Parent = frame

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 8)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = list

local unequipButton = Instance.new("TextButton")
unequipButton.Size = UDim2.new(0.65, 0, 0, 40)
unequipButton.Position = UDim2.new(0.175, 0, 1, -45)
unequipButton.Text = "UNEQUIP FRUIT"
unequipButton.TextScaled = true
unequipButton.BackgroundColor3 = Color3.fromRGB(145, 55, 55)
unequipButton.TextColor3 = Color3.new(1, 1, 1)
unequipButton.Parent = frame

local function getEquipped()
    local equipped = player:FindFirstChild("EquippedFruit")
    return equipped and equipped.Value or ""
end

local function refresh()
    equippedLabel.Text = "Equipped: " ..
        (getEquipped() ~= "" and getEquipped() or "None")

    for _, child in ipairs(list:GetChildren()) do
        if child:IsA("Frame") then
            child:Destroy()
        end
    end

    local success, fruits = pcall(function()
        return getInventory:InvokeServer()
    end)

    if not success or type(fruits) ~= "table" then
        equippedLabel.Text = "Unable to load inventory"
        return
    end

    for index, fruit in ipairs(fruits) do
        local card = Instance.new("Frame")
        card.Size = UDim2.new(1, -10, 0, 65)
        card.BackgroundColor3 = Color3.fromRGB(35, 40, 55)
        card.LayoutOrder = index
        card.Parent = list

        local nameLabel = Instance.new("TextLabel")
        nameLabel.Size = UDim2.new(0.55, 0, 1, 0)
        nameLabel.BackgroundTransparency = 1
        nameLabel.Text = "🍈 " .. fruit.Name ..
            "\n" .. fruit.Rarity
        nameLabel.TextColor3 = Color3.new(1, 1, 1)
        nameLabel.TextScaled = true
        nameLabel.Parent = card

        local equipButton = Instance.new("TextButton")
        equipButton.Size = UDim2.new(0.38, 0, 0.75, 0)
        equipButton.Position = UDim2.new(0.6, 0, 0.125, 0)
        equipButton.Text = "EQUIP"
        equipButton.TextScaled = true
        equipButton.BackgroundColor3 = Color3.fromRGB(35, 140, 85)
        equipButton.TextColor3 = Color3.new(1, 1, 1)
        equipButton.Parent = card

        if getEquipped() == fruit.Name then
            equipButton.Text = "EQUIPPED"
        end

        equipButton.MouseButton1Click:Connect(function()
            local ok, message = equipFruit:InvokeServer(fruit.Name)
            print(message)
            refresh()
        end)
    end

    list.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 10)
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

unequipButton.MouseButton1Click:Connect(function()
    local success, message = unequipFruit:InvokeServer()
    print(message)
    refresh()
end)

print("Pirate Sea Fruit Inventory UI Loaded!")

