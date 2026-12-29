-- ===== 停止上一版脚本 =====
_G.CheatPanelVersion = (_G.CheatPanelVersion or 0) + 1
local myVersion = _G.CheatPanelVersion

local Players = game:GetService("Players")
local player = Players.LocalPlayer
local RS = game:GetService("ReplicatedStorage")
local UIS = game:GetService("UserInputService")
local pg = player:WaitForChild("PlayerGui")

if pg:FindFirstChild("CheatPanel") then pg.CheatPanel:Destroy() end

local screen = Instance.new("ScreenGui")
screen.Name = "CheatPanel"
screen.ResetOnSpawn = false
screen.IgnoreGuiInset = true
screen.DisplayOrder = 9999
screen.Parent = pg

local COLOR_OFF = Color3.fromRGB(80, 80, 100)
local COLOR_ON = Color3.fromRGB(0, 200, 100)

local openBtn = Instance.new("TextButton")
openBtn.Size = UDim2.new(0, 50, 0, 50)
openBtn.Position = UDim2.new(0, 20, 0, 80)
openBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 80)
openBtn.TextColor3 = Color3.new(1, 1, 1)
openBtn.Text = "面板"
openBtn.TextScaled = true
openBtn.Active = true
openBtn.AutoButtonColor = false
openBtn.Parent = screen

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 380, 0, 320)
frame.Position = UDim2.new(0, 20, 0, 140)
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
closeBtn.Active = true
closeBtn.Parent = frame

local scroll = Instance.new("ScrollingFrame")
scroll.Size = UDim2.new(1, -10, 1, -40)
scroll.Position = UDim2.new(0, 5, 0, 35)
scroll.BackgroundTransparency = 1
scroll.BorderSizePixel = 0
scroll.ScrollBarThickness = 16
scroll.ScrollBarImageColor3 = Color3.fromRGB(100, 120, 200)
scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
scroll.ScrollingDirection = Enum.ScrollingDirection.Y
scroll.Parent = frame

local listLayout = Instance.new("UIListLayout")
listLayout.Padding = UDim.new(0, 8)
listLayout.SortOrder = Enum.SortOrder.LayoutOrder
listLayout.Parent = scroll

local function refreshCanvas()
    scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    task.defer(function()
        local total = 0
        for _, child in ipairs(scroll:GetChildren()) do
            if child:IsA("GuiObject") and child.Visible then
                total = total + child.AbsoluteSize.Y + 8
            end
        end
        scroll.CanvasSize = UDim2.new(0, 0, 0, total)
    end)
end

local function clampToScreen(pos, ui)
    local vp = workspace.CurrentCamera.ViewportSize
    local w = ui.AbsoluteSize.X
    local h = ui.AbsoluteSize.Y
    local x = math.clamp(pos.X.Offset, 0, math.max(0, vp.X - w))
    local y = math.clamp(pos.Y.Offset, 0, math.max(0, vp.Y - h))
    return UDim2.new(0, x, 0, y)
end

