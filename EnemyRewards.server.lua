
-- PIRATE SEA
-- ENEMY REWARD SYSTEM

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local DEFAULT_XP = 25
local DEFAULT_GOLD = 50

local function setupEnemy(model)

    if not model:IsA("Model") then
        return
    end

    if Players:GetPlayerFromCharacter(model) then
        return
    end

    local humanoid = model:FindFirstChildOfClass("Humanoid")

    if not humanoid or model:GetAttribute("RewardsConnected") then
        return
    end

    model:SetAttribute("RewardsConnected", true)

    local rewarded = false

    humanoid.Died:Connect(function()

        if rewarded then
            return
        end

        rewarded = true

        local creator = humanoid:FindFirstChild("creator")

        if not creator or not creator.Value then
            return
        end

        local player = creator.Value

        if not player:IsA("Player") or not player.Parent then
            return
        end

        local leaderstats = player:FindFirstChild("leaderstats")

        if not leaderstats then
            return
        end

        local gold = leaderstats:FindFirstChild("Gold")
        local xp = player:FindFirstChild("XP")

        if gold and xp then

            local rewardXP = model:GetAttribute("RewardXP") or DEFAULT_XP
            local rewardGold = model:GetAttribute("RewardGold") or DEFAULT_GOLD

            xp.Value += rewardXP
            gold.Value += rewardGold

            print(player.Name .. " earned " ..
                rewardXP .. " XP and " ..
                rewardGold .. " Gold!")
        end
    end)
end

-- Find existing enemies
for _, object in ipairs(Workspace:GetDescendants()) do
    if object:IsA("Model") then
        setupEnemy(object)
    end
end

-- Detect new enemies
Workspace.DescendantAdded:Connect(function(object)

    if object:IsA("Humanoid") then
        local model = object.Parent

        if model and model:IsA("Model") then
            setupEnemy(model)
        end
    end
end)

print("Pirate Sea Enemy Rewards loaded!")

