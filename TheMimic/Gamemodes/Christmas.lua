local KazeUI = KazeUI or loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/KazeHub/UI/refs/heads/main/UILibrary.lua.txt"
))()

local Window = KazeUI:CreateWindow({
    Title = "NIGHTMARE CIRCUS",
    Author = "KAZE",
    Version = "",
    Size = UDim2.fromOffset(700, 400),
    Icon = "79414074886215",
    Theme = "Obsidian",           -- only theme that exists now
    PerformanceMode = true,       -- keep it light
    HidableTab = true,

    PopupTitle = "Welcome to KAZE HUB",
    PopupContent = "Thank You for using my script!",
    DiscordLink = "https://discord.gg/DKGRny4DD",
    DiscordName = "Join our server",
    YoutubeLink = "https://www.youtube.com/@Kaze_Hub",
    YoutubeName = "KazeHub",

    OpenButton = {
        Icon = "79414074886215",
        Shape = "square",
        Hidable = false,
        Size = UDim2.fromOffset(60, 60)
    },
})

local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local Main = Window:CreateTab({ Title = "Player", Icon = "user" })

Main:Section("Client")

local InstantPromptEnabled = false
local PromptConnection
local OriginalHoldDurations = {}

local function SetInstantPrompt(prompt)
    if not prompt:IsA("ProximityPrompt") then return end

    if OriginalHoldDurations[prompt] == nil then
        OriginalHoldDurations[prompt] = prompt.HoldDuration
    end

    if InstantPromptEnabled then
        prompt.HoldDuration = 0
    end
end

local function RestorePrompts()
    for prompt, duration in pairs(OriginalHoldDurations) do
        if prompt.Parent then
            prompt.HoldDuration = duration
        end
        OriginalHoldDurations[prompt] = nil
    end
end

Main:Toggle({
    Title = "Instant Prompt",
    Default = false,
    Callback = function(state)
        InstantPromptEnabled = state

        if PromptConnection then
            PromptConnection:Disconnect()
            PromptConnection = nil
        end

        if state then
            for _, obj in ipairs(workspace:GetDescendants()) do
                if obj:IsA("ProximityPrompt") then
                    SetInstantPrompt(obj)
                end
            end

            PromptConnection = workspace.DescendantAdded:Connect(function(obj)
                if InstantPromptEnabled and obj:IsA("ProximityPrompt") then
                    SetInstantPrompt(obj)
                end
            end)
        else
            RestorePrompts()
        end
    end
})

local Lighting = game:GetService("Lighting")

local FB_ENABLED = false
local fbConnection
local origAmbient = Lighting.Ambient
local origOutdoorAmbient = Lighting.OutdoorAmbient
local origBrightness = Lighting.Brightness
local origClockTime = Lighting.ClockTime
local origShadows = Lighting.GlobalShadows

Main:Toggle({
    Title = "FullBright",
    Default = false,
    Callback = function(s)
        FB_ENABLED = s
        if fbConnection then 
            fbConnection:Disconnect() 
            fbConnection = nil
        end
        
        if FB_ENABLED then
            local function applyBright()
                local a = Color3.fromRGB(178, 178, 178)
                if Lighting.Ambient ~= a then Lighting.Ambient = a end
                if Lighting.OutdoorAmbient ~= a then Lighting.OutdoorAmbient = a end
                if Lighting.Brightness ~= 2 then Lighting.Brightness = 2 end
                if Lighting.ClockTime ~= 14 then Lighting.ClockTime = 14 end
                if Lighting.GlobalShadows ~= false then Lighting.GlobalShadows = false end
            end
            
            applyBright()
            fbConnection = Lighting.Changed:Connect(applyBright)
        else
            Lighting.Ambient = origAmbient
            Lighting.OutdoorAmbient = origOutdoorAmbient
            Lighting.Brightness = origBrightness
            Lighting.ClockTime = origClockTime
            Lighting.GlobalShadows = origShadows
        end
    end
})

local CachedCharacter = LocalPlayer.Character
local CachedHumanoid = CachedCharacter and CachedCharacter:FindFirstChildOfClass("Humanoid")
local CachedHRP = CachedCharacter and CachedCharacter:FindFirstChild("HumanoidRootPart")
local CachedNoclipParts = {}

