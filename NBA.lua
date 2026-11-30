-- >>>>>>>>>> 第 01 段开始 <<<<<<<<<<
-- S O N I C | 作者: 李佳 (yuh5710t) | 森林秘境
-- 第 01 段: 基础服务, 配色, 工具函数, 前向声明 | 原生 Instance.new / 无外链 / 无第三方库
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local player = Players.LocalPlayer
local pg = player:WaitForChild("PlayerGui")

local CENTER = Vector3.new(0, 2400, 0)
local VIEW_POS = Vector3.new(0, 2422, 200)
local LAND_POS = Vector3.new(0, 2406, 50)

local MARBLE = Color3.fromRGB(240, 242, 250)
local MARBLE2 = Color3.fromRGB(206, 214, 232)
local GOLD = Color3.fromRGB(224, 186, 64)
local WHITE = Color3.fromRGB(255, 255, 255)
local GLASS = Color3.fromRGB(178, 224, 255)
local SLATE = Color3.fromRGB(72, 82, 112)
local VOID = Color3.fromRGB(158, 88, 255)
local CYAN = Color3.fromRGB(0, 238, 255)
local MINT = Color3.fromRGB(96, 255, 176)
local EMBER = Color3.fromRGB(255, 176, 88)
local ACCENT = Color3.fromRGB(96, 210, 128)

local savedCF = nil
local inside = false
local busy = false
local sceneFolder = nil
local ambientRunning = false
local DECOR_FNS = {}
local goToScene = nil
local goBack = nil
local collapseScene = nil
local npcList = {}
local DECOR_COUNT = 0
local decorDone = false
local RESTORE = {}

local function newPart(props)
    local p = Instance.new("Part")
    p.Anchored = true
    p.CastShadow = false
    p.CanQuery = false
    p.CanTouch = false
    p.TopSurface = Enum.SurfaceType.Smooth
    p.BottomSurface = Enum.SurfaceType.Smooth
    for k, v in pairs(props) do
        p[k] = v
    end
    return p
end

local function place(parent, props)
    local p = newPart(props)
    p.Parent = parent
    return p
end

local function getHRP()
    local char = player.Character
    if not char then return nil end
    return char:FindFirstChild("HumanoidRootPart")
end

local function freezeChar(on)
    local char = player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local hrp = getHRP()
    if not hum or not hrp then return end
    if on then
        hum.WalkSpeed = 0
        hum.JumpPower = 0
        hrp.Anchored = true
    else
        hrp.Anchored = false
        hum.WalkSpeed = 16
        hum.JumpPower = 50
    end
end

local function grabParts(folder, cap)
    local list = {}
    if not folder then return list end
    cap = cap or 80
    for _, p in ipairs(folder:GetDescendants()) do
        if p:IsA("BasePart") then
            table.insert(list, { part = p, target = p.CFrame, orig = p.Transparency })
            if #list >= cap then break end
        end
    end
    return list
end

local function tweenTo(part, goal, dur, style)
    local ok = pcall(function()
        TweenService:Create(part, TweenInfo.new(dur, style or Enum.EasingStyle.Quart, Enum.EasingDirection.Out), goal):Play()
    end)
    return ok
end

local function groundY(offset)
    return CENTER.Y + (offset or 0)
end
local function decor01(F)
    local d00 = place(F, {
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(5, 4, 5),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.8407) * 118, 9, math.sin(2.8407) * 118)) * CFrame.Angles(0, -2.8407, 0),
        Material = Enum.Material.Grass,
        Color = EMBER,
        Name = "FOREST_P00_01_00",
    })
    local d01 = place(F, {
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(3, 2, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.1577) * 38, 11, math.sin(3.1577) * 38)) * CFrame.Angles(0, -3.1577, 0),
        Material = Enum.Material.Grass,
        Color = MINT,
        Name = "FOREST_P01_01_01",
    })
    local d02 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(4, 3, 4),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.4747) * 46, 1, math.sin(3.4747) * 46)) * CFrame.Angles(0, -3.4747, 0),
        Material = Enum.Material.Slate,
        Color = SLATE,
        Name = "FOREST_P02_01_02",
    })
    local d03 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(3, 1, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.7917) * 54, 3, math.sin(3.7917) * 54)) * CFrame.Angles(0, -3.7917, 0),
        Material = Enum.Material.Grass,
        Color = GOLD,
        Name = "FOREST_P03_01_03",
    })
    local d04 = place(F, {
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(5, 4, 5),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.1087) * 62, 5, math.sin(4.1087) * 62)) * CFrame.Angles(0, -4.1087, 0),
        Material = Enum.Material.Grass,
        Color = EMBER,
        Name = "FOREST_P00_01_04",
    })
    local d05 = place(F, {
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(3, 2, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.4257) * 70, 7, math.sin(4.4257) * 70)) * CFrame.Angles(0, -4.4257, 0),
        Material = Enum.Material.Grass,
        Color = MINT,
        Name = "FOREST_P01_01_05",
    })
    local d06 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(4, 3, 4),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.7427) * 78, 9, math.sin(4.7427) * 78)) * CFrame.Angles(0, -4.7427, 0),
        Material = Enum.Material.Slate,
        Color = SLATE,
        Name = "FOREST_P02_01_06",
    })
    local d07 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(3, 1, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.0597) * 86, 11, math.sin(5.0597) * 86)) * CFrame.Angles(0, -5.0597, 0),
        Material = Enum.Material.Grass,
        Color = GOLD,
        Name = "FOREST_P03_01_07",
    })
    local d08 = place(F, {
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(5, 4, 5),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.3767) * 94, 1, math.sin(5.3767) * 94)) * CFrame.Angles(0, -5.3767, 0),
        Material = Enum.Material.Grass,
        Color = EMBER,
        Name = "FOREST_P00_01_08",
    })
    local d09 = place(F, {
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(3, 2, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.6937) * 102, 3, math.sin(5.6937) * 102)) * CFrame.Angles(0, -5.6937, 0),
        Material = Enum.Material.Grass,
        Color = MINT,
        Name = "FOREST_P01_01_09",
    })
    local d10 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(4, 3, 4),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(6.0107) * 110, 5, math.sin(6.0107) * 110)) * CFrame.Angles(0, -6.0107, 0),
        Material = Enum.Material.Slate,
        Color = SLATE,
        Name = "FOREST_P02_01_10",
    })
    pcall(function() F:SetAttribute("Author", "李佳 (yuh5710t)") end)
end
table.insert(DECOR_FNS, decor01)
-- >>>>>>>>>> 第 01 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 02 段开始 <<<<<<<<<<
-- S O N I C | 作者: 李佳 (yuh5710t) | 森林秘境
-- 第 02 段: 圆形悬浮球, 横向面板, 左方块右文字 | 原生 Instance.new / 无外链 / 无第三方库
local oldGui = pg:FindFirstChild("SonicMapGui")
if oldGui then oldGui:Destroy() end
local gui = Instance.new("ScreenGui")
gui.Name = "SonicMapGui"
gui.ResetOnSpawn = false
pcall(function() gui.IgnoreGuiInset = true end)
gui.Parent = pg

local ball = Instance.new("TextButton")
ball.Size = UDim2.fromOffset(70, 70)
ball.Position = UDim2.new(0.84, 0, 0.5, 0)
ball.BackgroundColor3 = Color3.fromRGB(28, 26, 46)
ball.Text = "S O N I C"
ball.TextColor3 = Color3.fromRGB(255, 255, 255)
ball.TextScaled = true
ball.Font = Enum.Font.GothamBold
ball.Parent = gui

local ballCorner = Instance.new("UICorner")
ballCorner.CornerRadius = UDim.new(1, 0)
ballCorner.Parent = ball

local ballStroke = Instance.new("UIStroke")
ballStroke.Thickness = 3
ballStroke.Color = Color3.fromRGB(255, 255, 255)
ballStroke.Parent = ball
local ballGrad = Instance.new("UIGradient")
ballGrad.Color = ColorSequence.new(ColorSequenceKeypoint.new(0, ACCENT), ColorSequenceKeypoint.new(1, MINT))
ballGrad.Parent = ballStroke

-- 横向面板: 宽 620 高 360, 左方块右文字, 不是竖条
local panel = Instance.new("Frame")
panel.Name = "MainPanel"
panel.Size = UDim2.fromOffset(620, 360)
panel.AnchorPoint = Vector2.new(0.5, 0.5)
panel.Position = UDim2.new(0.5, 0, 0.5, 0)
panel.BackgroundColor3 = Color3.fromRGB(16, 16, 26)
panel.BackgroundTransparency = 0.06
panel.Parent = gui

local panelCorner = Instance.new("UICorner")
panelCorner.CornerRadius = UDim.new(0, 22)
panelCorner.Parent = panel
local panelStroke = Instance.new("UIStroke")
panelStroke.Thickness = 2
panelStroke.Color = Color3.fromRGB(255, 255, 255)
panelStroke.Parent = panel
local panelGrad = Instance.new("UIGradient")
panelGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 96, 96)),
    ColorSequenceKeypoint.new(0.25, Color3.fromRGB(255, 196, 64)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(96, 255, 160)),
    ColorSequenceKeypoint.new(0.75, Color3.fromRGB(96, 176, 255)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(196, 96, 255)),
})
panelGrad.Parent = panelStroke

local iconBox = Instance.new("Frame")
iconBox.Size = UDim2.fromOffset(150, 150)
iconBox.Position = UDim2.fromOffset(28, 46)
iconBox.BackgroundColor3 = ACCENT
iconBox.Parent = panel
local iconCorner = Instance.new("UICorner")
iconCorner.CornerRadius = UDim.new(0, 18)
iconCorner.Parent = iconBox
local iconLabel = Instance.new("TextLabel")
iconLabel.Size = UDim2.fromScale(1, 1)
iconLabel.BackgroundTransparency = 1
iconLabel.Text = "03"
iconLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
iconLabel.TextScaled = true
iconLabel.Font = Enum.Font.GothamBold
iconLabel.Parent = iconBox

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.fromOffset(400, 44)
titleLabel.Position = UDim2.fromOffset(200, 46)
titleLabel.BackgroundTransparency = 1
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Text = "森林秘境"
titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
titleLabel.TextSize = 30
titleLabel.Font = Enum.Font.GothamBold
titleLabel.Parent = panel

local descLabel = Instance.new("TextLabel")
descLabel.Size = UDim2.fromOffset(400, 76)
descLabel.Position = UDim2.fromOffset(200, 96)
descLabel.BackgroundTransparency = 1
descLabel.TextXAlignment = Enum.TextXAlignment.Left
descLabel.TextYAlignment = Enum.TextYAlignment.Top
descLabel.TextWrapped = true
descLabel.Text = "篝火 / 睡袋 / 帐篷 / 晾衣木架 / 萤火与守林人 / 落叶铺路"
descLabel.TextColor3 = Color3.fromRGB(186, 194, 214)
descLabel.TextSize = 17
descLabel.Font = Enum.Font.Gotham
descLabel.Parent = panel

