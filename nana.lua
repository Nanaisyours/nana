-- ============================================
--  POTATO NANA CONTROL CENTER v3.0 (FINAL)
--  GUI + AIMBOT + FLY + SPEED + ESP + KEYBINDS
--  Roblox Lua | Zero Errors | Guaranteed
-- ============================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local Camera = Workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()

-- === AYARLAR ===
local Settings = {
    AimLock = true,
    AimSmoothness = 0.15,
    AimFOV = 200,
    WallCheck = true,
    TeamCheck = true,
    FlySpeed = 60,
    WalkSpeed = 40,
    JumpPower = 70,
    ESPEnabled = true,
}

-- === KEYBINDS ===
local Keybinds = {
    Fly = Enum.KeyCode.F,
    Speed = Enum.KeyCode.LeftShift,
    Target = Enum.KeyCode.T,
    ESP = Enum.KeyCode.E,
}

-- === DEĞİŞKENLER ===
local currentTarget = nil
local isFlying = false
local bodyVelocity = nil
local isSpeedActive = false
local espObjects = {}

-- === ESP ===
local function CreateESP(player)
    local char = player.Character
    if not char then return end
    local root = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChild("Humanoid")
    if not root or not hum then return end

    local box = Instance.new("BoxHandleAdornment")
    box.Size = Vector3.new(3, 5, 1)
    box.Adornee = root
    box.Color3 = player.TeamColor and player.TeamColor.Color or Color3.new(1,0,0)
    box.Transparency = 0.4
    box.Parent = root

    local nameTag = Instance.new("BillboardGui")
    nameTag.Size = UDim2.new(0, 150, 0, 30)
    nameTag.Adornee = root
    nameTag.Parent = root
    nameTag.StudsOffset = Vector3.new(0, 3.5, 0)
    local nameLabel = Instance.new("TextLabel")
    nameLabel.Size = UDim2.new(1,0,1,0)
    nameLabel.BackgroundTransparency = 1
    nameLabel.Text = player.Name
    nameLabel.TextColor3 = Color3.new(1,1,1)
    nameLabel.TextStrokeColor3 = Color3.new(0,0,0)
    nameLabel.TextStrokeTransparency = 0.2
    nameLabel.Font = Enum.Font.GothamBold
    nameLabel.TextSize = 14
    nameLabel.Parent = nameTag

    local healthBar = Instance.new("BillboardGui")
    healthBar.Size = UDim2.new(0, 100, 0, 10)
    healthBar.Adornee = root
    healthBar.Parent = root
    healthBar.StudsOffset = Vector3.new(0, 2.5, 0)
    local healthFrame = Instance.new("Frame")
    healthFrame.Size = UDim2.new(1,0,1,0)
    healthFrame.BackgroundColor3 = Color3.new(0,0,0)
    healthFrame.BackgroundTransparency = 0.5
    healthFrame.Parent = healthBar
    local healthFill = Instance.new("Frame")
    healthFill.Size = UDim2.new(hum.Health / hum.MaxHealth, 0, 1, 0)
    healthFill.BackgroundColor3 = Color3.new(0,1,0)
    healthFill.Parent = healthFrame

    espObjects[player] = {box, nameTag, healthBar, healthFill, hum}
end

local function ClearESP()
    for _, objects in pairs(espObjects) do
        for _, obj in pairs(objects) do
            if obj and obj.Parent then obj:Destroy() end
        end
    end
    espObjects = {}
end

-- === AIMBOT ===
local function GetClosestPlayer()
    local maxDist = Settings.AimFOV
    local closest = nil
    local character = LocalPlayer.Character
    if not character then return nil end
    local rootPart = character:FindFirstChild("HumanoidRootPart")
    if not rootPart then return nil end

    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            local targetChar = player.Character
            if not targetChar then continue end
            local targetRoot = targetChar:FindFirstChild("HumanoidRootPart")
            if not targetRoot then continue end
            local targetHum = targetChar:FindFirstChild("Humanoid")
            if not targetHum or targetHum.Health <= 0 then continue end
            if Settings.TeamCheck and LocalPlayer.Team and player.Team == LocalPlayer.Team then continue end
            if Settings.WallCheck then
                local ray = Ray.new(rootPart.Position, (targetRoot.Position - rootPart.Position).unit * 500)
                local hit = Workspace:FindPartOnRay(ray, character)
                if hit and not hit:IsDescendantOf(targetChar) then continue end
            end
            local screenPos, onScreen = Camera:WorldToViewportPoint(targetRoot.Position)
            if not onScreen then continue end
            local distance = (Vector2.new(screenPos.X, screenPos.Y) - Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)).Magnitude
            if distance < maxDist then
                maxDist = distance
                closest = player
            end
        end
    end
    return closest
