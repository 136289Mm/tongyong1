-- >>>>>>>>>> 第 1 段开始 <<<<<<<<<<
-- S O N I C | 作者: 李佳 (yuh5710t) | 第 1 段 / 24
-- 本段: 基础变量, 坐标, 颜色, 状态, UI 函数表, 通用零件与动画工具
-- 全局 local 只在本段声明一次, 第 2-24 段按顺序拼接, 不要重复写 local
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local player = Players.LocalPlayer
local pg = player:WaitForChild("PlayerGui")
local Camera = workspace.CurrentCamera

local SKY_POS = Vector3.new(0, 600, 0)
local VIEW_POS = Vector3.new(0, 620, 200)
local LAND_POS = Vector3.new(0, 606, 52)
local CAVE_POS = Vector3.new(0, 1500, 0)
local FOREST_POS = Vector3.new(0, 2400, 0)
local CAVE_LAND = Vector3.new(0, 1506, 44)
local FOREST_LAND = Vector3.new(0, 2406, 52)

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
local gateCooldown = 0
local gateAnchors = {}

-- UI 函数表: 第 2 段就地绑定点击, 后面的实现往表里填, 断了也不会点不动
local UI = {
    win = nil,
    open = nil,
    close = nil,
    travel = nil,
    refresh = nil,
    returnHome = nil,
}

local PLACES = {
    temple = { name = "天空神殿", pos = SKY_POS, land = LAND_POS, tint = GOLD },
    cave = { name = "诡异祭坛基地", pos = CAVE_POS, land = CAVE_LAND, tint = CYAN },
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
        task.wait(0.01)
    end
    task.wait(dur + 0.1)
end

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
        task.wait(0.03)
    end
    task.wait(dur + 0.1)
end

-- 贴地校验: 调用点一律是 B + Vector3.new(0, 偏移, 0)
-- 所以这里返回相对偏移本身, 不能再加地面绝对高度, 否则整片场景会被抬高
local function groundY(base, offset)
    return offset
end
-- >>>>>>>>>> 第 1 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 2 段开始 <<<<<<<<<<
-- S O N I C | 作者: 李佳 (yuh5710t) | 第 2 段 / 24
-- 本段: 圆形悬浮球, 作者署名, 防抖拖拽, 点击绑定就地完成(不再放最后一段)
-- 关键修复: 三种点击信号全连 + 去重, 手机执行器点一下必定开菜单
local old = pg:FindFirstChild("SonicBallGui")
if old then old:Destroy() end
local gui = Instance.new("ScreenGui")
gui.Name = "SonicBallGui"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.Parent = pg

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

-- 打开/关闭只查 UI 表, 窗口还没建好也不报错
UI.open = function()
    if UI.win then UI.win.Visible = true end
    if UI.refresh then pcall(UI.refresh) end
    ball.Visible = false
end
UI.close = function()
    if UI.win then UI.win.Visible = false end
    ball.Visible = true
end

-- 点击去重: 三种信号可能同时来, 0.35 秒内只算一次
local lastTap = 0
local function onBallTap()
    -- 不再用 moved 吞点击: 手机按下时轻微抖动很常见, 会把点击误判成拖拽
    local now = tick()
    if now - lastTap < 0.35 then return end
    lastTap = now
    if inside and UI.returnHome then
        UI.returnHome()
    else
        UI.open()
    end
end

-- 三连: MouseButton1Click 手机最稳, TouchTap 触摸兜底, Activated 桌面端
local okClick = pcall(function()
    ball.MouseButton1Click:Connect(onBallTap)
end)
local okTouch = pcall(function()
    ball.TouchTap:Connect(onBallTap)
end)
local okAct = pcall(function()
    ball.Activated:Connect(onBallTap)
end)
if not okClick and not okTouch and not okAct then
    -- 极老执行器: 退到 InputEnded 手动判定一次按下抬起
    ball.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            onBallTap()
        end
    end)
end
-- >>>>>>>>>> 第 2 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 3 段开始 <<<<<<<<<<
-- S O N I C | 作者: 李佳 (yuh5710t) | 第 3 段 / 24
-- 本段: 屏幕正中正方形窗口 420x420, 拖拽防抖, 最小化/放大/删除三键
local win = Instance.new("Frame")
win.Name = "SonicWin"
win.Size = UDim2.fromOffset(440, 440)
win.AnchorPoint = Vector2.new(0.5, 0.5)
win.Position = UDim2.new(0.5, 0, 0.5, 0)
win.BackgroundColor3 = Color3.fromRGB(18, 20, 32)
win.BorderSizePixel = 0
win.Visible = false
win.Parent = gui
UI.win = win

local winCorner = Instance.new("UICorner")
winCorner.CornerRadius = UDim.new(0.04, 0)
winCorner.Parent = win

local winStroke = Instance.new("UIStroke")
winStroke.Thickness = 2
winStroke.Color = MINT
winStroke.Transparency = 0.35
winStroke.Parent = win

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -110, 0, 34)
title.Position = UDim2.new(0, 12, 0, 6)
title.BackgroundTransparency = 1
title.Text = "S O N I C  |  李佳 (yuh5710t)"
title.TextColor3 = WHITE
title.TextSize = 14
title.Font = Enum.Font.GothamBold
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = win

local function makeTopBtn(name, x, txt, col)
    local b = Instance.new("TextButton")
    b.Name = name
    b.Size = UDim2.fromOffset(28, 28)
    b.Position = UDim2.new(1, x, 0, 7)
    b.BackgroundColor3 = col
    b.Text = txt
    b.TextColor3 = WHITE
    b.TextSize = 14
    b.Font = Enum.Font.GothamBold
    b.Parent = win
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0.3, 0)
    c.Parent = b
    return b
end

local btnMin = makeTopBtn("Min", -96, "-", Color3.fromRGB(70, 80, 120))
local btnMax = makeTopBtn("Max", -64, "+", Color3.fromRGB(70, 110, 90))
local btnDel = makeTopBtn("Del", -32, "x", Color3.fromRGB(150, 60, 70))

-- 窗口拖拽, 阈值 3, 点按钮不会把窗口拖跑
local wDrag, wInput, wStart, wPos = false, nil, nil, nil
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
-- 本段: 左边 150x150 正方形预览, 右边文字, 点一下打勾, 再点传送
local preview = Instance.new("Frame")
preview.Name = "Preview"
preview.Size = UDim2.fromOffset(150, 150)
preview.Position = UDim2.new(0, 18, 0, 52)
preview.BackgroundColor3 = Color3.fromRGB(38, 44, 68)
preview.BorderSizePixel = 0
preview.Parent = win

local pvCorner = Instance.new("UICorner")
pvCorner.CornerRadius = UDim.new(0.06, 0)
pvCorner.Parent = preview

local pvStroke = Instance.new("UIStroke")
pvStroke.Thickness = 2
pvStroke.Color = GOLD
pvStroke.Transparency = 0.4
pvStroke.Parent = preview

local pvIcon = Instance.new("TextLabel")
pvIcon.Size = UDim2.new(1, 0, 1, 0)
pvIcon.BackgroundTransparency = 1
pvIcon.Text = "S\nO\nN\nI\nC"
pvIcon.TextColor3 = GOLD
pvIcon.TextSize = 18
pvIcon.Font = Enum.Font.GothamBold
pvIcon.Parent = preview

local rightText = Instance.new("TextLabel")
rightText.Name = "Desc"
rightText.Size = UDim2.new(1, -190, 0, 150)
rightText.Position = UDim2.new(0, 180, 0, 52)
rightText.BackgroundTransparency = 1
rightText.Text = "天空神殿 / 诡异祭坛 / 森林秘境\n三地连通\n先打勾, 再点传送"
rightText.TextColor3 = WHITE
rightText.TextSize = 13
rightText.Font = Enum.Font.Gotham
rightText.TextWrapped = true
rightText.TextXAlignment = Enum.TextXAlignment.Left
rightText.TextYAlignment = Enum.TextYAlignment.Top
rightText.Parent = win

local checkBtn = Instance.new("TextButton")
checkBtn.Name = "Check"
checkBtn.Size = UDim2.new(1, -36, 0, 40)
checkBtn.Position = UDim2.new(0, 18, 0, 218)
checkBtn.BackgroundColor3 = Color3.fromRGB(42, 46, 64)
checkBtn.Text = "[ ] 点我打勾"
checkBtn.TextColor3 = WHITE
checkBtn.TextSize = 14
checkBtn.Font = Enum.Font.GothamBold
checkBtn.Parent = win

local ckCorner = Instance.new("UICorner")
ckCorner.CornerRadius = UDim.new(0.16, 0)
ckCorner.Parent = checkBtn

