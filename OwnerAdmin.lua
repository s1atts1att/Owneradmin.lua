-- OwnerAdmin.lua  |  Host this file raw on GitHub/Pastebin
-- Called via: loadstring(game:HttpGet("YOUR_RAW_URL"))()

-- =============================================
--              CONFIGURATION
-- =============================================

local OWNER_NAME          = "YourUsernameHere"          -- << your exact Roblox username

local HIGHLIGHT_COLOR        = Color3.fromRGB(255, 50, 50)
local HIGHLIGHT_FILL_COLOR   = Color3.fromRGB(255, 50, 50)
local HIGHLIGHT_FILL_TRANS   = 0.75
local HIGHLIGHT_OUTLINE_TRANS = 0

local FLY_SPEED = 60

-- =============================================
--              OWNER CHECK
-- =============================================

local Players     = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

if LocalPlayer.Name ~= OWNER_NAME then
    return  -- silently exit for non-owners
end

-- =============================================
--              SERVICES & VARIABLES
-- =============================================

local RunService       = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local camera       = workspace.CurrentCamera
local character    = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
local humanoidRoot = character:WaitForChild("HumanoidRootPart")
local humanoid     = character:WaitForChild("Humanoid")

local flying        = false
local flyConnection = nil
local bodyVelocity  = nil
local bodyGyro      = nil

local activeHighlights = {}

-- =============================================
--              RAYFIELD
-- =============================================

local Rayfield = loadstring(game:HttpGet("https://sirius.menu/rayfield"))()

local Window = Rayfield:CreateWindow({
    Name             = "Owner Panel",
    LoadingTitle     = "Owner Panel",
    LoadingSubtitle  = "Welcome, " .. OWNER_NAME,
    ConfigurationSaving = { Enabled = false },
    Discord          = { Enabled = false },
    KeySystem        = false,
})

-- =============================================
--              FLY
-- =============================================

local function enableFly()
    flying    = true
    character = LocalPlayer.Character
    if not character then return end
    humanoidRoot = character:FindFirstChild("HumanoidRootPart")
    humanoid     = character:FindFirstChild("Humanoid")
    if not humanoidRoot or not humanoid then return end

    humanoid.PlatformStand = true

    bodyVelocity           = Instance.new("BodyVelocity")
    bodyVelocity.Velocity  = Vector3.zero
    bodyVelocity.MaxForce  = Vector3.new(1e5, 1e5, 1e5)
    bodyVelocity.Parent    = humanoidRoot

    bodyGyro            = Instance.new("BodyGyro")
    bodyGyro.MaxTorque  = Vector3.new(1e5, 1e5, 1e5)
    bodyGyro.D          = 50
    bodyGyro.Parent     = humanoidRoot

    flyConnection = RunService.Heartbeat:Connect(function()
        if not flying then return end
        local camCF   = camera.CFrame
        local moveDir = Vector3.zero

        if UserInputService:IsKeyDown(Enum.KeyCode.W)           then moveDir += camCF.LookVector           end
        if UserInputService:IsKeyDown(Enum.KeyCode.S)           then moveDir -= camCF.LookVector           end
        if UserInputService:IsKeyDown(Enum.KeyCode.A)           then moveDir -= camCF.RightVector          end
        if UserInputService:IsKeyDown(Enum.KeyCode.D)           then moveDir += camCF.RightVector          end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space)       then moveDir += Vector3.new(0, 1, 0)       end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then moveDir -= Vector3.new(0, 1, 0)       end

        if moveDir.Magnitude > 0 then moveDir = moveDir.Unit end
        bodyVelocity.Velocity = moveDir * FLY_SPEED
        bodyGyro.CFrame       = camCF
    end)
end

local function disableFly()
    flying = false
    if flyConnection then flyConnection:Disconnect(); flyConnection = nil end
    if bodyVelocity  then bodyVelocity:Destroy();  bodyVelocity  = nil end
    if bodyGyro      then bodyGyro:Destroy();      bodyGyro      = nil end
    character = LocalPlayer.Character
    if character then
        local hum = character:FindFirstChild("Humanoid")
        if hum then hum.PlatformStand = false end
    end
end

LocalPlayer.CharacterAdded:Connect(function(newChar)
    character    = newChar
    humanoidRoot = newChar:WaitForChild("HumanoidRootPart")
    humanoid     = newChar:WaitForChild("Humanoid")
    if flying then task.wait(0.1); enableFly() end
end)

-- =============================================
--              HIGHLIGHTS
-- =============================================

