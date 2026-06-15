-- LocalScript → StarterPlayerScripts

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local StarterGui = game:GetService("StarterGui")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local root = character:WaitForChild("HumanoidRootPart")

local flying = false
local floating = false
local aimbot = false
local flySpeed = 70
local bodyVelocity = nil
local connection = nil
local espConnection = nil
local hitboxConnection = nil
local aimbotConnection = nil

local isMobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled

-- === GUI ===
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "MobileCheatMenu"
screenGui.ResetOnSpawn = false
screenGui.Parent = player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 300, 0, 680)
frame.Position = UDim2.new(0.5, -150, 0.1, 0)
frame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
frame.BorderSizePixel = 0
frame.Active = true
frame.Draggable = true
frame.Parent = screenGui

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 50)
title.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
title.Text = "Меню на телефон"
title.TextColor3 = Color3.new(1,1,1)
title.TextScaled = true
title.Font = Enum.Font.GothamBold
title.Parent = frame

local minimizeBtn = Instance.new("TextButton")
minimizeBtn.Size = UDim2.new(0, 40, 0, 30)
minimizeBtn.Position = UDim2.new(1, -90, 0, 10)
minimizeBtn.BackgroundTransparency = 1
minimizeBtn.Text = "–"
minimizeBtn.TextColor3 = Color3.new(1,1,1)
minimizeBtn.TextScaled = true
minimizeBtn.Font = Enum.Font.GothamBold
minimizeBtn.Parent = frame

local contentFrame = Instance.new("Frame")
contentFrame.Size = UDim2.new(1, 0, 1, -50)
contentFrame.Position = UDim2.new(0, 0, 0, 50)
contentFrame.BackgroundTransparency = 1
contentFrame.Parent = frame

local listLayout = Instance.new("UIListLayout")
listLayout.Padding = UDim.new(0, 10)
listLayout.SortOrder = Enum.SortOrder.LayoutOrder
listLayout.Parent = contentFrame

local minimized = false
minimizeBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    contentFrame.Visible = not minimized
    minimizeBtn.Text = minimized and "+" or "–"
    frame.Size = minimized and UDim2.new(0, 300, 0, 60) or UDim2.new(0, 300, 0, 680)
end)

local function createToggle(name, default, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -20, 0, 55)
    btn.BackgroundColor3 = default and Color3.fromRGB(0, 180, 0) or Color3.fromRGB(180, 0, 0)
    btn.Text = name .. ": " .. (default and "ВКЛ" or "ВЫКЛ")
    btn.TextColor3 = Color3.new(1,1,1)
    btn.TextScaled = true
    btn.Font = Enum.Font.GothamSemibold
    btn.Parent = contentFrame
    local state = default
    btn.MouseButton1Click:Connect(function()
        state = not state
        btn.BackgroundColor3 = state and Color3.fromRGB(0, 180, 0) or Color3.fromRGB(180, 0, 0)
        btn.Text = name .. ": " .. (state and "ВКЛ" or "ВЫКЛ")
        callback(state)
    end)
    return btn
end

-- Fly
createToggle("Fly (Полёт)", false, function(state)
    flying = state
    if flying then
        bodyVelocity = Instance.new("BodyVelocity")
        bodyVelocity.MaxForce = Vector3.new(40000, 40000, 40000)
        bodyVelocity.Parent = root
        connection = RunService.RenderStepped:Connect(function()
            if not flying then return end
            local cam = workspace.CurrentCamera
            local move = Vector3.new(0,0,0)
            if UserInputService:IsKeyDown(Enum.KeyCode.W) then move += cam.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then move -= cam.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then move -= cam.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then move += cam.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then move += Vector3.new(0,1,0) end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then move -= Vector3.new(0,1,0) end
            if isMobile and move.Magnitude == 0 then move = cam.CFrame.LookVector * 0.8 end
            bodyVelocity.Velocity = move.Magnitude > 0 and move.Unit * flySpeed or Vector3.new(0,0,0)
        end)
    else
        if bodyVelocity then bodyVelocity:Destroy() end
        if connection then connection:Disconnect() end
    end
end)

createToggle("Float (Парение)", false, function(s) humanoid.PlatformStand = s end)
createToggle("Super Run", false, function(s) humanoid.WalkSpeed = s and 100 or 16 end)
createToggle("High Jump", false, function(s) humanoid.JumpPower = s and 150 or 50 end)
createToggle("Low Gravity", false, function(s) workspace.Gravity = s and 50 or 196.2 end)