local goBtn = Instance.new("TextButton")
goBtn.Name = "Go"
goBtn.Size = UDim2.new(1, -36, 0, 46)
goBtn.Position = UDim2.new(0, 18, 0, 268)
goBtn.BackgroundColor3 = Color3.fromRGB(50, 120, 190)
goBtn.Text = "传 送"
goBtn.TextColor3 = WHITE
goBtn.TextSize = 16
goBtn.Font = Enum.Font.GothamBold
goBtn.Parent = win

local goCorner = Instance.new("UICorner")
goCorner.CornerRadius = UDim.new(0.16, 0)
goCorner.Parent = goBtn

local rowState = Instance.new("TextLabel")
rowState.Name = "State"
rowState.Size = UDim2.new(1, -36, 0, 24)
rowState.Position = UDim2.new(0, 18, 0, 322)
rowState.BackgroundTransparency = 1
rowState.Text = "状态: 待命"
rowState.TextColor3 = MINT
rowState.TextSize = 12
rowState.Font = Enum.Font.Gotham
rowState.Parent = win
-- >>>>>>>>>> 第 4 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 5 段开始 <<<<<<<<<<
-- S O N I C | 作者: 李佳 (yuh5710t) | 第 5 段 / 24
-- 本段: 三键逻辑, 打勾/传送前置校验, refreshUI, 就地绑定(不依赖后面段)
local function setPreviewTint()
    local p = PLACES[DEST]
    if not p then return end
    pvStroke.Color = p.tint
    pvIcon.TextColor3 = p.tint
    rightText.Text = p.name .. "\n三地连通\n先打勾, 再点传送"
end

UI.refresh = function()
    setPreviewTint()
    if UI.win then
        if enlarged then
            UI.win.Size = UDim2.fromOffset(540, 540)
        else
            UI.win.Size = UDim2.fromOffset(440, 440)
        end
    end
end

local function tap(btn, fn)
    -- 三连信号可能同时触发, 每个按钮独立去重, 否则打勾会被连翻两次等于没点
    local last = 0
    local function guarded()
        local now = tick()
        if now - last < 0.35 then return end
        last = now
        fn()
    end
    pcall(function() btn.MouseButton1Click:Connect(guarded) end)
    pcall(function() btn.TouchTap:Connect(guarded) end)
    pcall(function() btn.Activated:Connect(guarded) end)
end

tap(btnMin, function()
    UI.close()
end)
tap(btnMax, function()
    enlarged = not enlarged
    UI.refresh()
end)
tap(btnDel, function()
    if gui then gui:Destroy() end
end)

tap(checkBtn, function()
    checked = not checked
    if checked then
        checkBtn.Text = "[v] 已打勾"
        checkBtn.BackgroundColor3 = Color3.fromRGB(40, 120, 80)
        rowState.Text = "状态: 已确认, 可传送"
    else
        checkBtn.Text = "[ ] 点我打勾"
        checkBtn.BackgroundColor3 = Color3.fromRGB(42, 46, 64)
        rowState.Text = "状态: 待命"
    end
end)

tap(goBtn, function()
    if not checked then
        rowState.Text = "状态: 先点上面打勾"
        return
    end
    if busy then
        rowState.Text = "状态: 正在传送中"
        return
    end
    if UI.travel then
        rowState.Text = "状态: 出发 -> " .. PLACES[DEST].name
        pcall(UI.travel, DEST)
    else
        rowState.Text = "状态: 场景还在载入, 稍等再点"
    end
end)

local homeBtn = Instance.new("TextButton")
homeBtn.Name = "Home"
homeBtn.Size = UDim2.new(1, -36, 0, 30)
homeBtn.Position = UDim2.new(0, 18, 0, 352)
homeBtn.BackgroundColor3 = Color3.fromRGB(60, 64, 88)
homeBtn.Text = "收起 / 回原位"
homeBtn.TextColor3 = WHITE
homeBtn.TextSize = 12
homeBtn.Font = Enum.Font.Gotham
homeBtn.Parent = win

local hbCorner = Instance.new("UICorner")
hbCorner.CornerRadius = UDim.new(0.2, 0)
hbCorner.Parent = homeBtn

tap(homeBtn, function()
    if UI.returnHome then pcall(UI.returnHome) end
end)

UI.refresh()
-- >>>>>>>>>> 第 5 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 6 段开始 <<<<<<<<<<
-- S O N I C | 作者: 李佳 (yuh5710t) | 第 6 段 / 24
-- 本段: 地图面板, 三地节点, 连线, 点哪传哪
local mapFrame = Instance.new("Frame")
mapFrame.Name = "Map"
mapFrame.Size = UDim2.new(1, -36, 0, 0)
mapFrame.Position = UDim2.new(0, 18, 0, 382)
mapFrame.BackgroundTransparency = 1
mapFrame.Parent = win

local mapBar = Instance.new("TextLabel")
mapBar.Size = UDim2.new(1, 0, 0, 20)
mapBar.Position = UDim2.new(0, 0, 0, 0)
mapBar.BackgroundTransparency = 1
mapBar.Text = "地图: 点节点选目的地"
mapBar.TextColor3 = GOLD
mapBar.TextSize = 11
mapBar.Font = Enum.Font.Gotham
mapBar.Parent = mapFrame

local NODES = {
    { key = "temple", x = 0.12, txt = "神殿", col = GOLD },
    { key = "cave", x = 0.42, txt = "祭坛", col = CYAN },
    { key = "forest", x = 0.72, txt = "森林", col = MINT },
}

for i = 1, 2 do
    local ln = Instance.new("Frame")
    ln.Size = UDim2.new(0.3, 0, 0, 2)
    ln.Position = UDim2.new(NODES[i].x + 0.08, 0, 0, 42)
    ln.BackgroundColor3 = Color3.fromRGB(120, 130, 160)
    ln.BorderSizePixel = 0
    ln.Parent = mapFrame
end

local nodeBtns = {}
for _, n in ipairs(NODES) do
    local b = Instance.new("TextButton")
    b.Size = UDim2.fromOffset(72, 30)
    b.Position = UDim2.new(n.x, 0, 0, 28)
    b.BackgroundColor3 = Color3.fromRGB(40, 46, 66)
    b.Text = n.txt
    b.TextColor3 = n.col
    b.TextSize = 12
    b.Font = Enum.Font.GothamBold
    b.Parent = mapFrame
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0.2, 0)
    c.Parent = b
    nodeBtns[n.key] = b
    local key = n.key
    local function pick()
        DEST = key
        UI.refresh()
        rowState.Text = "状态: 目的地 -> " .. PLACES[key].name
        for k, nb in pairs(nodeBtns) do
            nb.BackgroundColor3 = (k == key) and Color3.fromRGB(70, 90, 130) or Color3.fromRGB(40, 46, 66)
        end
    end
    tap(b, pick)
end

nodeBtns.temple.BackgroundColor3 = Color3.fromRGB(70, 90, 130)
-- >>>>>>>>>> 第 6 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 7 段开始 <<<<<<<<<<
-- S O N I C | 作者: 李佳 (yuh5710t) | 第 7 段 / 24
-- 本段: 单 Heartbeat 近距检测, 三地路由, 传送入口填进 UI 表
local function clearGate()
    if gateFolder then
        gateFolder:Destroy()
        gateFolder = nil
    end
    portalBuilt = false
    nearFired = false
end

local function destroyAll()
    clearGate()
    if skyFolder then skyFolder:Destroy(); skyFolder = nil end
    if caveFolder then caveFolder:Destroy(); caveFolder = nil end
    if forestFolder then forestFolder:Destroy(); forestFolder = nil end
    palaceOrb = nil
    gateAnchors.cave = nil
    gateAnchors.forest = nil
end

local function finishTravel()
    clearGate()
end

-- 三地建场函数往后段填, 这里先放进表, 前面点传送就能查到
UI.travel = function(key)
    if busy then return end
    if not checked then return end
    busy = true
    local hrp = getHRP()
    if not hrp then
        busy = false
        rowState.Text = "状态: 角色还没加载"
        return
    end
    if not inside then savedCF = hrp.CFrame end
    freezeChar(true)
    rowState.Text = "状态: 铺轨道中"
    local fn = ({ temple = UI.buildTemple, cave = UI.buildCave, forest = UI.buildForest })[key]
    if fn then
        pcall(fn)
    else
        rowState.Text = "状态: 该场景还没载入"
    end
    freezeChar(false)
    inside = true
    busy = false
    rowState.Text = "状态: 已抵达 " .. PLACES[key].name
end

