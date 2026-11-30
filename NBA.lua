-- >>>>>>>>>> 第 1 段开始 <<<<<<<<<<
-- S O N I C | 作者: 李佳 (yuh5710t) | 第 1 段 / 24
-- 本段: 基础变量, 坐标, 颜色, 状态, 通用零件与动画工具
-- 全局 local 只在本段声明一次, 第 2-24 段按顺序拼接, 不要重复写 local
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local Lighting = game:GetService("Lighting")
local player = Players.LocalPlayer
local pg = player:WaitForChild("PlayerGui")
local Camera = workspace.CurrentCamera

-- 三地坐标, 彼此拉开距离, 互相看不见
local SKY_POS = Vector3.new(0, 600, 0)
local VIEW_POS = Vector3.new(0, 620, 200)
local LAND_POS = Vector3.new(0, 606, 52)
local CAVE_POS = Vector3.new(0, 1500, 0)
local FOREST_POS = Vector3.new(0, 2400, 0)
local CAVE_LAND = Vector3.new(0, 1506, 44)
local FOREST_LAND = Vector3.new(0, 2406, 52)

-- 颜色常量, 全部走 fromRGB, 不碰新版十六进制颜色接口, 兼容老执行器
local MARBLE = Color3.fromRGB(240, 242, 250)
local MARBLE2 = Color3.fromRGB(206, 214, 232)
local GOLD = Color3.fromRGB(224, 186, 64)
local WHITE = Color3.fromRGB(255, 255, 255)
local GLASS = Color3.fromRGB(178, 224, 255)
local SLATE = Color3.fromRGB(72, 82, 112)
local VOID = Color3.fromRGB(158, 88, 255)
local CYAN = Color3.fromRGB(0, 238, 255)
local MINT = Color3.fromRGB(96, 255, 176)
local MOSS = Color3.fromRGB(64, 112, 70)
local BARK = Color3.fromRGB(96, 70, 52)
local EMBER = Color3.fromRGB(255, 158, 72)
local DARKROCK = Color3.fromRGB(48, 54, 76)

-- 全局状态, 只在这里声明, 后面 23 段不准重复 local
local savedCF = nil
local inside = false
local busy = false
local checked = false
local enlarged = false
local DEST = "temple"
local skyFolder = nil
local caveFolder = nil
local forestFolder = nil
local gateFolder = nil
local palaceOrb = nil
local portalBuilt = false
local nearFired = false
local watchers = {}
local gateCooldown = 0

-- 前向声明: 避免前面段闭包引用后面段实现时被编译成全局 nil
local win, startTravel, buildTrack, rideTrack, activateOrb, makeGate

local PLACES = {
    temple = { name = "天空神殿", pos = SKY_POS, land = LAND_POS, tint = GOLD },
    cave = { name = "诡异矿洞", pos = CAVE_POS, land = CAVE_LAND, tint = CYAN },
    forest = { name = "森林秘境", pos = FOREST_POS, land = FOREST_LAND, tint = MINT },
}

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

local function grabParts(folder)
    local list = {}
    if not folder then return list end
    for _, p in ipairs(folder:GetDescendants()) do
        if p:IsA("BasePart") then
            table.insert(list, { part = p, target = p.CFrame, orig = p.Transparency })
        end
    end
    return list
end

-- 四面八方物理方块飞入, 每块回到自己的原始透明度
local function flyIn(parts, dur)
    for _, d in ipairs(parts) do
        local off = Vector3.new(math.random(-300, 300), math.random(-140, 300), math.random(-300, 300))
        d.part.CFrame = d.target + off
        d.part.Transparency = 1
    end
    for _, d in ipairs(parts) do
        TweenService:Create(d.part, TweenInfo.new(dur, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
            CFrame = d.target,
            Transparency = d.orig,
        }):Play()
        task.wait(0.012)
    end
    task.wait(dur + 0.1)
end

-- 逐块从上往下滑入, 用来拼拱门
local function dropIn(parts, dur)
    for _, d in ipairs(parts) do
        d.part.CFrame = d.target + Vector3.new(0, 46, 0)
        d.part.Transparency = 1
    end
    for _, d in ipairs(parts) do
        TweenService:Create(d.part, TweenInfo.new(dur, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
            CFrame = d.target,
            Transparency = d.orig,
        }):Play()
        task.wait(0.035)
    end
    task.wait(dur + 0.1)
end
-- >>>>>>>>>> 第 1 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 2 段开始 <<<<<<<<<<
-- S O N I C | 作者: 李佳 (yuh5710t) | 第 2 段 / 24
-- 本段: 圆形悬浮球, 作者署名, 手写防抖拖拽(阈值3), 触摸兼容
-- 接前段, 按顺序拼接执行, 本段不重复声明全局 local
local old = pg:FindFirstChild("SonicBallGui")
if old then old:Destroy() end
local gui = Instance.new("ScreenGui")
gui.Name = "SonicBallGui"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.Parent = pg

-- 圆形悬浮球, 不用 Draggable, 不用第三方 UI 库
local ball = Instance.new("TextButton")
ball.Name = "SonicBall"
ball.Size = UDim2.fromOffset(72, 72)
ball.Position = UDim2.new(0.82, 0, 0.5, 0)
ball.BackgroundColor3 = Color3.fromRGB(120, 80, 220)
ball.Text = "李佳\n(yuh5710t)"
ball.TextColor3 = WHITE
ball.TextScaled = true
ball.Font = Enum.Font.GothamBold
ball.Parent = gui

local ballCorner = Instance.new("UICorner")
ballCorner.CornerRadius = UDim.new(1, 0)
ballCorner.Parent = ball

local ballStroke = Instance.new("UIStroke")
ballStroke.Name = "BallStroke"
ballStroke.Thickness = 3
ballStroke.Color = MINT
ballStroke.Transparency = 0.15
ballStroke.Parent = ball

local ballGrad = Instance.new("UIGradient")
ballGrad.Color = ColorSequence.new(
    ColorSequenceKeypoint.new(0, Color3.fromRGB(120, 80, 220)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(60, 190, 210))
)
ballGrad.Rotation = 45
ballGrad.Parent = ball

-- 防抖拖拽: 位移超过 3 像素才算拖, 点按钮不会乱跑
local dragging = false
local dragInput = nil
local dragStart = nil
local startPos = nil
local moved = false

ball.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        moved = false
        dragStart = input.Position
        startPos = ball.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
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
        local delta = input.Position - dragStart
        if math.abs(delta.X) > 3 or math.abs(delta.Y) > 3 then
            moved = true
            ball.Position = UDim2.new(
                startPos.X.Scale,
                startPos.X.Offset + delta.X,
                startPos.Y.Scale,
                startPos.Y.Offset + delta.Y
            )
        end
    end
end)

local function openWindow()
    if win then win.Visible = true end
    ball.Visible = false
end

local function closeWindow()
    if win then win.Visible = false end
    ball.Visible = true
end























































-- >>>>>>>>>> 第 2 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 3 段开始 <<<<<<<<<<
-- S O N I C | 作者: 李佳 (yuh5710t) | 第 3 段 / 24
-- 本段: 居中正方形主窗口(420x420), 顶部最小化/放大/删除三按钮, 作者栏
-- 接前段, 按顺序拼接执行, 本段不重复声明全局 local
win = Instance.new("Frame")
win.Name = "SonicWindow"
win.Size = UDim2.fromOffset(420, 420)
win.AnchorPoint = Vector2.new(0.5, 0.5)
win.Position = UDim2.new(0.5, 0, 0.5, 0)
win.BackgroundColor3 = Color3.fromRGB(18, 20, 30)
win.BackgroundTransparency = 0.04
win.BorderSizePixel = 0
win.Visible = false
win.Parent = gui

local winCorner = Instance.new("UICorner")
winCorner.CornerRadius = UDim.new(0.06, 0)
winCorner.Parent = win

local winStroke = Instance.new("UIStroke")
winStroke.Name = "WinStroke"
winStroke.Thickness = 2
winStroke.Color = GOLD
winStroke.Transparency = 0.25
winStroke.Parent = win

local winPad = Instance.new("UIPadding")
winPad.PaddingTop = UDim.new(0, 10)
winPad.PaddingLeft = UDim.new(0, 12)
winPad.PaddingRight = UDim.new(0, 12)
winPad.PaddingBottom = UDim.new(0, 12)
winPad.Parent = win

-- 标题栏
local titleBar = Instance.new("Frame")
titleBar.Size = UDim2.new(1, 0, 0, 34)
titleBar.Position = UDim2.new(0, 0, 0, 0)
titleBar.BackgroundTransparency = 1
titleBar.Parent = win

local titleText = Instance.new("TextLabel")
titleText.Size = UDim2.new(0.55, 0, 1, 0)
titleText.BackgroundTransparency = 1
titleText.Text = "S O N I C"
titleText.TextColor3 = WHITE
titleText.Font = Enum.Font.GothamBold
titleText.TextSize = 18
titleText.TextXAlignment = Enum.TextXAlignment.Left
titleText.Parent = titleBar

local authorText = Instance.new("TextLabel")
authorText.Size = UDim2.new(0.45, 0, 1, 0)
authorText.Position = UDim2.new(0.55, 0, 0, 0)
authorText.BackgroundTransparency = 1
authorText.Text = "李佳 (yuh5710t)"
authorText.TextColor3 = MINT
authorText.Font = Enum.Font.Gotham
authorText.TextSize = 12
authorText.TextXAlignment = Enum.TextXAlignment.Right
authorText.Parent = titleBar

-- 右上角三个按钮: 最小化 / 放大 / 删除
local function makeTopButton(name, xOff, label, col)
    local b = Instance.new("TextButton")
    b.Name = name
    b.Size = UDim2.fromOffset(26, 26)
    b.AnchorPoint = Vector2.new(1, 0)
    b.Position = UDim2.new(1, xOff, 0, 38)
    b.BackgroundColor3 = col
    b.Text = label
    b.TextColor3 = WHITE
    b.Font = Enum.Font.GothamBold
    b.TextSize = 15
    b.Parent = win
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0.4, 0)
    c.Parent = b
    return b