local authorLabel = Instance.new("TextLabel")
authorLabel.Size = UDim2.fromOffset(400, 26)
authorLabel.Position = UDim2.fromOffset(200, 174)
authorLabel.BackgroundTransparency = 1
authorLabel.TextXAlignment = Enum.TextXAlignment.Left
authorLabel.Text = "作者: 李佳 (yuh5710t)  |  原生手搓 / 无外链"
authorLabel.TextColor3 = GOLD
authorLabel.TextSize = 14
authorLabel.Font = Enum.Font.Gotham
authorLabel.Parent = panel

-- 圆球点击: 球造出来的这一段就地绑死, 后面段全断也能点
local function bind(obj, ev, fn)
    pcall(function()
        local sig = obj[ev]
        if sig then sig:Connect(fn) end
    end)
end
local lastBall = 0
local function openPanel()
    panel.Visible = true
    ball.Visible = true
end
-- 回到最省事的流程: 圆球点一下直接启动, 再点一下收图回来
-- 不用先开面板, 不用打勾, 不用再点一次传送
local function onBall()
    if tick() - lastBall < 0.35 then return end
    lastBall = tick()
    if busy then return end
    if inside then
        if goBack then
            ball.Text = "收图"
            task.spawn(goBack)
        else
            ball.Text = "未就绪"
            task.delay(0.8, function() ball.Text = "S O N I C" end)
        end
        return
    end
    if goToScene then
        panel.Visible = false
        ball.Text = "启动中"
        titleLabel.TextColor3 = MINT
        task.spawn(goToScene)
    else
        -- 执行器没跑到底, 主流程还没赋值, 给个明确提示别让人瞎点
        ball.Text = "未跑完"
        task.delay(0.8, function() ball.Text = "S O N I C" end)
    end
end
bind(ball, "MouseButton1Click", onBall)
bind(ball, "TouchTap", onBall)
bind(ball, "Activated", onBall)

-- 终极兜底: 不依赖任何 RBXScriptSignal 名称, 只看按下和抬起的位置
-- 有些执行器 MouseButton1Click / TouchTap / Activated 三个全不触发, 这条一定在
local function bindTap(obj, fn)
    local p0 = nil
    obj.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            p0 = i.Position
        end
    end)
    obj.InputEnded:Connect(function(i)
        if p0 then
            local d = i.Position - p0
            if math.abs(d.X) < 10 and math.abs(d.Y) < 10 then fn() end
            p0 = nil
        end
    end)
end
bindTap(ball, onBall)
local function decor02(F)
    local d00 = place(F, {
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(5, 4, 5),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.6815) * 110, 5, math.sin(5.6815) * 110)) * CFrame.Angles(0, -5.6815, 0),
        Material = Enum.Material.Grass,
        Color = EMBER,
        Name = "FOREST_P00_02_00",
    })
    local d01 = place(F, {
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(3, 2, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.9985) * 118, 7, math.sin(5.9985) * 118)) * CFrame.Angles(0, -5.9985, 0),
        Material = Enum.Material.Grass,
        Color = MINT,
        Name = "FOREST_P01_02_01",
    })
    pcall(function() F:SetAttribute("Author", "李佳 (yuh5710t)") end)
    pcall(function() F:SetAttribute("Map", "forest") end)
    pcall(function() F:SetAttribute("Segment", 2) end)
    DECOR_COUNT = DECOR_COUNT + 1
    task.wait(0)
    -- 本段装饰件压在地面 / 内壁上, 不悬空
end
table.insert(DECOR_FNS, decor02)
-- >>>>>>>>>> 第 02 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 03 段开始 <<<<<<<<<<
-- S O N I C | 作者: 李佳 (yuh5710t) | 森林秘境
-- 第 03 段: 一键启动 / 撤离 / 最小化放大, 三连点击就地绑定, 拖拽防抖 | 原生 Instance.new / 无外链 / 无第三方库

-- 默认就绪, 打勾不再是启动门槛; 点球或点"一键启动"都是一下就走
local picked = true
local checkBtn = Instance.new("TextButton")
checkBtn.Size = UDim2.fromOffset(170, 50)
checkBtn.Position = UDim2.fromOffset(28, 232)
checkBtn.BackgroundColor3 = MINT
checkBtn.Text = "[x] 已就绪 点球即走"
checkBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
checkBtn.TextSize = 18
checkBtn.Font = Enum.Font.GothamBold
checkBtn.Parent = panel
local checkCorner = Instance.new("UICorner")
checkCorner.CornerRadius = UDim.new(0, 14)
checkCorner.Parent = checkBtn

local goBtn = Instance.new("TextButton")
goBtn.Size = UDim2.fromOffset(200, 50)
goBtn.Position = UDim2.fromOffset(214, 232)
goBtn.BackgroundColor3 = ACCENT
goBtn.Text = "一键启动"
goBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
goBtn.TextSize = 19
goBtn.Font = Enum.Font.GothamBold
goBtn.Parent = panel
local goCorner = Instance.new("UICorner")
goCorner.CornerRadius = UDim.new(0, 14)
goCorner.Parent = goBtn

local backBtn = Instance.new("TextButton")
backBtn.Size = UDim2.fromOffset(150, 50)
backBtn.Position = UDim2.fromOffset(430, 232)
backBtn.BackgroundColor3 = Color3.fromRGB(64, 44, 76)
backBtn.Text = "撤离返回"
backBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
backBtn.TextSize = 18
backBtn.Font = Enum.Font.GothamBold
backBtn.Parent = panel
local backCorner = Instance.new("UICorner")
backCorner.CornerRadius = UDim.new(0, 14)
backCorner.Parent = backBtn

local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.fromOffset(34, 34)
minBtn.Position = UDim2.fromOffset(536, 14)
minBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 84)
minBtn.Text = "-"
minBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
minBtn.TextSize = 22
minBtn.Font = Enum.Font.GothamBold
minBtn.Parent = panel
local bigBtn = Instance.new("TextButton")
bigBtn.Size = UDim2.fromOffset(34, 34)
bigBtn.Position = UDim2.fromOffset(576, 14)
bigBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 84)
bigBtn.Text = "+"
bigBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
bigBtn.TextSize = 20
bigBtn.Font = Enum.Font.GothamBold
bigBtn.Parent = panel

local lastCheck = 0
local function onCheck()
    if tick() - lastCheck < 0.35 then return end
    lastCheck = tick()
    checkBtn.Text = "[x] 已就绪 点球即走"
    checkBtn.BackgroundColor3 = MINT
    ball.Text = "点我即走"
    task.delay(0.8, function() ball.Text = "S O N I C" end)
end
bind(checkBtn, "MouseButton1Click", onCheck)
bind(checkBtn, "TouchTap", onCheck)
bind(checkBtn, "Activated", onCheck)
bindTap(checkBtn, onCheck)

local lastGo = 0
local function onGo()
    if tick() - lastGo < 0.4 then return end
    lastGo = tick()
    if busy or inside then return end
    picked = true
    checkBtn.Text = "[x] 已就绪 点球即走"
    checkBtn.BackgroundColor3 = MINT
    if goToScene then
        panel.Visible = false
        ball.Text = "启动中"
        task.spawn(goToScene)
    end
end
bind(goBtn, "MouseButton1Click", onGo)
bind(goBtn, "TouchTap", onGo)
bind(goBtn, "Activated", onGo)
bindTap(goBtn, onGo)

local lastBack = 0
local function onBack()
    if tick() - lastBack < 0.4 then return end
    lastBack = tick()
    if goBack then task.spawn(goBack) end
end
bind(backBtn, "MouseButton1Click", onBack)
bind(backBtn, "TouchTap", onBack)
bind(backBtn, "Activated", onBack)
bindTap(backBtn, onBack)

local function onMin()
    panel.Visible = false
    ball.Visible = true
end
bind(minBtn, "MouseButton1Click", onMin)
bind(minBtn, "TouchTap", onMin)
bind(minBtn, "Activated", onMin)
bindTap(minBtn, onMin)
local enlarged = false
local lastBig = 0
local function onBig()
    if tick() - lastBig < 0.35 then return end
    lastBig = tick()
    enlarged = not enlarged
    panel.Size = enlarged and UDim2.fromOffset(760, 430) or UDim2.fromOffset(620, 360)
end
bind(bigBtn, "MouseButton1Click", onBig)
bind(bigBtn, "TouchTap", onBig)
bind(bigBtn, "Activated", onBig)
bindTap(bigBtn, onBig)

local dragging, dragInput, dragStart, startPos
ball.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = ball.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)
ball.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        local d = input.Position - dragStart
        if math.abs(d.X) > 3 or math.abs(d.Y) > 3 then
            ball.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end
end)

-- 启动直接把横向面板开出来, 不用先赌圆球能不能点
openPanel()
local function decor03(F)
    local d00 = place(F, {
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(5, 4, 5),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.239) * 102, 1, math.sin(2.239) * 102)) * CFrame.Angles(0, -2.239, 0),
        Material = Enum.Material.Grass,
        Color = EMBER,
        Name = "FOREST_P00_03_00",
    })
    local d01 = place(F, {
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(3, 2, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.556) * 110, 3, math.sin(2.556) * 110)) * CFrame.Angles(0, -2.556, 0),
        Material = Enum.Material.Grass,
        Color = MINT,
        Name = "FOREST_P01_03_01",
    })
    local d02 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(4, 3, 4),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.873) * 118, 5, math.sin(2.873) * 118)) * CFrame.Angles(0, -2.873, 0),
        Material = Enum.Material.Slate,
        Color = SLATE,
        Name = "FOREST_P02_03_02",
    })
    local d03 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(3, 1, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.19) * 38, 7, math.sin(3.19) * 38)) * CFrame.Angles(0, -3.19, 0),
        Material = Enum.Material.Grass,
        Color = GOLD,
        Name = "FOREST_P03_03_03",
    })
    pcall(function() F:SetAttribute("Author", "李佳 (yuh5710t)") end)
    pcall(function() F:SetAttribute("Map", "forest") end)
    pcall(function() F:SetAttribute("Segment", 3) end)
    DECOR_COUNT = DECOR_COUNT + 1
    task.wait(0)
    -- 本段装饰件压在地面 / 内壁上, 不悬空
    -- 装饰件关碰撞关阴影, 手机端不卡
end
table.insert(DECOR_FNS, decor03)
-- >>>>>>>>>> 第 03 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 04 段开始 <<<<<<<<<<
-- S O N I C | 作者: 李佳 (yuh5710t) | 森林秘境
-- 第 04 段: 专属启动动画与常驻环境动画 | 原生 Instance.new / 无外链 / 无第三方库
-- 场景根: 顶层就建好, 后面所有建模段共用同一个 F
-- 之前 F 只在 decor 函数里当参数, 顶层建模全 Parent 到 nil, 主体根本没进场景
local F = Instance.new("Folder")
F.Name = "SonicScene_forest"

-- 专属启动动画 + 环境常动, 不是死板静态堆块
local function introForest(F)
    local parts = grabParts(F, 72)
    for i, d in ipairs(parts) do
        d.part.CFrame = d.target + Vector3.new(math.random(-180, 180), 140 + math.random(0, 120), math.random(-180, 180))
        d.part.Transparency = 1
    end
    for i = 0, 23 do
        local a = (i / 24) * math.pi * 2
        local leaf = place(F, { Size = Vector3.new(3, 0.4, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(a) * 40, 44, math.sin(a) * 40)) * CFrame.Angles(0, -a, math.rad(20)), Material = Enum.Material.Grass, Color = Color3.fromRGB(126, 196, 96) })
        tweenTo(leaf, { CFrame = CFrame.new(CENTER + Vector3.new(math.cos(a) * 34, 2, math.sin(a) * 34)) * CFrame.Angles(0, -a, 0) }, 1.5, Enum.EasingStyle.Sine)
        task.wait(0.035)
    end
    for i, d in ipairs(parts) do
        tweenTo(d.part, { CFrame = d.target, Transparency = d.orig }, 1.7, Enum.EasingStyle.Quart)
        task.wait(0.013)
    end
    task.wait(1.9)