local function rebuildNoclipParts(char)
    CachedNoclipParts = {}
    if not char then return end
    for _, p in ipairs(char:GetChildren()) do
        if p:IsA("BasePart") then
            CachedNoclipParts[#CachedNoclipParts + 1] = p
        elseif p:IsA("Accessory") then
            local h = p:FindFirstChild("Handle")
            if h and h:IsA("BasePart") then
                CachedNoclipParts[#CachedNoclipParts + 1] = h
            end
        end
    end
end
rebuildNoclipParts(CachedCharacter)

LocalPlayer.CharacterAdded:Connect(function(char)
    CachedCharacter = char
    CachedHumanoid = char:FindFirstChildOfClass("Humanoid") or char:WaitForChild("Humanoid", 5)
    CachedHRP = char:FindFirstChild("HumanoidRootPart") or char:WaitForChild("HumanoidRootPart", 5)
    task.defer(function()
        task.wait(0.15)
        rebuildNoclipParts(char)
    end)
end)

LocalPlayer.CharacterRemoving:Connect(function()
    CachedCharacter = nil
    CachedHumanoid = nil
    CachedHRP = nil
    CachedNoclipParts = {}
end)

local NoclipEnabled = false
local noclipConnection

Main:Toggle({
    Title = "Noclip",
    Default = false,
    Callback = function(s)
        NoclipEnabled = s
        if noclipConnection then
            noclipConnection:Disconnect()
            noclipConnection = nil
        end
        
        if NoclipEnabled then
            if #CachedNoclipParts == 0 and CachedCharacter then
                rebuildNoclipParts(CachedCharacter)
            end
            noclipConnection = RunService.Stepped:Connect(function()
                for i = 1, #CachedNoclipParts do
                    local part = CachedNoclipParts[i]
                    if part and part.Parent and part.CanCollide then
                        part.CanCollide = false
                    end
                end
            end)
        end
    end
})

local tpwalking = nil
local tpwalkStack = 0
local TPSpeed = 1

Main:Slider({
    Title = "TP Walk Speed",
    Min = 1,
    Max = 20,
    Default = 1,
    Callback = function(v)
        TPSpeed = v
    end
})

Main:Toggle({
    Title = "Enable TP Walk",
    Default = false,
    Callback = function(s)
        if tpwalking then
            tpwalking:Disconnect()
            tpwalking = nil
        end
        
        if s then
            tpwalking = RunService.Heartbeat:Connect(function(delta)
                local character = LocalPlayer.Character
                local humanoid = character and character:FindFirstChildWhichIsA("Humanoid")
                
                if not (character and humanoid and humanoid.Parent) then
                    if tpwalking then 
                        tpwalking:Disconnect() 
                        tpwalking = nil 
                    end
                    return
                end

                if humanoid.MoveDirection.Magnitude > 0 then
                    character:TranslateBy(humanoid.MoveDirection * (TPSpeed + tpwalkStack) * delta * 10)
                end
            end)
        else
            tpwalkStack = 0
        end
    end
})

local WalkSpeedEnabled = false
local WalkSpeedValue = 16
local OriginalWalkSpeed = 16
local Connection = nil

local function GetHumanoid()
    local Char = LocalPlayer.Character
    if not Char then return nil end
    return Char:FindFirstChildOfClass("Humanoid")
end

local function ApplyWalkSpeed()
    local Hum = GetHumanoid()
    if Hum then
        Hum.WalkSpeed = WalkSpeedValue
    end
end

local function StopWalkSpeed()
    local Hum = GetHumanoid()
    if Hum then
        Hum.WalkSpeed = OriginalWalkSpeed
    end
    if Connection then
        Connection:Disconnect()
        Connection = nil
    end
end

local function StartWalkSpeed()
    local Hum = GetHumanoid()
    if Hum then
        OriginalWalkSpeed = Hum.WalkSpeed
    end
    
    ApplyWalkSpeed()
    
    if Connection then
        Connection:Disconnect()
    end
    
    Connection = RunService.Heartbeat:Connect(function()
        if WalkSpeedEnabled then
            ApplyWalkSpeed()
        end
    end)
end

Main:Slider({
    Title = "WalkSpeed Value",
    Min = 16,
    Max = 1000,
    Default = 16,
    Callback = function(v)
        WalkSpeedValue = math.clamp(v, 16, 1000)
        if WalkSpeedEnabled then
            ApplyWalkSpeed()
        end
    end
})

Main:Toggle({
    Title = "WalkSpeed",
    Default = false,
    Callback = function(v)
        WalkSpeedEnabled = v
        if WalkSpeedEnabled then
            StartWalkSpeed()
        else
            StopWalkSpeed()
        end
    end
})

LocalPlayer.CharacterAdded:Connect(function()
    if WalkSpeedEnabled then
        task.wait(1)
        local Hum = GetHumanoid()
        if Hum then
            OriginalWalkSpeed = Hum.WalkSpeed
        end
        ApplyWalkSpeed()
    end
end)

_G.KAZE_WalkSpeed = {
    Enable = function()
        WalkSpeedEnabled = true
        StartWalkSpeed()
    end,
    Disable = function()
        WalkSpeedEnabled = false
        StopWalkSpeed()
    end,
    SetValue = function(Value)
        WalkSpeedValue = math.clamp(Value, 16, 1000)
        if WalkSpeedEnabled then
            ApplyWalkSpeed()
        end
    end,
    IsEnabled = function() return WalkSpeedEnabled end,
    GetValue = function() return WalkSpeedValue end
}

local TargetFlySpeed = 16
local FLY_ENABLED = false
local flyConnection

Main:Slider({
    Title = "Fly Speed",
    Min = 16,
    Max = 100,
    Default = 16,
    Callback = function(val)
        TargetFlySpeed = val
    end
})

Main:Toggle({
    Title = "Enable Fly",
    Default = false,
    Callback = function(state)
        FLY_ENABLED = state
        
        local function stopFly()
            if flyConnection then 
                flyConnection:Disconnect() 
                flyConnection = nil 
            end
            
            local character = LocalPlayer.Character
            local hrp = character and character:FindFirstChild("HumanoidRootPart")
            local humanoid = character and character:FindFirstChildOfClass("Humanoid")
            
            if humanoid then
                humanoid.PlatformStand = false
            end
            if hrp then
                hrp.Anchored = false
                hrp.AssemblyAngularVelocity = Vector3.zero
                hrp.AssemblyLinearVelocity = Vector3.zero
            end
        end
        
        stopFly()
        
        if FLY_ENABLED then
            local camera = workspace.CurrentCamera
            
            flyConnection = RunService.RenderStepped:Connect(function(dt)
                local hrp = CachedHRP
                local humanoid = CachedHumanoid
                if not hrp or not hrp.Parent then
                    local character = LocalPlayer.Character
                    hrp = character and character:FindFirstChild("HumanoidRootPart")
                    humanoid = character and character:FindFirstChildOfClass("Humanoid")
                    CachedHRP = hrp
                    CachedHumanoid = humanoid
                end
                if hrp and humanoid then
                    local moveDir = humanoid.MoveDirection
                    
                    if moveDir.Magnitude > 0 then
                        hrp.Anchored = false
                        hrp.AssemblyLinearVelocity = Vector3.zero
                        hrp.AssemblyAngularVelocity = Vector3.zero
                        
                        local cameraCF = camera.CFrame
                        local relativeVector = cameraCF:VectorToObjectSpace(moveDir)
                        local flyDirection = (cameraCF.RightVector * relativeVector.X) + (cameraCF.LookVector * -relativeVector.Z)
                        
                        if flyDirection.Magnitude > 0 then
                            flyDirection = flyDirection.Unit
                        end
                        
                        hrp.CFrame = CFrame.lookAlong(hrp.Position, flyDirection) + (flyDirection * (TargetFlySpeed * dt))
                    else
                        hrp.AssemblyLinearVelocity = Vector3.zero
                        hrp.AssemblyAngularVelocity = Vector3.zero
                        hrp.Anchored = true
                    end
                end
            end)
        end
    end
})

local GameTab = Window:CreateTab({
    Title = "Game",
    Icon = "gamepad-2"
})

GameTab:Button({
    Title = "Low GFX",
    Callback = function()
        local DISABLE_SHADOWS = true
        local DISABLE_POST_PROCESSING = true
        local DISABLE_PARTICLES = true
        local DISABLE_TEXTURES = true

        pcall(function()
            if DISABLE_SHADOWS then
                Lighting.GlobalShadows = false
                Lighting.ShadowSoftness = 0
            end

            if DISABLE_POST_PROCESSING then
                for _, child in ipairs(Lighting:GetChildren()) do
                    if child:IsA("PostEffect") or child:IsA("Atmosphere") or child:IsA("Sky") then
                        child:Destroy()
                    end
                end
            end

            if Terrain then
                Terrain.WaterWaveSize = 0
                Terrain.WaterWaveTransparency = 1
                Terrain.WaterReflectance = 0
                pcall(function()
                    sethiddenproperty(Terrain, "Decoration", false)
                end)
            end

            for _, obj in ipairs(Workspace:GetDescendants()) do
                if DISABLE_PARTICLES and (obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Fire") or obj:IsA("Smoke") or obj:IsA("Sparkles")) then
                    obj.Enabled = false
                elseif DISABLE_TEXTURES and (obj:IsA("Decal") or obj:IsA("Texture")) then
                    obj.Transparency = 1
                elseif obj:IsA("BasePart") then
                    obj.CastShadow = false
                    obj.Material = Enum.Material.SmoothPlastic
                end
            end
        end)

        pcall(function()
            game:GetService("StarterGui"):SetCore("SendNotification", {
                Title = "Performance Booster",
                Text = "Low GFX Applied Successfully!",
                Duration = 3
            })
        end)
    end
})

local ChristmasTab = Window:CreateTab({ Title = "Christmas", Icon = "snowflake" })
local ChristmasMain = ChristmasTab:CreateSubTab({ Title = "Main", Icon = "house" })

ChristmasMain:Button({
    Title = "Talk to Elf",
    Callback = function()
        task.spawn(function()
            local char = LocalPlayer.Character
            if not char then return end
            local hrp = char:FindFirstChild("HumanoidRootPart")
            if not hrp then return end

            hrp.AssemblyLinearVelocity = Vector3.zero
            hrp.AssemblyAngularVelocity = Vector3.zero
            hrp.CFrame = CFrame.new(-248, -14, -63)
            task.wait(0.5)

            local elfRoot = workspace:FindFirstChild("NPCs") and workspace.NPCs:FindFirstChild("Elf") and workspace.NPCs.Elf:FindFirstChild("Elf") and workspace.NPCs.Elf.Elf:FindFirstChild("RootPart")
            if not elfRoot then return end

            local prompt = elfRoot:FindFirstChild("ObjectivePrompt") or elfRoot:FindFirstChildWhichIsA("ProximityPrompt", true)
            if not prompt then return end

            local originalCamType = workspace.CurrentCamera.CameraType
            local originalCamCFrame = workspace.CurrentCamera.CFrame
            local maxDist = prompt.MaxActivationDistance

            prompt.MaxActivationDistance = 250
            prompt.RequiresLineOfSight = false

            workspace.CurrentCamera.CameraType = Enum.CameraType.Scriptable
            workspace.CurrentCamera.CFrame = CFrame.new(workspace.CurrentCamera.CFrame.Position, elfRoot.Position)

            hrp.AssemblyLinearVelocity = Vector3.zero
            hrp.AssemblyAngularVelocity = Vector3.zero
            hrp.CFrame = CFrame.new(elfRoot.Position)
            task.wait(0.3)

            pcall(function() prompt:InputHoldBegin() end)
            task.wait(prompt.HoldDuration + 0.1)
            pcall(function() prompt:InputHoldEnd() end)

            workspace.CurrentCamera.CameraType = originalCamType
            workspace.CurrentCamera.CFrame = originalCamCFrame
            prompt.MaxActivationDistance = maxDist

            hrp.AssemblyLinearVelocity = Vector3.zero
            hrp.AssemblyAngularVelocity = Vector3.zero
            hrp.CFrame = CFrame.new(-241, 10, -193)
        end)
    end
})

ChristmasMain:Button({
    Title = "Repair Sleigh",
    Callback = function()
        task.spawn(function()
            local Players = game:GetService("Players")
            local ReplicatedStorage = game:GetService("ReplicatedStorage")
            local lp = Players.LocalPlayer
            local char = lp.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            if not hrp then return end

            local cam = workspace.CurrentCamera
            local quests = workspace:FindFirstChild("Quests")
            local quest = quests and quests:FindFirstChild("1")
            local items = quest and quest:FindFirstChild("Items")

            local function getPrompt(itemName)
                local item = items and items:FindFirstChild(itemName)
                return item and item:FindFirstChild("ObjectivePrompt", true)
            end

            local extinguisherPrompt = getPrompt("Extinguisher")
            local repairPointPrompt = getPrompt("RepairPoint")
            local ropesPrompt = getPrompt("Ropes")
            local controlsPrompt = getPrompt("Controls")

            local modules = ReplicatedStorage:FindFirstChild("modules")
            local packet = modules and modules:FindFirstChild("Packet")
            local reliable = packet and packet:FindFirstChild("Reliable")

            local function tp(pos)
                hrp.AssemblyLinearVelocity = Vector3.zero
                hrp.AssemblyAngularVelocity = Vector3.zero
                pcall(function()
                    hrp.CFrame = CFrame.new(pos)
                end)
                task.wait(0.3)
            end

            local function mimic(prompt)
                if not prompt then return end

                local target = prompt.Parent
                local originalCamType = cam.CameraType
                local originalCamCFrame = cam.CFrame
                local originalDistance = prompt.MaxActivationDistance
                local originalLineOfSight = prompt.RequiresLineOfSight
                local originalEnabled = prompt.Enabled

                prompt.Enabled = true
                prompt.MaxActivationDistance = 250
                prompt.RequiresLineOfSight = false

                cam.CameraType = Enum.CameraType.Scriptable
                pcall(function()
                    cam.CFrame = CFrame.new(cam.CFrame.Position, target.Position)
                end)

                task.wait(0.1)

                pcall(function()
                    prompt:InputHoldBegin()
                end)
                task.wait(prompt.HoldDuration + 0.1)
                pcall(function()
                    prompt:InputHoldEnd()
                end)

                cam.CameraType = originalCamType
                cam.CFrame = originalCamCFrame
                prompt.MaxActivationDistance = originalDistance
                prompt.RequiresLineOfSight = originalLineOfSight
                prompt.Enabled = originalEnabled

                task.wait(0.2)
            end

            local function repairRound()
                if reliable then
                    pcall(function()
                        reliable:FireServer("Christmas/RepairRound", true)
                    end)
                end
                task.wait(0.2)
            end

            tp(Vector3.new(-150, 10, -215))
            mimic(extinguisherPrompt)

            tp(Vector3.new(46, 26, -106))
            mimic(repairPointPrompt)
            repairRound()

            tp(Vector3.new(-81, 10, -138))
            mimic(ropesPrompt)

            tp(Vector3.new(46, 26, -106))
            mimic(repairPointPrompt)
            repairRound()

            tp(Vector3.new(-106, -14, -14))
            mimic(controlsPrompt)

            tp(Vector3.new(46, 26, -106))
            mimic(repairPointPrompt)
            repairRound()

            tp(Vector3.new(-241, 10, -193))
        end)
    end
})
ChristmasMain:Button({
    Title = "Auto Toys",
    Callback = function()
        task.spawn(function()
            local function getPos(inst)
                if inst:IsA("BasePart") then return inst end
                local p = inst.PrimaryPart
                if p then return p end
                for _, d in ipairs(inst:GetDescendants()) do
                    if d:IsA("BasePart") then return d end
                end
            end

            local function getPrompt(inst)
                return inst:FindFirstChild("ObjectivePrompt") or inst:FindFirstChildWhichIsA("ProximityPrompt", true)
            end

            local function mimicry(prompt, standPos, lookPos)
                local char = LocalPlayer.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                if not hrp or not prompt then return end
                local cam = workspace.CurrentCamera
                local origType = cam.CameraType
                local origCF = cam.CFrame
                local origDist = prompt.MaxActivationDistance
                local origLOS = prompt.RequiresLineOfSight
                prompt.MaxActivationDistance = 250
                prompt.RequiresLineOfSight = false
                pcall(function()
                    cam.CameraType = Enum.CameraType.Scriptable
                    cam.CFrame = CFrame.new(cam.CFrame.Position, lookPos)
                    hrp.AssemblyLinearVelocity = Vector3.zero
                    hrp.AssemblyAngularVelocity = Vector3.zero
                    hrp.CFrame = CFrame.new(standPos)
                    task.wait(0.3)
                    prompt:InputHoldBegin()
                    task.wait(prompt.HoldDuration + 0.1)
                    prompt:InputHoldEnd()
                end)
                cam.CameraType = origType
                cam.CFrame = origCF
                prompt.MaxActivationDistance = origDist
                prompt.RequiresLineOfSight = origLOS
                task.wait(0.2)
            end

            local quests = workspace:FindFirstChild("Quests")
            local q2 = quests and quests:FindFirstChild("2")
            local folder = q2 and q2:FindFirstChild("CollectToys")
            if not folder then return end

            local sack = workspace:FindFirstChild("Santas sack")
            local sackPart = sack and getPos(sack)
            local sackPrompt = sack and getPrompt(sack)
            if not sackPart or not sackPrompt then return end

            local sackStand = Vector3.new(28, 22, -95)
            local sackLook = sackPart.Position
            local done = setmetatable({}, {__mode = "k"})

            while true do
                local batch = {}
                for _, child in ipairs(folder:GetChildren()) do
                    if not done[child] then
                        local pr = getPrompt(child)
                        local pt = getPos(child)
                        if pr and pt then
                            table.insert(batch, {inst = child, prompt = pr, part = pt})
                            if #batch >= 3 then break end
                        end
                    end
                end
                if #batch == 0 then break end

                for _, item in ipairs(batch) do
                    mimicry(item.prompt, item.part.Position + Vector3.new(0, 3, 0), item.part.Position)
                    done[item.inst] = true
                end

                mimicry(sackPrompt, sackStand, sackLook)
            end

            local char = LocalPlayer.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            if hrp then
                hrp.AssemblyLinearVelocity = Vector3.zero
                hrp.AssemblyAngularVelocity = Vector3.zero
                pcall(function()
                    hrp.CFrame = CFrame.new(-241, 10, -193)
                end)
            end
        end)
    end
})

local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local LocalPlayer = game:GetService("Players").LocalPlayer

local packet = RS:FindFirstChild("modules") and RS.modules:FindFirstChild("Packet") and RS.modules.Packet:FindFirstChild("Reliable")

local function getHrp()
    local char = LocalPlayer.Character
    return char and char:FindFirstChild("HumanoidRootPart")
end

local function mimicry(prompt, standPos, lookPos)
    local hrp = getHrp()
    if not prompt or not hrp or not hrp.Parent then return end
    local cam = workspace.CurrentCamera
    
    local oT = cam.CameraType
    local oC = cam.CFrame
    local oD = prompt.MaxActivationDistance
    local oL = prompt.RequiresLineOfSight
    
    prompt.MaxActivationDistance = 250
    prompt.RequiresLineOfSight = false
    
    hrp.Anchored = true
    
    local keepTp = true
    task.spawn(function()
        while keepTp and hrp and hrp.Parent do
            pcall(function()
                hrp.CFrame = CFrame.lookAt(standPos, lookPos)
            end)
            task.wait(0.016)
        end
    end)

    pcall(function()
        cam.CameraType = Enum.CameraType.Scriptable
        cam.CFrame = CFrame.new(cam.CFrame.Position, lookPos)
        hrp.CFrame = CFrame.lookAt(standPos, lookPos)
        task.wait(0.2)
        prompt:InputHoldBegin()
        task.wait(prompt.HoldDuration + 0.1)
        prompt:InputHoldEnd()
    end)

    keepTp = false
    hrp.Anchored = false
    
    cam.CameraType = oT
    cam.CFrame = oC
    prompt.MaxActivationDistance = oD
    prompt.RequiresLineOfSight = oL
    task.wait(0.2)
end

-- ==========================================
-- TOGGLE: Behind Krampus
-- ==========================================
local behindKrampusEnabled = false
local followConn = nil
local safePos = Vector3.new(-241, 10, -193)

ChristmasMain:Toggle({
    Title = "Behind Krampus",
    Description = "",
    Default = false,
    Callback = function(state)
        behindKrampusEnabled = state
        if followConn then followConn:Disconnect() followConn = nil end

        if state then
            followConn = RunService.Heartbeat:Connect(function()
                if not behindKrampusEnabled then return end
                
                local hrp = getHrp()
                if not hrp or not hrp.Parent then return end

                local krampus = workspace:FindFirstChild("GameAI") and workspace.GameAI:FindFirstChild("Krampus")
                local beltKey = krampus and krampus:FindFirstChild("BeltKey")
                
                if beltKey and beltKey:IsA("BasePart") then
                    local standPos = beltKey.Position - beltKey.CFrame.LookVector * 5 + Vector3.new(0, 5, 0)
                    pcall(function()
                        hrp.CFrame = CFrame.lookAt(standPos, beltKey.Position)
                    end)
                else
                    -- Key is gone/destroyed, teleport to safe position
                    -- Added distance check to prevent lag from spamming teleport every 0.016s
                    if (hrp.Position - safePos).Magnitude > 5 then
                        hrp.AssemblyLinearVelocity = Vector3.zero
                        hrp.AssemblyAngularVelocity = Vector3.zero
                        pcall(function() 
                            hrp.CFrame = CFrame.new(safePos) 
                        end)
                    end
                end
            end)
        else
            local hrp = getHrp()
            if hrp and hrp.Parent then
                hrp.AssemblyLinearVelocity = Vector3.zero
                hrp.AssemblyAngularVelocity = Vector3.zero
                pcall(function() 
                    hrp.CFrame = CFrame.new(safePos) 
                end)
            end
        end
    end
})

-- ==========================================
-- BUTTON: Free Santa
-- ==========================================
ChristmasMain:Button({
    Title = "Free Santa",
    Callback = function()
        task.spawn(function()
            local hrp = getHrp()
            if not hrp then return end

            local santa = workspace:FindFirstChild("NPCs") and workspace.NPCs:FindFirstChild("Santa")
            local sRoot = santa and santa:FindFirstChild("RootPart")
            local sPrompt = sRoot and sRoot:FindFirstChild("ObjectivePrompt")
            if not sRoot or not sPrompt then return end

            local santaSpot = Vector3.new(-224, -14, -119)
            
            -- 1. Teleport to position
            hrp.AssemblyLinearVelocity = Vector3.zero
            hrp.AssemblyAngularVelocity = Vector3.zero
            pcall(function() hrp.CFrame = CFrame.new(santaSpot) end)
            task.wait(0.3)

            -- 2. Mimicry the prompt
            mimicry(sPrompt, santaSpot, sRoot.Position)

            -- 3. Fire the remote 3 times
            if packet then
                for i = 1, 3 do
                    pcall(function() packet:FireServer("Christmas/RepairRound", true) end)
                    task.wait(0.2)
                end
            end
        end)
    end
})

local RunService = game:GetService("RunService")

local ESPSubTab = ChristmasTab:CreateSubTab({ Title = "ESP", Icon = "eye" })

local espRepairEnabled = false
local espToysEnabled = false
local espKrampusEnabled = false

local activeEsps = {}

local function getAnchor(inst)
    if inst:IsA("Model") then
        return inst:FindFirstChild("HumanoidRootPart") or inst.PrimaryPart or inst:FindFirstChildWhichIsA("BasePart")
    end
    return inst
end

local function ensureESP(inst, fillColor, outlineColor, text, textColor, strokeColor)
    if not inst or not inst.Parent then 
        if activeEsps[inst] then
            if activeEsps[inst].Highlight then activeEsps[inst].Highlight:Destroy() end
            if activeEsps[inst].Billboard then activeEsps[inst].Billboard:Destroy() end
            activeEsps[inst] = nil
        end
        return 
    end

    if not activeEsps[inst] then
        activeEsps[inst] = {}
    end

    -- Highlight
    if not activeEsps[inst].Highlight then
        local hl = Instance.new("Highlight")
        hl.Name = "ESP_Highlight"
        hl.FillColor = fillColor
        hl.OutlineColor = outlineColor
        hl.FillTransparency = 0.5
        hl.OutlineTransparency = 0
        hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        hl.Adornee = inst
        hl.Parent = inst
        activeEsps[inst].Highlight = hl
    else
        activeEsps[inst].Highlight.FillColor = fillColor
        activeEsps[inst].Highlight.OutlineColor = outlineColor
    end

    -- Billboard Text
    if text then
        local anchor = getAnchor(inst)
        if anchor and not activeEsps[inst].Billboard then
            local bb = Instance.new("BillboardGui")
            bb.Name = "ESP_Billboard"
            bb.Size = UDim2.new(0, 200, 0, 50)
            bb.StudsOffset = Vector3.new(0, 3, 0)
            bb.AlwaysOnTop = true
            bb.Parent = anchor

            local tl = Instance.new("TextLabel")
            tl.Name = "TextLabel"
            tl.Size = UDim2.new(1, 0, 1, 0)
            tl.BackgroundTransparency = 1
            tl.TextStrokeTransparency = 0
            tl.TextColor3 = textColor or Color3.fromRGB(255, 255, 255)
            tl.TextStrokeColor3 = strokeColor or Color3.fromRGB(0, 0, 0)
            tl.TextSize = 14
            tl.Font = Enum.Font.FredokaOne
            tl.Text = text
            tl.Parent = bb
            
            activeEsps[inst].Billboard = bb
        elseif anchor and activeEsps[inst].Billboard then
            local tl = activeEsps[inst].Billboard:FindFirstChild("TextLabel")
            if tl then
                tl.TextColor3 = textColor or Color3.fromRGB(255, 255, 255)
                tl.TextStrokeColor3 = strokeColor or Color3.fromRGB(0, 0, 0)
                tl.Text = text
            end
        end
    else
        if activeEsps[inst].Billboard then
            activeEsps[inst].Billboard:Destroy()
            activeEsps[inst].Billboard = nil
        end
    end
end

local function removeESP(inst)
    if activeEsps[inst] then
        if activeEsps[inst].Highlight then activeEsps[inst].Highlight:Destroy() end
        if activeEsps[inst].Billboard then activeEsps[inst].Billboard:Destroy() end
        activeEsps[inst] = nil
    end
end

ESPSubTab:Toggle({
    Title = "ESP Repair Items",
    Default = false,
    Callback = function(state)
        espRepairEnabled = state
        if not state then
            local itemsFolder = workspace:FindFirstChild("Quests") and workspace.Quests:FindFirstChild("1") and workspace.Quests["1"]:FindFirstChild("Items")
            if itemsFolder then
                for _, name in ipairs({"Ropes", "Extinguisher", "Controls"}) do
                    removeESP(itemsFolder:FindFirstChild(name))
                end
            end
        end
    end
})

ESPSubTab:Toggle({
    Title = "ESP Toys",
    Default = false,
    Callback = function(state)
        espToysEnabled = state
        if not state then
            local toysFolder = workspace:FindFirstChild("Quests") and workspace.Quests:FindFirstChild("2") and workspace.Quests["2"]:FindFirstChild("CollectToys")
            if toysFolder then
                for _, toy in ipairs(toysFolder:GetChildren()) do
                    removeESP(toy)
                end
            end
        end
    end
})

ESPSubTab:Toggle({
    Title = "ESP Krampus",
    Default = false,
    Callback = function(state)
        espKrampusEnabled = state
        if not state then
            local krampus = workspace:FindFirstChild("GameAI") and workspace.GameAI:FindFirstChild("Krampus")
            if krampus then removeESP(krampus) end
        end
    end
})

local espAccumulator = 0
RunService.Heartbeat:Connect(function(dt)
    espAccumulator += dt
    if espAccumulator < 0.2 then return end -- Update 5 times a second to prevent lag
    espAccumulator = 0

    -- 1. Repair Items
    if espRepairEnabled then
        local itemsFolder = workspace:FindFirstChild("Quests") and workspace.Quests:FindFirstChild("1") and workspace.Quests["1"]:FindFirstChild("Items")
        if itemsFolder then
            for _, name in ipairs({"Ropes", "Extinguisher", "Controls"}) do
                local item = itemsFolder:FindFirstChild(name)
                if item then
                    ensureESP(item, Color3.fromRGB(0, 255, 0), Color3.fromRGB(255, 255, 255), nil, nil, nil)
                else
                    -- Clean up if destroyed
                    for inst, data in pairs(activeEsps) do
                        if not inst.Parent then removeESP(inst) end
                    end
                end
            end
        end
    end

    -- 2. Toys
    if espToysEnabled then
        local toysFolder = workspace:FindFirstChild("Quests") and workspace.Quests:FindFirstChild("2") and workspace.Quests["2"]:FindFirstChild("CollectToys")
        if toysFolder then
            for _, toy in ipairs(toysFolder:GetChildren()) do
                ensureESP(toy, Color3.fromRGB(0, 255, 0), Color3.fromRGB(255, 255, 255), "Toy", Color3.fromRGB(0, 255, 0), Color3.fromRGB(0, 0, 0))
            end
        end
    end

    -- 3. Krampus
    if espKrampusEnabled then
        local krampus = workspace:FindFirstChild("GameAI") and workspace.GameAI:FindFirstChild("Krampus")
        if krampus then
            ensureESP(krampus, Color3.fromRGB(255, 0, 0), Color3.fromRGB(255, 255, 255), "Krampus", Color3.fromRGB(255, 255, 255), Color3.fromRGB(0, 0, 0))
        end
    end
    
    -- Global cleanup for destroyed instances
    for inst in pairs(activeEsps) do
        if not inst.Parent then
            removeESP(inst)
        end
    end
end)