local function makeDraggable(target, dragBar, onClick)
    local dragging = false
    local moved = false
    local dragStart, startPos

    dragBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            moved = false
            dragStart = input.Position
            startPos = target.Position
        end
    end)

    local function move(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            if math.abs(delta.X) > 3 or math.abs(delta.Y) > 3 then moved = true end
            target.Position = clampToScreen(UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y), target)
        end
    end

    dragBar.InputChanged:Connect(move)
    UIS.InputChanged:Connect(move)

    local function endDrag(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            if dragging then
                dragging = false
                if not moved and onClick then onClick() end
            end
        end
    end
    dragBar.InputEnded:Connect(endDrag)
    UIS.InputEnded:Connect(endDrag)
end

makeDraggable(openBtn, openBtn, function()
    frame.Visible = not frame.Visible
    refreshCanvas()
end)

makeDraggable(frame, title)

closeBtn.MouseButton1Click:Connect(function()
    frame.Visible = false
end)

local order = 0
local function nextOrder()
    order = order + 1
    return order
end

local function makeButton(parent, text, cb)
    local b = Instance.new("TextButton")
    b.LayoutOrder = nextOrder()
    b.Size = UDim2.new(1, -8, 0, 36)
    b.Text = text
    b.TextScaled = true
    b.AutoButtonColor = false
    b.Active = true
    b.BackgroundColor3 = COLOR_OFF
    b.TextColor3 = Color3.new(1, 1, 1)
    b.Parent = parent
    if cb then b.MouseButton1Click:Connect(cb) end
    return b
end

local flags = {
    infect = false,
    speed = false,
    jump = false,
    stake = false,
    wakeLemon = false,
    upgradeLemon = false,
    noRagdoll = false,
    weaponAuto = false
}

local function makeToggle(parent, name, key, onEnable, onDisable)
    local b = makeButton(parent, "")
    local function render()
        local on = flags[key]
        b.Text = (on and "■ " or "□ ") .. name .. ": " .. (on and "开" or "关")
        b.BackgroundColor3 = on and COLOR_ON or COLOR_OFF
    end
    render()
    b.MouseButton1Click:Connect(function()
        flags[key] = not flags[key]
        render()
        if flags[key] then
            if onEnable then onEnable() end
        else
            if onDisable then onDisable() end
        end
    end)
    return b
end

local function findEvent(name)
    for _, v in ipairs(RS:GetDescendants()) do
        if v:IsA("RemoteEvent") and v.Name == name then return v end
    end
    return nil
end

-- ========== 折叠 1：幸运方块大战 ==========
local luckyBtn = makeButton(scroll, "● 幸运方块大战 ▾")
luckyBtn.Size = UDim2.new(1, -8, 0, 44)
luckyBtn.BackgroundColor3 = Color3.fromRGB(70, 110, 160)

local blockHolder = Instance.new("Frame")
blockHolder.LayoutOrder = nextOrder()
blockHolder.Size = UDim2.new(1, -8, 0, 0)
blockHolder.AutomaticSize = Enum.AutomaticSize.Y
blockHolder.BackgroundTransparency = 1
blockHolder.Visible = false
blockHolder.Parent = scroll

local blockGrid = Instance.new("UIGridLayout")
blockGrid.CellSize = UDim2.new(0, 168, 0, 36)
blockGrid.CellPadding = UDim2.new(0, 6, 0, 6)
blockGrid.SortOrder = Enum.SortOrder.LayoutOrder
blockGrid.Parent = blockHolder

local function makeBlockButton(text, cb)
    local b = makeButton(blockHolder, text, cb)
    b.Size = UDim2.new(0, 168, 0, 36)
    return b
end

makeBlockButton("生成幸运方块", function()
    local ev = findEvent("SpawnLuckyBlock")
    if ev then ev:FireServer() else warn("找不到 SpawnLuckyBlock") end
end)

makeBlockButton("生成彩虹方块", function()
    for _, n in ipairs({"SpawnRainbowBlock", "SpawnRainbowLuckyBlock", "RainbowBlock"}) do
        local ev = findEvent(n)
        if ev then ev:FireServer() return end
    end
    warn("找不到彩虹方块事件")
end)

local luckyOpen = false
luckyBtn.MouseButton1Click:Connect(function()
    luckyOpen = not luckyOpen
    blockHolder.Visible = luckyOpen
    luckyBtn.Text = luckyOpen and "● 幸运方块大战 ▴" or "● 幸运方块大战 ▾"
    refreshCanvas()
end)

-- ========== 折叠 2：感染的微笑 ==========
local infectBtn = makeButton(scroll, "● 感染的微笑 ▾")
infectBtn.Size = UDim2.new(1, -8, 0, 44)
infectBtn.BackgroundColor3 = Color3.fromRGB(70, 140, 90)

local funcHolder = Instance.new("Frame")
funcHolder.LayoutOrder = nextOrder()
funcHolder.Size = UDim2.new(1, -8, 0, 0)
funcHolder.AutomaticSize = Enum.AutomaticSize.Y
funcHolder.BackgroundTransparency = 1
funcHolder.Visible = false
funcHolder.Parent = scroll

local funcGrid = Instance.new("UIGridLayout")
funcGrid.CellSize = UDim2.new(0, 112, 0, 36)
funcGrid.CellPadding = UDim2.new(0, 6, 0, 6)
funcGrid.SortOrder = Enum.SortOrder.LayoutOrder
funcGrid.Parent = funcHolder

makeToggle(funcHolder, "感染自动", "infect")
makeToggle(funcHolder, "禁用布娃娃", "noRagdoll")
makeToggle(funcHolder, "武器自动攻击", "weaponAuto")

makeToggle(funcHolder, "移动加速", "speed",
    function()
        local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
        if hum then hum.WalkSpeed = 40 end
    end,
    function()
        local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
        if hum then hum.WalkSpeed = 16 end
    end
)

makeToggle(funcHolder, "高跳跃", "jump",
    function()
        local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
        if hum then hum.UseJumpPower = true hum.JumpPower = 100 end
    end,
    function()
        local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
        if hum then hum.JumpPower = 50 end
    end
)

local funcOpen = false
infectBtn.MouseButton1Click:Connect(function()
    funcOpen = not funcOpen
    funcHolder.Visible = funcOpen
    infectBtn.Text = funcOpen and "● 感染的微笑 ▴" or "● 感染的微笑 ▾"
    refreshCanvas()
end)

-- ========== 折叠 3：可口的吸血鬼 ==========
local vampBtn = makeButton(scroll, "● 可口的吸血鬼 ▾")
vampBtn.Size = UDim2.new(1, -8, 0, 44)
vampBtn.BackgroundColor3 = Color3.fromRGB(140, 70, 90)

local vampHolder = Instance.new("Frame")
vampHolder.LayoutOrder = nextOrder()
vampHolder.Size = UDim2.new(1, -8, 0, 0)
vampHolder.AutomaticSize = Enum.AutomaticSize.Y
vampHolder.BackgroundTransparency = 1
vampHolder.Visible = false
vampHolder.Parent = scroll

local vampGrid = Instance.new("UIGridLayout")
vampGrid.CellSize = UDim2.new(0, 100, 0, 100)
vampGrid.CellPadding = UDim2.new(0, 8, 0, 8)
vampGrid.SortOrder = Enum.SortOrder.LayoutOrder
vampGrid.Parent = vampHolder

local stakeCircle = Instance.new("TextButton")
stakeCircle.LayoutOrder = nextOrder()
stakeCircle.Size = UDim2.new(0, 100, 0, 100)
stakeCircle.BackgroundColor3 = COLOR_OFF
stakeCircle.TextColor3 = Color3.new(1, 1, 1)
stakeCircle.Text = "□ 自动\n撞击"
stakeCircle.TextScaled = true
stakeCircle.AutoButtonColor = false
stakeCircle.Active = true
stakeCircle.Parent = vampHolder
local c1 = Instance.new("UICorner")
c1.CornerRadius = UDim.new(1, 0)
c1.Parent = stakeCircle

local function renderStake()
    local on = flags.stake
    stakeCircle.Text = (on and "■ " or "□ ") .. "自动\n撞击"
    stakeCircle.BackgroundColor3 = on and COLOR_ON or COLOR_OFF
end
renderStake()

stakeCircle.MouseButton1Click:Connect(function()
    flags.stake = not flags.stake
    renderStake()
end)

local vampOpen = false
vampBtn.MouseButton1Click:Connect(function()
    vampOpen = not vampOpen
    vampHolder.Visible = vampOpen
    vampBtn.Text = vampOpen and "● 可口的吸血鬼 ▴" or "● 可口的吸血鬼 ▾"
    refreshCanvas()
end)

-- ========== 折叠 4：柠檬公园 ==========
local lemonBtn = makeButton(scroll, "● 柠檬公园 ▾")
lemonBtn.Size = UDim2.new(1, -8, 0, 44)
lemonBtn.BackgroundColor3 = Color3.fromRGB(170, 160, 60)

local lemonHolder = Instance.new("Frame")
lemonHolder.LayoutOrder = nextOrder()
lemonHolder.Size = UDim2.new(1, -8, 0, 0)
lemonHolder.AutomaticSize = Enum.AutomaticSize.Y
lemonHolder.BackgroundTransparency = 1
lemonHolder.Visible = false
lemonHolder.Parent = scroll

local lemonGrid = Instance.new("UIGridLayout")
lemonGrid.CellSize = UDim2.new(0, 112, 0, 36)
lemonGrid.CellPadding = UDim2.new(0, 6, 0, 6)
lemonGrid.SortOrder = Enum.SortOrder.LayoutOrder
lemonGrid.Parent = lemonHolder

makeToggle(lemonHolder, "自动柠檬摊", "wakeLemon")
makeToggle(lemonHolder, "自动升级柠檬", "upgradeLemon")

local lemonOpen = false
lemonBtn.MouseButton1Click:Connect(function()
    lemonOpen = not lemonOpen
    lemonHolder.Visible = lemonOpen
    lemonBtn.Text = lemonOpen and "● 柠檬公园 ▴" or "● 柠檬公园 ▾"
    refreshCanvas()
end)

-- ========== WalkSpeed / JumpPower 监听 ==========
local function hookSpeed(char)
    local hum = char:WaitForChild("Humanoid", 5)
    if hum then
        hum:GetPropertyChangedSignal("WalkSpeed"):Connect(function()
            if _G.CheatPanelVersion ~= myVersion then return end
            if flags.speed and hum.WalkSpeed ~= 40 then
                hum.WalkSpeed = 40
            end
        end)
        hum:GetPropertyChangedSignal("JumpPower"):Connect(function()
            if _G.CheatPanelVersion ~= myVersion then return end
            if flags.jump and hum.JumpPower ~= 100 then
                hum.JumpPower = 100
            end
        end)
    end
end

if player.Character then hookSpeed(player.Character) end
player.CharacterAdded:Connect(hookSpeed)

-- ========== 主后台循环 ==========
task.spawn(function()
    while true do
        if _G.CheatPanelVersion ~= myVersion then return end
        local char = player.Character
        if char then
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum then
                if flags.speed then
                    hum.WalkSpeed = 40
                elseif flags.infect then
                    hum.WalkSpeed = 16
                    hum.UseJumpPower = true
                    hum.JumpPower = 50
                    hum.PlatformStand = false
                    hum.Sit = false
                    pcall(function() hum:SetStateEnabled(Enum.HumanoidStateType.Jumping, true) end)
                end

                if flags.jump then
                    hum.UseJumpPower = true
                    hum.JumpPower = 100
                end

                if flags.noRagdoll then
                    hum.PlatformStand = false
                    hum.Sit = false
                    local state = hum:GetState()
                    if state == Enum.HumanoidStateType.Physics or state == Enum.HumanoidStateType.FallingDown then
                        hum:ChangeState(Enum.HumanoidStateType.Running)
                    end
                end
            end
            if flags.noRagdoll then
                local rag = char:FindFirstChild("Ragdoll")
                if rag then rag:Destroy() end
            end
            if flags.weaponAuto then
                for _, toolName in ipairs({"Bat", "Bottle", "Katana"}) do
                    local tool = char:FindFirstChild(toolName)
                    local ev = tool and tool:FindFirstChild("SwingEvent")
                    if ev then pcall(function() ev:FireServer() end) end
                end
            end
            if flags.infect then
                local inf = char:FindFirstChild("Infected")
                local ev = inf and inf:FindFirstChild("InfectEvent")
                if ev then pcall(function() ev:FireServer("S") end) end
            end
        end
        task.wait(0.05)
    end
end)

-- ========== 自动撞击高速循环 ==========
task.spawn(function()
    while true do
        if _G.CheatPanelVersion ~= myVersion then return end
        local char = player.Character
        if char and flags.stake then
            local stake = char:FindFirstChild("Stake")
            local ev = stake and stake:FindFirstChild("SwingEvent")
            if ev then pcall(function() ev:FireServer(false) end) end
        end
        task.wait(0.03)
    end
end)

-- ========== 柠檬摊循环 ==========
task.spawn(function()
    while true do
        if _G.CheatPanelVersion ~= myVersion then return end
        if flags.wakeLemon then
            local tycoon = workspace:FindFirstChild("Tycoon8")
            local rem = tycoon and tycoon:FindFirstChild("Remotes")
            local ev = rem and rem:FindFirstChild("WakeIncomeStream")
            if ev then
                pcall(function() ev:InvokeServer("LemonStand") end)
            end
        end

        if flags.upgradeLemon then
            local base = workspace:FindFirstChild("Tycoon8")
            local purchases = base and base:FindFirstChild("Purchases")
            local a = purchases and purchases:FindFirstChild("Lemon Stand")
            local b = a and a:FindFirstChild("Lemon Stand")
            local c = b and b:FindFirstChild("Lemon Stand")
            local ev = c and c:FindFirstChild("Upgrade")
            if ev then
                pcall(function() ev:InvokeServer(1) end)
            end
        end

        task.wait(2)
    end
end)