end

local btnMin = makeTopButton("BtnMin", 0, "-", Color3.fromRGB(230, 180, 60))
local btnMax = makeTopButton("BtnMax", -32, "+", Color3.fromRGB(70, 170, 230))
local btnDel = makeTopButton("BtnDel", -64, "x", Color3.fromRGB(220, 80, 90))

-- 窗口本体也能拖, 同样的阈值判定
local wDrag = false
local wInput = nil
local wStart = nil
local wPos = nil
win.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        wDrag = true
        wStart = input.Position
        wPos = win.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                wDrag = false
            end
        end)
    end
end)
win.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        wInput = input
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if input == wInput and wDrag then
        local d = input.Position - wStart
        if math.abs(d.X) > 3 or math.abs(d.Y) > 3 then
            win.Position = UDim2.new(wPos.X.Scale, wPos.X.Offset + d.X, wPos.Y.Scale, wPos.Y.Offset + d.Y)
        end
    end
end)



































-- >>>>>>>>>> 第 3 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 4 段开始 <<<<<<<<<<
-- S O N I C | 作者: 李佳 (yuh5710t) | 第 4 段 / 24
-- 本段: 左侧正方形预览块, 右侧文字列, 勾选打勾, 地图容器
-- 接前段, 按顺序拼接执行, 本段不重复声明全局 local
-- 左半边: 一个正方形预览块, 不大不小
local leftBox = Instance.new("Frame")
leftBox.Name = "Preview"
leftBox.Size = UDim2.fromOffset(150, 150)
leftBox.Position = UDim2.new(0, 14, 0, 76)
leftBox.BackgroundColor3 = Color3.fromRGB(36, 40, 58)
leftBox.BorderSizePixel = 0
leftBox.Parent = win

local lbCorner = Instance.new("UICorner")
lbCorner.CornerRadius = UDim.new(0.1, 0)
lbCorner.Parent = leftBox

local lbStroke = Instance.new("UIStroke")
lbStroke.Thickness = 2
lbStroke.Color = GOLD
lbStroke.Parent = leftBox

local previewFill = Instance.new("Frame")
previewFill.Size = UDim2.new(1, -16, 1, -16)
previewFill.Position = UDim2.new(0, 8, 0, 8)
previewFill.BackgroundColor3 = GOLD
previewFill.Parent = leftBox

local pfCorner = Instance.new("UICorner")
pfCorner.CornerRadius = UDim.new(0.08, 0)
pfCorner.Parent = previewFill

local pfGrad = Instance.new("UIGradient")
pfGrad.Color = ColorSequence.new(
    ColorSequenceKeypoint.new(0, GOLD),
    ColorSequenceKeypoint.new(1, VOID)
)
pfGrad.Rotation = 60
pfGrad.Parent = previewFill

local previewLabel = Instance.new("TextLabel")
previewLabel.Size = UDim2.new(1, 0, 0, 34)
previewLabel.Position = UDim2.new(0, 0, 1, -42)
previewLabel.BackgroundTransparency = 1
previewLabel.Text = "天空神殿"
previewLabel.TextColor3 = WHITE
previewLabel.Font = Enum.Font.GothamBold
previewLabel.TextSize = 14
previewLabel.Parent = leftBox

-- 右半边: 文字列
local rightCol = Instance.new("Frame")
rightCol.Size = UDim2.new(1, -184, 0, 150)
rightCol.Position = UDim2.new(0, 176, 0, 76)
rightCol.BackgroundTransparency = 1
rightCol.Parent = win

local function makeRow(y, text, size, col)
    local t = Instance.new("TextLabel")
    t.Size = UDim2.new(1, 0, 0, 26)
    t.Position = UDim2.new(0, 0, 0, y)
    t.BackgroundTransparency = 1
    t.Text = text
    t.TextColor3 = col
    t.Font = Enum.Font.Gotham
    t.TextSize = size
    t.TextXAlignment = Enum.TextXAlignment.Left
    t.TextWrapped = true
    t.Parent = rightCol
    return t
end

local rowDest = makeRow(0, "目的地: 天空神殿", 14, WHITE)
local rowState = makeRow(30, "状态: 未勾选", 13, MINT)
local rowAuthor = makeRow(58, "作者: 李佳 (yuh5710t)", 12, GLASS)
local rowTip = makeRow(84, "先打勾, 再点传送", 12, GOLD)
local rowMap = makeRow(110, "地图: 三地连通", 12, GLASS)

-- 勾选框: 点一下打勾
local checkBtn = Instance.new("TextButton")
checkBtn.Name = "Check"
checkBtn.Size = UDim2.fromOffset(150, 36)
checkBtn.Position = UDim2.new(0, 14, 0, 238)
checkBtn.BackgroundColor3 = Color3.fromRGB(42, 46, 64)
checkBtn.Text = "[ ] 点我打勾"
checkBtn.TextColor3 = WHITE
checkBtn.Font = Enum.Font.GothamBold
checkBtn.TextSize = 14
checkBtn.Parent = win

local ckCorner = Instance.new("UICorner")
ckCorner.CornerRadius = UDim.new(0.25, 0)
ckCorner.Parent = checkBtn

checkBtn.Activated:Connect(function()
    checked = not checked
    if checked then
        checkBtn.Text = "[v] 已打勾"
        checkBtn.BackgroundColor3 = Color3.fromRGB(40, 120, 84)
        rowState.Text = "状态: 已勾选, 可传送"
    else
        checkBtn.Text = "[ ] 点我打勾"
        checkBtn.BackgroundColor3 = Color3.fromRGB(42, 46, 64)
        rowState.Text = "状态: 未勾选"
    end
end)

-- 传送按钮
local goBtn = Instance.new("TextButton")
goBtn.Name = "Go"
goBtn.Size = UDim2.fromOffset(150, 36)
goBtn.Position = UDim2.new(0, 176, 0, 238)
goBtn.BackgroundColor3 = Color3.fromRGB(120, 80, 220)
goBtn.Text = "传送"
goBtn.TextColor3 = WHITE
goBtn.Font = Enum.Font.GothamBold
goBtn.TextSize = 16
goBtn.Parent = win

local goCorner = Instance.new("UICorner")
goCorner.CornerRadius = UDim.new(0.25, 0)
goCorner.Parent = goBtn



























-- >>>>>>>>>> 第 4 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 5 段开始 <<<<<<<<<<
-- S O N I C | 作者: 李佳 (yuh5710t) | 第 5 段 / 24
-- 本段: 最小化回悬浮球, 放大到540, 删除并清理场景, 传送按钮前置校验
-- 接前段, 按顺序拼接执行, 本段不重复声明全局 local
-- 最小化: 窗口收起, 回到圆形悬浮球
btnMin.Activated:Connect(function()
    closeWindow()
end)

-- 放大: 420 -> 540, 再点还原, 手机端不穿模
btnMax.Activated:Connect(function()
    enlarged = not enlarged
    if enlarged then
        win.Size = UDim2.fromOffset(540, 500)
        btnMax.Text = "-"
        rowTip.Text = "已放大, 再点还原"
    else
        win.Size = UDim2.fromOffset(420, 420)
        btnMax.Text = "+"
        rowTip.Text = "先打勾, 再点传送"
    end
end)

-- 删除: 关窗口 + 清掉三地场景 + 复位状态
btnDel.Activated:Connect(function()
    for _, f in ipairs({ skyFolder, caveFolder, forestFolder, gateFolder }) do
        if f then f:Destroy() end
    end
    skyFolder = nil
    caveFolder = nil
    forestFolder = nil
    gateFolder = nil
    palaceOrb = nil
    portalBuilt = false
    inside = false
    checked = false
    checkBtn.Text = "[ ] 点我打勾"
    checkBtn.BackgroundColor3 = Color3.fromRGB(42, 46, 64)
    rowState.Text = "状态: 已清空"
    closeWindow()
end)

-- 悬浮球绑定放在第 24 段, 此处不重复连接, 避免回传时两个回调打架

-- 传送按钮: 必须先打勾
goBtn.Activated:Connect(function()
    if busy then return end
    if not checked then
        rowState.Text = "状态: 请先打勾"
        return
    end
    rowState.Text = "状态: 传送中"
    startTravel(DEST)
end)

-- 贴地校验: 把底面低于地面的方块抬回地面, 修掉物体悬在半空/陷进地里
local function groundParts(folder, baseY)
    if not folder then return end
    for _, p in ipairs(folder:GetDescendants()) do
        if p:IsA("BasePart") then
            local bottom = p.CFrame.Y - p.Size.Y * 0.5
            if bottom < baseY - 1 then
                p.CFrame = p.CFrame + Vector3.new(0, baseY - bottom, 0)
            end
        end
    end
end

-- 统一刷新 UI 文字与预览色
local function refreshUI()
    local info = PLACES[DEST]
    if not info then return end
    rowDest.Text = "目的地: " .. info.name
    previewLabel.Text = info.name
    pfGrad.Color = ColorSequence.new(
        ColorSequenceKeypoint.new(0, info.tint),
        ColorSequenceKeypoint.new(1, VOID)
    )
    rowMap.Text = "地图: 三地连通"
end





































































-- >>>>>>>>>> 第 5 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 6 段开始 <<<<<<<<<<
-- S O N I C | 作者: 李佳 (yuh5710t) | 第 6 段 / 24
-- 本段: 地图面板: 三地节点, 连线, 点击选目的地
-- 接前段, 按顺序拼接执行, 本段不重复声明全局 local
-- 地图面板: 三地连起来, 不是三座孤立的岛
local mapFrame = Instance.new("Frame")
mapFrame.Name = "Map"
mapFrame.Size = UDim2.new(1, -28, 0, 112)
mapFrame.Position = UDim2.new(0, 14, 0, 288)
mapFrame.BackgroundColor3 = Color3.fromRGB(26, 30, 44)
mapFrame.BorderSizePixel = 0
mapFrame.Parent = win