-- 近距检测: 走进范围才拼门, 不在身上生成任何东西
RunService.Heartbeat:Connect(function()
    if not inside then return end
    local hrp = getHRP()
    if not hrp then return end
    if UI.nearCheck then
        pcall(UI.nearCheck, hrp.Position)
    end
end)
-- >>>>>>>>>> 第 7 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 8 段开始 <<<<<<<<<<
-- S O N I C | 作者: 李佳 (yuh5710t) | 第 8 段 / 24
-- 本段: 传送动画 A, 16 段主轨 + 两侧护栏逐块从上方落下铺轨
local trackFolder = nil

local function buildTrack(fromPos, toPos, tint)
    if trackFolder then trackFolder:Destroy() end
    trackFolder = Instance.new("Folder")
    trackFolder.Name = "SonicTrack"
    trackFolder.Parent = workspace

    local dir = toPos - fromPos
    local len = dir.Magnitude
    local unit = dir.Unit
    local cf0 = CFrame.new(fromPos, toPos)
    local blocks = {}
    for i = 0, 15 do
        local at = fromPos + unit * (len * i / 15)
        local cf = CFrame.new(at, toPos)
        local main = place(trackFolder, { Size = Vector3.new(9, 1.2, len / 16 + 1), CFrame = cf, Material = Enum.Material.Metal, Color = tint, Transparency = 0.18 })
        table.insert(blocks, main)
    end
    for i = 0, 15 do
        local at = fromPos + unit * (len * i / 15)
        local cf = CFrame.new(at, toPos)
        local l = place(trackFolder, { Size = Vector3.new(1, 2, len / 16 + 1), CFrame = cf * CFrame.new(-5, 1.6, 0), Material = Enum.Material.Neon, Color = CYAN, Transparency = 0.45 })
        local r = place(trackFolder, { Size = Vector3.new(1, 2, len / 16 + 1), CFrame = cf * CFrame.new(5, 1.6, 0), Material = Enum.Material.Neon, Color = CYAN, Transparency = 0.45 })
        table.insert(blocks, l)
        table.insert(blocks, r)
    end
    dropIn(grabParts(trackFolder), 0.55)
    return trackFolder
