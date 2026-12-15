
-- PIRATE SEA
-- MULTIPLATFORM COMBAT CONTROLS

local CAS = game:GetService("ContextActionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local attackEvent = ReplicatedStorage:WaitForChild("AttackEvent")

local function attack(actionName, inputState)
    if inputState ~= Enum.UserInputState.Begin then
        return
    end

    attackEvent:FireServer()
end

CAS:BindAction(
    "PirateSeaAttack",
    attack,
    true,
    Enum.UserInputType.MouseButton1,
    Enum.KeyCode.ButtonR2
)

CAS:SetTitle("PirateSeaAttack", "ATTACK")
CAS:SetPosition(
    "PirateSeaAttack",
    UDim2.new(0.8, 0, 0.65, 0)
)

print("Pirate Sea controls loaded!")

