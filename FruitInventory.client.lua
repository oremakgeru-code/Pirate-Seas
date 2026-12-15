-- PIRATE SEA - FRUIT INVENTORY UI

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local player = game.Players.LocalPlayer

local getInventory = ReplicatedStorage:WaitForChild("GetFruitInventory")
local equipFruit = ReplicatedStorage:WaitForChild("EquipFruit")
local unequipFruit = ReplicatedStorage:WaitForChild("UnequipFruit")

local gui = Instance.new("ScreenGui")
gui.Name = "FruitInventoryUI"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local openButton = Instance.new("TextButton")
openButton.Size = UDim2.new(0, 150, 0, 45)
openButton.Position = UDim2.new(0, 15, 0, 150)
openButton.Text = "FRUITS"
openButton.TextScaled = true
openButton.Parent = gui

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0.85, 0, 0.65, 0)
frame.Position = UDim2.new(0.075, 0, 0.18, 0)
frame.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
frame.Visible = false
frame.Parent = gui

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 45)
title.Text = "FRUIT INVENTORY"
title.TextScaled = true
title.BackgroundTransparency = 1
title.TextColor3 = Color3.new(1, 1, 1)
title.Parent = frame

local closeButton = Instance.new("TextButton")
closeButton.Size = UDim2.new(0, 45, 0, 40)
closeButton.Position = UDim2.new(1, -50, 0, 3)
closeButton.Text = "X"
closeButton.Parent = frame

local unequipButton = Instance.new("TextButton")
unequipButton.Size = UDim2.new(0, 130, 0, 38)
unequipButton.Position = UDim2.new(0, 10, 0, 48)
unequipButton.Text = "UNEQUIP"
unequipButton.Parent = frame

local refreshButton = Instance.new("TextButton")
refreshButton.Size = UDim2.new(0, 130, 0, 38)
refreshButton.Position = UDim2.new(0, 150, 0, 48)
refreshButton.Text = "REFRESH"
refreshButton.Parent = frame

local list = Instance.new("ScrollingFrame")
list.Size = UDim2.new(1, -20, 1, -105)
list.Position = UDim2.new(0, 10, 0, 95)
list.BackgroundTransparency = 1
list.ScrollBarThickness = 8
list.Parent = frame

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 8)
layout.Parent = list

local function refreshInventory()
    for _, child in ipairs(list:GetChildren()) do
        if child:IsA("Frame") then
            child:Destroy()
        end
    end

    local success, fruits = pcall(function()
        return getInventory:InvokeServer()
    end)

    if not success or type(fruits) ~= "table" then
        return
    end

    for _, fruit in ipairs(fruits) do
        local item = Instance.new("Frame")
        item.Size = UDim2.new(1, -10, 0, 65)
        item.BackgroundColor3 = Color3.fromRGB(40, 40, 55)
        item.Parent = list

        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(0.55, 0, 1, 0)
        label.BackgroundTransparency = 1
        label.Text = fruit.Name .. " - " .. fruit.Rarity
        label.TextScaled = true
        label.TextColor3 = Color3.new(1, 1, 1)
        label.Parent = item

        local equipButton = Instance.new("TextButton")
        equipButton.Size = UDim2.new(0.4, 0, 0.8, 0)
        equipButton.Position = UDim2.new(0.58, 0, 0.1, 0)
        equipButton.Text = "EQUIP"
        equipButton.TextScaled = true
        equipButton.Parent = item

        equipButton.MouseButton1Click:Connect(function()
            local ok, equipped, message = pcall(function()
                return equipFruit:InvokeServer(fruit.Id)
            end)

            if ok and equipped then
                equipButton.Text = "EQUIPPED"
            else
                equipButton.Text = "ERROR"
            end
        end)
    end

    task.wait()
    list.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 10)
end

openButton.MouseButton1Click:Connect(function()
    frame.Visible = not frame.Visible

    if frame.Visible then
        refreshInventory()
    end
end)

closeButton.MouseButton1Click:Connect(function()
    frame.Visible = false
end)

refreshButton.MouseButton1Click:Connect(refreshInventory)

unequipButton.MouseButton1Click:Connect(function()
    local ok, success = pcall(function()
        return unequipFruit:InvokeServer()
    end)

    unequipButton.Text = (ok and success) and "UNEQUIPPED!" or "ERROR"
end)