end
UI.buildTrack = buildTrack
-- >>>>>>>>>> 第 8 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 9 段开始 <<<<<<<<<<
-- S O N I C | 作者: 李佳 (yuh5710t) | 第 9 段 / 24
-- 本段: 传送动画 B, 沿轨 8 段推进 + 落地缓冲 + 轨道逐块抬起回收
local function rideTrack(fromPos, toPos)
    local hrp = getHRP()
    if not hrp then return end
    local dir = toPos - fromPos
    local unit = dir.Unit
    local len = dir.Magnitude
    for i = 1, 8 do
        local at = fromPos + unit * (len * i / 8)
        TweenService:Create(hrp, TweenInfo.new(0.18, Enum.EasingStyle.Linear), {
            CFrame = CFrame.new(at + Vector3.new(0, 4, 0), toPos),
        }):Play()
        task.wait(0.19)
    end
    -- 落地压弹缓冲, 不瞬移
    TweenService:Create(hrp, TweenInfo.new(0.35, Enum.EasingStyle.Bounce, Enum.EasingDirection.Out), {
        CFrame = CFrame.new(toPos, toPos + unit),
    }):Play()
    task.wait(0.4)
    if trackFolder then
        local parts = grabParts(trackFolder)
        for _, d in ipairs(parts) do
            TweenService:Create(d.part, TweenInfo.new(0.6, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {
                CFrame = d.target + Vector3.new(0, 40, 0),
                Transparency = 1,
            }):Play()
        end
        task.wait(0.65)
        trackFolder:Destroy()
        trackFolder = nil
    end
end
UI.rideTrack = rideTrack
-- >>>>>>>>>> 第 9 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 10 段开始 <<<<<<<<<<
-- S O N I C | 作者: 李佳 (yuh5710t) | 第 10 段 / 24
-- 本段: 三地建场外壳, 统一走铺轨 -> 推进 -> 拼场, 坐标贴地不悬空
local function enterPlace(key)
    local p = PLACES[key]
    if not p then return end
    local hrp = getHRP()
    if not hrp then return end
    local startPos = hrp.Position
    buildTrack(startPos, p.land, p.tint)
    rideTrack(startPos, p.land)
end

-- 让每个场景的装饰都落在自己的地面高度上
local function baseOf(key)
    if key == "temple" then return SKY_POS end
    if key == "cave" then return CAVE_POS end
    return FOREST_POS
end

local function addLight(parent, part, col, range, bright)
    local L = Instance.new("PointLight")
    L.Color = col
    L.Range = range
    L.Brightness = bright
    L.Parent = part
    return L
end

local function gotoLand(key)
    local p = PLACES[key]
    local hrp = getHRP()
    if hrp and p then
        hrp.CFrame = CFrame.new(p.land, p.pos)
    end
end

UI.enterPlace = enterPlace
UI.baseOf = baseOf
UI.addLight = addLight
UI.gotoLand = gotoLand
-- >>>>>>>>>> 第 10 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 11 段开始 <<<<<<<<<<
-- S O N I C | 作者: 李佳 (yuh5710t) | 第 11 段 / 24
-- 本段: 天空神殿 加料 A, 玻璃地板, 观景栏杆, 金环, 四角尖塔, 拱廊, 地板下星点
local function templeA(F)
    local B = SKY_POS
    -- 半透明玻璃主平台, 站边上能直接看到下面玩家在动
    place(F, { Shape = Enum.PartType.Cylinder, Size = Vector3.new(5, 230, 230), CFrame = CFrame.new(B + Vector3.new(0, groundY(B, -3), 0)) * CFrame.Angles(0, 0, math.pi * 0.5), Material = Enum.Material.Glass, Color = GLASS, Transparency = 0.45 })
    place(F, { Shape = Enum.PartType.Cylinder, Size = Vector3.new(4, 196, 196), CFrame = CFrame.new(B + Vector3.new(0, groundY(B, 1), 0)) * CFrame.Angles(0, 0, math.pi * 0.5), Material = Enum.Material.Marble, Color = MARBLE, Transparency = 0.3 })
    place(F, { Shape = Enum.PartType.Cylinder, Size = Vector3.new(5, 150, 150), CFrame = CFrame.new(B + Vector3.new(0, groundY(B, 4), 0)) * CFrame.Angles(0, 0, math.pi * 0.5), Material = Enum.Material.Marble, Color = MARBLE, Transparency = 0.12 })

    -- 观景栏杆 24 段, 矮, 不挡往下看
    for i = 0, 23 do
        local a = (i / 24) * math.pi * 2
        local x = math.cos(a) * 108
        local z = math.sin(a) * 108
        place(F, { Size = Vector3.new(3, 7, 3), CFrame = CFrame.new(B + Vector3.new(x, groundY(B, 6), z)), Material = Enum.Material.Metal, Color = GOLD })
        place(F, { Size = Vector3.new(8, 2, 3), CFrame = CFrame.new(B + Vector3.new(x, groundY(B, 10), z)) * CFrame.Angles(0, -a, 0), Material = Enum.Material.Metal, Color = GOLD })
    end

    -- 三层同心金环铺地
    for ring = 1, 3 do
        local r = 30 + ring * 20
        for i = 0, 23 do
            local a = (i / 24) * math.pi * 2
            place(F, { Size = Vector3.new(5, 1, 3), CFrame = CFrame.new(B + Vector3.new(math.cos(a) * r, groundY(B, 7), math.sin(a) * r)) * CFrame.Angles(0, -a, 0), Material = Enum.Material.Metal, Color = GOLD })
        end
    end

    -- 加料: 四角尖塔, 每层收小, 压在地板上不悬空
    for sx = -1, 1, 2 do
        for sz = -1, 1, 2 do
            local bx = sx * 92
            local bz = sz * 92
            for i = 0, 3 do
                local w = 12 - i * 2
                place(F, { Size = Vector3.new(w, 6, w), CFrame = CFrame.new(B + Vector3.new(bx, groundY(B, 8 + i * 6), bz)), Material = Enum.Material.Marble, Color = MARBLE2 })
            end
            place(F, { Size = Vector3.new(3, 8, 3), CFrame = CFrame.new(B + Vector3.new(bx, groundY(B, 36), bz)), Material = Enum.Material.Metal, Color = GOLD })
        end
    end

    -- 加料: 柱间拱廊, 12 根矮柱加横梁连成一圈
    for i = 0, 11 do
        local a = (i / 12) * math.pi * 2
        local a2 = ((i + 1) / 12) * math.pi * 2
        local x = math.cos(a) * 78
        local z = math.sin(a) * 78
        place(F, { Shape = Enum.PartType.Cylinder, Size = Vector3.new(24, 6, 6), CFrame = CFrame.new(B + Vector3.new(x, groundY(B, 17), z)) * CFrame.Angles(0, 0, math.pi * 0.5), Material = Enum.Material.Marble, Color = WHITE })
        place(F, { Size = Vector3.new(10, 4, 10), CFrame = CFrame.new(B + Vector3.new(x, groundY(B, 30), z)), Material = Enum.Material.Metal, Color = GOLD })
        local mx = (x + math.cos(a2) * 78) * 0.5
        local mz = (z + math.sin(a2) * 78) * 0.5
        place(F, { Size = Vector3.new(6, 3, 34), CFrame = CFrame.new(B + Vector3.new(mx, groundY(B, 31), mz)) * CFrame.Angles(0, -a - math.pi / 12, 0), Material = Enum.Material.Marble, Color = MARBLE })
    end

    -- 加料: 玻璃地板下方的星点方块, 往下看有东西在动的地标
    for i = 0, 15 do
        local a = (i / 16) * math.pi * 2
        local r = 40 + (i % 4) * 18
        place(F, { Size = Vector3.new(3, 3, 3), CFrame = CFrame.new(B + Vector3.new(math.cos(a) * r, groundY(B, -22 - (i % 3) * 6), math.sin(a) * r)), Material = Enum.Material.Neon, Color = CYAN, Transparency = 0.4 })
    end
end
UI.templeA = templeA
-- >>>>>>>>>> 第 11 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 12 段开始 <<<<<<<<<<
-- S O N I C | 作者: 李佳 (yuh5710t) | 第 12 段 / 24
-- 本段: 天空神殿 加料 B, 可坐王座, 浮雕墙, 石像, 火盆, 悬浮符文环, 双灯
local function templeB(F)
    local B = SKY_POS
    local tBase = place(F, { Size = Vector3.new(32, 5, 28), CFrame = CFrame.new(B + Vector3.new(0, groundY(B, 10), -24)), Material = Enum.Material.Marble, Color = WHITE })
    place(F, { Size = Vector3.new(16, 4, 14), CFrame = tBase.CFrame + Vector3.new(0, 5, 0), Material = Enum.Material.Marble, Color = MARBLE2 })
    place(F, { Size = Vector3.new(16, 22, 5), CFrame = tBase.CFrame + Vector3.new(0, 15, -11), Material = Enum.Material.Marble, Color = WHITE })
    place(F, { Size = Vector3.new(4, 11, 14), CFrame = tBase.CFrame + Vector3.new(-10, 8, 0), Material = Enum.Material.Marble, Color = MARBLE2 })
    place(F, { Size = Vector3.new(4, 11, 14), CFrame = tBase.CFrame + Vector3.new(10, 8, 0), Material = Enum.Material.Marble, Color = MARBLE2 })
    place(F, { Size = Vector3.new(20, 3, 4), CFrame = tBase.CFrame + Vector3.new(0, 27, -11), Material = Enum.Material.Metal, Color = GOLD })

    -- 王位真能坐: Seat 对齐坐面, 坐着也能透过玻璃看下面
    local seat = Instance.new("Seat")
    seat.Name = "ThroneSeat"
    seat.Anchored = true
    seat.Size = Vector3.new(14, 2, 12)
    seat.CFrame = tBase.CFrame + Vector3.new(0, 8, 1)
    seat.Material = Enum.Material.Marble
    seat.Color = MARBLE
    seat.Parent = F
    seat:GetPropertyChangedSignal("Occupant"):Connect(function()
        if seat.Occupant then
            rowState.Text = "状态: 已坐上王位"
        end
    end)

    for i = -2, 2 do
        place(F, { Size = Vector3.new(3, 6, 3), CFrame = tBase.CFrame + Vector3.new(i * 4, 30, -11), Material = Enum.Material.Metal, Color = GOLD })
    end
    for i = 0, 2 do
        place(F, { Size = Vector3.new(28 - i * 4, 2, 5), CFrame = CFrame.new(B + Vector3.new(0, groundY(B, 8 + i * 2), -6 + i * 5)), Material = Enum.Material.Marble, Color = MARBLE })
    end

    -- 加料: 王座后浮雕墙, 物理方块拼出纹样, 全部贴地起
    for i = -4, 4 do
        for j = 0, 3 do
            if (i + j) % 2 == 0 then
                place(F, { Size = Vector3.new(5, 5, 2), CFrame = CFrame.new(B + Vector3.new(i * 6, groundY(B, 12 + j * 6), -42)), Material = Enum.Material.Marble, Color = MARBLE2 })
            end
        end
    end

    -- 加料: 踏步两侧跪坐石像, 方块拼的, 压在台基上
    for sx = -1, 1, 2 do
        local bx = sx * 24
        place(F, { Size = Vector3.new(7, 3, 7), CFrame = CFrame.new(B + Vector3.new(bx, groundY(B, 9), -8)), Material = Enum.Material.Marble, Color = MARBLE2 })
        place(F, { Size = Vector3.new(5, 9, 5), CFrame = CFrame.new(B + Vector3.new(bx, groundY(B, 15), -8)), Material = Enum.Material.Marble, Color = WHITE })
        place(F, { Size = Vector3.new(4, 4, 4), CFrame = CFrame.new(B + Vector3.new(bx, groundY(B, 22), -8)), Material = Enum.Material.Marble, Color = MARBLE2 })
    end

    -- 加料: 头顶悬浮符文环, 12 块金方块围圈, 缓慢自转由第 13 段驱动
    local ringFolder = Instance.new("Folder")
    ringFolder.Name = "RuneRing"
    ringFolder.Parent = F
    for i = 0, 11 do
        local a = (i / 12) * math.pi * 2
        place(ringFolder, { Size = Vector3.new(4, 2, 7), CFrame = CFrame.new(B + Vector3.new(math.cos(a) * 46, groundY(B, 46), math.sin(a) * 46)) * CFrame.Angles(0, -a, 0), Material = Enum.Material.Neon, Color = GOLD, Transparency = 0.3 })
    end

    -- 火盆 + 双灯, 全部挂在物件上, 玩家身上一块特效都不生成
    for sx = -1, 1, 2 do
        local bx = sx * 20
        place(F, { Shape = Enum.PartType.Cylinder, Size = Vector3.new(5, 9, 9), CFrame = CFrame.new(B + Vector3.new(bx, groundY(B, 11), -24)) * CFrame.Angles(0, 0, math.pi * 0.5), Material = Enum.Material.Metal, Color = GOLD })
        local fire = place(F, { Shape = Enum.PartType.Ball, Size = Vector3.new(5, 5, 5), CFrame = CFrame.new(B + Vector3.new(bx, groundY(B, 16), -24)), Material = Enum.Material.Neon, Color = EMBER, Transparency = 0.25 })
        addLight(F, fire, EMBER, 30, 2)
    end
    local cap = place(F, { Size = Vector3.new(5, 5, 5), CFrame = CFrame.new(B + Vector3.new(0, groundY(B, 58), 0)), Material = Enum.Material.Marble, Color = MARBLE })
    addLight(F, cap, Color3.fromRGB(255, 246, 226), 210, 2)
    addLight(F, tBase, GLASS, 170, 1)

    return ringFolder
end
UI.templeB = templeB
-- >>>>>>>>>> 第 12 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 13 段开始 <<<<<<<<<<
-- S O N I C | 作者: 李佳 (yuh5710t) | 第 13 段 / 24
-- 本段: 神殿总装, 压低宝珠, 符文环自转, 近距检测注册
local function buildTemple()
    if not skyFolder then
        local F = Instance.new("Folder")
        F.Name = "SkyPalace"
        F.Parent = workspace
        skyFolder = F
        templeA(F)
        local ring = templeB(F)

        -- 王座后的交互宝珠, 压低到 y=14
        local orb = place(F, { Shape = Enum.PartType.Ball, Size = Vector3.new(8, 8, 8), CFrame = CFrame.new(SKY_POS + Vector3.new(0, groundY(SKY_POS, 14), -56)), Material = Enum.Material.Neon, Color = VOID, Transparency = 0.18 })
        addLight(F, orb, VOID, 42, 2)
        palaceOrb = orb

        flyIn(grabParts(F), 1.4)
        if ring then
            task.spawn(function()
                while ring and ring.Parent do
                    for _, p in ipairs(ring:GetChildren()) do
                        if p:IsA("BasePart") then
                            p.CFrame = p.CFrame * CFrame.Angles(0, 0.004, 0)
                        end
                    end
                    task.wait(0.05)
                end
            end)
        end
    end
    enterPlace("temple")
end
UI.buildTemple = buildTemple
-- 近距检测统一在第 17 段定义, 三地共用一套, 这里不重复
-- >>>>>>>>>> 第 13 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 14 段开始 <<<<<<<<<<
-- S O N I C | 作者: 李佳 (yuh5710t) | 第 14 段 / 24
-- 本段: 宝珠激活动画, 双环 16 块物理方块飞出成环, 宝珠自己变亮
local function activateOrb(orb)
    if not orb or not skyFolder then return end
    local center = orb.CFrame
    local ring = {}
    for i = 0, 15 do
        local a = (i / 16) * math.pi * 2
        local rad = (i % 2 == 0) and 13 or 19
        local target = center + Vector3.new(math.cos(a) * rad, math.sin(a) * rad, (i % 4) * 2)
        local p = place(skyFolder, { Size = Vector3.new(3, 3, 3), CFrame = center, Material = Enum.Material.Neon, Color = VOID, Transparency = 1 })
        table.insert(ring, { part = p, target = target })
    end
    for _, d in ipairs(ring) do
        TweenService:Create(d.part, TweenInfo.new(0.8, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
            CFrame = d.target,
            Transparency = 0.15,
        }):Play()
        task.wait(0.035)
    end
    TweenService:Create(orb, TweenInfo.new(0.7), { Transparency = 0.02 }):Play()
    task.wait(0.85)
    if UI.makeGate then
        local gateCF = CFrame.new(SKY_POS + Vector3.new(0, groundY(SKY_POS, 8), -56))
        pcall(UI.makeGate, skyFolder, gateCF, VOID, "cave")
    end
end
UI.activateOrb = activateOrb
-- >>>>>>>>>> 第 14 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 15 段开始 <<<<<<<<<<
-- S O N I C | 作者: 李佳 (yuh5710t) | 第 15 段 / 24
-- 本段: 传送门重做, 20 立柱 + 7 拱顶 + 3 门槛 + 6 符文 + 8 引导砖逐块滑入
local function makeGate(parent, baseCF, tint, targetKey)
    if portalBuilt then return end
    portalBuilt = true
    clearGate()
    portalBuilt = true
    local G = Instance.new("Folder")
    G.Name = "SonicGate"
    G.Parent = parent
    gateFolder = G

    local blocks = {}
    for side = -1, 1, 2 do
        for i = 0, 4 do
            table.insert(blocks, place(G, { Size = Vector3.new(4, 4, 4), CFrame = baseCF + Vector3.new(side * 11, 2 + i * 4, 0), Material = Enum.Material.Metal, Color = GOLD }))
        end
    end
    for i = 0, 6 do
        local a = math.pi * (i / 6)
        local x = math.cos(a) * 11
        local y = 22 + math.sin(a) * 9
        table.insert(blocks, place(G, { Size = Vector3.new(5, 4, 4), CFrame = (baseCF + Vector3.new(x, y, 0)) * CFrame.Angles(0, 0, a - math.pi * 0.5), Material = Enum.Material.Marble, Color = MARBLE }))
    end
    for i = -1, 1 do
        table.insert(blocks, place(G, { Size = Vector3.new(6, 2, 5), CFrame = baseCF + Vector3.new(i * 7, 0, 0), Material = Enum.Material.Metal, Color = GOLD }))
    end
    -- 加料: 门楣 6 块符文, 门面 8 块引导地砖, 逐块亮起不是一整块大平板
    for i = 0, 5 do
        table.insert(blocks, place(G, { Size = Vector3.new(2, 2, 2), CFrame = baseCF + Vector3.new(-10 + i * 4, 34, 0), Material = Enum.Material.Neon, Color = tint, Transparency = 0.2 }))
    end
    for i = 0, 7 do
        table.insert(blocks, place(G, { Size = Vector3.new(3, 1, 5), CFrame = baseCF + Vector3.new(0, 0, 6 + i * 5), Material = Enum.Material.Neon, Color = tint, Transparency = 0.35 }))
    end

    local outer = place(G, { Size = Vector3.new(18, 22, 2), CFrame = baseCF + Vector3.new(0, 12, -1), Material = Enum.Material.Neon, Color = tint, Transparency = 0.92, CanCollide = false, CanTouch = true })
    local inner = place(G, { Size = Vector3.new(14, 18, 1), CFrame = baseCF + Vector3.new(0, 11, 1), Material = Enum.Material.Glass, Color = GLASS, Transparency = 0.8, CanCollide = false })
    addLight(G, outer, tint, 36, 2)

    dropIn(grabParts(G), 0.7)
    TweenService:Create(outer, TweenInfo.new(0.9, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), { Transparency = 0.42 }):Play()
    TweenService:Create(inner, TweenInfo.new(0.9), { Transparency = 0.32 }):Play()
    task.wait(0.95)

    local fired = false
    outer.Touched:Connect(function(hit)
        if fired or busy then return end
        local char = player.Character
        if not char or not hit:IsDescendantOf(char) then return end
        fired = true
        TweenService:Create(outer, TweenInfo.new(0.35), { Transparency = 0.08 }):Play()
        TweenService:Create(inner, TweenInfo.new(0.35), { Transparency = 0.05 }):Play()
        task.wait(0.38)
        if UI.hop then pcall(UI.hop, targetKey) end
        TweenService:Create(outer, TweenInfo.new(0.6), { Transparency = 0.42 }):Play()
        TweenService:Create(inner, TweenInfo.new(0.6), { Transparency = 0.32 }):Play()
        task.wait(0.65)
        fired = false
    end)
    return G
end
UI.makeGate = makeGate
-- >>>>>>>>>> 第 15 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 16 段开始 <<<<<<<<<<
-- S O N I C | 作者: 李佳 (yuh5710t) | 第 16 段 / 24
-- 本段: 走过门才传送, 门面吸收变亮, 目标场景按需拼装, 不在玩家身上生成特效
local function hop(key)
    if busy then return end
    busy = true
    rowState.Text = "状态: 穿过传送门"
    clearGate()
    local fn = ({ temple = UI.buildTemple, cave = UI.buildCave, forest = UI.buildForest })[key]
    if fn then
        pcall(fn)
    else
        rowState.Text = "状态: 目标场景还没载入"
    end
    finishTravel()
    busy = false
    rowState.Text = "状态: 已抵达 " .. PLACES[key].name
end
UI.hop = hop

local function openGateAt(parent, baseCF, tint, targetKey)
    clearGate()
    if UI.makeGate then
        pcall(UI.makeGate, parent, baseCF, tint, targetKey)
    end
end
UI.openGateAt = openGateAt
-- >>>>>>>>>> 第 16 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 17 段开始 <<<<<<<<<<
-- S O N I C | 作者: 李佳 (yuh5710t) | 第 17 段 / 24
-- 本段: 神殿 -> 祭坛 -> 森林 -> 神殿 环形连通, 各场景近距出自己的返回门
local ROUTES = {
    temple = "cave",
    cave = "forest",
    forest = "temple",
}

UI.nextKey = function(key)
    return ROUTES[key] or "temple"
end

UI.nearCheck = function(pos)
    if busy then return end
    if tick() - gateCooldown < 2 then return end
    local key = DEST
    local folder = ({ temple = skyFolder, cave = caveFolder, forest = forestFolder })[key]
    if not folder then return end
    -- 锚点建场时就缓存好, Heartbeat 里只做一次距离比较, 不遍历上千零件
    local anchor = (key == "temple") and palaceOrb or gateAnchors[key]
    if not anchor or not anchor.Parent then return end
    if portalBuilt or nearFired then return end
    if (pos - anchor.Position).Magnitude < 28 then
        nearFired = true
        gateCooldown = tick()
        local tint = PLACES[key].tint
        local nxt = UI.nextKey(key)
        if key == "temple" then
            if UI.activateOrb then pcall(UI.activateOrb, anchor) end
        else
            local gcf = CFrame.new(anchor.Position + Vector3.new(0, 2, 0))
            if UI.openGateAt then pcall(UI.openGateAt, folder, gcf, tint, nxt) end
        end
    end
end
-- >>>>>>>>>> 第 17 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 18 段开始 <<<<<<<<<<
-- S O N I C | 作者: 李佳 (yuh5710t) | 第 18 段 / 24
-- 本段: 诡异祭坛基地 加料 A, 圆形球壳经纬包裹, 多层内壁灯带, 垂链, 符文柱
local function caveA(F)
    local B = CAVE_POS
    -- 圆形包裹: 40 块经纬球壳内壁, R=138 离玩家很远, 不是贴身黑球
    for lat = -3, 3 do
        local phi = (lat / 4) * math.pi * 0.5
        local r = math.cos(phi) * 138
        local y = math.sin(phi) * 138
        local count = 10
        for i = 0, count - 1 do
            local a = (i / count) * math.pi * 2
            local x = math.cos(a) * r
            local z = math.sin(a) * r
            place(F, { Size = Vector3.new(30, 22, 12), CFrame = CFrame.new(B + Vector3.new(x, groundY(B, y + 30), z)) * CFrame.Angles(0, -a, phi), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0.12 })
        end
    end
    -- 地面暗岩台 + 环形走廊
    place(F, { Shape = Enum.PartType.Cylinder, Size = Vector3.new(8, 250, 250), CFrame = CFrame.new(B + Vector3.new(0, groundY(B, -12), 0)) * CFrame.Angles(0, 0, math.pi * 0.5), Material = Enum.Material.Rock, Color = DARKROCK })
    place(F, { Shape = Enum.PartType.Cylinder, Size = Vector3.new(3, 170, 170), CFrame = CFrame.new(B + Vector3.new(0, groundY(B, -6), 0)) * CFrame.Angles(0, 0, math.pi * 0.5), Material = Enum.Material.Slate, Color = SLATE })
    for i = 0, 23 do
        local a = (i / 24) * math.pi * 2
        place(F, { Size = Vector3.new(8, 2, 14), CFrame = CFrame.new(B + Vector3.new(math.cos(a) * 96, groundY(B, 1), math.sin(a) * 96)) * CFrame.Angles(0, -a, 0), Material = Enum.Material.Metal, Color = Color3.fromRGB(70, 78, 104) })
    end

    -- 加料: 三层内壁青光灯带, 一圈圈绕上去
    for layer = 0, 2 do
        local yy = 16 + layer * 26
        for i = 0, 15 do
            local a = (i / 16) * math.pi * 2
            place(F, { Size = Vector3.new(4, 3, 12), CFrame = CFrame.new(B + Vector3.new(math.cos(a) * 128, groundY(B, yy), math.sin(a) * 128)) * CFrame.Angles(0, -a, 0), Material = Enum.Material.Neon, Color = CYAN, Transparency = 0.4 })
        end
    end

    -- 加料: 从顶部垂下的 8 串锁链方块, 全贴球壳不挡人
    for i = 0, 7 do
        local a = (i / 8) * math.pi * 2
        local x = math.cos(a) * 62
        local z = math.sin(a) * 62
        for j = 0, 5 do
            place(F, { Size = Vector3.new(2, 5, 2), CFrame = CFrame.new(B + Vector3.new(x, groundY(B, 74 - j * 10), z)), Material = Enum.Material.Metal, Color = Color3.fromRGB(90, 96, 120) })
        end
        place(F, { Size = Vector3.new(5, 5, 5), CFrame = CFrame.new(B + Vector3.new(x, groundY(B, 14), z)), Material = Enum.Material.Neon, Color = CYAN, Transparency = 0.3 })
    end

    -- 加料: 内壁 8 根符文柱, 压在地面起
    for i = 0, 7 do
        local a = (i / 8) * math.pi * 2
        place(F, { Size = Vector3.new(6, 26, 6), CFrame = CFrame.new(B + Vector3.new(math.cos(a) * 108, groundY(B, 13), math.sin(a) * 108)), Material = Enum.Material.Slate, Color = Color3.fromRGB(96, 108, 140) })
        place(F, { Size = Vector3.new(5, 3, 5), CFrame = CFrame.new(B + Vector3.new(math.cos(a) * 108, groundY(B, 28), math.sin(a) * 108)), Material = Enum.Material.Neon, Color = CYAN, Transparency = 0.25 })
    end
end
UI.caveA = caveA
-- >>>>>>>>>> 第 18 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 19 段开始 <<<<<<<<<<
-- S O N I C | 作者: 李佳 (yuh5710t) | 第 19 段 / 24
-- 本段: 诡异祭坛基地 加料 B, 四层祭坛, 双锥核心, 悬浮控制台, 裂缝发光纹, 激活交互
local function caveB(F)
    local B = CAVE_POS
    for i = 0, 3 do
        local r = 38 - i * 8
        place(F, { Shape = Enum.PartType.Cylinder, Size = Vector3.new(3, r * 2, r * 2), CFrame = CFrame.new(B + Vector3.new(0, groundY(B, 2 + i * 3), 0)) * CFrame.Angles(0, 0, math.pi * 0.5), Material = Enum.Material.Slate, Color = Color3.fromRGB(104, 116, 150) })
    end
    local coreA = place(F, { Size = Vector3.new(9, 9, 9), CFrame = CFrame.new(B + Vector3.new(0, groundY(B, 20), 0)) * CFrame.Angles(0, math.rad(45), math.rad(45)), Material = Enum.Material.Neon, Color = CYAN, Transparency = 0.22 })
    local coreB = place(F, { Size = Vector3.new(7, 7, 7), CFrame = CFrame.new(B + Vector3.new(0, groundY(B, 20), 0)) * CFrame.Angles(math.rad(45), 0, 0), Material = Enum.Material.Glass, Color = GLASS, Transparency = 0.3 })
    addLight(F, coreA, CYAN, 95, 2)

    -- 加料: 祭坛外围 12 块悬浮方环, 高低错落贴着台面
    for i = 0, 11 do
        local a = (i / 12) * math.pi * 2
        place(F, { Size = Vector3.new(6, 2, 6), CFrame = CFrame.new(B + Vector3.new(math.cos(a) * 52, groundY(B, 6 + (i % 3) * 2), math.sin(a) * 52)) * CFrame.Angles(0, -a, 0), Material = Enum.Material.Neon, Color = Color3.fromRGB(84, 168, 255), Transparency = 0.3 })
    end

    -- 加料: 地面裂缝发光纹, 16 段折线贴地
    for i = 0, 15 do
        local a = (i / 16) * math.pi * 2
        local r = 62 + (i % 3) * 8
        place(F, { Size = Vector3.new(2, 1, 14), CFrame = CFrame.new(B + Vector3.new(math.cos(a) * r, groundY(B, 1), math.sin(a) * r)) * CFrame.Angles(0, -a + 0.4, 0), Material = Enum.Material.Neon, Color = CYAN, Transparency = 0.35 })
    end

    -- 加料: 四座悬浮控制台, 斜板 + 按钮方块, 全压在地面上不悬空
    for i = 0, 3 do
        local a = (i / 4) * math.pi * 2 + math.pi / 4
        local bx = math.cos(a) * 76
        local bz = math.sin(a) * 76
        place(F, { Size = Vector3.new(14, 8, 10), CFrame = CFrame.new(B + Vector3.new(bx, groundY(B, 4), bz)) * CFrame.Angles(0, -a, 0), Material = Enum.Material.Metal, Color = Color3.fromRGB(66, 74, 100) })
        place(F, { Size = Vector3.new(12, 2, 8), CFrame = CFrame.new(B + Vector3.new(bx, groundY(B, 9), bz)) * CFrame.Angles(math.rad(-18), -a, 0), Material = Enum.Material.Glass, Color = GLASS, Transparency = 0.3 })
        for j = -1, 1 do
            place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(B + Vector3.new(bx + j * 4, groundY(B, 11), bz + 2)), Material = Enum.Material.Neon, Color = MINT, Transparency = 0.2 })
        end
    end

    -- 祭坛激活: 12 块物理方块升起 + 核心自转呼吸
    local promptPart = place(F, { Size = Vector3.new(6, 2, 6), CFrame = CFrame.new(B + Vector3.new(0, groundY(B, 12), 0)), Material = Enum.Material.Neon, Color = MINT, Transparency = 0.4 })
    local pr = Instance.new("ProximityPrompt")
    pr.ActionText = "激活祭坛"
    pr.ObjectText = "诡异核心"
    pr.HoldDuration = 0
    pr.MaxActivationDistance = 16
    pr.Parent = promptPart
    local risen = false
    pr.Triggered:Connect(function()
        if risen then return end
        risen = true
        for i = 0, 11 do
            local a = (i / 12) * math.pi * 2
            local p = place(F, { Size = Vector3.new(4, 4, 4), CFrame = CFrame.new(B + Vector3.new(math.cos(a) * 30, groundY(B, 2), math.sin(a) * 30)), Material = Enum.Material.Neon, Color = CYAN, Transparency = 0.2 })
            TweenService:Create(p, TweenInfo.new(0.7, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                CFrame = CFrame.new(B + Vector3.new(math.cos(a) * 30, groundY(B, 24), math.sin(a) * 30)),
            }):Play()
            task.wait(0.03)
        end
        rowState.Text = "状态: 祭坛已激活"
    end)
    return coreA