local mapCorner = Instance.new("UICorner")
mapCorner.CornerRadius = UDim.new(0.08, 0)
mapCorner.Parent = mapFrame

local mapStroke = Instance.new("UIStroke")
mapStroke.Thickness = 1
mapStroke.Color = Color3.fromRGB(90, 110, 150)
mapStroke.Transparency = 0.4
mapStroke.Parent = mapFrame

local mapTitle = Instance.new("TextLabel")
mapTitle.Size = UDim2.new(1, 0, 0, 20)
mapTitle.BackgroundTransparency = 1
mapTitle.Text = "地图 / 点击选目的地"
mapTitle.TextColor3 = GLASS
mapTitle.Font = Enum.Font.Gotham
mapTitle.TextSize = 11
mapTitle.Parent = mapFrame

local function makeLink(x1, y1, x2, y2)
    local dx = x2 - x1
    local dy = y2 - y1
    local len = math.sqrt(dx * dx + dy * dy)
    local f = Instance.new("Frame")
    f.Size = UDim2.fromOffset(math.floor(len), 2)
    f.Position = UDim2.fromOffset(x1, y1)
    f.AnchorPoint = Vector2.new(0, 0.5)
    f.BackgroundColor3 = Color3.fromRGB(110, 140, 190)
    f.BackgroundTransparency = 0.35
    f.BorderSizePixel = 0
    f.Rotation = math.deg(math.atan2(dy, dx))
    f.Parent = mapFrame
    return f
end

-- 三条连线: 神殿-矿洞, 矿洞-森林, 森林-神殿
local NODES = {
    temple = { x = 70, y = 62, col = GOLD },
    cave = { x = 196, y = 62, col = CYAN },
    forest = { x = 320, y = 62, col = MINT },
}
makeLink(NODES.temple.x, NODES.temple.y, NODES.cave.x, NODES.cave.y)
makeLink(NODES.cave.x, NODES.cave.y, NODES.forest.x, NODES.forest.y)
makeLink(NODES.temple.x, NODES.temple.y + 26, NODES.forest.x, NODES.forest.y + 26)

local nodeButtons = {}
for _, key in ipairs({ "temple", "cave", "forest" }) do
    local n = NODES[key]
    local b = Instance.new("TextButton")
    b.Name = "Node_" .. key
    b.Size = UDim2.fromOffset(78, 34)
    b.AnchorPoint = Vector2.new(0.5, 0.5)
    b.Position = UDim2.fromOffset(n.x, n.y)
    b.BackgroundColor3 = Color3.fromRGB(38, 42, 60)
    b.Text = PLACES[key].name
    b.TextColor3 = n.col
    b.Font = Enum.Font.GothamBold
    b.TextSize = 11
    b.Parent = mapFrame
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0.3, 0)
    c.Parent = b
    local s = Instance.new("UIStroke")
    s.Thickness = 2
    s.Color = n.col
    s.Transparency = 0.6
    s.Parent = b
    nodeButtons[key] = b
    b.Activated:Connect(function()
        DEST = key
        refreshUI()
        for k, v in pairs(nodeButtons) do
            local st = v:FindFirstChildOfClass("UIStroke")
            if st then st.Transparency = (k == DEST) and 0 or 0.6 end
        end
    end)
end

refreshUI()

























































-- >>>>>>>>>> 第 6 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 7 段开始 <<<<<<<<<<
-- S O N I C | 作者: 李佳 (yuh5710t) | 第 7 段 / 24
-- 本段: 单 Heartbeat 距离检测(不掉帧), 三地路由, 传送入口
-- 接前段, 按顺序拼接执行, 本段不重复声明全局 local
-- 所有"靠近触发"共用一个 Heartbeat, 不每帧遍历玩家列表
local function addWatcher(key, getPos, radius, fn)
    watchers[key] = { pos = getPos, r = radius, fn = fn, fired = false }
end

local function removeWatcher(key)
    watchers[key] = nil
end

RunService.Heartbeat:Connect(function()
    if busy then return end
    local hrp = getHRP()
    if not hrp then return end
    local hp = hrp.Position
    for _, w in pairs(watchers) do
        local target = w.pos()
        if target then
            local d = (hp - target).Magnitude
            if d <= w.r and not w.fired then
                w.fired = true
                task.spawn(function()
                    w.fn()
                end)
            elseif d > w.r + 12 and w.fired then
                w.fired = false
            end
        end
    end
end)

-- 三地建场函数占位, 后面段会覆盖实现
local builders = {}
local landers = {}

local function ensureBuilt(key)
    local f = nil
    if key == "temple" then f = skyFolder end
    if key == "cave" then f = caveFolder end
    if key == "forest" then f = forestFolder end
    if f then return f end
    local b = builders[key]
    if b then return b() end
    return nil
end

-- 传送入口: 轨道动画 -> 建场 -> 降落
function startTravel(key)
    if busy then return end
    busy = true
    local hrp = getHRP()
    if not hrp then
        busy = false
        return
    end
    if not savedCF then savedCF = hrp.CFrame end
    local info = PLACES[key]
    if not info then
        busy = false
        return
    end
    freezeChar(true)
    buildTrack(hrp.Position, info.pos)
    ensureBuilt(key)
    rideTrack(info.land, info.pos)
    freezeChar(false)
    inside = true
    rowState.Text = "状态: 已抵达 " .. info.name
    closeWindow()
    busy = false
end











































































-- >>>>>>>>>> 第 7 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 8 段开始 <<<<<<<<<<
-- S O N I C | 作者: 李佳 (yuh5710t) | 第 8 段 / 24
-- 本段: 重做传送动画: 物理方块逐块铺轨, 不再瞬移, 不再堆特效
-- 接前段, 按顺序拼接执行, 本段不重复声明全局 local
local trackFolder = nil

local function clearTrack()
    if trackFolder then
        trackFolder:Destroy()
        trackFolder = nil
    end
end

-- 用物理方块铺一条从脚下到目的地的轨道, 逐块落位
function buildTrack(from, to)
    clearTrack()
    local F = Instance.new("Folder")
    F.Name = "SonicTrack"
    F.Parent = workspace
    trackFolder = F

    local dir = (to - from)
    local dist = dir.Magnitude
    if dist < 1 then return end
    local unit = dir.Unit
    local steps = 16
    local stepLen = dist / steps
    local blocks = {}

    -- 主轨 16 块, 每块都是实打实的方块, 不是粒子
    for i = 0, steps - 1 do
        local p = from + unit * (stepLen * i)
        local b = place(F, {
            Size = Vector3.new(7, 1.2, math.max(5, stepLen * 0.7)),
            CFrame = CFrame.new(p, p + unit),
            Material = Enum.Material.Metal,
            Color = GOLD,
            Transparency = 0.25,
        })
        table.insert(blocks, b)
    end

    -- 两侧护栏, 每 2 块主轨配一对, 让轨道有体积感
    for i = 0, steps - 1, 2 do
        local p = from + unit * (stepLen * i)
        local side = Vector3.new(-unit.Z, 0, unit.X)
        if side.Magnitude > 0 then side = side.Unit end
        table.insert(blocks, place(F, {
            Size = Vector3.new(1.5, 3, 4),
            CFrame = CFrame.new(p + side * 5, p + side * 5 + unit),
            Material = Enum.Material.Neon,
            Color = CYAN,
            Transparency = 0.35,
        }))
        table.insert(blocks, place(F, {
            Size = Vector3.new(1.5, 3, 4),
            CFrame = CFrame.new(p - side * 5, p - side * 5 + unit),
            Material = Enum.Material.Neon,
            Color = CYAN,
            Transparency = 0.35,
        }))
    end

    -- 逐块从上落下, 铺轨本身就是传送动画
    local parts = grabParts(F)
    for _, d in ipairs(parts) do
        d.part.CFrame = d.target + Vector3.new(0, 30, 0)
        d.part.Transparency = 1
    end
    for _, d in ipairs(parts) do
        TweenService:Create(d.part, TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
            CFrame = d.target,
            Transparency = d.orig,
        }):Play()
        task.wait(0.02)
    end
    task.wait(0.55)
end







































































-- >>>>>>>>>> 第 8 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 9 段开始 <<<<<<<<<<
-- S O N I C | 作者: 李佳 (yuh5710t) | 第 9 段 / 24
-- 本段: 人物沿轨分段推进, 轨道逐块回收, 落地缓冲
-- 接前段, 按顺序拼接执行, 本段不重复声明全局 local
-- 人物沿轨道走, 不是一帧瞬移, 也不在胸口生成任何东西
function rideTrack(landPos, lookAt)
    local hrp = getHRP()
    if not hrp then return end
    local start = hrp.Position
    local seg = 8
    for i = 1, seg do
        local t = i / seg
        local p = start:Lerp(landPos, t)
        local cf = CFrame.new(p, lookAt)
        TweenService:Create(hrp, TweenInfo.new(0.16, Enum.EasingStyle.Linear, Enum.EasingDirection.Out), {
            CFrame = cf,
        }):Play()
        task.wait(0.17)
    end
    hrp.CFrame = CFrame.new(landPos, lookAt)

    -- 落地缓冲: 轻轻压一下再弹回, 用方块垫脚而不是特效
    TweenService:Create(hrp, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        CFrame = CFrame.new(landPos - Vector3.new(0, 1.2, 0), lookAt),
    }):Play()
    task.wait(0.2)
    TweenService:Create(hrp, TweenInfo.new(0.22, Enum.EasingStyle.Bounce, Enum.EasingDirection.Out), {
        CFrame = CFrame.new(landPos, lookAt),
    }):Play()
    task.wait(0.24)
end

-- 轨道回收: 从前往后逐块抬升淡出, 收完才删
local function recycleTrack()
    if not trackFolder then return end
    local parts = grabParts(trackFolder)
    for i, d in ipairs(parts) do
        TweenService:Create(d.part, TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {
            CFrame = d.target + Vector3.new(0, 26, 0),
            Transparency = 1,
        }):Play()
        if i % 3 == 0 then task.wait(0.01) end
    end
    task.wait(0.45)
    clearTrack()
