local KazeUI
for i = 1, 3 do
    local ok, lib = pcall(function()
        return loadstring(game:HttpGet("https://raw.githubusercontent.com/KazeHub/UI/refs/heads/main/UILibrary.lua.txt"))()
    end)
    if ok and lib then KazeUI = lib break end
    task.wait(1)
end
if not KazeUI then return end

local Window = KazeUI:CreateWindow({
    Title = "SQUID GAME X", Author = "KAZE", Version = "GAME", Size = UDim2.fromOffset(700, 400),
    Icon = "79414074886215", Theme = "Obsidian", PerformanceMode = true, HidableTab = true,
    PopupTitle = "Welcome to KAZE HUB", PopupContent = "Thank You for using my script!",
    DiscordLink = "https://discord.gg/DKGRny4DD", DiscordName = "Join our server",
    YoutubeLink = "https://www.youtube.com/@Kaze_Hub", YoutubeName = "KazeHub",
    OpenButton = { Icon = "79414074886215", Shape = "square", Hidable = false, Size = UDim2.fromOffset(60, 60) },
})

local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer

local function getMyParts()
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local root = char and char:FindFirstChild("HumanoidRootPart")
    return hum, root
end

local SafeTP = nil
local function getSafeTP()
    if SafeTP and SafeTP.Parent then return SafeTP end
    local r = ReplicatedStorage:FindFirstChild("Remotes")
    SafeTP = r and r:FindFirstChild("SafeTP")
    return SafeTP
end

local function safeTeleport(cf)
    local _, root = getMyParts()
    if not root then return end
    task.spawn(function()
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
        local remote = getSafeTP()
        if remote and firesignal then
            pcall(firesignal, remote.OnClientEvent, cf)
            task.wait(0.2)
            if root.Parent and (root.Position - cf.Position).Magnitude > 10 then
                root.AssemblyLinearVelocity = Vector3.zero
                root.CFrame = cf
            end
        else
            root.CFrame = cf
        end
    end)
end

local function getIsland()
    local data = Workspace:FindFirstChild("Data")
    local ff = data and data:FindFirstChild("FinalFightTP")
    return ff and ff:FindFirstChild("DetectiveTp")
end

local godModeEnabled = false
local function isRLGLRemote(inst)
    if inst.Name ~= "RemoteEvent" then return false end
    local p = inst.Parent
    if not p or p.Name ~= "Remotes" then return false end
    local gp = p.Parent
    return gp ~= nil and gp.Name == "RedLightGreenLight"
end

pcall(function()
    if hookmetamethod and newcclosure and getnamecallmethod then
        local old
        old = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
            if godModeEnabled and getnamecallmethod() == "FireServer" and typeof(self) == "Instance" and isRLGLRemote(self) then
                return
            end
            return old(self, ...)
        end))
    end
end)