-- === Anti-Lag ===
local antiLagBtn = Instance.new("TextButton")
antiLagBtn.Size = UDim2.new(1, -20, 0, 60)
antiLagBtn.BackgroundColor3 = Color3.fromRGB(0, 120, 255)
antiLagBtn.Text = "⚡ Anti-Lag (Вкл)"
antiLagBtn.TextColor3 = Color3.new(1,1,1)
antiLagBtn.TextScaled = true
antiLagBtn.Font = Enum.Font.GothamBold
antiLagBtn.Parent = contentFrame

local lagEnabled = false
antiLagBtn.MouseButton1Click:Connect(function()
    lagEnabled = not lagEnabled
    antiLagBtn.Text = lagEnabled and "⚡ Anti-Lag (Выкл)" or "⚡ Anti-Lag (Вкл)"
    
    if lagEnabled then
        settings().Rendering.QualityLevel = 1
        Lighting.GlobalShadows = false
        Lighting.Brightness = 1
        Lighting.FogEnd = 100000
        for _, v in pairs(workspace:GetDescendants()) do
            if v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Smoke") or v:IsA("Fire") then
                v.Enabled = false
            end
        end
        print("⚡ Anti-Lag включён!")
    else
        settings().Rendering.QualityLevel = 10
        Lighting.GlobalShadows = true
        print("⚡ Anti-Lag выключен")
    end
end)

-- === Aimbot ===
local aimbotBtn = Instance.new("TextButton")
aimbotBtn.Size = UDim2.new(1, -20, 0, 60)
aimbotBtn.BackgroundColor3 = Color3.fromRGB(180, 0, 0)
aimbotBtn.Text = "🎯 Aimbot"
aimbotBtn.TextColor3 = Color3.new(1,1,1)
aimbotBtn.TextScaled = true
aimbotBtn.Font = Enum.Font.GothamBold
aimbotBtn.Parent = contentFrame

aimbotBtn.MouseButton1Click:Connect(function()
    aimbot = not aimbot
    aimbotBtn.BackgroundColor3 = aimbot and Color3.fromRGB(0, 180, 0) or Color3.fromRGB(180, 0, 0)
    aimbotBtn.Text = aimbot and "🎯 Aimbot: ВКЛ" or "🎯 Aimbot: ВЫКЛ"
    
    if aimbot then
        aimbotConnection = RunService.RenderStepped:Connect(function()
            if not aimbot then return end
            local closest = nil
            local shortest = math.huge
            local cam = workspace.CurrentCamera
            
            for _, plr in pairs(Players:GetPlayers()) do
                if plr ~= player and plr.Character and plr.Character:FindFirstChild("Head") then
                    local dist = (plr.Character.Head.Position - cam.CFrame.Position).Magnitude
                    if dist < shortest then
                        shortest = dist
                        closest = plr.Character.Head
                    end
                end
            end
            
            if closest then
                cam.CFrame = CFrame.lookAt(cam.CFrame.Position, closest.Position)
            end
        end)
    else
        if aimbotConnection then aimbotConnection:Disconnect() end
    end
end)

-- Knife Tool (как было раньше)
local knifeButton = Instance.new("TextButton")
knifeButton.Size = UDim2.new(1, -20, 0, 65)
knifeButton.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
knifeButton.Text = "🗡️ Получить Нож"
knifeButton.TextColor3 = Color3.new(1,1,1)
knifeButton.TextScaled = true
knifeButton.Font = Enum.Font.GothamBold
knifeButton.Parent = contentFrame

knifeButton.MouseButton1Click:Connect(function()
    if player.Backpack:FindFirstChild("CheatKnife") then return end
    local tool = Instance.new("Tool")
    tool.Name = "CheatKnife"
    tool.RequiresHandle = true
    local handle = Instance.new("Part")
    handle.Name = "Handle"
    handle.Size = Vector3.new(0.8, 0.2, 4)
    handle.Color = Color3.fromRGB(200, 0, 0)
    handle.Material = Enum.Material.Neon
    handle.Parent = tool
    tool.Parent = player.Backpack
    
    local scriptInTool = Instance.new("Script")
    scriptInTool.Source = [[
        script.Parent.Handle.Touched:Connect(function(hit)
            local hum = hit.Parent:FindFirstChild("Humanoid")
            if hum and game.Players:GetPlayerFromCharacter(hit.Parent) ~= game.Players.LocalPlayer then
                hum.Health = 0
            end
        end)
    ]]
    scriptInTool.Parent = tool
end)

-- Закрытие
local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 60, 0, 30)
closeBtn.Position = UDim2.new(1, -70, 0, 10)
closeBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
closeBtn.Text = "✕"
closeBtn.TextColor3 = Color3.new(1,1,1)
closeBtn.TextScaled = true
closeBtn.Parent = frame
closeBtn.MouseButton1Click:Connect(function() screenGui:Destroy() end)

print("✅ Добавлено: Anti-Lag + Aimbot + Нож")