end

-- 传送收尾: 归还相机, 轨道回收, 状态复位
local function finishTravel()
    Camera.CameraType = Enum.CameraType.Custom
    recycleTrack()
    freezeChar(false)
end
































































































-- >>>>>>>>>> 第 9 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 10 段开始 <<<<<<<<<<
-- S O N I C | 作者: 李佳 (yuh5710t) | 第 10 段 / 24
-- 本段: 所有建模统一贴地, 三地建场外壳与清理
-- 接前段, 按顺序拼接执行, 本段不重复声明全局 local
-- 贴地工具: 给一块地面方块算出顶面 y, 后面所有装饰都用它对齐
local function groundY(baseY, thickness)
    return baseY + thickness * 0.5
end

local FLOOR_Y = groundY(SKY_POS.Y, 5)
local CAVE_Y = groundY(CAVE_POS.Y, 8)
local FOREST_Y = groundY(FOREST_POS.Y, 8)

-- 通用建场外壳: 先清旧的, 再建 Folder, 统一挂在 workspace
local function makeFolder(name)
    local oldF = workspace:FindFirstChild(name)
    if oldF then oldF:Destroy() end
    local F = Instance.new("Folder")
    F.Name = name
    return F
end

local function attach(F)
    F.Parent = workspace
    return F
end

-- 统一给场景挂一盏灯, 灯永远挂在场景物件上, 不挂玩家
local function addLight(parent, host, col, range, bright)
    local l = Instance.new("PointLight")
    l.Color = col
    l.Range = range
    l.Brightness = bright
    l.Parent = host
    return l
end

-- 三地互相看不见: y=600 / 1500 / 2400, 间隔 900
local function checkSeparation()
    local a = SKY_POS.Y
    local b = CAVE_POS.Y
    local c = FOREST_POS.Y
    return (b - a) >= 800 and (c - b) >= 800
end

local SEPARATED = checkSeparation()

-- 清理全部场景, 删除按钮和收起动画都用它
local function destroyAll()
    for _, f in ipairs({ skyFolder, caveFolder, forestFolder, gateFolder, trackFolder }) do
        if f then f:Destroy() end
    end
    skyFolder = nil
    caveFolder = nil
    forestFolder = nil
    gateFolder = nil
    trackFolder = nil
    palaceOrb = nil
    portalBuilt = false
    watchers = {}
end
























































































-- >>>>>>>>>> 第 10 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 11 段开始 <<<<<<<<<<
-- S O N I C | 作者: 李佳 (yuh5710t) | 第 11 段 / 24
-- 本段: 神殿压低, 半透明玻璃地板能看下方玩家动, 观景栏杆, 同心金环
-- 接前段, 按顺序拼接执行, 本段不重复声明全局 local
local function buildTemple()
    local F = makeFolder("SkyPalace")

    -- 主平台: 半透明玻璃, 站边上直接看到下面玩家在动
    place(F, { Shape = Enum.PartType.Cylinder, Size = Vector3.new(5, 230, 230), CFrame = CFrame.new(SKY_POS + Vector3.new(0, -3, 0)) * CFrame.Angles(0, 0, math.pi * 0.5), Material = Enum.Material.Glass, Color = GLASS, Transparency = 0.45 })
    place(F, { Shape = Enum.PartType.Cylinder, Size = Vector3.new(4, 196, 196), CFrame = CFrame.new(SKY_POS + Vector3.new(0, 1, 0)) * CFrame.Angles(0, 0, math.pi * 0.5), Material = Enum.Material.Marble, Color = MARBLE, Transparency = 0.3 })
    place(F, { Shape = Enum.PartType.Cylinder, Size = Vector3.new(5, 150, 150), CFrame = CFrame.new(SKY_POS + Vector3.new(0, 4, 0)) * CFrame.Angles(0, 0, math.pi * 0.5), Material = Enum.Material.Marble, Color = MARBLE, Transparency = 0.12 })

    -- 24 段观景栏杆, 全部落在平台顶面上, 不悬空
    for i = 0, 23 do
        local a = (i / 24) * math.pi * 2
        local x = math.cos(a) * 108
        local z = math.sin(a) * 108
        place(F, { Size = Vector3.new(3, 7, 3), CFrame = CFrame.new(SKY_POS + Vector3.new(x, FLOOR_Y + 3.5, z)), Material = Enum.Material.Metal, Color = GOLD })
        place(F, { Size = Vector3.new(8, 2, 3), CFrame = CFrame.new(SKY_POS + Vector3.new(x, FLOOR_Y + 8, z)) * CFrame.Angles(0, -a, 0), Material = Enum.Material.Metal, Color = GOLD })
    end

    -- 三层同心金环铺地
    for ring = 1, 3 do
        local r = 30 + ring * 20
        for i = 0, 23 do
            local a = (i / 24) * math.pi * 2
            place(F, { Size = Vector3.new(5, 1, 3), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos(a) * r, FLOOR_Y + 0.6, math.sin(a) * r)) * CFrame.Angles(0, -a, 0), Material = Enum.Material.Metal, Color = GOLD })
        end
    end

    -- 12 根矮柱, 整体压到 30 以内
    for i = 0, 11 do
        local a = (i / 12) * math.pi * 2
        local x = math.cos(a) * 78
        local z = math.sin(a) * 78
        place(F, { Shape = Enum.PartType.Cylinder, Size = Vector3.new(24, 6, 6), CFrame = CFrame.new(SKY_POS + Vector3.new(x, FLOOR_Y + 12, z)) * CFrame.Angles(0, 0, math.pi * 0.5), Material = Enum.Material.Marble, Color = WHITE })
        place(F, { Size = Vector3.new(10, 4, 10), CFrame = CFrame.new(SKY_POS + Vector3.new(x, FLOOR_Y + 25, z)), Material = Enum.Material.Metal, Color = GOLD })
        place(F, { Size = Vector3.new(10, 3, 10), CFrame = CFrame.new(SKY_POS + Vector3.new(x, FLOOR_Y + 1.5, z)), Material = Enum.Material.Metal, Color = GOLD })
    end

    -- 4 层收拢穹顶, 最高 58
    for i = 0, 3 do
        local r = 68 - i * 13
        place(F, { Shape = Enum.PartType.Cylinder, Size = Vector3.new(4, r * 2, r * 2), CFrame = CFrame.new(SKY_POS + Vector3.new(0, FLOOR_Y + 34 + i * 8, 0)) * CFrame.Angles(0, 0, math.pi * 0.5), Material = Enum.Material.Marble, Color = MARBLE, Transparency = 0.16 })
    end
    place(F, { Shape = Enum.PartType.Ball, Size = Vector3.new(9, 9, 9), CFrame = CFrame.new(SKY_POS + Vector3.new(0, FLOOR_Y + 64, 0)), Material = Enum.Material.Metal, Color = GOLD })

    attach(F)
    skyFolder = F
    return F
end
builders.temple = buildTemple

































































































-- >>>>>>>>>> 第 11 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 12 段开始 <<<<<<<<<<
-- S O N I C | 作者: 李佳 (yuh5710t) | 第 12 段 / 24
-- 本段: 王座补齐且可坐(Seat), 火盆, 双灯, 踏步, 全部贴地
-- 接前段, 按顺序拼接执行, 本段不重复声明全局 local
local function addThrone(F)
    local baseY = FLOOR_Y
    local tBase = place(F, { Size = Vector3.new(32, 5, 28), CFrame = CFrame.new(SKY_POS + Vector3.new(0, baseY + 2.5, -24)), Material = Enum.Material.Marble, Color = WHITE })
    place(F, { Size = Vector3.new(16, 4, 14), CFrame = tBase.CFrame + Vector3.new(0, 4.5, 0), Material = Enum.Material.Marble, Color = MARBLE2 })
    place(F, { Size = Vector3.new(16, 22, 5), CFrame = tBase.CFrame + Vector3.new(0, 13, -11), Material = Enum.Material.Marble, Color = WHITE })
    place(F, { Size = Vector3.new(4, 11, 14), CFrame = tBase.CFrame + Vector3.new(-10, 7.5, 0), Material = Enum.Material.Marble, Color = MARBLE2 })
    place(F, { Size = Vector3.new(4, 11, 14), CFrame = tBase.CFrame + Vector3.new(10, 7.5, 0), Material = Enum.Material.Marble, Color = MARBLE2 })
    place(F, { Size = Vector3.new(20, 3, 4), CFrame = tBase.CFrame + Vector3.new(0, 25, -11), Material = Enum.Material.Metal, Color = GOLD })
    for i = -2, 2 do
        place(F, { Size = Vector3.new(3, 6, 3), CFrame = tBase.CFrame + Vector3.new(i * 4, 28, -11), Material = Enum.Material.Metal, Color = GOLD })
    end

    -- 三级踏步, 每级都压在玻璃顶面上
    for i = 0, 2 do
        place(F, { Size = Vector3.new(28 - i * 4, 2, 5), CFrame = CFrame.new(SKY_POS + Vector3.new(0, baseY + 1 + i * 2, -6 + i * 5)), Material = Enum.Material.Marble, Color = MARBLE })
    end

    -- 可坐的王座: Seat 对齐坐面, Anchored, 不再只能看不能坐
    local seat = Instance.new("Seat")
    seat.Name = "ThroneSeat"
    seat.Anchored = true
    seat.Size = Vector3.new(14, 2, 12)
    seat.CFrame = tBase.CFrame + Vector3.new(0, 7, 0)
    seat.Material = Enum.Material.Marble
    seat.Color = MARBLE2
    seat.Parent = F

    -- 两侧火盆, 光挂物件不挂人
    for i = -1, 1, 2 do
        local bx = i * 20
        place(F, { Shape = Enum.PartType.Cylinder, Size = Vector3.new(5, 9, 9), CFrame = CFrame.new(SKY_POS + Vector3.new(bx, baseY + 4.5, -24)) * CFrame.Angles(0, 0, math.pi * 0.5), Material = Enum.Material.Metal, Color = GOLD })
        local flame = place(F, { Shape = Enum.PartType.Ball, Size = Vector3.new(5, 5, 5), CFrame = CFrame.new(SKY_POS + Vector3.new(bx, baseY + 11, -24)), Material = Enum.Material.Neon, Color = EMBER, Transparency = 0.25 })
        addLight(F, flame, EMBER, 60, 2)
    end

    -- 暖白 + 冷蓝双灯, 大理石不发灰
    local cap = place(F, { Size = Vector3.new(5, 5, 5), CFrame = CFrame.new(SKY_POS + Vector3.new(0, baseY + 58, 0)), Material = Enum.Material.Marble, Color = MARBLE })
    addLight(F, cap, Color3.fromRGB(255, 246, 226), 210, 2)
    addLight(F, tBase, GLASS, 170, 1)
    return seat
