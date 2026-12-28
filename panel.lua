local Players = game:GetService("Players")
local player = Players.LocalPlayer
local RS = game:GetService("ReplicatedStorage")
local UIS = game:GetService("UserInputService")

local autoBat = false
local autoInfect = false
local highJump = false

local screen = Instance.new("ScreenGui")
screen.Name = "CheatPanel"
screen.ResetOnSpawn = false
screen.IgnoreGuiInset = true
screen.DisplayOrder = 999
screen.Parent = player:WaitForChild("PlayerGui")

-- 小悬浮按钮
local openBtn = Instance.new("TextButton")
openBtn.Size = UDim2.new(0, 46, 0, 46)
openBtn.Position = UDim2.new(0, 20, 0, 80)
openBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 80)
openBtn.TextColor3 = Color3.new(1, 1, 1)
openBtn.Text = "面板"
openBtn.TextScaled = true
openBtn.Active = true
openBtn.Parent = screen

-- 大页面容器
local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 210, 0, 390)
frame.Position = UDim2.new(0, 20, 0, 130)
frame.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
frame.BorderSizePixel = 0
frame.Active = true
frame.Visible = false
frame.Parent = screen

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -34, 0, 30)
title.BackgroundColor3 = Color3.fromRGB(50, 50, 70)
title.Text = "功能面板"
title.TextColor3 = Color3.new(1, 1, 1)
title.TextScaled = true
title.Active = true
title.Parent = frame

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 34, 0, 30)
closeBtn.Position = UDim2.new(1, -34, 0, 0)
closeBtn.BackgroundColor3 = Color3.fromRGB(120, 50, 50)
closeBtn.TextColor3 = Color3.new(1, 1, 1)
closeBtn.TextScaled = true
closeBtn.Text = "X"
closeBtn.Parent = frame

local body = Instance.new("Frame")
body.Size = UDim2.new(1, 0, 1, -30)
body.Position = UDim2.new(0, 0, 0, 30)
body.BackgroundTransparency = 1
body.Parent = frame

local function makeButton(text, yPos, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -12, 0, 36)
    btn.Position = UDim2.new(0, 6, 0, yPos)
    btn.BackgroundColor3 = Color3.fromRGB(60, 60, 90)
    btn.TextColor3 = Color3.new(1, 1, 1)
    btn.TextScaled = true
    btn.Text = text
    btn.Parent = body
    btn.MouseButton1Click:Connect(callback)
    return btn
end

local function makeLabel(text, yPos)
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -12, 0, 20)
    lbl.Position = UDim2.new(0, 6, 0, yPos)
    lbl.BackgroundTransparency = 1
    lbl.Text = text
    lbl.TextColor3 = Color3.fromRGB(150, 180, 255)
    lbl.TextScaled = true
    lbl.Font = Enum.Font.SourceSansBold
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = body
    return lbl
end

-- 屏幕边界限制
local function clampToScreen(pos, ui)
    local vp = workspace.CurrentCamera.ViewportSize
    local w = ui.AbsoluteSize.X
    local h = ui.AbsoluteSize.Y
    local x = math.clamp(pos.X.Offset, 0, math.max(0, vp.X - w))
    local y = math.clamp(pos.Y.Offset, 0, math.max(0, vp.Y - h))
    return UDim2.new(0, x, 0, y)
end

-- 通用拖拽
local function makeDraggable(target, dragBar)
    local dragging = false
    local dragStart, startPos

    dragBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = target.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)

    local function move(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            local newPos = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
            target.Position = clampToScreen(newPos, target)
        end
    end

    dragBar.InputChanged:Connect(function(input) move(input) end)
    UIS.InputChanged:Connect(function(input) move(input) end)
    UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
end

makeDraggable(openBtn, openBtn)
local moved = false
openBtn.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then moved = false end
end)
openBtn.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then moved = true end
end)
openBtn.MouseButton1Click:Connect(function()
    if not moved then frame.Visible = not frame.Visible end
end)

makeDraggable(frame, title)

closeBtn.MouseButton1Click:Connect(function()
    frame.Visible = false
end)

-- ========== 上方分类：方块 ==========
makeLabel("—— 方块 ——", 2)

makeButton("生成幸运方块", 24, function()
    local ev = RS:FindFirstChild("SpawnLuckyBlock")
    if ev then ev:FireServer() end
end)

makeButton("生成虚空方块", 64, function()
    for _, name in ipairs({"SpawnVoidBlock", "SpawnVoidLuckyBlock", "VoidBlock"}) do
        local ev = RS:FindFirstChild(name)
        if ev then ev:FireServer() end
    end
end)

-- ========== 下方分类：角色/功能 ==========
makeLabel("—— 功能 ——", 108)

local batBtn = makeButton("蝙蝠自动挥击: 关", 130, function()
    autoBat = not autoBat
    batBtn.Text = "蝙蝠自动挥击: " .. (autoBat and "开" or "关")
end)

local infectBtn = makeButton("感染自动: 关", 170, function()
    autoInfect = not autoInfect
    infectBtn.Text = "感染自动: " .. (autoInfect and "开" or "关")
end)

makeButton("禁用布娃娃", 210, function()
    local char = player.Character
    if not char then return end
    local rag = char:FindFirstChild("Ragdoll")
    if rag then rag:Destroy() end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum then pcall(function() hum:ChangeState(Enum.HumanoidStateType.GettingUp) end) end
end)

local speedBtn = makeButton("移动速度: 正常", 250, function()
    local char = player.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum then
        hum.WalkSpeed = (hum.WalkSpeed == 16) and 80 or 16
        speedBtn.Text = "移动速度: " .. (hum.WalkSpeed == 16 and "正常" or "加速")
    end
end)

local jumpBtn = makeButton("高跳跃: 关", 290, function()
    highJump = not highJump
    local char = player.Character
    if char then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then
            if highJump then
                hum.UseJumpPower = true
                hum.JumpPower = 100
                pcall(function() hum.JumpHeight = 50 end)
            else
                hum.JumpPower = 50
                pcall(function() hum.JumpHeight = 7.2 end)
            end
        end
    end
    jumpBtn.Text = "高跳跃: " .. (highJump and "开" or "关")
end)

-- 后台循环
task.spawn(function()
    while true do
        local char = player.Character
        if char then
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum and highJump then
                hum.UseJumpPower = true
                hum.JumpPower = 100
            end
            if autoBat then
                local bat = char:FindFirstChild("Bat")
                local ev = bat and bat:FindFirstChild("SwingEvent")
                if ev then pcall(function() ev:FireServer() end) end
            end
            if autoInfect then
                local inf = char:FindFirstChild("Infected")
                local ev = inf and inf:FindFirstChild("InfectEvent")
                if ev then pcall(function() ev:FireServer("S") end) end
            end
        end
        task.wait(0.1)
    end
end)
