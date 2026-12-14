
-- PIRATE SEA
-- XP AND LEVEL SYSTEM
-- Maximum level: 1000

local Players = game:GetService("Players")

local MAX_LEVEL = 1000

local function getRequiredXP(level)
    return math.floor(100 + (level ^ 1.35) * 25)
end

Players.PlayerAdded:Connect(function(player)

    local leaderstats = player:WaitForChild("leaderstats")
    local level = leaderstats:WaitForChild("Level")

    local xp = Instance.new("IntValue")
    xp.Name = "XP"
    xp.Value = 0
    xp.Parent = player

    local function updateLevel()
        while level.Value < MAX_LEVEL do

            local requiredXP = getRequiredXP(level.Value)

            if xp.Value < requiredXP then
                break
            end

            xp.Value -= requiredXP
            level.Value += 1

            print(player.Name .. " reached level " .. level.Value)
        end

        if level.Value >= MAX_LEVEL then
            xp.Value = 0
        end

        player:SetAttribute(
            "XPToNextLevel",
            level.Value < MAX_LEVEL and getRequiredXP(level.Value) or 0
        )
    end

    xp.Changed:Connect(updateLevel)
    updateLevel()

end)

