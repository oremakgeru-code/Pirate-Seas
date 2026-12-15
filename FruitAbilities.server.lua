
-- PIRATE SEA
-- FruitAbilities.server.lua

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Debris = game:GetService("Debris")

local abilityEvent = ReplicatedStorage:FindFirstChild("UseFruitAbility")

if not abilityEvent then
    abilityEvent = Instance.new("RemoteEvent")
    abilityEvent.Name = "UseFruitAbility"
    abilityEvent.Parent = ReplicatedStorage
end

local cooldowns = {}
local COOLDOWN = 5
local DAMAGE = 20
local RANGE = 18

local abilities = {
    Flame = {
        Color = Color3.fromRGB(255, 85, 20),
        Name = "Flame Burst"
    },

    Smoke = {
        Color = Color3.fromRGB(150, 150, 150),
        Name = "Smoke Wave"
    },

    Light = {
        Color = Color3.fromRGB(255, 255, 100),
        Name = "Light Burst"
    },

    Magma = {
        Color = Color3.fromRGB(255, 65, 0),
        Name = "Magma Burst"
    },

    Dragon = {
        Color = Color3.fromRGB(170, 40, 255),
        Name = "Dragon Aura"
    }
}

local function createEffect(position, color)
    local effect = Instance.new("Part")

    effect.Shape = Enum.PartType.Ball
    effect.Size = Vector3.new(2, 2, 2)
    effect.Position = position
    effect.Anchored = true
    effect.CanCollide = false
    effect.Material = Enum.Material.Neon
    effect.Color = color
    effect.Transparency = 0.2
    effect.Parent = workspace

    local tween = game:GetService("TweenService"):Create(
        effect,
        TweenInfo.new(0.6),
        {
            Size = Vector3.new(RANGE * 2, RANGE * 2, RANGE * 2),
            Transparency = 1
        }
    )

    tween:Play()
    Debris:AddItem(effect, 0.8)
end

abilityEvent.OnServerEvent:Connect(function(player)
    local now = os.clock()

    if cooldowns[player] and now - cooldowns[player] < COOLDOWN then
        return
    end

    local equipped = player:FindFirstChild("EquippedFruit")

    if not equipped then return end

    local ability = abilities[equipped.Value]

    if not ability then return end

    local character = player.Character
    if not character then return end

    local root = character:FindFirstChild("HumanoidRootPart")
    local humanoid = character:FindFirstChildOfClass("Humanoid")

    if not root or not humanoid or humanoid.Health <= 0 then
        return
    end

    cooldowns[player] = now

    local position = root.Position + root.CFrame.LookVector * 5

    createEffect(position, ability.Color)

    -- Damage nearby game characters
    for _, target in ipairs(workspace:GetDescendants()) do
        if target:IsA("Humanoid")
            and target.Health > 0
            and target.Parent ~= character then

            local targetRoot =
                target.Parent:FindFirstChild("HumanoidRootPart")

            if targetRoot then
                local distance = (targetRoot.Position - position).Magnitude

                if distance <= RANGE then
                    target:TakeDamage(DAMAGE)
                end
            end
        end
    end

    print(player.Name .. " used " .. ability.Name)
end)

Players.PlayerRemoving:Connect(function(player)
    cooldowns[player] = nil
end)

print("🏴‍☠️ Pirate Sea Fruit Abilities Loaded!")