end
UI.caveB = caveB
-- >>>>>>>>>> 第 19 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 20 段开始 <<<<<<<<<<
-- S O N I C | 作者: 李佳 (yuh5710t) | 第 20 段 / 24
-- 本段: 矿洞 SONIC 贴内壁大字, 贴地矮晶, 返回门锚点, 总装
local function makeLetter(parent, letter, pos, color)
    local blocks = {
        S = {{0,2},{0,1},{1,1},{1,0},{0,0}},
        O = {{0,2},{1,2},{1,1},{1,0},{0,0},{0,1}},
        N = {{0,2},{0,0},{1,1},{2,2},{2,0}},
        I = {{1,2},{1,1},{1,0}},
        C = {{1,2},{0,2},{0,1},{0,0},{1,0}},
    }
    if not blocks[letter] then return end
    for _, b in ipairs(blocks[letter]) do
        place(parent, { Size = Vector3.new(4, 4, 4), CFrame = CFrame.new(pos + Vector3.new(b[1] * 5.5, b[2] * 5.5, 0)), Material = Enum.Material.Neon, Color = color, Transparency = 0.12 })
    end
end

local function buildCave()
    if not caveFolder then
        local F = Instance.new("Folder")
        F.Name = "SonicCave"
        F.Parent = workspace
        caveFolder = F
        caveA(F)
        caveB(F)
        local B = CAVE_POS
        local tp = B + Vector3.new(-30, groundY(B, 4), -46)
        makeLetter(F, "S", tp + Vector3.new(0, 0, 0), CYAN)
        makeLetter(F, "O", tp + Vector3.new(19, 0, 0), CYAN)
        makeLetter(F, "N", tp + Vector3.new(38, 0, 0), CYAN)
        makeLetter(F, "I", tp + Vector3.new(58, 0, 0), CYAN)
        makeLetter(F, "C", tp + Vector3.new(72, 0, 0), CYAN)
        for i = 0, 7 do
            local a = (i / 8) * math.pi * 2
            place(F, { Size = Vector3.new(3, 10 + (i % 3) * 4, 3), CFrame = CFrame.new(B + Vector3.new(math.cos(a) * 70, groundY(B, 5), math.sin(a) * 70)) * CFrame.Angles(math.rad(6), a, math.rad(-6)), Material = Enum.Material.Glass, Color = GLASS, Transparency = 0.32 })
        end
        local anchor = place(F, { Size = Vector3.new(4, 4, 4), CFrame = CFrame.new(B + Vector3.new(0, groundY(B, 2), 88)), Material = Enum.Material.Neon, Color = MINT, Transparency = 0.6 })
        anchor.Name = "GateAnchor"
        gateAnchors.cave = anchor
        flyIn(grabParts(F), 1.2)
    end
    DEST = "cave"
    enterPlace("cave")