do
    local Main = Window:CreateTab({ Title = "Player", Icon = "user" })
    Main:Section("Client")

    local InstantPromptEnabled = false
    local PromptConnection
    local OriginalHoldDurations = setmetatable({}, { __mode = "k" })
    Main:Toggle({
        Title = "Instant Prompt", Default = false,
        Callback = function(state)
            InstantPromptEnabled = state
            if PromptConnection then PromptConnection:Disconnect() PromptConnection = nil end
            if state then
                for _, obj in ipairs(Workspace:GetDescendants()) do
                    if obj:IsA("ProximityPrompt") then
                        if OriginalHoldDurations[obj] == nil then OriginalHoldDurations[obj] = obj.HoldDuration end
                        obj.HoldDuration = 0
                    end
                end
                PromptConnection = Workspace.DescendantAdded:Connect(function(obj)
                    if InstantPromptEnabled and obj:IsA("ProximityPrompt") then
                        if OriginalHoldDurations[obj] == nil then OriginalHoldDurations[obj] = obj.HoldDuration end
                        obj.HoldDuration = 0
                    end
                end)
            else
                for prompt, duration in pairs(OriginalHoldDurations) do
                    if prompt.Parent then prompt.HoldDuration = duration end
                end
                table.clear(OriginalHoldDurations)
            end
        end
    })

    local FB_ENABLED = false
    local fbConnection
    local origAmbient = Lighting.Ambient
    local origOutdoorAmbient = Lighting.OutdoorAmbient
    local origBrightness = Lighting.Brightness
    local origClockTime = Lighting.ClockTime
    local origShadows = Lighting.GlobalShadows
    Main:Toggle({
        Title = "FullBright", Default = false,
        Callback = function(s)
            FB_ENABLED = s
            if fbConnection then fbConnection:Disconnect() fbConnection = nil end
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
                if h and h:IsA("BasePart") then CachedNoclipParts[#CachedNoclipParts + 1] = h end
            end
        end
    end
    rebuildNoclipParts(CachedCharacter)
    LocalPlayer.CharacterAdded:Connect(function(char)
        CachedCharacter = char
        CachedHumanoid = char:FindFirstChildOfClass("Humanoid") or char:WaitForChild("Humanoid", 5)
        CachedHRP = char:FindFirstChild("HumanoidRootPart") or char:WaitForChild("HumanoidRootPart", 5)
        task.defer(function() task.wait(0.15) rebuildNoclipParts(char) end)
    end)
    LocalPlayer.CharacterRemoving:Connect(function()
        CachedCharacter = nil CachedHumanoid = nil CachedHRP = nil CachedNoclipParts = {}
    end)

    local NoclipEnabled = false
    local noclipConnection
    Main:Toggle({
        Title = "Noclip", Default = false,
        Callback = function(s)
            NoclipEnabled = s
            if noclipConnection then noclipConnection:Disconnect() noclipConnection = nil end
            if NoclipEnabled then
                if #CachedNoclipParts == 0 and CachedCharacter then rebuildNoclipParts(CachedCharacter) end
                noclipConnection = RunService.Stepped:Connect(function()
                    for i = 1, #CachedNoclipParts do
                        local part = CachedNoclipParts[i]
                        if part and part.Parent and part.CanCollide then part.CanCollide = false end
                    end
                end)
            end
        end
    })

    local tpwalking = nil
    local TPSpeed = 1
    Main:Slider({ Title = "TP Walk Speed", Min = 1, Max = 20, Default = 1, Callback = function(v) TPSpeed = v end })
    Main:Toggle({
        Title = "Enable TP Walk", Default = false,
        Callback = function(s)
            if tpwalking then tpwalking:Disconnect() tpwalking = nil end
            if s then
                tpwalking = RunService.Heartbeat:Connect(function(delta)
                    local hum, root = getMyParts()
                    if not (root and hum) then return end
                    if hum.MoveDirection.Magnitude > 0 then
                        root.CFrame = root.CFrame + (hum.MoveDirection * TPSpeed * delta * 10)
                    end
                end)
            end
        end
    })

    local WalkSpeedEnabled = false
    local WalkSpeedValue = 16
    local OriginalWalkSpeed = 16
    local Connection = nil
    local function GetHumanoid() return LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid") end
    local function ApplyWalkSpeed() local Hum = GetHumanoid() if Hum then Hum.WalkSpeed = WalkSpeedValue end end
    local function StopWalkSpeed() local Hum = GetHumanoid() if Hum then Hum.WalkSpeed = OriginalWalkSpeed end if Connection then Connection:Disconnect() Connection = nil end end
    local function StartWalkSpeed()
        local Hum = GetHumanoid()
        if Hum then OriginalWalkSpeed = Hum.WalkSpeed end
        ApplyWalkSpeed()
        if Connection then Connection:Disconnect() end
        Connection = RunService.Heartbeat:Connect(function() if WalkSpeedEnabled then ApplyWalkSpeed() end end)
    end
    Main:Slider({ Title = "WalkSpeed Value", Min = 16, Max = 1000, Default = 16, Callback = function(v) WalkSpeedValue = math.clamp(v, 16, 1000) if WalkSpeedEnabled then ApplyWalkSpeed() end end })
    Main:Toggle({ Title = "WalkSpeed", Default = false, Callback = function(v) WalkSpeedEnabled = v if WalkSpeedEnabled then StartWalkSpeed() else StopWalkSpeed() end end })
    LocalPlayer.CharacterAdded:Connect(function()
        if WalkSpeedEnabled then
            task.wait(1)
            local Hum = GetHumanoid()
            if Hum then OriginalWalkSpeed = Hum.WalkSpeed end
            ApplyWalkSpeed()
        end
    end)

    local TargetFlySpeed = 16
    local FLY_ENABLED = false
    local flyConnection
    Main:Slider({ Title = "Fly Speed", Min = 16, Max = 100, Default = 16, Callback = function(val) TargetFlySpeed = val end })
    Main:Toggle({
        Title = "Enable Fly", Default = false,
        Callback = function(state)
            FLY_ENABLED = state
            local function stopFly()
                if flyConnection then flyConnection:Disconnect() flyConnection = nil end
                local character = LocalPlayer.Character
                local hrp = character and character:FindFirstChild("HumanoidRootPart")
                local humanoid = character and character:FindFirstChildOfClass("Humanoid")
                if humanoid then humanoid.PlatformStand = false end
                if hrp then hrp.Anchored = false hrp.AssemblyAngularVelocity = Vector3.zero hrp.AssemblyLinearVelocity = Vector3.zero end
            end
            stopFly()
            if FLY_ENABLED then
                local camera = Workspace.CurrentCamera
                flyConnection = RunService.RenderStepped:Connect(function(dt)
                    local hrp = CachedHRP
                    local humanoid = CachedHumanoid
                    if not hrp or not hrp.Parent then
                        local character = LocalPlayer.Character
                        hrp = character and character:FindFirstChild("HumanoidRootPart")
                        humanoid = character and character:FindFirstChildOfClass("Humanoid")
                        CachedHRP = hrp CachedHumanoid = humanoid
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
                            if flyDirection.Magnitude > 0 then flyDirection = flyDirection.Unit end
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

    local jumpBoostValue = 50
    local jumpBoostEnabled = false
    local infJumpEnabled = false
    local jumpConn, jumpConn2 = nil, nil
    local lastInfJump = 0
    local function applyJumpBoost()
        pcall(function()
            local char = LocalPlayer.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if hum then
                hum.UseJumpPower = true
                hum.JumpPower = jumpBoostEnabled and jumpBoostValue or 50
            end
        end)
    end
    Main:Slider({ Title = "Jump Boost", Min = 50, Max = 300, Default = 50, Callback = function(v) jumpBoostValue = v if jumpBoostEnabled then applyJumpBoost() end end })
    Main:Toggle({ Title = "Jump Boost", Default = false, Callback = function(state) jumpBoostEnabled = state applyJumpBoost() end })

    local function tryJump()
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum then pcall(function() hum:ChangeState(Enum.HumanoidStateType.Jumping) end) end
    end

    local function doInfJump()
        if not infJumpEnabled then return end
        local now = tick()
        if now - lastInfJump < 0.15 then return end
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum and hum:GetState() == Enum.HumanoidStateType.Freefall and UserInputService:IsKeyDown(Enum.KeyCode.Space) then
            lastInfJump = now
            tryJump()
        end
    end

    Main:Toggle({
        Title = "Infinite Jump", Default = false,
        Callback = function(state)
            infJumpEnabled = state
            if jumpConn then jumpConn:Disconnect() jumpConn = nil end
            if jumpConn2 then jumpConn2:Disconnect() jumpConn2 = nil end
            lastInfJump = 0
            if infJumpEnabled then
                jumpConn = RunService.Heartbeat:Connect(doInfJump)
                jumpConn2 = UserInputService.InputBegan:Connect(function(input, processed)
                    if processed then return end
                    if input.KeyCode == Enum.KeyCode.Space then
                        local now = tick()
                        if now - lastInfJump < 0.15 then return end
                        local char = LocalPlayer.Character
                        local hum = char and char:FindFirstChildOfClass("Humanoid")
                        if hum and hum:GetState() ~= Enum.HumanoidStateType.Freefall then
                            lastInfJump = now
                            tryJump()
                        end
                    end
                end)
            end
        end
    })

    Main:Keybind({ Title = "Hide & Open", Default = Enum.KeyCode.Q, Callback = function() Window:Toggle() end })
end

local GameTab = Window:CreateTab({ Title = "Game", Icon = "gamepad-2" })
local GameFPS = GameTab:CreateSubTab({ Title = "FPS Boost", Icon = "zap", Default = true })
local Terrain = Workspace:FindFirstChildOfClass("Terrain")
local lowGfxEnabled = false
local lowGfxConns = {}
local lowGfxHb = nil
local lastQueue = 0
local queue = {}
local queueHead = 1
local queueTail = 0
local queued = setmetatable({}, { __mode = "k" })
local savedLighting = {}
local savedTerrain = {}
local savedObjects = setmetatable({}, { __mode = "k" })
local savedSky = {}
local function safeSet(obj, prop, value) pcall(function() obj[prop] = value end) end
local function applyLowGfxToObj(obj)
    if savedObjects[obj] or savedSky[obj] then return end
    if obj:IsA("BasePart") and not obj:IsA("Terrain") then
        local props = {}
        if obj.CastShadow then props.CastShadow = true obj.CastShadow = false end
        if obj.Material ~= Enum.Material.SmoothPlastic then props.Material = obj.Material obj.Material = Enum.Material.SmoothPlastic end
        if next(props) then savedObjects[obj] = props end
    elseif obj:IsA("Decal") or obj:IsA("Texture") then
        if obj.Transparency < 1 then savedObjects[obj] = { Transparency = obj.Transparency } obj.Transparency = 1 end
    elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Fire") or obj:IsA("Smoke") or obj:IsA("Sparkles") or obj:IsA("Beam") or obj:IsA("PostEffect") then
        if obj.Enabled then savedObjects[obj] = { Enabled = true } obj.Enabled = false end
    elseif obj:IsA("Atmosphere") or obj:IsA("Sky") then
        savedSky[obj] = obj.Parent
        obj.Parent = nil
    end
end
local function enqueue(obj)
    if queued[obj] or savedObjects[obj] or savedSky[obj] then return end
    queued[obj] = true
    queueTail += 1
    queue[queueTail] = obj
end
local function restoreLowGfx()
    local objs, sky = savedObjects, savedSky
    savedObjects = setmetatable({}, { __mode = "k" })
    savedSky = {}
    local n = 0
    for obj, props in pairs(objs) do
        for prop, value in pairs(props) do safeSet(obj, prop, value) end
        n += 1
        if n % 500 == 0 then task.wait() end
    end
    for obj, parent in pairs(sky) do safeSet(obj, "Parent", parent) end
end
local function applyTerrain(low)
    if not Terrain then return end
    if low then
        savedTerrain = {
            WaterWaveSize = Terrain.WaterWaveSize, WaterWaveSpeed = Terrain.WaterWaveSpeed,
            WaterReflectance = Terrain.WaterReflectance, WaterTransparency = Terrain.WaterTransparency
        }
        safeSet(Terrain, "WaterWaveSize", 0) safeSet(Terrain, "WaterWaveSpeed", 0)
        safeSet(Terrain, "WaterReflectance", 0) safeSet(Terrain, "WaterTransparency", 1)
        pcall(function() sethiddenproperty(Terrain, "Decoration", false) end)
    else
        for prop, value in pairs(savedTerrain) do safeSet(Terrain, prop, value) end
        table.clear(savedTerrain)
        pcall(function() sethiddenproperty(Terrain, "Decoration", true) end)
    end
end
GameFPS:Toggle({
    Title = "Low GFX", Default = false,
    Callback = function(state)
        lowGfxEnabled = state
        for _, c in ipairs(lowGfxConns) do c:Disconnect() end
        table.clear(lowGfxConns)
        if lowGfxHb then lowGfxHb:Disconnect() lowGfxHb = nil end
        queue = {} queueHead = 1 queueTail = 0
        queued = setmetatable({}, { __mode = "k" })
        if state then
            savedLighting = {
                GlobalShadows = Lighting.GlobalShadows, Brightness = Lighting.Brightness, ClockTime = Lighting.ClockTime,
                FogEnd = Lighting.FogEnd, FogStart = Lighting.FogStart, GeographicLatitude = Lighting.GeographicLatitude,
                OutdoorAmbient = Lighting.OutdoorAmbient, ShadowSoftness = Lighting.ShadowSoftness
            }
            Lighting.GlobalShadows = false Lighting.Brightness = 0 Lighting.ClockTime = 14
            Lighting.FogEnd = 100000 Lighting.FogStart = 0 Lighting.GeographicLatitude = 0
            Lighting.OutdoorAmbient = Color3.fromRGB(128, 128, 128) Lighting.ShadowSoftness = 0
            applyTerrain(true)
            lowGfxConns = { Workspace.DescendantAdded:Connect(enqueue), Lighting.DescendantAdded:Connect(enqueue) }
            lowGfxHb = RunService.Heartbeat:Connect(function()
                if not lowGfxEnabled then return end
                local now = tick()
                if now - lastQueue < 0.1 then return end
                lastQueue = now
                local count = 0
                while queueHead <= queueTail and count < 300 do
                    local obj = queue[queueHead]
                    queue[queueHead] = nil
                    queueHead += 1
                    queued[obj] = nil
                    if obj.Parent then applyLowGfxToObj(obj) end
                    count += 1
                end
                if queueHead > queueTail then queue = {} queueHead = 1 queueTail = 0 end
            end)
            task.spawn(function()
                local descendants = Workspace:GetDescendants()
                for i = 1, #descendants do
                    if not lowGfxEnabled then break end
                    enqueue(descendants[i])
                    if i % 2000 == 0 then task.wait() end
                end
                local lightDescendants = Lighting:GetDescendants()
                for i = 1, #lightDescendants do
                    if not lowGfxEnabled then break end
                    enqueue(lightDescendants[i])
                end
            end)
        else
            for prop, value in pairs(savedLighting) do safeSet(Lighting, prop, value) end
            table.clear(savedLighting)
            applyTerrain(false)
            task.spawn(restoreLowGfx)
        end
    end
})

local disableBloodEnabled = false
local bloodConn = nil
local savedBloodCache = nil
GameFPS:Toggle({
    Title = "Disable Blood", Default = false,
    Callback = function(state)
        disableBloodEnabled = state
        if bloodConn then bloodConn:Disconnect() bloodConn = nil end
        if state then
            local bloodCache = Workspace:FindFirstChild("BloodCache")
            if bloodCache then savedBloodCache = bloodCache bloodCache.Parent = nil end
            bloodConn = Workspace.DescendantAdded:Connect(function(obj)
                if not disableBloodEnabled then return end
                if obj.Name == "BloodCache" then obj.Parent = nil end
            end)
        else
            if savedBloodCache then savedBloodCache.Parent = Workspace savedBloodCache = nil end
        end
    end
})

local disableBulletEnabled = false
local bulletConnection = nil
GameFPS:Toggle({
    Title = "Disable Bullet", Default = false,
    Callback = function(state)
        disableBulletEnabled = state
        if bulletConnection then bulletConnection:Disconnect() bulletConnection = nil end
        if not disableBulletEnabled then return end
        local camera = Workspace.CurrentCamera
        if not camera then return end
        for _, child in ipairs(camera:GetChildren()) do child:Destroy() end
        bulletConnection = camera.ChildAdded:Connect(function(child)
            if disableBulletEnabled then child:Destroy() end
        end)
    end
})

local GameMain = GameTab:CreateSubTab({ Title = "Main", Icon = "gamepad-2", Default = false })
local autoPickupEnabled = false
local pickupConnection = nil
local pickupDebounce = false
GameMain:Toggle({
    Title = "Auto Pick Up Baby", Default = false,
    Callback = function(state)
        autoPickupEnabled = state
        if pickupConnection then pickupConnection:Disconnect() pickupConnection = nil end
        if not autoPickupEnabled then return end
        pickupConnection = RunService.Heartbeat:Connect(function()
            if not autoPickupEnabled or pickupDebounce then return end
            local char = LocalPlayer.Character
            if not char then return end
            if char:FindFirstChild("Baby", true) then return end
            for _, model in ipairs(Workspace:GetChildren()) do
                if model.Name == "BabyPickup" then
                    local prompt = model:FindFirstChild("PickupPrompt", true)
                    if prompt and prompt.Enabled then
                        pickupDebounce = true
                        pcall(function()
                            if fireproximityprompt then fireproximityprompt(prompt)
                            else prompt:InputHoldBegin() task.wait(prompt.HoldDuration + 0.05) prompt:InputHoldEnd() end
                        end)
                        task.wait(1)
                        pickupDebounce = false
                        break
                    end
                end
            end
        end)
    end
})

local babyEspEnabled = false
local babyEspConns = {}
local babyHighlights = {}

local function addBabyEsp(model)
    if not model or babyHighlights[model] then return end
    local part = model:FindFirstChildWhichIsA("BasePart", true)
    if not part then
        local conn
        conn = model.DescendantAdded:Connect(function(child)
            if child:IsA("BasePart") then
                conn:Disconnect()
                addBabyEsp(model)
            end
        end)
        task.delay(3, function()
            if conn then conn:Disconnect() end
        end)
        return
    end
    local hl = Instance.new("Highlight")
    hl.Name = "BabyESP_HL"
    hl.FillColor = Color3.fromRGB(0, 191, 255)
    hl.OutlineColor = Color3.fromRGB(0, 191, 255)
    hl.FillTransparency = 0.5
    hl.OutlineTransparency = 0
    hl.Adornee = model
    hl.Parent = model
    local bb = Instance.new("BillboardGui")
    bb.Name = "BabyESP_BB"
    bb.Size = UDim2.new(0, 60, 0, 20)
    bb.StudsOffset = Vector3.new(0, 3, 0)
    bb.AlwaysOnTop = true
    bb.Adornee = part
    bb.Parent = model
    local tl = Instance.new("TextLabel")
    tl.Size = UDim2.fromScale(1, 1)
    tl.BackgroundTransparency = 1
    tl.Text = "Baby"
    tl.TextColor3 = Color3.fromRGB(0, 191, 255)
    tl.TextStrokeTransparency = 1
    tl.TextScaled = false
    tl.TextSize = 13
    tl.Font = Enum.Font.GothamBold
    tl.Parent = bb
    babyHighlights[model] = { hl, bb }
end

local function removeBabyEsp(model)
    local data = babyHighlights[model]
    if not data then return end
    for _, inst in ipairs(data) do
        pcall(function() inst:Destroy() end)
    end
    babyHighlights[model] = nil
end

GameMain:Toggle({
    Title = "ESP Baby Pickup",
    Default = false,
    Callback = function(state)
        babyEspEnabled = state
        for _, c in ipairs(babyEspConns) do c:Disconnect() end
        table.clear(babyEspConns)
        if state then
            for _, m in ipairs(Workspace:GetChildren()) do
                if m.Name == "BabyPickup" then addBabyEsp(m) end
            end
            babyEspConns[#babyEspConns + 1] = Workspace.ChildAdded:Connect(function(child)
                if not babyEspEnabled then return end
                if child.Name == "BabyPickup" then addBabyEsp(child) end
            end)
        else
            for model in pairs(babyHighlights) do
                removeBabyEsp(model)
            end
            table.clear(babyHighlights)
        end
    end
})

local GameTarget = GameTab:CreateSubTab({ Title = "Target", Icon = "crosshair", Default = false })

GameTarget:Section("Teleport")
local tpSelected = nil

GameTarget:BoxDropdown({
    Title = "Select Player",
    SearchBar = true,
    PlayerList = true,
    IncludeSelf = false,
    Callback = function(name)
        if typeof(name) == "table" then tpSelected = name[1] else tpSelected = name end
    end
})

GameTarget:Button({
    Title = "Teleport",
    Callback = function()
        task.spawn(function()
            pcall(function()
                local target = tpSelected and Players:FindFirstChild(tostring(tpSelected))
                local targetRoot = target and target.Character and target.Character:FindFirstChild("HumanoidRootPart")
                if not targetRoot then return end
                local char = LocalPlayer.Character
                local root = char and char:FindFirstChild("HumanoidRootPart")
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                if not root then return end
                root.AssemblyLinearVelocity = Vector3.zero
                root.AssemblyAngularVelocity = Vector3.zero
                if hum then hum:ChangeState(Enum.HumanoidStateType.GettingUp) end
                root.CFrame = targetRoot.CFrame * CFrame.new(0, 0, 3)
            end)
        end)
    end
})

GameTarget:Section("View")
local viewSelected = nil
local viewOrigSubject = nil
local viewConn = nil

GameTarget:BoxDropdown({
    Title = "Select Player",
    SearchBar = true,
    PlayerList = true,
    IncludeSelf = false,
    Callback = function(name)
        if typeof(name) == "table" then viewSelected = name[1] else viewSelected = name end
    end
})

GameTarget:Toggle({
    Title = "View Player",
    Default = false,
    Callback = function(state)
        local cam = Workspace.CurrentCamera
        if not cam then return end
        if viewConn then viewConn:Disconnect() viewConn = nil end
        if state then
            viewOrigSubject = cam.CameraSubject
            viewConn = RunService.Heartbeat:Connect(function()
                local target = viewSelected and Players:FindFirstChild(tostring(viewSelected))
                local hum = target and target.Character and target.Character:FindFirstChildOfClass("Humanoid")
                if hum then
                    cam.CameraSubject = hum
                    cam.CameraType = Enum.CameraType.Custom
                end
            end)
        else
            cam.CameraSubject = viewOrigSubject or LocalPlayer.Character
            viewOrigSubject = nil
        end
    end
})

GameTarget:Section("Follow")
local followSelected = nil
local followConn = nil
local followTarget = nil
local followLastScan = 0
local followLastJump = 0

GameTarget:BoxDropdown({
    Title = "Select Player",
    SearchBar = true,
    PlayerList = true,
    IncludeSelf = false,
    Callback = function(name)
        if typeof(name) == "table" then followSelected = name[1] else followSelected = name end
        followTarget = nil
    end
})

local function resolveFollowTarget()
    if not followSelected then return nil end
    local plr = Players:FindFirstChild(tostring(followSelected))
    if not plr then return nil end
    local char = plr.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if hum and root and hum.Health > 0 then return plr end
    return nil
end

GameTarget:Toggle({
    Title = "Follow Player",
    Default = false,
    Callback = function(state)
        if followConn then followConn:Disconnect() followConn = nil end
        followTarget = nil
        followLastScan = 0
        followLastJump = 0
        if not state then return end
        followConn = RunService.Heartbeat:Connect(function(dt)
            local hum, root = getMyParts()
            if not (hum and root) then return end
            if root.Anchored then root.Anchored = false end
            local now = tick()
            local targetRoot = followTarget and followTarget.Character
                and followTarget.Character:FindFirstChild("HumanoidRootPart")
            if not targetRoot then
                followTarget = nil
                if now - followLastScan >= 0.2 then
                    followLastScan = now
                    followTarget = resolveFollowTarget()
                    if followTarget then
                        targetRoot = followTarget.Character:FindFirstChild("HumanoidRootPart")
                        followLastJump = 0
                    end
                end
            end
            if not targetRoot then return end
            local behind = (targetRoot.CFrame * CFrame.new(0, 0, 4)).Position
            local goal = CFrame.lookAt(behind, targetRoot.Position)
            local dist = (root.Position - behind).Magnitude
            if dist > 60 then
                if now - followLastJump >= 0.5 then
                    followLastJump = now
                    safeTeleport(goal)
                end
            else
                root.AssemblyLinearVelocity = Vector3.zero
                root.AssemblyAngularVelocity = Vector3.zero
                root.CFrame = root.CFrame:Lerp(goal, math.min(dt * 12, 1))
            end
        end)
    end
})

local CombatTab = Window:CreateTab({ Title = "Combat", Icon = "crosshair" })
local CombatWeapons = CombatTab:CreateSubTab({ Title = "Weapons", Icon = "sword", Default = true })
local CombatGun = CombatTab:CreateSubTab({ Title = "Gun", Icon = "crosshair", Default = false })
local CombatHitbox = CombatTab:CreateSubTab({ Title = "Hitbox", Icon = "box", Default = false })

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LocalPlayer = Players.LocalPlayer

-- ==========================================
-- 1. WEAPONS (Auto Attack)
-- ==========================================
local function createAutoSlashToggle(toolName, title)
    local enabled = false
    local conn = nil
    local lastSlash = 0
    local delay = 0.15

    CombatWeapons:Toggle({
        Title = title,
        Default = false,
        Callback = function(state)
            enabled = state
            if conn then conn:Disconnect() conn = nil end

            if enabled then
                conn = RunService.Heartbeat:Connect(function()
                    if not enabled then return end
                    if tick() - lastSlash < delay then return end
                    lastSlash = tick()

                    local char = LocalPlayer.Character
                    if not char then return end
                    local tool = char:FindFirstChild(toolName)
                    if tool then
                        pcall(function() tool:Activate() end)
                    end
                end)
            end
        end
    })
end

createAutoSlashToggle("Fork", "Auto Attack (Fork)")
createAutoSlashToggle("Knife", "Auto Attack (Knife)")
createAutoSlashToggle("Slap", "Auto Attack (Punch)")

-- ==========================================
-- 2. GUN (Aura Kill & Take Gun)
-- ==========================================
local currentRange = 25
CombatGun:Slider({
    Title = "Combat Range", Min = 0, Max = 1000, Default = 25,
    Callback = function(v) currentRange = v end
})

local HardcodedWhitelist = {
    ["Chota258"] = true,
    ["999jus999"] = true,
    ["Jus07tine29"] = true
}

local SafePlayers = {}
CombatGun:BoxDropdown({
    Title = "Whitelisted (Safe from Aura)",
    SearchBar = true, PlayerList = true, Multi = true,
    Callback = function(list)
        local set = {}
        if type(list) == "table" then
            for _, name in ipairs(list) do set[name] = true end
        end
        SafePlayers = set
    end
})

local auraKillActive = false
local auraKillConn = nil
local lastAuraKill = 0 -- DITO ANG FIX PARA SA PING

CombatGun:Toggle({
    Title = "Aura Kill (Throttled)",
    Default = false,
    Callback = function(state)
        auraKillActive = state
        if auraKillConn then auraKillConn:Disconnect() auraKillConn = nil end
        if not auraKillActive then return end

        local weaponFired = ReplicatedStorage:FindFirstChild("Local") 
            and ReplicatedStorage.Local:FindFirstChild("GunSystem") 
            and ReplicatedStorage.Local.GunSystem:FindFirstChild("Network") 
            and ReplicatedStorage.Local.GunSystem.Network:FindFirstChild("WeaponFired")
            
        local weaponHit = ReplicatedStorage:FindFirstChild("Local") 
            and ReplicatedStorage.Local:FindFirstChild("GunSystem") 
            and ReplicatedStorage.Local.GunSystem:FindFirstChild("Network") 
            and ReplicatedStorage.Local.GunSystem.Network:FindFirstChild("WeaponHit")

        auraKillConn = RunService.Heartbeat:Connect(function()
            if not auraKillActive then return end
            
            -- FIX: 0.25 seconds cooldown. Hindi na mag-spam ng remote bawat frame.
            if tick() - lastAuraKill < 0.25 then return end
            lastAuraKill = tick()

            local char = LocalPlayer.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            if not hrp or not weaponFired or not weaponHit then return end

            local backpack = LocalPlayer:FindFirstChild("Backpack")
            local weapon = char:FindFirstChildWhichIsA("Tool") 
                        or (backpack and backpack:FindFirstChild("MPS-5")) 
                        or (backpack and backpack:FindFirstChildWhichIsA("Tool"))

            if not weapon then return end

            for _, target in ipairs(Players:GetPlayers()) do
                if target ~= LocalPlayer and target.Character 
                   and not SafePlayers[target.Name] 
                   and not HardcodedWhitelist[target.Name] then
                    
                    local tChar = target.Character
                    local tHrp = tChar:FindFirstChild("HumanoidRootPart")
                    local tHumanoid = tChar:FindFirstChildOfClass("Humanoid")
                    local tTorso = tChar:FindFirstChild("UpperTorso") or tChar:FindFirstChild("Torso")
                    
                    if tHrp and tHumanoid and tHumanoid.Health > 0 and tTorso then
                        local dist = (tHrp.Position - hrp.Position).Magnitude
                        if dist <= currentRange then
                            pcall(function()
                                weaponFired:FireServer(weapon, {tHrp.Position, Vector3.new(0, 0, -1), Vector2.new(0, 1)})
                                weaponHit:FireServer(weapon, {p = tTorso.Position, pid = 1, part = tTorso, d = dist, maxDist = dist, h = tHumanoid, m = Enum.Material.Plastic, n = Vector3.new(0, 1, 0), t = 0.42185773238282009, sid = 1})
                            end)
                        end
                    end
                end
            end
        end)
    end
})

CombatGun:Section("Take Guns")
local Shared = ReplicatedStorage:WaitForChild("Shared", 5)
local WeaponsFolder = Shared and Shared:WaitForChild("Weapons", 5)
local SelectedWeapon = nil
local ClonedWeapons = setmetatable({}, {__mode = "k"})

local function GetWeaponOptions()
    local options = {}
    if WeaponsFolder then
        for _, tool in ipairs(WeaponsFolder:GetChildren()) do
            if tool:IsA("Tool") then table.insert(options, { Text = tool.Name, Tool = tool }) end
        end
    end
    return options
end

CombatGun:BoxDropdown({
    Title = "Select Weapon", SearchBar = true, Options = GetWeaponOptions(), Default = "Select Weapon",
    Callback = function(selected) SelectedWeapon = selected end
})

CombatGun:Button({
    Title = "Take Gun",
    Callback = function()
        if not SelectedWeapon or SelectedWeapon == "Select Weapon" then return end
        task.spawn(function()
            local weapon = WeaponsFolder and WeaponsFolder:FindFirstChild(SelectedWeapon)
            if weapon and weapon:IsA("Tool") then
                local backpack = LocalPlayer:FindFirstChild("Backpack")
                if backpack then
                    local clonedWeapon = weapon:Clone()
                    ClonedWeapons[clonedWeapon] = true
                    clonedWeapon.Parent = backpack
                end
            end
        end)
    end
})

CombatGun:Button({
    Title = "Delete Equipped Gun",
    Callback = function()
        task.spawn(function()
            local char = LocalPlayer.Character
            if not char then return end
            for _, tool in ipairs(char:GetChildren()) do
                if tool:IsA("Tool") and ClonedWeapons[tool] then
                    tool:Destroy()
                    ClonedWeapons[tool] = nil
                end
            end
        end)
    end
})

local HitboxConfig = {
    Names = {}, Size = 10, SelectedPlayer = false, Player = false, 
    Guard = false, Detective = false, Frontman = false, 
    BabyCarrier = false, Glassmaker = false
}

local OriginalProperties = setmetatable({}, {__mode = "k"})
local updateAccumulator = 0
local hitboxConnection = nil

local function ValidName(name)
    if type(name) ~= "string" then return false end
    for _, player in ipairs(Players:GetPlayers()) do
        if player.Name == name then return true end
    end
    return false
end

local function HitboxRestore(root)
    local original = OriginalProperties[root]
    if not original then return end
    if root.Parent then
        root.Size = original.Size
        root.Transparency = original.Transparency
        root.Color = original.Color
        root.Material = original.Material
        root.CanCollide = original.CanCollide
    end
    OriginalProperties[root] = nil
end

local function HitboxRestoreAll()
    for root in pairs(OriginalProperties) do HitboxRestore(root) end
end

local function GetHitboxType(player, character)
    local teamName = player.Team and player.Team.Name or "NoTeam"
    if character:FindFirstChild("BabyBack", true) then return "BabyCarrier" end
    if player:GetAttribute("IsFrontman") or teamName == "Frontman" then return "Frontman" end
    if character:FindFirstChild("Glassmaker", true) then return "Glassmaker" end
    if teamName == "Guard" then return "Guard" end
    if teamName == "Detective" then return "Detective" end
    if teamName == "Player" then return "Player" end
end

local function UpdateHitbox(player)
    if HardcodedWhitelist[player.Name] then
        local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        if root then HitboxRestore(root) end
        return
    end

    local character = player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")

    if not root or not humanoid or humanoid.Health <= 0 then
        if root then HitboxRestore(root) end
        return
    end

    local hitboxType = GetHitboxType(player, character)
    local isSelected = HitboxConfig.SelectedPlayer and (HitboxConfig.Names[player.Name] or HitboxConfig.Names[player.UserId])
    local categoryEnabled = hitboxType and HitboxConfig[hitboxType]

    if not (isSelected or categoryEnabled) then
        HitboxRestore(root)
        return
    end

    if not OriginalProperties[root] then
        OriginalProperties[root] = {
            Size = root.Size, Transparency = root.Transparency, Color = root.Color, Material = root.Material, CanCollide = root.CanCollide
        }
    end

    local targetSize = Vector3.new(HitboxConfig.Size, HitboxConfig.Size, HitboxConfig.Size)
    if root.Size ~= targetSize then root.Size = targetSize end
    if root.Transparency ~= 0.9 then root.Transparency = 0.9 end
    if root.Color ~= Color3.fromRGB(0, 100, 255) then root.Color = Color3.fromRGB(0, 100, 255) end
    if root.Material ~= Enum.Material.Neon then root.Material = Enum.Material.Neon end
    if root.CanCollide then root.CanCollide = false end
end

hitboxConnection = RunService.Heartbeat:Connect(function(dt)
    updateAccumulator += dt
    if updateAccumulator < 0.2 then return end
    updateAccumulator = 0

    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then UpdateHitbox(player) end
    end
    for root in pairs(OriginalProperties) do
        if not root.Parent then OriginalProperties[root] = nil end
    end
end)

CombatHitbox:BoxDropdown({
    Title = "Select Players for Hitbox", SearchBar = true, PlayerList = true, Multi = true,
    Callback = function(list)
        local set = {}
        if type(list) == "table" then
            for _, name in ipairs(list) do if ValidName(name) then set[name] = true end end
        end
        HitboxConfig.Names = set
    end
})

CombatHitbox:Slider({
    Title = "Hitbox Size", Min = 10, Max = 1000, Default = 10,
    Callback = function(value) HitboxConfig.Size = math.clamp(value, 10, 1000) end
})

CombatHitbox:Toggle({
    Title = "Hitbox Selected Player", Default = false,
    Callback = function(state)
        HitboxConfig.SelectedPlayer = state
        if not state then
            for root in pairs(OriginalProperties) do
                local char = root.Parent
                if char then
                    local plr = Players:GetPlayerFromCharacter(char)
                    if plr and HitboxConfig.Names[plr.Name] then HitboxRestore(root) end
                end
            end
        end
    end
})

local function AddHitboxToggle(title, key)
    CombatHitbox:Toggle({
        Title = title, Default = false,
        Callback = function(state)
            HitboxConfig[key] = state
            if not state then
                for root in pairs(OriginalProperties) do
                    local char = root.Parent
                    if char then
                        local plr = Players:GetPlayerFromCharacter(char)
                        if plr and GetHitboxType(plr, char) == key then HitboxRestore(root) end
                    end
                end
            end
        end
    })
end

AddHitboxToggle("Hitbox Player", "Player")
AddHitboxToggle("Hitbox Guard", "Guard")
AddHitboxToggle("Hitbox Detective", "Detective")
AddHitboxToggle("Hitbox Frontman", "Frontman")
AddHitboxToggle("Hitbox Baby Carrier", "BabyCarrier")
AddHitboxToggle("Hitbox Glassmaker", "Glassmaker")

Players.PlayerRemoving:Connect(function(player)
    local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    if root then HitboxRestore(root) end
end)

do
    local ESPTab = Window:CreateTab({ Title = "ESP", Icon = "eye" })
    local ESPMain = ESPTab:CreateSubTab({ Title = "Main", Icon = "house", Default = true })
    local ESPConfig = { Player = false, Guard = false, Detective = false, Frontman = false, BabyCarrier = false, Glassmaker = false }
    local ESPColors = {
        Player = Color3.fromRGB(255, 255, 255), Guard = Color3.fromRGB(255, 105, 180),
        Detective = Color3.fromRGB(255, 215, 0), Frontman = Color3.fromRGB(255, 0, 255),
        BabyCarrier = Color3.fromRGB(255, 215, 0), Glassmaker = Color3.fromRGB(255, 215, 0)
    }
    local activeHighlights = setmetatable({}, { __mode = "k" })
    local activeBillboards = setmetatable({}, { __mode = "k" })
    local updateAccumulator = 0
    local function clearESP(char)
        if not char then return end
        if activeHighlights[char] then
            for _, hl in pairs(activeHighlights[char]) do hl:Destroy() end
            activeHighlights[char] = nil
        end
        if activeBillboards[char] then
            for _, bb in pairs(activeBillboards[char]) do bb:Destroy() end
            activeBillboards[char] = nil
        end
    end
    local function createESP(char, espKey, color, text)
        activeHighlights[char] = activeHighlights[char] or {}
        activeBillboards[char] = activeBillboards[char] or {}
        local hl = activeHighlights[char][espKey]
        if not hl or not hl.Parent then
            hl = Instance.new("Highlight")
            hl.Name = espKey .. "ESP"
            hl.FillColor = color hl.OutlineColor = color
            hl.FillTransparency = 0.5 hl.OutlineTransparency = 0
            hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            hl.Adornee = char hl.Parent = char
            activeHighlights[char][espKey] = hl
        else
            hl.FillColor = color hl.OutlineColor = color
        end
        local root = char:FindFirstChild("HumanoidRootPart")
        if not root then return end
        local bb = activeBillboards[char][espKey]
        if not bb or not bb.Parent then
            if bb then bb:Destroy() end
            bb = Instance.new("BillboardGui")
            bb.Name = espKey .. "BB"
            bb.Size = UDim2.new(0, 200, 0, 50)
            bb.StudsOffset = Vector3.new(0, 3, 0)
            bb.AlwaysOnTop = true
            bb.Parent = root
            local tl = Instance.new("TextLabel")
            tl.Name = "TextLabel"
            tl.Size = UDim2.new(1, 0, 1, 0)
            tl.BackgroundTransparency = 1
            tl.TextStrokeTransparency = 0
            tl.TextColor3 = color
            tl.TextSize = 13
            tl.Font = Enum.Font.FredokaOne
            tl.Parent = bb
            activeBillboards[char][espKey] = bb
        end
        local tl = bb:FindFirstChild("TextLabel")
        if tl then tl.TextColor3 = color tl.Text = text end
    end
    local function removeESP(char, espKey)
        if activeHighlights[char] and activeHighlights[char][espKey] then
            activeHighlights[char][espKey]:Destroy() activeHighlights[char][espKey] = nil
        end
        if activeBillboards[char] and activeBillboards[char][espKey] then
            activeBillboards[char][espKey]:Destroy() activeBillboards[char][espKey] = nil
        end
    end
    ESPMain:ColorPicker({ Title = "Player Color", Default = ESPColors.Player, Callback = function(color) ESPColors.Player = color end })
    ESPMain:ColorPicker({ Title = "Guard Color", Default = ESPColors.Guard, Callback = function(color) ESPColors.Guard = color end })
    ESPMain:ColorPicker({ Title = "Detective Color", Default = ESPColors.Detective, Callback = function(color) ESPColors.Detective = color end })
    ESPMain:ColorPicker({ Title = "Frontman Color", Default = ESPColors.Frontman, Callback = function(color) ESPColors.Frontman = color end })
    ESPMain:ColorPicker({ Title = "Baby Carrier Color", Default = ESPColors.BabyCarrier, Callback = function(color) ESPColors.BabyCarrier = color end })
    ESPMain:ColorPicker({ Title = "Glassmaker Color", Default = ESPColors.Glassmaker, Callback = function(color) ESPColors.Glassmaker = color end })
    ESPMain:Toggle({ Title = "ESP Player", Default = false, Callback = function(state) ESPConfig.Player = state end })
    ESPMain:Toggle({ Title = "ESP Guard", Default = false, Callback = function(state) ESPConfig.Guard = state end })
    ESPMain:Toggle({ Title = "ESP Detective", Default = false, Callback = function(state) ESPConfig.Detective = state end })
    ESPMain:Toggle({ Title = "ESP Frontman", Default = false, Callback = function(state) ESPConfig.Frontman = state end })
    ESPMain:Toggle({ Title = "ESP Baby Carrier", Default = false, Callback = function(state) ESPConfig.BabyCarrier = state end })
    ESPMain:Toggle({ Title = "ESP Glassmaker", Default = false, Callback = function(state) ESPConfig.Glassmaker = state end })
    RunService.Heartbeat:Connect(function(dt)
        local anyEnabled = ESPConfig.Player or ESPConfig.Guard or ESPConfig.Detective or ESPConfig.Frontman or ESPConfig.BabyCarrier or ESPConfig.Glassmaker
        if not anyEnabled then
            for _, plr in ipairs(Players:GetPlayers()) do
                if plr ~= LocalPlayer then clearESP(plr.Character) end
            end
            return
        end
        updateAccumulator += dt
        if updateAccumulator < 0.2 then return end
        updateAccumulator = 0
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer then
                local char = plr.Character
                if not char then continue end
                local root = char:FindFirstChild("HumanoidRootPart")
                local hum = char:FindFirstChildOfClass("Humanoid")
                if not root or not hum then continue end
                local teamName = plr.Team and plr.Team.Name or "NoTeam"
                local isPlayerTeam = (teamName == "Player")
                local isGuard = (teamName == "Guard")
                local isDetective = (teamName == "Detective")
                local isFrontman = plr:GetAttribute("IsFrontman") or (teamName == "Frontman")
                local babyBack = char:FindFirstChild("BabyBack", true)
                local glassmaker = char:FindFirstChild("Glassmaker", true)
                local hpText = "\n" .. plr.Name .. " | " .. math.floor(hum.Health) .. " HP"
                local label, color, espKey = nil, nil, nil
                if glassmaker and babyBack then
                    if ESPConfig.Glassmaker and ESPConfig.BabyCarrier then label = "Glassmaker|Baby" color = ESPColors.Glassmaker espKey = "Glassmaker"
                    elseif ESPConfig.Glassmaker then label = "Glassmaker" color = ESPColors.Glassmaker espKey = "Glassmaker"
                    elseif ESPConfig.BabyCarrier then label = "Carried Baby" color = ESPColors.BabyCarrier espKey = "BabyCarrier" end
                elseif glassmaker then
                    if ESPConfig.Glassmaker then label = "Glassmaker" color = ESPColors.Glassmaker espKey = "Glassmaker" end
                elseif babyBack then
                    if ESPConfig.BabyCarrier then label = "Carried Baby" color = ESPColors.BabyCarrier espKey = "BabyCarrier" end
                elseif isFrontman and isGuard then
                    if ESPConfig.Frontman and ESPConfig.Guard then label = "Frontman|Guard" color = ESPColors.Frontman espKey = "Frontman"
                    elseif ESPConfig.Frontman then label = "Frontman" color = ESPColors.Frontman espKey = "Frontman"
                    elseif ESPConfig.Guard then label = "Guard" color = ESPColors.Guard espKey = "Guard" end
                elseif isFrontman then
                    if ESPConfig.Frontman then label = "Frontman" color = ESPColors.Frontman espKey = "Frontman" end
                elseif isGuard then
                    if ESPConfig.Guard then label = "Guard" color = ESPColors.Guard espKey = "Guard" end
                elseif isDetective then
                    if ESPConfig.Detective then label = "Detective" color = ESPColors.Detective espKey = "Detective" end
                elseif isPlayerTeam then
                    if ESPConfig.Player then label = "Player" color = ESPColors.Player espKey = "Player" end
                end
                if label then
                    createESP(char, espKey, color, label .. hpText)
                    for _, key in ipairs({ "Player", "Guard", "Detective", "Frontman", "BabyCarrier", "Glassmaker" }) do
                        if key ~= espKey then removeESP(char, key) end
                    end
                else
                    for _, key in ipairs({ "Player", "Guard", "Detective", "Frontman", "BabyCarrier", "Glassmaker" }) do
                        removeESP(char, key)
                    end
                end
            end
        end
    end)
    Players.PlayerRemoving:Connect(function(plr) clearESP(plr.Character) end)
end

local PlayerGame = Window:CreateTab({ Title = "Player GamePlay", Icon = "play" })

do
    local PlayerGameRLGL = PlayerGame:CreateSubTab({ Title = "RL & GL", Icon = "siren", Default = true })
    local NORMAL_SPEED = 16
    PlayerGameRLGL:Toggle({ Title = "God Mode", Default = false, Callback = function(state) godModeEnabled = state end })
    local function getFinishLine()
        local map = Workspace:FindFirstChild("Map")
        local rlgl = map and map:FindFirstChild("RedLightGreenLight")
        local innerMap = rlgl and rlgl:FindFirstChild("Map")
        return innerMap and innerMap:FindFirstChild("FinishLine")
    end
    local function dismountCarry()
        if LocalPlayer:GetAttribute("CarryStatus") then
            local r = ReplicatedStorage:FindFirstChild("Remotes")
            r = r and r:FindFirstChild("RLGL")
            if r then pcall(function() r:InvokeServer("CarryDismountRequest") end) end
            task.wait(0.4)
        end
    end
    local autoPlayEnabled = false
    local rlglConnection = nil
    PlayerGameRLGL:Toggle({
        Title = "Auto Play", Default = false,
        Callback = function(state)
            autoPlayEnabled = state
            if rlglConnection then rlglConnection:Disconnect() rlglConnection = nil end
            if not autoPlayEnabled then
                local hum, root = getMyParts()
                if hum and root then hum.WalkSpeed = NORMAL_SPEED hum:MoveTo(root.Position) end
                return
            end
            local finishLine = getFinishLine()
            if not finishLine then return end
            local finishPos = finishLine:GetPivot().Position
            rlglConnection = RunService.Heartbeat:Connect(function()
                if not autoPlayEnabled then return end
                local hum, root = getMyParts()
                if not (hum and root) then return end
                if Workspace:GetAttribute("RLGL_RedLight") then
                    if hum.WalkSpeed ~= 0 then hum.WalkSpeed = 0 hum:MoveTo(root.Position) end
                else
                    if hum.WalkSpeed ~= NORMAL_SPEED then hum.WalkSpeed = NORMAL_SPEED end
                    hum:MoveTo(finishPos)
                end
            end)
        end
    })
    local InjuredSection = PlayerGameRLGL:SectionUI({ Title = "Injured Players", Icon = "cross", Open = false })
    local selectedInjured = nil
    InjuredSection:BoxDropdown({
        Title = "Injured Players", SearchBar = true, PlayerList = true,
        PlayerFilter = function(plr)
            local hit = plr:GetAttribute("RLGL_HitTracker")
            return hit ~= nil and hit >= 1 and hit <= 2
        end,
        PlayerWatch = { "RLGL_HitTracker" },
        Callback = function(name) selectedInjured = name end
    })
    InjuredSection:Button({
        Title = "Teleport To Player",
        Callback = function()
            task.spawn(function()
                dismountCarry()
                local target = selectedInjured and Players:FindFirstChild(selectedInjured)
                local targetRoot = target and target.Character and target.Character:FindFirstChild("HumanoidRootPart")
                if not targetRoot then return end
                safeTeleport(targetRoot.CFrame * CFrame.new(0, 0, 3))
            end)
        end
    })
    InjuredSection:Button({
        Title = "Teleport To Finish Line",
        Callback = function()
            task.spawn(function()
                dismountCarry()
                local finishLine = getFinishLine()
                if not finishLine then return end
                safeTeleport(CFrame.new(finishLine:GetPivot().Position + Vector3.new(0, 5, 0)))
            end)
        end
    })
end

do
    local PlayerGameHoneycomb = PlayerGame:CreateSubTab({ Title = "Honeycomb", Icon = "hexagon", Default = false })
    PlayerGameHoneycomb:Button({
        Title = "Auto Win Honeycomb",
        Callback = function()
            task.spawn(function()
                if not LocalPlayer:GetAttribute("HONEYCOMB_START_CUTTING") then
                    LocalPlayer:GetAttributeChangedSignal("HONEYCOMB_START_CUTTING"):Wait()
                end
                local honeycombGui = LocalPlayer.PlayerGui:FindFirstChild("Honeycomb")
                if not honeycombGui then return end
                local shapeValue = honeycombGui:FindFirstChild("Shape")
                local connection = honeycombGui:FindFirstChild("Connection")
                if shapeValue and connection then
                    local shapeModel = shapeValue.Value
                    local path = shapeModel and shapeModel:FindFirstChild("Path")
                    if path then
                        local allParts = {}
                        for _, part in ipairs(path:GetChildren()) do
                            if not part:GetAttribute("Completed") then
                                part.Transparency = 0
                                table.insert(allParts, part)
                            end
                        end
                        for i = 1, #allParts, 10 do
                            pcall(function()
                                connection:FireServer({ table.unpack(allParts, i, math.min(i + 9, #allParts)) })
                            end)
                            task.wait(0.05)
                        end
                    end
                end
            end)
        end
    })
end

do
    local PlayerGameNightBrawl = PlayerGame:CreateSubTab({ Title = "NightBrawl", Icon = "swords", Default = false })
    local safeZoneEnabled = false
    local safeZoneOrigin = nil
    PlayerGameNightBrawl:Toggle({
        Title = "Safe Zone", Default = false,
        Callback = function(state)
            safeZoneEnabled = state
            if state then
                local _, root = getMyParts()
                local island = getIsland()
                if not (root and island) then return end
                safeZoneOrigin = root.CFrame
                safeTeleport(island.CFrame * CFrame.new(0, 3, 0))
                task.spawn(function()
                    task.wait(0.3)
                    local _, r = getMyParts()
                    if safeZoneEnabled and r then
                        r.AssemblyLinearVelocity = Vector3.zero
                        r.Anchored = true
                    end
                end)
            else
                local hum, root = getMyParts()
                if root then
                    root.Anchored = false
                    root.AssemblyLinearVelocity = Vector3.zero
                    root.AssemblyAngularVelocity = Vector3.zero
                end
                if hum then
                    hum.PlatformStand = false
                    if hum.WalkSpeed == 0 then hum.WalkSpeed = 16 end
                    hum:ChangeState(Enum.HumanoidStateType.GettingUp)
                end
                if safeZoneOrigin then safeTeleport(safeZoneOrigin) safeZoneOrigin = nil end
            end
        end
    })
    LocalPlayer.CharacterAdded:Connect(function(char)
        task.wait(0.5)
        if not safeZoneEnabled then
            local r = char:FindFirstChild("HumanoidRootPart")
            if r then r.Anchored = false end
        end
    end)
    local function aliveRoot(plr)
        if not plr.Team or plr.Team.Name ~= "Player" then return end
        local char = plr.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if hum and root and hum.Health > 0 then return root, hum.Health end
    end
    local function pickTarget()
        local best, bestHp = nil, math.huge
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer then
                local root, hp = aliveRoot(plr)
                if root and hp < bestHp then best, bestHp = plr, hp end
            end
        end
        return best
    end
    local function getSlap(hum)
        local char = hum.Parent
        local tool = char:FindFirstChild("Slap")
        if tool and tool:IsA("Tool") then return tool end
        local bp = LocalPlayer:FindFirstChildOfClass("Backpack")
        tool = bp and bp:FindFirstChild("Slap")
        if tool and tool:IsA("Tool") then
            pcall(function() hum:EquipTool(tool) end)
            return tool
        end
    end
    local autoPunchEnabled = false
    local punchConn = nil
    local punchOrigin = nil
    local punchTarget = nil
    local lastTargetScan = 0
    local lastSlash = 0
    local lastJump = 0
    PlayerGameNightBrawl:Toggle({
        Title = "Auto Punch", Default = false,
        Callback = function(state)
            autoPunchEnabled = state
            if punchConn then punchConn:Disconnect() punchConn = nil end
            if not state then
                punchTarget = nil
                if punchOrigin then safeTeleport(punchOrigin) punchOrigin = nil end
                return
            end
            local hum, root = getMyParts()
            if not (hum and root) then return end
            punchOrigin = root.CFrame
            punchTarget = pickTarget()
            local targetRoot = punchTarget and aliveRoot(punchTarget)
            if targetRoot then
                safeTeleport(CFrame.lookAt((targetRoot.CFrame * CFrame.new(0, 0, 3)).Position, targetRoot.Position))
            end
            punchConn = RunService.Heartbeat:Connect(function(dt)
                if not autoPunchEnabled then return end
                local hum, root = getMyParts()
                if not (hum and root) then return end
                if root.Anchored then root.Anchored = false end
                local now = tick()
                local targetRoot = punchTarget and aliveRoot(punchTarget)
                if not targetRoot then
                    punchTarget = nil
                    if now - lastTargetScan >= 0.2 then
                        lastTargetScan = now
                        punchTarget = pickTarget()
                        if punchTarget then targetRoot = aliveRoot(punchTarget) lastJump = 0 end
                    end
                end
                if not targetRoot then return end
                local behind = (targetRoot.CFrame * CFrame.new(0, 0, 3)).Position
                local goal = CFrame.lookAt(behind, targetRoot.Position)
                local dist = (root.Position - behind).Magnitude
                if dist > 60 then
                    if now - lastJump >= 0.5 then lastJump = now safeTeleport(goal) end
                else
                    root.AssemblyLinearVelocity = Vector3.zero
                    root.AssemblyAngularVelocity = Vector3.zero
                    root.CFrame = root.CFrame:Lerp(goal, math.min(dt * 12, 1))
                end
                if dist < 12 and now - lastSlash >= 0.15 then
                    lastSlash = now
                    local tool = getSlap(hum)
                    if tool then pcall(function() tool:Activate() end) end
                end
            end)
        end
    })
    PlayerGameNightBrawl:Section("Rebellion")
    PlayerGameNightBrawl:Button({
        Title = "Enter Frontman Room",
        Callback = function()
            task.spawn(function()
                local char = LocalPlayer.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                if not hrp then return end
                local cf = CFrame.new(7946, 120, 3620)
                hrp.AssemblyLinearVelocity = Vector3.zero
                hrp.AssemblyAngularVelocity = Vector3.zero
                local remote = getSafeTP()
                if remote and firesignal then
                    pcall(firesignal, remote.OnClientEvent, cf)
                    task.wait(0.3)
                    if hrp.Parent and (hrp.Position - cf.Position).Magnitude > 10 then
                        hrp.AssemblyLinearVelocity = Vector3.zero
                        hrp.AssemblyAngularVelocity = Vector3.zero
                        hrp.CFrame = cf
                    end
                else
                    hrp.CFrame = cf
                end
                task.wait(0.2)
                local nearestPrompt = nil
                local shortestDist = 10
                for _, obj in ipairs(Workspace:GetDescendants()) do
                    if obj:IsA("ProximityPrompt") then
                        local part = obj.Parent
                        if part and part:IsA("BasePart") then
                            local dist = (part.Position - hrp.Position).Magnitude
                            if dist < shortestDist then shortestDist = dist nearestPrompt = obj end
                        end
                    end
                end
                if nearestPrompt then pcall(fireproximityprompt, nearestPrompt) end
            end)
        end
    })
end

do
    local PlayerGamePentathlon = PlayerGame:CreateSubTab({ Title = "Pentathlon", Icon = "target", Default = false })
    local sStr = 0.5
    local pentaAuto = false
    local pentaConns = {}
    local pentaHb = nil
    local lastPentaScan = 0
    local ddakjiFired, stoneFired, topWrapped, topThrown = false, false, false, false
    local jegiStarted, jegiHooked, gonggiHooked = false, false, false
    local pairsClicked, ballCd, gonggiCd = {}, {}, {}
    local memSeq, memSeen = {}, {}
    local memReplayed, memLastLit = false, 0
    local function pentaRemote(name)
        if typeof(name) ~= "string" then return nil end
        return ReplicatedStorage:FindFirstChild(name)
    end
    local function getTriggerFolder()
        local tf = LocalPlayer:FindFirstChild("TriggerFolder")
        return tf and tf.Value
    end
    local function isLit(o)
        local hl = o:FindFirstChildOfClass("Highlight")
        if hl and hl.Enabled then return true end
        local sb = o:FindFirstChildOfClass("SelectionBox")
        if sb and sb.Visible then return true end
        if o:GetAttribute("Active") then return true end
        return false
    end
    local function isYellow(o)
        local c = o.Color
        return c.R > 0.9 and c.G > 0.8 and c.B < 0.35
    end
    local function resetPenta()
        ddakjiFired = false stoneFired = false topWrapped = false topThrown = false
        jegiStarted = false jegiHooked = false gonggiHooked = false
        pairsClicked = {} ballCd = {} gonggiCd = {}
        memSeq = {} memSeen = {} memReplayed = false memLastLit = 0
    end
    local function waitForAttr(attr, timeout)
        if LocalPlayer:GetAttribute(attr) then return true end
        local done = false
        local conn = LocalPlayer:GetAttributeChangedSignal(attr):Connect(function()
            if LocalPlayer:GetAttribute(attr) then done = true end
        end)
        local t0 = tick()
        while not done and tick() - t0 < timeout do task.wait(0.1) end
        conn:Disconnect()
        return done
    end
    local function doDdakji()
        if not LocalPlayer:GetAttribute("PENTA_DDAKJI_THROW") then ddakjiFired = false return end
        if ddakjiFired then return end
        local r = pentaRemote(LocalPlayer:GetAttribute("PENTA_DDAKJI_START"))
        local target = LocalPlayer:GetAttribute("PENTA_DDAKJI_TARGET")
        if r and target then
            ddakjiFired = true
            task.spawn(function() task.wait(0.25) pcall(r.FireServer, r, math.clamp(target, 0, 1)) end)
        end
    end
    local function doStone()
        if not LocalPlayer:GetAttribute("PENTA_STONE_START") then stoneFired = false return end
        if stoneFired then return end
        local r = pentaRemote(LocalPlayer:GetAttribute("PENTA_STONE_START"))
        if not r then return end
        stoneFired = true
        task.spawn(function()
            task.wait(1)
            local char = LocalPlayer.Character
            local root = char and char:FindFirstChild("HumanoidRootPart")
            local ts = Workspace:FindFirstChild("TargetStone", true) or Workspace:FindFirstChild("Target", true)
            if root and ts and ts:IsA("BasePart") then
                root.AssemblyLinearVelocity = Vector3.zero
                root.CFrame = CFrame.lookAt(root.Position, ts.Position)
            end
            task.wait(0.2)
            pcall(r.FireServer, r, sStr)
        end)
    end
    local function doWrap()
        if not LocalPlayer:GetAttribute("PENTA_SPINNING_START") then topWrapped = false return end
        if topWrapped then return end
        local r = pentaRemote(LocalPlayer:GetAttribute("PENTA_SPINNING_START"))
        if not r then return end
        topWrapped = true
        task.spawn(function()
            for i = 1, 12 do pcall(r.FireServer, r, "onCheckpointReached", i) task.wait(0.05) end
        end)
    end
    local function doTopThrow()
        local uuid = LocalPlayer:GetAttribute("PENTA_SPINNING_UUID")
        local target = LocalPlayer:GetAttribute("PENTA_SPINNING_TARGET")
        if not (uuid and target) then topThrown = false return end
        if topThrown then return end
        local r = pentaRemote(uuid)
        if not r then return end
        topThrown = true
        task.spawn(function() task.wait(0.25) pcall(r.FireServer, r, "throwSpinningTop", math.clamp(target, 0, 1)) end)
    end
    local function hookJegi()
        local name = LocalPlayer:GetAttribute("PENTA_JEBI_START")
        if not name then jegiStarted = false jegiHooked = false return end
        if jegiHooked then return end
        local r = pentaRemote(name)
        if not r then return end
        jegiHooked = true
        pentaConns[#pentaConns + 1] = r.OnClientEvent:Connect(function(cmd)
            if cmd == "activateJebiStart" and not jegiStarted then
                jegiStarted = true
                pcall(r.FireServer, r, "StartJebi")
            end
        end)
    end
    local function hookGonggi()
        local name = LocalPlayer:GetAttribute("PENTA_GONGGI_START")
        if not name then gonggiHooked = false gonggiCd = {} return end
        if gonggiHooked then return end
        local r = pentaRemote(name)
        if not r then return end
        gonggiHooked = true
        pentaConns[#pentaConns + 1] = r.OnClientEvent:Connect(function(cmd)
            if cmd == "activateThrow" then pcall(r.FireServer, r, "ThrowPebbles") end
        end)
    end
    local function pentaScan(now)
        doDdakji() doStone() doWrap() doTopThrow() hookJegi() hookGonggi()
        local folder = getTriggerFolder()
        if folder then
            if LocalPlayer:GetAttribute("PENTA_PAIRS_START") and LocalPlayer:GetAttribute("PENTA_PAIRS_CONNECTED") then
                local r = pentaRemote(LocalPlayer:GetAttribute("PENTA_PAIRS_START"))
                if r then
                    for _, o in ipairs(folder:GetDescendants()) do
                        if o:IsA("BasePart") and not pairsClicked[o] and isLit(o) then
                            pairsClicked[o] = true
                            pcall(r.FireServer, r, o.Name)
                            break
                        end
                    end
                end
            end
            if LocalPlayer:GetAttribute("PENTA_BALLS_START") then
                local r = pentaRemote(LocalPlayer:GetAttribute("PENTA_BALLS_START"))
                if r then
                    for _, o in ipairs(folder:GetDescendants()) do
                        if o:IsA("BasePart") and (isLit(o) or isYellow(o)) and now - (ballCd[o] or 0) > 0.4 then
                            ballCd[o] = now
                            pcall(r.FireServer, r, o.Name)
                            break
                        end
                    end
                end
            end
            if LocalPlayer:GetAttribute("PENTA_MEMORY_START") then
                local r = pentaRemote(LocalPlayer:GetAttribute("PENTA_MEMORY_START"))
                if r then
                    local lit = 0
                    for _, o in ipairs(folder:GetDescendants()) do
                        if o:IsA("BasePart") and isLit(o) then
                            lit += 1
                            if not memSeen[o] then memSeen[o] = true memSeq[#memSeq + 1] = o.Name end
                        end
                    end
                    if lit > 0 then
                        memLastLit = now
                    elseif #memSeq > 0 and not memReplayed and now - memLastLit > 1 then
                        memReplayed = true
                        local seq = memSeq
                        task.spawn(function()
                            for i = 1, #seq do pcall(r.FireServer, r, seq[i]) task.wait(0.25) end
                        end)
                    end
                end
            end
            if LocalPlayer:GetAttribute("PENTA_GONGGI_START") then
                local r = pentaRemote(LocalPlayer:GetAttribute("PENTA_GONGGI_START"))
                if r then
                    for _, o in ipairs(folder:GetDescendants()) do
                        if o:IsA("BasePart") and isLit(o) and now - (gonggiCd[o] or 0) > 0.15 then
                            gonggiCd[o] = now
                            pcall(r.FireServer, r, "PebbleClick", o.Name)
                            break
                        end
                    end
                end
            end
        end
        if LocalPlayer:GetAttribute("PENTA_JEBI_KICKS_START") then
            local r = pentaRemote(LocalPlayer:GetAttribute("PENTA_JEBI_START"))
            if r then
                if not jegiStarted then jegiStarted = true pcall(r.FireServer, r, "StartJebi") end
                pcall(r.FireServer, r, "ChangeState", true)
            end
        end
    end
    PlayerGamePentathlon:Toggle({
        Title = "Auto Play", Default = false,
        Callback = function(state)
            pentaAuto = state
            for _, c in ipairs(pentaConns) do c:Disconnect() end
            table.clear(pentaConns)
            if pentaHb then pentaHb:Disconnect() pentaHb = nil end
            resetPenta()
            if not state then return end
            local function watch(attr, fn)
                pentaConns[#pentaConns + 1] = LocalPlayer:GetAttributeChangedSignal(attr):Connect(fn)
            end
            watch("PENTA_DDAKJI_THROW", doDdakji)
            watch("PENTA_DDAKJI_TARGET", doDdakji)
            watch("PENTA_DDAKJI_START", function() if not LocalPlayer:GetAttribute("PENTA_DDAKJI_START") then ddakjiFired = false end end)
            watch("PENTA_STONE_START", doStone)
            watch("PENTA_SPINNING_START", doWrap)
            watch("PENTA_SPINNING_UUID", doTopThrow)
            watch("PENTA_SPINNING_TARGET", doTopThrow)
            watch("PENTA_JEBI_START", hookJegi)
            watch("PENTA_JEBI_KICKS_START", function() if not LocalPlayer:GetAttribute("PENTA_JEBI_KICKS_START") then jegiStarted = false end end)
            watch("PENTA_GONGGI_START", hookGonggi)
            watch("PENTA_PAIRS_START", function() if not LocalPlayer:GetAttribute("PENTA_PAIRS_START") then pairsClicked = {} end end)
            watch("PENTA_BALLS_START", function() if not LocalPlayer:GetAttribute("PENTA_BALLS_START") then ballCd = {} end end)
            watch("PENTA_MEMORY_START", function()
                if not LocalPlayer:GetAttribute("PENTA_MEMORY_START") then
                    memSeq = {} memSeen = {} memReplayed = false memLastLit = 0
                end
            end)
            pentaHb = RunService.Heartbeat:Connect(function()
                if not pentaAuto then return end
                local now = tick()
                if now - lastPentaScan < 0.1 then return end
                lastPentaScan = now
                pentaScan(now)
            end)
        end
    })
    PlayerGamePentathlon:Section("Mini Games")
    PlayerGamePentathlon:Button({
        Title = "Auto Ddakji",
        Callback = function()
            task.spawn(function()
                if not waitForAttr("PENTA_DDAKJI_THROW", 120) then return end
                local r = pentaRemote(LocalPlayer:GetAttribute("PENTA_DDAKJI_START"))
                local target = LocalPlayer:GetAttribute("PENTA_DDAKJI_TARGET")
                if r and target then task.wait(0.25) pcall(r.FireServer, r, math.clamp(target, 0, 1)) end
            end)
        end
    })
    PlayerGamePentathlon:Slider({ Title = "Strength Throw", Default = 0.5, Min = 0, Max = 1, Float = 0.1, Callback = function(v) sStr = v end })
    PlayerGamePentathlon:Button({
        Title = "Throw",
        Callback = function()
            task.spawn(function()
                local r = pentaRemote(LocalPlayer:GetAttribute("PENTA_STONE_START"))
                if not r then return end
                local char = LocalPlayer.Character
                local root = char and char:FindFirstChild("HumanoidRootPart")
                local ts = Workspace:FindFirstChild("TargetStone", true) or Workspace:FindFirstChild("Target", true)
                if root and ts and ts:IsA("BasePart") then
                    root.AssemblyLinearVelocity = Vector3.zero
                    root.CFrame = CFrame.lookAt(root.Position, ts.Position)
                end
                task.wait(0.2)
                pcall(r.FireServer, r, sStr)
            end)
        end
    })
    local gonggiBtnRunning = false
    PlayerGamePentathlon:Button({
        Title = "Auto Gonggi",
        Callback = function()
            if gonggiBtnRunning then return end
            gonggiBtnRunning = true
            task.spawn(function()
                if not waitForAttr("PENTA_GONGGI_START", 120) then gonggiBtnRunning = false return end
                local r = pentaRemote(LocalPlayer:GetAttribute("PENTA_GONGGI_START"))
                if not r then gonggiBtnRunning = false return end
                local cd = {}
                local last = 0
                local ev = r.OnClientEvent:Connect(function(cmd)
                    if cmd == "activateThrow" then pcall(r.FireServer, r, "ThrowPebbles") end
                end)
                local hb
                hb = RunService.Heartbeat:Connect(function()
                    local now = tick()
                    if now - last < 0.15 then return end
                    last = now
                    if not LocalPlayer:GetAttribute("PENTA_GONGGI_START") then
                        hb:Disconnect() ev:Disconnect() gonggiBtnRunning = false return
                    end
                    local folder = getTriggerFolder()
                    if not folder then return end
                    for _, o in ipairs(folder:GetDescendants()) do
                        if o:IsA("BasePart") and isLit(o) and now - (cd[o] or 0) > 0.3 then
                            cd[o] = now
                            pcall(r.FireServer, r, "PebbleClick", o.Name)
                            break
                        end
                    end
                end)
            end)
        end
    })
    PlayerGamePentathlon:Button({
        Title = "Spinning Top",
        Callback = function()
            task.spawn(function()
                if not waitForAttr("PENTA_SPINNING_START", 120) then return end
                local r = pentaRemote(LocalPlayer:GetAttribute("PENTA_SPINNING_START"))
                if r then
                    for i = 1, 12 do pcall(r.FireServer, r, "onCheckpointReached", i) task.wait(0.05) end
                end
                if not waitForAttr("PENTA_SPINNING_UUID", 60) then return end
                if not waitForAttr("PENTA_SPINNING_TARGET", 60) then return end
                local tr = pentaRemote(LocalPlayer:GetAttribute("PENTA_SPINNING_UUID"))
                local target = LocalPlayer:GetAttribute("PENTA_SPINNING_TARGET")
                if tr and target then task.wait(0.25) pcall(tr.FireServer, tr, "throwSpinningTop", math.clamp(target, 0, 1)) end
            end)
        end
    })
    local jegiBtnRunning = false
    PlayerGamePentathlon:Button({
        Title = "Auto Jegi Kicks",
        Callback = function()
            if jegiBtnRunning then return end
            jegiBtnRunning = true
            task.spawn(function()
                if not waitForAttr("PENTA_JEBI_START", 120) then jegiBtnRunning = false return end
                local r = pentaRemote(LocalPlayer:GetAttribute("PENTA_JEBI_START"))
                if not r then jegiBtnRunning = false return end
                local started = false
                local last = 0
                local ev = r.OnClientEvent:Connect(function(cmd)
                    if cmd == "activateJebiStart" and not started then
                        started = true
                        pcall(r.FireServer, r, "StartJebi")
                    end
                end)
                local hb
                hb = RunService.Heartbeat:Connect(function()
                    local now = tick()
                    if now - last < 0.1 then return end
                    last = now
                    if not LocalPlayer:GetAttribute("PENTA_JEBI_START") then
                        hb:Disconnect() ev:Disconnect() jegiBtnRunning = false return
                    end
                    if LocalPlayer:GetAttribute("PENTA_JEBI_KICKS_START") then
                        if not started then started = true pcall(r.FireServer, r, "StartJebi") end
                        pcall(r.FireServer, r, "ChangeState", true)
                    end
                end)
            end)
        end
    })
end

do
    local PlayerGameMusicalChair = PlayerGame:CreateSubTab({ Title = "Musical Chair", Icon = "armchair", Default = false })
    local autoChairEnabled = false
    local chairConnection = nil
    local chairDebounce = false
    PlayerGameMusicalChair:Toggle({
        Title = "Auto Sit", Default = false,
        Callback = function(state)
            autoChairEnabled = state
            if chairConnection then chairConnection:Disconnect() chairConnection = nil end
            if not autoChairEnabled then return end
            chairConnection = Workspace:GetAttributeChangedSignal("MusicalChairsTimer"):Connect(function()
                if not autoChairEnabled or chairDebounce then return end
                local char = LocalPlayer.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                if hrp and hum and not hum.SeatPart then
                    local map = Workspace:FindFirstChild("Map")
                    local musicalChairs = map and (map:FindFirstChild("MusicalChairs") or map:FindFirstChild("MusicalChairsMap"))
                    if musicalChairs then
                        for _, obj in ipairs(musicalChairs:GetDescendants()) do
                            if obj:IsA("BasePart") and (obj.Name == "Chair" or obj.Name == "Seat" or obj:IsA("Seat")) and not obj.Occupant then
                                chairDebounce = true
                                safeTeleport(obj.CFrame + Vector3.new(0, 3, 0))
                                task.wait(0.3)
                                if not autoChairEnabled then chairDebounce = false return end
                                char = LocalPlayer.Character
                                hrp = char and char:FindFirstChild("HumanoidRootPart")
                                hum = char and char:FindFirstChildOfClass("Humanoid")
                                if hrp and hum and not hum.SeatPart then
                                    pcall(function()
                                        firetouchinterest(hrp, obj, 0)
                                        task.wait()
                                        firetouchinterest(hrp, obj, 1)
                                    end)
                                    if obj:IsA("Seat") then pcall(function() obj:Sit(hum) end) end
                                end
                                task.wait(1)
                                chairDebounce = false
                                break
                            end
                        end
                    end
                end
            end)
        end
    })
end

do
    local PlayerGameHideSeek = PlayerGame:CreateSubTab({ Title = "Hide & Seek", Icon = "search", Default = false })

    local function getHS()
        local map = Workspace:FindFirstChild("Map")
        return map and map:FindFirstChild("HideNSeek")
    end

    local function getPickupsFolder()
        local hs = getHS()
        if not hs then return nil end
        return hs:FindFirstChild("Pickups") or hs:FindFirstChild("Pickups", true)
    end

    local function blueRoot(plr)
        local char = plr.Character
        if not char or not char:FindFirstChild("Vest_blue", true) then return end
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if hum and root and hum.Health > 0 then return root end
    end

    local function pickBlueTarget()
        local _, myRoot = getMyParts()
        if not myRoot then return nil end
        local best, bestDist = nil, math.huge
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer then
                local root = blueRoot(plr)
                if root then
                    local d = (myRoot.Position - root.Position).Magnitude
                    if d < bestDist then best, bestDist = plr, d end
                end
            end
        end
        return best
    end

    local function getKnife(hum)
        local char = hum.Parent
        local tool = char:FindFirstChild("Knife")
        if tool and tool:IsA("Tool") then return tool end
        local bp = LocalPlayer:FindFirstChildOfClass("Backpack")
        tool = bp and bp:FindFirstChild("Knife")
        if tool and tool:IsA("Tool") then
            pcall(function() hum:EquipTool(tool) end)
            return tool
        end
    end

    local autoKillBlueEnabled = false
    local killBlueConn = nil
    local killBlueOrigin = nil
    local killBlueTarget = nil
    local lastBlueScan, lastBlueSlash, lastBlueJump = 0, 0, 0

    PlayerGameHideSeek:Toggle({
        Title = "Auto Kill Blue Team", Default = false,
        Callback = function(state)
            autoKillBlueEnabled = state
            if killBlueConn then killBlueConn:Disconnect() killBlueConn = nil end
            if not state then
                killBlueTarget = nil
                if killBlueOrigin then safeTeleport(killBlueOrigin) killBlueOrigin = nil end
                return
            end
            local hum, root = getMyParts()
            if not (hum and root) then return end
            killBlueOrigin = root.CFrame
            killBlueTarget = pickBlueTarget()
            killBlueConn = RunService.Heartbeat:Connect(function(dt)
                if not autoKillBlueEnabled then return end
                local hum, root = getMyParts()
                if not (hum and root) then return end
                if root.Anchored then root.Anchored = false end
                local now = tick()
                local targetRoot = killBlueTarget and blueRoot(killBlueTarget)
                if not targetRoot then
                    killBlueTarget = nil
                    if now - lastBlueScan >= 0.2 then
                        lastBlueScan = now
                        killBlueTarget = pickBlueTarget()
                        if killBlueTarget then targetRoot = blueRoot(killBlueTarget) lastBlueJump = 0 end
                    end
                end
                if not targetRoot then return end
                local behind = (targetRoot.CFrame * CFrame.new(0, 0, 4)).Position
                local goal = CFrame.lookAt(behind, targetRoot.Position)
                local dist = (root.Position - behind).Magnitude
                if dist > 60 then
                    if now - lastBlueJump >= 0.5 then lastBlueJump = now safeTeleport(goal) end
                else
                    root.AssemblyLinearVelocity = Vector3.zero
                    root.AssemblyAngularVelocity = Vector3.zero
                    root.CFrame = root.CFrame:Lerp(goal, math.min(dt * 12, 1))
                end
                if dist < 12 and now - lastBlueSlash >= 0.15 then
                    lastBlueSlash = now
                    local tool = getKnife(hum)
                    if tool then pcall(function() tool:Activate() end) end
                end
            end)
        end
    })

    local collectDropsEnabled = false
    local dropParts = {}
    local dropFolder = nil
    local dropConn = nil
    local dropHb = nil
    local lastDropFire = 0
    local dropCd = {}

    local function addDropPart(obj)
        if obj:IsA("BasePart") and obj:FindFirstChildWhichIsA("TouchTransmitter") then
            dropParts[obj] = true
        end
    end

    PlayerGameHideSeek:Toggle({
        Title = "Auto Collect Drops", Default = false,
        Callback = function(state)
            collectDropsEnabled = state
            if dropConn then dropConn:Disconnect() dropConn = nil end
            if dropHb then dropHb:Disconnect() dropHb = nil end
            dropParts = {} dropFolder = nil dropCd = {}
            if not state then return end
            dropHb = RunService.Heartbeat:Connect(function()
                if not collectDropsEnabled then return end
                local now = tick()
                if now - lastDropFire < 0.25 then return end
                lastDropFire = now
                local _, root = getMyParts()
                if not root then return end
                local folder = getPickupsFolder()
                if folder ~= dropFolder then
                    dropFolder = folder
                    dropParts = {}
                    if dropConn then dropConn:Disconnect() dropConn = nil end
                    if folder then
                        for _, obj in ipairs(folder:GetDescendants()) do addDropPart(obj) end
                        dropConn = folder.DescendantAdded:Connect(addDropPart)
                    end
                end
                local fired = 0
                for part in pairs(dropParts) do
                    if fired >= 3 then break end
                    if not part.Parent then
                        dropParts[part] = nil
                        dropCd[part] = nil
                    elseif now - (dropCd[part] or 0) > 1 then
                        dropCd[part] = now
                        fired += 1
                        pcall(function()
                            firetouchinterest(root, part, 0)
                            firetouchinterest(root, part, 1)
                        end)
                    end
                end
            end)
        end
    })

    local hsSafeZoneEnabled = false
    local hsSafeOrigin = nil

    PlayerGameHideSeek:Toggle({
        Title = "Safe Zone", Default = false,
        Callback = function(state)
            hsSafeZoneEnabled = state
            if state then
                local _, root = getMyParts()
                local island = getIsland()
                if not (root and island) then return end
                hsSafeOrigin = root.CFrame
                safeTeleport(island.CFrame * CFrame.new(0, 10, 0))
                task.spawn(function()
                    task.wait(0.3)
                    local _, r = getMyParts()
                    if hsSafeZoneEnabled and r then
                        r.AssemblyLinearVelocity = Vector3.zero
                        r.Anchored = true
                    end
                end)
            else
                local hum, root = getMyParts()
                if root then
                    root.Anchored = false
                    root.AssemblyLinearVelocity = Vector3.zero
                    root.AssemblyAngularVelocity = Vector3.zero
                end
                if hum then
                    hum.PlatformStand = false
                    if hum.WalkSpeed == 0 then hum.WalkSpeed = 16 end
                    hum:ChangeState(Enum.HumanoidStateType.GettingUp)
                end
                if hsSafeOrigin then safeTeleport(hsSafeOrigin) hsSafeOrigin = nil end
            end
        end
    })

    LocalPlayer.CharacterAdded:Connect(function(char)
        task.wait(0.5)
        if not hsSafeZoneEnabled then
            local r = char:FindFirstChild("HumanoidRootPart")
            if r then r.Anchored = false end
        end
    end)

    local autoEnterDoorEnabled = false
    local doorTouchHb = nil
    local lastDoorScan = 0
    local doorCd = {}

    PlayerGameHideSeek:Toggle({
        Title = "Auto Enter Door (Blue)", Default = false,
        Callback = function(state)
            autoEnterDoorEnabled = state
            if doorTouchHb then doorTouchHb:Disconnect() doorTouchHb = nil end
            doorCd = {}
            if not state then return end
            doorTouchHb = RunService.Heartbeat:Connect(function()
                if not autoEnterDoorEnabled then return end
                local now = tick()
                if now - lastDoorScan < 0.2 then return end
                lastDoorScan = now
                local _, root = getMyParts()
                if not root then return end
                local hs = getHS()
                if not hs then return end
                local elements = hs:FindFirstChild("Elements") or hs:FindFirstChild("Elements", true)
                local doors = elements and elements:FindFirstChild("ExitDoors")
                if not doors then return end
                for _, obj in ipairs(doors:GetDescendants()) do
                    if obj:IsA("TouchTransmitter") then
                        local part = obj.Parent
                        if part and part:IsA("BasePart") and now - (doorCd[part] or 0) > 0.5 then
                            doorCd[part] = now
                            pcall(function()
                                firetouchinterest(root, part, 0)
                                firetouchinterest(root, part, 1)
                            end)
                        end
                    end
                end
            end)
        end
    })

    PlayerGameHideSeek:Section("Hitbox")
    local hsHitboxConfig = { Blue = false, Red = false, Size = 10 }
    local hsHitboxOriginals = setmetatable({}, { __mode = "k" })
    local hsHitboxHb = nil
    local lastHitboxUpdate = 0

    local function restoreHSHitbox(root)
        local original = hsHitboxOriginals[root]
        if not original then return end
        if root.Parent then
            root.Size = original.Size root.Transparency = original.Transparency
            root.Color = original.Color root.Material = original.Material root.CanCollide = original.CanCollide
        end
        hsHitboxOriginals[root] = nil
    end

    local function restoreHSHitboxType(team)
        local vest = team == "Blue" and "Vest_blue" or "Vest_red"
        for root in pairs(hsHitboxOriginals) do
            local char = root.Parent
            if char and char:FindFirstChild(vest, true) then restoreHSHitbox(root) end
        end
    end

    local function updateHSHitboxes()
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer then
                local char = plr.Character
                local root = char and char:FindFirstChild("HumanoidRootPart")
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                if root and hum and hum.Health > 0 then
                    local enabled = (hsHitboxConfig.Blue and char:FindFirstChild("Vest_blue", true) ~= nil)
                        or (hsHitboxConfig.Red and char:FindFirstChild("Vest_red", true) ~= nil)
                    if enabled then
                        if not hsHitboxOriginals[root] then
                            hsHitboxOriginals[root] = {
                                Size = root.Size, Transparency = root.Transparency, Color = root.Color, Material = root.Material, CanCollide = root.CanCollide
                            }
                        end
                        root.Size = Vector3.new(hsHitboxConfig.Size, hsHitboxConfig.Size, hsHitboxConfig.Size)
                        root.Transparency = 0.7
                        root.Color = Color3.fromRGB(0, 100, 255)
                        root.Material = Enum.Material.Neon
                        root.CanCollide = false
                    else
                        restoreHSHitbox(root)
                    end
                elseif root then
                    restoreHSHitbox(root)
                end
            end
        end
        for root in pairs(hsHitboxOriginals) do
            if not root.Parent then hsHitboxOriginals[root] = nil end
        end
    end

    local function setHSHitboxHb(active)
        if hsHitboxHb then hsHitboxHb:Disconnect() hsHitboxHb = nil end
        if not active then
            for root in pairs(hsHitboxOriginals) do restoreHSHitbox(root) end
            return
        end
        lastHitboxUpdate = 0.2
        hsHitboxHb = RunService.Heartbeat:Connect(function(dt)
            lastHitboxUpdate += dt
            if lastHitboxUpdate < 0.2 then return end
            lastHitboxUpdate = 0
            updateHSHitboxes()
        end)
    end

    PlayerGameHideSeek:Slider({ Title = "Team Hitbox Size", Min = 10, Max = 1000, Default = 10, Callback = function(value) hsHitboxConfig.Size = math.clamp(value, 10, 1000) end })
    PlayerGameHideSeek:Toggle({
        Title = "Hitbox Blue Team", Default = false,
        Callback = function(state)
            hsHitboxConfig.Blue = state
            if not state then restoreHSHitboxType("Blue") end
            setHSHitboxHb(hsHitboxConfig.Blue or hsHitboxConfig.Red)
        end
    })
    PlayerGameHideSeek:Toggle({
        Title = "Hitbox Red Team", Default = false,
        Callback = function(state)
            hsHitboxConfig.Red = state
            if not state then restoreHSHitboxType("Red") end
            setHSHitboxHb(hsHitboxConfig.Blue or hsHitboxConfig.Red)
        end
    })

    Players.PlayerRemoving:Connect(function(plr)
        local char = plr.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if root then restoreHSHitbox(root) end
    end)

    PlayerGameHideSeek:Section("ESP")
    local hsESPConfig = { Blue = false, Red = false }
    local hsESPData = setmetatable({}, { __mode = "k" })
    local hsESPHb = nil
    local lastHSESP = 0

    local function clearHsESP(char)
        local data = hsESPData[char]
        if not data then return end
        data.Highlight:Destroy() data.Billboard:Destroy()
        hsESPData[char] = nil
    end

    local function teamOfHS(char)
        if char:FindFirstChild("Vest_blue", true) then return "Blue" end
        if char:FindFirstChild("Vest_red", true) then return "Red" end
        return nil
    end

    local function updateHsESP()
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer then
                local char = plr.Character
                local root = char and char:FindFirstChild("HumanoidRootPart")
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                local team = char and teamOfHS(char)
                local enabled = root and hum and hum.Health > 0 and team ~= nil and hsESPConfig[team] == true
                if enabled then
                    local data = hsESPData[char]
                    if not data or data.Team ~= team or not data.Highlight.Parent then
                        clearHsESP(char)
                        local color = team == "Blue" and Color3.fromRGB(0, 170, 255) or Color3.fromRGB(255, 0, 0)
                        local hl = Instance.new("Highlight")
                        hl.Name = "KazeHSESP"
                        hl.FillColor = color hl.OutlineColor = color
                        hl.FillTransparency = 0.5 hl.OutlineTransparency = 0
                        hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                        hl.Adornee = char hl.Parent = char
                        local bb = Instance.new("BillboardGui")
                        bb.Name = "KazeHSBB"
                        bb.Size = UDim2.new(0, 200, 0, 50)
                        bb.StudsOffset = Vector3.new(0, 3, 0)
                        bb.AlwaysOnTop = true
                        bb.Parent = root
                        local tl = Instance.new("TextLabel")
                        tl.Size = UDim2.new(1, 0, 1, 0)
                        tl.BackgroundTransparency = 1
                        tl.TextStrokeTransparency = 0
                        tl.TextColor3 = color
                        tl.TextSize = 14
                        tl.Font = Enum.Font.FredokaOne
                        tl.Parent = bb
                        data = { Team = team, Highlight = hl, Billboard = bb, Label = tl }
                        hsESPData[char] = data
                    end
                    data.Label.Text = team .. " Team\n" .. plr.Name .. " | " .. math.floor(hum.Health) .. " HP"
                else
                    clearHsESP(char)
                end
            end
        end
        for char in pairs(hsESPData) do
            if not char.Parent then hsESPData[char] = nil end
        end
    end

    local function setHsESPHb(active)
        if hsESPHb then hsESPHb:Disconnect() hsESPHb = nil end
        if not active then
            for char in pairs(hsESPData) do clearHsESP(char) end
            return
        end
        lastHSESP = 0.2
        hsESPHb = RunService.Heartbeat:Connect(function(dt)
            lastHSESP += dt
            if lastHSESP < 0.2 then return end
            lastHSESP = 0
            updateHsESP()
        end)
    end

    PlayerGameHideSeek:Toggle({ Title = "ESP Blue Team", Default = false, Callback = function(state) hsESPConfig.Blue = state setHsESPHb(hsESPConfig.Blue or hsESPConfig.Red) end })
    PlayerGameHideSeek:Toggle({ Title = "ESP Red Team", Default = false, Callback = function(state) hsESPConfig.Red = state setHsESPHb(hsESPConfig.Blue or hsESPConfig.Red) end })

    local hsDoorESPEnabled = false
    local hsDoorHighlights = setmetatable({}, { __mode = "k" })
    local hsDoorConn = nil

    local function getExitDoors()
        local hs = getHS()
        if not hs then return nil end
        local elements = hs:FindFirstChild("Elements") or hs:FindFirstChild("Elements", true)
        return elements and elements:FindFirstChild("ExitDoors")
    end

    local function applyDoorESP(model)
        if not model:IsA("Model") or hsDoorHighlights[model] then return end
        local hl = Instance.new("Highlight")
        hl.Name = "KazeDoorESP"
        hl.FillColor = Color3.new(1, 1, 1) hl.OutlineColor = Color3.new(1, 1, 1)
        hl.FillTransparency = 0.5 hl.OutlineTransparency = 0
        hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        hl.Adornee = model hl.Parent = model
        hsDoorHighlights[model] = hl
    end

    PlayerGameHideSeek:Toggle({
        Title = "ESP Door", Default = false,
        Callback = function(state)
            hsDoorESPEnabled = state
            if hsDoorConn then hsDoorConn:Disconnect() hsDoorConn = nil end
            for model, hl in pairs(hsDoorHighlights) do hl:Destroy() hsDoorHighlights[model] = nil end
            if not state then return end
            local doors = getExitDoors()
            if not doors then return end
            for _, m in ipairs(doors:GetChildren()) do applyDoorESP(m) end
            hsDoorConn = doors.ChildAdded:Connect(applyDoorESP)
        end
    })

    local hsPickupsESPEnabled = false
    local hsPickupData = setmetatable({}, { __mode = "k" })
    local hsPickupFolder = nil
    local hsPickupConn = nil
    local hsPickupHb = nil
    local lastPickupLabel = 0

    local function createPickupESP(obj)
        if hsPickupData[obj] or not (obj:IsA("Model") or obj:IsA("BasePart")) then return end
        local part = obj:IsA("BasePart") and obj or obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart", true)
        if not part then return end
        local hl = Instance.new("Highlight")
        hl.Name = "KazePickupESP"
        hl.FillColor = Color3.fromRGB(255, 255, 255) hl.OutlineColor = Color3.fromRGB(0, 0, 0)
        hl.FillTransparency = 0.5 hl.OutlineTransparency = 0
        hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        hl.Adornee = obj hl.Parent = obj
        local bb = Instance.new("BillboardGui")
        bb.Name = "KazePickupBB"
        bb.Size = UDim2.new(0, 200, 0, 50)
        bb.StudsOffset = Vector3.new(0, 3, 0)
        bb.AlwaysOnTop = true
        bb.Parent = part
        local tl = Instance.new("TextLabel")
        tl.Size = UDim2.new(1, 0, 1, 0)
        tl.BackgroundTransparency = 1
        tl.TextStrokeTransparency = 0
        tl.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
        tl.TextColor3 = Color3.fromRGB(255, 255, 255)
        tl.TextSize = 14
        tl.Font = Enum.Font.FredokaOne
        tl.Text = obj.Name
        tl.Parent = bb
        hsPickupData[obj] = { Highlight = hl, Billboard = bb, Label = tl, Part = part }
    end

    local function clearPickupsESP()
        for obj, data in pairs(hsPickupData) do
            data.Highlight:Destroy() data.Billboard:Destroy()
            hsPickupData[obj] = nil
        end
        if hsPickupConn then hsPickupConn:Disconnect() hsPickupConn = nil end
        if hsPickupHb then hsPickupHb:Disconnect() hsPickupHb = nil end
        hsPickupFolder = nil
    end

    PlayerGameHideSeek:Toggle({
        Title = "ESP Pickups", Default = false,
        Callback = function(state)
            hsPickupsESPEnabled = state
            clearPickupsESP()
            if not state then return end
            hsPickupHb = RunService.Heartbeat:Connect(function(dt)
                if not hsPickupsESPEnabled then return end
                lastPickupLabel += dt
                if lastPickupLabel < 0.2 then return end
                lastPickupLabel = 0
                local folder = getPickupsFolder()
                if folder ~= hsPickupFolder then
                    hsPickupFolder = folder
                    if hsPickupConn then hsPickupConn:Disconnect() hsPickupConn = nil end
                    if folder then
                        for _, obj in ipairs(folder:GetChildren()) do createPickupESP(obj) end
                        hsPickupConn = folder.ChildAdded:Connect(createPickupESP)
                    end
                end
                local _, root = getMyParts()
                if not root then return end
                for obj, data in pairs(hsPickupData) do
                    if obj.Parent and data.Part.Parent then
                        data.Label.Text = string.format("%s [%dm]", obj.Name, math.floor((root.Position - data.Part.Position).Magnitude))
                    else
                        data.Highlight:Destroy() data.Billboard:Destroy()
                        hsPickupData[obj] = nil
                    end
                end
            end)
        end
    })

    local manualSafeZoneEnabled = false
    local manualSafeOrigin = nil

    PlayerGameHideSeek:Toggle({
        Title = "Manual Safe Zone Toggle", Default = false,
        Callback = function(state)
            manualSafeZoneEnabled = state
            if state then
                local _, root = getMyParts()
                if not root then return end
                manualSafeOrigin = root.CFrame
                safeTeleport(CFrame.new(-805.61, 23.82, 310.84))
                task.spawn(function()
                    task.wait(0.3)
                    local _, r = getMyParts()
                    if manualSafeZoneEnabled and r then
                        r.AssemblyLinearVelocity = Vector3.zero
                        r.Anchored = true
                    end
                end)
            else
                local hum, root = getMyParts()
                if root then
                    root.Anchored = false
                    root.AssemblyLinearVelocity = Vector3.zero
                    root.AssemblyAngularVelocity = Vector3.zero
                end
                if hum then
                    hum.PlatformStand = false
                    if hum.WalkSpeed == 0 then hum.WalkSpeed = 16 end
                    hum:ChangeState(Enum.HumanoidStateType.GettingUp)
                end
                if manualSafeOrigin then safeTeleport(manualSafeOrigin) manualSafeOrigin = nil end
            end
        end
    })

    LocalPlayer.CharacterAdded:Connect(function(char)
        task.wait(0.5)
        if not manualSafeZoneEnabled then
            local r = char:FindFirstChild("HumanoidRootPart")
            if r then r.Anchored = false end
        end
    end)
end

do
    local PlayerGameMingle = PlayerGame:CreateSubTab({ Title = "Mingle", Icon = "users", Default = false })
    local autoMingleEnabled = false
    local mingleHb = nil
    local mingleBusy = false
    local lastMingleScan = 0
    local lastMingleAttempt = 0
    local cachedRooms = nil

    local function getMingleRooms()
        if cachedRooms and cachedRooms.Parent then return cachedRooms end
        local map = Workspace:FindFirstChild("Map")
        local mingle = map and map:FindFirstChild("Mingle")
        local inner = mingle and mingle:FindFirstChild("Map")
        cachedRooms = inner and inner:FindFirstChild("Rooms")
        return cachedRooms
    end

    local function getRoomFloor(room)
        -- Prioritize explicit floor parts
        local floor = room:FindFirstChild("Floor") or room:FindFirstChild("Center") or room:FindFirstChild("TeleportPart")
        if floor and floor:IsA("BasePart") then return floor end
        
        -- Fallback to any valid BasePart that isn't a door/prompt
        for _, part in ipairs(room:GetDescendants()) do
            if part:IsA("BasePart") then
                local n = part.Name:lower()
                if not n:find("door") and not n:find("prompt") and not part:FindFirstChildWhichIsA("ProximityPrompt") then
                    return part
                end
            end
        end
    end

    local function enterMingleRoom(room, floor)
        mingleBusy = true
        task.spawn(function()
            local char = LocalPlayer.Character
            local root = char and char:FindFirstChild("HumanoidRootPart")
            if not root then 
                mingleBusy = false 
                return 
            end
            
            -- Disable collision briefly to prevent getting stuck on walls during TP
            local saved = {}
            for _, p in ipairs(char:GetDescendants()) do
                if p:IsA("BasePart") then 
                    saved[p] = p.CanCollide 
                    p.CanCollide = false 
                end
            end
            
            -- FIX: Use the Floor's Y position so you don't spawn in mid-air and fall
            safeTeleport(CFrame.new(floor.Position.X, floor.Position.Y + 3, floor.Position.Z))
            
            task.wait(0.5)
            
            -- Restore collision
            for p, collide in pairs(saved) do
                if p.Parent then p.CanCollide = collide end
            end
            
            mingleBusy = false
        end)
    end

    local function mingleScan(now)
        if mingleBusy or now - lastMingleAttempt < 1 then return end
        if not Workspace:GetAttribute("MINGLE_ONGOING") then return end
        
        local targetCount = Workspace:GetAttribute("MINGLE_TARGET") or 0
        if targetCount <= 0 then return end
        
        local myRoom = LocalPlayer:GetAttribute("MINGLE_ROOM")
        local myCount = LocalPlayer:GetAttribute("MINGLE_ROOM_COUNT") or 0
        if myRoom and myCount >= targetCount then return end
        
        local rooms = getMingleRooms()
        if not rooms then return end
        
        local counts = {}
        for _, plr in ipairs(Players:GetPlayers()) do
            local r = plr:GetAttribute("MINGLE_ROOM")
            if r then counts[r] = (counts[r] or 0) + 1 end
        end
        
        for _, room in ipairs(rooms:GetChildren()) do
            local name = room.Name
            if name ~= myRoom and targetCount - (counts[name] or 0) == 1 then
                local floor = getRoomFloor(room)
                if floor then
                    lastMingleAttempt = now
                    enterMingleRoom(room, floor)
                    return
                end
            end
        end
    end

    PlayerGameMingle:Toggle({
        Title = "Auto Enter Room", Default = false,
        Callback = function(state)
            autoMingleEnabled = state
            if mingleHb then mingleHb:Disconnect() mingleHb = nil end
            if not state then return end
            mingleHb = RunService.Heartbeat:Connect(function()
                if not autoMingleEnabled then return end
                local now = tick()
                if now - lastMingleScan < 0.2 then return end
                lastMingleScan = now
                mingleScan(now)
            end)
        end
    })
end

do
    local PlayerGameJumpRope = PlayerGame:CreateSubTab({ Title = "Jump Rope", Icon = "activity", Default = false })
    PlayerGameJumpRope:Button({
        Title = "Auto Win",
        Callback = function()
            task.spawn(function()
                local map = Workspace:FindFirstChild("Map")
                local jumpRope = map and map:FindFirstChild("JumpRope")
                local safety = jumpRope and jumpRope:FindFirstChild("Safety")
                if safety and safety:IsA("BasePart") then
                    safeTeleport(safety.CFrame + Vector3.new(0, 3, 0))
                end
            end)
        end
    })
    local antiHitEnabled = false
    local antiHitConn = nil
    local antiHitHb = nil
    local lastAntiHit = 0
    local savedRopeProps = setmetatable({}, { __mode = "k" })
    local function ropeHitNow()
        local map = Workspace:FindFirstChild("Map")
        local jr = map and map:FindFirstChild("JumpRope")
        local rope = jr and jr:FindFirstChild("Rope")
        return rope and rope:FindFirstChild("Hit")
    end
    local function applyAntiHit(obj)
        if obj:IsA("TouchTransmitter") then
            obj:Destroy()
        elseif obj:IsA("BasePart") then
            if not savedRopeProps[obj] then
                savedRopeProps[obj] = { CanCollide = obj.CanCollide, CanTouch = obj.CanTouch }
            end
            obj.CanCollide = false
            obj.CanTouch = false
        end
    end
    PlayerGameJumpRope:Toggle({
        Title = "Anti Hit", Default = false,
        Callback = function(state)
            antiHitEnabled = state
            if antiHitConn then antiHitConn:Disconnect() antiHitConn = nil end
            if antiHitHb then antiHitHb:Disconnect() antiHitHb = nil end
            if state then
                antiHitHb = RunService.Heartbeat:Connect(function()
                    if not antiHitEnabled then return end
                    local now = tick()
                    if now - lastAntiHit < 0.3 then return end
                    lastAntiHit = now
                    local hit = ropeHitNow()
                    if hit then
                        applyAntiHit(hit)
                        for _, obj in ipairs(hit:GetDescendants()) do applyAntiHit(obj) end
                    end
                end)
                antiHitConn = Workspace.DescendantAdded:Connect(function(obj)
                    if not antiHitEnabled then return end
                    if obj:IsA("TouchTransmitter") then
                        local p = obj.Parent
                        if p and (p.Name == "Hit" or (p.Parent and p.Parent.Name == "Rope")) then
                            obj:Destroy()
                        end
                    elseif obj:IsA("BasePart") and obj.Name == "Hit" then
                        applyAntiHit(obj)
                    end
                end)
            else
                for part, props in pairs(savedRopeProps) do
                    if part.Parent then
                        part.CanCollide = props.CanCollide
                        part.CanTouch = props.CanTouch
                    end
                end
                table.clear(savedRopeProps)
            end
        end
    })
end

do
    local PlayerGameTUG = PlayerGame:CreateSubTab({ Title = "Tug of War", Icon = "flag", Default = false })
    local tugEnabled = false
    local tugHookInstalled = false
    local tugHookOld = nil
    local function installTugHook()
        if tugHookInstalled then return end
        tugHookInstalled = true
        pcall(function()
            if hookmetamethod and newcclosure and getnamecallmethod then
                tugHookOld = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
                    local args = table.pack(...)
                    if tugEnabled and getnamecallmethod() == "FireServer" and typeof(self) == "Instance" and self:IsA("RemoteEvent") then
                        local cmd = args[1]
                        if typeof(cmd) == "string" and (cmd == "ChangeState" or cmd == "Pull" or cmd == "TugPull" or cmd == "StartTug") then
                            args[2] = true
                            args.n = math.max(args.n, 2)
                        end
                    end
                    return tugHookOld(self, table.unpack(args, 1, args.n))
                end))
            end
        end)
    end
    local tugHb = nil
    local lastTugFire = 0
    PlayerGameTUG:Toggle({
        Title = "Auto Pull", Default = false,
        Callback = function(state)
            tugEnabled = state
            if tugHb then tugHb:Disconnect() tugHb = nil end
            if state then
                installTugHook()
                tugHb = RunService.Heartbeat:Connect(function()
                    if not tugEnabled then return end
                    local now = tick()
                    if now - lastTugFire < 0.1 then return end
                    lastTugFire = now
                    local tugName = LocalPlayer:GetAttribute("TUG_PULL_START") or LocalPlayer:GetAttribute("TUG_START")
                    if tugName then
                        local remote = ReplicatedStorage:FindFirstChild(tugName)
                        if remote then
                            pcall(remote.FireServer, remote, "ChangeState", true)
                        end
                    end
                end)
            end
        end
    })
end

do
    local PlayerGameMinusOne = PlayerGame:CreateSubTab({ Title = "Minus One", Icon = "minus", Default = false })
    local autoRpsEnabled = false
    local rpsRemote = nil
    local rpsConn = nil
    local rpsBusy = false
    local myItems = {}
    local enemyItems = nil
    local COUNTERS = { Rock = "Paper", Paper = "Scissors", Scissors = "Rock" }
    local BEATS = { Rock = "Scissors", Paper = "Rock", Scissors = "Paper" }

    local function fireChoose(hand, item)
        if not rpsRemote then return end
        myItems[hand] = item
        pcall(function() rpsRemote:FireServer("chooseItem", hand, item) end)
    end

    local function attachRemote(remote)
        if not remote or rpsRemote == remote then return end
        rpsRemote = remote
        if rpsConn then rpsConn:Disconnect() rpsConn = nil end
        rpsConn = remote.OnClientEvent:Connect(function(cmd, payload)
            if not autoRpsEnabled then return end
            if cmd == "chooseItems" then
                enemyItems = nil
                if not rpsBusy then
                    rpsBusy = true
                    task.spawn(function()
                        fireChoose("Left", "Rock")
                        task.wait(0.05)
                        fireChoose("Right", "Paper")
                        rpsBusy = false
                    end)
                end
            elseif cmd == "chooseArm" then
                if type(payload) == "table" then
                    if not (payload.Left == myItems.Left and payload.Right == myItems.Right) then
                        enemyItems = payload
                        if COUNTERS[payload.Left] then fireChoose("Left", COUNTERS[payload.Left]) end
                        if COUNTERS[payload.Right] then fireChoose("Right", COUNTERS[payload.Right]) end
                    end
                end
                if not rpsBusy then
                    rpsBusy = true
                    task.spawn(function()
                        local arm = nil
                        if enemyItems then
                            for _, a in ipairs({ "Left", "Right" }) do
                                if myItems[a] and BEATS[myItems[a]] == enemyItems[a] then
                                    arm = a
                                    break
                                end
                            end
                        end
                        if not arm then arm = "Left" end
                        pcall(function() rpsRemote:FireServer("chooseArm", arm) end)
                        task.wait(0.3)
                        rpsBusy = false
                    end)
                end
            elseif cmd == "cleanUp" then
                myItems = {}
                enemyItems = nil
            end
        end)
    end

    local function watchGUI(gui)
        local function tryAttach()
            local uuidVal = gui:FindFirstChild("UUID")
            if not uuidVal or uuidVal.Value == "" then return end
            local remote = ReplicatedStorage:FindFirstChild(uuidVal.Value)
            if not remote then
                local ok = pcall(function() remote = ReplicatedStorage:WaitForChild(uuidVal.Value, 10) end)
                if not ok then remote = nil end
            end
            attachRemote(remote)
        end
        tryAttach()
        local uuidVal = gui:FindFirstChild("UUID")
        if uuidVal then uuidVal:GetPropertyChangedSignal("Value"):Connect(tryAttach) end
        gui.ChildAdded:Connect(function(c)
            if c.Name == "UUID" then tryAttach() end
        end)
    end

    task.spawn(function()
        local gui = LocalPlayer.PlayerGui:FindFirstChild("MinusOneUI")
        if gui then watchGUI(gui) end
        LocalPlayer.PlayerGui.ChildAdded:Connect(function(child)
            if child.Name == "MinusOneUI" and autoRpsEnabled then
                task.spawn(watchGUI, child)
            end
        end)
    end)

    PlayerGameMinusOne:Toggle({
        Title = "Auto Win RPS (Always Counter)", Default = false,
        Callback = function(state)
            autoRpsEnabled = state
            if state then
                local gui = LocalPlayer.PlayerGui:FindFirstChild("MinusOneUI")
                if gui and not rpsRemote then task.spawn(watchGUI, gui) end
            else
                myItems = {}
                enemyItems = nil
            end
        end
    })

    PlayerGameMinusOne:Button({
        Title = "Hide (Invisible Spot)",
        Callback = function() safeTeleport(CFrame.new(1249, 286, 601)) end
    })
end

do
    local PlayerGameMarble = PlayerGame:CreateSubTab({Title = "Marble Game", Icon = "circle", Default = false})
    local predictEnabled = false
    local renderConn, guiConn, remoteConn
    local arena, gui, myBallName, remoteEvent, aimPart
    local visuals = Workspace:FindFirstChild("KazeMarblePredict")
    if visuals then visuals:Destroy() end
    visuals = Instance.new("Folder")
    visuals.Name = "KazeMarblePredict"
    visuals.Parent = Workspace

    local function newLine(name, color)
        local p = Instance.new("Part")
        p.Name = name
        p.Anchored = true
        p.CanCollide = false
        p.CanQuery = false
        p.CanTouch = false
        p.CastShadow = false
        p.Material = Enum.Material.Neon
        p.Color = color
        p.Size = Vector3.new(0.12, 0.12, 1)
        p.Transparency = 1
        p.Parent = visuals
        return p
    end

    local function newMark(name, color, size)
        local p = Instance.new("Part")
        p.Name = name
        p.Shape = Enum.PartType.Ball
        p.Anchored = true
        p.CanCollide = false
        p.CanQuery = false
        p.CanTouch = false
        p.CastShadow = false
        p.Material = Enum.Material.Neon
        p.Color = color
        p.Size = Vector3.new(size, size, size)
        p.Transparency = 1
        p.Parent = visuals
        return p
    end

    local aimLine = newLine("AimLine", Color3.fromRGB(0, 255, 120))
    local targetLine = newLine("TargetLine", Color3.fromRGB(255, 60, 60))
    local deflectLine = newLine("DeflectLine", Color3.fromRGB(255, 220, 0))
    local contactMark = newMark("ContactMark", Color3.fromRGB(0, 255, 120), 0.6)
    local targetMark = newMark("TargetMark", Color3.fromRGB(255, 60, 60), 0.6)

    local function hideAll()
        for _, obj in ipairs(visuals:GetChildren()) do
            obj.Transparency = 1
        end
    end

    local function drawLine(part, a, b)
        local delta = b - a
        local length = delta.Magnitude
        if length < 0.1 then
            part.Transparency = 1
            return
        end
        part.Size = Vector3.new(0.12, 0.12, length)
        part.CFrame = CFrame.lookAt(a + delta * 0.5, b)
        part.Transparency = 0.15
    end

    local function flat(v)
        return Vector3.new(v.X, 0, v.Z)
    end

    local function buttonsVisible()
        local main = gui and gui:FindFirstChild("Main")
        local buttons = main and main:FindFirstChild("Buttons")
        return buttons ~= nil and buttons.Visible
    end

    local function bindRemote(remote)
        if remoteEvent == remote then return end
        if remoteConn then
            remoteConn:Disconnect()
            remoteConn = nil
        end
        remoteEvent = remote
        if not remote or not remote:IsA("RemoteEvent") then return end
        remoteConn = remote.OnClientEvent:Connect(function(cmd, arg)
            if not predictEnabled then return end
            if cmd == "onTurnGained" or cmd == "highlightBall" then
                if typeof(arg) == "string" and (cmd == "onTurnGained" or buttonsVisible()) then
                    myBallName = arg
                end
            elseif cmd == "onTurnLost" or cmd == "cleanUp" then
                myBallName = nil
                hideAll()
            end
        end)
    end

    local function resolve()
        local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
        local foundGui = playerGui and playerGui:FindFirstChild("MarbleGameUI")
        if not foundGui then
            gui = nil
            arena = nil
            aimPart = nil
            bindRemote(nil)
            return false
        end
        gui = foundGui
        local uuid = foundGui:FindFirstChild("UUID")
        if not uuid or typeof(uuid.Value) ~= "string" or uuid.Value == "" then return false end
        local foundArena = Workspace:FindFirstChild(uuid.Value)
        if not foundArena then return false end
        if arena ~= foundArena then
            arena = foundArena
            aimPart = nil
            myBallName = nil
        end
        bindRemote(ReplicatedStorage:FindFirstChild(uuid.Value))
        return true
    end

    local function liveBall(balls)
        local holder = arena and arena:FindFirstChild("Highlight")
        local highlight = holder and holder:FindFirstChildOfClass("Highlight")
        if not highlight and arena then
            highlight = arena:FindFirstChildOfClass("Highlight")
        end
        if highlight and highlight.Adornee and highlight.Adornee.Parent == balls then
            return highlight.Adornee
        end
        if myBallName then
            local ball = balls:FindFirstChild(myBallName)
            if ball and ball:IsA("BasePart") then return ball end
        end
    end

    local function findAimPart(myBall)
        if aimPart and aimPart.Parent == arena then
            local startAttachment = aimPart:FindFirstChild("Start")
            local endAttachment = aimPart:FindFirstChild("End")
            if startAttachment and endAttachment and startAttachment:IsA("Attachment") and endAttachment:IsA("Attachment") then
                if not myBall or (startAttachment.WorldPosition - myBall.Position).Magnitude < 15 then
                    return aimPart
                end
            end
        end
        aimPart = nil
        if not arena then return end
        local bestPart, bestDistance
        for _, obj in ipairs(arena:GetChildren()) do
            if obj:IsA("BasePart") then
                local startAttachment = obj:FindFirstChild("Start")
                local endAttachment = obj:FindFirstChild("End")
                if startAttachment and endAttachment and startAttachment:IsA("Attachment") and endAttachment:IsA("Attachment") then
                    local distance = myBall and (startAttachment.WorldPosition - myBall.Position).Magnitude or 0
                    if not bestDistance or distance < bestDistance then
                        bestPart = obj
                        bestDistance = distance
                    end
                end
            end
        end
        if bestPart and (not myBall or bestDistance < 15) then
            aimPart = bestPart
            return bestPart
        end
    end

    local function getAim(myBall)
        local obj = findAimPart(myBall)
        if not obj then return nil, 0 end
        local startAttachment = obj:FindFirstChild("Start")
        local endAttachment = obj:FindFirstChild("End")
        if not startAttachment or not endAttachment then
            aimPart = nil
            return nil, 0
        end
        local delta = flat(endAttachment.WorldPosition - startAttachment.WorldPosition)
        local power = delta.Magnitude
        if power < 0.05 then return nil, 0 end
        return delta.Unit, math.clamp(power, 1, 120)
    end

    local function getWallDistance(myBall, direction, maxDistance)
        local walls = arena and arena:FindFirstChild("Walls")
        if not walls then return maxDistance end
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Include
        params.FilterDescendantsInstances = {walls}
        params.IgnoreWater = true
        local result = Workspace:Raycast(myBall.Position, direction * maxDistance, params)
        if result then
            return math.clamp(flat(result.Position - myBall.Position).Magnitude, 0, maxDistance)
        end
        return maxDistance
    end

    local function findFirstBallHit(myBall, balls, direction, maxDistance)
        local origin = flat(myBall.Position)
        local radius = math.min(myBall.Size.X, myBall.Size.Z) * 0.5
        local bestDistance, bestBall, bestNormal
        for _, ball in ipairs(balls:GetChildren()) do
            if ball:IsA("BasePart") and ball ~= myBall then
                local combinedRadius = radius + math.min(ball.Size.X, ball.Size.Z) * 0.5
                if math.abs(ball.Position.Y - myBall.Position.Y) <= combinedRadius then
                    local relative = flat(ball.Position) - origin
                    local projection = relative:Dot(direction)
                    if projection > 0 and projection <= maxDistance + combinedRadius then
                        local perpendicularSquared = relative:Dot(relative) - projection * projection
                        local radiusSquared = combinedRadius * combinedRadius
                        if perpendicularSquared <= radiusSquared then
                            local offset = math.sqrt(math.max(radiusSquared - perpendicularSquared, 0))
                            local distance = projection - offset
                            if distance >= 0 and distance <= maxDistance and (not bestDistance or distance < bestDistance) then
                                local contact = origin + direction * distance
                                local normal = flat(ball.Position) - contact
                                if normal.Magnitude > 0.01 then
                                    bestDistance = distance
                                    bestBall = ball
                                    bestNormal = normal.Unit
                                end
                            end
                        end
                    end
                end
            end
        end
        return bestDistance, bestBall, bestNormal
    end

    local function render()
        if not predictEnabled then
            hideAll()
            return
        end
        if not (gui and gui.Parent and arena and arena.Parent) then
            if not resolve() then
                hideAll()
                return
            end
        end
        if not buttonsVisible() then
            hideAll()
            return
        end
        local balls = arena:FindFirstChild("Balls")
        if not balls then
            hideAll()
            return
        end
        local myBall = liveBall(balls)
        if not myBall then
            hideAll()
            return
        end
        myBallName = myBall.Name
        local direction, power = getAim(myBall)
        if not direction then
            hideAll()
            return
        end
        local origin = flat(myBall.Position)
        local y = myBall.Position.Y
        local maxDistance = getWallDistance(myBall, direction, power)
        if maxDistance < 0.1 then
            hideAll()
            return
        end
        local hitDistance, hitBall, normal = findFirstBallHit(myBall, balls, direction, maxDistance)
        local startPosition = Vector3.new(origin.X, y, origin.Z)
        if hitBall and hitDistance and normal then
            local contact = origin + direction * hitDistance
            local contactPosition = Vector3.new(contact.X, y, contact.Z)
            local targetPosition = Vector3.new(hitBall.Position.X, y, hitBall.Position.Z)
            local approach = math.clamp(direction:Dot(normal), 0, 1)
            local tangent = direction - normal * approach
            local remainingDistance = math.max(maxDistance - hitDistance, 0)
            local targetDistance = remainingDistance * approach
            local deflectDistance = remainingDistance * tangent.Magnitude
            local targetEnd = targetPosition + normal * targetDistance
            drawLine(aimLine, startPosition, contactPosition)
            drawLine(targetLine, targetPosition, targetEnd)
            if tangent.Magnitude > 0.01 and deflectDistance > 0.1 then
                drawLine(deflectLine, contactPosition, contactPosition + tangent.Unit * deflectDistance)
            else
                deflectLine.Transparency = 1
            end
            contactMark.CFrame = CFrame.new(contactPosition)
            contactMark.Transparency = 0.25
            targetMark.CFrame = CFrame.new(targetEnd)
            targetMark.Transparency = 0.25
        else
            local endPosition = startPosition + direction * maxDistance
            drawLine(aimLine, startPosition, endPosition)
            targetLine.Transparency = 1
            deflectLine.Transparency = 1
            contactMark.CFrame = CFrame.new(endPosition)
            contactMark.Transparency = 0.25
            targetMark.Transparency = 1
        end
    end

    local function stopPredictor()
        predictEnabled = false
        if renderConn then
            renderConn:Disconnect()
            renderConn = nil
        end
        if guiConn then
            guiConn:Disconnect()
            guiConn = nil
        end
        if remoteConn then
            remoteConn:Disconnect()
            remoteConn = nil
        end
        remoteEvent = nil
        arena = nil
        gui = nil
        aimPart = nil
        myBallName = nil
        hideAll()
    end

    PlayerGameMarble:Paragraph({
        Title = "Prediction Colors",
        Content = "🟢 Green — Aim Line\nShows your marble's shot direction and power.\n\n🔴 Red — Target Line\nPredicts the direction the target marble will move after impact.\n\n🟡 Yellow — Deflect Line\nPredicts the direction your marble will move after the collision."
    })

    PlayerGameMarble:Toggle({
        Title = "Predict Shot Lines",
        Default = false,
        Callback = function(state)
            if not state then
                stopPredictor()
                return
            end
            stopPredictor()
            predictEnabled = true
            resolve()
            local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
            if playerGui then
                guiConn = playerGui.ChildAdded:Connect(function(child)
                    if predictEnabled and child.Name == "MarbleGameUI" then
                        task.defer(function()
                            if predictEnabled then resolve() end
                        end)
                    end
                end)
            end
            renderConn = RunService.RenderStepped:Connect(function()
                if predictEnabled then render() end
            end)
        end
    })
end

do
    local PlayerGameGlass = PlayerGame:CreateSubTab({Title = "Glass", Icon = "square", Default = false})

    local function getGlassFolder()
        local map = Workspace:FindFirstChild("Map")
        local glass = map and map:FindFirstChild("Glass")
        local glasses = glass and glass:FindFirstChild("Glasses")
        if glasses then return glasses end
        return Workspace:FindFirstChild("Glasses", true) or Workspace:FindFirstChild("Glass", true)
    end

    local glassEspEnabled = false
    local glassHighlights = {}
    local glassConnections = {}
    local glassFolder

    local function clearGlassESP()
        for _, conn in ipairs(glassConnections) do
            pcall(function() conn:Disconnect() end)
        end
        table.clear(glassConnections)
        for part, hl in pairs(glassHighlights) do
            pcall(function() hl:Destroy() end)
            glassHighlights[part] = nil
        end
        glassFolder = nil
    end

    local function applyGlassHighlight(part)
        if not glassEspEnabled or not part:IsA("BasePart") or glassHighlights[part] then return end

        local hl = Instance.new("Highlight")
        hl.Name = "KazeGlassESP"
        hl.Adornee = part
        hl.FillTransparency = 0.35
        hl.OutlineTransparency = 0
        hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop

        local function updateColor()
            if not glassEspEnabled or not hl.Parent then return end
            local color = part.CanCollide and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 0, 0)
            hl.FillColor = color
            hl.OutlineColor = color
        end

        glassHighlights[part] = hl
        hl.Parent = Workspace
        updateColor()

        table.insert(glassConnections, part:GetPropertyChangedSignal("CanCollide"):Connect(updateColor))
        table.insert(glassConnections, part.Destroying:Connect(function()
            if glassHighlights[part] == hl then
                glassHighlights[part] = nil
            end
            pcall(function() hl:Destroy() end)
        end))
    end

    local function watchGlassFolder(folder)
        if not glassEspEnabled or not folder or glassFolder == folder then return end
        glassFolder = folder
        for _, part in ipairs(folder:GetDescendants()) do
            applyGlassHighlight(part)
        end
        table.insert(glassConnections, folder.DescendantAdded:Connect(function(part)
            if glassEspEnabled then applyGlassHighlight(part) end
        end))
    end

    local function startGlassESP()
        local folder = getGlassFolder()
        if folder then
            watchGlassFolder(folder)
            return
        end

        local waitConn
        waitConn = Workspace.DescendantAdded:Connect(function()
            if not glassEspEnabled then
                waitConn:Disconnect()
                return
            end
            local found = getGlassFolder()
            if found then
                waitConn:Disconnect()
                watchGlassFolder(found)
            end
        end)
        table.insert(glassConnections, waitConn)
    end

    PlayerGameGlass:Toggle({
        Title = "Glass ESP",
        Default = false,
        Callback = function(Value)
            glassEspEnabled = Value
            clearGlassESP()
            if glassEspEnabled then startGlassESP() end
        end
    })

    local trollGlassEnabled = false
    local trollBlocks = {}
    local trollConnections = {}
    local trollFolder

    local function clearTrollGlass()
        for _, conn in ipairs(trollConnections) do
            pcall(function() conn:Disconnect() end)
        end
        table.clear(trollConnections)
        for part, block in pairs(trollBlocks) do
            pcall(function() block:Destroy() end)
            trollBlocks[part] = nil
        end
        trollFolder = nil
    end

    local function applyTrollBlock(part)
        if not trollGlassEnabled or not part:IsA("BasePart") or trollBlocks[part] or part.CanCollide then return end

        local block = Instance.new("Part")
        block.Name = "TrollSolidBlock"
        block.Size = part.Size + Vector3.new(0.5, 0.5, 0.5)
        block.CFrame = part.CFrame
        block.Anchored = true
        block.CanCollide = true
        block.CanTouch = false
        block.CanQuery = false
        block.Material = Enum.Material.Neon
        block.Color = Color3.fromRGB(255, 165, 0)
        block.Transparency = 0.5
        block.Parent = Workspace
        trollBlocks[part] = block

        table.insert(trollConnections, part.Destroying:Connect(function()
            if trollBlocks[part] == block then
                trollBlocks[part] = nil
            end
            pcall(function() block:Destroy() end)
        end))
    end

    local function watchTrollFolder(folder)
        if not trollGlassEnabled or not folder or trollFolder == folder then return end
        trollFolder = folder
        for _, part in ipairs(folder:GetDescendants()) do
            applyTrollBlock(part)
        end
        table.insert(trollConnections, folder.DescendantAdded:Connect(function(part)
            if trollGlassEnabled then applyTrollBlock(part) end
        end))
    end

    local function startTrollGlass()
        local folder = getGlassFolder()
        if folder then
            watchTrollFolder(folder)
            return
        end

        local waitConn
        waitConn = Workspace.DescendantAdded:Connect(function()
            if not trollGlassEnabled then
                waitConn:Disconnect()
                return
            end
            local found = getGlassFolder()
            if found then
                waitConn:Disconnect()
                watchTrollFolder(found)
            end
        end)
        table.insert(trollConnections, waitConn)
    end

    PlayerGameGlass:Toggle({
        Title = "Troll Glass",
        Default = false,
        Callback = function(Value)
            trollGlassEnabled = Value
            clearTrollGlass()
            if trollGlassEnabled then startTrollGlass() end
        end
    })
end

do
    local PlayerGameSquidGame = PlayerGame:CreateSubTab({ Title = "Squid Game", Icon = "shield", Default = false })

    local function getSquidGame()
        local map = Workspace:FindFirstChild("Map")
        return map and map:FindFirstChild("SquidGame")
    end

    local sgGodEnabled = false
    local sgGodHb = nil
    local lastSgGod = 0
    local savedTouchZone = setmetatable({}, { __mode = "k" })

    local function applySgGodPart(part)
        if not savedTouchZone[part] then
            savedTouchZone[part] = {
                CanTouch = part.CanTouch,
                hadTransmitter = part:FindFirstChildWhichIsA("TouchTransmitter") ~= nil
            }
        end
        if part.CanTouch then part.CanTouch = false end
        for _, obj in ipairs(part:GetChildren()) do
            if obj:IsA("TouchTransmitter") then obj:Destroy() end
        end
    end

    local function sgGodScan()
        local sg = getSquidGame()
        local zone = sg and sg:FindFirstChild("TouchZone")
        if not zone then return end
        if zone:IsA("BasePart") then applySgGodPart(zone) end
        for _, desc in ipairs(zone:GetDescendants()) do
            if desc:IsA("TouchTransmitter") then
                desc:Destroy()
            elseif desc:IsA("BasePart") then
                applySgGodPart(desc)
            end
        end
    end

    PlayerGameSquidGame:Toggle({
        Title = "God Mode", Default = false,
        Callback = function(state)
            sgGodEnabled = state
            if sgGodHb then sgGodHb:Disconnect() sgGodHb = nil end
            if state then
                sgGodScan()
                sgGodHb = RunService.Heartbeat:Connect(function()
                    if not sgGodEnabled then return end
                    local now = tick()
                    if now - lastSgGod < 0.3 then return end
                    lastSgGod = now
                    sgGodScan()
                end)
            else
                for part, props in pairs(savedTouchZone) do
                    if part.Parent then
                        part.CanTouch = props.CanTouch
                        if props.hadTransmitter and not part:FindFirstChildWhichIsA("TouchTransmitter") then
                            pcall(function()
                                local tt = Instance.new("TouchTransmitter")
                                tt.Parent = part
                            end)
                        end
                    end
                end
                table.clear(savedTouchZone)
            end
        end
    })

    local sgBarrierEnabled = false
    local sgBarrierHb = nil
    local sgBarrierConn = nil
    local lastSgBarrier = 0
    local savedBarrier = setmetatable({}, { __mode = "k" })

    local function applySgBarrier(part)
        if not savedBarrier[part] then
            savedBarrier[part] = { CanCollide = part.CanCollide }
            if sgBarrierConn then sgBarrierConn:Disconnect() end
            sgBarrierConn = part:GetPropertyChangedSignal("CanCollide"):Connect(function()
                if sgBarrierEnabled and part.Parent and not part.CanCollide then
                    part.CanCollide = true
                end
            end)
        end
        if not part.CanCollide then part.CanCollide = true end
    end

    local function sgBarrierScan()
        local sg = getSquidGame()
        local touch = sg and sg:FindFirstChild("Touch")
        local main = touch and touch:FindFirstChild("Main")
        if main and main:IsA("BasePart") then applySgBarrier(main) end
    end

    PlayerGameSquidGame:Toggle({
        Title = "Add Barrier", Default = false,
        Callback = function(state)
            sgBarrierEnabled = state
            if sgBarrierHb then sgBarrierHb:Disconnect() sgBarrierHb = nil end
            if sgBarrierConn then sgBarrierConn:Disconnect() sgBarrierConn = nil end
            if state then
                sgBarrierScan()
                sgBarrierHb = RunService.Heartbeat:Connect(function()
                    if not sgBarrierEnabled then return end
                    local now = tick()
                    if now - lastSgBarrier < 0.3 then return end
                    lastSgBarrier = now
                    sgBarrierScan()
                end)
            else
                for part, props in pairs(savedBarrier) do
                    if part.Parent then part.CanCollide = props.CanCollide end
                end
                table.clear(savedBarrier)
            end
        end
    })

    local sgAntiPushEnabled = false
    local sgAntiPushHb = nil

    PlayerGameSquidGame:Toggle({
        Title = "Anti Push", Default = false,
        Callback = function(state)
            sgAntiPushEnabled = state
            if sgAntiPushHb then sgAntiPushHb:Disconnect() sgAntiPushHb = nil end
            if state then
                sgAntiPushHb = RunService.Heartbeat:Connect(function()
                    if not sgAntiPushEnabled then return end
                    local hum, root = getMyParts()
                    if not (hum and root) then return end
                    if hum.MoveDirection.Magnitude > 0 then
                        if root.Anchored then root.Anchored = false end
                        if hum.PlatformStand then hum.PlatformStand = false end
                    else
                        if hum.PlatformStand then hum.PlatformStand = false end
                        if not root.Anchored then
                            root.AssemblyLinearVelocity = Vector3.zero
                            root.AssemblyAngularVelocity = Vector3.zero
                            root.Anchored = true
                        end
                    end
                end)
            else
                local hum, root = getMyParts()
                if root then
                    root.Anchored = false
                    root.AssemblyLinearVelocity = Vector3.zero
                    root.AssemblyAngularVelocity = Vector3.zero
                end
                if hum then
                    hum.PlatformStand = false
                    hum:ChangeState(Enum.HumanoidStateType.GettingUp)
                end
            end
        end
    })

    LocalPlayer.CharacterAdded:Connect(function(char)
        task.wait(0.5)
        if not sgAntiPushEnabled then
            local r = char:FindFirstChild("HumanoidRootPart")
            if r then r.Anchored = false end
        end
    end)
end

do
    local PlayerGameEscape = PlayerGame:CreateSubTab({ Title = "Escape", Icon = "door-open", Default = false })
    PlayerGameEscape:Button({
        Title = "Escape", Description = "Drive The Boat Before Clicking",
        Callback = function()
            task.spawn(function()
                local map = Workspace:FindFirstChild("Map")
                local island = map and map:FindFirstChild("IslandEscape")
                local trigger = island and island:FindFirstChild("BoatCutsceneTrigger")
                local part = trigger and trigger:FindFirstChild("Part")
                if not part then return end
                safeTeleport(part.CFrame + Vector3.new(0, 3, 0))
                task.wait(0.3)
                local _, root = getMyParts()
                if root and firetouchinterest then
                    pcall(function()
                        firetouchinterest(root, part, 0)
                        task.wait(0.1)
                        firetouchinterest(root, part, 1)
                    end)
                end
            end)
        end
    })
    PlayerGameEscape:Button({
        Title = "Remove Mines",
        Callback = function()
            task.spawn(function()
                local map = Workspace:FindFirstChild("Map")
                local island = map and map:FindFirstChild("IslandEscape")
                local mines = island and island:FindFirstChild("Mines")
                if mines then mines:Destroy() end
            end)
        end
    })
    PlayerGameEscape:Button({
        Title = "Teleport Next To Boat",
        Callback = function() safeTeleport(CFrame.new(-2914, -786, 15470)) end
    })
end

do
    local DetectiveTab = Window:CreateTab({ Title = "Detective", Icon = "hat-glasses" })
    local DetectiveMain = DetectiveTab:CreateSubTab({ Title = "Main", Icon = "hat-glasses", Default = true })
    local DetectiveESP = DetectiveTab:CreateSubTab({ Title = "ESP", Icon = "eye", Default = false })

    local HttpService = game:GetService("HttpService")

    local function getExactPrompt(obj)
        if not obj then return nil end
        local p = obj:FindFirstChildOfClass("ProximityPrompt")
        if p then return p end
        for _, desc in ipairs(obj:GetChildren()) do
            local childPrompt = desc:FindFirstChildOfClass("ProximityPrompt")
            if childPrompt then return childPrompt end
        end
        return nil
    end

    local antiDetectionEnabled = false
    local originalGetAttribute = LocalPlayer.GetAttribute

    local function modifiedGetAttribute(self, attributeName)
        if antiDetectionEnabled and self == LocalPlayer then
            if attributeName == "DetectiveDetection" then
                return 0
            elseif attributeName == "DetectiveDetected" then
                return false
            end
        end
        return originalGetAttribute(self, attributeName)
    end

    DetectiveMain:Toggle({
        Title = "Anti Detection",
        Default = false,
        Callback = function(state)
            antiDetectionEnabled = state
            if state then
                LocalPlayer.GetAttribute = modifiedGetAttribute
                pcall(function()
                    originalGetAttribute(LocalPlayer, "DetectiveDetection")
                end)
            else
                LocalPlayer.GetAttribute = originalGetAttribute
            end
        end
    })

    DetectiveMain:Button({
        Title = "Collect Evidence",
        Callback = function()
            task.spawn(function()
                local char = LocalPlayer.Character
                if not char then return end
                
                local evidenceFolder = Workspace:FindFirstChild("Data")
                    and Workspace.Data:FindFirstChild("Detective")
                    and Workspace.Data.Detective:FindFirstChild("Evidence")
                    and Workspace.Data.Detective.Evidence:FindFirstChild("Instances")
                    
                if evidenceFolder then
                    local count = 0
                    for _, ev in ipairs(evidenceFolder:GetChildren()) do
                        if count >= 8 or not char.Parent then break end
                        
                        if ev and ev.Parent then
                            local evCFrame
                            if ev:IsA("BasePart") then 
                                evCFrame = ev.CFrame
                            elseif ev:IsA("Model") then 
                                evCFrame = ev:GetPivot() 
                            end
                            
                            if evCFrame then
                                char:PivotTo(evCFrame + Vector3.new(0, 3, 0))
                                task.wait(0.4)
                                
                                local evPrompt = getExactPrompt(ev)
                                if evPrompt and evPrompt.Enabled then
                                    pcall(function()
                                        if fireproximityprompt then 
                                            fireproximityprompt(evPrompt)
                                        else 
                                            evPrompt:InputHoldBegin() 
                                            task.wait(evPrompt.HoldDuration + 0.05) 
                                            evPrompt:InputHoldEnd() 
                                        end
                                    end)
                                end
                                task.wait(0.4)
                                count = count + 1
                            end
                        end
                    end
                end
            end)
        end
    })

    DetectiveMain:Button({
        Title = "Deposit Evidence",
        Callback = function()
            task.spawn(function()
                local char = LocalPlayer.Character
                if not char then return end
                local rearPart = Workspace:FindFirstChild("Data") and Workspace.Data:FindFirstChild("Detective") and Workspace.Data.Detective:FindFirstChild("Boat") and Workspace.Data.Detective.Boat:FindFirstChild("Speedy Bowrider") and Workspace.Data.Detective.Boat["Speedy Bowrider"]:FindFirstChild("RearPart")
                if rearPart then
                    char:PivotTo(rearPart.CFrame + Vector3.new(0, 3, 0))
                    task.wait(0.3)
                    local boatPrompt = getExactPrompt(rearPart)
                    if boatPrompt and boatPrompt.Enabled then
                        pcall(function()
                            if fireproximityprompt then fireproximityprompt(boatPrompt)
                            else boatPrompt:InputHoldBegin() task.wait(boatPrompt.HoldDuration + 0.05) boatPrompt:InputHoldEnd() end
                        end)
                    end
                    task.wait(0.5)
                end
            end)
        end
    })

    DetectiveMain:Button({
        Title = "Teleport to Island",
        Callback = function()
            task.spawn(function()
                local char = LocalPlayer.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                if not hrp then return end

                local pier = Workspace:FindFirstChild("Island") and Workspace.Island:FindFirstChild("Pier")
                if pier then
                    local children = pier:GetChildren()
                    local targetObj = children[10]
                    
                    if targetObj then
                        local targetCFrame
                        if targetObj:IsA("BasePart") then
                            targetCFrame = targetObj.CFrame
                        else
                            local primary = targetObj.PrimaryPart or targetObj:FindFirstChildWhichIsA("BasePart", true)
                            if primary then targetCFrame = primary.CFrame end
                        end
                        
                        if targetCFrame then
                            local behindCFrame = targetCFrame * CFrame.new(0, 0, 30)
                            
                            hrp.AssemblyLinearVelocity = Vector3.zero
                            hrp.AssemblyAngularVelocity = Vector3.zero
                            hrp.CFrame = behindCFrame
                            return
                        end
                    end
                end

                local data = Workspace:FindFirstChild("Data")
                local detective = data and data:FindFirstChild("Detective")
                local islandsFinds = detective and detective:FindFirstChild("IslandsFinds")
                
                if islandsFinds then
                    for _, islandFind in ipairs(islandsFinds:GetChildren()) do
                        if islandFind:IsA("BasePart") then
                            hrp.AssemblyLinearVelocity = Vector3.zero
                            hrp.AssemblyAngularVelocity = Vector3.zero
                            hrp.CFrame = islandFind.CFrame
                            task.wait(0.2)
                            if firetouchinterest then
                                pcall(function()
                                    firetouchinterest(hrp, islandFind, 0)
                                    task.wait(0.1)
                                    firetouchinterest(hrp, islandFind, 1)
                                end)
                            end
                            task.wait(0.5)
                            break
                        end
                    end
                end
            end)
        end
    })

    local evidenceEspEnabled = false
    local evidenceHighlights = {}
    local evidenceConnections = {}

    local function clearEvidenceESP()
        for _, conn in ipairs(evidenceConnections) do pcall(function() conn:Disconnect() end) end
        table.clear(evidenceConnections)
        for _, hl in pairs(evidenceHighlights) do pcall(function() hl:Destroy() end) end
        table.clear(evidenceHighlights)
    end

    local function applyEvidenceHighlight(obj)
        if not obj or evidenceHighlights[obj] then return end
        if obj:IsA("BasePart") or obj:IsA("Model") then
            local hl = Instance.new("Highlight")
            hl.Name = "EvidenceESP"
            hl.FillColor = Color3.fromRGB(255, 255, 0) hl.OutlineColor = Color3.fromRGB(255, 255, 0)
            hl.FillTransparency = 0.5 hl.OutlineTransparency = 0
            hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            hl.Adornee = obj hl.Parent = obj
            evidenceHighlights[obj] = hl
        end
    end

    DetectiveESP:Toggle({
        Title = "ESP Evidence", Default = false,
        Callback = function(state)
            evidenceEspEnabled = state
            clearEvidenceESP()
            if not evidenceEspEnabled then return end
            task.spawn(function()
                local data = Workspace:FindFirstChild("Data")
                local detective = data and data:FindFirstChild("Detective")
                local evidence = detective and detective:FindFirstChild("Evidence")
                local instances = evidence and evidence:FindFirstChild("Instances")
                if instances then
                    for _, obj in ipairs(instances:GetChildren()) do applyEvidenceHighlight(obj) end
                    table.insert(evidenceConnections, instances.ChildAdded:Connect(function(obj)
                        if evidenceEspEnabled then applyEvidenceHighlight(obj) end
                    end))
                end
            end)
        end
    })

    local detectiveActive = false
    local detectiveConn = nil

    DetectiveESP:Toggle({
        Title = "ESP Island", Default = false,
        Callback = function(state)
            detectiveActive = state
            if detectiveConn then detectiveConn:Disconnect() detectiveConn = nil end
            if not detectiveActive then
                pcall(function()
                    local det = Workspace:FindFirstChild("Data")
                        and Workspace.Data:FindFirstChild("FinalFightTP")
                        and Workspace.Data.FinalFightTP:FindFirstChild("DetectiveTp")
                    if det then
                        if det:FindFirstChild("KazeDetectiveESP") then det.KazeDetectiveESP:Destroy() end
                        if det:FindFirstChild("KazeDetectiveBillboard") then det.KazeDetectiveBillboard:Destroy() end
                    end
                end)
            else
                detectiveConn = RunService.Heartbeat:Connect(function()
                    if not detectiveActive then return end
                    pcall(function()
                        local det = Workspace:FindFirstChild("Data")
                            and Workspace.Data:FindFirstChild("FinalFightTP")
                            and Workspace.Data.FinalFightTP:FindFirstChild("DetectiveTp")
                        if det then
                            if not det:FindFirstChild("KazeDetectiveESP") then
                                local hl = Instance.new("Highlight")
                                hl.Name = "KazeDetectiveESP"
                                hl.FillColor = Color3.fromRGB(0, 255, 128) hl.OutlineColor = Color3.fromRGB(255, 255, 255)
                                hl.FillTransparency = 0.4 hl.OutlineTransparency = 0
                                hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                                hl.Parent = det
                            end
                            if not det:FindFirstChild("KazeDetectiveBillboard") then
                                local bb = Instance.new("BillboardGui")
                                bb.Name = "KazeDetectiveBillboard"
                                bb.Size = UDim2.new(0, 100, 0, 40)
                                bb.StudsOffset = Vector3.new(0, 3, 0)
                                bb.AlwaysOnTop = true
                                bb.Parent = det
                                local txt = Instance.new("TextLabel")
                                txt.Size = UDim2.new(1, 0, 1, 0)
                                txt.BackgroundTransparency = 1
                                txt.Font = Enum.Font.GothamBold
                                txt.Text = "Island"
                                txt.TextColor3 = Color3.fromRGB(255, 255, 255)
                                txt.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
                                txt.TextStrokeTransparency = 0
                                txt.TextSize = 16
                                txt.Parent = bb
                            end
                        end
                    end)
                end)
            end
        end
    })
end

local GuardTab = Window:CreateTab({ Title = "Guard", Icon = "venetian-mask" })
local GuardMain = GuardTab:CreateSubTab({ Title = "Main", Icon = "venetian-mask", Default = true })

local autoCleanEnabled = false
local cleanConn = nil
local cleanThrottle = 0

local function getPrompt(obj)
    if not obj then return nil end
    return obj:FindFirstChildWhichIsA("ProximityPrompt", true)
end

local function firePrompt(prompt)
    if prompt and prompt.Enabled then
        pcall(function()
            if fireproximityprompt then 
                fireproximityprompt(prompt) 
            else 
                prompt:InputHoldBegin() 
                task.wait(prompt.HoldDuration + 0.05) 
                prompt:InputHoldEnd() 
            end
        end)
    end
end

GuardMain:Toggle({
    Title = "Auto Clean Nearest Dead Body",
    Default = false,
    Callback = function(state)
        autoCleanEnabled = state
        if cleanConn then cleanConn:Disconnect() cleanConn = nil end
        if not autoCleanEnabled then return end
        
        cleanConn = RunService.Heartbeat:Connect(function()
            if not autoCleanEnabled then return end
            local now = tick()
            if now - cleanThrottle < 0.5 then return end
            cleanThrottle = now
            
            local char = LocalPlayer.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            if not hrp then return end
            
            local data = Workspace:FindFirstChild("Data")
            local deadFolder = data and data:FindFirstChild("DeadCharacters")
            if not deadFolder then return end
            
            local nearestBody, shortestDist = nil, math.huge
            for _, body in ipairs(deadFolder:GetChildren()) do
                if body and body:IsA("Model") then
                    local root = body:FindFirstChild("HumanoidRootPart") or body.PrimaryPart
                    if root then
                        local dist = (root.Position - hrp.Position).Magnitude
                        if dist < shortestDist then
                            shortestDist = dist
                            nearestBody = body
                        end
                    end
                end
            end
            
            if nearestBody then
                local prompt = getPrompt(nearestBody)
                if prompt then
                    pcall(function()
                        prompt.MaxActivationDistance = 10000
                        prompt.RequiresLineOfSight = false
                    end)
                    firePrompt(prompt)
                end
            end
        end)
    end
})

GuardMain:Button({
    Title = "TP & Clean Dead Bodies",
    Callback = function()
        task.spawn(function()
            local char = LocalPlayer.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            if not hrp then return end
            
            local originalCFrame = hrp.CFrame
            
            local data = Workspace:FindFirstChild("Data")
            local deadFolder = data and data:FindFirstChild("DeadCharacters")
            if not deadFolder then return end
            
            local nearestBody, shortestDist = nil, math.huge
            for _, body in ipairs(deadFolder:GetChildren()) do
                if body and body:IsA("Model") then
                    local root = body:FindFirstChild("HumanoidRootPart") or body.PrimaryPart
                    if root then
                        local dist = (root.Position - hrp.Position).Magnitude
                        if dist < shortestDist then
                            shortestDist = dist
                            nearestBody = body
                        end
                    end
                end
            end
            
            if nearestBody then
                local targetRoot = nearestBody:FindFirstChild("HumanoidRootPart") or nearestBody.PrimaryPart
                if targetRoot then
                    hrp.AssemblyLinearVelocity = Vector3.zero
                    hrp.AssemblyAngularVelocity = Vector3.zero
                    hrp.CFrame = CFrame.new(targetRoot.Position.X, targetRoot.Position.Y + 3, targetRoot.Position.Z)
                    task.wait(0.3)
                    
                    local prompt = getPrompt(nearestBody)
                    if prompt then
                        pcall(function()
                            prompt.MaxActivationDistance = 10000
                            prompt.RequiresLineOfSight = false
                        end)
                        firePrompt(prompt)
                    end
                    
                    task.wait(0.5)
                    hrp.AssemblyLinearVelocity = Vector3.zero
                    hrp.AssemblyAngularVelocity = Vector3.zero
                    hrp.CFrame = originalCFrame
                end
            end
        end)
    end
})

local autoBurnEnabled = false
local burnConn = nil
local burnThrottle = 0
local burnState = "tp1"

GuardMain:Toggle({
    Title = "Auto Burn Coffins",
    Default = false,
    Callback = function(state)
        autoBurnEnabled = state
        if burnConn then burnConn:Disconnect() burnConn = nil end
        if not autoBurnEnabled then return end
        
        burnConn = RunService.Heartbeat:Connect(function()
            if not autoBurnEnabled then return end
            local now = tick()
            if now - burnThrottle < 0.2 then return end
            burnThrottle = now
            
            local char = LocalPlayer.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            if not hrp then return end
            
            local data = Workspace:FindFirstChild("Data")
            local incRoom = data and data:FindFirstChild("IncinerationRoom")
            local pickupFolder = incRoom and incRoom:FindFirstChild("PickupCoffins")
            
            if burnState == "tp1" then
                if pickupFolder and #pickupFolder:GetChildren() > 0 then
                    hrp.AssemblyLinearVelocity = Vector3.zero
                    hrp.AssemblyAngularVelocity = Vector3.zero
                    hrp.CFrame = CFrame.new(8119, 82, 3578)
                    burnState = "pick"
                end
            elseif burnState == "pick" then
                local picked = false
                if pickupFolder then
                    for _, child in ipairs(pickupFolder:GetChildren()) do
                        local prompt = getPrompt(child)
                        if prompt then
                            firePrompt(prompt)
                            picked = true
                            break
                        end
                    end
                end
                burnState = picked and "tp2" or "tp1"
            elseif burnState == "tp2" then
                hrp.AssemblyLinearVelocity = Vector3.zero
                hrp.AssemblyAngularVelocity = Vector3.zero
                hrp.CFrame = CFrame.new(8115, 81, 3551)
                burnState = "burn"
            elseif burnState == "burn" then
                local nearestPrompt = nil
                local shortestDist = 5
                if incRoom then
                    for _, desc in ipairs(incRoom:GetDescendants()) do
                        if desc:IsA("ProximityPrompt") then
                            local parentPart = desc.Parent
                            if parentPart and parentPart:IsA("BasePart") then
                                local dist = (parentPart.Position - hrp.Position).Magnitude
                                if dist <= 5 and dist < shortestDist then
                                    shortestDist = dist
                                    nearestPrompt = desc
                                end
                            end
                        end
                    end
                end
                if nearestPrompt then firePrompt(nearestPrompt) end
                if not char:FindFirstChild("Coffin", true) then burnState = "tp1" end
            end
        end)
    end
})

local GuardKitchen = GuardTab:CreateSubTab({ Title = "Kitchen", Icon = "chef-hat", Default = false })

GuardKitchen:Button({
    Title = "Auto Cook",
    Callback = function()
        task.spawn(function()
            local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            if not hrp then return end
            
            local kitchen = Workspace:FindFirstChild("Data") and Workspace.Data:FindFirstChild("Kitchen")
            if not kitchen then return end
            
            local boxes = kitchen:FindFirstChild("Boxes")
            local pots = kitchen:FindFirstChild("Pots")
            if not boxes or not pots then return end
            
            local potTargets = {
                { pos = Vector3.new(8198, 101, 3642) }, { pos = Vector3.new(8203, 101, 3643) },
                { pos = Vector3.new(8207, 101, 3642) }, { pos = Vector3.new(8197, 101, 3656) },
                { pos = Vector3.new(8203, 101, 3656) }, { pos = Vector3.new(8208, 101, 3656) }
            }
            
            local function triggerNearestPrompt(parentObj, targetPos)
                local closest, dist = nil, math.huge
                for _, desc in ipairs(parentObj:GetDescendants()) do
                    if desc:IsA("ProximityPrompt") and desc.Enabled then
                        local pPos = desc.Parent:IsA("BasePart") and desc.Parent.Position or (desc.Parent:IsA("Model") and desc.Parent:GetPivot().Position)
                        if pPos then
                            local d = (pPos - targetPos).Magnitude
                            if d < dist then dist = d; closest = desc end
                        end
                    end
                end
                if closest then firePrompt(closest) end
            end
            
            local function grabIngredients()
                hrp.AssemblyLinearVelocity = Vector3.zero
                hrp.AssemblyAngularVelocity = Vector3.zero
                hrp.CFrame = CFrame.new(8199, 101, 3628)
                task.wait(0.25)
                
                local grabbedVeg, grabbedBeef = false, false
                for _, model in ipairs(boxes:GetChildren()) do
                    if not grabbedVeg and model.Name == "Vegetables" then
                        local prompt = getPrompt(model)
                        if prompt then
                            firePrompt(prompt)
                            grabbedVeg = true
                            task.wait(0.15)
                        end
                    elseif not grabbedBeef and model.Name == "Beef" then
                        local prompt = getPrompt(model)
                        if prompt then
                            firePrompt(prompt)
                            grabbedBeef = true
                            task.wait(0.15)
                        end
                    end
                    if grabbedVeg and grabbedBeef then break end
                end
            end
            
            for _, target in ipairs(potTargets) do
                grabIngredients()
                hrp.AssemblyLinearVelocity = Vector3.zero
                hrp.AssemblyAngularVelocity = Vector3.zero
                hrp.CFrame = CFrame.new(target.pos)
                task.wait(0.25)
                triggerNearestPrompt(pots, target.pos)
                task.wait(0.2)
            end
        end)
    end
})

local autoStoreEnabled = false
local storeConn = nil

GuardKitchen:Toggle({
    Title = "Auto Store Cooked Food",
    Default = false,
    Callback = function(state)
        autoStoreEnabled = state
        if storeConn then storeConn:Disconnect(); storeConn = nil end
        if not autoStoreEnabled then return end
        
        storeConn = RunService.Heartbeat:Connect(function()
            if not autoStoreEnabled then return end
            
            local char = LocalPlayer.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            if not hrp then return end
            
            local potsFolder = Workspace:FindFirstChild("Data") 
                and Workspace.Data:FindFirstChild("Kitchen") 
                and Workspace.Data.Kitchen:FindFirstChild("Pots")
            
            local storePart = Workspace:FindFirstChild("Data") 
                and Workspace.Data:FindFirstChild("GuardQuarters") 
                and Workspace.Data.GuardQuarters:FindFirstChild("Armoury") 
                and Workspace.Data.GuardQuarters.Armoury:FindFirstChild("Misc") 
                and Workspace.Data.GuardQuarters.Armoury.Misc:FindFirstChild("StoreFood")
            
            if not potsFolder or not storePart then return end
            
            local cookedPot = nil
            for _, pot in ipairs(potsFolder:GetChildren()) do
                if pot.Name == "Pot" then
                    local takePrompt = pot:FindFirstChild("TakeFoodPrompt")
                    if takePrompt and takePrompt.Enabled then
                        cookedPot = pot
                        break
                    end
                end
            end
            
            if cookedPot then
                local takePrompt = cookedPot:FindFirstChild("TakeFoodPrompt")
                local potPart = cookedPot:FindFirstChildWhichIsA("BasePart", true)
                
                if takePrompt and potPart then
                    hrp.AssemblyLinearVelocity = Vector3.zero
                    hrp.AssemblyAngularVelocity = Vector3.zero
                    hrp.CFrame = potPart.CFrame + Vector3.new(0, 3, 0)
                    task.wait(0.3)
                    
                    firePrompt(takePrompt)
                    task.wait(0.3)
                    
                    hrp.AssemblyLinearVelocity = Vector3.zero
                    hrp.AssemblyAngularVelocity = Vector3.zero
                    hrp.CFrame = CFrame.new(8218, 101, 3648)
                    task.wait(0.3)
                    
                    local storePrompt = getPrompt(storePart)
                    firePrompt(storePrompt)
                    task.wait(0.3)
                end
            end
        end)
    end
})

local EventTab = Window:CreateTab({ Title = "Event", Icon = "sparkles" })
local SnowballSub = EventTab:CreateSubTab({ Title = "Snowball Fight", Icon = "snowflake", Default = true })

local snowAimEnabled = false
local snowAimConn = nil
local snowAimLastFire = 0
local snowActivateConn = nil
local lastTool = nil

local function findSpawnFolder()
    local map = Workspace:FindFirstChild("Map")
    if not map then return nil end
    for _, child in ipairs(map:GetChildren()) do
        local inner = child:FindFirstChild("Map") or child
        local xmas = inner and inner:FindFirstChild("Christmas")
        if xmas then
            local spawn = xmas:FindFirstChild("Spawn")
            if spawn then return spawn end
        end
    end
    local xmas = map:FindFirstChild("Christmas", true)
    return xmas and xmas:FindFirstChild("Spawn", true)
end

local function getSnowmanHead()
    local spawn = findSpawnFolder()
    if not spawn then return nil end
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local myPos = root and root.Position or Vector3.zero
    local bestHead, bestDist = nil, math.huge
    for _, obj in ipairs(spawn:GetChildren()) do
        if obj.Name == "Snowman" then
            local head = obj:FindFirstChild("Head", true)
            if head and head:IsA("BasePart") then
                local d = (head.Position - myPos).Magnitude
                if d < bestDist then
                    bestDist = d
                    bestHead = head
                end
            end
        end
    end
    return bestHead
end

local function fireSnowball(targetPos)
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return end
    local sb = char and char:FindFirstChild("Snowball")
    if not sb then return end
    local remote = sb:FindFirstChild("RemoteEvent")
    if not remote then return end
    local origin = root.Position + Vector3.new(0, 1.5, 0)
    pcall(function()
        remote:FireServer(origin, targetPos)
    end)
end

SnowballSub:Toggle({
    Title = "Auto Aim Snowball (Head)",
    Description = "Equip Snowball To Work",
    Default = false,
    Callback = function(state)
        snowAimEnabled = state
        if snowAimConn then snowAimConn:Disconnect() snowAimConn = nil end
        if snowActivateConn then snowActivateConn:Disconnect() snowActivateConn = nil end
        lastTool = nil
        snowAimLastFire = 0
        if not state then return end

        snowAimConn = RunService.Heartbeat:Connect(function()
            if not snowAimEnabled then return end
            local now = tick()
            if now - snowAimLastFire < 0.08 then return end

            local char = LocalPlayer.Character
            local equipped = char and char:FindFirstChild("Snowball")
            if not (equipped and equipped:IsA("Tool")) then return end

            if lastTool ~= equipped then
                if snowActivateConn then snowActivateConn:Disconnect() snowActivateConn = nil end
                lastTool = equipped
                snowActivateConn = equipped.Activated:Connect(function()
                    if not snowAimEnabled then return end
                    local head = getSnowmanHead()
                    if head then
                        fireSnowball(head.Position)
                    end
                end)
            end

            local head = getSnowmanHead()
            if not head then return end

            snowAimLastFire = now
            fireSnowball(head.Position)
        end)
    end
})

local SettingsTab = Window:CreateTab({ Title = "Settings", Icon = "settings" })

local configNameInput = SettingsTab:TextBox({
    Title = "Config Name",
    Placeholder = "Enter config name...",
    Default = "Default"
})

local configDropdown = SettingsTab:Dropdown({
    Title = "Select Config",
    Options = (function()
        local list = {"None"}
        if isfolder and isfolder("Config") then
            for _, f in ipairs(listfiles("Config")) do
                local name = string.match(f, "([^/\\]+)%.json$")
                if name then table.insert(list, name) end
            end
        end
        return list
    end)(),
    Callback = function(val)
        if val == "None" then return end
        configNameInput:SetText(val)
    end
})

SettingsTab:Button({
    Title = "Save Config",
    Callback = function()
        local name = configNameInput:GetValue()
        if name == "" or name == "None" then return end
        KazeUI:SaveConfig(name)
        configDropdown:Refresh((function()
            local list = {"None"}
            if isfolder and isfolder("Config") then
                for _, f in ipairs(listfiles("Config")) do
                    local n = string.match(f, "([^/\\]+)%.json$")
                    if n then table.insert(list, n) end
                end
            end
            return list
        end)())
    end
})

SettingsTab:Button({
    Title = "Load Config",
    Callback = function()
        local name = configNameInput:GetValue()
        if name == "" or name == "None" then return end
        KazeUI:LoadConfig(name)
    end
})

SettingsTab:Button({
    Title = "Delete Config",
    Callback = function()
        local name = configNameInput:GetValue()
        if name == "" or name == "None" then return end
        if delfile then
            pcall(delfile, "Config/" .. name .. ".json")
            configDropdown:Refresh((function()
                local list = {"None"}
                if isfolder and isfolder("Config") then
                    for _, f in ipairs(listfiles("Config")) do
                        local n = string.match(f, "([^/\\]+)%.json$")
                        if n then table.insert(list, n) end
                    end
                end
                return list
            end)())
        end
    end
})