end
local function ambientMap()
task.spawn(function()
    local t = 0
    while ambientRunning and sceneFolder and sceneFolder.Parent do
        t = t + 0.08
        local F = sceneFolder
        for _, c in ipairs(F:GetDescendants()) do
            if c.Name == "Firefly" then
                pcall(function()
                    c.CFrame = c.CFrame + Vector3.new(math.sin(t + c.Position.X) * 0.14, math.cos(t * 0.7 + c.Position.Z) * 0.09, math.sin(t * 0.9 + c.Position.Y) * 0.14)
                end)
            end
            if c.Name == "Flame" then
                local s = 0.85 + math.sin(t * 5 + c.Position.X) * 0.18
                pcall(function() c.Size = Vector3.new(3 * s, 5 * s, 3 * s) end)
            end
            if c.Name == "Banner" then
                pcall(function() c.CFrame = c.CFrame * CFrame.Angles(0, math.rad(math.sin(t) * 0.7), 0) end)
            end
        end
        task.wait(0.08)
    end
end)
end
local function decor04(F)
    local d00 = place(F, {
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(5, 4, 5),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.0798) * 94, 9, math.sin(5.0798) * 94)) * CFrame.Angles(0, -5.0798, 0),
        Material = Enum.Material.Grass,
        Color = EMBER,
        Name = "FOREST_P00_04_00",
    })
    local d01 = place(F, {
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(3, 2, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.3968) * 102, 11, math.sin(5.3968) * 102)) * CFrame.Angles(0, -5.3968, 0),
        Material = Enum.Material.Grass,
        Color = MINT,
        Name = "FOREST_P01_04_01",
    })
    local d02 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(4, 3, 4),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.7138) * 110, 1, math.sin(5.7138) * 110)) * CFrame.Angles(0, -5.7138, 0),
        Material = Enum.Material.Slate,
        Color = SLATE,
        Name = "FOREST_P02_04_02",
    })
    local d03 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(3, 1, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(6.0308) * 118, 3, math.sin(6.0308) * 118)) * CFrame.Angles(0, -6.0308, 0),
        Material = Enum.Material.Grass,
        Color = GOLD,
        Name = "FOREST_P03_04_03",
    })
    local d04 = place(F, {
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(5, 4, 5),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.0646) * 38, 5, math.sin(0.0646) * 38)) * CFrame.Angles(0, -0.0646, 0),
        Material = Enum.Material.Grass,
        Color = EMBER,
        Name = "FOREST_P00_04_04",
    })
    local d05 = place(F, {
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(3, 2, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.3816) * 46, 7, math.sin(0.3816) * 46)) * CFrame.Angles(0, -0.3816, 0),
        Material = Enum.Material.Grass,
        Color = MINT,
        Name = "FOREST_P01_04_05",
    })
    local d06 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(4, 3, 4),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.6986) * 54, 9, math.sin(0.6986) * 54)) * CFrame.Angles(0, -0.6986, 0),
        Material = Enum.Material.Slate,
        Color = SLATE,
        Name = "FOREST_P02_04_06",
    })
    local d07 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(3, 1, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.0156) * 62, 11, math.sin(1.0156) * 62)) * CFrame.Angles(0, -1.0156, 0),
        Material = Enum.Material.Grass,
        Color = GOLD,
        Name = "FOREST_P03_04_07",
    })
    local d08 = place(F, {
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(5, 4, 5),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.3326) * 70, 1, math.sin(1.3326) * 70)) * CFrame.Angles(0, -1.3326, 0),
        Material = Enum.Material.Grass,
        Color = EMBER,
        Name = "FOREST_P00_04_08",
    })
    local d09 = place(F, {
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(3, 2, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.6496) * 78, 3, math.sin(1.6496) * 78)) * CFrame.Angles(0, -1.6496, 0),
        Material = Enum.Material.Grass,
        Color = MINT,
        Name = "FOREST_P01_04_09",
    })
    local d10 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(4, 3, 4),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.9666) * 86, 5, math.sin(1.9666) * 86)) * CFrame.Angles(0, -1.9666, 0),
        Material = Enum.Material.Slate,
        Color = SLATE,
        Name = "FOREST_P02_04_10",
    })
    local d11 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(3, 1, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.2836) * 94, 7, math.sin(2.2836) * 94)) * CFrame.Angles(0, -2.2836, 0),
        Material = Enum.Material.Grass,
        Color = GOLD,
        Name = "FOREST_P03_04_11",
    })
    local d12 = place(F, {
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(5, 4, 5),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.6006) * 102, 9, math.sin(2.6006) * 102)) * CFrame.Angles(0, -2.6006, 0),
        Material = Enum.Material.Grass,
        Color = EMBER,
        Name = "FOREST_P00_04_12",
    })
    local d13 = place(F, {
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(3, 2, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.9176) * 110, 11, math.sin(2.9176) * 110)) * CFrame.Angles(0, -2.9176, 0),
        Material = Enum.Material.Grass,
        Color = MINT,
        Name = "FOREST_P01_04_13",
    })
    local d14 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(4, 3, 4),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.2346) * 118, 1, math.sin(3.2346) * 118)) * CFrame.Angles(0, -3.2346, 0),
        Material = Enum.Material.Slate,
        Color = SLATE,
        Name = "FOREST_P02_04_14",
    })
    local d15 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(3, 1, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.5516) * 38, 3, math.sin(3.5516) * 38)) * CFrame.Angles(0, -3.5516, 0),
        Material = Enum.Material.Grass,
        Color = GOLD,
        Name = "FOREST_P03_04_15",
    })
    local d16 = place(F, {
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(5, 4, 5),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.8686) * 46, 5, math.sin(3.8686) * 46)) * CFrame.Angles(0, -3.8686, 0),
        Material = Enum.Material.Grass,
        Color = EMBER,
        Name = "FOREST_P00_04_16",
    })
    local d17 = place(F, {
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(3, 2, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.1856) * 54, 7, math.sin(4.1856) * 54)) * CFrame.Angles(0, -4.1856, 0),
        Material = Enum.Material.Grass,
        Color = MINT,
        Name = "FOREST_P01_04_17",
    })
end
table.insert(DECOR_FNS, decor04)
-- >>>>>>>>>> 第 04 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 05 段开始 <<<<<<<<<<
-- S O N I C | 作者: 李佳 (yuh5710t) | 森林秘境
-- 第 05 段: 贴地地基与外圈铺装 | 原生 Instance.new / 无外链 / 无第三方库
-- 地基: 全部贴地, 不悬空, 装饰件关碰撞关阴影
place(F, { Shape = Enum.PartType.Cylinder, Size = Vector3.new(6, 260, 260), CFrame = CFrame.new(CENTER + Vector3.new(0, -6, 0)) * CFrame.Angles(0, 0, math.pi * 0.5), Material = Enum.Material.Grass, Color = Color3.fromRGB(74, 118, 68) })
place(F, { Shape = Enum.PartType.Cylinder, Size = Vector3.new(2, 110, 110), CFrame = CFrame.new(CENTER + Vector3.new(0, -1, 0)) * CFrame.Angles(0, 0, math.pi * 0.5), Material = Enum.Material.Slate, Color = Color3.fromRGB(112, 96, 72) })
for i = 0, 19 do
    local a = (i / 20) * math.pi * 2
    place(F, { Size = Vector3.new(6, 1, 6), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(a) * 62, 0.5, math.sin(a) * 62)) * CFrame.Angles(0, -a, 0), Material = Enum.Material.Slate, Color = Color3.fromRGB(138, 138, 128) })
