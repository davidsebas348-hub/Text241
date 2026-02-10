-- ===== TOGGLE =====
if _G.AUTO_F_BLOCK then
    _G.AUTO_F_BLOCK = false
    print("AUTO F BLOCK: OFF")
    return
end

_G.AUTO_F_BLOCK = true
print("AUTO F BLOCK: ON")

-- ===============================
-- TU SCRIPT ORIGINAL (NO TOCADO)
-- ===============================

if not game:IsLoaded() then game.Loaded:Wait() end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local VirtualInputManager = game:GetService("VirtualInputManager")

local LocalPlayer = Players.LocalPlayer
local MAX_DISTANCE = 15
local TIMEOUT = 1.5
local LOOK_DOT = 0.5

local FPressed = false
local lastAnimTime = 0

-- ================== BLOCK ==================
local function pressF()
    if not FPressed then
        FPressed = true
        VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.F, false, game)
    end
end

local function releaseF()
    if FPressed then
        FPressed = false
        VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.F, false, game)
    end
end

-- ============ ENEMIGO MIRÁNDOTE ============
local function enemyIsLookingAtMe(myHRP, enemyHRP)
    local dirToMe = (myHRP.Position - enemyHRP.Position).Unit
    local dot = enemyHRP.CFrame.LookVector:Dot(dirToMe)
    return dot >= LOOK_DOT
end

-- ============ SETS DE ANIMACIONES ============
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
local LAST_ANIM = {}

for _, set in ipairs(SETS) do
    for _, id in ipairs(set) do
        ANY_ANIM[id] = true
    end
    LAST_ANIM[set[#set]] = true
end

-- ============ LOOP ============
RunService.Heartbeat:Connect(function()
    if not _G.AUTO_F_BLOCK then return end

    local myChar = LocalPlayer.Character
    local myHRP = myChar and myChar:FindFirstChild("HumanoidRootPart")
    if not myHRP then return end

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            local char = plr.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            local hrp = char and char:FindFirstChild("HumanoidRootPart")

            if hum and hrp then
                local dist = (hrp.Position - myHRP.Position).Magnitude
                if dist <= MAX_DISTANCE and enemyIsLookingAtMe(myHRP, hrp) then
                    for _, track in ipairs(hum:GetPlayingAnimationTracks()) do
                        local animId = track.Animation.AnimationId

                        if ANY_ANIM[animId] then
                            pressF()
                            lastAnimTime = tick()
                        end

                        if LAST_ANIM[animId] then
                            lastAnimTime = tick()
                            task.delay(track.Length, function()
                                releaseF()
                            end)
                        end
                    end
                end
            end
        end
    end

    if FPressed and (tick() - lastAnimTime) > TIMEOUT then
        releaseF()
    end
end)