end
UI.buildCave = buildCave
-- >>>>>>>>>> 第 20 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 21 段开始 <<<<<<<<<<
-- S O N I C | 作者: 李佳 (yuh5710t) | 第 21 段 / 24
-- 本段: 森林秘境 加料 A, 地形, 24 棵树, 灌木, 蘑菇圈, 小溪, 木桥, 石板小径
local function forestA(F)
    local B = FOREST_POS
    -- 草地圆台 + 外圈深色岩边
    place(F, { Shape = Enum.PartType.Cylinder, Size = Vector3.new(10, 300, 300), CFrame = CFrame.new(B + Vector3.new(0, groundY(B, -8), 0)) * CFrame.Angles(0, 0, math.pi * 0.5), Material = Enum.Material.Grass, Color = MOSS })
    place(F, { Shape = Enum.PartType.Cylinder, Size = Vector3.new(6, 320, 320), CFrame = CFrame.new(B + Vector3.new(0, groundY(B, -14), 0)) * CFrame.Angles(0, 0, math.pi * 0.5), Material = Enum.Material.Rock, Color = DARKROCK })

    -- 24 棵树, 高低错落, 树根压进地面; 树冠用三层方块叠, 不悬空
    for i = 0, 23 do
        local a = (i / 24) * math.pi * 2
        local r = 92 + (i % 4) * 12
        local x = math.cos(a) * r
        local z = math.sin(a) * r
        local h = 18 + (i % 5) * 4
        place(F, { Size = Vector3.new(6, h, 6), CFrame = CFrame.new(B + Vector3.new(x, groundY(B, h * 0.5 - 2), z)), Material = Enum.Material.Wood, Color = BARK })
        for j = 0, 2 do
            local w = 20 - j * 5
            place(F, { Size = Vector3.new(w, 5, w), CFrame = CFrame.new(B + Vector3.new(x, groundY(B, h + j * 5), z)), Material = Enum.Material.Grass, Color = Color3.fromRGB(48 + j * 8, 100 + j * 10, 56) })
        end
    end

    -- 加料: 灌木丛 16 组, 每组 3 块矮方块, 全贴地
    for i = 0, 15 do
        local a = (i / 16) * math.pi * 2 + 0.2
        local r = 58 + (i % 3) * 9
        for j = 0, 2 do
            place(F, { Size = Vector3.new(5, 4 + j, 5), CFrame = CFrame.new(B + Vector3.new(math.cos(a) * r + j * 3, groundY(B, 2), math.sin(a) * r)), Material = Enum.Material.Grass, Color = Color3.fromRGB(56, 118, 62) })
        end
    end

    -- 加料: 蘑菇圈, 白柄红伞 12 只, 贴地
    for i = 0, 11 do
        local a = (i / 12) * math.pi * 2
        local x = math.cos(a) * 40
        local z = math.sin(a) * 40
        place(F, { Size = Vector3.new(2, 4, 2), CFrame = CFrame.new(B + Vector3.new(x, groundY(B, 2), z)), Material = Enum.Material.Marble, Color = WHITE })
        place(F, { Shape = Enum.PartType.Ball, Size = Vector3.new(6, 3, 6), CFrame = CFrame.new(B + Vector3.new(x, groundY(B, 5), z)), Material = Enum.Material.Neon, Color = Color3.fromRGB(220, 80, 90), Transparency = 0.1 })
    end

    -- 加料: 小溪玻璃带 + 两岸石块 + 木桥
    for i = -7, 7 do
        place(F, { Size = Vector3.new(12, 1, 10), CFrame = CFrame.new(B + Vector3.new(i * 12, groundY(B, 0), 62)), Material = Enum.Material.Glass, Color = GLASS, Transparency = 0.35 })
        place(F, { Size = Vector3.new(3, 3, 4), CFrame = CFrame.new(B + Vector3.new(i * 12, groundY(B, 1), 55)), Material = Enum.Material.Rock, Color = SLATE })
        place(F, { Size = Vector3.new(3, 3, 4), CFrame = CFrame.new(B + Vector3.new(i * 12, groundY(B, 1), 69)), Material = Enum.Material.Rock, Color = SLATE })
    end
    for i = -3, 3 do
        place(F, { Size = Vector3.new(4, 2, 20), CFrame = CFrame.new(B + Vector3.new(i * 5, groundY(B, 3), 62)), Material = Enum.Material.Wood, Color = BARK })
    end

    -- 石板小径, 从落脚点一路铺到营地
    for i = 0, 13 do
        place(F, { Size = Vector3.new(10, 1, 8), CFrame = CFrame.new(B + Vector3.new(0, groundY(B, 1), 48 - i * 8)), Material = Enum.Material.Rock, Color = Color3.fromRGB(120, 124, 138) })
    end
