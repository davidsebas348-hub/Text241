-- ===== TOGGLE =====
if getgenv().AUTO_F_BLOCK then
    getgenv().AUTO_F_BLOCK = false

    local player = game:GetService("Players").LocalPlayer
    local char = player.Character
    local communicate = char and char:FindFirstChild("Communicate")

    if communicate then
        communicate:FireServer({
            Goal = "KeyRelease",
            Key = Enum.KeyCode.F
        })
    end

    print("AUTO F BLOCK: OFF")
    return
end

getgenv().AUTO_F_BLOCK = true
print("AUTO F BLOCK: ON")

if not game:IsLoaded() then
    game.Loaded:Wait()
end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer

-- Si no pusiste una distancia antes, usa 15
if getgenv().AUTO_F_DISTANCE == nil then
    getgenv().AUTO_F_DISTANCE = 15
end

local LOOK_DOT = 0.5
local FPressed = false

-- =========================================
-- REMOTE F
-- =========================================

local function getCommunicate()
    local char = LocalPlayer.Character
    return char and char:FindFirstChild("Communicate")
end

local function pressF()
    if FPressed then
        return
    end

    local communicate = getCommunicate()

    if not communicate then
        return
    end

    FPressed = true

    communicate:FireServer({
        Goal = "KeyPress",
        Key = Enum.KeyCode.F
    })
end

local function releaseF()
    if not FPressed then
        return
    end

    FPressed = false

    local communicate = getCommunicate()

    if communicate then
        communicate:FireServer({
            Goal = "KeyRelease",
            Key = Enum.KeyCode.F
        })
    end
end

-- =========================================
-- MIRANDO AL JUGADOR
-- =========================================

local function enemyIsLookingAtMe(myHRP, enemyHRP)
    local direction = myHRP.Position - enemyHRP.Position

    if direction.Magnitude == 0 then
        return true
    end

    local dirToMe = direction.Unit
    local dot = enemyHRP.CFrame.LookVector:Dot(dirToMe)

    return dot >= LOOK_DOT
end

-- =========================================
-- ANIMACIONES DE RESPALDO
-- =========================================

local SETS = {
    {
        "rbxassetid://10469493270",
        "rbxassetid://10469630950",
        "rbxassetid://10469639222",
        "rbxassetid://10469643643",
    },

    {
        "rbxassetid://13532562418",
        "rbxassetid://13532600125",
        "rbxassetid://13532604085",
        "rbxassetid://13294471966",
    },

    {
        "rbxassetid://13532562418",
        "rbxassetid://13532600125",
        "rbxassetid://13294471966",
        "rbxassetid://13532604085",
    },

    {
        "rbxassetid://13491635433",
        "rbxassetid://13296577783",
        "rbxassetid://13295919399",
        "rbxassetid://13295936866",
    },

    {
        "rbxassetid://13370310513",
        "rbxassetid://13390230973",
        "rbxassetid://13378751717",
        "rbxassetid://13378708199",
    },

    {
        "rbxassetid://14004222985",
        "rbxassetid://13997092940",
        "rbxassetid://14001963401",
        "rbxassetid://14136436157",
    },

    {
        "rbxassetid://15259161390",
        "rbxassetid://15240216931",
        "rbxassetid://15240176873",
        "rbxassetid://15162694192",
        "rbxassetid://15271263467",
    },

    {
        "rbxassetid://16515503507",
        "rbxassetid://16515520431",
        "rbxassetid://16515448089",
        "rbxassetid://16552234590",
    },

    {
        "rbxassetid://17889458563",
        "rbxassetid://17889461810",
        "rbxassetid://17889471098",
        "rbxassetid://17889290569",
    },
}

local ANY_ANIM = {}

for _, set in ipairs(SETS) do
    for _, id in ipairs(set) do
        ANY_ANIM[id] = true
    end
end

local function hasBackupAnimation(humanoid)
    if not humanoid then
        return false
    end

    for _, track in ipairs(humanoid:GetPlayingAnimationTracks()) do
        local animation = track.Animation

        if animation and ANY_ANIM[animation.AnimationId] then
            return true
        end
    end

    return false
end

-- =========================================
-- M1ing ACCESSORY
-- =========================================

local function hasM1ing(enemyChar)
    local m1ing = enemyChar:FindFirstChild("M1ing")

    return m1ing and m1ing:IsA("Accessory")
end

-- =========================================
-- LOOP
-- =========================================

local connection

connection = RunService.Heartbeat:Connect(function()

    if not getgenv().AUTO_F_BLOCK then
        if connection then
            connection:Disconnect()
        end

        releaseF()
        return
    end

    local myChar = LocalPlayer.Character
    local myHRP = myChar and myChar:FindFirstChild("HumanoidRootPart")

    if not myHRP then
        releaseF()
        return
    end

    local Live = workspace:FindFirstChild("Live")

    if not Live then
        releaseF()
        return
    end

    local shouldBlock = false

    -- Lee la distancia ACTUAL cada frame
    local maxDistance = tonumber(getgenv().AUTO_F_DISTANCE) or 15

    for _, enemyChar in ipairs(Live:GetChildren()) do

        if enemyChar ~= myChar then

            local enemyHRP =
                enemyChar:FindFirstChild("HumanoidRootPart")

            local enemyHum =
                enemyChar:FindFirstChildOfClass("Humanoid")

            if enemyHRP
            and enemyHum
            and enemyHum.Health > 0 then

                local distance =
                    (enemyHRP.Position - myHRP.Position).Magnitude

                if distance <= maxDistance then

                    if enemyIsLookingAtMe(myHRP, enemyHRP) then

                        -- =================================
                        -- PRIORIDAD 1: ACCESSORY M1ing
                        -- =================================

                        if hasM1ing(enemyChar) then

                            shouldBlock = true

                        else

                            -- =================================
                            -- PRIORIDAD 2: ANIMACIONES
                            -- Solo si NO existe M1ing
                            -- =================================

                            if hasBackupAnimation(enemyHum) then
                                shouldBlock = true
                            end
                        end
                    end
                end
            end
        end
    end

    -- =========================================
    -- BLOCK / RELEASE
    -- =========================================

    if shouldBlock then
        pressF()
    else
        releaseF()
    end
end)

print("AUTO F BLOCK | DISTANCE:", getgenv().AUTO_F_DISTANCE)