end

-- 神殿交互: 王座坐下提示
local function bindThrone(F)
    if not F then return end
    local seat = F:FindFirstChild("ThroneSeat")
    if not seat then return end
    seat:GetPropertyChangedSignal("Occupant"):Connect(function()
        if seat.Occupant then
            rowState.Text = "状态: 已坐上王座"
        end
    end)
end




























































































-- >>>>>>>>>> 第 12 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 13 段开始 <<<<<<<<<<
-- S O N I C | 作者: 李佳 (yuh5710t) | 第 13 段 / 24
-- 本段: 神殿物理方块拼装, 压低宝珠, 观景点, 近距检测注册
-- 接前段, 按顺序拼接执行, 本段不重复声明全局 local
local function finishTemple()
    local F = skyFolder
    if not F then return end
    addThrone(F)

    -- 王座背后的宝珠, 压低到 y=14, 不再悬在半空
    local orb = place(F, { Shape = Enum.PartType.Ball, Size = Vector3.new(8, 8, 8), CFrame = CFrame.new(SKY_POS + Vector3.new(0, FLOOR_Y + 14, -56)), Material = Enum.Material.Neon, Color = VOID, Transparency = 0.18 })
    addLight(F, orb, VOID, 42, 2)
    palaceOrb = orb

    -- 宝珠底座, 贴地, 让球不是飘着
    place(F, { Shape = Enum.PartType.Cylinder, Size = Vector3.new(3, 14, 14), CFrame = CFrame.new(SKY_POS + Vector3.new(0, FLOOR_Y + 1.5, -56)) * CFrame.Angles(0, 0, math.pi * 0.5), Material = Enum.Material.Metal, Color = GOLD })

    -- 引导地砖, 从落地点一路铺到宝珠, 全部贴地
    for i = 0, 11 do
        place(F, { Size = Vector3.new(4, 1, 6), CFrame = CFrame.new(SKY_POS + Vector3.new(0, FLOOR_Y + 0.5, 46 - i * 9)), Material = Enum.Material.Neon, Color = VOID, Transparency = 0.45 })
    end

    -- 拼装动画: 前后左右四面八方飞入, 玩家身上不生成任何东西
    flyIn(grabParts(F), 1.5)
    bindThrone(F)

    -- 靠近宝珠才出现传送门, 不是进场就摆好
    addWatcher("portal", function()
        if not palaceOrb then return nil end
        return palaceOrb.Position
    end, 24, function()
        if portalBuilt then return end
        portalBuilt = true
        activateOrb(palaceOrb)
        makeGate(skyFolder, CFrame.new(SKY_POS + Vector3.new(0, FLOOR_Y, -56)), VOID, "cave")
    end)
end

local oldBuildTemple = builders.temple
builders.temple = function()
    local F = oldBuildTemple()
    finishTemple()
    return F
end









































































































-- >>>>>>>>>> 第 13 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 14 段开始 <<<<<<<<<<
-- S O N I C | 作者: 李佳 (yuh5710t) | 第 14 段 / 24
-- 本段: 重做宝珠激活: 双环 16 块物理方块飞出 + 宝珠点亮
-- 接前段, 按顺序拼接执行, 本段不重复声明全局 local
function activateOrb(orb)
    if not orb or not skyFolder then return end
    local center = orb.CFrame
    local ring = {}

    -- 内环 8 块
    for i = 0, 7 do
        local a = (i / 8) * math.pi * 2
        local target = center + Vector3.new(math.cos(a) * 11, math.sin(a) * 11, 0)
        local p = place(skyFolder, { Size = Vector3.new(3, 3, 3), CFrame = center, Material = Enum.Material.Neon, Color = VOID, Transparency = 1 })
        table.insert(ring, { part = p, target = target, delay = i * 0.03 })
    end

    -- 外环 8 块, 反向错开, 比单环好看
    for i = 0, 7 do
        local a = (i / 8) * math.pi * 2 + 0.4
        local target = center + Vector3.new(math.cos(a) * 19, math.sin(a) * 19, 0)
        local p = place(skyFolder, { Size = Vector3.new(2, 2, 2), CFrame = center, Material = Enum.Material.Glass, Color = GLASS, Transparency = 1 })
        table.insert(ring, { part = p, target = target, delay = 0.15 + i * 0.03 })
    end

    for _, d in ipairs(ring) do
        TweenService:Create(d.part, TweenInfo.new(0.8, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
            CFrame = d.target,
            Transparency = 0.15,
        }):Play()
        task.wait(d.delay)
    end

    -- 宝珠本体从半透变亮, 不放粒子, 不堆玩家身上
    TweenService:Create(orb, TweenInfo.new(0.7, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
        Transparency = 0.02,
    }):Play()
    task.wait(0.85)

    -- 环块缓缓自转一圈后收掉, 不留残影
    task.spawn(function()
        task.wait(2.2)
        for _, d in ipairs(ring) do
            if d.part and d.part.Parent then
                TweenService:Create(d.part, TweenInfo.new(0.6), { Transparency = 1 }):Play()
            end
        end
        task.wait(0.7)
        for _, d in ipairs(ring) do
            if d.part and d.part.Parent then d.part:Destroy() end
        end
    end)
end
































































































-- >>>>>>>>>> 第 14 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 15 段开始 <<<<<<<<<<
-- S O N I C | 作者: 李佳 (yuh5710t) | 第 15 段 / 24
-- 本段: 重做传送门动画: 20块立柱+7块拱顶+3块门槛+6块符文逐块滑入
-- 接前段, 按顺序拼接执行, 本段不重复声明全局 local
local function buildGate(parent, baseCF, tint, destKey)
    if not parent then return end
    local G = Instance.new("Folder")
    G.Name = "SonicGate"
    G.Parent = parent
    gateFolder = G

    local blocks = {}
    -- 左右立柱各 5 块, 从地面往上叠, 不悬空
    for side = -1, 1, 2 do
        for i = 0, 4 do
            table.insert(blocks, place(G, {
                Size = Vector3.new(4, 4, 4),
                CFrame = baseCF + Vector3.new(side * 11, 2 + i * 4, 0),
                Material = Enum.Material.Metal,
                Color = GOLD,
            }))
        end
    end

    -- 拱顶 7 块沿半圆排开
    for i = 0, 6 do
        local a = math.pi * (i / 6)
        local x = math.cos(a) * 11
        local y = 22 + math.sin(a) * 9
        table.insert(blocks, place(G, {
            Size = Vector3.new(5, 4, 4),
            CFrame = (baseCF + Vector3.new(x, y, 0)) * CFrame.Angles(0, 0, a - math.pi * 0.5),
            Material = Enum.Material.Marble,
            Color = MARBLE,
        }))
    end

    -- 门槛 3 块贴地
    for i = -1, 1 do
        table.insert(blocks, place(G, {
            Size = Vector3.new(6, 2, 5),
            CFrame = baseCF + Vector3.new(i * 7, 1, 0),
            Material = Enum.Material.Metal,
            Color = GOLD,
        }))
    end

    -- 门楣符文 6 块, 拼完才亮
    for i = 0, 5 do
        table.insert(blocks, place(G, {
            Size = Vector3.new(2.5, 2.5, 2.5),
            CFrame = baseCF + Vector3.new(-10 + i * 4, 33, 0),
            Material = Enum.Material.Neon,
            Color = tint,
            Transparency = 0.2,
        }))
    end

    -- 门前引导地砖 8 块, 一路铺到脚下, 全部贴地
    for i = 0, 7 do
        table.insert(blocks, place(G, {
            Size = Vector3.new(5, 1, 5),
            CFrame = baseCF + Vector3.new(0, 0.5, 8 + i * 6),
            Material = Enum.Material.Neon,
            Color = tint,
            Transparency = 0.35,
        }))
    end

    -- 双层门面: 外层染色, 内层玻璃, 不是一整块大平板
    local outer = place(G, {
        Size = Vector3.new(18, 22, 2),
        CFrame = baseCF + Vector3.new(0, 12, -1),
        Material = Enum.Material.Neon,
        Color = tint,
        Transparency = 0.92,
        CanTouch = true,
    })
    local inner = place(G, {
        Size = Vector3.new(14, 18, 1),
        CFrame = baseCF + Vector3.new(0, 11, 1),
        Material = Enum.Material.Glass,
        Color = GLASS,
        Transparency = 0.8,
    })
    addLight(G, outer, tint, 36, 2)

    -- 逐块从上滑入, 这就是新的门动画
    dropIn(grabParts(G), 0.7)
    TweenService:Create(outer, TweenInfo.new(0.9, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), { Transparency = 0.42 }):Play()
    TweenService:Create(inner, TweenInfo.new(0.9), { Transparency = 0.32 }):Play()
    task.wait(0.95)

    return G, outer, inner
end






















































