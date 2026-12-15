-- PIRATE SEA - MOBILE FRUIT ABILITY BUTTON

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local player = Players.LocalPlayer
local useAbility = ReplicatedStorage:WaitForChild("UseFruitAbility")

local gui = Instance.new("ScreenGui")
gui.Name = "FruitAbilityUI"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local button = Instance.new("TextButton")
button.Name = "AbilityButton"
button.Size = UDim2.new(0, 145, 0, 55)
button.Position = UDim2.new(1, -165, 1, -120)
button.BackgroundColor3 = Color3.fromRGB(255, 115, 25)
button.TextColor3 = Color3.new(1, 1, 1)
button.Text = "USE ABILITY"
button.TextScaled = true
button.Parent = gui

local cooldown = 5
local ready = true

button.MouseButton1Click:Connect(function()
    if not ready then
        return
    end

    ready = false
    button.Text = "COOLDOWN..."
    button.BackgroundColor3 = Color3.fromRGB(90, 90, 90)

    useAbility:FireServer()

    for i = cooldown, 1, -1 do
        button.Text = "READY IN " .. i
        task.wait(1)
    end

    button.Text = "USE ABILITY"
    button.BackgroundColor3 = Color3.fromRGB(255, 115, 25)
    ready = true
end)
