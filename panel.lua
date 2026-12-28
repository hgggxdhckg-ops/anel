local Players = game:GetService("Players")
local player = Players.LocalPlayer
local RS = game:GetService("ReplicatedStorage")
local UIS = game:GetService("UserInputService")

local autoBat = false
local autoInfect = false

local screen = Instance.new("ScreenGui")
screen.Name = "CheatPanel"
screen.ResetOnSpawn = false
screen.IgnoreGuiInset = true
screen.DisplayOrder = 999
screen.Parent = player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 170, 0, 250)
frame.Position = UDim2.new(0, 20, 0, 80)
frame.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
frame.BorderSizePixel = 0
frame.Active = true
frame.Parent = screen

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -30, 0, 28)
title.BackgroundColor3 = Color3.fromRGB(50, 50, 70)
title.Text = "功能面板"
title.TextColor3 = Color3.new(1, 1, 1)
title.TextScaled = true
title.Active = true
title.Parent = frame

local toggleBtn = Instance.new("TextButton")
toggleBtn.Size = UDim2.new(0, 30, 0, 28)
toggleBtn.Position = UDim2.new(1, -30, 0, 0)
toggleBtn.BackgroundColor3 = Color3.fromRGB(80, 80, 120)
toggleBtn.TextColor3 = Color3.new(1, 1, 1)
toggleBtn.TextScaled = true
toggleBtn.Text = "—"
toggleBtn.Parent = frame

local body = Instance.new("Frame")
body.Size = UDim2.new(1, 0, 1, -28)
body.Position = UDim2.new(0, 0, 0, 28)
body.BackgroundTransparency = 1
body.Parent = frame

local function makeButton(text, yPos, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -12, 0, 32)
    btn.Position = UDim2.new(0, 6, 0, yPos)
    btn.BackgroundColor3 = Color3.fromRGB(60, 60, 90)
    btn.TextColor3 = Color3.new(1, 1, 1)
    btn.TextScaled = true
    btn.Text = text
    btn.Parent = body
    btn.MouseButton1Click:Connect(callback)
    return btn
end

local collapsed = false
toggleBtn.MouseButton1Click:Connect(function()
    collapsed = not collapsed
    body.Visible = not collapsed
    frame.Size = collapsed and UDim2.new(0, 170, 0, 28) or UDim2.new(0, 170, 0, 250)
    toggleBtn.Text = collapsed and "+" or "—"
end)

local dragging = false
local dragStart, startPos

local function onInputStart(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
       or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = frame.Position
        body.Visible = false
    end
end

local function onInputMove(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
       or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        frame.Position = UDim2.new(
            startPos.X.Scale, startPos.X.Offset + delta.X,
            startPos.Y.Scale, startPos.Y.Offset + delta.Y
        )
    end
end

local function onInputEnd()
    if dragging then
        dragging = false
        body.Visible = not collapsed
    end
end

title.InputBegan:Connect(onInputStart)
title.InputChanged:Connect(function(input)
    if dragging then onInputMove(input) end
end)
UIS.InputChanged:Connect(function(input)
    if dragging then onInputMove(input) end
end)
UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch
       or input.UserInputType == Enum.UserInputType.MouseButton1 then
        onInputEnd()
    end
end)

makeButton("生成幸运方块", 6, function()
    local ev = RS:FindFirstChild("SpawnLuckyBlock")
    if ev then ev:FireServer() end
end)

makeButton("生成虚空方块", 42, function()
    for _, name in ipairs({"SpawnVoidBlock", "SpawnVoidLuckyBlock", "VoidBlock"}) do
        local ev = RS:FindFirstChild(name)
        if ev then ev:FireServer() end
    end
end)

local batBtn = makeButton("蝙蝠自动挥击: 关", 78, function()
    autoBat = not autoBat
    batBtn.Text = "蝙蝠自动挥击: " .. (autoBat and "开" or "关")
end)

local infectBtn = makeButton("感染自动: 关", 114, function()
    autoInfect = not autoInfect
    infectBtn.Text = "感染自动: " .. (autoInfect and "开" or "关")
end)

makeButton("禁用布娃娃", 150, function()
    local char = player.Character
    if not char then return end
    local rag = char:FindFirstChild("Ragdoll")
    if rag then rag:Destroy() end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum then
        pcall(function()
            hum:ChangeState(Enum.HumanoidStateType.GettingUp)
        end)
    end
end)

local speedBtn = makeButton("移动速度: 正常", 186, function()
    local char = player.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum then
        hum.WalkSpeed = (hum.WalkSpeed == 16) and 80 or 16
        speedBtn.Text = "移动速度: " .. (hum.WalkSpeed == 16 and "正常" or "加速")
    end
end)

task.spawn(function()
    while true do
        local char = player.Character
        if char then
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