-- >>>>>>>>>> 第 15 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 16 段开始 <<<<<<<<<<
-- S O N I C | 作者: 李佳 (yuh5710t) | 第 16 段 / 24
-- 本段: 走过门才传送(距离检测+Touched双保险), 门面吸收变亮动画
-- 接前段, 按顺序拼接执行, 本段不重复声明全局 local
-- 把门和目的地绑起来: 走过门中心 6 格内就传
local function bindGate(G, outer, inner, destKey, baseCF)
    if not G or not outer then return end
    local center = baseCF.Position + Vector3.new(0, 10, 0)
    local key = "gate_" .. destKey

    addWatcher(key, function()
        if not outer or not outer.Parent then return nil end
        return center
    end, 6, function()
        if tick() - gateCooldown < 3 then return end
        gateCooldown = tick()

        -- 吸收动画: 门面先变亮, 再把人送走, 不瞬移不闪白
        TweenService:Create(outer, TweenInfo.new(0.35), { Transparency = 0.06 }):Play()
        TweenService:Create(inner, TweenInfo.new(0.35), { Transparency = 0.04 }):Play()
        task.wait(0.38)

        local info = PLACES[destKey]
        if info then
            local hrp = getHRP()
            if hrp then
                freezeChar(true)
                buildTrack(hrp.Position, info.pos)
                ensureBuilt(destKey)
                rideTrack(info.land, info.pos)
                freezeChar(false)
                finishTravel()
                DEST = destKey
                refreshUI()
                rowState.Text = "状态: 已抵达 " .. info.name
            end
        end

        TweenService:Create(outer, TweenInfo.new(0.6), { Transparency = 0.42 }):Play()
        TweenService:Create(inner, TweenInfo.new(0.6), { Transparency = 0.32 }):Play()
        task.wait(0.65)
    end)

    -- Touched 作为备份, 某些执行器 Heartbeat 不稳也能触发
    outer.Touched:Connect(function(hit)
        local char = player.Character
        if not char or not hit:IsDescendantOf(char) then return end
        if tick() - gateCooldown < 3 then return end
        local hrp = getHRP()
        if not hrp then return end
        if (hrp.Position - center).Magnitude <= 8 then
            local w = watchers["gate_" .. destKey]
            if w then w.fired = false end
        end
    end)
end

-- 包一层: 建门 + 绑定
function makeGate(parent, baseCF, tint, destKey)
    local G, outer, inner = buildGate(parent, baseCF, tint, destKey)
    bindGate(G, outer, inner, destKey, baseCF)
    return G
end






















































































-- >>>>>>>>>> 第 16 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 17 段开始 <<<<<<<<<<
-- S O N I C | 作者: 李佳 (yuh5710t) | 第 17 段 / 24
-- 本段: 神殿-矿洞-森林 三地环形连通, 统一路由与落地
-- 接前段, 按顺序拼接执行, 本段不重复声明全局 local
-- 三地连通表: 每地各有一扇通往下一地的门
local LINKS = {
    temple = { next = "cave", gateZ = -56, tint = VOID },
    cave = { next = "forest", gateZ = 88, tint = MINT },
    forest = { next = "temple", gateZ = 88, tint = GOLD },
}

local function gateCFFor(key)
    local info = PLACES[key]
    local link = LINKS[key]
    if not info or not link then return nil end
    return CFrame.new(info.pos + Vector3.new(0, 0, link.gateZ))
end

-- 靠近才出现传送门: 只注册一个距离检测, 门不会进场就摆在那
local function ensureLinkGate(key)
    local link = LINKS[key]
    if not link then return end
    if key == "temple" then return end
    local info = PLACES[key]
    local host = nil
    if key == "cave" then host = caveFolder end
    if key == "forest" then host = forestFolder end
    if not host or not info then return end
    if host:FindFirstChild("SonicGate") then return end
    local cf = gateCFFor(key)
    if not cf then return end
    local wkey = "link_" .. key
    if watchers[wkey] then return end
    local spot = info.pos + Vector3.new(0, 0, link.gateZ)
    addWatcher(wkey, function()
        return spot
    end, 30, function()
        if host:FindFirstChild("SonicGate") then return end
        makeGate(host, cf, link.tint, link.next)
    end)
end

-- 覆盖建场: 建完只注册检测器, 不提前摆门
local function wrapBuilder(key, fn)
    return function()
        local F = fn()
        if key ~= "temple" then ensureLinkGate(key) end
        return F
    end
end

-- 统一传送完成回调
local function onArrive(key)
    DEST = key
    refreshUI()
    ensureLinkGate(key)
    local info = PLACES[key]
    if info then
        rowState.Text = "状态: 已抵达 " .. info.name
    end
end
























































































-- >>>>>>>>>> 第 17 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 18 段开始 <<<<<<<<<<
-- S O N I C | 作者: 李佳 (yuh5710t) | 第 18 段 / 24
-- 本段: 矿洞改成圆形包裹的诡异基地: 球壳经纬线物理方块, 内壁灯带
-- 接前段, 按顺序拼接执行, 本段不重复声明全局 local
local function buildCave()
    local F = makeFolder("SonicCave")

    -- 地面: 暗色岩圆台, 全部贴地
    place(F, { Shape = Enum.PartType.Cylinder, Size = Vector3.new(8, 250, 250), CFrame = CFrame.new(CAVE_POS + Vector3.new(0, -4, 0)) * CFrame.Angles(0, 0, math.pi * 0.5), Material = Enum.Material.Rock, Color = DARKROCK })
    place(F, { Shape = Enum.PartType.Cylinder, Size = Vector3.new(3, 170, 170), CFrame = CFrame.new(CAVE_POS + Vector3.new(0, 1.5, 0)) * CFrame.Angles(0, 0, math.pi * 0.5), Material = Enum.Material.Slate, Color = SLATE })

    -- 球形包裹: 8 条经线 x 5 个纬度 = 40 块, 半径 138, 离玩家很远
    local R = 138
    for ring = 1, 5 do
        local phi = (ring / 6) * math.pi
        local rr = math.sin(phi) * R
        local yy = math.cos(phi) * R * 0.72
        for k = 0, 7 do
            local a = (k / 8) * math.pi * 2
            local x = math.cos(a) * rr
            local z = math.sin(a) * rr
            place(F, {
                Size = Vector3.new(30, 26, 12),
                CFrame = CFrame.new(CAVE_POS + Vector3.new(x, yy + 30, z)) * CFrame.Angles(0, -a, math.rad(90 - math.deg(phi))),
                Material = Enum.Material.Slate,
                Color = (ring % 2 == 0) and SLATE or Color3.fromRGB(58, 66, 92),
            })
        end
    end

    -- 球壳顶部收口 8 块
    for k = 0, 7 do
        local a = (k / 8) * math.pi * 2
        place(F, {
            Size = Vector3.new(22, 16, 22),
            CFrame = CFrame.new(CAVE_POS + Vector3.new(math.cos(a) * 36, 122, math.sin(a) * 36)) * CFrame.Angles(0, -a, math.rad(20)),
            Material = Enum.Material.Slate,
            Color = DARKROCK,
        })
    end

    -- 内壁青光灯带, 16 块贴壁小方块, 不照玩家脸
    for k = 0, 15 do
        local a = (k / 16) * math.pi * 2
        place(F, {
            Size = Vector3.new(6, 2, 6),
            CFrame = CFrame.new(CAVE_POS + Vector3.new(math.cos(a) * 128, 20, math.sin(a) * 128)) * CFrame.Angles(0, -a, 0),
            Material = Enum.Material.Neon,
            Color = CYAN,
            Transparency = 0.35,
        })
    end

    attach(F)
    caveFolder = F
    return F
end




























































































-- >>>>>>>>>> 第 18 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 19 段开始 <<<<<<<<<<
-- S O N I C | 作者: 李佳 (yuh5710t) | 第 19 段 / 24
-- 本段: 矿洞祭坛四层+双锥核心, 激活祭坛交互, 12块物理方块升起
-- 接前段, 按顺序拼接执行, 本段不重复声明全局 local
local function finishCave()
    local F = caveFolder
    if not F then return end

    -- 环形走廊, 24 块贴地石板, 围一圈能走
    for i = 0, 23 do
        local a = (i / 24) * math.pi * 2
        place(F, {
            Size = Vector3.new(10, 1, 16),
            CFrame = CFrame.new(CAVE_POS + Vector3.new(math.cos(a) * 92, CAVE_Y, math.sin(a) * 92)) * CFrame.Angles(0, -a, 0),
            Material = Enum.Material.Slate,
            Color = Color3.fromRGB(84, 92, 122),
        })
    end

    -- 祭坛: 4 层递减圆台, 每层压实在地面上
    for i = 0, 3 do
        local r = 38 - i * 8
        place(F, {
            Shape = Enum.PartType.Cylinder,
            Size = Vector3.new(3, r * 2, r * 2),
            CFrame = CFrame.new(CAVE_POS + Vector3.new(0, CAVE_Y + 1.5 + i * 3, 0)) * CFrame.Angles(0, 0, math.pi * 0.5),
            Material = Enum.Material.Slate,
            Color = Color3.fromRGB(104, 116, 150),
        })
    end

    -- 双锥发光核心, 落在第四层台面上
    local coreA = place(F, { Size = Vector3.new(9, 9, 9), CFrame = CFrame.new(CAVE_POS + Vector3.new(0, CAVE_Y + 18, 0)) * CFrame.Angles(0, math.rad(45), math.rad(45)), Material = Enum.Material.Neon, Color = CYAN, Transparency = 0.22 })
    local coreB = place(F, { Size = Vector3.new(7, 7, 7), CFrame = CFrame.new(CAVE_POS + Vector3.new(0, CAVE_Y + 18, 0)) * CFrame.Angles(math.rad(45), 0, 0), Material = Enum.Material.Glass, Color = GLASS, Transparency = 0.3 })
    addLight(F, coreA, CYAN, 95, 2)

    -- 符文圈 16 块贴地小方块
    for i = 0, 15 do
        local a = (i / 16) * math.pi * 2
        place(F, {
            Size = Vector3.new(5, 1, 5),
            CFrame = CFrame.new(CAVE_POS + Vector3.new(math.cos(a) * 56, CAVE_Y + 0.5, math.sin(a) * 56)) * CFrame.Angles(0, -a, 0),
            Material = Enum.Material.Neon,
            Color = Color3.fromRGB(84, 168, 255),
            Transparency = 0.3,
        })
    end

    -- 可互动: 靠近祭坛出提示, 触发 12 块物理方块升起
    local promptHost = place(F, { Size = Vector3.new(6, 2, 6), CFrame = CFrame.new(CAVE_POS + Vector3.new(0, CAVE_Y + 12, 0)), Material = Enum.Material.Neon, Color = CYAN, Transparency = 0.5 })
    local prompt = Instance.new("ProximityPrompt")
    prompt.ActionText = "激活祭坛"
    prompt.ObjectText = "诡异基地核心"
    prompt.HoldDuration = 0
    prompt.MaxActivationDistance = 16
    prompt.Parent = promptHost
    prompt.Triggered:Connect(function()
        prompt.Enabled = false
        for i = 0, 11 do
            local a = (i / 12) * math.pi * 2
            local b = place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CAVE_POS + Vector3.new(math.cos(a) * 46, CAVE_Y, math.sin(a) * 46)), Material = Enum.Material.Neon, Color = CYAN, Transparency = 1 })
            TweenService:Create(b, TweenInfo.new(0.7, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                CFrame = b.CFrame + Vector3.new(0, 14, 0),
                Transparency = 0.15,
            }):Play()
            task.wait(0.05)
        end
        rowState.Text = "状态: 祭坛已激活"
        task.wait(2)
        prompt.Enabled = true
    end)
    return coreA, coreB
