-- Blox Fruit Auto Farming Script
-- This script provides comprehensive auto farming features for Blox Fruit game on Roblox
-- Use with a Lua executor like Synapse X or Krnl

local player = game.Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoidRootPart = character:WaitForChild("HumanoidRootPart")
local humanoid = character:WaitForChild("Humanoid")

-- Services
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local VirtualUser = game:GetService("VirtualUser")

-- Remotes
local Remotes = ReplicatedStorage.Remotes
local CommF = Remotes.CommF_
local CommE = Remotes.CommE

-- Variables
local AutoFarm = false
local AutoQuest = false
local AutoCollect = false
local TeleportIsland = false
local TargetIsland = "Starter Island"
local MobTarget = "Bandit"
local QuestNPC = "Bandit Quest Giver"

-- Anti AFK
player.Idled:Connect(function()
    VirtualUser:CaptureController()
    VirtualUser:ClickButton2(Vector2.new())
end)

-- Function to teleport to position
local function TeleportTo(pos)
    humanoidRootPart.CFrame = CFrame.new(pos)
end

-- Function to get nearest mob
local function GetNearestMob()
    local nearestMob = nil
    local minDistance = math.huge
    for _, mob in pairs(Workspace.Enemies:GetChildren()) do
        if mob.Name == MobTarget and mob:FindFirstChild("Humanoid") and mob.Humanoid.Health > 0 then
            local distance = (mob.HumanoidRootPart.Position - humanoidRootPart.Position).Magnitude
            if distance < minDistance then
                minDistance = distance
                nearestMob = mob
            end
        end
    end
    return nearestMob
end

-- Auto Farm function
local function AutoFarmFunc()
    while AutoFarm do
        local mob = GetNearestMob()
        if mob then
            TeleportTo(mob.HumanoidRootPart.Position + Vector3.new(0, 10, 0))
            wait(0.5)
            -- Attack
            CommF:InvokeServer("Attack", mob)
            wait(1)
        else
            -- Teleport to spawn mobs
            TeleportTo(Workspace.Islands[TargetIsland].Spawn.Position)
            wait(5)
        end
        wait(0.1)
    end
end

-- Auto Quest function
local function AutoQuestFunc()
    while AutoQuest do
        -- Find NPC
        local npc = Workspace.NPCs:FindFirstChild(QuestNPC)
        if npc then
            TeleportTo(npc.HumanoidRootPart.Position)
            wait(1)
            -- Accept quest
            CommF:InvokeServer("StartQuest", QuestNPC, 1)
            wait(1)
            -- Kill mobs for quest
            local mob = GetNearestMob()
            if mob then
                TeleportTo(mob.HumanoidRootPart.Position + Vector3.new(0, 10, 0))
                wait(0.5)
                CommF:InvokeServer("Attack", mob)
                wait(1)
            end
        end
        wait(0.1)
    end
end

-- Auto Collect function
local function AutoCollectFunc()
    while AutoCollect do
        for _, fruit in pairs(Workspace.Fruits:GetChildren()) do
            if fruit:IsA("Model") and fruit:FindFirstChild("Handle") then
                TeleportTo(fruit.Handle.Position)
                wait(0.5)
                -- Collect
                firetouchinterest(humanoidRootPart, fruit.Handle, 0)
                wait(0.1)
                firetouchinterest(humanoidRootPart, fruit.Handle, 1)
            end
        end
        wait(5)
    end
end

-- Teleport to Island
local function TeleportToIsland(islandName)
    local island = Workspace.Islands:FindFirstChild(islandName)
    if island then
        TeleportTo(island.Spawn.Position)
    end
end

-- GUI Creation
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Parent = game.Players.LocalPlayer.PlayerGui

local Frame = Instance.new("Frame")
Frame.Size = UDim2.new(0, 300, 0, 400)
Frame.Position = UDim2.new(0.5, -150, 0.5, -200)
Frame.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
Frame.Parent = ScreenGui

local Title = Instance.new("TextLabel")
Title.Text = "Blox Fruit Auto Farm"
Title.Size = UDim2.new(1, 0, 0, 50)
Title.BackgroundColor3 = Color3.fromRGB(100, 100, 100)
Title.Parent = Frame

-- Auto Farm Toggle
local AutoFarmButton = Instance.new("TextButton")
AutoFarmButton.Text = "Auto Farm: OFF"
AutoFarmButton.Size = UDim2.new(1, 0, 0, 50)
AutoFarmButton.Position = UDim2.new(0, 0, 0, 50)
AutoFarmButton.BackgroundColor3 = Color3.fromRGB(200, 200, 200)
AutoFarmButton.Parent = Frame
AutoFarmButton.MouseButton1Click:Connect(function()
    AutoFarm = not AutoFarm
    AutoFarmButton.Text = "Auto Farm: " .. (AutoFarm and "ON" or "OFF")
    if AutoFarm then
        spawn(AutoFarmFunc)
    end
end)

-- Auto Quest Toggle
local AutoQuestButton = Instance.new("TextButton")
AutoQuestButton.Text = "Auto Quest: OFF"
AutoQuestButton.Size = UDim2.new(1, 0, 0, 50)
AutoQuestButton.Position = UDim2.new(0, 0, 0, 100)
AutoQuestButton.BackgroundColor3 = Color3.fromRGB(200, 200, 200)
AutoQuestButton.Parent = Frame
AutoQuestButton.MouseButton1Click:Connect(function()
    AutoQuest = not AutoQuest
    AutoQuestButton.Text = "Auto Quest: " .. (AutoQuest and "ON" or "OFF")
    if AutoQuest then
        spawn(AutoQuestFunc)
    end
end)

-- Auto Collect Toggle
local AutoCollectButton = Instance.new("TextButton")
AutoCollectButton.Text = "Auto Collect: OFF"
AutoCollectButton.Size = UDim2.new(1, 0, 0, 50)
AutoCollectButton.Position = UDim2.new(0, 0, 0, 150)
AutoCollectButton.BackgroundColor3 = Color3.fromRGB(200, 200, 200)
AutoCollectButton.Parent = Frame
AutoCollectButton.MouseButton1Click:Connect(function()
    AutoCollect = not AutoCollect
    AutoCollectButton.Text = "Auto Collect: " .. (AutoCollect and "ON" or "OFF")
    if AutoCollect then
        spawn(AutoCollectFunc)
    end
end)

-- Teleport Dropdown (simplified)
local TeleportButton = Instance.new("TextButton")
TeleportButton.Text = "Teleport to " .. TargetIsland
TeleportButton.Size = UDim2.new(1, 0, 0, 50)
TeleportButton.Position = UDim2.new(0, 0, 0, 200)
TeleportButton.BackgroundColor3 = Color3.fromRGB(200, 200, 200)
TeleportButton.Parent = Frame
TeleportButton.MouseButton1Click:Connect(function()
    TeleportToIsland(TargetIsland)
end)

-- Note: This is a basic script. For full functionality, you may need to adjust mob names, NPC names, and remote calls based on the current game version.
-- Always use at your own risk, as using scripts may violate Roblox's terms of service.
