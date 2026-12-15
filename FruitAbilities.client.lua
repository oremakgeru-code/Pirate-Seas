
-- PIRATE SEA
-- FruitAbilities.client.lua

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local abilityEvent = ReplicatedStorage:WaitForChild("UseFruitAbility")

local gui = Instance.new("ScreenGui")
gui.Name = "FruitAbilitiesGui"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

-- Ability button
local abilityButton = Instance.new("TextButton")
abilityButton.Name = "AbilityButton"
abilityButton.Size = UDim2.new(0, 145, 0, 60)
abilityButton.Position = UDim2.new(1, -165, 1, -115)
abilityButton.BackgroundColor3 = Color3.fromRGB(160, 65, 35)
abilityButton.TextColor3 = Color3.new(1, 1, 1)
abilityButton.Text = "🔥 ABILITY"
abilityButton.TextScaled = true
abilityButton.Font = Enum.Font.GothamBold
abilityButton.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 15)
corner.Parent = abilityButton

local equipped = player:WaitForChild("EquippedFruit")

local function updateButton()
    if equipped.Value == "" then
        abilityButton.Text = "NO FRUIT"
        abilityButton.BackgroundColor3 = Color3.fromRGB(75, 75, 75)
    else
        abilityButton.Text = "⚡ " .. equipped.Value
        abilityButton.BackgroundColor3 = Color3.fromRGB(160, 65, 35)
    end
end

equipped.Changed:Connect(updateButton)
updateButton()

local coolingDown = false

abilityButton.MouseButton1Click:Connect(function()
    if coolingDown or equipped.Value == "" then
        return
    end

    coolingDown = true
    abilityButton.Text = "RECHARGING..."

    abilityEvent:FireServer()

    for seconds = 5, 1, -1 do
        task.wait(1)

        if equipped.Value == "" then
            break
        end

        abilityButton.Text = "COOLDOWN " .. seconds
    end

    updateButton()
    coolingDown = false
end)

print("Pirate Sea Mobile Ability Button Loaded!")