end












































































-- >>>>>>>>>> 第 19 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 20 段开始 <<<<<<<<<<
-- S O N I C | 作者: 李佳 (yuh5710t) | 第 20 段 / 24
-- 本段: SONIC 贴内壁不悬空, 贴地矮晶, 漂亮返回拱门
-- 接前段, 按顺序拼接执行, 本段不重复声明全局 local
local function makeLetter(parent, letter, base, color)
    local blocks = {
        S = {{0,2},{0,1},{1,1},{1,0},{0,0}},
        O = {{0,2},{1,2},{1,1},{1,0},{0,0},{0,1}},
        N = {{0,2},{0,0},{1,1},{2,2},{2,0}},
        I = {{1,2},{1,1},{1,0}},
        C = {{1,2},{0,2},{0,1},{0,0},{1,0}},
    }
    if not blocks[letter] then return end
    for _, b in ipairs(blocks[letter]) do
        place(parent, {
            Size = Vector3.new(4, 4, 4),
            CFrame = CFrame.new(base + Vector3.new(b[1] * 5.5, b[2] * 5.5, 0)),
            Material = Enum.Material.Neon,
            Color = color,
            Transparency = 0.12,
        })
    end
end

local function caveDetails()
    local F = caveFolder
    if not F then return end
    -- SONIC 贴到后方内壁, 不再飘在半空
    local tp = CAVE_POS + Vector3.new(-30, CAVE_Y + 18, -110)
    makeLetter(F, "S", tp + Vector3.new(0, 0, 0), CYAN)
    makeLetter(F, "O", tp + Vector3.new(19, 0, 0), CYAN)
    makeLetter(F, "N", tp + Vector3.new(38, 0, 0), CYAN)
    makeLetter(F, "I", tp + Vector3.new(58, 0, 0), CYAN)
    makeLetter(F, "C", tp + Vector3.new(72, 0, 0), CYAN)

    -- 矮水晶贴地, 不是竖条栅栏
    for i = 0, 7 do
        local a = (i / 8) * math.pi * 2
        place(F, {
            Size = Vector3.new(3, 10 + (i % 3) * 4, 3),
            CFrame = CFrame.new(CAVE_POS + Vector3.new(math.cos(a) * 70, CAVE_Y + 5, math.sin(a) * 70)) * CFrame.Angles(math.rad(6), a, math.rad(-6)),
            Material = Enum.Material.Glass,
            Color = GLASS,
            Transparency = 0.32,
        })
    end

    -- 错落岩柱 8 组, 根部压在地面上
    for g = 0, 7 do
        local a = (g / 8) * math.pi * 2
        for j = 0, 2 do
            local r = 104 + j * 9
            local h = 16 + j * 8 + (g % 3) * 5
            place(F, {
                Size = Vector3.new(14, h, 9),
                CFrame = CFrame.new(CAVE_POS + Vector3.new(math.cos(a) * r, CAVE_Y + h * 0.5, math.sin(a) * r)) * CFrame.Angles(math.rad(5), -a, math.rad(-4)),
                Material = Enum.Material.Slate,
                Color = SLATE,
            })
        end
    end
end

local rawBuildCave = buildCave
builders.cave = function()
    local F = rawBuildCave()
    finishCave()
    caveDetails()
    flyIn(grabParts(F), 1.4)
    ensureLinkGate("cave")
    return F
end













































































-- >>>>>>>>>> 第 20 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 21 段开始 <<<<<<<<<<
-- S O N I C | 作者: 李佳 (yuh5710t) | 第 21 段 / 24
-- 本段: 森林秘境地形: 草地圆盘, 16棵树(干/冠/根全贴地), 岩石, 石板小径
-- 接前段, 按顺序拼接执行, 本段不重复声明全局 local
local function buildForest()
    local F = makeFolder("SonicForest")

    -- 草地圆盘, 厚 8, 顶面就是 FOREST_Y, 后面全部对齐它
    place(F, { Shape = Enum.PartType.Cylinder, Size = Vector3.new(8, 260, 260), CFrame = CFrame.new(FOREST_POS + Vector3.new(0, -4, 0)) * CFrame.Angles(0, 0, math.pi * 0.5), Material = Enum.Material.Grass, Color = MOSS })
    place(F, { Shape = Enum.PartType.Cylinder, Size = Vector3.new(2, 200, 200), CFrame = CFrame.new(FOREST_POS + Vector3.new(0, 1, 0)) * CFrame.Angles(0, 0, math.pi * 0.5), Material = Enum.Material.Grass, Color = Color3.fromRGB(72, 126, 78) })

    -- 石板小径, 从落地一路铺到篝火, 全部贴地
    for i = 0, 13 do
        place(F, {
            Size = Vector3.new(7, 1, 7),
            CFrame = CFrame.new(FOREST_POS + Vector3.new(0, FOREST_Y + 0.5, 48 - i * 8)),
            Material = Enum.Material.Cobblestone,
            Color = Color3.fromRGB(138, 138, 130),
        })
    end

    -- 16 棵树, 每棵: 树根, 树干, 两层树冠, 全部从地面长出来
    for i = 0, 15 do
        local a = (i / 16) * math.pi * 2
        local r = 88 + (i % 3) * 12
        local x = math.cos(a) * r
        local z = math.sin(a) * r
        local h = 18 + (i % 4) * 4
        place(F, { Size = Vector3.new(12, 2, 12), CFrame = CFrame.new(FOREST_POS + Vector3.new(x, FOREST_Y + 1, z)), Material = Enum.Material.Rock, Color = Color3.fromRGB(88, 84, 72) })
        place(F, { Size = Vector3.new(5, h, 5), CFrame = CFrame.new(FOREST_POS + Vector3.new(x, FOREST_Y + h * 0.5, z)), Material = Enum.Material.Wood, Color = BARK })
        place(F, { Size = Vector3.new(18, 10, 18), CFrame = CFrame.new(FOREST_POS + Vector3.new(x, FOREST_Y + h + 4, z)), Material = Enum.Material.Grass, Color = Color3.fromRGB(46, 96, 54) })
        place(F, { Size = Vector3.new(12, 8, 12), CFrame = CFrame.new(FOREST_POS + Vector3.new(x, FOREST_Y + h + 11, z)), Material = Enum.Material.Grass, Color = Color3.fromRGB(58, 112, 62) })
    end

    -- 散落岩石 12 块, 半埋进地面
    for i = 0, 11 do
        local a = (i / 12) * math.pi * 2
        local r = 60 + (i % 4) * 8
        place(F, {
            Size = Vector3.new(8, 5, 7),
            CFrame = CFrame.new(FOREST_POS + Vector3.new(math.cos(a) * r, FOREST_Y + 1.5, math.sin(a) * r)) * CFrame.Angles(math.rad(8), a, math.rad(-6)),
            Material = Enum.Material.Rock,
            Color = Color3.fromRGB(104, 108, 102),
        })
    end

    attach(F)
    forestFolder = F
    return F
end



































































