end
UI.forestA = forestA
-- >>>>>>>>>> 第 21 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 22 段开始 <<<<<<<<<<
-- S O N I C | 作者: 李佳 (yuh5710t) | 第 22 段 / 24
-- 本段: 森林秘境 加料 B, 篝火, 睡袋, 帐篷, 晾衣木架, 木桩凳, 柴堆, 锅架, 石碑, 萤火虫
local function forestB(F)
    local B = FOREST_POS
    local CX, CZ = 0, -18

    -- 篝火: 石圈 + 交叉木柴 + 5 块火焰方块 + 暖光, 全贴地
    for i = 0, 9 do
        local a = (i / 10) * math.pi * 2
        place(F, { Size = Vector3.new(4, 3, 4), CFrame = CFrame.new(B + Vector3.new(CX + math.cos(a) * 9, groundY(B, 1), CZ + math.sin(a) * 9)), Material = Enum.Material.Rock, Color = SLATE })
    end
    for i = 0, 3 do
        local a = (i / 4) * math.pi
        place(F, { Size = Vector3.new(3, 3, 13), CFrame = CFrame.new(B + Vector3.new(CX, groundY(B, 2), CZ)) * CFrame.Angles(0, a, 0), Material = Enum.Material.Wood, Color = BARK })
    end
    local flames = {}
    for i = 0, 4 do
        local p = place(F, { Size = Vector3.new(3, 6 + i, 3), CFrame = CFrame.new(B + Vector3.new(CX + (i - 2) * 1.5, groundY(B, 6), CZ)), Material = Enum.Material.Neon, Color = EMBER, Transparency = 0.15 })
        table.insert(flames, p)
    end
    local fireLight = addLight(F, flames[1], EMBER, 46, 3)

    -- 睡袋: 你想不起名那个, 旁边还配了帐篷和晾衣木架
    place(F, { Size = Vector3.new(8, 2, 18), CFrame = CFrame.new(B + Vector3.new(-18, groundY(B, 1), CZ + 6)), Material = Enum.Material.Fabric, Color = Color3.fromRGB(70, 110, 160) })
    place(F, { Size = Vector3.new(7, 3, 4), CFrame = CFrame.new(B + Vector3.new(-18, groundY(B, 3), CZ + 14)), Material = Enum.Material.Fabric, Color = Color3.fromRGB(90, 130, 180) })

    -- 帐篷: 两块斜板 + 门帘 + 地钉
    for s = -1, 1, 2 do
        place(F, { Size = Vector3.new(2, 18, 22), CFrame = CFrame.new(B + Vector3.new(22 + s * 7, groundY(B, 9), CZ)) * CFrame.Angles(0, 0, s * math.rad(28)), Material = Enum.Material.Fabric, Color = Color3.fromRGB(120, 96, 70) })
    end
    place(F, { Size = Vector3.new(3, 12, 12), CFrame = CFrame.new(B + Vector3.new(22, groundY(B, 6), CZ + 11)), Material = Enum.Material.Fabric, Color = Color3.fromRGB(90, 72, 54) })

    -- 晾衣木架: 两根立柱 + 横杆 + 三块布
    for s = -1, 1, 2 do
        place(F, { Size = Vector3.new(2, 14, 2), CFrame = CFrame.new(B + Vector3.new(-34 + s * 8, groundY(B, 7), CZ - 6)), Material = Enum.Material.Wood, Color = BARK })
    end
    place(F, { Size = Vector3.new(18, 2, 2), CFrame = CFrame.new(B + Vector3.new(-34, groundY(B, 14), CZ - 6)), Material = Enum.Material.Wood, Color = BARK })
    for i = -1, 1 do
        place(F, { Size = Vector3.new(4, 8, 1), CFrame = CFrame.new(B + Vector3.new(-34 + i * 5, groundY(B, 9), CZ - 5)), Material = Enum.Material.Fabric, Color = Color3.fromRGB(180, 170, 150) })
    end

    -- 加料: 木桩坐凳 4 张, 围着篝火
    for i = 0, 3 do
        local a = (i / 4) * math.pi * 2 + math.pi / 4
        place(F, { Shape = Enum.PartType.Cylinder, Size = Vector3.new(6, 7, 7), CFrame = CFrame.new(B + Vector3.new(CX + math.cos(a) * 15, groundY(B, 3.5), CZ + math.sin(a) * 15)) * CFrame.Angles(0, 0, math.pi * 0.5), Material = Enum.Material.Wood, Color = BARK })
    end

    -- 加料: 柴堆 + 锅架 + 石碑 + 树上小灯
    for j = 0, 4 do
        place(F, { Size = Vector3.new(2, 2, 11), CFrame = CFrame.new(B + Vector3.new(12, groundY(B, 1 + j * 2), CZ - 8)) * CFrame.Angles(0, j * 0.3, 0), Material = Enum.Material.Wood, Color = BARK })
    end
    for s = -1, 1, 2 do
        place(F, { Size = Vector3.new(2, 12, 2), CFrame = CFrame.new(B + Vector3.new(CX + s * 4, groundY(B, 6), CZ - 4)), Material = Enum.Material.Metal, Color = Color3.fromRGB(90, 94, 110) })
    end
    place(F, { Size = Vector3.new(10, 2, 2), CFrame = CFrame.new(B + Vector3.new(CX, groundY(B, 12), CZ - 4)), Material = Enum.Material.Metal, Color = Color3.fromRGB(90, 94, 110) })
    place(F, { Shape = Enum.PartType.Cylinder, Size = Vector3.new(6, 8, 8), CFrame = CFrame.new(B + Vector3.new(CX, groundY(B, 9), CZ - 4)) * CFrame.Angles(0, 0, math.pi * 0.5), Material = Enum.Material.Metal, Color = Color3.fromRGB(70, 74, 88) })
    place(F, { Size = Vector3.new(10, 16, 3), CFrame = CFrame.new(B + Vector3.new(-44, groundY(B, 8), CZ + 20)), Material = Enum.Material.Slate, Color = SLATE })
    for i = 0, 5 do
        local a = (i / 6) * math.pi * 2
        place(F, { Size = Vector3.new(3, 3, 3), CFrame = CFrame.new(B + Vector3.new(math.cos(a) * 96, groundY(B, 26), math.sin(a) * 96)), Material = Enum.Material.Neon, Color = EMBER, Transparency = 0.3 })
    end

    -- 加料: 18 只萤火虫分高低层缓慢飘, 全在场景里不贴玩家
    local bugs = {}
    for i = 0, 17 do
        local a = (i / 18) * math.pi * 2
        local r = 26 + (i % 5) * 12
        local p = place(F, { Shape = Enum.PartType.Ball, Size = Vector3.new(2, 2, 2), CFrame = CFrame.new(B + Vector3.new(math.cos(a) * r, groundY(B, 6 + (i % 4) * 5), CZ + math.sin(a) * r)), Material = Enum.Material.Neon, Color = Color3.fromRGB(210, 255, 140), Transparency = 0.2 })
        table.insert(bugs, { part = p, base = p.CFrame, phase = i })
    end
    return flames, fireLight, bugs