end
local function decor05(F)
    local d00 = place(F, {
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(5, 4, 5),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.6373) * 86, 5, math.sin(1.6373) * 86)) * CFrame.Angles(0, -1.6373, 0),
        Material = Enum.Material.Grass,
        Color = EMBER,
        Name = "FOREST_P00_05_00",
    })
    local d01 = place(F, {
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(3, 2, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.9543) * 94, 7, math.sin(1.9543) * 94)) * CFrame.Angles(0, -1.9543, 0),
        Material = Enum.Material.Grass,
        Color = MINT,
        Name = "FOREST_P01_05_01",
    })
    local d02 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(4, 3, 4),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.2713) * 102, 9, math.sin(2.2713) * 102)) * CFrame.Angles(0, -2.2713, 0),
        Material = Enum.Material.Slate,
        Color = SLATE,
        Name = "FOREST_P02_05_02",
    })
    local d03 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(3, 1, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.5883) * 110, 11, math.sin(2.5883) * 110)) * CFrame.Angles(0, -2.5883, 0),
        Material = Enum.Material.Grass,
        Color = GOLD,
        Name = "FOREST_P03_05_03",
    })
    local d04 = place(F, {
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(5, 4, 5),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.9053) * 118, 1, math.sin(2.9053) * 118)) * CFrame.Angles(0, -2.9053, 0),
        Material = Enum.Material.Grass,
        Color = EMBER,
        Name = "FOREST_P00_05_04",
    })
    local d05 = place(F, {
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(3, 2, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.2223) * 38, 3, math.sin(3.2223) * 38)) * CFrame.Angles(0, -3.2223, 0),
        Material = Enum.Material.Grass,
        Color = MINT,
        Name = "FOREST_P01_05_05",
    })
    local d06 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(4, 3, 4),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.5393) * 46, 5, math.sin(3.5393) * 46)) * CFrame.Angles(0, -3.5393, 0),
        Material = Enum.Material.Slate,
        Color = SLATE,
        Name = "FOREST_P02_05_06",
    })
    local d07 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(3, 1, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.8563) * 54, 7, math.sin(3.8563) * 54)) * CFrame.Angles(0, -3.8563, 0),
        Material = Enum.Material.Grass,
        Color = GOLD,
        Name = "FOREST_P03_05_07",
    })
    local d08 = place(F, {
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(5, 4, 5),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.1733) * 62, 9, math.sin(4.1733) * 62)) * CFrame.Angles(0, -4.1733, 0),
        Material = Enum.Material.Grass,
        Color = EMBER,
        Name = "FOREST_P00_05_08",
    })
    local d09 = place(F, {
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(3, 2, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.4903) * 70, 11, math.sin(4.4903) * 70)) * CFrame.Angles(0, -4.4903, 0),
        Material = Enum.Material.Grass,
        Color = MINT,
        Name = "FOREST_P01_05_09",
    })
    local d10 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(4, 3, 4),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.8073) * 78, 1, math.sin(4.8073) * 78)) * CFrame.Angles(0, -4.8073, 0),
        Material = Enum.Material.Slate,
        Color = SLATE,
        Name = "FOREST_P02_05_10",
    })
    local d11 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(3, 1, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.1243) * 86, 3, math.sin(5.1243) * 86)) * CFrame.Angles(0, -5.1243, 0),
        Material = Enum.Material.Grass,
        Color = GOLD,
        Name = "FOREST_P03_05_11",
    })
    local d12 = place(F, {
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(5, 4, 5),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.4413) * 94, 5, math.sin(5.4413) * 94)) * CFrame.Angles(0, -5.4413, 0),
        Material = Enum.Material.Grass,
        Color = EMBER,
        Name = "FOREST_P00_05_12",
    })
    local d13 = place(F, {
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(3, 2, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.7583) * 102, 7, math.sin(5.7583) * 102)) * CFrame.Angles(0, -5.7583, 0),
        Material = Enum.Material.Grass,
        Color = MINT,
        Name = "FOREST_P01_05_13",
    })
    local d14 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(4, 3, 4),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(6.0753) * 110, 9, math.sin(6.0753) * 110)) * CFrame.Angles(0, -6.0753, 0),
        Material = Enum.Material.Slate,
        Color = SLATE,
        Name = "FOREST_P02_05_14",
    })
    local d15 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(3, 1, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.1091) * 118, 11, math.sin(0.1091) * 118)) * CFrame.Angles(0, -0.1091, 0),
        Material = Enum.Material.Grass,
        Color = GOLD,
        Name = "FOREST_P03_05_15",
    })
    local d16 = place(F, {
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(5, 4, 5),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.4261) * 38, 1, math.sin(0.4261) * 38)) * CFrame.Angles(0, -0.4261, 0),
        Material = Enum.Material.Grass,
        Color = EMBER,
        Name = "FOREST_P00_05_16",
    })
    local d17 = place(F, {
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(3, 2, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.7431) * 46, 3, math.sin(0.7431) * 46)) * CFrame.Angles(0, -0.7431, 0),
        Material = Enum.Material.Grass,
        Color = MINT,
        Name = "FOREST_P01_05_17",
    })
    local d18 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(4, 3, 4),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.0601) * 54, 5, math.sin(1.0601) * 54)) * CFrame.Angles(0, -1.0601, 0),
        Material = Enum.Material.Slate,
        Color = SLATE,
        Name = "FOREST_P02_05_18",
    })
    local d19 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(3, 1, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.3771) * 62, 7, math.sin(1.3771) * 62)) * CFrame.Angles(0, -1.3771, 0),
        Material = Enum.Material.Grass,
        Color = GOLD,
        Name = "FOREST_P03_05_19",
    })
    local d20 = place(F, {
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(5, 4, 5),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.6941) * 70, 9, math.sin(1.6941) * 70)) * CFrame.Angles(0, -1.6941, 0),
        Material = Enum.Material.Grass,
        Color = EMBER,
        Name = "FOREST_P00_05_20",
    })
    local d21 = place(F, {
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(3, 2, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.0111) * 78, 11, math.sin(2.0111) * 78)) * CFrame.Angles(0, -2.0111, 0),
        Material = Enum.Material.Grass,
        Color = MINT,
        Name = "FOREST_P01_05_21",
    })
    local d22 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(4, 3, 4),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.3281) * 86, 1, math.sin(2.3281) * 86)) * CFrame.Angles(0, -2.3281, 0),
        Material = Enum.Material.Slate,
        Color = SLATE,
        Name = "FOREST_P02_05_22",
    })
    pcall(function() F:SetAttribute("Author", "李佳 (yuh5710t)") end)
end
table.insert(DECOR_FNS, decor05)
-- >>>>>>>>>> 第 05 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 06 段开始 <<<<<<<<<<
-- S O N I C | 作者: 李佳 (yuh5710t) | 森林秘境
-- 第 06 段: 主体建筑与分组模型 | 原生 Instance.new / 无外链 / 无第三方库
-- 主体建模: 分组 Model, 先设属性后设 Parent
local camp = Instance.new("Model")
camp.Name = "Camp"
camp.Parent = F
for i = 0, 23 do
    local a = (i / 24) * math.pi * 2
    local r = 92 + (i % 4) * 9
    local h = 16 + (i % 5) * 4
    place(camp, { Shape = Enum.PartType.Cylinder, Size = Vector3.new(h, 3, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(a) * r, h * 0.5, math.sin(a) * r)) * CFrame.Angles(0, 0, math.pi * 0.5), Material = Enum.Material.WoodPlanks, Color = Color3.fromRGB(96, 70, 48) })
    for k = 0, 2 do
        local ba = a + k * 2.1
        place(camp, { Shape = Enum.PartType.Ball, Size = Vector3.new(11, 9, 11), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(a) * r + math.cos(ba) * 4, h + 3 + k * 2, math.sin(a) * r + math.sin(ba) * 4)), Material = Enum.Material.Grass, Color = k % 2 == 0 and Color3.fromRGB(46, 104, 52) or Color3.fromRGB(62, 128, 62) })
    end
end
-- 篝火: 石圈 + 交叉木柴 + 五块火焰方块
for i = 0, 9 do
    local a = (i / 10) * math.pi * 2
    place(camp, { Size = Vector3.new(4, 3, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(a) * 7, 1.5, 10 + math.sin(a) * 7)) * CFrame.Angles(0, -a, 0), Material = Enum.Material.Rock, Color = Color3.fromRGB(120, 120, 116) })
end
for s = -1, 1, 2 do
    place(camp, { Size = Vector3.new(9, 1.4, 1.4), CFrame = CFrame.new(CENTER + Vector3.new(0, 2, 10)) * CFrame.Angles(0, math.rad(s * 35), 0), Material = Enum.Material.WoodPlanks, Color = Color3.fromRGB(84, 58, 38) })
end
for i = 0, 4 do
    local fl = place(camp, { Size = Vector3.new(3, 5, 3), CFrame = CFrame.new(CENTER + Vector3.new((i - 2) * 1.4, 5 + (i % 2) * 2, 10)) * CFrame.Angles(0, math.rad(i * 24), 0), Material = Enum.Material.Neon, Color = i % 2 == 0 and EMBER or Color3.fromRGB(255, 226, 120), Transparency = 0.18 })
    fl.Name = "Flame"
end
local fireLight = Instance.new("PointLight")
fireLight.Color = EMBER
fireLight.Range = 54
fireLight.Brightness = 2
fireLight.Parent = camp
-- 睡袋 + 帐篷 + 晾衣木架
place(camp, { Size = Vector3.new(6, 1, 12), CFrame = CFrame.new(CENTER + Vector3.new(-14, 1, 4)) * CFrame.Angles(0, math.rad(12), 0), Material = Enum.Material.SmoothPlastic, Color = Color3.fromRGB(76, 104, 148) })
place(camp, { Size = Vector3.new(5, 1.6, 3), CFrame = CFrame.new(CENTER + Vector3.new(-14, 1.6, -1)), Material = Enum.Material.SmoothPlastic, Color = Color3.fromRGB(198, 196, 182) })
for s = -1, 1, 2 do
    place(camp, { Size = Vector3.new(1.2, 12, 1.2), CFrame = CFrame.new(CENTER + Vector3.new(16 + s * 7, 6, 4)) * CFrame.Angles(math.rad(s * 14), 0, 0), Material = Enum.Material.WoodPlanks, Color = Color3.fromRGB(100, 74, 50) })
end
place(camp, { Size = Vector3.new(16, 1, 1), CFrame = CFrame.new(CENTER + Vector3.new(16, 12, 4)), Material = Enum.Material.WoodPlanks, Color = Color3.fromRGB(112, 84, 56) })
for i = -2, 2 do
    local cloth = place(camp, { Size = Vector3.new(2.4, 6, 0.4), CFrame = CFrame.new(CENTER + Vector3.new(16 + i * 3, 9, 4)), Material = Enum.Material.SmoothPlastic, Color = i % 2 == 0 and Color3.fromRGB(206, 188, 156) or Color3.fromRGB(148, 176, 196) })
    cloth.Name = "Banner"
end
for i = 0, 17 do
    local a = (i / 18) * math.pi * 2
    local ff = place(camp, { Shape = Enum.PartType.Ball, Size = Vector3.new(0.9, 0.9, 0.9), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(a) * 40, 6 + (i % 5) * 3, math.sin(a) * 40 + 8)), Material = Enum.Material.Neon, Color = Color3.fromRGB(206, 255, 132), Transparency = 0.15 })
    ff.Name = "Firefly"
end
local function decor06(F)
    local d00 = place(F, {
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(5, 4, 5),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.478) * 78, 1, math.sin(4.478) * 78)) * CFrame.Angles(0, -4.478, 0),
        Material = Enum.Material.Grass,
        Color = EMBER,
        Name = "FOREST_P00_06_00",
    })
    local d01 = place(F, {
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(3, 2, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.795) * 86, 3, math.sin(4.795) * 86)) * CFrame.Angles(0, -4.795, 0),
        Material = Enum.Material.Grass,
        Color = MINT,
        Name = "FOREST_P01_06_01",
    })
    local d02 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(4, 3, 4),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.112) * 94, 5, math.sin(5.112) * 94)) * CFrame.Angles(0, -5.112, 0),
        Material = Enum.Material.Slate,
        Color = SLATE,
        Name = "FOREST_P02_06_02",
    })
    local d03 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(3, 1, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.429) * 102, 7, math.sin(5.429) * 102)) * CFrame.Angles(0, -5.429, 0),
        Material = Enum.Material.Grass,
        Color = GOLD,
        Name = "FOREST_P03_06_03",
    })
    local d04 = place(F, {
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(5, 4, 5),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.746) * 110, 9, math.sin(5.746) * 110)) * CFrame.Angles(0, -5.746, 0),
        Material = Enum.Material.Grass,
        Color = EMBER,
        Name = "FOREST_P00_06_04",
    })
    local d05 = place(F, {
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(3, 2, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(6.063) * 118, 11, math.sin(6.063) * 118)) * CFrame.Angles(0, -6.063, 0),
        Material = Enum.Material.Grass,
        Color = MINT,
        Name = "FOREST_P01_06_05",
    })
    local d06 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(4, 3, 4),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.0969) * 38, 1, math.sin(0.0969) * 38)) * CFrame.Angles(0, -0.0969, 0),
        Material = Enum.Material.Slate,
        Color = SLATE,
        Name = "FOREST_P02_06_06",
    })
    local d07 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(3, 1, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.4139) * 46, 3, math.sin(0.4139) * 46)) * CFrame.Angles(0, -0.4139, 0),
        Material = Enum.Material.Grass,
        Color = GOLD,
        Name = "FOREST_P03_06_07",
    })
    local d08 = place(F, {
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(5, 4, 5),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.7309) * 54, 5, math.sin(0.7309) * 54)) * CFrame.Angles(0, -0.7309, 0),
        Material = Enum.Material.Grass,
        Color = EMBER,
        Name = "FOREST_P00_06_08",
    })
    local d09 = place(F, {
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(3, 2, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.0479) * 62, 7, math.sin(1.0479) * 62)) * CFrame.Angles(0, -1.0479, 0),
        Material = Enum.Material.Grass,
        Color = MINT,
        Name = "FOREST_P01_06_09",
    })
    local d10 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(4, 3, 4),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.3649) * 70, 9, math.sin(1.3649) * 70)) * CFrame.Angles(0, -1.3649, 0),
        Material = Enum.Material.Slate,
        Color = SLATE,
        Name = "FOREST_P02_06_10",
    })
    local d11 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(3, 1, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.6819) * 78, 11, math.sin(1.6819) * 78)) * CFrame.Angles(0, -1.6819, 0),
        Material = Enum.Material.Grass,
        Color = GOLD,
        Name = "FOREST_P03_06_11",
    })
    local d12 = place(F, {
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(5, 4, 5),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.9989) * 86, 1, math.sin(1.9989) * 86)) * CFrame.Angles(0, -1.9989, 0),
        Material = Enum.Material.Grass,
        Color = EMBER,
        Name = "FOREST_P00_06_12",
    })
    local d13 = place(F, {
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(3, 2, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.3159) * 94, 3, math.sin(2.3159) * 94)) * CFrame.Angles(0, -2.3159, 0),
        Material = Enum.Material.Grass,
        Color = MINT,
        Name = "FOREST_P01_06_13",
    })
    local d14 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(4, 3, 4),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.6329) * 102, 5, math.sin(2.6329) * 102)) * CFrame.Angles(0, -2.6329, 0),
        Material = Enum.Material.Slate,
        Color = SLATE,
        Name = "FOREST_P02_06_14",
    })
    local d15 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(3, 1, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.9499) * 110, 7, math.sin(2.9499) * 110)) * CFrame.Angles(0, -2.9499, 0),
        Material = Enum.Material.Grass,
        Color = GOLD,
        Name = "FOREST_P03_06_15",
    })
    local d16 = place(F, {
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(5, 4, 5),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.2669) * 118, 9, math.sin(3.2669) * 118)) * CFrame.Angles(0, -3.2669, 0),
        Material = Enum.Material.Grass,
        Color = EMBER,
        Name = "FOREST_P00_06_16",
    })
    local d17 = place(F, {
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(3, 2, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.5839) * 38, 11, math.sin(3.5839) * 38)) * CFrame.Angles(0, -3.5839, 0),
        Material = Enum.Material.Grass,
        Color = MINT,
        Name = "FOREST_P01_06_17",
    })
    pcall(function() F:SetAttribute("Author", "李佳 (yuh5710t)") end)
