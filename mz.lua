-- ═══════════════════════════════════════════════════════════════════════════
--   MONK HUB  •  v9.2 TROLL EDITION (Executor Parser Fix)
--   Made By MONK
-- ═══════════════════════════════════════════════════════════════════════════
if not _G.MonkSkyCoverLoaded then
    _G.MonkSkyCoverLoaded = true

    task.spawn(function()
        local success, err = pcall(function()
            local Players           = game:GetService("Players")
            local ReplicatedStorage = game:GetService("ReplicatedStorage")
            local UserInputService  = game:GetService("UserInputService")
            local TweenService      = game:GetService("TweenService")
            local RunService        = game:GetService("RunService")
            local Lighting          = game:GetService("Lighting")
            local LP = Players.LocalPlayer

            task.wait(1.5)

            local Net
            pcall(function()
                Net = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("Core"):WaitForChild("Net"))
            end)
            if not Net then warn("[MonkHub] Net module missing") end

            -- ══════════════════════════ THEME ══════════════════════════
            local T = {
                bg       = Color3.fromRGB(10, 11, 18),
                bg2      = Color3.fromRGB(16, 18, 28),
                bg3      = Color3.fromRGB(22, 25, 38),
                card     = Color3.fromRGB(30, 34, 50),
                accent   = Color3.fromRGB(255, 122, 24),
                accent2  = Color3.fromRGB(255, 48, 92),
                gold     = Color3.fromRGB(255, 205, 70),
                text     = Color3.fromRGB(245, 247, 252),
                textDim  = Color3.fromRGB(140, 148, 168),
                danger   = Color3.fromRGB(255, 78, 96),
                success  = Color3.fromRGB(80, 220, 130),
                warn     = Color3.fromRGB(255, 185, 60),
                purple   = Color3.fromRGB(160, 100, 255),
                troll    = Color3.fromRGB(255, 0, 100),
                ground   = Color3.fromRGB(0, 170, 240),
                sky      = Color3.fromRGB(120, 75, 255),
            }
            local FONT_B, FONT_M, FONT_R = Enum.Font.GothamBold, Enum.Font.GothamMedium, Enum.Font.Gotham

            local function tween(obj, props, dur, style)
                local t = TweenService:Create(obj, TweenInfo.new(dur or 0.2, style or Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props)
                t:Play()
                return t
            end

            local function mk(class, props, parent)
                local o = Instance.new(class)
                for k, v in pairs(props) do o[k] = v end
                if parent then o.Parent = parent end
                return o
            end
            
            local function corner(o, r) return mk("UICorner", {CornerRadius = UDim.new(0, r)}, o) end
            local function outline(o, c, th, tr)
                return mk("UIStroke", {Color = c, Thickness = th or 1, Transparency = tr or 0.5,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, o)
            end
            
            -- 🔥 FIX: Simple 2-color gradient builder (no helpers, pure table)
            local function gradient(o, c1, c2, rot)
                local cs = ColorSequence.new({
                    ColorSequenceKeypoint.new(0, c1),
                    ColorSequenceKeypoint.new(1, c2)
                })
                return mk("UIGradient", {Color = cs, Rotation = rot or 0}, o)
            end
            
            local function label(parent, text, size, font, color, x, y, w, h, align)
                return mk("TextLabel", {
                    BackgroundTransparency = 1, Text = text, TextSize = size, Font = font,
                    TextColor3 = color, Position = UDim2.new(0, x, 0, y), Size = UDim2.new(0, w, 0, h),
                    TextXAlignment = align or Enum.TextXAlignment.Left,
                }, parent)
            end

            -- ══════════════════════════ HELPERS ══════════════════════════
            local function safeGet(desc, prop, default)
                local ok, v = pcall(function() return desc[prop] end)
                if ok and v ~= nil then return v end
                return default
            end

            local function normalizeAccType(accType)
                if not accType then return nil end
                local name = accType.Name
                if name == "LayeredClothing" or name:match("LayeredClothing$") then return "LayeredClothing" end
                if name:match("Accessory$") then return name end
                return name .. "Accessory"
            end

            local function extractAccs(desc, includeLayered)
                local accs, seen = {}, {}
                pcall(function()
                    for _, a in ipairs(desc:GetAccessories(true)) do
                        local ok1, aid = pcall(function() return a.AssetId end)
                        local ok2, at  = pcall(function() return a.AccessoryType end)
                        local ok3, lyr = pcall(function() return a.IsLayered end)
                        local isLayered = (ok3 and lyr) or false
                        if ok1 and ok2 and type(aid) == "number" and aid > 0 and at then
                            if not (includeLayered == false and isLayered) then
                                local typeName = normalizeAccType(at)
                                if typeName then
                                    local key = tostring(aid) .. "|" .. typeName
                                    if not seen[key] then
                                        seen[key] = true
                                        table.insert(accs, {AssetId = aid, AccessoryType = typeName, IsLayered = isLayered})
                                    end
                                end
                            end
                        end
                    end
                end)
                return accs
            end

            local function buildProps(desc, sxz, sy, sh, minimal)
                local p = {
                    HeightScale = sy, WidthScale = sxz, DepthScale = sxz, HeadScale = sh,
                    ProportionScale = safeGet(desc, "ProportionScale", 0),
                    BodyTypeScale   = safeGet(desc, "BodyTypeScale", 0),
                    Shirt = safeGet(desc, "Shirt", ""), Pants = safeGet(desc, "Pants", ""),
                    GraphicTShirt = safeGet(desc, "GraphicTShirt", ""),
                    Face = safeGet(desc, "Face", 0), Head = safeGet(desc, "Head", 0),
                    Torso = safeGet(desc, "Torso", 0),
                    LeftArm = safeGet(desc, "LeftArm", 0), RightArm = safeGet(desc, "RightArm", 0),
                    LeftLeg = safeGet(desc, "LeftLeg", 0), RightLeg = safeGet(desc, "RightLeg", 0),
                }
                if not minimal then
                    p.WalkAnimation  = safeGet(desc, "WalkAnimation", 0)
                    p.RunAnimation   = safeGet(desc, "RunAnimation", 0)
                    p.JumpAnimation  = safeGet(desc, "JumpAnimation", 0)
                    p.FallAnimation  = safeGet(desc, "FallAnimation", 0)
                    p.ClimbAnimation = safeGet(desc, "ClimbAnimation", 0)
                    p.IdleAnimation  = safeGet(desc, "IdleAnimation", 0)
                    p.SwimAnimation  = safeGet(desc, "SwimAnimation", 0)
                end
                return p
            end

            local function measureHeight(char)
                local ok, _, size = pcall(function() return char:GetBoundingBox() end)
                if ok and size then return size.Y end
                return 0
            end

            local function localApplyDescription(hum, sxz, sy, sh)
                local newDesc = Instance.new("HumanoidDescription")
                newDesc.HeightScale = sy; newDesc.WidthScale = sxz
                newDesc.DepthScale = sxz; newDesc.HeadScale = sh
                newDesc.ProportionScale = 0; newDesc.BodyTypeScale = 0
                return pcall(function() hum:ApplyDescription(newDesc) end)
            end

            -- ══════════════════════════ REMOTE MAP ══════════════════════════
            local RemoteMap = {
                Weather = {"change_weather", "set_weather", "weather", "SetWeather", "Weather", "changeWeather"},
                Time    = {"change_time", "set_time", "time", "SetTime", "Time", "set_lighting", "changeTime"},
                Skin    = {"skin_tone"},
                Outfit  = {"wear_outfit_from_desc"},
                ClearScene = {"clear_scene"},
                Kill = {"kill", "damage", "sethealth", "kill_player"},
            }

            local function fireRemote(category, ...)
                if not Net then return false end
                local names = RemoteMap[category]
                if not names then return false end
                local anyOk = false
                local args = {...}
                for _, name in ipairs(names) do
                    local ok1 = pcall(function() Net.send(name, unpack(args)) end)
                    local ok2 = pcall(function() Net.send(name, {value = args[1]}) end)
                    if ok1 or ok2 then anyOk = true end
                end
                return anyOk
            end

            -- ══════════════════════════ FLING LOGIC ══════════════════════════
            local function flingCharacter(targetChar)
                local hrp = targetChar and targetChar:FindFirstChild("HumanoidRootPart")
                if not hrp then return false end
                pcall(function()
                    local bv = Instance.new("BodyVelocity")
                    bv.Velocity = Vector3.new(math.random(-500, 500), 500, math.random(-500, 500))
                    bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
                    bv.Parent = hrp
                    game:GetService("Debris"):AddItem(bv, 0.2)
                end)
                return true
            end

            -- ══════════════════════════ ROOT GUI ══════════════════════════
            local WIN_W, WIN_H = 420, 400
            local sg = mk("ScreenGui", {
                Name = "MonkHubSkyGround", ResetOnSpawn = false, IgnoreGuiInset = true,
                DisplayOrder = 999, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
            })
            sg.Parent = LP:WaitForChild("PlayerGui")

            local main = mk("Frame", {
                Name = "Main", Size = UDim2.new(0, WIN_W, 0, WIN_H),
                AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0),
                BackgroundColor3 = T.bg, BorderSizePixel = 0, Active = true, ClipsDescendants = true,
            }, sg)
            corner(main, 16)
            local mainScale = mk("UIScale", {Scale = 0}, main)
            gradient(main, T.bg, Color3.fromRGB(22, 17, 36), 135)

            local function targetScale()
                local cam = workspace.CurrentCamera
                local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
                return math.clamp(math.min(vp.Y / (WIN_H + 30), vp.X / (WIN_W + 20)), 0.55, 1)
            end

            local rim = outline(main, T.accent, 2, 0.2)

            local rng = Random.new()
            local emberLayer = mk("Frame", {Name = "Embers", Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, ZIndex = 1}, main)
            local embers = {}
            for i = 1, 22 do
                local s = rng:NextInteger(2, 4)
                local e = mk("Frame", {
                    Size = UDim2.new(0, s, 0, s), BorderSizePixel = 0, ZIndex = 1,
                    BackgroundColor3 = Color3.fromRGB(255, rng:NextInteger(110, 200), 40),
                }, emberLayer)
                corner(e, 2)
                embers[i] = {f = e, x = rng:NextNumber(0, WIN_W), y = rng:NextNumber(0, WIN_H),
                    sp = rng:NextNumber(14, 40), dr = rng:NextNumber(-8, 8), ph = rng:NextNumber(0, 6.28)}
            end

            -- ══════════════════════════ HEADER ══════════════════════════
            local hdr = mk("Frame", {
                Name = "Header", Size = UDim2.new(1, 0, 0, 48),
                BackgroundColor3 = T.bg2, BorderSizePixel = 0,
            }, main)
            gradient(hdr, Color3.fromRGB(24, 28, 44), Color3.fromRGB(34, 22, 52), 0)

            local hdrLine = mk("Frame", {
                Size = UDim2.new(1, 0, 0, 2), Position = UDim2.new(0, 0, 1, -2),
                BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0,
            }, hdr)
            
            local lineGrad = mk("UIGradient", {Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 40, 20)), 
                ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 200, 60)), 
                ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 40, 20)),
            }), Offset = Vector2.new(-0.5, 0)}, hdrLine)
            
            TweenService:Create(lineGrad, TweenInfo.new(1.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
                {Offset = Vector2.new(0.5, 0)}):Play()

            local badge = mk("Frame", {
                Size = UDim2.new(0, 32, 0, 32), Position = UDim2.new(0, 12, 0, 8),
                BackgroundColor3 = T.accent,
            }, hdr)
            corner(badge, 9)
            gradient(badge, T.accent, T.accent2, 45)
            mk("TextLabel", {
                Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = "M",
                Font = FONT_B, TextSize = 20, TextColor3 = Color3.new(1, 1, 1),
            }, badge)

            local title = label(hdr, "MONK HUB", 17, FONT_B, Color3.new(1, 1, 1), 54, 5, 200, 22)
            
            local tg = mk("UIGradient", {Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 70, 20)), 
                ColorSequenceKeypoint.new(0.35, Color3.fromRGB(255, 170, 40)),
                ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 252, 215)), 
                ColorSequenceKeypoint.new(0.65, Color3.fromRGB(255, 170, 40)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 70, 20)),
            }), Offset = Vector2.new(-1, 0)}, title)
            
            TweenService:Create(tg, TweenInfo.new(2.4, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1, false, 0.6),
                {Offset = Vector2.new(1, 0)}):Play()
                
            label(hdr, "v9.2 • TROLL Edition", 10, FONT_M, T.textDim, 54, 26, 220, 14)

            local pill = mk("Frame", {Size = UDim2.new(0, 70, 0, 14), Position = UDim2.new(0, 152, 0, 9), BackgroundColor3 = T.accent}, hdr)
            corner(pill, 7); gradient(pill, T.accent2, T.accent, 0)
            mk("TextLabel", {Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = "🔥 PREMIUM",
                Font = FONT_B, TextSize = 8, TextColor3 = Color3.new(1, 1, 1)}, pill)

            local function headerBtn(text, xFromRight, color)
                local b = mk("TextButton", {
                    Size = UDim2.new(0, 28, 0, 28), Position = UDim2.new(1, xFromRight, 0, 10),
                    BackgroundColor3 = T.card, Text = text, TextColor3 = color,
                    Font = FONT_B, TextSize = 14, AutoButtonColor = false,
                }, hdr)
                corner(b, 8)
                return b
            end
            local minBtn   = headerBtn("—", -68, T.text)
            local closeBtn = headerBtn("✕", -36, T.danger)
            minBtn.MouseEnter:Connect(function() tween(minBtn, {BackgroundColor3 = T.accent, TextColor3 = T.bg}, 0.15) end)
            minBtn.MouseLeave:Connect(function() tween(minBtn, {BackgroundColor3 = T.card, TextColor3 = T.text}, 0.15) end)
            closeBtn.MouseEnter:Connect(function() tween(closeBtn, {BackgroundColor3 = T.danger, TextColor3 = Color3.new(1, 1, 1)}, 0.15) end)
            closeBtn.MouseLeave:Connect(function() tween(closeBtn, {BackgroundColor3 = T.card, TextColor3 = T.danger}, 0.15) end)

            -- ══════════════════════════ SIDEBAR ══════════════════════════
            local side = mk("Frame", {
                Size = UDim2.new(0, 116, 1, -48), Position = UDim2.new(0, 0, 0, 48),
                BackgroundColor3 = T.bg2, BackgroundTransparency = 0.25, BorderSizePixel = 0,
            }, main)
            mk("Frame", {
                Size = UDim2.new(0, 1, 1, 0), Position = UDim2.new(1, -1, 0, 0),
                BackgroundColor3 = T.accent, BackgroundTransparency = 0.8, BorderSizePixel = 0,
            }, side)

            local tabButtons = {}
            local function makeTab(name, icon, y)
                local b = mk("TextButton", {
                    Size = UDim2.new(1, -16, 0, 28), Position = UDim2.new(0, 8, 0, y),
                    BackgroundColor3 = T.accent, BackgroundTransparency = 1,
                    Text = "", AutoButtonColor = false,
                }, side)
                corner(b, 9)
                local bar = mk("Frame", {
                    Size = UDim2.new(0, 3, 0, 12), Position = UDim2.new(0, 0, 0.5, -6),
                    BackgroundColor3 = T.accent, BackgroundTransparency = 1, BorderSizePixel = 0,
                }, b)
                corner(bar, 2)
                local lbl = label(b, icon .. "  " .. name, 11, FONT_M, T.textDim, 12, 0, 92, 28)
                tabButtons[name] = {btn = b, bar = bar, lbl = lbl}
                return b
            end
            makeTab("COVER",  "🌍", 4)
            makeTab("WORLD",  "🌦️", 34)
            makeTab("AVATAR", "🎨", 64)
            makeTab("TROLL",  "💀", 94)
            makeTab("INFO",   "ℹ️", 124)

            local credit = mk("Frame", {
                Size = UDim2.new(1, -16, 0, 44), Position = UDim2.new(0, 8, 1, -80),
                BackgroundColor3 = T.bg3, BorderSizePixel = 0,
            }, side)
            corner(credit, 10)
            outline(credit, T.accent2, 1, 0.55)
            label(credit, "Made By", 9, FONT_R, T.textDim, 0, 6, 100, 12, Enum.TextXAlignment.Center)
            local creditName = label(credit, "MONK", 16, FONT_B, Color3.new(1, 1, 1), 0, 18, 100, 20, Enum.TextXAlignment.Center)
            gradient(creditName, T.accent, T.gold, 0)

            -- ══════════════════════════ PAGES ══════════════════════════
            local body = mk("Frame", {
                Size = UDim2.new(1, -116, 1, -48), Position = UDim2.new(0, 116, 0, 48),
                BackgroundTransparency = 1,
            }, main)
            local PW = WIN_W - 116 - 16

            local pageCover  = mk("Frame", {Size = UDim2.new(1, -16, 1, -16), Position = UDim2.new(0, 8, 0, 8), BackgroundTransparency = 1}, body)
            local pageWorld  = mk("Frame", {Size = UDim2.new(1, -16, 1, -16), Position = UDim2.new(0, 8, 0, 8), BackgroundTransparency = 1, Visible = false}, body)
            local pageAvatar = mk("Frame", {Size = UDim2.new(1, -16, 1, -16), Position = UDim2.new(0, 8, 0, 8), BackgroundTransparency = 1, Visible = false}, body)
            local pageTroll  = mk("Frame", {Size = UDim2.new(1, -16, 1, -16), Position = UDim2.new(0, 8, 0, 8), BackgroundTransparency = 1, Visible = false}, body)
            local pageInfo   = mk("Frame", {Size = UDim2.new(1, -16, 1, -16), Position = UDim2.new(0, 8, 0, 8), BackgroundTransparency = 1, Visible = false}, body)
            local pages = {COVER = pageCover, WORLD = pageWorld, AVATAR = pageAvatar, TROLL = pageTroll, INFO = pageInfo}

            local function selectTab(name)
                for n, p in pairs(pages) do p.Visible = (n == name) end
                for n, t in pairs(tabButtons) do
                    local on = (n == name)
                    tween(t.btn, {BackgroundTransparency = on and 0.85 or 1}, 0.15)
                    tween(t.bar, {BackgroundTransparency = on and 0 or 1}, 0.15)
                    t.lbl.TextColor3 = on and T.text or T.textDim
                end
            end
            for n, t in pairs(tabButtons) do
                t.btn.MouseButton1Click:Connect(function() selectTab(n) end)
            end
            selectTab("COVER")

            -- ══════════════════════════ COVER PAGE ══════════════════════════
            local rigCard = mk("Frame", {Size = UDim2.new(0, PW, 0, 42), BackgroundColor3 = T.bg3, BorderSizePixel = 0}, pageCover)
            corner(rigCard, 10); outline(rigCard, T.accent, 1, 0.75)
            local rigDot = mk("Frame", {Size = UDim2.new(0, 8, 0, 8), Position = UDim2.new(0, 12, 0.5, -4), BackgroundColor3 = T.textDim}, rigCard)
            corner(rigDot, 4)
            local rigTitle = label(rigCard, "Detecting avatar...", 11, FONT_M, T.text, 28, 6, PW - 36, 15)
            local rigSub   = label(rigCard, "Checking rig type & accessories", 9, FONT_R, T.textDim, 28, 22, PW - 36, 14)

            local tierNames = {"FULL", "NO-LAY", "NO-ACC", "MIN"}
            local chips = {}
            local chipW, chipGap = 66, 8
            for i = 1, 4 do
                local f = mk("Frame", {
                    Size = UDim2.new(0, chipW, 0, 22),
                    Position = UDim2.new(0, (i - 1) * (chipW + chipGap), 0, 50),
                    BackgroundColor3 = T.card, BorderSizePixel = 0,
                }, pageCover)
                corner(f, 11)
                local s = outline(f, T.textDim, 1, 0.7)
                local l = mk("TextLabel", {
                    Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1,
                    Text = i .. " · " .. tierNames[i], Font = FONT_B, TextSize = 9, TextColor3 = T.textDim,
                }, f)
                chips[i] = {frame = f, stroke = s, label = l}
            end

            local function makeActionButton(name, x, color1, color2, emoji, titleText, subText)
                local cw = (PW - 8) / 2
                local btn = mk("TextButton", {
                    Name = name, Size = UDim2.new(0, cw, 0, 88), Position = UDim2.new(0, x, 0, 84),
                    BackgroundColor3 = color1, Text = "", AutoButtonColor = false,
                }, pageCover)
                corner(btn, 12)
                
                mk("UIGradient", {
                    Color = ColorSequence.new({
                        ColorSequenceKeypoint.new(0, color1),
                        ColorSequenceKeypoint.new(1, color2)
                    }), 
                    Rotation = 45,
                    Transparency = NumberSequence.new({
                        NumberSequenceKeypoint.new(0, 0.25),
                        NumberSequenceKeypoint.new(1, 0.55)
                    }),
                }, btn)
                
                local st = outline(btn, color1, 1.5, 0.35)
                local sc = mk("UIScale", {Scale = 1}, btn)

                local ic = mk("Frame", {
                    Size = UDim2.new(0, 36, 0, 36), Position = UDim2.new(0, 10, 0, 10),
                    BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.82,
                }, btn)
                corner(ic, 10)
                mk("TextLabel", {Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = emoji, TextSize = 20, Font = FONT_B}, ic)

                label(btn, titleText, 12, FONT_B, T.text, 10, 50, cw - 16, 16)
                local sub = label(btn, subText, 9, FONT_R, Color3.new(1, 1, 1), 10, 67, cw - 16, 14)
                sub.TextTransparency = 0.3

                btn.ClipsDescendants = true
                local shine = mk("Frame", {
                    Size = UDim2.new(0, 36, 0, 170), Position = UDim2.new(0, -60, 0.5, -85), Rotation = 20,
                    BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.6, BorderSizePixel = 0,
                }, btn)
                
                mk("UIGradient", {Transparency = NumberSequence.new({
                    NumberSequenceKeypoint.new(0, 1), 
                    NumberSequenceKeypoint.new(0.5, 0), 
                    NumberSequenceKeypoint.new(1, 1)
                })}, shine)

                btn.MouseEnter:Connect(function()
                    tween(st, {Transparency = 0, Thickness = 2}, 0.12)
                    shine.Position = UDim2.new(0, -60, 0.5, -85)
                    tween(shine, {Position = UDim2.new(0, cw + 40, 0.5, -85)}, 0.55)
                end)
                btn.MouseLeave:Connect(function()
                    tween(st, {Transparency = 0.35, Thickness = 1.5}, 0.12)
                    tween(sc, {Scale = 1}, 0.1)
                end)
                btn.MouseButton1Down:Connect(function() tween(sc, {Scale = 0.95}, 0.08) end)
                btn.MouseButton1Up:Connect(function() tween(sc, {Scale = 1}, 0.1) end)
                return btn, sub
            end

            local cardW = (PW - 8) / 2
            local btnGround, groundSub = makeActionButton("BtnGround", 0, T.ground, Color3.fromRGB(0, 100, 200),
                "🌊", "COVER GROUND", "Flood the floor")
            local btnSky, skySub = makeActionButton("BtnSky", cardW + 8, T.sky, Color3.fromRGB(80, 40, 200),
                "🌌", "COVER SKY", "Blanket the sky")

            local btnReset = mk("TextButton", {
                Size = UDim2.new(0, PW, 0, 34), Position = UDim2.new(0, 0, 0, 180),
                BackgroundColor3 = T.card, Text = "🔄  RESET & UNFREEZE", TextColor3 = T.danger,
                Font = FONT_B, TextSize = 12, AutoButtonColor = false,
            }, pageCover)
            corner(btnReset, 10); outline(btnReset, T.danger, 1, 0.6)
            btnReset.MouseEnter:Connect(function() tween(btnReset, {BackgroundColor3 = T.danger, TextColor3 = Color3.new(1, 1, 1)}, 0.15) end)
            btnReset.MouseLeave:Connect(function() tween(btnReset, {BackgroundColor3 = T.card, TextColor3 = T.danger}, 0.15) end)

            local statusCard = mk("Frame", {Size = UDim2.new(0, PW, 0, 58), Position = UDim2.new(0, 0, 0, 222), BackgroundColor3 = T.bg3, BorderSizePixel = 0}, pageCover)
            corner(statusCard, 10)
            local statusStroke = outline(statusCard, T.textDim, 1, 0.7)
            local statusDot = mk("Frame", {Size = UDim2.new(0, 8, 0, 8), Position = UDim2.new(0, 12, 0, 13), BackgroundColor3 = T.success}, statusCard)
            corner(statusDot, 4)
            TweenService:Create(statusDot, TweenInfo.new(0.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
                {BackgroundTransparency = 0.65}):Play()
            local statusTitle = label(statusCard, "READY", 11, FONT_B, T.success, 28, 9, PW - 40, 16)
            local statusMsg = label(statusCard, "Choose an action above to begin", 10, FONT_R, T.textDim, 12, 27, PW - 24, 28)
            statusMsg.TextWrapped = true
            statusMsg.TextYAlignment = Enum.TextYAlignment.Top

            -- ══════════════════════════ WORLD PAGE ══════════════════════════
            local worldStatus = label(pageWorld, "Tap a weather or time to apply", 10, FONT_R, T.textDim, 0, 0, PW, 14)
            label(pageWorld, "🌦️  WEATHER", 11, FONT_B, T.accent, 0, 20, PW, 14)
            local weatherOpts = {
                {name = "Clear",   value = "CLEAR",   color = Color3.fromRGB(120, 190, 255)},
                {name = "Rain",    value = "RAIN",    color = Color3.fromRGB(70, 120, 200)},
                {name = "Thunder", value = "THUNDER", color = Color3.fromRGB(160, 120, 255)},
                {name = "Snow",    value = "SNOW",    color = Color3.fromRGB(220, 240, 255)},
            }
            local wBtnW = (PW - 24) / 4
            for i, opt in ipairs(weatherOpts) do
                local b = mk("TextButton", {
                    Size = UDim2.new(0, wBtnW, 0, 48),
                    Position = UDim2.new(0, (i-1)*(wBtnW+8), 0, 40),
                    BackgroundColor3 = T.card, Text = "", AutoButtonColor = false,
                }, pageWorld)
                corner(b, 9)
                local st = outline(b, opt.color, 1.2, 0.5)
                label(b, opt.name, 11, FONT_B, T.text, 0, 8, wBtnW, 14, Enum.TextXAlignment.Center)
                local sub = label(b, "Tap", 8, FONT_R, T.textDim, 0, 26, wBtnW, 12, Enum.TextXAlignment.Center)
                b.MouseButton1Click:Connect(function()
                    sub.Text = "…"
                    local sent = fireRemote("Weather", opt.value)
                    task.wait(1.2)
                    if sent then
                        tween(b, {BackgroundColor3 = T.success}, 0.15)
                        sub.Text = "✓ Applied"; sub.TextColor3 = Color3.new(1,1,1)
                        worldStatus.Text = "✓ Weather applied: " .. opt.name
                        worldStatus.TextColor3 = T.success
                    else
                        tween(b, {BackgroundColor3 = T.danger}, 0.15)
                        sub.Text = "✗ Fail"; sub.TextColor3 = Color3.new(1,1,1)
                        worldStatus.Text = "✗ Weather remote failed"
                        worldStatus.TextColor3 = T.danger
                    end
                    task.wait(1.5)
                    tween(b, {BackgroundColor3 = T.card}, 0.3)
                    sub.Text = "Tap"; sub.TextColor3 = T.textDim
                end)
            end

            label(pageWorld, "🕐  TIME OF DAY", 11, FONT_B, T.accent, 0, 100, PW, 14)
            local timeOpts = {
                {name = "Dawn",  hour = 6,  color = Color3.fromRGB(255, 180, 100)},
                {name = "Noon",  hour = 12, color = Color3.fromRGB(255, 230, 120)},
                {name = "Dusk",  hour = 18, color = Color3.fromRGB(255, 120, 80)},
                {name = "Night", hour = 0,  color = Color3.fromRGB(80, 100, 180)},
            }
            for i, opt in ipairs(timeOpts) do
                local b = mk("TextButton", {
                    Size = UDim2.new(0, wBtnW, 0, 42),
                    Position = UDim2.new(0, (i-1)*(wBtnW+8), 0, 120),
                    BackgroundColor3 = T.card, Text = "", AutoButtonColor = false,
                }, pageWorld)
                corner(b, 9)
                local st = outline(b, opt.color, 1.2, 0.5)
                label(b, opt.name, 11, FONT_B, T.text, 0, 6, wBtnW, 14, Enum.TextXAlignment.Center)
                local sub = label(b, "Tap", 8, FONT_R, T.textDim, 0, 22, wBtnW, 12, Enum.TextXAlignment.Center)
                b.MouseButton1Click:Connect(function()
                    sub.Text = "…"
                    local sent = fireRemote("Time", opt.hour)
                    task.wait(1.0)
                    if sent then
                        tween(b, {BackgroundColor3 = T.success}, 0.15)
                        sub.Text = "✓ Done"; sub.TextColor3 = Color3.new(1,1,1)
                        worldStatus.Text = "✓ Time set: " .. opt.name
                        worldStatus.TextColor3 = T.success
                    else
                        tween(b, {BackgroundColor3 = T.danger}, 0.15)
                        sub.Text = "✗ Fail"; sub.TextColor3 = Color3.new(1,1,1)
                        worldStatus.Text = "✗ Time remote failed"
                        worldStatus.TextColor3 = T.danger
                    end
                    task.wait(1.5)
                    tween(b, {BackgroundColor3 = T.card}, 0.3)
                    sub.Text = "Tap"; sub.TextColor3 = T.textDim
                end)
            end

            -- ══════════════════════════ AVATAR PAGE ══════════════════════════
            label(pageAvatar, "🎨  RGB SKIN", 11, FONT_B, T.accent, 0, 0, PW, 14)
            local rgbBtn = mk("TextButton", {
                Size = UDim2.new(0, PW, 0, 52), Position = UDim2.new(0, 0, 0, 20),
                BackgroundColor3 = T.card, Text = "", AutoButtonColor = false,
            }, pageAvatar)
            corner(rgbBtn, 10)
            local rgbStroke = outline(rgbBtn, T.accent, 1.5, 0.3)
            
            local rgbGrad = mk("UIGradient", {
                Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 60, 60)), 
                    ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255, 200, 60)),
                    ColorSequenceKeypoint.new(0.33, Color3.fromRGB(80, 220, 100)), 
                    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(60, 200, 255)),
                    ColorSequenceKeypoint.new(0.67, Color3.fromRGB(120, 100, 255)), 
                    ColorSequenceKeypoint.new(0.83, Color3.fromRGB(255, 80, 200)),
                    ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 60, 60)),
                }), Rotation = 0,
            }, rgbBtn)
            
            local rgbIcon = mk("Frame", {
                Size = UDim2.new(0, 30, 0, 30), Position = UDim2.new(0, 10, 0, 11),
                BackgroundColor3 = Color3.fromRGB(255, 255, 255), BackgroundTransparency = 0.85,
            }, rgbBtn)
            corner(rgbIcon, 8)
            label(rgbIcon, "🌈", 16, FONT_B, Color3.new(1,1,1), 0, 0, 30, 30, Enum.TextXAlignment.Center)
            local rgbTitle = label(rgbBtn, "RAINBOW SKIN", 13, FONT_B, T.text, 50, 10, PW - 60, 16)
            local rgbSub = label(rgbBtn, "Tap to activate", 9, FONT_R, T.textDim, 50, 28, PW - 60, 14)

            local rgbActive, rgbHue, rgbThread = false, 0, nil
            local function stopRgb(resetSkin)
                rgbActive = false
                if rgbThread then task.cancel(rgbThread); rgbThread = nil end
                if resetSkin and Net then pcall(function() Net.send("skin_tone", 0.8, 0.6, 0.5) end) end
                rgbTitle.Text = "RAINBOW SKIN"
                rgbSub.Text = "Tap to activate"
            end
            local function startRgb()
                rgbActive = true
                rgbTitle.Text = "RAINBOW ACTIVE"
                rgbSub.Text = "Tap to stop"
                rgbThread = task.spawn(function()
                    while rgbActive do
                        rgbHue = (rgbHue + 0.025) % 1
                        local c = Color3.fromHSV(rgbHue, 1, 1)
                        if Net then pcall(function() Net.send("skin_tone", c.R, c.G, c.B) end) end
                        task.wait(0.25)
                    end
                end)
            end
            rgbBtn.MouseButton1Click:Connect(function()
                if rgbActive then stopRgb(true) else startRgb() end
            end)
            task.spawn(function()
                while rgbBtn.Parent do
                    if rgbActive then rgbGrad.Rotation = (rgbGrad.Rotation + 6) % 360 end
                    task.wait(0.05)
                end
            end)

            label(pageAvatar, "PRESET COLORS", 10, FONT_B, T.accent2, 0, 80, PW, 14)
            local presets = {
                {name = "Skin",  color = Color3.fromRGB(204, 153, 128)},
                {name = "Red",   color = Color3.fromRGB(255, 80, 80)},
                {name = "Gold",  color = Color3.fromRGB(255, 200, 60)},
                {name = "Green", color = Color3.fromRGB(80, 220, 100)},
                {name = "Blue",  color = Color3.fromRGB(70, 150, 255)},
                {name = "Pink",  color = Color3.fromRGB(255, 100, 200)},
            }
            local pW = (PW - 5*6) / 6
            for i, p in ipairs(presets) do
                local b = mk("TextButton", {
                    Size = UDim2.new(0, pW, 0, 30),
                    Position = UDim2.new(0, (i-1)*(pW+6), 0, 98),
                    BackgroundColor3 = p.color, Text = "", AutoButtonColor = false,
                }, pageAvatar)
                corner(b, 8)
                outline(b, Color3.new(1,1,1), 1.2, 0.4)
                b.MouseButton1Click:Connect(function()
                    stopRgb(false)
                    if Net then pcall(function() Net.send("skin_tone", p.color.R, p.color.G, p.color.B) end) end
                    tween(b, {Size = UDim2.new(0, pW, 0, 36), Position = UDim2.new(0, (i-1)*(pW+6), 0, 95)}, 0.1)
                    task.wait(0.12)
                    tween(b, {Size = UDim2.new(0, pW, 0, 30), Position = UDim2.new(0, (i-1)*(pW+6), 0, 98)}, 0.15)
                end)
            end

            label(pageAvatar, "📋  COPY AVATAR", 11, FONT_B, T.accent, 0, 140, PW, 14)
            local nameInput = mk("TextBox", {
                Size = UDim2.new(0, PW - 80, 0, 32), Position = UDim2.new(0, 0, 0, 160),
                BackgroundColor3 = T.bg3, Text = "", PlaceholderText = "Player name...",
                PlaceholderColor3 = T.textDim, TextColor3 = T.text, Font = FONT_R, TextSize = 11,
                TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false,
            }, pageAvatar)
            corner(nameInput, 8)
            outline(nameInput, T.accent2, 1, 0.7)
            mk("UIPadding", {PaddingLeft = UDim.new(0, 10)}, nameInput)

            local copyBtn = mk("TextButton", {
                Size = UDim2.new(0, 72, 0, 32), Position = UDim2.new(0, PW - 72, 0, 160),
                BackgroundColor3 = T.accent2, Text = "COPY", TextColor3 = Color3.new(1,1,1),
                Font = FONT_B, TextSize = 11, AutoButtonColor = false,
            }, pageAvatar)
            corner(copyBtn, 8)

            local copyStatus = label(pageAvatar, "", 9, FONT_R, T.textDim, 0, 196, PW, 14)

            copyBtn.MouseButton1Click:Connect(function()
                local targetName = nameInput.Text:gsub("^%s+", ""):gsub("%s+$", "")
                if targetName == "" then copyStatus.Text = "Enter a player name"; copyStatus.TextColor3 = T.warn; return end
                local target = Players:FindFirstChild(targetName)
                if not target then
                    for _, pl in ipairs(Players:GetPlayers()) do
                        if pl.Name:lower() == targetName:lower() or pl.DisplayName:lower() == targetName:lower() then
                            target = pl; break
                        end
                    end
                end
                if not target or not target.Character then
                    copyStatus.Text = "✗ Player not found"; copyStatus.TextColor3 = T.danger
                    tween(copyBtn, {BackgroundColor3 = T.danger}, 0.15)
                    task.wait(0.4)
                    tween(copyBtn, {BackgroundColor3 = T.accent2}, 0.3)
                    return
                end
                local tHum = target.Character:FindFirstChildOfClass("Humanoid")
                if not tHum or not Net then
                    copyStatus.Text = "✗ Humanoid/Net missing"; copyStatus.TextColor3 = T.danger; return
                end
                local ok, desc = pcall(function() return tHum:GetAppliedDescription() end)
                if ok and desc then
                    local props = buildProps(desc, safeGet(desc,"WidthScale",1), safeGet(desc,"HeightScale",1), safeGet(desc,"HeadScale",1))
                    local accs = extractAccs(desc, true)
                    pcall(function() Net.send("wear_outfit_from_desc", {accessories = accs, properties = props}) end)
                    tween(copyBtn, {BackgroundColor3 = T.success}, 0.15)
                    copyStatus.Text = "✓ Copied " .. target.DisplayName; copyStatus.TextColor3 = T.success
                    task.wait(0.5)
                    tween(copyBtn, {BackgroundColor3 = T.accent2}, 0.3)
                else
                    copyStatus.Text = "✗ Could not read target description"; copyStatus.TextColor3 = T.danger
                end
            end)

            local resetSkinBtn = mk("TextButton", {
                Size = UDim2.new(0, PW, 0, 30), Position = UDim2.new(0, 0, 0, 220),
                BackgroundColor3 = T.card, Text = "↺  RESET SKIN COLOR",
                TextColor3 = T.warn, Font = FONT_B, TextSize = 10, AutoButtonColor = false,
            }, pageAvatar)
            corner(resetSkinBtn, 8)
            outline(resetSkinBtn, T.warn, 1, 0.6)
            resetSkinBtn.MouseButton1Click:Connect(function()
                stopRgb(true)
                copyStatus.Text = "✓ Skin reset"; copyStatus.TextColor3 = T.success
            end)

            -- ══════════════════════════ 💀 TROLL PAGE ══════════════════════════
            local trollStatus = label(pageTroll, "Server-wide mayhem - use carefully", 10, FONT_R, T.textDim, 0, 0, PW, 14)

            local function makeTrollBtn(name, x, y, w, h, color, emoji, title, sub)
                local b = mk("TextButton", {
                    Size = UDim2.new(0, w, 0, h), Position = UDim2.new(0, x, 0, y),
                    BackgroundColor3 = T.card, Text = "", AutoButtonColor = false,
                }, pageTroll)
                corner(b, 9)
                local st = outline(b, color, 1.2, 0.5)
                local ic = mk("Frame", {
                    Size = UDim2.new(0, 26, 0, 26), Position = UDim2.new(0, 8, 0, 8),
                    BackgroundColor3 = color, BackgroundTransparency = 0.85,
                }, b)
                corner(ic, 7)
                label(ic, emoji, 14, FONT_B, Color3.new(1,1,1), 0, 0, 26, 26, Enum.TextXAlignment.Center)
                label(b, title, 11, FONT_B, T.text, 40, 7, w - 48, 14)
                local s = label(b, sub, 8, FONT_R, T.textDim, 40, 21, w - 48, 12)
                return b, s, st
            end

            local flingAllBtn, flingAllSub = makeTrollBtn("BtnFlingAll", 0, 20, (PW-8)/2, 48, T.troll, "💀", "FLING ALL", "Server-wide chaos")
            flingAllBtn.MouseButton1Click:Connect(function()
                flingAllSub.Text = "…"
                trollStatus.Text = "Flinging everyone..."
                trollStatus.TextColor3 = T.warn
                local count = 0
                for _, plr in ipairs(Players:GetPlayers()) do
                    if plr ~= LP and plr.Character then
                        if flingCharacter(plr.Character) then count = count + 1 end
                    end
                end
                task.wait(0.5)
                if count > 0 then
                    flingAllBtn.BackgroundColor3 = T.success
                    flingAllSub.Text = "✓ Flinged " .. count; flingAllSub.TextColor3 = Color3.new(1,1,1)
                    trollStatus.Text = "✓ Flinged " .. count .. " players!"
                    trollStatus.TextColor3 = T.success
                else
                    flingAllBtn.BackgroundColor3 = T.danger
                    flingAllSub.Text = "✗ No targets"; flingAllSub.TextColor3 = Color3.new(1,1,1)
                    trollStatus.Text = "✗ No players to fling"
                    trollStatus.TextColor3 = T.danger
                end
                task.wait(1.5)
                flingAllBtn.BackgroundColor3 = T.card
                flingAllSub.Text = "Server-wide chaos"; flingAllSub.TextColor3 = T.textDim
            end)

            local walkFlingActive = false
            local walkFlingBtn, walkFlingSub = makeTrollBtn("BtnWalkFling", (PW-8)/2 + 8, 20, (PW-8)/2, 48, T.accent, "🚶", "WALK FLING", "Touch to fling")
            walkFlingBtn.MouseButton1Click:Connect(function()
                walkFlingActive = not walkFlingActive
                if walkFlingActive then
                    walkFlingBtn.BackgroundColor3 = T.success
                    walkFlingSub.Text = "ACTIVE"; walkFlingSub.TextColor3 = Color3.new(1,1,1)
                    trollStatus.Text = "WalkFling enabled - touch players to fling"
                    trollStatus.TextColor3 = T.success
                    task.spawn(function()
                        while walkFlingActive do
                            local myChar = LP.Character
                            local myHRP = myChar and myChar:FindFirstChild("HumanoidRootPart")
                            if myHRP then
                                for _, plr in ipairs(Players:GetPlayers()) do
                                    if plr ~= LP and plr.Character then
                                        local theirHRP = plr.Character:FindFirstChild("HumanoidRootPart")
                                        if theirHRP and (myHRP.Position - theirHRP.Position).Magnitude < 5 then
                                            flingCharacter(plr.Character)
                                        end
                                    end
                                end
                            end
                            task.wait(0.1)
                        end
                    end)
                else
                    walkFlingBtn.BackgroundColor3 = T.card
                    walkFlingSub.Text = "Touch to fling"; walkFlingSub.TextColor3 = T.textDim
                    trollStatus.Text = "WalkFling disabled"
                    trollStatus.TextColor3 = T.textDim
                end
            end)

            local loopFlingActive = false
            local loopFlingBtn, loopFlingSub = makeTrollBtn("BtnLoopFling", 0, 76, (PW-8)/2, 48, T.purple, "🔄", "LOOP FLING", "Target player")
            loopFlingBtn.MouseButton1Click:Connect(function()
                if not loopFlingActive then
                    loopFlingActive = true
                    loopFlingBtn.BackgroundColor3 = T.success
                    loopFlingSub.Text = "ACTIVE"; loopFlingSub.TextColor3 = Color3.new(1,1,1)
                    trollStatus.Text = "LoopFling enabled - flinging nearest player"
                    trollStatus.TextColor3 = T.success
                    task.spawn(function()
                        while loopFlingActive do
                            local nearest, dist = nil, math.huge
                            local myChar = LP.Character
                            local myHRP = myChar and myChar:FindFirstChild("HumanoidRootPart")
                            if myHRP then
                                for _, plr in ipairs(Players:GetPlayers()) do
                                    if plr ~= LP and plr.Character then
                                        local theirHRP = plr.Character:FindFirstChild("HumanoidRootPart")
                                        if theirHRP then
                                            local d = (myHRP.Position - theirHRP.Position).Magnitude
                                            if d < dist then dist = d; nearest = plr end
                                        end
                                    end
                                end
                            end
                            if nearest and nearest.Character then
                                flingCharacter(nearest.Character)
                            end
                            task.wait(0.5)
                        end
                    end)
                else
                    loopFlingActive = false
                    loopFlingBtn.BackgroundColor3 = T.card
                    loopFlingSub.Text = "Target player"; loopFlingSub.TextColor3 = T.textDim
                    trollStatus.Text = "LoopFling disabled"
                    trollStatus.TextColor3 = T.textDim
                end
            end)

            local nukerBtn, nukerSub = makeTrollBtn("BtnMapNuker", (PW-8)/2 + 8, 76, (PW-8)/2, 48, T.danger, "💥", "MAP NUKER", "Delete everything")
            nukerBtn.MouseButton1Click:Connect(function()
                nukerSub.Text = "…"
                trollStatus.Text = "Nuking map... (irreversible)"
                trollStatus.TextColor3 = T.danger
                local count = 0
                for _, obj in ipairs(workspace:GetChildren()) do
                    if obj.Name ~= LP.Name and not Players:GetPlayerFromCharacter(obj) and obj.Name ~= "Other" then
                        if fireRemote("ClearScene", obj) then count = count + 1 end
                    end
                end
                task.wait(0.5)
                if count > 0 then
                    nukerBtn.BackgroundColor3 = T.success
                    nukerSub.Text = "✓ Nuked " .. count; nukerSub.TextColor3 = Color3.new(1,1,1)
                    trollStatus.Text = "✓ Nuked " .. count .. " objects!"
                    trollStatus.TextColor3 = T.success
                else
                    nukerBtn.BackgroundColor3 = T.danger
                    nukerSub.Text = "✗ Failed"; nukerSub.TextColor3 = Color3.new(1,1,1)
                    trollStatus.Text = "✗ Map nuker remote failed"
                    trollStatus.TextColor3 = T.danger
                end
                task.wait(1.5)
                nukerBtn.BackgroundColor3 = T.card
                nukerSub.Text = "Delete everything"; nukerSub.TextColor3 = T.textDim
            end)

            local trollNote = mk("TextLabel", {
                Size = UDim2.new(0, PW, 0, 60), Position = UDim2.new(0, 0, 0, 132),
                BackgroundColor3 = T.bg3, BorderSizePixel = 0, RichText = true,
                TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
                Font = FONT_R, TextSize = 9, TextColor3 = T.textDim,
                Text = "<font color='#FF4E60'><b>⚠️ WARNING:</b></font> These are powerful server-wide exploits. <font color='#FFB93C'>Map Nuker is irreversible</font> and may crash the server. Use in private servers only. Fling features depend on player collisions being enabled in the game.",
            }, pageTroll)
            corner(trollNote, 10)
            outline(trollNote, T.danger, 1, 0.7)
            mk("UIPadding", {PaddingLeft = UDim.new(0, 10), PaddingTop = UDim.new(0, 8), PaddingRight = UDim.new(0, 10)}, trollNote)

            -- ══════════════════════════ INFO PAGE ══════════════════════════
            local infoCard = mk("Frame", {Size = UDim2.new(0, PW, 0, 78), BackgroundColor3 = T.bg3, BorderSizePixel = 0}, pageInfo)
            corner(infoCard, 12); outline(infoCard, T.accent2, 1, 0.5)
            gradient(infoCard, Color3.fromRGB(30, 26, 52), Color3.fromRGB(18, 22, 40), 90)
            label(infoCard, "MONK HUB", 18, FONT_B, T.text, 14, 8, PW - 28, 24)
            label(infoCard, "v9.2 • TROLL Edition", 10, FONT_M, T.accent, 14, 32, PW - 28, 14)
            label(infoCard, "🔥  Made By MONK  🔥", 12, FONT_B, T.gold, 14, 52, PW - 28, 18)

            local feat = mk("TextLabel", {
                Size = UDim2.new(0, PW, 0, 186), Position = UDim2.new(0, 0, 0, 86),
                BackgroundColor3 = T.bg3, BorderSizePixel = 0, RichText = true, TextWrapped = true,
                TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
                Font = FONT_R, TextSize = 11, TextColor3 = T.textDim,
                Text = table.concat({
                    "<font color='#FF7A18'><b>COVER TAB</b></font>",
                    "• Ground flood & Sky blanket",
                    "• 4-tier retry + local fallback",
                    "",
                    "<font color='#FF7A18'><b>WORLD TAB</b></font>",
                    "• Weather & Time control",
                    "",
                    "<font color='#FF7A18'><b>AVATAR TAB</b></font>",
                    "• RGB skin & presets",
                    "• Copy any player's outfit",
                    "",
                    "<font color='#FF4E60'><b>TROLL TAB (FE)</b></font>",
                    "• Fling All, WalkFling, LoopFling",
                    "• Map Nuker (clear_scene remote)",
                }, "\n"),
            }, pageInfo)
            corner(feat, 12)
            mk("UIPadding", {PaddingLeft = UDim.new(0, 12), PaddingTop = UDim.new(0, 10), PaddingRight = UDim.new(0, 10)}, feat)

            -- ══════════════════════════ UI HELPERS ══════════════════════════
            local function setStatus(titleText, msgText, color)
                statusTitle.Text = titleText
                statusTitle.TextColor3 = color
                statusDot.BackgroundColor3 = color
                statusStroke.Color = color
                statusStroke.Transparency = 0.5
                statusMsg.Text = msgText
            end

            local function setTier(index, state)
                local c = chips[index]
                if not c then return end
                if state == "active" then
                    tween(c.frame, {BackgroundColor3 = T.accent}, 0.15)
                    c.stroke.Color = T.accent; c.stroke.Transparency = 0
                    c.label.TextColor3 = T.bg
                elseif state == "success" then
                    tween(c.frame, {BackgroundColor3 = T.success}, 0.15)
                    c.stroke.Color = T.success; c.stroke.Transparency = 0
                    c.label.TextColor3 = T.bg
                elseif state == "fail" then
                    tween(c.frame, {BackgroundColor3 = T.danger}, 0.15)
                    c.stroke.Color = T.danger; c.stroke.Transparency = 0
                    c.label.TextColor3 = T.bg
                else
                    tween(c.frame, {BackgroundColor3 = T.card}, 0.15)
                    c.stroke.Color = T.textDim; c.stroke.Transparency = 0.7
                    c.label.TextColor3 = T.textDim
                end
            end
            local function resetTiers() for i = 1, 4 do setTier(i, "idle") end end

            -- ══════════════════════════ CORE: APPLY (Cover Logic) ══════════════════════════
            local function tryApplyScale(char, hum, desc, sxz, sy, sh)
                local beforeH = measureHeight(char)
                local tiers = {
                    {name = "full",       accs = extractAccs(desc, true),  props = buildProps(desc, sxz, sy, sh, false)},
                    {name = "no-layered", accs = extractAccs(desc, false), props = buildProps(desc, sxz, sy, sh, false)},
                    {name = "no-accs",    accs = {},                       props = buildProps(desc, sxz, sy, sh, false)},
                    {name = "minimal",    accs = {},                       props = buildProps(desc, sxz, sy, sh, true)},
                }

                for i, tier in ipairs(tiers) do
                    setTier(i, "active")
                    setStatus("APPLYING…", "Tier " .. i .. "/4 — " .. tier.name, T.accent)

                    local sent = pcall(function()
                        Net.send("wear_outfit_from_desc", {accessories = tier.accs, properties = tier.props})
                    end)

                    task.wait(0.8)

                    local afterH = measureHeight(char)
                    if sent and beforeH > 0 and afterH > 0 and (afterH / beforeH) < 0.4 then
                        setTier(i, "success")
                        return true, tier.name
                    else
                        setTier(i, "fail")
                    end
                    task.wait(0.15)
                end

                setStatus("LOCAL FALLBACK…", "Trying client-side description", T.warn)
                local okLocal = localApplyDescription(hum, sxz, sy, sh)
                task.wait(0.4)
                local afterH = measureHeight(char)
                if okLocal and beforeH > 0 and afterH > 0 and (afterH / beforeH) < 0.5 then
                    return true, "local"
                end
                return false, "failed"
            end

            local busy = false
            local function applyCover(isSky)
                if not Net then
                    setStatus("ERROR", "Net module not found", T.danger)
                    return
                end
                local char = LP.Character
                if not char then setStatus("ERROR", "Character not loaded", T.danger); return end
                local hum = char:FindFirstChildOfClass("Humanoid")
                local hrp = char:FindFirstChild("HumanoidRootPart")
                if not hum or not hrp then setStatus("ERROR", "Humanoid not found", T.danger); return end

                hum.WalkSpeed = 0; hum.JumpPower = 0
                hum.PlatformStand = true; hrp.Anchored = true

                local ok, desc = pcall(function() return hum:GetAppliedDescription() end)
                if not ok or not desc then
                    setStatus("ERROR", "Could not read avatar description", T.danger)
                    return
                end

                resetTiers()
                local success2, usedTier = tryApplyScale(char, hum, desc, 10000, 0.05, 0.1)

                if not success2 then
                    setStatus("FAILED", "Avatar locked or server rejected", T.danger)
                    return
                end

                if isSky then
                    pcall(function() Net.send("skin_tone", 0, 0, 0) end)
                    task.wait(0.5)
                    hrp.CFrame = CFrame.new(hrp.Position.X, hrp.Position.Y + 1000, hrp.Position.Z)
                else
                    pcall(function() Net.send("skin_tone", 0, 0.4, 0.8) end)
                    task.wait(0.5)
                    hrp.CFrame = hrp.CFrame + Vector3.new(0, 3, 0)
                end

                if usedTier == "local" then
                    setStatus("✅ COVERED (LOCAL)", "Body flattened locally", T.warn)
                else
                    setStatus("✅ COVERED (" .. string.upper(usedTier) .. ")", "Server-side — others see it!", T.success)
                end

                tween(badge, {Size = UDim2.new(0, 38, 0, 38), Position = UDim2.new(0, 9, 0, 5)}, 0.15)
                task.wait(0.15)
                tween(badge, {Size = UDim2.new(0, 32, 0, 32), Position = UDim2.new(0, 12, 0, 8)}, 0.2)
            end

            local function resetPlayer()
                local char = LP.Character
                if not char then return end
                local hum = char:FindFirstChildOfClass("Humanoid")
                local hrp = char:FindFirstChild("HumanoidRootPart")
                if not hum or not hrp then return end

                setStatus("RESETTING…", "Restoring avatar…", T.accent)
                hrp.Anchored = false; hum.PlatformStand = false
                hum.WalkSpeed = 16; hum.JumpPower = 50

                pcall(function() localApplyDescription(hum, 1, 1, 1) end)
                task.wait(0.3)

                if Net then
                    local ok, desc = pcall(function() return hum:GetAppliedDescription() end)
                    if ok and desc then
                        local props = buildProps(desc, 1, 1, 1, false)
                        local accs = extractAccs(desc, true)
                        pcall(function() Net.send("wear_outfit_from_desc", {accessories = accs, properties = props}) end)
                        pcall(function() Net.send("skin_tone", 0.8, 0.6, 0.5) end)
                    end
                end

                resetTiers()
                setStatus("✅ RESET COMPLETE", "Avatar restored", T.success)
                task.delay(2, function()
                    if statusTitle and statusTitle.Parent then
                        setStatus("READY", "Choose an action above", T.success)
                    end
                end)
            end

            -- ══════════════════════════ WIRE COVER BUTTONS ══════════════════════════
            local function runCover(isSky, sub, idleText)
                if busy then return end
                busy = true
                sub.Text = "Working…"
                local ok, e = pcall(applyCover, isSky)
                if not ok then setStatus("ERROR", tostring(e), T.danger) end
                sub.Text = idleText
                busy = false
            end

            btnGround.MouseButton1Click:Connect(function() runCover(false, groundSub, "Flood the floor") end)
            btnSky.MouseButton1Click:Connect(function()
                runCover(true, skySub, "Blanket the sky")
                task.spawn(function()
                    task.wait(1)
                    local cam = workspace.CurrentCamera
                    local root = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
                    if cam and root then
                        cam.CameraType = Enum.CameraType.Scriptable
                        cam.CFrame = CFrame.new(root.Position) * CFrame.Angles(-math.pi / 2, 0, 0)
                    end
                end)
            end)
            btnReset.MouseButton1Click:Connect(function()
                local cam = workspace.CurrentCamera
                if cam then cam.CameraType = Enum.CameraType.Custom end
                busy = false
                resetPlayer()
            end)

            -- ══════════════════════════ RIG DETECTION ══════════════════════════
            task.spawn(function()
                task.wait(2)
                local char = LP.Character
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                if hum then
                    local ok, rig = pcall(function() return hum.RigType end)
                    local isR15 = ok and (rig == Enum.HumanoidRigType.R15)
                    local accCount = 0
                    pcall(function() accCount = #hum:GetAppliedDescription():GetAccessories(true) end)
                    rigTitle.Text = "Avatar: " .. (isR15 and "R15 ✅" or "R6/Custom ⚠️")
                    rigSub.Text = "Rig: " .. (isR15 and "R15" or "R6") .. "  •  Accessories: " .. accCount
                    tween(rigDot, {BackgroundColor3 = isR15 and T.success or T.warn}, 0.3)
                end
            end)

            -- ══════════════════════════ DRAGGING ══════════════════════════
            local function makeDraggable(handle, target, getScale, onTap)
                local dragging, dragInput, startPos, startInput, moved = false, nil, nil, nil, false
                handle.InputBegan:Connect(function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                        dragging, moved = true, false
                        dragInput = input; startInput = input.Position; startPos = target.Position
                        input.Changed:Connect(function()
                            if input.UserInputState == Enum.UserInputState.End then
                                dragging = false
                                if not moved and onTap then onTap() end
                            end
                        end)
                    end
                end)
                UserInputService.InputChanged:Connect(function(input)
                    if dragging and (input == dragInput or input.UserInputType == Enum.UserInputType.MouseMovement) then
                        local d = input.Position - startInput
                        if d.Magnitude > 5 then moved = true end
                        if moved then
                            local s = getScale()
                            target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X / s,
                                                        startPos.Y.Scale, startPos.Y.Offset + d.Y / s)
                        end
                    end
                end)
            end

            makeDraggable(hdr, main, function() return mainScale.Scale > 0.05 and mainScale.Scale or 1 end)

            -- ══════════════════════════ MINIMIZE BUBBLE ══════════════════════════
            local bubble = mk("TextButton", {
                Name = "Bubble", Size = UDim2.new(0, 124, 0, 38), Position = UDim2.new(0, 16, 0.5, -19),
                BackgroundColor3 = T.bg2, Text = "", AutoButtonColor = false, Visible = false,
            }, sg)
            corner(bubble, 19)
            local bubbleRim = outline(bubble, T.accent, 1.5, 0.2)
            gradient(bubble, Color3.fromRGB(24, 28, 44), Color3.fromRGB(40, 24, 64), 0)
            local bIcon = mk("Frame", {Size = UDim2.new(0, 26, 0, 26), Position = UDim2.new(0, 7, 0, 6), BackgroundColor3 = T.accent}, bubble)
            corner(bIcon, 13); gradient(bIcon, T.accent, T.accent2, 45)
            mk("TextLabel", {Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = "M", Font = FONT_B, TextSize = 15, TextColor3 = Color3.new(1, 1, 1)}, bIcon)
            label(bubble, "MONK HUB", 12, FONT_B, T.text, 40, 0, 80, 38)
            task.spawn(function()
                while sg.Parent do
                    pcall(function() bubbleRim.Color = rim.Color end)
                    task.wait(0.1)
                end
            end)

            local minimized = false
            local function setMinimized(v)
                minimized = v
                if v then
                    local t = tween(mainScale, {Scale = 0}, 0.2)
                    t.Completed:Wait()
                    if minimized then main.Visible = false; bubble.Visible = true end
                else
                    bubble.Visible = false
                    main.Visible = true
                    tween(mainScale, {Scale = targetScale()}, 0.25, Enum.EasingStyle.Back)
                end
            end
            minBtn.MouseButton1Click:Connect(function() setMinimized(true) end)
            makeDraggable(bubble, bubble, function() return 1 end, function() setMinimized(false) end)

            local hidden = false
            UserInputService.InputBegan:Connect(function(input, processed)
                if processed or not sg.Parent then return end
                if input.KeyCode == Enum.KeyCode.RightShift then
                    hidden = not hidden
                    if hidden then
                        main.Visible = false; bubble.Visible = false
                    else
                        if minimized then bubble.Visible = true else main.Visible = true end
                    end
                end
            end)

            local cam = workspace.CurrentCamera
            if cam then
                cam:GetPropertyChangedSignal("ViewportSize"):Connect(function()
                    if not minimized and sg.Parent then mainScale.Scale = targetScale() end
                end)
            end

            -- ══════════════════════════ FIRE FX ══════════════════════════
            local FLAME_H, FLAME_STEP = 30, 11
            local fxTop = mk("Frame", {
                Name = "Flames", Size = UDim2.new(1, 0, 0, FLAME_H), Position = UDim2.new(0, 0, 1, -FLAME_H),
                BackgroundTransparency = 1, ZIndex = 5,
            }, main)
            
            local fireColor = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 40, 20)), 
                ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 140, 20)), 
                ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 225, 90)),
            })
            
            local fireTrans = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.95), 
                NumberSequenceKeypoint.new(0.45, 0.55), 
                NumberSequenceKeypoint.new(1, 0.05)
            })
            
            local flames = {}
            for i = 1, math.ceil(WIN_W / FLAME_STEP) + 1 do
                local f = mk("Frame", {
                    Size = UDim2.new(0, 18, 0, 12), AnchorPoint = Vector2.new(0.5, 1),
                    Position = UDim2.new(0, (i - 1) * FLAME_STEP, 1, 3),
                    BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 5,
                }, fxTop)
                corner(f, 9)
                mk("UIGradient", {Color = fireColor, Transparency = fireTrans, Rotation = 90}, f)
                flames[i] = {f = f, ph = rng:NextNumber(0, 6.28), sp = rng:NextNumber(3, 6),
                    amp = rng:NextNumber(4, 9), base = rng:NextNumber(8, 14)}
            end

            local baseGlow = mk("Frame", {
                Size = UDim2.new(1, 0, 0, 6), Position = UDim2.new(0, 0, 1, -6),
                BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 5,
            }, main)
            
            mk("UIGradient", {Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 60, 20)), 
                ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 200, 60))
            }),
                Transparency = NumberSequence.new({
                    NumberSequenceKeypoint.new(0, 0.6),
                    NumberSequenceKeypoint.new(1, 0.05)
                }), 
                Rotation = 90
            }, baseGlow)

            local foot = mk("TextLabel", {
                Size = UDim2.new(1, 0, 0, 16), Position = UDim2.new(0, 0, 1, -19), BackgroundTransparency = 1,
                Text = "🔥  MADE BY MONK  🔥", Font = FONT_B, TextSize = 10, TextColor3 = Color3.new(1, 1, 1), ZIndex = 6,
            }, main)
            mk("UIStroke", {Color = Color3.fromRGB(110, 15, 0), Thickness = 1, Transparency = 0.15}, foot)

            local fxConn
            fxConn = RunService.Heartbeat:Connect(function(dt)
                if not sg.Parent then fxConn:Disconnect(); return end
                if not main.Visible then return end
                local t = os.clock()
                rim.Color = Color3.fromHSV(0.01 + 0.09 * (0.5 + 0.5 * math.sin(t * 1.6)), 0.9, 1)
                rim.Thickness = 1.8 + 0.7 * math.sin(t * 2.2)
                for i, fl in ipairs(flames) do
                    local wave = 0.65 + 0.35 * math.sin(i * 0.32 + t * 2.0)
                    local h = fl.base + fl.amp * wave * (0.5 + 0.5 * math.sin(t * fl.sp + fl.ph)) + 3 * math.sin(t * fl.sp * 2.3 + fl.ph)
                    fl.f.Size = UDim2.new(0, 18, 0, math.max(8, h))
                    fl.f.Position = UDim2.new(0, (i - 1) * FLAME_STEP + 2 * math.sin(t * 2 + fl.ph), 1, 3)
                end
                for _, e in ipairs(embers) do
                    e.y = e.y - e.sp * dt
                    if e.y < -6 then e.y = WIN_H + 4; e.x = rng:NextNumber(0, WIN_W) end
                    local p = math.clamp(1 - e.y / WIN_H, 0, 1)
                    e.f.Position = UDim2.new(0, e.x + math.sin(t * 1.5 + e.ph) * e.dr, 0, e.y)
                    e.f.BackgroundTransparency = 0.2 + 0.8 * p
                end
            end)

            -- ══════════════════════════ CLOSE ══════════════════════════
            closeBtn.MouseButton1Click:Connect(function()
                stopRgb(false)
                walkFlingActive = false
                loopFlingActive = false
                tween(mainScale, {Scale = 0}, 0.2)
                task.wait(0.2)
                _G.MonkSkyCoverLoaded = false
                sg:Destroy()
            end)

            tween(mainScale, {Scale = targetScale()}, 0.4, Enum.EasingStyle.Back)
        end)
        if not success then
            warn("[MONK HUB ERROR] v9.2 failed: " .. tostring(err))
            _G.MonkSkyCoverLoaded = false
        end
    end)
end