end
UI.forestB = forestB
-- >>>>>>>>>> 第 22 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 23 段开始 <<<<<<<<<<
-- S O N I C | 作者: 李佳 (yuh5710t) | 第 23 段 / 24
-- 本段: 篝火可拨弄(点燃/熄灭), 萤火虫缓慢飘, 森林返回门锚点, 总装
local function buildForest()
    if not forestFolder then
        local F = Instance.new("Folder")
        F.Name = "SonicForest"
        F.Parent = workspace
        forestFolder = F
        forestA(F)
        local flames, fireLight, bugs = forestB(F)
        local B = FOREST_POS

        local anchor = place(F, { Size = Vector3.new(4, 4, 4), CFrame = CFrame.new(B + Vector3.new(0, groundY(B, 2), 92)), Material = Enum.Material.Neon, Color = MINT, Transparency = 0.6 })
        anchor.Name = "GateAnchor"
        gateAnchors.forest = anchor

        -- 篝火拨弄: 点一下熄, 再点着, 火焰方块缩放 + 灯亮度
        local lit = true
        local prompt = Instance.new("ProximityPrompt")
        prompt.ActionText = "拨弄篝火"
        prompt.ObjectText = "营地篝火"
        prompt.HoldDuration = 0
        prompt.MaxActivationDistance = 14
        prompt.Parent = flames[1]
        prompt.Triggered:Connect(function()
            lit = not lit
            for _, p in ipairs(flames) do
                TweenService:Create(p, TweenInfo.new(0.4), {
                    Transparency = lit and 0.15 or 0.9,
                }):Play()
            end
            if fireLight then fireLight.Brightness = lit and 3 or 0 end
            rowState.Text = lit and "状态: 篝火又旺了" or "状态: 篝火熄了"
        end)

        -- 萤火虫缓慢飘, 只动场景物件, 玩家身上不生成任何东西
        task.spawn(function()
            local t = 0
            while F and F.Parent do
                t = t + 0.05
                for _, b in ipairs(bugs) do
                    local sway = Vector3.new(math.sin(t + b.phase) * 3, math.cos(t * 0.7 + b.phase) * 2, math.sin(t * 0.8 + b.phase) * 3)
                    b.part.CFrame = b.base + sway
                end
                task.wait(0.06)
            end
        end)

        flyIn(grabParts(F), 1.3)
    end
    DEST = "forest"
    enterPlace("forest")
end
UI.buildForest = buildForest
-- >>>>>>>>>> 第 23 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 24 段开始 <<<<<<<<<<
-- S O N I C | 作者: 李佳 (yuh5710t) | 第 24 段 / 24
-- 本段: 收起动画(门先收/三地散开/回传原位), 收尾, 启动即开菜单
-- 注意: 圆球点击绑定已在第 2 段就地完成, 这里不再重复绑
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

UI.returnHome = function()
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
    if hrp then freezeChar(false) end
    inside = false
    checked = false
    nearFired = false
    gateCooldown = tick()
    checkBtn.Text = "[ ] 点我打勾"
    checkBtn.BackgroundColor3 = Color3.fromRGB(42, 46, 64)
    rowState.Text = "状态: 已回到原位"
    UI.open()
    busy = false
end

-- 收尾: 启动就把菜单开出来, 圆球点击在第 2 段已经连好, 断了也能点
print("S O N I C | 作者 李佳 (yuh5710t) | 24 段已载入")
UI.refresh()
UI.open()
-- >>>>>>>>>> 第 24 段结束 / 全部完成 <<<<<<<<<<