local function highlightPlayer(player)
    if activeHighlights[player] then return end
    local char = player.Character
    if not char then return end

    local hl                  = Instance.new("Highlight")
    hl.FillColor              = HIGHLIGHT_FILL_COLOR
    hl.OutlineColor           = HIGHLIGHT_COLOR
    hl.FillTransparency       = HIGHLIGHT_FILL_TRANS
    hl.OutlineTransparency    = HIGHLIGHT_OUTLINE_TRANS
    hl.Adornee                = char
    hl.Parent                 = char
    activeHighlights[player]  = hl

    player.CharacterAdded:Connect(function(newChar)
        if not activeHighlights[player] then return end
        local newHl               = Instance.new("Highlight")
        newHl.FillColor           = HIGHLIGHT_FILL_COLOR
        newHl.OutlineColor        = HIGHLIGHT_COLOR
        newHl.FillTransparency    = HIGHLIGHT_FILL_TRANS
        newHl.OutlineTransparency = HIGHLIGHT_OUTLINE_TRANS
        newHl.Adornee             = newChar
        newHl.Parent              = newChar
        activeHighlights[player]  = newHl
    end)
end

local function unhighlightPlayer(player)
    local hl = activeHighlights[player]
    if hl then hl:Destroy(); activeHighlights[player] = nil end
end

local function highlightAllPlayers()
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer then highlightPlayer(p) end
    end
end

local function unhighlightAllPlayers()
    for p in pairs(activeHighlights) do unhighlightPlayer(p) end
end

Players.PlayerRemoving:Connect(function(p) activeHighlights[p] = nil end)

-- =============================================
--              RAYFIELD TABS
-- =============================================

-- FLY TAB
local FlyTab = Window:CreateTab("✈  Fly", 4483362458)
FlyTab:CreateSection("Flight Controls")

FlyTab:CreateToggle({
    Name         = "Enable Fly",
    CurrentValue = false,
    Flag         = "FlyToggle",
    Callback     = function(state)
        if state then enableFly() else disableFly() end
    end,
})

FlyTab:CreateSlider({
    Name         = "Fly Speed",
    Range        = {10, 250},
    Increment    = 5,
    Suffix       = " studs/s",
    CurrentValue = FLY_SPEED,
    Flag         = "FlySpeedSlider",
    Callback     = function(v) FLY_SPEED = v end,
})

FlyTab:CreateSection("Controls Reference")
FlyTab:CreateLabel("W / A / S / D  →  Move")
FlyTab:CreateLabel("Space          →  Ascend")
FlyTab:CreateLabel("Left Ctrl      →  Descend")

-- HIGHLIGHT TAB
local HlTab = Window:CreateTab("🎯  Highlights", 4483362458)
HlTab:CreateSection("All Players")

HlTab:CreateButton({
    Name = "Highlight ALL Players",
    Callback = function()
        highlightAllPlayers()
        Rayfield:Notify({ Title = "Highlights", Content = "All players highlighted.", Duration = 3 })
    end,
})

HlTab:CreateButton({
    Name = "Remove ALL Highlights",
    Callback = function()
        unhighlightAllPlayers()
        Rayfield:Notify({ Title = "Highlights", Content = "All highlights removed.", Duration = 3 })
    end,
})

HlTab:CreateSection("Individual Player")

local function getPlayerNames()
    local names = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer then table.insert(names, p.Name) end
    end
    if #names == 0 then table.insert(names, "(No other players)") end
    return names
end

local selectedPlayerName = nil

local playerDropdown = HlTab:CreateDropdown({
    Name          = "Select Player",
    Options       = getPlayerNames(),
    CurrentOption = { "(No other players)" },
    Flag          = "PlayerDropdown",
    Callback      = function(sel) selectedPlayerName = sel[1] end,
})

Players.PlayerAdded:Connect(function()
    task.wait(0.5)
    playerDropdown:Refresh(getPlayerNames(), true)
end)

Players.PlayerRemoving:Connect(function()
    task.wait(0.1)
    playerDropdown:Refresh(getPlayerNames(), true)
end)

HlTab:CreateButton({
    Name = "Highlight Selected",
    Callback = function()
        if not selectedPlayerName then
            Rayfield:Notify({ Title = "Error", Content = "No player selected.", Duration = 3 })
            return
        end
        local target = Players:FindFirstChild(selectedPlayerName)
        if target then
            highlightPlayer(target)
            Rayfield:Notify({ Title = "Highlighted", Content = selectedPlayerName .. " highlighted.", Duration = 3 })
        else
            Rayfield:Notify({ Title = "Error", Content = "Player not found.", Duration = 3 })
        end
    end,
})

HlTab:CreateButton({
    Name = "Remove Highlight",
    Callback = function()
        if not selectedPlayerName then
            Rayfield:Notify({ Title = "Error", Content = "No player selected.", Duration = 3 })
            return
        end
        local target = Players:FindFirstChild(selectedPlayerName)
        if target then
            unhighlightPlayer(target)
            Rayfield:Notify({ Title = "Removed", Content = selectedPlayerName .. " highlight removed.", Duration = 3 })
        else
            Rayfield:Notify({ Title = "Error", Content = "Player not found.", Duration = 3 })
        end
    end,
})

-- SETTINGS TAB
local SettingsTab = Window:CreateTab("⚙  Settings", 4483362458)
SettingsTab:CreateSection("UI")
SettingsTab:CreateButton({
    Name     = "Destroy UI",
    Callback = function() Rayfield:Destroy() end,
})