-- >>>>>>>>>> 第 21 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 22 段开始 <<<<<<<<<<
-- S O N I C | 作者: 李佳 (yuh5710t) | 第 22 段 / 24
-- 本段: 篝火(石圈/交叉木柴/火焰/暖光), 睡袋, 简易帐篷, 木架, 萤火虫
-- 接前段, 按顺序拼接执行, 本段不重复声明全局 local
local function forestCamp()
    local F = forestFolder
    if not F then return end
    local cy = FOREST_Y

    -- 篝火石圈 10 块, 贴地围一圈
    for i = 0, 9 do
        local a = (i / 10) * math.pi * 2
        place(F, {
            Size = Vector3.new(5, 4, 5),
            CFrame = CFrame.new(FOREST_POS + Vector3.new(math.cos(a) * 9, cy + 2, math.sin(a) * 9)) * CFrame.Angles(0, -a, 0),
            Material = Enum.Material.Rock,
            Color = Color3.fromRGB(96, 96, 92),
        })
    end

    -- 交叉木柴 6 根, 全部压在石圈里
    for i = 0, 5 do
        local a = (i / 6) * math.pi
        place(F, {
            Size = Vector3.new(3, 3, 15),
            CFrame = CFrame.new(FOREST_POS + Vector3.new(0, cy + 3, 0)) * CFrame.Angles(0, a, math.rad(12)),
            Material = Enum.Material.Wood,
            Color = BARK,
        })
    end

    -- 火焰用 5 块物理方块叠成, 不是粒子, 不堆身上
    local flames = {}
    for i = 0, 4 do
        local f = place(F, {
            Size = Vector3.new(6 - i, 5, 6 - i),
            CFrame = CFrame.new(FOREST_POS + Vector3.new(0, cy + 6 + i * 3, 0)) * CFrame.Angles(0, math.rad(i * 22), 0),
            Material = Enum.Material.Neon,
            Color = i < 2 and EMBER or Color3.fromRGB(255, 214, 90),
            Transparency = 0.18,
        })
        table.insert(flames, f)
    end
    addLight(F, flames[1], EMBER, 90, 3)

    -- 篝火旁边睡觉那套: 睡袋 + 简易帐篷 + 晾衣木架, 名字记不住就都给
    local bed = place(F, { Size = Vector3.new(9, 2, 20), CFrame = CFrame.new(FOREST_POS + Vector3.new(-20, cy + 1, 6)) * CFrame.Angles(0, math.rad(18), 0), Material = Enum.Material.Fabric, Color = Color3.fromRGB(70, 96, 140) })
    place(F, { Size = Vector3.new(9, 3, 6), CFrame = bed.CFrame + Vector3.new(0, 2, -7), Material = Enum.Material.Fabric, Color = Color3.fromRGB(92, 116, 158) })
    place(F, { Size = Vector3.new(3, 2, 20), CFrame = bed.CFrame + Vector3.new(-6, 0, 0), Material = Enum.Material.Wood, Color = BARK })
    place(F, { Size = Vector3.new(3, 2, 20), CFrame = bed.CFrame + Vector3.new(6, 0, 0), Material = Enum.Material.Wood, Color = BARK })

    -- 简易帐篷: 两块斜板 + 门帘 + 四角地钉, 根部贴地
    local tent = FOREST_POS + Vector3.new(22, cy, 8)
    place(F, { Size = Vector3.new(18, 2, 22), CFrame = CFrame.new(tent + Vector3.new(0, 1, 0)), Material = Enum.Material.Fabric, Color = Color3.fromRGB(96, 78, 62) })
    place(F, { Size = Vector3.new(18, 14, 2), CFrame = CFrame.new(tent + Vector3.new(0, 7, -10)) * CFrame.Angles(math.rad(-32), 0, 0), Material = Enum.Material.Fabric, Color = Color3.fromRGB(120, 98, 76) })
    place(F, { Size = Vector3.new(18, 14, 2), CFrame = CFrame.new(tent + Vector3.new(0, 7, 10)) * CFrame.Angles(math.rad(32), 0, 0), Material = Enum.Material.Fabric, Color = Color3.fromRGB(120, 98, 76) })
    place(F, { Size = Vector3.new(10, 12, 2), CFrame = CFrame.new(tent + Vector3.new(0, 6, 11)), Material = Enum.Material.Fabric, Color = Color3.fromRGB(72, 60, 48) })
    for i = -1, 1, 2 do
        for j = -1, 1, 2 do
            place(F, { Size = Vector3.new(2, 3, 2), CFrame = CFrame.new(tent + Vector3.new(i * 10, 1.5, j * 12)), Material = Enum.Material.Wood, Color = BARK })
        end
    end

    -- 晾衣木架
    place(F, { Size = Vector3.new(3, 14, 3), CFrame = CFrame.new(FOREST_POS + Vector3.new(-34, cy + 7, -10)), Material = Enum.Material.Wood, Color = BARK })
    place(F, { Size = Vector3.new(3, 14, 3), CFrame = CFrame.new(FOREST_POS + Vector3.new(-20, cy + 7, -10)), Material = Enum.Material.Wood, Color = BARK })
    place(F, { Size = Vector3.new(18, 2, 2), CFrame = CFrame.new(FOREST_POS + Vector3.new(-27, cy + 14, -10)), Material = Enum.Material.Wood, Color = BARK })

    -- 萤火虫: 18 个小方块, 离玩家很远, 缓慢上下飘, 不堆胸口
    for i = 0, 17 do
        local a = (i / 18) * math.pi * 2
        local r = 40 + (i % 5) * 12
        local f = place(F, {
            Size = Vector3.new(1.5, 1.5, 1.5),
            CFrame = CFrame.new(FOREST_POS + Vector3.new(math.cos(a) * r, cy + 8 + (i % 4) * 3, math.sin(a) * r)),
            Material = Enum.Material.Neon,
            Color = Color3.fromRGB(210, 255, 140),
            Transparency = 0.25,
        })
        task.spawn(function()
            local base = f.CFrame
            while f and f.Parent do
                TweenService:Create(f, TweenInfo.new(1.6 + (i % 3) * 0.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {
                    CFrame = base + Vector3.new(0, 4, 0),
                }):Play()
                task.wait(3.2)
            end
        end)
    end
    return flames
end


























































-- >>>>>>>>>> 第 22 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 23 段开始 <<<<<<<<<<
-- S O N I C | 作者: 李佳 (yuh5710t) | 第 23 段 / 24
-- 本段: 篝火可点燃/熄灭, 森林与神殿连通的门, 森林建场拼装
-- 接前段, 按顺序拼接执行, 本段不重复声明全局 local
local function forestInteract()
    local F = forestFolder
    if not F then return end
    local host = place(F, { Size = Vector3.new(6, 2, 6), CFrame = CFrame.new(FOREST_POS + Vector3.new(0, FOREST_Y + 1, 0)), Material = Enum.Material.Neon, Color = EMBER, Transparency = 0.55 })
    local prompt = Instance.new("ProximityPrompt")
    prompt.ActionText = "拨弄篝火"
    prompt.ObjectText = "营地篝火"
    prompt.HoldDuration = 0
    prompt.MaxActivationDistance = 14
    prompt.Parent = host

    local lit = true
    prompt.Triggered:Connect(function()
        lit = not lit
        for _, p in ipairs(F:GetDescendants()) do
            if p:IsA("BasePart") and p.Material == Enum.Material.Neon and (p.Color == EMBER or p.Color == Color3.fromRGB(255, 214, 90)) then
                TweenService:Create(p, TweenInfo.new(0.5), {
                    Transparency = lit and 0.18 or 0.85,
                }):Play()
            end
        end
        rowState.Text = lit and "状态: 篝火已点燃" or "状态: 篝火已熄灭"
    end)
end

local rawBuildForest = buildForest
builders.forest = function()
    local F = rawBuildForest()
    forestCamp()
    forestInteract()
    flyIn(grabParts(F), 1.4)
    ensureLinkGate("forest")
    return F
end

-- 三地环形连通: 神殿 -> 矿洞 -> 森林 -> 神殿
local rawTemple = builders.temple
local rawCave = builders.cave
builders.temple = wrapBuilder("temple", rawTemple)
builders.cave = wrapBuilder("cave", rawCave)
builders.forest = wrapBuilder("forest", builders.forest)

-- 神殿那扇门单独由靠近宝珠触发, 这里补上矿洞/森林的出口
local function afterArrive(key)
    onArrive(key)
    if key ~= "temple" then ensureLinkGate(key) end
end


































































































-- >>>>>>>>>> 第 23 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 24 段开始 <<<<<<<<<<
-- S O N I C | 作者: 李佳 (yuh5710t) | 第 24 段 / 24
-- 本段: 收起动画(门先收/场景散开/回传原位), 全局事件绑定, 收尾
-- 接前段, 按顺序拼接执行, 本段不重复声明全局 local
-- 收起动画: 门先收, 三地场景依次四面八方散开, 散完才把人送回原位
local function collapseAll()
    local groups = { gateFolder, skyFolder, caveFolder, forestFolder }
    for _, f in ipairs(groups) do
        if f then
            local parts = grabParts(f)
            for i, d in ipairs(parts) do
                local off = Vector3.new(math.random(-260, 260), math.random(-120, 260), math.random(-260, 260))
                TweenService:Create(d.part, TweenInfo.new(1.0, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {
                    CFrame = d.target + off,
                    Transparency = 1,
                }):Play()
                if i % 4 == 0 then task.wait(0.008) end
            end
            task.wait(0.35)
        end
    end
    task.wait(0.7)
    destroyAll()
end

-- 回传: 看完整段收起动画, 最后才落地回原位
local function returnHome()
    if busy then return end
    busy = true
    local hrp = getHRP()
    if hrp then freezeChar(true) end
    rowState.Text = "状态: 收起中"
    collapseAll()
    if hrp and savedCF then
        hrp.CFrame = savedCF
    end
    finishTravel()
    inside = false
    checked = false
    checkBtn.Text = "[ ] 点我打勾"
    checkBtn.BackgroundColor3 = Color3.fromRGB(42, 46, 64)
    rowState.Text = "状态: 已回到原位"
    openWindow()
    busy = false
end

-- 悬浮球长按/第二功能: 在里面时点球 = 收起回传
ball.Activated:Connect(function()
    if moved then return end
    if inside then
        returnHome()
    else
        openWindow()
    end
end)

-- 窗口里补一个回传按钮, 不用非得关窗口找悬浮球
local homeBtn = Instance.new("TextButton")
homeBtn.Name = "Home"
homeBtn.Size = UDim2.fromOffset(150, 30)
homeBtn.Position = UDim2.new(0, 176, 0, 196)
homeBtn.BackgroundColor3 = Color3.fromRGB(60, 64, 88)
homeBtn.Text = "收起 / 回原位"
homeBtn.TextColor3 = WHITE
homeBtn.Font = Enum.Font.Gotham
homeBtn.TextSize = 12
homeBtn.Parent = win

local hbCorner = Instance.new("UICorner")
hbCorner.CornerRadius = UDim.new(0.3, 0)
hbCorner.Parent = homeBtn

homeBtn.Activated:Connect(function()
    if inside then returnHome() end
end)

-- 启动提示, 只打印一行, 不弹窗不拦执行
print("S O N I C | 作者 李佳 (yuh5710t) | 24 段已载入")

refreshUI()
openWindow()




































































-- >>>>>>>>>> 第 24 段结束 / 全部完成 <<<<<<<<<<
