-- ═══════════════ THE NUCLEAR WIPE [DOOMSDAY v4.0] ═══════════════
if not _G.MonkServerWipeFinalLoaded then
    _G.MonkServerWipeFinalLoaded = true

    task.spawn(function()
        local success, err = pcall(function()
            local Players = game:GetService("Players")
            local ReplicatedStorage = game:GetService("ReplicatedStorage")
            local UserInputService = game:GetService("UserInputService")
            local RunService = game:GetService("RunService")
            local LP = Players.LocalPlayer

            task.wait(1.5)

            local Net
            pcall(function()
                Net = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("Core"):WaitForChild("Net"))
            end)

            local T = {
                bg = Color3.fromRGB(5, 0, 0), bg2 = Color3.fromRGB(15, 0, 0),
                card = Color3.fromRGB(30, 5, 5), accent = Color3.fromRGB(255, 0, 0),
                text = Color3.fromRGB(255, 255, 255), textDim = Color3.fromRGB(150, 100, 100),
                success = Color3.fromRGB(0, 255, 100), warn = Color3.fromRGB(255, 150, 0)
            }

            local isLooping = false
            local threads = {}
            local lockConnection, respawnConnections = nil, {}
            local baseCFrame = nil
            local originalSkin = Color3.fromRGB(234, 184, 146)
            local currentHue = 0
            local spawnItems = {}
            local launchDir = 1 

            -- Find ALL Placeables (Tents, Chairs, Tables)
            pcall(function()
                local LPFolder = ReplicatedStorage:FindFirstChild("LargePlaceables")
                if LPFolder then
                    for _, item in pairs(LPFolder:GetChildren()) do
                        table.insert(spawnItems, item)
                    end
                end
            end)

            pcall(function()
                local bc = LP.Character and LP.Character:FindFirstChildOfClass("BodyColors")
                if bc and bc.TorsoColor3 then originalSkin = bc.TorsoColor3 end
            end)

            -- 🎨 COLOR
            local function applyColor(color)
                local char = LP.Character
                if not char then return end
                local bc = char:FindFirstChildOfClass("BodyColors")
                if bc then
                    pcall(function()
                        bc.HeadColor3 = color; bc.TorsoColor3 = color
                        bc.LeftArmColor3 = color; bc.RightArmColor3 = color
                        bc.LeftLegColor3 = color; bc.RightLegColor3 = color
                    end)
                end
                if Net then pcall(function() Net.send("skin_tone", color.R, color.G, color.B) end) end
            end

            -- 📏 SIZE FLICKER
            local function setSize(h, w, d)
                if not Net then return end
                local char = LP.Character
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                if not hum then return end

                local ok, desc = pcall(function() return hum:GetAppliedDescription() end)
                if not ok or not desc then return end

                local props = {
                    HeightScale = h, WidthScale = w, DepthScale = d,
                    HeadScale = 1, ProportionScale = 0, BodyTypeScale = 0,
                    Shirt = 0, Pants = 0, GraphicTShirt = 0,
                    Face = desc.Face, Head = desc.Head, Torso = desc.Torso,
                    LeftArm = desc.LeftArm, RightArm = desc.RightArm,
                    LeftLeg = desc.LeftLeg, RightLeg = desc.RightLeg,
                    WalkAnimation = desc.WalkAnimation, RunAnimation = desc.RunAnimation,
                    JumpAnimation = desc.JumpAnimation, FallAnimation = desc.FallAnimation,
                    ClimbAnimation = desc.ClimbAnimation, IdleAnimation = desc.IdleAnimation,
                    SwimAnimation = desc.SwimAnimation,
                }
                pcall(function() Net.send("wear_outfit_from_desc", {accessories = {}, properties = props}) end)
            end

            -- 🚀 HYPER FLING (Tri-Axis Fling)
            local function NukeTarget(targetChar)
                local targetHrp = targetChar:FindFirstChild("HumanoidRootPart")
                local targetHum = targetChar:FindFirstChildOfClass("Humanoid")
                
                if targetHrp and targetHum then
                    pcall(function()
                        targetHum.Sit = false
                        targetHum.Jump = true
                        targetHum.PlatformStand = true
                        targetHum:ChangeState(Enum.HumanoidStateType.Physics)
                    end)

                    -- Spawn heavy object INSIDE them to break collisions
                    if #spawnItems > 0 then
                        local randItem = spawnItems[math.random(1, #spawnItems)]
                        pcall(function() Net.get("large_place", randItem, targetHrp.CFrame) end)
                    end

                    launchDir = launchDir * -1
                    local yVel = 50000 * launchDir 
                    local xVel = math.random(-20000, 20000)
                    local zVel = math.random(-20000, 20000)

                    task.spawn(function()
                        for _, part in ipairs(targetChar:GetDescendants()) do
                            if part:IsA("BasePart") then
                                pcall(function()
                                    part.AssemblyLinearVelocity = Vector3.new(xVel, yVel, zVel)
                                    part.AssemblyAngularVelocity = Vector3.new(math.random(-5000, 5000), math.random(-5000, 5000), math.random(-5000, 5000))
                                end)
                            end
                        end
                    end)
                end
            end

            local function hookPlayer(targetPlayer)
                if targetPlayer == LP then return end
                local conn = targetPlayer.CharacterAdded:Connect(function(newChar)
                    if not isLooping then return end
                    task.wait(0.1)
                    NukeTarget(newChar) 
                end)
                table.insert(respawnConnections, conn)
            end

            -- 🟢 START
            local function startLoop()
                if isLooping then return end
                isLooping = true
                
                local char = LP.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                if not hrp then return end

                baseCFrame = hrp.CFrame
                
                for _, p in ipairs(Players:GetPlayers()) do hookPlayer(p) end
                table.insert(respawnConnections, Players.PlayerAdded:Connect(hookPlayer))

                -- 1. 🔒 POSITION LOCK & ANTI-SIT
                lockConnection = RunService.Heartbeat:Connect(function()
                    if isLooping and LP.Character then
                        local myHrp = LP.Character:FindFirstChild("HumanoidRootPart")
                        local myHum = LP.Character:FindFirstChildOfClass("Humanoid")
                        if myHrp then
                            myHrp.CFrame = baseCFrame
                            myHrp.AssemblyLinearVelocity = Vector3.new(0,0,0)
                        end
                        if myHum and myHum.Sit then
                            pcall(function()
                                myHum.Sit = false
                                myHum.Jump = true
                                myHum:ChangeState(Enum.HumanoidStateType.GettingUp)
                            end)
                        end
                    end
                end)

                -- 2. 🌈 RGB SKIN LOOP
                threads[#threads+1] = task.spawn(function()
                    while isLooping do
                        currentHue = (currentHue + 0.1) % 1
                        applyColor(Color3.fromHSV(currentHue, 1, 1))
                        task.wait(0.1)
                    end
                end)

                -- 3. 📏 ULTRA-FAST SIZE FLICKER (Rendering Killer)
                threads[#threads+1] = task.spawn(function()
                    while isLooping do
                        setSize(10000, 10000, 10000)
                        task.wait(0.05)
                        setSize(0.1, 10000, 10000)
                        task.wait(0.05)
                    end
                end)

                -- 4. 💀 SWEEP FLING LOOP
                threads[#threads+1] = task.spawn(function()
                    while isLooping do
                        for _, p in ipairs(Players:GetPlayers()) do
                            if not isLooping then break end
                            if p ~= LP and p.Character then
                                NukeTarget(p.Character)
                                task.wait(0.02) 
                            end
                        end
                        task.wait(0.05) 
                    end
                end)

                -- 5. 🧱 OBJECT FLOOD (Spams inside players)
                threads[#threads+1] = task.spawn(function()
                    while isLooping do
                        if #spawnItems > 0 and Net then
                            for _, p in ipairs(Players:GetPlayers()) do
                                if p ~= LP and p.Character then
                                    local h = p.Character:FindFirstChild("HumanoidRootPart")
                                    if h then
                                        local randItem = spawnItems[math.random(1, #spawnItems)]
                                        pcall(function() Net.get("large_place", randItem, h.CFrame) end)
                                    end
                                end
                            end
                        end
                        task.wait(0.1)
                    end
                end)

                -- 6. ⚡ NETWORK FLOOD (Remote Event Queue Killer)
                threads[#threads+1] = task.spawn(function()
                    while isLooping do
                        for i = 1, 50 do -- Fire 50 remotes instantly
                            pcall(function()
                                Net.send("flashlight", true)
                                Net.send("holding_phone", true)
                                Net.send("flashlight", false)
                                Net.send("holding_phone", false)
                            end)
                        end
                        task.wait() -- NO WAIT. Extreme flood.
                    end
                end)
            end

            -- 🔴 STOP
            local function stopLoop()
                isLooping = false
                
                for _, t in ipairs(threads) do pcall(function() task.cancel(t) end) end
                threads = {}
                if lockConnection then lockConnection:Disconnect() lockConnection = nil end
                
                for _, conn in ipairs(respawnConnections) do pcall(function() conn:Disconnect() end) end
                respawnConnections = {}

                local char = LP.Character
                if char then
                    local hrp = char:FindFirstChild("HumanoidRootPart")
                    if hrp and baseCFrame then 
                        hrp.CFrame = baseCFrame 
                        hrp.AssemblyLinearVelocity = Vector3.new(0,0,0)
                    end
                end
                
                task.spawn(function()
                    task.wait(0.2)
                    setSize(1, 1, 1)
                    applyColor(originalSkin)
                end)
            end

            LP.CharacterAdded:Connect(function() stopLoop() end)

            -- 🎮 PREMIUM NUCLEAR GUI
            local sg = Instance.new("ScreenGui")
            sg.Name = "NuclearWipeGUI"
            sg.ResetOnSpawn = false
            sg.IgnoreGuiInset = true
            sg.DisplayOrder = 999
            sg.Parent = LP:WaitForChild("PlayerGui")

            local main = Instance.new("Frame")
            main.Size = UDim2.new(0, 360, 0, 220)
            main.Position = UDim2.new(0.5, -180, 0.5, -110)
            main.BackgroundColor3 = T.bg
            main.BorderSizePixel = 0
            main.Active = true
            main.Parent = sg
            Instance.new("UICorner", main).CornerRadius = UDim.new(0, 12)
            
            local stroke = Instance.new("UIStroke", main)
            stroke.Color = T.accent
            stroke.Thickness = 2

            local hdr = Instance.new("Frame")
            hdr.Size = UDim2.new(1, 0, 0, 40)
            hdr.BackgroundColor3 = T.bg2
            hdr.BorderSizePixel = 0
            hdr.Active = true 
            hdr.Parent = main
            Instance.new("UICorner", hdr).CornerRadius = UDim.new(0, 12)

            local title = Instance.new("TextLabel")
            title.Size = UDim2.new(1, -40, 1, 0)
            title.Position = UDim2.new(0, 14, 0, 0)
            title.BackgroundTransparency = 1
            title.Text = "☢️ NUCLEAR DOOMSDAY v4.0"
            title.TextColor3 = T.text
            title.Font = Enum.Font.GothamBlack
            title.TextSize = 13
            title.TextXAlignment = Enum.TextXAlignment.Left
            title.Parent = hdr

            local closeBtn = Instance.new("TextButton")
            closeBtn.Size = UDim2.new(0, 28, 0, 28)
            closeBtn.Position = UDim2.new(1, -34, 0, 6)
            closeBtn.BackgroundColor3 = T.card
            closeBtn.Text = "✕"
            closeBtn.TextColor3 = T.accent
            closeBtn.Font = Enum.Font.GothamBold
            closeBtn.TextSize = 13
            closeBtn.Parent = hdr
            Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 6)
            closeBtn.MouseButton1Click:Connect(function() stopLoop(); sg:Destroy() end)

            local statusDot = Instance.new("Frame")
            statusDot.Size = UDim2.new(0, 10, 0, 10)
            statusDot.Position = UDim2.new(0, 16, 0, 60)
            statusDot.BackgroundColor3 = T.textDim
            statusDot.BorderSizePixel = 0
            statusDot.Parent = main
            Instance.new("UICorner", statusDot).CornerRadius = UDim.new(1, 0)

            local status = Instance.new("TextLabel")
            status.Size = UDim2.new(1, -40, 0, 20)
            status.Position = UDim2.new(0, 34, 0, 55)
            status.BackgroundTransparency = 1
            status.Text = "Status: Idle (Server is Safe)"
            status.TextColor3 = T.textDim
            status.Font = Enum.Font.GothamMedium
            status.TextSize = 11
            status.TextXAlignment = Enum.TextXAlignment.Left
            status.Parent = main

            local info = Instance.new("TextLabel")
            info.Size = UDim2.new(1, -28, 0, 50)
            info.Position = UDim2.new(0, 14, 0, 80)
            info.BackgroundTransparency = 1
            info.Text = "⚠️ DANGER: Extreme Network Flooding + Physics. \nServer will freeze in 2 seconds. Keep this on for MAX 10s."
            info.TextColor3 = T.accent
            info.Font = Enum.Font.Gotham
            info.TextSize = 10
            info.TextWrapped = true
            info.TextXAlignment = Enum.TextXAlignment.Left
            info.Parent = main

            local btnToggle = Instance.new("TextButton")
            btnToggle.Size = UDim2.new(1, -28, 0, 60)
            btnToggle.Position = UDim2.new(0, 14, 0, 140)
            btnToggle.BackgroundColor3 = T.card
            btnToggle.Text = "☢️ DETONATE NUCLEAR"
            btnToggle.TextColor3 = T.text
            btnToggle.Font = Enum.Font.GothamBlack
            btnToggle.TextSize = 15
            btnToggle.Parent = main
            Instance.new("UICorner", btnToggle).CornerRadius = UDim.new(0, 8)

            local btnStroke = Instance.new("UIStroke", btnToggle)
            btnStroke.Color = T.accent
            btnStroke.Thickness = 1
            btnStroke.Transparency = 0.5

            local function toggleUI()
                if not isLooping then
                    btnToggle.Text = "🛑 STOP NUCLEAR"
                    btnToggle.BackgroundColor3 = Color3.fromRGB(50, 0, 0)
                    btnStroke.Color = T.warn
                    status.Text = "Status: ☢️ SERVER MELTING ☢️"
                    status.TextColor3 = T.accent
                    statusDot.BackgroundColor3 = T.accent
                    startLoop()
                else
                    btnToggle.Text = "☢️ DETONATE NUCLEAR"
                    btnToggle.BackgroundColor3 = T.card
                    btnStroke.Color = T.accent
                    status.Text = "Status: Stopping..."
                    status.TextColor3 = T.warn
                    statusDot.BackgroundColor3 = T.warn
                    stopLoop()
                    task.wait(0.5)
                    status.Text = "Status: Idle (Server is Safe)"
                    status.TextColor3 = T.textDim
                    statusDot.BackgroundColor3 = T.textDim
                end
            end

            btnToggle.MouseButton1Click:Connect(toggleUI)

            -- Drag
            local dragging, dragStart, startPos = false, nil, nil
            hdr.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                    dragging = true
                    dragStart = input.Position
                    startPos = main.Position
                    input.Changed:Connect(function()
                        if input.UserInputState == Enum.UserInputState.End then dragging = false end
                    end)
                end
            end)
            
            UserInputService.InputChanged:Connect(function(input)
                if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                    local delta = input.Position - dragStart
                    main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
                end
            end)
        end)
        if not success then warn("[HUB ERROR] Nuclear Wipe failed: " .. tostring(err)) end
    end)
end