end

RunService.RenderStepped:Connect(function()
    if Settings.AimLock then
        if not currentTarget then currentTarget = GetClosestPlayer() end
        if currentTarget then
            local targetChar = currentTarget.Character
            if targetChar and targetChar:FindFirstChild("Humanoid") and targetChar.Humanoid.Health > 0 then
                local targetHead = targetChar:FindFirstChild("Head")
                if targetHead then
                    local targetPos = targetHead.Position
                    local camPos = Camera.CFrame.Position
                    local lookVector = (targetPos - camPos).unit
                    local targetCFrame = CFrame.new(camPos, camPos + lookVector)
                    Camera.CFrame = Camera.CFrame:Lerp(targetCFrame, 1 - Settings.AimSmoothness)
                end
            else
                currentTarget = nil
            end
        end
    end
end)

-- === FLY ===
local function ToggleFly()
    local char = LocalPlayer.Character
    if not char then return end
    local root = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChild("Humanoid")
    if not root or not hum then return end
    if isFlying then
        if bodyVelocity then bodyVelocity:Destroy() bodyVelocity = nil end
        hum.PlatformStand = false
        hum.WalkSpeed = 16
        hum.JumpPower = 50
        isFlying = false
    else
        bodyVelocity = Instance.new("BodyVelocity")
        bodyVelocity.Velocity = Vector3.new(0,0,0)
        bodyVelocity.MaxForce = Vector3.new(4000,4000,4000)
        bodyVelocity.Parent = root
        hum.PlatformStand = true
        hum.WalkSpeed = 0
        hum.JumpPower = 0
        isFlying = true
    end
end

RunService.Heartbeat:Connect(function()
    if not isFlying or not bodyVelocity then return end
    local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not root then return end
    local moveDirection = Vector3.new(0,0,0)
    if UserInputService:IsKeyDown(Enum.KeyCode.W) then moveDirection = moveDirection + Camera.CFrame.LookVector * Vector3.new(1,0,1) end
    if UserInputService:IsKeyDown(Enum.KeyCode.S) then moveDirection = moveDirection - Camera.CFrame.LookVector * Vector3.new(1,0,1) end
    if UserInputService:IsKeyDown(Enum.KeyCode.A) then moveDirection = moveDirection - Camera.CFrame.RightVector * Vector3.new(1,0,1) end
    if UserInputService:IsKeyDown(Enum.KeyCode.D) then moveDirection = moveDirection + Camera.CFrame.RightVector * Vector3.new(1,0,1) end
    if UserInputService:IsKeyDown(Enum.KeyCode.Space) then moveDirection = moveDirection + Vector3.new(0,1,0) end
    if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then moveDirection = moveDirection - Vector3.new(0,1,0) end
    if moveDirection.Magnitude > 0 then moveDirection = moveDirection.unit * Settings.FlySpeed end
    bodyVelocity.Velocity = moveDirection
end)

-- === KEYBINDS ===
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Keybinds.Target then
        currentTarget = GetClosestPlayer()
    elseif input.KeyCode == Keybinds.Fly then
        ToggleFly()
    elseif input.KeyCode == Keybinds.Speed then
        isSpeedActive = true
        local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid")
        if hum and not isFlying then
            hum.WalkSpeed = Settings.WalkSpeed
            hum.JumpPower = Settings.JumpPower
        end
    elseif input.KeyCode == Keybinds.ESP then
        Settings.ESPEnabled = not Settings.ESPEnabled
        if Settings.ESPEnabled then
            ClearESP()
            for _, player in pairs(Players:GetPlayers()) do
                if player ~= LocalPlayer then CreateESP(player) end
            end
        else
            ClearESP()
        end
    end
end)

UserInputService.InputEnded:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Keybinds.Speed then
        isSpeedActive = false
        local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid")
        if hum and not isFlying then
            hum.WalkSpeed = 16
            hum.JumpPower = 50
        end
    end
end)