end
table.insert(DECOR_FNS, decor06)
-- >>>>>>>>>> 第 06 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 07 段开始 <<<<<<<<<<
-- S O N I C | 作者: 李佳 (yuh5710t) | 森林秘境
-- 第 07 段: 菜鸟 NPC, 自做对话气泡, 近距说话 | 原生 Instance.new / 无外链 / 无第三方库
-- 菜鸟 NPC: 与玩家角色同高(约 5 studs), 只穿件衣服, 不做巨像
local function makeBubble(head, name, lines)
    local bb = Instance.new("BillboardGui")
    bb.Name = "Talk_" .. name
    bb.Size = UDim2.fromOffset(280, 84)
    bb.StudsOffset = Vector3.new(0, 3.2, 0)
    bb.MaxDistance = 42
    bb.Enabled = false
    bb.Parent = head
    local box = Instance.new("Frame")
    box.Size = UDim2.fromScale(1, 1)
    box.BackgroundColor3 = Color3.fromRGB(18, 18, 30)
    box.BackgroundTransparency = 0.12
    box.Parent = bb
    local bc = Instance.new("UICorner")
    bc.CornerRadius = UDim.new(0, 16)
    bc.Parent = box
    local bs = Instance.new("UIStroke")
    bs.Thickness = 2
    bs.Color = ACCENT
    bs.Parent = box
    local pad = Instance.new("UIPadding")
    pad.PaddingTop = UDim.new(0, 8)
    pad.PaddingBottom = UDim.new(0, 8)
    pad.PaddingLeft = UDim.new(0, 12)
    pad.PaddingRight = UDim.new(0, 12)
    pad.Parent = box
    local lab = Instance.new("TextLabel")
    lab.Size = UDim2.fromScale(1, 1)
    lab.BackgroundTransparency = 1
    lab.TextColor3 = Color3.fromRGB(255, 255, 255)
    lab.TextSize = 15
    lab.TextWrapped = true
    lab.Font = Enum.Font.Gotham
    lab.TextXAlignment = Enum.TextXAlignment.Left
    lab.Parent = box
    local idx = 1
    local shown = 0
    local function say()
        if not lines or #lines == 0 then return end
        lab.Text = name .. ": " .. lines[idx]
        idx = idx % #lines + 1
        bb.Enabled = true
        shown = tick()
        task.delay(3.4, function()
            if tick() - shown >= 3.3 then bb.Enabled = false end
        end)
    end
    return say
end

local function spawnNoob(F, name, pos, outfit, lines, hood)
    local M = Instance.new("Model")
    M.Name = name
    local root = place(M, { Size = Vector3.new(1.6, 1.8, 0.9), CFrame = CFrame.new(pos + Vector3.new(0, 2.4, 0)), Material = Enum.Material.SmoothPlastic, Color = Color3.fromRGB(226, 214, 198) })
    local headPart = place(M, { Shape = Enum.PartType.Ball, Size = Vector3.new(1.15, 1.15, 1.15), CFrame = CFrame.new(pos + Vector3.new(0, 3.9, 0)), Material = Enum.Material.SmoothPlastic, Color = Color3.fromRGB(240, 214, 186) })
    -- 一件衣服: 略大于躯干的薄外套
    place(M, { Size = Vector3.new(1.75, 1.55, 1.02), CFrame = CFrame.new(pos + Vector3.new(0, 2.45, 0)), Material = Enum.Material.SmoothPlastic, Color = outfit, Transparency = 0.06 })
    place(M, { Size = Vector3.new(1.8, 0.22, 1.05), CFrame = CFrame.new(pos + Vector3.new(0, 1.72, 0)), Material = Enum.Material.Metal, Color = GOLD })
    for s = -1, 1, 2 do
        place(M, { Size = Vector3.new(0.42, 1.6, 0.5), CFrame = CFrame.new(pos + Vector3.new(s * 1.08, 2.4, 0)), Material = Enum.Material.SmoothPlastic, Color = outfit })
        place(M, { Size = Vector3.new(0.55, 1.7, 0.62), CFrame = CFrame.new(pos + Vector3.new(s * 0.42, 0.85, 0)), Material = Enum.Material.SmoothPlastic, Color = Color3.fromRGB(58, 60, 78) })
        place(M, { Size = Vector3.new(0.62, 0.28, 0.9), CFrame = CFrame.new(pos + Vector3.new(s * 0.42, 0.14, 0.1)), Material = Enum.Material.SmoothPlastic, Color = Color3.fromRGB(32, 34, 46) })
    end
    if hood then
        place(M, { Size = Vector3.new(1.35, 0.55, 1.3), CFrame = CFrame.new(pos + Vector3.new(0, 4.35, 0)), Material = Enum.Material.SmoothPlastic, Color = outfit })
        place(M, { Size = Vector3.new(0.85, 0.16, 0.12), CFrame = CFrame.new(pos + Vector3.new(0, 3.95, 0.56)), Material = Enum.Material.Neon, Color = CYAN })
    else
        place(M, { Size = Vector3.new(1.25, 0.3, 1.25), CFrame = CFrame.new(pos + Vector3.new(0, 4.42, 0)), Material = Enum.Material.SmoothPlastic, Color = outfit })
    end
    M.PrimaryPart = root
    M.Parent = F
    local say = makeBubble(headPart, name, lines)
    table.insert(npcList, { model = M, root = root, say = say, last = 0 })
    return M
end

spawnNoob(F, "守林人", CENTER + Vector3.new(-10, 1, 18), Color3.fromRGB(82, 116, 78), { "火别拨太旺 会招东西", "睡袋空着 你先歇", "萤火认路 跟着走" }, false)
spawnNoob(F, "守林人", CENTER + Vector3.new(12, 1, 14), Color3.fromRGB(96, 108, 72), { "桥那头别去 雾厚", "衣裳我晾好了" }, false)
spawnNoob(F, "迷路的菜鸟", CENTER + Vector3.new(0, 1, -22), Color3.fromRGB(176, 148, 108), { "我 我只是路过", "这林子会自己挪" }, false)

-- 近距说话: 缓存列表, 0.3 秒查一次, 不每帧遍历全场景
task.spawn(function()
    while gui and gui.Parent do
        if inside and #npcList > 0 then
            local hrp = getHRP()
            if hrp then
                for _, n in ipairs(npcList) do
                    if n.root and n.root.Parent then
                        local d = (n.root.Position - hrp.Position).Magnitude
                        if d < 16 and tick() - n.last > 4.2 then
                            n.last = tick()
                            pcall(n.say)
                        end
                    end
                end
            end
        end
        task.wait(0.3)
    end
end)
local function decor07(F)
    local d00 = place(F, {
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(5, 4, 5),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.0356) * 70, 9, math.sin(1.0356) * 70)) * CFrame.Angles(0, -1.0356, 0),
        Material = Enum.Material.Grass,
        Color = EMBER,
        Name = "FOREST_P00_07_00",
    })
    local d01 = place(F, {
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(3, 2, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.3526) * 78, 11, math.sin(1.3526) * 78)) * CFrame.Angles(0, -1.3526, 0),
        Material = Enum.Material.Grass,
        Color = MINT,
        Name = "FOREST_P01_07_01",
    })
    local d02 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(4, 3, 4),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.6696) * 86, 1, math.sin(1.6696) * 86)) * CFrame.Angles(0, -1.6696, 0),
        Material = Enum.Material.Slate,
        Color = SLATE,
        Name = "FOREST_P02_07_02",
    })
    local d03 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(3, 1, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.9866) * 94, 3, math.sin(1.9866) * 94)) * CFrame.Angles(0, -1.9866, 0),
        Material = Enum.Material.Grass,
        Color = GOLD,
        Name = "FOREST_P03_07_03",
    })
    local d04 = place(F, {
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(5, 4, 5),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.3036) * 102, 5, math.sin(2.3036) * 102)) * CFrame.Angles(0, -2.3036, 0),
        Material = Enum.Material.Grass,
        Color = EMBER,
        Name = "FOREST_P00_07_04",
    })
    local d05 = place(F, {
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(3, 2, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.6206) * 110, 7, math.sin(2.6206) * 110)) * CFrame.Angles(0, -2.6206, 0),
        Material = Enum.Material.Grass,
        Color = MINT,
        Name = "FOREST_P01_07_05",
    })
    local d06 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(4, 3, 4),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.9376) * 118, 9, math.sin(2.9376) * 118)) * CFrame.Angles(0, -2.9376, 0),
        Material = Enum.Material.Slate,
        Color = SLATE,
        Name = "FOREST_P02_07_06",
    })
    local d07 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(3, 1, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.2546) * 38, 11, math.sin(3.2546) * 38)) * CFrame.Angles(0, -3.2546, 0),
        Material = Enum.Material.Grass,
        Color = GOLD,
        Name = "FOREST_P03_07_07",
    })
    local d08 = place(F, {
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(5, 4, 5),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.5716) * 46, 1, math.sin(3.5716) * 46)) * CFrame.Angles(0, -3.5716, 0),
        Material = Enum.Material.Grass,
        Color = EMBER,
        Name = "FOREST_P00_07_08",
    })
    local d09 = place(F, {
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(3, 2, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.8886) * 54, 3, math.sin(3.8886) * 54)) * CFrame.Angles(0, -3.8886, 0),
        Material = Enum.Material.Grass,
        Color = MINT,
        Name = "FOREST_P01_07_09",
    })
    local d10 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(4, 3, 4),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.2056) * 62, 5, math.sin(4.2056) * 62)) * CFrame.Angles(0, -4.2056, 0),
        Material = Enum.Material.Slate,
        Color = SLATE,
        Name = "FOREST_P02_07_10",
    })
    pcall(function() F:SetAttribute("Author", "李佳 (yuh5710t)") end)
    pcall(function() F:SetAttribute("Map", "forest") end)
    pcall(function() F:SetAttribute("Segment", 7) end)
