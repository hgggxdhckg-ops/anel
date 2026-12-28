local Players = game:GetService("Players")
local player = Players.LocalPlayer
local RS = game:GetService("ReplicatedStorage")
local UIS = game:GetService("UserInputService")

local screen = Instance.new("ScreenGui")
screen.Name = "CheatPanel"
screen.ResetOnSpawn = false
screen.IgnoreGuiInset = true
screen.DisplayOrder = 999
screen.Parent = player:WaitForChild("PlayerGui")

local openBtn = Instance.new("TextButton")
openBtn.Size = UDim2.new(0, 46, 0, 46)
openBtn.Position = UDim2.new(0, 20, 0, 80)
openBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 80)
openBtn.TextColor3 = Color3.new(1, 1, 1)
openBtn.Text = "面板"
openBtn.TextScaled = true
openBtn.Active = true
openBtn.Parent = screen

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 210, 0, 430)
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
closeBtn.AutoButtonColor = false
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
    btn.BackgroundColor3 = Color3.fromRGB(80, 80, 100)
    btn.TextColor3 = Color3.new(1, 1, 1)
    btn.TextScaled = true
    btn.Text = text
    btn.AutoButtonColor = false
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

local function clampToScreen(pos, ui)
    local vp = workspace.CurrentCamera.ViewportSize
    local w = ui.AbsoluteSize.X
    local h = ui.AbsoluteSize.Y
    local x = math.clamp(pos.X.Offset, 0, math.max(0, vp.X - w))
    local y = math.clamp(pos.Y.Offset, 0, math.max(0, vp.Y - h))
    return UDim2.new(0, x, 0, y)
end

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
            target.Position = clampToScreen(UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y), target)
        end
    end
    dragBar.InputChanged:Connect(move)
    UIS.InputChanged:Connect(move)
    UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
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
closeBtn.MouseButton1Click:Connect(function() frame.Visible = false end)

-- 开关状态
local toggles = {
    autoBat = false,
    autoInfect = false,
    speedBoost = false,
    highJump = false
}

local function refreshToggle(btn, name, state)
    btn.Text = (state and "■ " or "□ ") .. name .. ": " .. (state and "开" or "关")
    btn.BackgroundColor3 = state and Color3.fromRGB(0, 200, 100) or Color3.fromRGB(80, 80, 100)
end

local function makeToggle(name, yPos, key, onEnable, onDisable)
    local btn = makeButton("□ " .. name .. ": 关", yPos, function()
        toggles[key] = not toggles[key]
        local state = toggles[key]
        refreshToggle(btn, name, state)
        if state then
            if onEnable then onEnable() end
        else
            if onDisable then onDisable() end
        end
    end)
    refreshToggle(btn, name, false)
    return btn
end

-- 方块分类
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

-- 功能分类
makeLabel("—— 功能 ——", 108)

makeToggle("蝙蝠自动挥击", 130, "autoBat")
makeToggle("感染自动", 170, "autoInfect")

makeButton("禁用布娃娃", 210, function()
    local char = player.Character
    if not char then return end
    local rag = char:FindFirstChild("Ragdoll")
    if rag then rag:Destroy() end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum then pcall(function() hum:ChangeState(Enum.HumanoidStateType.GettingUp) end) end
end)

makeToggle("移动加速", 250, "speedBoost",
    function()
        local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
        if hum then hum.WalkSpeed = 80 end
    end,
    function()
        local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
        if hum then hum.WalkSpeed = 16 end
    end
)

makeToggle("高跳跃", 290, "highJump",
    function()
        local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
        if hum then
            hum.UseJumpPower = true
            hum.JumpPower = 100
            pcall(function() hum.JumpHeight = 50 end)
        end
    end,
    function()
        local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
        if hum then
            hum.JumpPower = 50
            pcall(function() hum.JumpHeight = 7.2 end)
        end
    end
)

makeButton("全部关闭", 330, function()
    for k, _ in pairs(toggles) do toggles[k] = false end
    local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
    if hum then
        hum.WalkSpeed = 16
        hum.JumpPower = 50
        pcall(function() hum.JumpHeight = 7.2 end)
    end
    -- 刷新所有开关按钮显示为关
    for _, btn in ipairs(body:GetChildren()) do
        if btn:IsA("TextButton") and btn.AutoButtonColor == false and btn.Text:find("□") or (btn:IsA("TextButton") and btn.Text:find("■")) then
            -- 简单处理：遍历已知开关重设
        end
    end
    for _, item in ipairs({
        {"蝙蝠自动挥击", "autoBat"},
        {"感染自动", "autoInfect"},
        {"移动加速", "speedBoost"},
        {"高跳跃", "highJump"}
    }) do
        for _, btn in ipairs(body:GetChildren()) do
            if btn:IsA("TextButton") and btn.Text:find(item[1]) then
                refreshToggle(btn, item[1], false)
            end
        end
    end
end)

-- 后台循环
task.spawn(function()
    while true do
        local char = player.Character
        if char then
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum then
                if toggles.highJump then
                    hum.UseJumpPower = true
                    hum.JumpPower = 100
                end
                if toggles.speedBoost then
                    hum.WalkSpeed = 80
                end
            end
            if toggles.autoBat then
                local bat = char:FindFirstChild("Bat")
                local ev = bat and bat:FindFirstChild("SwingEvent")
                if ev then pcall(function() ev:FireServer() end) end
            end
            if toggles.autoInfect then
                local inf = char:FindFirstChild("Infected")
                local ev = inf and inf:FindFirstChild("InfectEvent")
                if ev then pcall(function() ev:FireServer("S") end) end
            end
        end
        task.wait(0.1)
    end
end)