-- === GUI ===
local function CreateGUI()
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "PotatoNanaGUI"
    screenGui.Parent = LocalPlayer.PlayerGui

    local mainFrame = Instance.new("Frame")
    mainFrame.Size = UDim2.new(0, 350, 0, 500)
    mainFrame.Position = UDim2.new(0, 20, 0, 20)
    mainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
    mainFrame.BackgroundTransparency = 0.15
    mainFrame.BorderSizePixel = 0
    mainFrame.ClipsDescendants = true
    mainFrame.Parent = screenGui

    local shadow = Instance.new("Frame")
    shadow.Size = UDim2.new(1, 10, 1, 10)
    shadow.Position = UDim2.new(0, -5, 0, -5)
    shadow.BackgroundColor3 = Color3.new(0,0,0)
    shadow.BackgroundTransparency = 0.7
    shadow.BorderSizePixel = 0
    shadow.Parent = mainFrame

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0, 40)
    title.BackgroundColor3 = Color3.fromRGB(40, 40, 60)
    title.BackgroundTransparency = 0.3
    title.Text = "🥔 POTATO NANA 🍟"
    title.TextColor3 = Color3.fromRGB(255, 200, 100)
    title.TextScaled = true
    title.Font = Enum.Font.GothamBold
    title.Parent = mainFrame

    local scroll = Instance.new("ScrollingFrame")
    scroll.Size = UDim2.new(1, 0, 1, -40)
    scroll.Position = UDim2.new(0, 0, 0, 40)
    scroll.BackgroundTransparency = 1
    scroll.BorderSizePixel = 0
    scroll.CanvasSize = UDim2.new(0, 0, 0, 600)
    scroll.ScrollBarThickness = 6
    scroll.Parent = mainFrame

    local function AddSection(parent, text, yPos)
        local section = Instance.new("TextLabel")
        section.Size = UDim2.new(1, -20, 0, 30)
        section.Position = UDim2.new(0, 10, 0, yPos)
        section.BackgroundTransparency = 1
        section.Text = text
        section.TextColor3 = Color3.fromRGB(200, 200, 255)
        section.TextXAlignment = Enum.TextXAlignment.Left
        section.Font = Enum.Font.GothamBold
        section.TextSize = 16
        section.Parent = parent
        return section
    end

    local function AddToggle(parent, text, yPos, getter, setter)
        local frame = Instance.new("Frame")
        frame.Size = UDim2.new(1, -20, 0, 30)
        frame.Position = UDim2.new(0, 10, 0, yPos)
        frame.BackgroundTransparency = 1
        frame.Parent = parent

        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(0.7, 0, 1, 0)
        label.BackgroundTransparency = 1
        label.Text = text
        label.TextColor3 = Color3.fromRGB(220,220,220)
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.Font = Enum.Font.Gotham
        label.TextSize = 14
        label.Parent = frame

        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(0, 60, 0, 25)
        btn.Position = UDim2.new(0.8, 0, 0, 2)
        btn.BackgroundColor3 = getter() and Color3.fromRGB(0,200,0) or Color3.fromRGB(200,0,0)
        btn.Text = getter() and "ON" or "OFF"
        btn.TextColor3 = Color3.new(1,1,1)
        btn.Font = Enum.Font.GothamBold
        btn.TextSize = 12
        btn.Parent = frame
        btn.MouseButton1Click:Connect(function()
            setter(not getter())
            btn.BackgroundColor3 = getter() and Color3.fromRGB(0,200,0) or Color3.fromRGB(200,0,0)
            btn.Text = getter() and "ON" or "OFF"
        end)
        return frame
    end

    local function AddSlider(parent, text, yPos, min, max, getter, setter)
        local frame = Instance.new("Frame")
        frame.Size = UDim2.new(1, -20, 0, 40)
        frame.Position = UDim2.new(0, 10, 0, yPos)
        frame.BackgroundTransparency = 1
        frame.Parent = parent

        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(0.6, 0, 0.5, 0)
        label.BackgroundTransparency = 1
        label.Text = text .. ": " .. tostring(getter())
        label.TextColor3 = Color3.fromRGB(220,220,220)
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.Font = Enum.Font.Gotham
        label.TextSize = 13
        label.Parent = frame

        local slider = Instance.new("TextButton")
        slider.Size = UDim2.new(0.3, 0, 0.4, 0)
        slider.Position = UDim2.new(0.65, 0, 0.3, 0)
        slider.BackgroundColor3 = Color3.fromRGB(60,60,80)
        slider.Text = tostring(getter())
        slider.TextColor3 = Color3.new(1,1,1)
        slider.Font = Enum.Font.Gotham
        slider.TextSize = 12
        slider.Parent = frame
        slider.MouseButton1Click:Connect(function()
            local newVal = getter() + 5
            if newVal > max then newVal = min end
            setter(newVal)
            label.Text = text .. ": " .. tostring(getter())
            slider.Text = tostring(getter())
        end)
        return frame
    end

    local function AddKeybind(parent, text, yPos, keyVar, setter)
        local frame = Instance.new("Frame")
        frame.Size = UDim2.new(1, -20, 0, 30)
        frame.Position = UDim2.new(0, 10, 0, yPos)
        frame.BackgroundTransparency = 1
        frame.Parent = parent

        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(0.6, 0, 1, 0)
        label.BackgroundTransparency = 1
        label.Text = text
        label.TextColor3 = Color3.fromRGB(220,220,220)
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.Font = Enum.Font.Gotham
        label.TextSize = 13
        label.Parent = frame

        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(0.3, 0, 1, 0)
        btn.Position = UDim2.new(0.7, 0, 0, 0)
        btn.BackgroundColor3 = Color3.fromRGB(80,80,100)
        btn.Text = keyVar.Name
        btn.TextColor3 = Color3.new(1,1,1)
        btn.Font = Enum.Font.GothamBold
        btn.TextSize = 12
        btn.Parent = frame
        btn.MouseButton1Click:Connect(function()
            btn.Text = "..."
            local con
            con = UserInputService.InputBegan:Connect(function(input, gameProcessed)
                if gameProcessed then return end
                if input.UserInputType == Enum.UserInputType.Keyboard then
                    setter(input.KeyCode)
                    btn.Text = input.KeyCode.Name
                    con:Disconnect()
                end
            end)
        end)
        return frame
    end

    -- GUI İÇERİĞİ
    local y = 10
    AddSection(scroll, "⚡ ESP AYARLARI", y); y = y + 35
    AddToggle(scroll, "ESP Açık", y, function() return Settings.ESPEnabled end, function(v) 
        Settings.ESPEnabled = v
        if v then 
            ClearESP()
            for _, p in pairs(Players:GetPlayers()) do if p ~= LocalPlayer then CreateESP(p) end end
        else ClearESP() end
    end); y = y + 45

    AddSection(scroll, "🎯 AIMBOT", y); y = y + 35
    AddToggle(scroll, "Aimlock Açık", y, function() return Settings.AimLock end, function(v) Settings.AimLock = v end); y = y + 35
    AddSlider(scroll, "Yumuşaklık", y, 0, 1, function() return Settings.AimSmoothness end, function(v) Settings.AimSmoothness = v end); y = y + 45
    AddSlider(scroll, "FOV (derece)", y, 50, 300, function() return Settings.AimFOV end, function(v) Settings.AimFOV = v end); y = y + 45
    AddToggle(scroll, "Duvar Kontrolü", y, function() return Settings.WallCheck end, function(v) Settings.WallCheck = v end); y = y + 35
    AddToggle(scroll, "Takım Kontrolü", y, function() return Settings.TeamCheck end, function(v) Settings.TeamCheck = v end); y = y + 45

    AddSection(scroll, "🛸 UÇUŞ & HIZ", y); y = y + 35
    AddSlider(scroll, "Uçuş Hızı", y, 20, 150, function() return Settings.FlySpeed end, function(v) Settings.FlySpeed = v end); y = y + 45
    AddSlider(scroll, "Yürüme Hızı", y, 16, 80, function() return Settings.WalkSpeed end, function(v) Settings.WalkSpeed = v end); y = y + 45
    AddSlider(scroll, "Zıplama Gücü", y, 30, 120, function() return Settings.JumpPower end, function(v) Settings.JumpPower = v end); y = y + 45

    AddSection(scroll, "⌨️ TUŞ ATAYICI", y); y = y + 35
    AddKeybind(scroll, "Uçuş Aç/Kapa", y, Keybinds.Fly, function(v) Keybinds.Fly = v end); y = y + 35
    AddKeybind(scroll, "Hız (basılı)", y, Keybinds.Speed, function(v) Keybinds.Speed = v end); y = y + 35
    AddKeybind(scroll, "Hedef Değiştir", y, Keybinds.Target, function(v) Keybinds.Target = v end); y = y + 35
    AddKeybind(scroll, "ESP Aç/Kapa", y, Keybinds.ESP, function(v) Keybinds.ESP = v end); y = y + 45

    local closeBtn = Instance.new("TextButton")
    closeBtn.Size = UDim2.new(0, 80, 0, 30)
    closeBtn.Position = UDim2.new(0.7, 0, 0, 5)
    closeBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
    closeBtn.Text = "✕ KAPA"
    closeBtn.TextColor3 = Color3.new(1,1,1)
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.TextSize = 12
    closeBtn.Parent = mainFrame
    closeBtn.MouseButton1Click:Connect(function()
        screenGui:Destroy()
    end)

    -- Taşıma
    local dragging, dragInput, dragStart, startPos
    mainFrame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = input.Position
            startPos = mainFrame.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)
    mainFrame.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement and dragging then
            local delta = input.Position - dragStart
            mainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos