local Players = game:GetService("Players")
local player = Players.LocalPlayer
local RS = game:GetService("ReplicatedStorage")
local pg = player:WaitForChild("PlayerGui")

if pg:FindFirstChild("CheatPanel") then pg.CheatPanel:Destroy() end

local screen = Instance.new("ScreenGui")
screen.Name = "CheatPanel"
screen.ResetOnSpawn = false
screen.DisplayOrder = 999
screen.Parent = pg

local openBtn = Instance.new("TextButton")
openBtn.Size = UDim2.new(0, 50, 0, 50)
openBtn.Position = UDim2.new(0, 20, 0, 80)
openBtn.Text = "面板"
openBtn.TextScaled = true
openBtn.Parent = screen

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 200, 0, 380)
frame.Position = UDim2.new(0, 20, 0, 140)
frame.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
frame.Visible = false
frame.Parent = screen

openBtn.MouseButton1Click:Connect(function()
    frame.Visible = not frame.Visible
end)

local onBat = false
local onInf = false
local onSpeed = false
local onJump = false

local function btn(text, y, cb)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -10, 0, 36)
    b.Position = UDim2.new(0, 5, 0, y)
    b.Text = text
    b.TextScaled = true
    b.AutoButtonColor = false
    b.BackgroundColor3 = Color3.fromRGB(80, 80, 100)
    b.Parent = frame
    b.MouseButton1Click:Connect(cb)
    return b
end

btn("生成幸运方块", 6, function()
    local ev = RS:FindFirstChild("SpawnLuckyBlock")
    if ev then ev:FireServer() end
end)

btn("生成虚空方块", 46, function()
    for _, n in ipairs({"SpawnVoidBlock","SpawnVoidLuckyBlock","VoidBlock"}) do
        local ev = RS:FindFirstChild(n)
        if ev then ev:FireServer() end
    end
end)

local bBat = btn("蝙蝠自动: 关", 86, function()
    onBat = not onBat
    bBat.Text = "蝙蝠自动: " .. (onBat and "开" or "关")
    bBat.BackgroundColor3 = onBat and Color3.fromRGB(0,200,0) or Color3.fromRGB(80,80,100)
end)

local bInf = btn("感染自动: 关", 126, function()
    onInf = not onInf
    bInf.Text = "感染自动: " .. (onInf and "开" or "关")
    bInf.BackgroundColor3 = onInf and Color3.fromRGB(0,200,0) or Color3.fromRGB(80,80,100)
end)

btn("禁用布娃娃", 166, function()
    local char = player.Character
    if not char then return end
    local rag = char:FindFirstChild("Ragdoll")
    if rag then rag:Destroy() end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum then hum:ChangeState(Enum.HumanoidStateType.GettingUp) end
end)

local bSpeed = btn("移动加速: 关", 206, function()
    onSpeed = not onSpeed
    bSpeed.Text = "移动加速: " .. (onSpeed and "开" or "关")
    bSpeed.BackgroundColor3 = onSpeed and Color3.fromRGB(0,200,0) or Color3.fromRGB(80,80,100)
    local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
    if hum then hum.WalkSpeed = onSpeed and 80 or 16 end
end)

local bJump = btn("高跳跃: 关", 246, function()
    onJump = not onJump
    bJump.Text = "高跳跃: " .. (onJump and "开" or "关")
    bJump.BackgroundColor3 = onJump and Color3.fromRGB(0,200,0) or Color3.fromRGB(80,80,100)
    local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
    if hum then
        hum.UseJumpPower = true
        hum.JumpPower = onJump and 100 or 50
    end
end)

task.spawn(function()
    while true do
        local char = player.Character
        if char then
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum then
                if onSpeed then hum.WalkSpeed = 80 end
                if onJump then hum.JumpPower = 100 end
            end
            if onBat then
                local bat = char:FindFirstChild("Bat")
                local ev = bat and bat:FindFirstChild("SwingEvent")
                if ev then ev:FireServer() end
            end
            if onInf then
                local inf = char:FindFirstChild("Infected")
                local ev = inf and inf:FindFirstChild("InfectEvent")
                if ev then ev:FireServer("S") end
            end
        end
        task.wait(0.1)
    end
end)