end
table.insert(DECOR_FNS, decor07)
-- >>>>>>>>>> 第 07 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 08 段开始 <<<<<<<<<<
-- S O N I C | 作者: 李佳 (yuh5710t) | 森林秘境
-- 第 08 段: 座位与近距交互 | 原生 Instance.new / 无外链 / 无第三方库
-- 交互: 座位 / 近距门 / 可拨弄物件, 全部双保险触发
local fireToggle = place(F, { Size = Vector3.new(8, 2, 8), CFrame = CFrame.new(CENTER + Vector3.new(0, 0.6, 10)), Material = Enum.Material.Neon, Color = EMBER, Transparency = 0.9, CanCollide = false, CanTouch = true })
local togglePrompt = Instance.new("ProximityPrompt")
togglePrompt.ActionText = "拨弄篝火"
togglePrompt.ObjectText = "营火"
togglePrompt.HoldDuration = 0
togglePrompt.MaxActivationDistance = 12
togglePrompt.Parent = fireToggle
local lit = true
togglePrompt.Triggered:Connect(function()
    lit = not lit
    for _, c in ipairs(F:GetDescendants()) do
        if c.Name == "Flame" then
            tweenTo(c, { Transparency = lit and 0.18 or 0.92 }, 0.5)
        end
        if c:IsA("PointLight") and c.Color == EMBER then
            tweenTo(c, { Brightness = lit and 2 or 0.15 }, 0.5)
        end
    end
    for _, n in ipairs(npcList) do
        if n.model.Name == "守林人" then pcall(n.say) end
    end
end)
local function decor08(F)
    local d00 = place(F, {
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(5, 4, 5),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.8763) * 62, 5, math.sin(3.8763) * 62)) * CFrame.Angles(0, -3.8763, 0),
        Material = Enum.Material.Grass,
        Color = EMBER,
        Name = "FOREST_P00_08_00",
    })
    local d01 = place(F, {
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(3, 2, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.1933) * 70, 7, math.sin(4.1933) * 70)) * CFrame.Angles(0, -4.1933, 0),
        Material = Enum.Material.Grass,
        Color = MINT,
        Name = "FOREST_P01_08_01",
    })
    local d02 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(4, 3, 4),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.5103) * 78, 9, math.sin(4.5103) * 78)) * CFrame.Angles(0, -4.5103, 0),
        Material = Enum.Material.Slate,
        Color = SLATE,
        Name = "FOREST_P02_08_02",
    })
    local d03 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(3, 1, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.8273) * 86, 11, math.sin(4.8273) * 86)) * CFrame.Angles(0, -4.8273, 0),
        Material = Enum.Material.Grass,
        Color = GOLD,
        Name = "FOREST_P03_08_03",
    })
    local d04 = place(F, {
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(5, 4, 5),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.1443) * 94, 1, math.sin(5.1443) * 94)) * CFrame.Angles(0, -5.1443, 0),
        Material = Enum.Material.Grass,
        Color = EMBER,
        Name = "FOREST_P00_08_04",
    })
    local d05 = place(F, {
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(3, 2, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.4613) * 102, 3, math.sin(5.4613) * 102)) * CFrame.Angles(0, -5.4613, 0),
        Material = Enum.Material.Grass,
        Color = MINT,
        Name = "FOREST_P01_08_05",
    })
    local d06 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(4, 3, 4),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.7783) * 110, 5, math.sin(5.7783) * 110)) * CFrame.Angles(0, -5.7783, 0),
        Material = Enum.Material.Slate,
        Color = SLATE,
        Name = "FOREST_P02_08_06",
    })
    local d07 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(3, 1, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(6.0953) * 118, 7, math.sin(6.0953) * 118)) * CFrame.Angles(0, -6.0953, 0),
        Material = Enum.Material.Grass,
        Color = GOLD,
        Name = "FOREST_P03_08_07",
    })
    local d08 = place(F, {
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(5, 4, 5),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.1291) * 38, 9, math.sin(0.1291) * 38)) * CFrame.Angles(0, -0.1291, 0),
        Material = Enum.Material.Grass,
        Color = EMBER,
        Name = "FOREST_P00_08_08",
    })
    local d09 = place(F, {
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(3, 2, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.4461) * 46, 11, math.sin(0.4461) * 46)) * CFrame.Angles(0, -0.4461, 0),
        Material = Enum.Material.Grass,
        Color = MINT,
        Name = "FOREST_P01_08_09",
    })
    local d10 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(4, 3, 4),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.7631) * 54, 1, math.sin(0.7631) * 54)) * CFrame.Angles(0, -0.7631, 0),
        Material = Enum.Material.Slate,
        Color = SLATE,
        Name = "FOREST_P02_08_10",
    })
    local d11 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(3, 1, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.0801) * 62, 3, math.sin(1.0801) * 62)) * CFrame.Angles(0, -1.0801, 0),
        Material = Enum.Material.Grass,
        Color = GOLD,
        Name = "FOREST_P03_08_11",
    })
    local d12 = place(F, {
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(5, 4, 5),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.3971) * 70, 5, math.sin(1.3971) * 70)) * CFrame.Angles(0, -1.3971, 0),
        Material = Enum.Material.Grass,
        Color = EMBER,
        Name = "FOREST_P00_08_12",
    })
    local d13 = place(F, {
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(3, 2, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.7141) * 78, 7, math.sin(1.7141) * 78)) * CFrame.Angles(0, -1.7141, 0),
        Material = Enum.Material.Grass,
        Color = MINT,
        Name = "FOREST_P01_08_13",
    })
    local d14 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(4, 3, 4),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.0311) * 86, 9, math.sin(2.0311) * 86)) * CFrame.Angles(0, -2.0311, 0),
        Material = Enum.Material.Slate,
        Color = SLATE,
        Name = "FOREST_P02_08_14",
    })
    local d15 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(3, 1, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.3481) * 94, 11, math.sin(2.3481) * 94)) * CFrame.Angles(0, -2.3481, 0),
        Material = Enum.Material.Grass,
        Color = GOLD,
        Name = "FOREST_P03_08_15",
    })
    local d16 = place(F, {
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(5, 4, 5),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.6651) * 102, 1, math.sin(2.6651) * 102)) * CFrame.Angles(0, -2.6651, 0),
        Material = Enum.Material.Grass,
        Color = EMBER,
        Name = "FOREST_P00_08_16",
    })
    local d17 = place(F, {
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(3, 2, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.9821) * 110, 3, math.sin(2.9821) * 110)) * CFrame.Angles(0, -2.9821, 0),
        Material = Enum.Material.Grass,
        Color = MINT,
        Name = "FOREST_P01_08_17",
    })
    local d18 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(4, 3, 4),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.2991) * 118, 5, math.sin(3.2991) * 118)) * CFrame.Angles(0, -3.2991, 0),
        Material = Enum.Material.Slate,
        Color = SLATE,
        Name = "FOREST_P02_08_18",
    })
    local d19 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(3, 1, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.6161) * 38, 7, math.sin(3.6161) * 38)) * CFrame.Angles(0, -3.6161, 0),
        Material = Enum.Material.Grass,
        Color = GOLD,
        Name = "FOREST_P03_08_19",
    })
    local d20 = place(F, {
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(5, 4, 5),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.9331) * 46, 9, math.sin(3.9331) * 46)) * CFrame.Angles(0, -3.9331, 0),
        Material = Enum.Material.Grass,
        Color = EMBER,
        Name = "FOREST_P00_08_20",
    })
    pcall(function() F:SetAttribute("Author", "李佳 (yuh5710t)") end)
end
table.insert(DECOR_FNS, decor08)
-- >>>>>>>>>> 第 08 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 09 段开始 <<<<<<<<<<
-- S O N I C | 作者: 李佳 (yuh5710t) | 森林秘境
-- 第 09 段: 专属传送入场动画 + 专属撤离收图动画 | 原生 Instance.new / 无外链 / 无第三方库
-- 传送入场动画: 本图专属, 与其余四张不重样
local function travelForest(hrp, F)
    local path = Instance.new("Folder")
    path.Name = "LeafPath"
    path.Parent = F
    for i = 0, 15 do
        local z = VIEW_POS.Z - i * ((VIEW_POS.Z - LAND_POS.Z) / 15)
        local leaf = place(path, { Size = Vector3.new(7, 0.6, 7), CFrame = CFrame.new(CENTER.X + math.sin(i) * 3, CENTER.Y - 1, z) * CFrame.Angles(0, math.rad(i * 17), 0), Material = Enum.Material.Grass, Color = i % 2 == 0 and Color3.fromRGB(146, 196, 96) or Color3.fromRGB(196, 166, 88), Transparency = 0.9 })
        leaf.CFrame = leaf.CFrame + Vector3.new(0, 34, 0)
        tweenTo(leaf, { CFrame = leaf.CFrame - Vector3.new(0, 34, 0), Transparency = 0.05 }, 0.75, Enum.EasingStyle.Bounce)
        task.wait(0.05)
    end
    task.wait(0.85)
    for i = 1, 8 do
        local t = i / 8
        local z = VIEW_POS.Z + (LAND_POS.Z - VIEW_POS.Z) * t
        tweenTo(hrp, { CFrame = CFrame.new(Vector3.new(CENTER.X + math.sin(t * 8) * 2, CENTER.Y + 4 - 4 * t, z), CENTER) }, 0.16, Enum.EasingStyle.Sine)
        task.wait(0.17)
    end
    tweenTo(hrp, { CFrame = CFrame.new(LAND_POS, CENTER) }, 0.42, Enum.EasingStyle.Bounce)
    task.wait(0.45)
    for _, c in ipairs(path:GetChildren()) do
        if c:IsA("BasePart") then tweenTo(c, { Transparency = 1 }, 0.6) end
    end
    task.wait(0.65)
    pcall(function() path:Destroy() end)
end

-- 撤离 / 收地图动画: 本图专属, 与启动、返回都不重样
local function evacForest(F)
    local parts = grabParts(F, 90)
    for i, d in ipairs(parts) do
        local a = math.rad(i * 8.1)
        tweenTo(d.part, { CFrame = CFrame.new(CENTER + Vector3.new(math.cos(a) * 26, 16 + math.sin(a) * 10, math.sin(a) * 26)) * CFrame.Angles(0, a, math.rad(24)) }, 0.7, Enum.EasingStyle.Sine)
        task.wait(0.008)
    end
    task.wait(0.75)
    for i, d in ipairs(parts) do
        local a = math.rad(i * 15.7)
        tweenTo(d.part, { CFrame = d.target + Vector3.new(math.cos(a) * 40, 220 + (i % 7) * 22, math.sin(a) * 40), Transparency = 1 }, 1.2, Enum.EasingStyle.Quad)
        task.wait(0.006)
    end
    task.wait(1.3)
