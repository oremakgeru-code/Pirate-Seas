-- PIRATE SEA - FRUIT ABILITIES
-- ServerScriptService

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Debris = game:GetService("Debris")

local useAbility = ReplicatedStorage:WaitForChild("UseFruitAbility")

local COOLDOWN = 5
local RANGE = 18
local DAMAGE = 20

local cooldowns = {}

local abilities = {
    Flame = Color3.fromRGB(255, 85, 20),
    Smoke = Color3.fromRGB(150, 150, 150),
    Light = Color3.fromRGB(255, 255, 120),
    Magma = Color3.fromRGB(255, 70, 0),
    Dragon = Color3.fromRGB(180, 40, 255)
}

useAbility.OnServerEvent:Connect(function(player)
    local equipped = player:FindFirstChild("EquippedFruit")

    if not equipped or not abilities[equipped.Value] then
        return
    end

    local now = os.clock()
    local lastUse = cooldowns[player.UserId] or 0

    if now - lastUse < COOLDOWN then
        return
    end

    cooldowns[player.UserId] = now

    local character = player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")

    if not root then
        return
    end

    local color = abilities[equipped.Value]

    local effect = Instance.new("Part")
    effect.Shape = Enum.PartType.Ball
    effect.Size = Vector3.new(2, 2, 2)
    effect.Material = Enum.Material.Neon
    effect.Color = color
    effect.Anchored = true
    effect.CanCollide = false
    effect.CFrame = root.CFrame * CFrame.new(0, 0, -5)
    effect.Parent = workspace

    Debris:AddItem(effect, 1)

    local hitParts = workspace:GetPartBoundsInRadius(
        root.Position,
        RANGE
    )

    local hitHumanoids = {}

    for _, part in ipairs(hitParts) do
        local model = part:FindFirstAncestorOfClass("Model")
        local humanoid = model and model:FindFirstChildOfClass("Humanoid")

        if humanoid and model ~= character and not hitHumanoids[humanoid] then
            hitHumanoids[humanoid] = true
            humanoid:TakeDamage(DAMAGE)
        end
    end
end)

game.Players.PlayerRemoving:Connect(function(player)
    cooldowns[player.UserId] = nil
end)
