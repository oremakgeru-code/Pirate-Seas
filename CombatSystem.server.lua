
-- PIRATE SEA
-- SERVER COMBAT SYSTEM

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local attackEvent = ReplicatedStorage:FindFirstChild("AttackEvent")

if not attackEvent then
    attackEvent = Instance.new("RemoteEvent")
    attackEvent.Name = "AttackEvent"
    attackEvent.Parent = ReplicatedStorage
end

local DAMAGE = 20
local RANGE = 12
local COOLDOWN = 0.6

local lastAttack = {}

attackEvent.OnServerEvent:Connect(function(player)

    local now = os.clock()

    if lastAttack[player] and
        now - lastAttack[player] < COOLDOWN then
        return
    end

    lastAttack[player] = now

    local character = player.Character
    if not character then return end

    local root = character:FindFirstChild("HumanoidRootPart")
    if not root then return end

    local tool = character:FindFirstChildOfClass("Tool")
    if not tool then return end

    local closestEnemy = nil
    local closestDistance = RANGE

    for _, model in ipairs(workspace:GetDescendants()) do

        if model:IsA("Model") and model ~= character then

            local humanoid = model:FindFirstChildOfClass("Humanoid")
            local enemyRoot = model:FindFirstChild("HumanoidRootPart")

            if humanoid and enemyRoot and
                humanoid.Health > 0 and
                not Players:GetPlayerFromCharacter(model) then

                local distance =
                    (root.Position - enemyRoot.Position).Magnitude

                if distance < closestDistance then
                    closestDistance = distance
                    closestEnemy = humanoid
                end
            end
        end
    end

    if closestEnemy then

        local creator = closestEnemy:FindFirstChild("creator")

        if not creator then
            creator = Instance.new("ObjectValue")
            creator.Name = "creator"
            creator.Parent = closestEnemy
        end

        creator.Value = player

        closestEnemy:TakeDamage(DAMAGE)
    end
end)

Players.PlayerRemoving:Connect(function(player)
    lastAttack[player] = nil
end)

print("Pirate Sea Combat System Loaded!")