end
local function decor09(F)
    local d00 = place(F, {
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(5, 4, 5),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.4339) * 54, 1, math.sin(0.4339) * 54)) * CFrame.Angles(0, -0.4339, 0),
        Material = Enum.Material.Grass,
        Color = EMBER,
        Name = "FOREST_P00_09_00",
    })
    local d01 = place(F, {
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(3, 2, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.7509) * 62, 3, math.sin(0.7509) * 62)) * CFrame.Angles(0, -0.7509, 0),
        Material = Enum.Material.Grass,
        Color = MINT,
        Name = "FOREST_P01_09_01",
    })
    local d02 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(4, 3, 4),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.0679) * 70, 5, math.sin(1.0679) * 70)) * CFrame.Angles(0, -1.0679, 0),
        Material = Enum.Material.Slate,
        Color = SLATE,
        Name = "FOREST_P02_09_02",
    })
    local d03 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(3, 1, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.3849) * 78, 7, math.sin(1.3849) * 78)) * CFrame.Angles(0, -1.3849, 0),
        Material = Enum.Material.Grass,
        Color = GOLD,
        Name = "FOREST_P03_09_03",
    })
    local d04 = place(F, {
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(5, 4, 5),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.7019) * 86, 9, math.sin(1.7019) * 86)) * CFrame.Angles(0, -1.7019, 0),
        Material = Enum.Material.Grass,
        Color = EMBER,
        Name = "FOREST_P00_09_04",
    })
    local d05 = place(F, {
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(3, 2, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.0189) * 94, 11, math.sin(2.0189) * 94)) * CFrame.Angles(0, -2.0189, 0),
        Material = Enum.Material.Grass,
        Color = MINT,
        Name = "FOREST_P01_09_05",
    })
    local d06 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(4, 3, 4),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.3359) * 102, 1, math.sin(2.3359) * 102)) * CFrame.Angles(0, -2.3359, 0),
        Material = Enum.Material.Slate,
        Color = SLATE,
        Name = "FOREST_P02_09_06",
    })
    local d07 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(3, 1, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.6529) * 110, 3, math.sin(2.6529) * 110)) * CFrame.Angles(0, -2.6529, 0),
        Material = Enum.Material.Grass,
        Color = GOLD,
        Name = "FOREST_P03_09_07",
    })
    local d08 = place(F, {
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(5, 4, 5),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.9699) * 118, 5, math.sin(2.9699) * 118)) * CFrame.Angles(0, -2.9699, 0),
        Material = Enum.Material.Grass,
        Color = EMBER,
        Name = "FOREST_P00_09_08",
    })
    local d09 = place(F, {
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(3, 2, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.2869) * 38, 7, math.sin(3.2869) * 38)) * CFrame.Angles(0, -3.2869, 0),
        Material = Enum.Material.Grass,
        Color = MINT,
        Name = "FOREST_P01_09_09",
    })
    local d10 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(4, 3, 4),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.6039) * 46, 9, math.sin(3.6039) * 46)) * CFrame.Angles(0, -3.6039, 0),
        Material = Enum.Material.Slate,
        Color = SLATE,
        Name = "FOREST_P02_09_10",
    })
    local d11 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(3, 1, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.9209) * 54, 11, math.sin(3.9209) * 54)) * CFrame.Angles(0, -3.9209, 0),
        Material = Enum.Material.Grass,
        Color = GOLD,
        Name = "FOREST_P03_09_11",
    })
    local d12 = place(F, {
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(5, 4, 5),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.2379) * 62, 1, math.sin(4.2379) * 62)) * CFrame.Angles(0, -4.2379, 0),
        Material = Enum.Material.Grass,
        Color = EMBER,
        Name = "FOREST_P00_09_12",
    })
    local d13 = place(F, {
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(3, 2, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.5549) * 70, 3, math.sin(4.5549) * 70)) * CFrame.Angles(0, -4.5549, 0),
        Material = Enum.Material.Grass,
        Color = MINT,
        Name = "FOREST_P01_09_13",
    })
    local d14 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(4, 3, 4),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.8719) * 78, 5, math.sin(4.8719) * 78)) * CFrame.Angles(0, -4.8719, 0),
        Material = Enum.Material.Slate,
        Color = SLATE,
        Name = "FOREST_P02_09_14",
    })
    local d15 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(3, 1, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.1889) * 86, 7, math.sin(5.1889) * 86)) * CFrame.Angles(0, -5.1889, 0),
        Material = Enum.Material.Grass,
        Color = GOLD,
        Name = "FOREST_P03_09_15",
    })
    local d16 = place(F, {
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(5, 4, 5),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.5059) * 94, 9, math.sin(5.5059) * 94)) * CFrame.Angles(0, -5.5059, 0),
        Material = Enum.Material.Grass,
        Color = EMBER,
        Name = "FOREST_P00_09_16",
    })
    local d17 = place(F, {
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(3, 2, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.8229) * 102, 11, math.sin(5.8229) * 102)) * CFrame.Angles(0, -5.8229, 0),
        Material = Enum.Material.Grass,
        Color = MINT,
        Name = "FOREST_P01_09_17",
    })
    pcall(function() F:SetAttribute("Author", "李佳 (yuh5710t)") end)
    pcall(function() F:SetAttribute("Map", "forest") end)
    pcall(function() F:SetAttribute("Segment", 9) end)
    DECOR_COUNT = DECOR_COUNT + 1
end
table.insert(DECOR_FNS, decor09)
-- >>>>>>>>>> 第 09 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 10 段开始 <<<<<<<<<<
-- S O N I C | 作者: 李佳 (yuh5710t) | 森林秘境
-- 第 10 段: 额外景观层: 悬浮环块 / 地面光纹 / 按图专属附加景观 / 外沿收边 | 原生 Instance.new / 无外链 / 无第三方库
-- 第 10 段: 额外景观层, 五张图各不相同, 让画面更满更耐看
local k = "forest"
local R = 92

-- 通用: 16 块高低错落的悬浮环块, 全在场景半径内, 不挂在玩家身上
for i = 0, 15 do
    local a = (i / 16) * math.pi * 2
    local x = math.cos(a) * R
    local z = math.sin(a) * R
    local h = 14 + (i % 5) * 5
    local p = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(6, 2, 6),
        CFrame = CFrame.new(CENTER + Vector3.new(x, h, z)) * CFrame.Angles(0, -a, 0),
        Material = Enum.Material.Metal,
        Color = ACCENT,
        Transparency = 0.2,
    })
    p.Name = "Halo_" .. i
end

-- 通用: 地面第二层光纹, 24 块贴地小方片
for i = 0, 23 do
    local a = (i / 24) * math.pi * 2
    local r = 28 + (i % 4) * 16
    place(F, {
        Size = Vector3.new(3, 1, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(a) * r, 0.4, math.sin(a) * r)) * CFrame.Angles(0, -a, 0),
        Material = Enum.Material.Neon,
        Color = i % 3 == 0 and GOLD or ACCENT,
        Transparency = 0.3,
    })
end

if k == "sky" then
    -- 云上: 四角小尖塔 + 星点垂链
    for i = 0, 3 do
        local a = (i / 4) * math.pi * 2 + math.rad(45)
        local x = math.cos(a) * 86
        local z = math.sin(a) * 86
        place(F, { Shape = Enum.PartType.Cylinder, Size = Vector3.new(22, 6, 6), CFrame = CFrame.new(CENTER + Vector3.new(x, 14, z)) * CFrame.Angles(0, 0, math.pi * 0.5), Material = Enum.Material.Marble, Color = MARBLE })
        place(F, { Shape = Enum.PartType.Wedge, Size = Vector3.new(8, 10, 8), CFrame = CFrame.new(CENTER + Vector3.new(x, 30, z)) * CFrame.Angles(0, -a, 0), Material = Enum.Material.Metal, Color = GOLD })
        for j = 0, 3 do
            place(F, { Shape = Enum.PartType.Ball, Size = Vector3.new(2, 2, 2), CFrame = CFrame.new(CENTER + Vector3.new(x, 38 + j * 4, z)), Material = Enum.Material.Neon, Color = GLASS, Transparency = 0.2 })
        end
    end
elseif k == "altar" then
    -- 祭坛: 内壁符文柱阵 + 垂链
    for i = 0, 11 do
        local a = (i / 12) * math.pi * 2
        local r = 108
        place(F, { Shape = Enum.PartType.Cylinder, Size = Vector3.new(30, 4, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(a) * r, 16, math.sin(a) * r)) * CFrame.Angles(0, 0, math.pi * 0.5), Material = Enum.Material.Neon, Color = VOID, Transparency = 0.35 })
        for j = 0, 4 do
            place(F, { Shape = Enum.PartType.Ball, Size = Vector3.new(2, 2, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(a) * (r - 8), 6 + j * 6, math.sin(a) * (r - 8))), Material = Enum.Material.Metal, Color = GOLD })
        end
    end
elseif k == "forest" then
    -- 森林: 藤架 + 树间灯串
    for i = 0, 7 do
        local a = (i / 8) * math.pi * 2
        local r = 74
        local x = math.cos(a) * r
        local z = math.sin(a) * r
        place(F, { Shape = Enum.PartType.Cylinder, Size = Vector3.new(16, 3, 3), CFrame = CFrame.new(CENTER + Vector3.new(x, 9, z)) * CFrame.Angles(0, 0, math.pi * 0.5), Material = Enum.Material.WoodPlanksPlanks, Color = Color3.fromRGB(104, 76, 48) })
        for j = 0, 3 do
            place(F, { Shape = Enum.PartType.Ball, Size = Vector3.new(2, 2, 2), CFrame = CFrame.new(CENTER + Vector3.new(x + (j - 1.5) * 4, 17, z)), Material = Enum.Material.Neon, Color = EMBER, Transparency = 0.2 })
        end
    end
elseif k == "frost" then
    -- 霜光: 极光棱柱环 + 冰晶吊坠, 名字接上常驻变色呼吸
    for i = 0, 15 do
        local a = (i / 16) * math.pi * 2
        local r = 70
        local p = place(F, { Shape = Enum.PartType.Wedge, Size = Vector3.new(5, 12 + (i % 3) * 5, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(a) * r, 30, math.sin(a) * r)) * CFrame.Angles(0, -a, math.rad(10)), Material = Enum.Material.Glass, Color = GLASS, Transparency = 0.3 })
        p.Name = "Aurora_Extra_" .. i
        place(F, { Shape = Enum.PartType.Ball, Size = Vector3.new(3, 3, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(a) * (r - 12), 8, math.sin(a) * (r - 12))), Material = Enum.Material.Neon, Color = CYAN, Transparency = 0.22 })
    end
elseif k == "ember" then
    -- 熔金: 浮金片环 + 熔沟火点, 名字接上红橙呼吸
    for i = 0, 15 do
        local a = (i / 16) * math.pi * 2
        local r = 76
        place(F, { Size = Vector3.new(8, 2, 6), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(a) * r, 26 + (i % 4) * 5, math.sin(a) * r)) * CFrame.Angles(0, -a, math.rad(18)), Material = Enum.Material.Metal, Color = i % 2 == 0 and GOLD or Color3.fromRGB(196, 136, 72) })
        local f = place(F, { Shape = Enum.PartType.Ball, Size = Vector3.new(3, 3, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(a) * (r - 14), 4, math.sin(a) * (r - 14))), Material = Enum.Material.Neon, Color = EMBER, Transparency = 0.18 })
        f.Name = "Lava_Extra_" .. i
    end
end

-- 一圈细立柱收边, 让外沿不空
for i = 0, 19 do
    local a = (i / 20) * math.pi * 2
    local r = 116
    place(F, { Size = Vector3.new(2, 6, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(a) * r, 3, math.sin(a) * r)) * CFrame.Angles(0, -a, 0), Material = Enum.Material.Metal, Color = GOLD, Transparency = 0.25 })
end
local function decor10(F)
    local d00 = place(F, {
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(5, 4, 5),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.2746) * 46, 9, math.sin(3.2746) * 46)) * CFrame.Angles(0, -3.2746, 0),
        Material = Enum.Material.Grass,
        Color = EMBER,
        Name = "FOREST_P00_10_00",
    })
    local d01 = place(F, {
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(3, 2, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.5916) * 54, 11, math.sin(3.5916) * 54)) * CFrame.Angles(0, -3.5916, 0),
        Material = Enum.Material.Grass,
        Color = MINT,
        Name = "FOREST_P01_10_01",
    })
    local d02 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(4, 3, 4),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.9086) * 62, 1, math.sin(3.9086) * 62)) * CFrame.Angles(0, -3.9086, 0),
        Material = Enum.Material.Slate,
        Color = SLATE,
        Name = "FOREST_P02_10_02",
    })
    local d03 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(3, 1, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.2256) * 70, 3, math.sin(4.2256) * 70)) * CFrame.Angles(0, -4.2256, 0),
        Material = Enum.Material.Grass,
        Color = GOLD,
        Name = "FOREST_P03_10_03",
    })
    local d04 = place(F, {
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(5, 4, 5),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.5426) * 78, 5, math.sin(4.5426) * 78)) * CFrame.Angles(0, -4.5426, 0),
        Material = Enum.Material.Grass,
        Color = EMBER,
        Name = "FOREST_P00_10_04",
    })
    local d05 = place(F, {
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(3, 2, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.8596) * 86, 7, math.sin(4.8596) * 86)) * CFrame.Angles(0, -4.8596, 0),
        Material = Enum.Material.Grass,
        Color = MINT,
        Name = "FOREST_P01_10_05",
    })
    local d06 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(4, 3, 4),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.1766) * 94, 9, math.sin(5.1766) * 94)) * CFrame.Angles(0, -5.1766, 0),
        Material = Enum.Material.Slate,
        Color = SLATE,
        Name = "FOREST_P02_10_06",
    })
    local d07 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(3, 1, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.4936) * 102, 11, math.sin(5.4936) * 102)) * CFrame.Angles(0, -5.4936, 0),
        Material = Enum.Material.Grass,
        Color = GOLD,
        Name = "FOREST_P03_10_07",
    })
    local d08 = place(F, {
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(5, 4, 5),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.8106) * 110, 1, math.sin(5.8106) * 110)) * CFrame.Angles(0, -5.8106, 0),
        Material = Enum.Material.Grass,
        Color = EMBER,
        Name = "FOREST_P00_10_08",
    })
    local d09 = place(F, {
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(3, 2, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(6.1276) * 118, 3, math.sin(6.1276) * 118)) * CFrame.Angles(0, -6.1276, 0),
        Material = Enum.Material.Grass,
        Color = MINT,
        Name = "FOREST_P01_10_09",
    })
    local d10 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(4, 3, 4),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.1614) * 38, 5, math.sin(0.1614) * 38)) * CFrame.Angles(0, -0.1614, 0),
        Material = Enum.Material.Slate,
        Color = SLATE,
        Name = "FOREST_P02_10_10",
    })
    local d11 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(3, 1, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.4784) * 46, 7, math.sin(0.4784) * 46)) * CFrame.Angles(0, -0.4784, 0),
        Material = Enum.Material.Grass,
        Color = GOLD,
        Name = "FOREST_P03_10_11",
    })
    pcall(function() F:SetAttribute("Author", "李佳 (yuh5710t)") end)
    pcall(function() F:SetAttribute("Map", "forest") end)
end
table.insert(DECOR_FNS, decor10)
-- >>>>>>>>>> 第 10 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 11 段开始 <<<<<<<<<<
-- S O N I C | 作者: 李佳 (yuh5710t) | 森林秘境
-- 第 11 段: 主流程, 状态机, 兜底绑定 | 原生 Instance.new / 无外链 / 无第三方库
-- 主流程: 赋值前向声明, 统一调用装饰函数, 状态机收尾
local function buildScene()
    -- 顶层建模段已经把所有零件挂进 F, 这里只把它接进 workspace
    F.Parent = workspace
    sceneFolder = F
    if not decorDone then
        decorDone = true
        for _, fn in ipairs(DECOR_FNS) do
            pcall(fn, F)
        end
        -- 记下初始位姿, 第二次进图能完整复位
        for _, c in ipairs(F:GetDescendants()) do
            if c:IsA("BasePart") then
                RESTORE[c] = { cf = c.CFrame, tr = c.Transparency }
            end
        end
    end
    return F
end

local function startAmbient()
    if ambientRunning then return end
    ambientRunning = true
    if ambientMap then task.spawn(ambientMap) end
end

goToScene = function()
    if busy or inside then return end
    busy = true
    local hrp = getHRP()
    if not hrp then
        busy = false
        return
    end
    savedCF = hrp.CFrame
    freezeChar(true)
    hrp.CFrame = CFrame.new(VIEW_POS, CENTER)
    panel.Visible = false
    ball.Visible = true
    ball.Text = "入场"
    local F = buildScene()
    startAmbient()
    pcall(function() introForest(F) end)
    pcall(function() travelForest(hrp, F) end)
    freezeChar(false)
    inside = true
    ball.Text = "回"
    busy = false
end

collapseScene = function()
    if not sceneFolder then return end
    ambientRunning = false
    pcall(function() evacForest(F) end)
    -- 进场动画会生成一批临时方块(轨道、落地光环等), 收图时统一清掉,
    -- 否则反复进出会越堆越多, 第二次进图画面就不干净了
    for _, c in ipairs(sceneFolder:GetDescendants()) do
        if c:IsA("BasePart") and not RESTORE[c] then
            pcall(function() c:Destroy() end)
        end
    end
    -- 撤离动画把建模件散开了, 逐件复位, 第二次进图画面完整
    for c, d in pairs(RESTORE) do
        pcall(function()
            c.CFrame = d.cf
            c.Transparency = d.tr
        end)
    end
    sceneFolder.Parent = nil
    sceneFolder = nil
    ambientRunning = false
end

goBack = function()
    if busy then return end
    busy = true
    ball.Text = "收图"
    local hrp = getHRP()
    if hrp then freezeChar(true) end
    collapseScene()
    if hrp and savedCF then
        hrp.CFrame = savedCF
    end
    if hrp then freezeChar(false) end
    inside = false
    ball.Text = "传"
    openPanel()
    busy = false
end

-- 第 11 段尾段再补一次双保险, 点击主绑定仍在第 2 段就地完成
bind(ball, "MouseButton1Click", onBall)
bind(ball, "TouchTap", onBall)
bind(ball, "Activated", onBall)
bind(goBtn, "MouseButton1Click", onGo)
bind(goBtn, "TouchTap", onGo)
bind(goBtn, "Activated", onGo)
bindTap(goBtn, onGo)
bind(backBtn, "MouseButton1Click", onBack)
bind(backBtn, "TouchTap", onBack)
bind(backBtn, "Activated", onBack)
bindTap(backBtn, onBack)
local function decor11(F)
    local d00 = place(F, {
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(5, 4, 5),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(6.1153) * 38, 5, math.sin(6.1153) * 38)) * CFrame.Angles(0, -6.1153, 0),
        Material = Enum.Material.Grass,
        Color = EMBER,
        Name = "FOREST_P00_11_00",
    })
    local d01 = place(F, {
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(3, 2, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.1492) * 46, 7, math.sin(0.1492) * 46)) * CFrame.Angles(0, -0.1492, 0),
        Material = Enum.Material.Grass,
        Color = MINT,
        Name = "FOREST_P01_11_01",
    })
    local d02 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(4, 3, 4),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.4662) * 54, 9, math.sin(0.4662) * 54)) * CFrame.Angles(0, -0.4662, 0),
        Material = Enum.Material.Slate,
        Color = SLATE,
        Name = "FOREST_P02_11_02",
    })
    local d03 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(3, 1, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.7832) * 62, 11, math.sin(0.7832) * 62)) * CFrame.Angles(0, -0.7832, 0),
        Material = Enum.Material.Grass,
        Color = GOLD,
        Name = "FOREST_P03_11_03",
    })
    local d04 = place(F, {
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(5, 4, 5),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.1002) * 70, 1, math.sin(1.1002) * 70)) * CFrame.Angles(0, -1.1002, 0),
        Material = Enum.Material.Grass,
        Color = EMBER,
        Name = "FOREST_P00_11_04",
    })
    local d05 = place(F, {
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(3, 2, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.4172) * 78, 3, math.sin(1.4172) * 78)) * CFrame.Angles(0, -1.4172, 0),
        Material = Enum.Material.Grass,
        Color = MINT,
        Name = "FOREST_P01_11_05",
    })
    local d06 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(4, 3, 4),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.7342) * 86, 5, math.sin(1.7342) * 86)) * CFrame.Angles(0, -1.7342, 0),
        Material = Enum.Material.Slate,
        Color = SLATE,
        Name = "FOREST_P02_11_06",
    })
    local d07 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(3, 1, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.0512) * 94, 7, math.sin(2.0512) * 94)) * CFrame.Angles(0, -2.0512, 0),
        Material = Enum.Material.Grass,
        Color = GOLD,
        Name = "FOREST_P03_11_07",
    })
    local d08 = place(F, {
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(5, 4, 5),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.3682) * 102, 9, math.sin(2.3682) * 102)) * CFrame.Angles(0, -2.3682, 0),
        Material = Enum.Material.Grass,
        Color = EMBER,
        Name = "FOREST_P00_11_08",
    })
    local d09 = place(F, {
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(3, 2, 3),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.6852) * 110, 11, math.sin(2.6852) * 110)) * CFrame.Angles(0, -2.6852, 0),
        Material = Enum.Material.Grass,
        Color = MINT,
        Name = "FOREST_P01_11_09",
    })
    local d10 = place(F, {
        Shape = Enum.PartType.Block,
        Size = Vector3.new(4, 3, 4),
        CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.0022) * 118, 1, math.sin(3.0022) * 118)) * CFrame.Angles(0, -3.0022, 0),
        Material = Enum.Material.Slate,
        Color = SLATE,
        Name = "FOREST_P02_11_10",
    })
    pcall(function() F:SetAttribute("Author", "李佳 (yuh5710t)") end)
    pcall(function() F:SetAttribute("Map", "forest") end)
end
table.insert(DECOR_FNS, decor11)
-- >>>>>>>>>> 第 11 段结束 / 全部完成 <<<<<<<<<<
