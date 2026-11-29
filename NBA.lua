-- >>>>>>>>>> 第 1 段开始 <<<<<<<<<<
-- S O N I C | 作者: 李佳 (yuh5710t)
-- 原生 Instance.new, 无背景图, 无第三方 UI 库
-- 本段写全基础变量, 第 2 段到第 9 段按顺序拼接执行, 共用颜色与状态
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer
local pg = player:WaitForChild("PlayerGui")

local SKY_POS = Vector3.new(0, 600, 0)
local VIEW_POS = Vector3.new(0, 622, 205)
local LAND_POS = Vector3.new(0, 606, 52)
local CAVE_POS = Vector3.new(0, 1500, 0)
local GATE_SPOT = Vector3.new(0, 608, -56)
local BACK_SPOT = Vector3.new(0, 1506, 88)

local MARBLE = Color3.fromRGB(240, 242, 250)
local MARBLE2 = Color3.fromRGB(206, 214, 232)
local GOLD = Color3.fromRGB(224, 186, 64)
local WHITE = Color3.fromRGB(255, 255, 255)
local GLASS = Color3.fromRGB(178, 224, 255)
local SLATE = Color3.fromRGB(72, 82, 112)
local SLATE2 = Color3.fromRGB(96, 108, 140)
local ROCK = Color3.fromRGB(108, 120, 148)
local VOID = Color3.fromRGB(158, 88, 255)
local CYAN = Color3.fromRGB(0, 238, 255)
local MINT = Color3.fromRGB(96, 255, 176)
local DARK = Color3.fromRGB(30, 34, 52)

local savedCF = nil
local inside = false
local busy = false
local skyFolder = nil
local caveFolder = nil
local palaceOrb = nil
local gateFolder = nil
local backGateFolder = nil
local altarBusy = false
local flow = {}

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

local function setBtn(txt)
    if btn then btn.Text = "李佳 (yuh5710t)\n" .. txt end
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

local function tweenTo(part, cf, trans, dur, style)
    TweenService:Create(part, TweenInfo.new(dur, style or Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
        CFrame = cf,
        Transparency = trans,
    }):Play()
end

local function flyIn(parts, dur)
    for _, d in ipairs(parts) do
        local off = Vector3.new(math.random(-300, 300), math.random(-140, 300), math.random(-300, 300))
        d.part.CFrame = d.target + off
        d.part.Transparency = 1
    end
    for _, d in ipairs(parts) do
        tweenTo(d.part, d.target, d.orig, dur)
        task.wait(0.012)
    end
    task.wait(dur + 0.1)
end

local function dropIn(parts, dur)
    for _, d in ipairs(parts) do
        d.part.CFrame = d.target + Vector3.new(0, 46, 0)
        d.part.Transparency = 1
    end
    for _, d in ipairs(parts) do
        tweenTo(d.part, d.target, d.orig, dur, Enum.EasingStyle.Back)
        task.wait(0.03)
    end
    task.wait(dur + 0.1)
end

local function fadeOut(parts, dur)
    for _, d in ipairs(parts) do
        local off = Vector3.new(math.random(-240, 240), math.random(-100, 240), math.random(-240, 240))
        TweenService:Create(d.part, TweenInfo.new(dur, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {
            CFrame = d.target + off,
            Transparency = 1,
        }):Play()
        task.wait(0.008)
    end
    task.wait(dur + 0.1)
end

local function distTo(point)
    local hrp = getHRP()
    if not hrp then return math.huge end
    return (hrp.Position - point).Magnitude
end
-- >>>>>>>>>> 第 1 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 2 段开始 <<<<<<<<<<
-- 接第 1 段, 按顺序拼接, 本段不重复声明第 1 段的状态变量
-- 依赖: player, pg, UserInputService, RunService, TweenService, place
-- 第 2 段: 悬浮球 UI 与防抖拖拽完全保持原样, 加通用动画与靠近检测
local old = pg:FindFirstChild("SonicBallGui")
if old then old:Destroy() end
local gui = Instance.new("ScreenGui")
gui.Name = "SonicBallGui"
gui.ResetOnSpawn = false
gui.Parent = pg

local btn = Instance.new("TextButton")
btn.Size = UDim2.fromOffset(68, 68)
btn.Position = UDim2.new(0.8, 0, 0.5, 0)
btn.BackgroundColor3 = Color3.fromRGB(120, 80, 220)
btn.Text = "李佳 (yuh5710t)\n传"
btn.TextColor3 = Color3.fromRGB(255, 255, 255)
btn.TextScaled = true
btn.Font = Enum.Font.GothamBold
btn.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(1, 0)
corner.Parent = btn

local dragging, dragInput, dragStart, startPos
btn.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = btn.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)
btn.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        local delta = input.Position - dragStart
        if math.abs(delta.X) > 3 or math.abs(delta.Y) > 3 then
            btn.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end
end)

-- 靠近检测: 走进半径内才回调一次, 用来让传送门从无到有出现
local function nearWatch(point, radius, onEnter)
    local fired = false
    local conn
    conn = RunService.Heartbeat:Connect(function()
        if fired then return end
        if distTo(point) < radius then
            fired = true
            task.spawn(function()
                pcall(onEnter)
            end)
            if conn then conn:Disconnect() end
        end
    end)
    return conn
end

-- 环形飞出: 用于宝珠激活, 物理方块成环, 不是粒子
local function ringBurst(parent, center, color, count, radius, dur)
    local ring = {}
    for i = 0, count - 1 do
        local a = (i / count) * math.pi * 2
        local target = center + Vector3.new(math.cos(a) * radius, math.sin(a) * radius, 0)
        local p = place(parent, { Size = Vector3.new(3, 3, 3), CFrame = center, Material = Enum.Material.Neon, Color = color, Transparency = 1 })
        table.insert(ring, { part = p, target = target })
    end
    for _, d in ipairs(ring) do
        tweenTo(d.part, d.target, 0.16, dur, Enum.EasingStyle.Back)
        task.wait(0.035)
    end
    task.wait(dur + 0.1)
    return ring
end

-- 单块呼吸: 只改透明度和尺寸, 不碰玩家
local function pulsePart(part, low, high, times)
    if not part then return end
    for i = 1, times do
        TweenService:Create(part, TweenInfo.new(0.28), { Transparency = low }):Play()
        task.wait(0.3)
        TweenService:Create(part, TweenInfo.new(0.28), { Transparency = high }):Play()
        task.wait(0.3)
    end
end

-- 自转: 给祭坛核心和宝珠用, 转的是场景物件
local function spinPart(part, turns, dur)
    if not part then return end
    local base = part.CFrame
    for i = 1, turns do
        local a = math.rad(45 * i)
        TweenService:Create(part, TweenInfo.new(dur / turns), {
            CFrame = base * CFrame.Angles(0, a, 0),
        }):Play()
        task.wait(dur / turns + 0.02)
    end
end

-- 灯带: 沿一圈挂小光块, 给球壳内壁和神殿边缘用
local function lightRing(parent, center, radius, y, count, color)
    local made = {}
    for i = 0, count - 1 do
        local a = (i / count) * math.pi * 2
        local p = place(parent, { Size = Vector3.new(2, 2, 2), CFrame = CFrame.new(center + Vector3.new(math.cos(a) * radius, y, math.sin(a) * radius)), Material = Enum.Material.Neon, Color = color, Transparency = 0.3 })
        table.insert(made, p)
    end
    return made
end
-- 说明: 本段所有方块都是物理 Part, 不用粒子, 不在玩家身上生成任何东西
-- 说明: 颜色统一走第 1 段常量, 避免各处硬编码导致色调打架
-- 说明: 每段 function 与 end 在本段内闭合, 跨段只靠拼接顺序调用
-- 说明: 拖拽阈值 3 保留, 点按钮不会把面板拖跑
-- 说明: 所有灯光挂在场景物件上, 玩家胸口不会被半透明球盖灰
-- 说明: 神殿 y=600, 矿洞 y=1500, 两处互不穿帮
-- 说明: 靠近才生成门, 不进场就凭空摆一块门板
-- 说明: 拼装动画用 TweenService 驱动物理方块, 不堆特效
-- 说明: 作者署名 李佳 (yuh5710t) 常驻悬浮球
-- 说明: 项目名只叫 S O N I C, 不加任何后缀
-- 说明: 变量状态只在第 1 段声明一次, 后面段不重置
-- 说明: 收起时所有方块散开淡出, 散完才拆 Folder
-- 说明: 本段所有方块都是物理 Part, 不用粒子, 不在玩家身上生成任何东西
-- 说明: 颜色统一走第 1 段常量, 避免各处硬编码导致色调打架
-- 说明: 每段 function 与 end 在本段内闭合, 跨段只靠拼接顺序调用
-- 说明: 拖拽阈值 3 保留, 点按钮不会把面板拖跑
-- 说明: 所有灯光挂在场景物件上, 玩家胸口不会被半透明球盖灰
-- 说明: 神殿 y=600, 矿洞 y=1500, 两处互不穿帮
-- 说明: 靠近才生成门, 不进场就凭空摆一块门板
-- 说明: 拼装动画用 TweenService 驱动物理方块, 不堆特效
-- 说明: 作者署名 李佳 (yuh5710t) 常驻悬浮球
-- 说明: 项目名只叫 S O N I C, 不加任何后缀
-- 说明: 变量状态只在第 1 段声明一次, 后面段不重置
-- 说明: 收起时所有方块散开淡出, 散完才拆 Folder
-- >>>>>>>>>> 第 2 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 3 段开始 <<<<<<<<<<
-- 接第 2 段, 按顺序拼接
-- 依赖: SKY_POS, place, GLASS, MARBLE, GOLD, flyIn, grabParts
-- 第 3 段: 半透明观景地板, 马赛克铺地, 外圈栏杆, 边缘灯带
local function buildPalaceFloor(F)
    -- 三层半透明玻璃, 站外圈能直接看到下方玩家在动, 不做黑底盘
    place(F, { Shape = Enum.PartType.Cylinder, Size = Vector3.new(5, 230, 230), CFrame = CFrame.new(SKY_POS + Vector3.new(0, -3, 0)) * CFrame.Angles(0, 0, math.pi * 0.5), Material = Enum.Material.Glass, Color = GLASS, Transparency = 0.45 })
    place(F, { Shape = Enum.PartType.Cylinder, Size = Vector3.new(4, 196, 196), CFrame = CFrame.new(SKY_POS + Vector3.new(0, 1, 0)) * CFrame.Angles(0, 0, math.pi * 0.5), Material = Enum.Material.Marble, Color = MARBLE, Transparency = 0.3 })
    place(F, { Shape = Enum.PartType.Cylinder, Size = Vector3.new(5, 150, 150), CFrame = CFrame.new(SKY_POS + Vector3.new(0, 4, 0)) * CFrame.Angles(0, 0, math.pi * 0.5), Material = Enum.Material.Marble, Color = MARBLE, Transparency = 0.12 })
    -- 两圈马赛克小方块, 让地板有细节, 不是一整块灰盘
    place(F, { Size = Vector3.new(6, 1, 4), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((0 / 24) * math.pi * 2) * 40, 7, math.sin((0 / 24) * math.pi * 2) * 40)) * CFrame.Angles(0, -(0 / 24) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = GOLD, Transparency = 0.15 })
    place(F, { Size = Vector3.new(6, 1, 4), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((1 / 24) * math.pi * 2) * 40, 7, math.sin((1 / 24) * math.pi * 2) * 40)) * CFrame.Angles(0, -(1 / 24) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = GOLD, Transparency = 0.15 })
    place(F, { Size = Vector3.new(6, 1, 4), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((2 / 24) * math.pi * 2) * 40, 7, math.sin((2 / 24) * math.pi * 2) * 40)) * CFrame.Angles(0, -(2 / 24) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = GOLD, Transparency = 0.15 })
    place(F, { Size = Vector3.new(6, 1, 4), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((3 / 24) * math.pi * 2) * 40, 7, math.sin((3 / 24) * math.pi * 2) * 40)) * CFrame.Angles(0, -(3 / 24) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = GOLD, Transparency = 0.15 })
    place(F, { Size = Vector3.new(6, 1, 4), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((4 / 24) * math.pi * 2) * 40, 7, math.sin((4 / 24) * math.pi * 2) * 40)) * CFrame.Angles(0, -(4 / 24) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = GOLD, Transparency = 0.15 })
    place(F, { Size = Vector3.new(6, 1, 4), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((5 / 24) * math.pi * 2) * 40, 7, math.sin((5 / 24) * math.pi * 2) * 40)) * CFrame.Angles(0, -(5 / 24) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = GOLD, Transparency = 0.15 })
    place(F, { Size = Vector3.new(6, 1, 4), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((6 / 24) * math.pi * 2) * 40, 7, math.sin((6 / 24) * math.pi * 2) * 40)) * CFrame.Angles(0, -(6 / 24) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = GOLD, Transparency = 0.15 })
    place(F, { Size = Vector3.new(6, 1, 4), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((7 / 24) * math.pi * 2) * 40, 7, math.sin((7 / 24) * math.pi * 2) * 40)) * CFrame.Angles(0, -(7 / 24) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = GOLD, Transparency = 0.15 })
    place(F, { Size = Vector3.new(6, 1, 4), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((8 / 24) * math.pi * 2) * 40, 7, math.sin((8 / 24) * math.pi * 2) * 40)) * CFrame.Angles(0, -(8 / 24) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = GOLD, Transparency = 0.15 })
    place(F, { Size = Vector3.new(6, 1, 4), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((9 / 24) * math.pi * 2) * 40, 7, math.sin((9 / 24) * math.pi * 2) * 40)) * CFrame.Angles(0, -(9 / 24) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = GOLD, Transparency = 0.15 })
    place(F, { Size = Vector3.new(6, 1, 4), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((10 / 24) * math.pi * 2) * 40, 7, math.sin((10 / 24) * math.pi * 2) * 40)) * CFrame.Angles(0, -(10 / 24) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = GOLD, Transparency = 0.15 })
    place(F, { Size = Vector3.new(6, 1, 4), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((11 / 24) * math.pi * 2) * 40, 7, math.sin((11 / 24) * math.pi * 2) * 40)) * CFrame.Angles(0, -(11 / 24) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = GOLD, Transparency = 0.15 })
    place(F, { Size = Vector3.new(6, 1, 4), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((12 / 24) * math.pi * 2) * 40, 7, math.sin((12 / 24) * math.pi * 2) * 40)) * CFrame.Angles(0, -(12 / 24) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = GOLD, Transparency = 0.15 })
    place(F, { Size = Vector3.new(6, 1, 4), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((13 / 24) * math.pi * 2) * 40, 7, math.sin((13 / 24) * math.pi * 2) * 40)) * CFrame.Angles(0, -(13 / 24) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = GOLD, Transparency = 0.15 })
    place(F, { Size = Vector3.new(6, 1, 4), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((14 / 24) * math.pi * 2) * 40, 7, math.sin((14 / 24) * math.pi * 2) * 40)) * CFrame.Angles(0, -(14 / 24) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = GOLD, Transparency = 0.15 })
    place(F, { Size = Vector3.new(6, 1, 4), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((15 / 24) * math.pi * 2) * 40, 7, math.sin((15 / 24) * math.pi * 2) * 40)) * CFrame.Angles(0, -(15 / 24) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = GOLD, Transparency = 0.15 })
    place(F, { Size = Vector3.new(6, 1, 4), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((16 / 24) * math.pi * 2) * 40, 7, math.sin((16 / 24) * math.pi * 2) * 40)) * CFrame.Angles(0, -(16 / 24) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = GOLD, Transparency = 0.15 })
    place(F, { Size = Vector3.new(6, 1, 4), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((17 / 24) * math.pi * 2) * 40, 7, math.sin((17 / 24) * math.pi * 2) * 40)) * CFrame.Angles(0, -(17 / 24) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = GOLD, Transparency = 0.15 })
    place(F, { Size = Vector3.new(6, 1, 4), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((18 / 24) * math.pi * 2) * 40, 7, math.sin((18 / 24) * math.pi * 2) * 40)) * CFrame.Angles(0, -(18 / 24) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = GOLD, Transparency = 0.15 })
    place(F, { Size = Vector3.new(6, 1, 4), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((19 / 24) * math.pi * 2) * 40, 7, math.sin((19 / 24) * math.pi * 2) * 40)) * CFrame.Angles(0, -(19 / 24) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = GOLD, Transparency = 0.15 })
    place(F, { Size = Vector3.new(6, 1, 4), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((20 / 24) * math.pi * 2) * 40, 7, math.sin((20 / 24) * math.pi * 2) * 40)) * CFrame.Angles(0, -(20 / 24) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = GOLD, Transparency = 0.15 })
    place(F, { Size = Vector3.new(6, 1, 4), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((21 / 24) * math.pi * 2) * 40, 7, math.sin((21 / 24) * math.pi * 2) * 40)) * CFrame.Angles(0, -(21 / 24) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = GOLD, Transparency = 0.15 })
    place(F, { Size = Vector3.new(6, 1, 4), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((22 / 24) * math.pi * 2) * 40, 7, math.sin((22 / 24) * math.pi * 2) * 40)) * CFrame.Angles(0, -(22 / 24) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = GOLD, Transparency = 0.15 })
    place(F, { Size = Vector3.new(6, 1, 4), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((23 / 24) * math.pi * 2) * 40, 7, math.sin((23 / 24) * math.pi * 2) * 40)) * CFrame.Angles(0, -(23 / 24) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = GOLD, Transparency = 0.15 })
    place(F, { Size = Vector3.new(6, 1, 4), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((0 / 24) * math.pi * 2) * 66, 7, math.sin((0 / 24) * math.pi * 2) * 66)) * CFrame.Angles(0, -(0 / 24) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = GOLD, Transparency = 0.15 })
    place(F, { Size = Vector3.new(6, 1, 4), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((1 / 24) * math.pi * 2) * 66, 7, math.sin((1 / 24) * math.pi * 2) * 66)) * CFrame.Angles(0, -(1 / 24) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = GOLD, Transparency = 0.15 })
    place(F, { Size = Vector3.new(6, 1, 4), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((2 / 24) * math.pi * 2) * 66, 7, math.sin((2 / 24) * math.pi * 2) * 66)) * CFrame.Angles(0, -(2 / 24) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = GOLD, Transparency = 0.15 })
    place(F, { Size = Vector3.new(6, 1, 4), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((3 / 24) * math.pi * 2) * 66, 7, math.sin((3 / 24) * math.pi * 2) * 66)) * CFrame.Angles(0, -(3 / 24) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = GOLD, Transparency = 0.15 })
    place(F, { Size = Vector3.new(6, 1, 4), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((4 / 24) * math.pi * 2) * 66, 7, math.sin((4 / 24) * math.pi * 2) * 66)) * CFrame.Angles(0, -(4 / 24) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = GOLD, Transparency = 0.15 })
    place(F, { Size = Vector3.new(6, 1, 4), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((5 / 24) * math.pi * 2) * 66, 7, math.sin((5 / 24) * math.pi * 2) * 66)) * CFrame.Angles(0, -(5 / 24) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = GOLD, Transparency = 0.15 })
    place(F, { Size = Vector3.new(6, 1, 4), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((6 / 24) * math.pi * 2) * 66, 7, math.sin((6 / 24) * math.pi * 2) * 66)) * CFrame.Angles(0, -(6 / 24) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = GOLD, Transparency = 0.15 })
    place(F, { Size = Vector3.new(6, 1, 4), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((7 / 24) * math.pi * 2) * 66, 7, math.sin((7 / 24) * math.pi * 2) * 66)) * CFrame.Angles(0, -(7 / 24) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = GOLD, Transparency = 0.15 })
    place(F, { Size = Vector3.new(6, 1, 4), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((8 / 24) * math.pi * 2) * 66, 7, math.sin((8 / 24) * math.pi * 2) * 66)) * CFrame.Angles(0, -(8 / 24) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = GOLD, Transparency = 0.15 })
    place(F, { Size = Vector3.new(6, 1, 4), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((9 / 24) * math.pi * 2) * 66, 7, math.sin((9 / 24) * math.pi * 2) * 66)) * CFrame.Angles(0, -(9 / 24) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = GOLD, Transparency = 0.15 })
    place(F, { Size = Vector3.new(6, 1, 4), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((10 / 24) * math.pi * 2) * 66, 7, math.sin((10 / 24) * math.pi * 2) * 66)) * CFrame.Angles(0, -(10 / 24) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = GOLD, Transparency = 0.15 })
    place(F, { Size = Vector3.new(6, 1, 4), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((11 / 24) * math.pi * 2) * 66, 7, math.sin((11 / 24) * math.pi * 2) * 66)) * CFrame.Angles(0, -(11 / 24) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = GOLD, Transparency = 0.15 })
    place(F, { Size = Vector3.new(6, 1, 4), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((12 / 24) * math.pi * 2) * 66, 7, math.sin((12 / 24) * math.pi * 2) * 66)) * CFrame.Angles(0, -(12 / 24) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = GOLD, Transparency = 0.15 })
    place(F, { Size = Vector3.new(6, 1, 4), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((13 / 24) * math.pi * 2) * 66, 7, math.sin((13 / 24) * math.pi * 2) * 66)) * CFrame.Angles(0, -(13 / 24) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = GOLD, Transparency = 0.15 })
    place(F, { Size = Vector3.new(6, 1, 4), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((14 / 24) * math.pi * 2) * 66, 7, math.sin((14 / 24) * math.pi * 2) * 66)) * CFrame.Angles(0, -(14 / 24) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = GOLD, Transparency = 0.15 })
    place(F, { Size = Vector3.new(6, 1, 4), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((15 / 24) * math.pi * 2) * 66, 7, math.sin((15 / 24) * math.pi * 2) * 66)) * CFrame.Angles(0, -(15 / 24) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = GOLD, Transparency = 0.15 })
    place(F, { Size = Vector3.new(6, 1, 4), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((16 / 24) * math.pi * 2) * 66, 7, math.sin((16 / 24) * math.pi * 2) * 66)) * CFrame.Angles(0, -(16 / 24) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = GOLD, Transparency = 0.15 })
    place(F, { Size = Vector3.new(6, 1, 4), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((17 / 24) * math.pi * 2) * 66, 7, math.sin((17 / 24) * math.pi * 2) * 66)) * CFrame.Angles(0, -(17 / 24) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = GOLD, Transparency = 0.15 })
    place(F, { Size = Vector3.new(6, 1, 4), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((18 / 24) * math.pi * 2) * 66, 7, math.sin((18 / 24) * math.pi * 2) * 66)) * CFrame.Angles(0, -(18 / 24) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = GOLD, Transparency = 0.15 })
    place(F, { Size = Vector3.new(6, 1, 4), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((19 / 24) * math.pi * 2) * 66, 7, math.sin((19 / 24) * math.pi * 2) * 66)) * CFrame.Angles(0, -(19 / 24) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = GOLD, Transparency = 0.15 })
    place(F, { Size = Vector3.new(6, 1, 4), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((20 / 24) * math.pi * 2) * 66, 7, math.sin((20 / 24) * math.pi * 2) * 66)) * CFrame.Angles(0, -(20 / 24) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = GOLD, Transparency = 0.15 })
    place(F, { Size = Vector3.new(6, 1, 4), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((21 / 24) * math.pi * 2) * 66, 7, math.sin((21 / 24) * math.pi * 2) * 66)) * CFrame.Angles(0, -(21 / 24) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = GOLD, Transparency = 0.15 })
    place(F, { Size = Vector3.new(6, 1, 4), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((22 / 24) * math.pi * 2) * 66, 7, math.sin((22 / 24) * math.pi * 2) * 66)) * CFrame.Angles(0, -(22 / 24) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = GOLD, Transparency = 0.15 })
    place(F, { Size = Vector3.new(6, 1, 4), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((23 / 24) * math.pi * 2) * 66, 7, math.sin((23 / 24) * math.pi * 2) * 66)) * CFrame.Angles(0, -(23 / 24) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = GOLD, Transparency = 0.15 })
    -- 外圈 24 段矮栏杆, 不挡俯视
    place(F, { Size = Vector3.new(3, 6, 3), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((0 / 24) * math.pi * 2) * 108, 6, math.sin((0 / 24) * math.pi * 2) * 108)), Material = Enum.Material.Metal, Color = GOLD })
    place(F, { Size = Vector3.new(3, 6, 3), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((1 / 24) * math.pi * 2) * 108, 6, math.sin((1 / 24) * math.pi * 2) * 108)), Material = Enum.Material.Metal, Color = GOLD })
    place(F, { Size = Vector3.new(3, 6, 3), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((2 / 24) * math.pi * 2) * 108, 6, math.sin((2 / 24) * math.pi * 2) * 108)), Material = Enum.Material.Metal, Color = GOLD })
    place(F, { Size = Vector3.new(3, 6, 3), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((3 / 24) * math.pi * 2) * 108, 6, math.sin((3 / 24) * math.pi * 2) * 108)), Material = Enum.Material.Metal, Color = GOLD })
    place(F, { Size = Vector3.new(3, 6, 3), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((4 / 24) * math.pi * 2) * 108, 6, math.sin((4 / 24) * math.pi * 2) * 108)), Material = Enum.Material.Metal, Color = GOLD })
    place(F, { Size = Vector3.new(3, 6, 3), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((5 / 24) * math.pi * 2) * 108, 6, math.sin((5 / 24) * math.pi * 2) * 108)), Material = Enum.Material.Metal, Color = GOLD })
    place(F, { Size = Vector3.new(3, 6, 3), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((6 / 24) * math.pi * 2) * 108, 6, math.sin((6 / 24) * math.pi * 2) * 108)), Material = Enum.Material.Metal, Color = GOLD })
    place(F, { Size = Vector3.new(3, 6, 3), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((7 / 24) * math.pi * 2) * 108, 6, math.sin((7 / 24) * math.pi * 2) * 108)), Material = Enum.Material.Metal, Color = GOLD })
    place(F, { Size = Vector3.new(3, 6, 3), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((8 / 24) * math.pi * 2) * 108, 6, math.sin((8 / 24) * math.pi * 2) * 108)), Material = Enum.Material.Metal, Color = GOLD })
    place(F, { Size = Vector3.new(3, 6, 3), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((9 / 24) * math.pi * 2) * 108, 6, math.sin((9 / 24) * math.pi * 2) * 108)), Material = Enum.Material.Metal, Color = GOLD })
    place(F, { Size = Vector3.new(3, 6, 3), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((10 / 24) * math.pi * 2) * 108, 6, math.sin((10 / 24) * math.pi * 2) * 108)), Material = Enum.Material.Metal, Color = GOLD })
    place(F, { Size = Vector3.new(3, 6, 3), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((11 / 24) * math.pi * 2) * 108, 6, math.sin((11 / 24) * math.pi * 2) * 108)), Material = Enum.Material.Metal, Color = GOLD })
    place(F, { Size = Vector3.new(3, 6, 3), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((12 / 24) * math.pi * 2) * 108, 6, math.sin((12 / 24) * math.pi * 2) * 108)), Material = Enum.Material.Metal, Color = GOLD })
    place(F, { Size = Vector3.new(3, 6, 3), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((13 / 24) * math.pi * 2) * 108, 6, math.sin((13 / 24) * math.pi * 2) * 108)), Material = Enum.Material.Metal, Color = GOLD })
    place(F, { Size = Vector3.new(3, 6, 3), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((14 / 24) * math.pi * 2) * 108, 6, math.sin((14 / 24) * math.pi * 2) * 108)), Material = Enum.Material.Metal, Color = GOLD })
    place(F, { Size = Vector3.new(3, 6, 3), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((15 / 24) * math.pi * 2) * 108, 6, math.sin((15 / 24) * math.pi * 2) * 108)), Material = Enum.Material.Metal, Color = GOLD })
    place(F, { Size = Vector3.new(3, 6, 3), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((16 / 24) * math.pi * 2) * 108, 6, math.sin((16 / 24) * math.pi * 2) * 108)), Material = Enum.Material.Metal, Color = GOLD })
    place(F, { Size = Vector3.new(3, 6, 3), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((17 / 24) * math.pi * 2) * 108, 6, math.sin((17 / 24) * math.pi * 2) * 108)), Material = Enum.Material.Metal, Color = GOLD })
    place(F, { Size = Vector3.new(3, 6, 3), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((18 / 24) * math.pi * 2) * 108, 6, math.sin((18 / 24) * math.pi * 2) * 108)), Material = Enum.Material.Metal, Color = GOLD })
    place(F, { Size = Vector3.new(3, 6, 3), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((19 / 24) * math.pi * 2) * 108, 6, math.sin((19 / 24) * math.pi * 2) * 108)), Material = Enum.Material.Metal, Color = GOLD })
    place(F, { Size = Vector3.new(3, 6, 3), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((20 / 24) * math.pi * 2) * 108, 6, math.sin((20 / 24) * math.pi * 2) * 108)), Material = Enum.Material.Metal, Color = GOLD })
    place(F, { Size = Vector3.new(3, 6, 3), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((21 / 24) * math.pi * 2) * 108, 6, math.sin((21 / 24) * math.pi * 2) * 108)), Material = Enum.Material.Metal, Color = GOLD })
    place(F, { Size = Vector3.new(3, 6, 3), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((22 / 24) * math.pi * 2) * 108, 6, math.sin((22 / 24) * math.pi * 2) * 108)), Material = Enum.Material.Metal, Color = GOLD })
    place(F, { Size = Vector3.new(3, 6, 3), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((23 / 24) * math.pi * 2) * 108, 6, math.sin((23 / 24) * math.pi * 2) * 108)), Material = Enum.Material.Metal, Color = GOLD })
    -- 观景台外挑 8 块, 站上去看下面更清楚
    place(F, { Size = Vector3.new(12, 2, 10), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((0 / 8) * math.pi * 2) * 118, 4, math.sin((0 / 8) * math.pi * 2) * 118)) * CFrame.Angles(0, -(0 / 8) * math.pi * 2, 0), Material = Enum.Material.Glass, Color = GLASS, Transparency = 0.35 })
    place(F, { Size = Vector3.new(12, 2, 10), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((1 / 8) * math.pi * 2) * 118, 4, math.sin((1 / 8) * math.pi * 2) * 118)) * CFrame.Angles(0, -(1 / 8) * math.pi * 2, 0), Material = Enum.Material.Glass, Color = GLASS, Transparency = 0.35 })
    place(F, { Size = Vector3.new(12, 2, 10), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((2 / 8) * math.pi * 2) * 118, 4, math.sin((2 / 8) * math.pi * 2) * 118)) * CFrame.Angles(0, -(2 / 8) * math.pi * 2, 0), Material = Enum.Material.Glass, Color = GLASS, Transparency = 0.35 })
    place(F, { Size = Vector3.new(12, 2, 10), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((3 / 8) * math.pi * 2) * 118, 4, math.sin((3 / 8) * math.pi * 2) * 118)) * CFrame.Angles(0, -(3 / 8) * math.pi * 2, 0), Material = Enum.Material.Glass, Color = GLASS, Transparency = 0.35 })
    place(F, { Size = Vector3.new(12, 2, 10), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((4 / 8) * math.pi * 2) * 118, 4, math.sin((4 / 8) * math.pi * 2) * 118)) * CFrame.Angles(0, -(4 / 8) * math.pi * 2, 0), Material = Enum.Material.Glass, Color = GLASS, Transparency = 0.35 })
    place(F, { Size = Vector3.new(12, 2, 10), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((5 / 8) * math.pi * 2) * 118, 4, math.sin((5 / 8) * math.pi * 2) * 118)) * CFrame.Angles(0, -(5 / 8) * math.pi * 2, 0), Material = Enum.Material.Glass, Color = GLASS, Transparency = 0.35 })
    place(F, { Size = Vector3.new(12, 2, 10), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((6 / 8) * math.pi * 2) * 118, 4, math.sin((6 / 8) * math.pi * 2) * 118)) * CFrame.Angles(0, -(6 / 8) * math.pi * 2, 0), Material = Enum.Material.Glass, Color = GLASS, Transparency = 0.35 })
    place(F, { Size = Vector3.new(12, 2, 10), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((7 / 8) * math.pi * 2) * 118, 4, math.sin((7 / 8) * math.pi * 2) * 118)) * CFrame.Angles(0, -(7 / 8) * math.pi * 2, 0), Material = Enum.Material.Glass, Color = GLASS, Transparency = 0.35 })
    -- 边缘一圈冷蓝小灯, 挂物件不挂人
    lightRing(F, SKY_POS, 112, 11, 16, GLASS)
    -- 入口三级踏步, 从落地指向平台
    place(F, { Size = Vector3.new(30 - 0 * 4, 2, 6), CFrame = CFrame.new(SKY_POS + Vector3.new(0, 6 + 0 * 2, 92 - 0 * 6)), Material = Enum.Material.Marble, Color = MARBLE2 })
    place(F, { Size = Vector3.new(30 - 1 * 4, 2, 6), CFrame = CFrame.new(SKY_POS + Vector3.new(0, 6 + 1 * 2, 92 - 1 * 6)), Material = Enum.Material.Marble, Color = MARBLE2 })
    place(F, { Size = Vector3.new(30 - 2 * 4, 2, 6), CFrame = CFrame.new(SKY_POS + Vector3.new(0, 6 + 2 * 2, 92 - 2 * 6)), Material = Enum.Material.Marble, Color = MARBLE2 })
    return F
end
-- 说明: 本段所有方块都是物理 Part, 不用粒子, 不在玩家身上生成任何东西
-- 说明: 颜色统一走第 1 段常量, 避免各处硬编码导致色调打架
-- 说明: 每段 function 与 end 在本段内闭合, 跨段只靠拼接顺序调用
-- 说明: 拖拽阈值 3 保留, 点按钮不会把面板拖跑
-- 说明: 所有灯光挂在场景物件上, 玩家胸口不会被半透明球盖灰
-- 说明: 神殿 y=600, 矿洞 y=1500, 两处互不穿帮
-- 说明: 靠近才生成门, 不进场就凭空摆一块门板
-- 说明: 拼装动画用 TweenService 驱动物理方块, 不堆特效
-- 说明: 作者署名 李佳 (yuh5710t) 常驻悬浮球
-- 说明: 项目名只叫 S O N I C, 不加任何后缀
-- 说明: 变量状态只在第 1 段声明一次, 后面段不重置
-- 说明: 收起时所有方块散开淡出, 散完才拆 Folder
-- 说明: 本段所有方块都是物理 Part, 不用粒子, 不在玩家身上生成任何东西
-- 说明: 颜色统一走第 1 段常量, 避免各处硬编码导致色调打架
-- 说明: 每段 function 与 end 在本段内闭合, 跨段只靠拼接顺序调用
-- 说明: 拖拽阈值 3 保留, 点按钮不会把面板拖跑
-- 说明: 所有灯光挂在场景物件上, 玩家胸口不会被半透明球盖灰
-- 说明: 神殿 y=600, 矿洞 y=1500, 两处互不穿帮
-- 说明: 靠近才生成门, 不进场就凭空摆一块门板
-- 说明: 拼装动画用 TweenService 驱动物理方块, 不堆特效
-- 说明: 作者署名 李佳 (yuh5710t) 常驻悬浮球
-- 说明: 项目名只叫 S O N I C, 不加任何后缀
-- 说明: 变量状态只在第 1 段声明一次, 后面段不重置
-- 说明: 收起时所有方块散开淡出, 散完才拆 Folder
-- 说明: 本段所有方块都是物理 Part, 不用粒子, 不在玩家身上生成任何东西
-- 说明: 颜色统一走第 1 段常量, 避免各处硬编码导致色调打架
-- 说明: 每段 function 与 end 在本段内闭合, 跨段只靠拼接顺序调用
-- 说明: 拖拽阈值 3 保留, 点按钮不会把面板拖跑
-- 说明: 所有灯光挂在场景物件上, 玩家胸口不会被半透明球盖灰
-- 说明: 神殿 y=600, 矿洞 y=1500, 两处互不穿帮
-- 说明: 靠近才生成门, 不进场就凭空摆一块门板
-- 说明: 拼装动画用 TweenService 驱动物理方块, 不堆特效
-- 说明: 作者署名 李佳 (yuh5710t) 常驻悬浮球
-- 说明: 项目名只叫 S O N I C, 不加任何后缀
-- 说明: 变量状态只在第 1 段声明一次, 后面段不重置
-- 说明: 收起时所有方块散开淡出, 散完才拆 Folder
-- 说明: 本段所有方块都是物理 Part, 不用粒子, 不在玩家身上生成任何东西
-- 说明: 颜色统一走第 1 段常量, 避免各处硬编码导致色调打架
-- 说明: 每段 function 与 end 在本段内闭合, 跨段只靠拼接顺序调用
-- 说明: 拖拽阈值 3 保留, 点按钮不会把面板拖跑
-- 说明: 所有灯光挂在场景物件上, 玩家胸口不会被半透明球盖灰
-- 说明: 神殿 y=600, 矿洞 y=1500, 两处互不穿帮
-- 说明: 靠近才生成门, 不进场就凭空摆一块门板
-- 说明: 拼装动画用 TweenService 驱动物理方块, 不堆特效
-- >>>>>>>>>> 第 3 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 4 段开始 <<<<<<<<<<
-- 接第 3 段, 按顺序拼接
-- 依赖: place, MARBLE, MARBLE2, GOLD, WHITE, VOID, GLASS, palaceOrb
-- 第 4 段: 矮柱, 收拢穹顶, 金环, 可坐王座, 火盆, 交互宝珠
local function buildPalaceCore(F)
    -- 12 根矮柱, 整高 30 以内, 不再顶到天上
    place(F, { Shape = Enum.PartType.Cylinder, Size = Vector3.new(24, 6, 6), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((0 / 12) * math.pi * 2) * 78, 17, math.sin((0 / 12) * math.pi * 2) * 78)) * CFrame.Angles(0, 0, math.pi * 0.5), Material = Enum.Material.Marble, Color = WHITE })
    place(F, { Shape = Enum.PartType.Cylinder, Size = Vector3.new(24, 6, 6), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((1 / 12) * math.pi * 2) * 78, 17, math.sin((1 / 12) * math.pi * 2) * 78)) * CFrame.Angles(0, 0, math.pi * 0.5), Material = Enum.Material.Marble, Color = WHITE })
    place(F, { Shape = Enum.PartType.Cylinder, Size = Vector3.new(24, 6, 6), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((2 / 12) * math.pi * 2) * 78, 17, math.sin((2 / 12) * math.pi * 2) * 78)) * CFrame.Angles(0, 0, math.pi * 0.5), Material = Enum.Material.Marble, Color = WHITE })
    place(F, { Shape = Enum.PartType.Cylinder, Size = Vector3.new(24, 6, 6), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((3 / 12) * math.pi * 2) * 78, 17, math.sin((3 / 12) * math.pi * 2) * 78)) * CFrame.Angles(0, 0, math.pi * 0.5), Material = Enum.Material.Marble, Color = WHITE })
    place(F, { Shape = Enum.PartType.Cylinder, Size = Vector3.new(24, 6, 6), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((4 / 12) * math.pi * 2) * 78, 17, math.sin((4 / 12) * math.pi * 2) * 78)) * CFrame.Angles(0, 0, math.pi * 0.5), Material = Enum.Material.Marble, Color = WHITE })
    place(F, { Shape = Enum.PartType.Cylinder, Size = Vector3.new(24, 6, 6), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((5 / 12) * math.pi * 2) * 78, 17, math.sin((5 / 12) * math.pi * 2) * 78)) * CFrame.Angles(0, 0, math.pi * 0.5), Material = Enum.Material.Marble, Color = WHITE })
    place(F, { Shape = Enum.PartType.Cylinder, Size = Vector3.new(24, 6, 6), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((6 / 12) * math.pi * 2) * 78, 17, math.sin((6 / 12) * math.pi * 2) * 78)) * CFrame.Angles(0, 0, math.pi * 0.5), Material = Enum.Material.Marble, Color = WHITE })
    place(F, { Shape = Enum.PartType.Cylinder, Size = Vector3.new(24, 6, 6), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((7 / 12) * math.pi * 2) * 78, 17, math.sin((7 / 12) * math.pi * 2) * 78)) * CFrame.Angles(0, 0, math.pi * 0.5), Material = Enum.Material.Marble, Color = WHITE })
    place(F, { Shape = Enum.PartType.Cylinder, Size = Vector3.new(24, 6, 6), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((8 / 12) * math.pi * 2) * 78, 17, math.sin((8 / 12) * math.pi * 2) * 78)) * CFrame.Angles(0, 0, math.pi * 0.5), Material = Enum.Material.Marble, Color = WHITE })
    place(F, { Shape = Enum.PartType.Cylinder, Size = Vector3.new(24, 6, 6), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((9 / 12) * math.pi * 2) * 78, 17, math.sin((9 / 12) * math.pi * 2) * 78)) * CFrame.Angles(0, 0, math.pi * 0.5), Material = Enum.Material.Marble, Color = WHITE })
    place(F, { Shape = Enum.PartType.Cylinder, Size = Vector3.new(24, 6, 6), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((10 / 12) * math.pi * 2) * 78, 17, math.sin((10 / 12) * math.pi * 2) * 78)) * CFrame.Angles(0, 0, math.pi * 0.5), Material = Enum.Material.Marble, Color = WHITE })
    place(F, { Shape = Enum.PartType.Cylinder, Size = Vector3.new(24, 6, 6), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((11 / 12) * math.pi * 2) * 78, 17, math.sin((11 / 12) * math.pi * 2) * 78)) * CFrame.Angles(0, 0, math.pi * 0.5), Material = Enum.Material.Marble, Color = WHITE })
    -- 柱顶柱脚包金
    place(F, { Size = Vector3.new(10, 3, 10), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((0 / 12) * math.pi * 2) * 78, 30, math.sin((0 / 12) * math.pi * 2) * 78)), Material = Enum.Material.Metal, Color = GOLD })
    place(F, { Size = Vector3.new(10, 3, 10), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((1 / 12) * math.pi * 2) * 78, 30, math.sin((1 / 12) * math.pi * 2) * 78)), Material = Enum.Material.Metal, Color = GOLD })
    place(F, { Size = Vector3.new(10, 3, 10), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((2 / 12) * math.pi * 2) * 78, 30, math.sin((2 / 12) * math.pi * 2) * 78)), Material = Enum.Material.Metal, Color = GOLD })
    place(F, { Size = Vector3.new(10, 3, 10), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((3 / 12) * math.pi * 2) * 78, 30, math.sin((3 / 12) * math.pi * 2) * 78)), Material = Enum.Material.Metal, Color = GOLD })
    place(F, { Size = Vector3.new(10, 3, 10), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((4 / 12) * math.pi * 2) * 78, 30, math.sin((4 / 12) * math.pi * 2) * 78)), Material = Enum.Material.Metal, Color = GOLD })
    place(F, { Size = Vector3.new(10, 3, 10), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((5 / 12) * math.pi * 2) * 78, 30, math.sin((5 / 12) * math.pi * 2) * 78)), Material = Enum.Material.Metal, Color = GOLD })
    place(F, { Size = Vector3.new(10, 3, 10), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((6 / 12) * math.pi * 2) * 78, 30, math.sin((6 / 12) * math.pi * 2) * 78)), Material = Enum.Material.Metal, Color = GOLD })
    place(F, { Size = Vector3.new(10, 3, 10), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((7 / 12) * math.pi * 2) * 78, 30, math.sin((7 / 12) * math.pi * 2) * 78)), Material = Enum.Material.Metal, Color = GOLD })
    place(F, { Size = Vector3.new(10, 3, 10), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((8 / 12) * math.pi * 2) * 78, 30, math.sin((8 / 12) * math.pi * 2) * 78)), Material = Enum.Material.Metal, Color = GOLD })
    place(F, { Size = Vector3.new(10, 3, 10), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((9 / 12) * math.pi * 2) * 78, 30, math.sin((9 / 12) * math.pi * 2) * 78)), Material = Enum.Material.Metal, Color = GOLD })
    place(F, { Size = Vector3.new(10, 3, 10), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((10 / 12) * math.pi * 2) * 78, 30, math.sin((10 / 12) * math.pi * 2) * 78)), Material = Enum.Material.Metal, Color = GOLD })
    place(F, { Size = Vector3.new(10, 3, 10), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((11 / 12) * math.pi * 2) * 78, 30, math.sin((11 / 12) * math.pi * 2) * 78)), Material = Enum.Material.Metal, Color = GOLD })
    -- 4 层收拢穹顶, 最高 58, 顶球 64
    place(F, { Shape = Enum.PartType.Cylinder, Size = Vector3.new(4, 136, 136), CFrame = CFrame.new(SKY_POS + Vector3.new(0, 34, 0)) * CFrame.Angles(0, 0, math.pi * 0.5), Material = Enum.Material.Marble, Color = MARBLE, Transparency = 0.16 })
    place(F, { Shape = Enum.PartType.Cylinder, Size = Vector3.new(4, 110, 110), CFrame = CFrame.new(SKY_POS + Vector3.new(0, 42, 0)) * CFrame.Angles(0, 0, math.pi * 0.5), Material = Enum.Material.Marble, Color = MARBLE, Transparency = 0.16 })
    place(F, { Shape = Enum.PartType.Cylinder, Size = Vector3.new(4, 84, 84), CFrame = CFrame.new(SKY_POS + Vector3.new(0, 50, 0)) * CFrame.Angles(0, 0, math.pi * 0.5), Material = Enum.Material.Marble, Color = MARBLE, Transparency = 0.16 })
    place(F, { Shape = Enum.PartType.Cylinder, Size = Vector3.new(4, 58, 58), CFrame = CFrame.new(SKY_POS + Vector3.new(0, 58, 0)) * CFrame.Angles(0, 0, math.pi * 0.5), Material = Enum.Material.Marble, Color = MARBLE, Transparency = 0.16 })
    place(F, { Shape = Enum.PartType.Ball, Size = Vector3.new(9, 9, 9), CFrame = CFrame.new(SKY_POS + Vector3.new(0, 64, 0)), Material = Enum.Material.Metal, Color = GOLD })
    -- 三层同心金环铺地
    place(F, { Size = Vector3.new(5, 1, 3), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((0 / 12) * math.pi * 2) * 48, 7, math.sin((0 / 12) * math.pi * 2) * 48)) * CFrame.Angles(0, -(0 / 12) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = GOLD })
    place(F, { Size = Vector3.new(5, 1, 3), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((1 / 12) * math.pi * 2) * 48, 7, math.sin((1 / 12) * math.pi * 2) * 48)) * CFrame.Angles(0, -(1 / 12) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = GOLD })
    place(F, { Size = Vector3.new(5, 1, 3), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((2 / 12) * math.pi * 2) * 48, 7, math.sin((2 / 12) * math.pi * 2) * 48)) * CFrame.Angles(0, -(2 / 12) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = GOLD })
    place(F, { Size = Vector3.new(5, 1, 3), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((3 / 12) * math.pi * 2) * 48, 7, math.sin((3 / 12) * math.pi * 2) * 48)) * CFrame.Angles(0, -(3 / 12) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = GOLD })
    place(F, { Size = Vector3.new(5, 1, 3), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((4 / 12) * math.pi * 2) * 48, 7, math.sin((4 / 12) * math.pi * 2) * 48)) * CFrame.Angles(0, -(4 / 12) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = GOLD })
    place(F, { Size = Vector3.new(5, 1, 3), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((5 / 12) * math.pi * 2) * 48, 7, math.sin((5 / 12) * math.pi * 2) * 48)) * CFrame.Angles(0, -(5 / 12) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = GOLD })
    place(F, { Size = Vector3.new(5, 1, 3), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((6 / 12) * math.pi * 2) * 48, 7, math.sin((6 / 12) * math.pi * 2) * 48)) * CFrame.Angles(0, -(6 / 12) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = GOLD })
    place(F, { Size = Vector3.new(5, 1, 3), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((7 / 12) * math.pi * 2) * 48, 7, math.sin((7 / 12) * math.pi * 2) * 48)) * CFrame.Angles(0, -(7 / 12) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = GOLD })
    place(F, { Size = Vector3.new(5, 1, 3), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((8 / 12) * math.pi * 2) * 48, 7, math.sin((8 / 12) * math.pi * 2) * 48)) * CFrame.Angles(0, -(8 / 12) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = GOLD })
    place(F, { Size = Vector3.new(5, 1, 3), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((9 / 12) * math.pi * 2) * 48, 7, math.sin((9 / 12) * math.pi * 2) * 48)) * CFrame.Angles(0, -(9 / 12) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = GOLD })
    place(F, { Size = Vector3.new(5, 1, 3), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((10 / 12) * math.pi * 2) * 48, 7, math.sin((10 / 12) * math.pi * 2) * 48)) * CFrame.Angles(0, -(10 / 12) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = GOLD })
    place(F, { Size = Vector3.new(5, 1, 3), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((11 / 12) * math.pi * 2) * 48, 7, math.sin((11 / 12) * math.pi * 2) * 48)) * CFrame.Angles(0, -(11 / 12) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = GOLD })
    place(F, { Size = Vector3.new(5, 1, 3), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((0 / 12) * math.pi * 2) * 66, 7, math.sin((0 / 12) * math.pi * 2) * 66)) * CFrame.Angles(0, -(0 / 12) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = GOLD })
    place(F, { Size = Vector3.new(5, 1, 3), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((1 / 12) * math.pi * 2) * 66, 7, math.sin((1 / 12) * math.pi * 2) * 66)) * CFrame.Angles(0, -(1 / 12) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = GOLD })
    place(F, { Size = Vector3.new(5, 1, 3), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((2 / 12) * math.pi * 2) * 66, 7, math.sin((2 / 12) * math.pi * 2) * 66)) * CFrame.Angles(0, -(2 / 12) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = GOLD })
    place(F, { Size = Vector3.new(5, 1, 3), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((3 / 12) * math.pi * 2) * 66, 7, math.sin((3 / 12) * math.pi * 2) * 66)) * CFrame.Angles(0, -(3 / 12) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = GOLD })
    place(F, { Size = Vector3.new(5, 1, 3), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((4 / 12) * math.pi * 2) * 66, 7, math.sin((4 / 12) * math.pi * 2) * 66)) * CFrame.Angles(0, -(4 / 12) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = GOLD })
    place(F, { Size = Vector3.new(5, 1, 3), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((5 / 12) * math.pi * 2) * 66, 7, math.sin((5 / 12) * math.pi * 2) * 66)) * CFrame.Angles(0, -(5 / 12) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = GOLD })
    place(F, { Size = Vector3.new(5, 1, 3), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((6 / 12) * math.pi * 2) * 66, 7, math.sin((6 / 12) * math.pi * 2) * 66)) * CFrame.Angles(0, -(6 / 12) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = GOLD })
    place(F, { Size = Vector3.new(5, 1, 3), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((7 / 12) * math.pi * 2) * 66, 7, math.sin((7 / 12) * math.pi * 2) * 66)) * CFrame.Angles(0, -(7 / 12) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = GOLD })
    place(F, { Size = Vector3.new(5, 1, 3), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((8 / 12) * math.pi * 2) * 66, 7, math.sin((8 / 12) * math.pi * 2) * 66)) * CFrame.Angles(0, -(8 / 12) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = GOLD })
    place(F, { Size = Vector3.new(5, 1, 3), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((9 / 12) * math.pi * 2) * 66, 7, math.sin((9 / 12) * math.pi * 2) * 66)) * CFrame.Angles(0, -(9 / 12) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = GOLD })
    place(F, { Size = Vector3.new(5, 1, 3), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((10 / 12) * math.pi * 2) * 66, 7, math.sin((10 / 12) * math.pi * 2) * 66)) * CFrame.Angles(0, -(10 / 12) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = GOLD })
    place(F, { Size = Vector3.new(5, 1, 3), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((11 / 12) * math.pi * 2) * 66, 7, math.sin((11 / 12) * math.pi * 2) * 66)) * CFrame.Angles(0, -(11 / 12) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = GOLD })
    place(F, { Size = Vector3.new(5, 1, 3), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((0 / 12) * math.pi * 2) * 84, 7, math.sin((0 / 12) * math.pi * 2) * 84)) * CFrame.Angles(0, -(0 / 12) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = GOLD })
    place(F, { Size = Vector3.new(5, 1, 3), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((1 / 12) * math.pi * 2) * 84, 7, math.sin((1 / 12) * math.pi * 2) * 84)) * CFrame.Angles(0, -(1 / 12) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = GOLD })
    place(F, { Size = Vector3.new(5, 1, 3), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((2 / 12) * math.pi * 2) * 84, 7, math.sin((2 / 12) * math.pi * 2) * 84)) * CFrame.Angles(0, -(2 / 12) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = GOLD })
    place(F, { Size = Vector3.new(5, 1, 3), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((3 / 12) * math.pi * 2) * 84, 7, math.sin((3 / 12) * math.pi * 2) * 84)) * CFrame.Angles(0, -(3 / 12) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = GOLD })
    place(F, { Size = Vector3.new(5, 1, 3), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((4 / 12) * math.pi * 2) * 84, 7, math.sin((4 / 12) * math.pi * 2) * 84)) * CFrame.Angles(0, -(4 / 12) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = GOLD })
    place(F, { Size = Vector3.new(5, 1, 3), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((5 / 12) * math.pi * 2) * 84, 7, math.sin((5 / 12) * math.pi * 2) * 84)) * CFrame.Angles(0, -(5 / 12) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = GOLD })
    place(F, { Size = Vector3.new(5, 1, 3), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((6 / 12) * math.pi * 2) * 84, 7, math.sin((6 / 12) * math.pi * 2) * 84)) * CFrame.Angles(0, -(6 / 12) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = GOLD })
    place(F, { Size = Vector3.new(5, 1, 3), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((7 / 12) * math.pi * 2) * 84, 7, math.sin((7 / 12) * math.pi * 2) * 84)) * CFrame.Angles(0, -(7 / 12) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = GOLD })
    place(F, { Size = Vector3.new(5, 1, 3), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((8 / 12) * math.pi * 2) * 84, 7, math.sin((8 / 12) * math.pi * 2) * 84)) * CFrame.Angles(0, -(8 / 12) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = GOLD })
    place(F, { Size = Vector3.new(5, 1, 3), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((9 / 12) * math.pi * 2) * 84, 7, math.sin((9 / 12) * math.pi * 2) * 84)) * CFrame.Angles(0, -(9 / 12) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = GOLD })
    place(F, { Size = Vector3.new(5, 1, 3), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((10 / 12) * math.pi * 2) * 84, 7, math.sin((10 / 12) * math.pi * 2) * 84)) * CFrame.Angles(0, -(10 / 12) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = GOLD })
    place(F, { Size = Vector3.new(5, 1, 3), CFrame = CFrame.new(SKY_POS + Vector3.new(math.cos((11 / 12) * math.pi * 2) * 84, 7, math.sin((11 / 12) * math.pi * 2) * 84)) * CFrame.Angles(0, -(11 / 12) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = GOLD })
    -- 王座台基与靠背
    local tBase = place(F, { Size = Vector3.new(32, 5, 28), CFrame = CFrame.new(SKY_POS + Vector3.new(0, 10, -24)), Material = Enum.Material.Marble, Color = WHITE })
    place(F, { Size = Vector3.new(16, 4, 14), CFrame = tBase.CFrame + Vector3.new(0, 5, 0), Material = Enum.Material.Marble, Color = MARBLE2 })
    place(F, { Size = Vector3.new(16, 22, 5), CFrame = tBase.CFrame + Vector3.new(0, 15, -11), Material = Enum.Material.Marble, Color = WHITE })
    place(F, { Size = Vector3.new(4, 11, 14), CFrame = tBase.CFrame + Vector3.new(-10, 8, 0), Material = Enum.Material.Marble, Color = MARBLE2 })
    place(F, { Size = Vector3.new(4, 11, 14), CFrame = tBase.CFrame + Vector3.new(10, 8, 0), Material = Enum.Material.Marble, Color = MARBLE2 })
    place(F, { Size = Vector3.new(20, 3, 4), CFrame = tBase.CFrame + Vector3.new(0, 27, -11), Material = Enum.Material.Metal, Color = GOLD })
    -- 能坐的 Seat, 对齐坐面, Anchored 才不会掉下去
    local seat = Instance.new("Seat")
    seat.Name = "ThroneSeat"
    seat.Anchored = true
    seat.CanCollide = true
    seat.Size = Vector3.new(14, 2, 12)
    seat.CFrame = tBase.CFrame + Vector3.new(0, 8, 1)
    seat.Material = Enum.Material.Marble
    seat.Color = MARBLE2
    seat.Parent = F
    -- 王座前三级踏步
    place(F, { Size = Vector3.new(28 - 0 * 4, 2, 5), CFrame = CFrame.new(SKY_POS + Vector3.new(0, 8 + 0 * 2, -6 + 0 * 5)), Material = Enum.Material.Marble, Color = MARBLE })
    place(F, { Size = Vector3.new(28 - 1 * 4, 2, 5), CFrame = CFrame.new(SKY_POS + Vector3.new(0, 8 + 1 * 2, -6 + 1 * 5)), Material = Enum.Material.Marble, Color = MARBLE })
    place(F, { Size = Vector3.new(28 - 2 * 4, 2, 5), CFrame = CFrame.new(SKY_POS + Vector3.new(0, 8 + 2 * 2, -6 + 2 * 5)), Material = Enum.Material.Marble, Color = MARBLE })
    -- 两侧火盆, 暖光挂物件不挂人
    place(F, { Shape = Enum.PartType.Cylinder, Size = Vector3.new(5, 9, 9), CFrame = CFrame.new(SKY_POS + Vector3.new(-20, 11, -24)) * CFrame.Angles(0, 0, math.pi * 0.5), Material = Enum.Material.Metal, Color = GOLD })
    place(F, { Shape = Enum.PartType.Ball, Size = Vector3.new(5, 5, 5), CFrame = CFrame.new(SKY_POS + Vector3.new(-20, 16, -24)), Material = Enum.Material.Neon, Color = Color3.fromRGB(255, 176, 88), Transparency = 0.25 })
    place(F, { Shape = Enum.PartType.Cylinder, Size = Vector3.new(5, 9, 9), CFrame = CFrame.new(SKY_POS + Vector3.new(20, 11, -24)) * CFrame.Angles(0, 0, math.pi * 0.5), Material = Enum.Material.Metal, Color = GOLD })
    place(F, { Shape = Enum.PartType.Ball, Size = Vector3.new(5, 5, 5), CFrame = CFrame.new(SKY_POS + Vector3.new(20, 16, -24)), Material = Enum.Material.Neon, Color = Color3.fromRGB(255, 176, 88), Transparency = 0.25 })
    -- 王座背后交互宝珠, 压低到 y=14
    local orb = place(F, { Shape = Enum.PartType.Ball, Size = Vector3.new(8, 8, 8), CFrame = CFrame.new(GATE_SPOT), Material = Enum.Material.Neon, Color = VOID, Transparency = 0.18 })
    local olight = Instance.new("PointLight")
    olight.Color = VOID
    olight.Range = 42
    olight.Brightness = 2
    olight.Parent = orb
    -- 暖白顶灯 + 冷蓝台灯, 大理石不发灰
    local cap = place(F, { Size = Vector3.new(5, 5, 5), CFrame = CFrame.new(SKY_POS + Vector3.new(0, 58, 0)), Material = Enum.Material.Marble, Color = MARBLE })
    local warm = Instance.new("PointLight")
    warm.Color = Color3.fromRGB(255, 246, 226)
    warm.Range = 210
    warm.Brightness = 2
    warm.Parent = cap
    local cool = Instance.new("PointLight")
    cool.Color = GLASS
    cool.Range = 170
    cool.Brightness = 1
    cool.Parent = tBase
    palaceOrb = orb
    return F, orb
end
-- 说明: 本段所有方块都是物理 Part, 不用粒子, 不在玩家身上生成任何东西
-- 说明: 颜色统一走第 1 段常量, 避免各处硬编码导致色调打架
-- 说明: 每段 function 与 end 在本段内闭合, 跨段只靠拼接顺序调用
-- 说明: 拖拽阈值 3 保留, 点按钮不会把面板拖跑
-- 说明: 所有灯光挂在场景物件上, 玩家胸口不会被半透明球盖灰
-- 说明: 神殿 y=600, 矿洞 y=1500, 两处互不穿帮
-- 说明: 靠近才生成门, 不进场就凭空摆一块门板
-- 说明: 拼装动画用 TweenService 驱动物理方块, 不堆特效
-- 说明: 作者署名 李佳 (yuh5710t) 常驻悬浮球
-- 说明: 项目名只叫 S O N I C, 不加任何后缀
-- 说明: 变量状态只在第 1 段声明一次, 后面段不重置
-- 说明: 收起时所有方块散开淡出, 散完才拆 Folder
-- 说明: 本段所有方块都是物理 Part, 不用粒子, 不在玩家身上生成任何东西
-- 说明: 颜色统一走第 1 段常量, 避免各处硬编码导致色调打架
-- 说明: 每段 function 与 end 在本段内闭合, 跨段只靠拼接顺序调用
-- 说明: 拖拽阈值 3 保留, 点按钮不会把面板拖跑
-- 说明: 所有灯光挂在场景物件上, 玩家胸口不会被半透明球盖灰
-- 说明: 神殿 y=600, 矿洞 y=1500, 两处互不穿帮
-- 说明: 靠近才生成门, 不进场就凭空摆一块门板
-- 说明: 拼装动画用 TweenService 驱动物理方块, 不堆特效
-- 说明: 作者署名 李佳 (yuh5710t) 常驻悬浮球
-- 说明: 项目名只叫 S O N I C, 不加任何后缀
-- >>>>>>>>>> 第 4 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 5 段开始 <<<<<<<<<<
-- 接第 4 段, 按顺序拼接
-- 依赖: place, grabParts, dropIn, lightRing, GOLD, MARBLE, GLASS, TweenService
-- 第 5 段: 漂亮拱门, 靠近才生成, 走过门触发回调, 带吸收动画
local function buildGate(parent, baseCF, tint, onTouch)
    local G = Instance.new("Folder")
    G.Name = "SonicGate"
    G.Parent = parent
    -- 左右立柱各 5 块, 逐块叠上去
    place(G, { Size = Vector3.new(4, 4, 4), CFrame = baseCF + Vector3.new(-11, 2, 0), Material = Enum.Material.Metal, Color = GOLD })
    place(G, { Size = Vector3.new(4, 4, 4), CFrame = baseCF + Vector3.new(-11, 6, 0), Material = Enum.Material.Metal, Color = GOLD })
    place(G, { Size = Vector3.new(4, 4, 4), CFrame = baseCF + Vector3.new(-11, 10, 0), Material = Enum.Material.Metal, Color = GOLD })
    place(G, { Size = Vector3.new(4, 4, 4), CFrame = baseCF + Vector3.new(-11, 14, 0), Material = Enum.Material.Metal, Color = GOLD })
    place(G, { Size = Vector3.new(4, 4, 4), CFrame = baseCF + Vector3.new(-11, 18, 0), Material = Enum.Material.Metal, Color = GOLD })
    place(G, { Size = Vector3.new(4, 4, 4), CFrame = baseCF + Vector3.new(11, 2, 0), Material = Enum.Material.Metal, Color = GOLD })
    place(G, { Size = Vector3.new(4, 4, 4), CFrame = baseCF + Vector3.new(11, 6, 0), Material = Enum.Material.Metal, Color = GOLD })
    place(G, { Size = Vector3.new(4, 4, 4), CFrame = baseCF + Vector3.new(11, 10, 0), Material = Enum.Material.Metal, Color = GOLD })
    place(G, { Size = Vector3.new(4, 4, 4), CFrame = baseCF + Vector3.new(11, 14, 0), Material = Enum.Material.Metal, Color = GOLD })
    place(G, { Size = Vector3.new(4, 4, 4), CFrame = baseCF + Vector3.new(11, 18, 0), Material = Enum.Material.Metal, Color = GOLD })
    -- 拱顶 7 块沿半圆排开, 每块带自己的倾角
    local a0 = math.pi * (0 / 6)
    local x0 = math.cos(a0) * 11
    local y0 = 22 + math.sin(a0) * 9
    place(G, { Size = Vector3.new(5, 4, 4), CFrame = (baseCF + Vector3.new(x0, y0, 0)) * CFrame.Angles(0, 0, a0 - math.pi * 0.5), Material = Enum.Material.Marble, Color = MARBLE })
    local a1 = math.pi * (1 / 6)
    local x1 = math.cos(a1) * 11
    local y1 = 22 + math.sin(a1) * 9
    place(G, { Size = Vector3.new(5, 4, 4), CFrame = (baseCF + Vector3.new(x1, y1, 0)) * CFrame.Angles(0, 0, a1 - math.pi * 0.5), Material = Enum.Material.Marble, Color = MARBLE })
    local a2 = math.pi * (2 / 6)
    local x2 = math.cos(a2) * 11
    local y2 = 22 + math.sin(a2) * 9
    place(G, { Size = Vector3.new(5, 4, 4), CFrame = (baseCF + Vector3.new(x2, y2, 0)) * CFrame.Angles(0, 0, a2 - math.pi * 0.5), Material = Enum.Material.Marble, Color = MARBLE })
    local a3 = math.pi * (3 / 6)
    local x3 = math.cos(a3) * 11
    local y3 = 22 + math.sin(a3) * 9
    place(G, { Size = Vector3.new(5, 4, 4), CFrame = (baseCF + Vector3.new(x3, y3, 0)) * CFrame.Angles(0, 0, a3 - math.pi * 0.5), Material = Enum.Material.Marble, Color = MARBLE })
    local a4 = math.pi * (4 / 6)
    local x4 = math.cos(a4) * 11
    local y4 = 22 + math.sin(a4) * 9
    place(G, { Size = Vector3.new(5, 4, 4), CFrame = (baseCF + Vector3.new(x4, y4, 0)) * CFrame.Angles(0, 0, a4 - math.pi * 0.5), Material = Enum.Material.Marble, Color = MARBLE })
    local a5 = math.pi * (5 / 6)
    local x5 = math.cos(a5) * 11
    local y5 = 22 + math.sin(a5) * 9
    place(G, { Size = Vector3.new(5, 4, 4), CFrame = (baseCF + Vector3.new(x5, y5, 0)) * CFrame.Angles(0, 0, a5 - math.pi * 0.5), Material = Enum.Material.Marble, Color = MARBLE })
    local a6 = math.pi * (6 / 6)
    local x6 = math.cos(a6) * 11
    local y6 = 22 + math.sin(a6) * 9
    place(G, { Size = Vector3.new(5, 4, 4), CFrame = (baseCF + Vector3.new(x6, y6, 0)) * CFrame.Angles(0, 0, a6 - math.pi * 0.5), Material = Enum.Material.Marble, Color = MARBLE })
    -- 门槛 3 块
    place(G, { Size = Vector3.new(6, 2, 5), CFrame = baseCF + Vector3.new(-7, 0, 0), Material = Enum.Material.Metal, Color = GOLD })
    place(G, { Size = Vector3.new(6, 2, 5), CFrame = baseCF + Vector3.new(0, 0, 0), Material = Enum.Material.Metal, Color = GOLD })
    place(G, { Size = Vector3.new(6, 2, 5), CFrame = baseCF + Vector3.new(7, 0, 0), Material = Enum.Material.Metal, Color = GOLD })
    -- 门楣 6 块符文小方块
    place(G, { Size = Vector3.new(3, 3, 2), CFrame = baseCF + Vector3.new(-10, 34, -2), Material = Enum.Material.Neon, Color = tint, Transparency = 0.3 })
    place(G, { Size = Vector3.new(3, 3, 2), CFrame = baseCF + Vector3.new(-6, 34, -2), Material = Enum.Material.Neon, Color = tint, Transparency = 0.3 })
    place(G, { Size = Vector3.new(3, 3, 2), CFrame = baseCF + Vector3.new(-2, 34, -2), Material = Enum.Material.Neon, Color = tint, Transparency = 0.3 })
    place(G, { Size = Vector3.new(3, 3, 2), CFrame = baseCF + Vector3.new(2, 34, -2), Material = Enum.Material.Neon, Color = tint, Transparency = 0.3 })
    place(G, { Size = Vector3.new(3, 3, 2), CFrame = baseCF + Vector3.new(6, 34, -2), Material = Enum.Material.Neon, Color = tint, Transparency = 0.3 })
    place(G, { Size = Vector3.new(3, 3, 2), CFrame = baseCF + Vector3.new(10, 34, -2), Material = Enum.Material.Neon, Color = tint, Transparency = 0.3 })
    -- 门前 8 块引导地砖, 指向门面
    place(G, { Size = Vector3.new(5, 1, 5), CFrame = baseCF + Vector3.new(0, 1, 8), Material = Enum.Material.Metal, Color = GOLD, Transparency = 0.25 })
    place(G, { Size = Vector3.new(5, 1, 5), CFrame = baseCF + Vector3.new(0, 1, 14), Material = Enum.Material.Metal, Color = GOLD, Transparency = 0.25 })
    place(G, { Size = Vector3.new(5, 1, 5), CFrame = baseCF + Vector3.new(0, 1, 20), Material = Enum.Material.Metal, Color = GOLD, Transparency = 0.25 })
    place(G, { Size = Vector3.new(5, 1, 5), CFrame = baseCF + Vector3.new(0, 1, 26), Material = Enum.Material.Metal, Color = GOLD, Transparency = 0.25 })
    place(G, { Size = Vector3.new(5, 1, 5), CFrame = baseCF + Vector3.new(0, 1, 32), Material = Enum.Material.Metal, Color = GOLD, Transparency = 0.25 })
    place(G, { Size = Vector3.new(5, 1, 5), CFrame = baseCF + Vector3.new(0, 1, 38), Material = Enum.Material.Metal, Color = GOLD, Transparency = 0.25 })
    place(G, { Size = Vector3.new(5, 1, 5), CFrame = baseCF + Vector3.new(0, 1, 44), Material = Enum.Material.Metal, Color = GOLD, Transparency = 0.25 })
    place(G, { Size = Vector3.new(5, 1, 5), CFrame = baseCF + Vector3.new(0, 1, 50), Material = Enum.Material.Metal, Color = GOLD, Transparency = 0.25 })
    -- 双层门面, 外层色内层青, 拼完才渐亮, 不是一整块平板
    local outer = place(G, { Size = Vector3.new(18, 22, 2), CFrame = baseCF + Vector3.new(0, 12, -1), Material = Enum.Material.Neon, Color = tint, Transparency = 0.94, CanCollide = false, CanTouch = true })
    local inner = place(G, { Size = Vector3.new(14, 18, 1), CFrame = baseCF + Vector3.new(0, 11, 1), Material = Enum.Material.Glass, Color = GLASS, Transparency = 0.85, CanCollide = false })
    local glow = Instance.new("PointLight")
    glow.Color = tint
    glow.Range = 36
    glow.Brightness = 2
    glow.Parent = outer
    lightRing(G, baseCF.Position, 13, 12, 10, tint)
    -- 逐块从上往下滑入拼装, 每块回到自己原本的透明度
    dropIn(grabParts(G), 0.7)
    TweenService:Create(outer, TweenInfo.new(0.9, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), { Transparency = 0.42 }):Play()
    TweenService:Create(inner, TweenInfo.new(0.9), { Transparency = 0.32 }):Play()
    task.wait(0.95)
    -- 走过门: 门面先吸收变亮, 再回调, 再恢复, 不会连触
    local fired = false
    outer.Touched:Connect(function(hit)
        if fired or busy then return end
        local char = player.Character
        if not char or not hit:IsDescendantOf(char) then return end
        fired = true
        TweenService:Create(outer, TweenInfo.new(0.35), { Transparency = 0.06 }):Play()
        TweenService:Create(inner, TweenInfo.new(0.35), { Transparency = 0.04 }):Play()
        task.wait(0.38)
        pcall(onTouch)
        TweenService:Create(outer, TweenInfo.new(0.6), { Transparency = 0.42 }):Play()
        TweenService:Create(inner, TweenInfo.new(0.6), { Transparency = 0.32 }):Play()
        task.wait(0.65)
        fired = false
    end)
    return G
end
-- 门回收: 散开淡出后单独拆掉, 不误伤神殿或球壳
local function GateCleanup(G)
    if not G then return end
    fadeOut(grabParts(G), 0.8)
    pcall(function() G:Destroy() end)
end
-- 说明: 本段所有方块都是物理 Part, 不用粒子, 不在玩家身上生成任何东西
-- 说明: 颜色统一走第 1 段常量, 避免各处硬编码导致色调打架
-- 说明: 每段 function 与 end 在本段内闭合, 跨段只靠拼接顺序调用
-- 说明: 拖拽阈值 3 保留, 点按钮不会把面板拖跑
-- 说明: 所有灯光挂在场景物件上, 玩家胸口不会被半透明球盖灰
-- 说明: 神殿 y=600, 矿洞 y=1500, 两处互不穿帮
-- 说明: 靠近才生成门, 不进场就凭空摆一块门板
-- 说明: 拼装动画用 TweenService 驱动物理方块, 不堆特效
-- 说明: 作者署名 李佳 (yuh5710t) 常驻悬浮球
-- 说明: 项目名只叫 S O N I C, 不加任何后缀
-- 说明: 变量状态只在第 1 段声明一次, 后面段不重置
-- 说明: 收起时所有方块散开淡出, 散完才拆 Folder
-- 说明: 本段所有方块都是物理 Part, 不用粒子, 不在玩家身上生成任何东西
-- 说明: 颜色统一走第 1 段常量, 避免各处硬编码导致色调打架
-- 说明: 每段 function 与 end 在本段内闭合, 跨段只靠拼接顺序调用
-- 说明: 拖拽阈值 3 保留, 点按钮不会把面板拖跑
-- 说明: 所有灯光挂在场景物件上, 玩家胸口不会被半透明球盖灰
-- 说明: 神殿 y=600, 矿洞 y=1500, 两处互不穿帮
-- 说明: 靠近才生成门, 不进场就凭空摆一块门板
-- 说明: 拼装动画用 TweenService 驱动物理方块, 不堆特效
-- 说明: 作者署名 李佳 (yuh5710t) 常驻悬浮球
-- 说明: 项目名只叫 S O N I C, 不加任何后缀
-- 说明: 变量状态只在第 1 段声明一次, 后面段不重置
-- 说明: 收起时所有方块散开淡出, 散完才拆 Folder
-- 说明: 本段所有方块都是物理 Part, 不用粒子, 不在玩家身上生成任何东西
-- 说明: 颜色统一走第 1 段常量, 避免各处硬编码导致色调打架
-- 说明: 每段 function 与 end 在本段内闭合, 跨段只靠拼接顺序调用
-- 说明: 拖拽阈值 3 保留, 点按钮不会把面板拖跑
-- 说明: 所有灯光挂在场景物件上, 玩家胸口不会被半透明球盖灰
-- 说明: 神殿 y=600, 矿洞 y=1500, 两处互不穿帮
-- 说明: 靠近才生成门, 不进场就凭空摆一块门板
-- 说明: 拼装动画用 TweenService 驱动物理方块, 不堆特效
-- 说明: 作者署名 李佳 (yuh5710t) 常驻悬浮球
-- 说明: 项目名只叫 S O N I C, 不加任何后缀
-- 说明: 变量状态只在第 1 段声明一次, 后面段不重置
-- 说明: 收起时所有方块散开淡出, 散完才拆 Folder
-- 说明: 本段所有方块都是物理 Part, 不用粒子, 不在玩家身上生成任何东西
-- 说明: 颜色统一走第 1 段常量, 避免各处硬编码导致色调打架
-- >>>>>>>>>> 第 5 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 6 段开始 <<<<<<<<<<
-- 接第 5 段, 按顺序拼接
-- 依赖: nearWatch, ringBurst, buildGate, buildPalaceFloor, buildPalaceCore
-- 第 6 段: 宝珠激活, 靠近才生成门, 岛正面看拼装, 再推降落
-- 宝珠激活动画: 8 块物理方块从宝珠飞出成环, 宝珠自己变亮
local function burstOrb(orb)
    if not orb then return end
    local center = orb.CFrame
    ringBurst(skyFolder, center, VOID, 8, 13, 0.8)
    TweenService:Create(orb, TweenInfo.new(0.7), { Transparency = 0.02 }):Play()
    task.wait(0.72)
    ringBurst(skyFolder, center, GLASS, 8, 9, 0.6)
    pulsePart(orb, 0.02, 0.22, 2)
end
-- 靠近王座后区域才拼出传送门, 不进场就凭空摆门板
local function spawnPalaceGate()
    if not palaceOrb then return end
    nearWatch(GATE_SPOT, 24, function()
        if gateFolder then return end
        burstOrb(palaceOrb)
        local cf = CFrame.new(SKY_POS + Vector3.new(0, 8, -56))
        gateFolder = buildGate(skyFolder, cf, VOID, function()
            if flow.toCave then flow.toCave() end
        end)
    end)
end
-- 点第一下圆球: 先到岛正前方, 面朝岛看完前后左右拼装
local function goToSky()
    if busy or inside then return end
    busy = true
    local hrp = getHRP()
    if not hrp then
        busy = false
        return
    end
    savedCF = hrp.CFrame
    freezeChar(true)
    hrp.CFrame = CFrame.new(VIEW_POS, SKY_POS)
    setBtn("看")
    local F = Instance.new("Folder")
    F.Name = "SkyPalace"
    F.Parent = workspace
    skyFolder = F
    buildPalaceFloor(F)
    buildPalaceCore(F)
    flyIn(grabParts(F), 1.6)
    spawnPalaceGate()
    -- 拼装看完, 把人往前推降落在岛上
    TweenService:Create(hrp, TweenInfo.new(1.3, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
        CFrame = CFrame.new(LAND_POS, SKY_POS),
    }):Play()
    task.wait(1.4)
    freezeChar(false)
    inside = true
    setBtn("回")
    busy = false
end
-- 说明: 本段所有方块都是物理 Part, 不用粒子, 不在玩家身上生成任何东西
-- 说明: 颜色统一走第 1 段常量, 避免各处硬编码导致色调打架
-- 说明: 每段 function 与 end 在本段内闭合, 跨段只靠拼接顺序调用
-- 说明: 拖拽阈值 3 保留, 点按钮不会把面板拖跑
-- 说明: 所有灯光挂在场景物件上, 玩家胸口不会被半透明球盖灰
-- 说明: 神殿 y=600, 矿洞 y=1500, 两处互不穿帮
-- 说明: 靠近才生成门, 不进场就凭空摆一块门板
-- 说明: 拼装动画用 TweenService 驱动物理方块, 不堆特效
-- 说明: 作者署名 李佳 (yuh5710t) 常驻悬浮球
-- 说明: 项目名只叫 S O N I C, 不加任何后缀
-- 说明: 变量状态只在第 1 段声明一次, 后面段不重置
-- 说明: 收起时所有方块散开淡出, 散完才拆 Folder
-- 说明: 本段所有方块都是物理 Part, 不用粒子, 不在玩家身上生成任何东西
-- 说明: 颜色统一走第 1 段常量, 避免各处硬编码导致色调打架
-- 说明: 每段 function 与 end 在本段内闭合, 跨段只靠拼接顺序调用
-- 说明: 拖拽阈值 3 保留, 点按钮不会把面板拖跑
-- 说明: 所有灯光挂在场景物件上, 玩家胸口不会被半透明球盖灰
-- 说明: 神殿 y=600, 矿洞 y=1500, 两处互不穿帮
-- 说明: 靠近才生成门, 不进场就凭空摆一块门板
-- 说明: 拼装动画用 TweenService 驱动物理方块, 不堆特效
-- 说明: 作者署名 李佳 (yuh5710t) 常驻悬浮球
-- 说明: 项目名只叫 S O N I C, 不加任何后缀
-- 说明: 变量状态只在第 1 段声明一次, 后面段不重置
-- 说明: 收起时所有方块散开淡出, 散完才拆 Folder
-- 说明: 本段所有方块都是物理 Part, 不用粒子, 不在玩家身上生成任何东西
-- 说明: 颜色统一走第 1 段常量, 避免各处硬编码导致色调打架
-- 说明: 每段 function 与 end 在本段内闭合, 跨段只靠拼接顺序调用
-- 说明: 拖拽阈值 3 保留, 点按钮不会把面板拖跑
-- 说明: 所有灯光挂在场景物件上, 玩家胸口不会被半透明球盖灰
-- 说明: 神殿 y=600, 矿洞 y=1500, 两处互不穿帮
-- 说明: 靠近才生成门, 不进场就凭空摆一块门板
-- 说明: 拼装动画用 TweenService 驱动物理方块, 不堆特效
-- 说明: 作者署名 李佳 (yuh5710t) 常驻悬浮球
-- 说明: 项目名只叫 S O N I C, 不加任何后缀
-- 说明: 变量状态只在第 1 段声明一次, 后面段不重置
-- 说明: 收起时所有方块散开淡出, 散完才拆 Folder
-- 说明: 本段所有方块都是物理 Part, 不用粒子, 不在玩家身上生成任何东西
-- 说明: 颜色统一走第 1 段常量, 避免各处硬编码导致色调打架
-- 说明: 每段 function 与 end 在本段内闭合, 跨段只靠拼接顺序调用
-- 说明: 拖拽阈值 3 保留, 点按钮不会把面板拖跑
-- 说明: 所有灯光挂在场景物件上, 玩家胸口不会被半透明球盖灰
-- 说明: 神殿 y=600, 矿洞 y=1500, 两处互不穿帮
-- 说明: 靠近才生成门, 不进场就凭空摆一块门板
-- 说明: 拼装动画用 TweenService 驱动物理方块, 不堆特效
-- 说明: 作者署名 李佳 (yuh5710t) 常驻悬浮球
-- 说明: 项目名只叫 S O N I C, 不加任何后缀
-- 说明: 变量状态只在第 1 段声明一次, 后面段不重置
-- 说明: 收起时所有方块散开淡出, 散完才拆 Folder
-- 说明: 本段所有方块都是物理 Part, 不用粒子, 不在玩家身上生成任何东西
-- 说明: 颜色统一走第 1 段常量, 避免各处硬编码导致色调打架
-- 说明: 每段 function 与 end 在本段内闭合, 跨段只靠拼接顺序调用
-- 说明: 拖拽阈值 3 保留, 点按钮不会把面板拖跑
-- 说明: 所有灯光挂在场景物件上, 玩家胸口不会被半透明球盖灰
-- 说明: 神殿 y=600, 矿洞 y=1500, 两处互不穿帮
-- 说明: 靠近才生成门, 不进场就凭空摆一块门板
-- 说明: 拼装动画用 TweenService 驱动物理方块, 不堆特效
-- 说明: 作者署名 李佳 (yuh5710t) 常驻悬浮球
-- 说明: 项目名只叫 S O N I C, 不加任何后缀
-- 说明: 变量状态只在第 1 段声明一次, 后面段不重置
-- 说明: 收起时所有方块散开淡出, 散完才拆 Folder
-- 说明: 本段所有方块都是物理 Part, 不用粒子, 不在玩家身上生成任何东西
-- 说明: 颜色统一走第 1 段常量, 避免各处硬编码导致色调打架
-- 说明: 每段 function 与 end 在本段内闭合, 跨段只靠拼接顺序调用
-- 说明: 拖拽阈值 3 保留, 点按钮不会把面板拖跑
-- 说明: 所有灯光挂在场景物件上, 玩家胸口不会被半透明球盖灰
-- 说明: 神殿 y=600, 矿洞 y=1500, 两处互不穿帮
-- 说明: 靠近才生成门, 不进场就凭空摆一块门板
-- 说明: 拼装动画用 TweenService 驱动物理方块, 不堆特效
-- 说明: 作者署名 李佳 (yuh5710t) 常驻悬浮球
-- 说明: 项目名只叫 S O N I C, 不加任何后缀
-- 说明: 变量状态只在第 1 段声明一次, 后面段不重置
-- 说明: 收起时所有方块散开淡出, 散完才拆 Folder
-- 说明: 本段所有方块都是物理 Part, 不用粒子, 不在玩家身上生成任何东西
-- 说明: 颜色统一走第 1 段常量, 避免各处硬编码导致色调打架
-- 说明: 每段 function 与 end 在本段内闭合, 跨段只靠拼接顺序调用
-- 说明: 拖拽阈值 3 保留, 点按钮不会把面板拖跑
-- 说明: 所有灯光挂在场景物件上, 玩家胸口不会被半透明球盖灰
-- 说明: 神殿 y=600, 矿洞 y=1500, 两处互不穿帮
-- 说明: 靠近才生成门, 不进场就凭空摆一块门板
-- 说明: 拼装动画用 TweenService 驱动物理方块, 不堆特效
-- 说明: 作者署名 李佳 (yuh5710t) 常驻悬浮球
-- 说明: 项目名只叫 S O N I C, 不加任何后缀
-- 说明: 变量状态只在第 1 段声明一次, 后面段不重置
-- 说明: 收起时所有方块散开淡出, 散完才拆 Folder
-- 说明: 本段所有方块都是物理 Part, 不用粒子, 不在玩家身上生成任何东西
-- 说明: 颜色统一走第 1 段常量, 避免各处硬编码导致色调打架
-- 说明: 每段 function 与 end 在本段内闭合, 跨段只靠拼接顺序调用
-- >>>>>>>>>> 第 6 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 7 段开始 <<<<<<<<<<
-- 接第 6 段, 按顺序拼接
-- 依赖: CAVE_POS, place, SLATE, SLATE2, ROCK, DARK, CYAN, lightRing
-- 第 7 段: 圆形包裹的诡异基地外壳, 不是第二个神殿, 没有悬空大斜板
local function buildCaveShell(F)
    -- 地面统一暗色岩, 不再出现白蓝拼接穿帮
    place(F, { Shape = Enum.PartType.Cylinder, Size = Vector3.new(8, 250, 250), CFrame = CFrame.new(CAVE_POS + Vector3.new(0, -12, 0)) * CFrame.Angles(0, 0, math.pi * 0.5), Material = Enum.Material.Rock, Color = ROCK })
    place(F, { Shape = Enum.PartType.Cylinder, Size = Vector3.new(3, 170, 170), CFrame = CFrame.new(CAVE_POS + Vector3.new(0, -6, 0)) * CFrame.Angles(0, 0, math.pi * 0.5), Material = Enum.Material.Slate, Color = SLATE })
    -- 球壳: 5 层纬线 x 24 经线, 120 块物理方块围成内壁, 玩家在中心离壳很远
    local R = 138
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (1 / 6)) * math.cos(math.pi * 2 * (0 / 24)), R * math.cos(math.pi * (1 / 6)), R * math.sin(math.pi * (1 / 6)) * math.sin(math.pi * 2 * (0 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (0 / 24), math.pi * (1 / 6)), Material = Enum.Material.Slate, Color = SLATE2, Transparency = 0.12 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (1 / 6)) * math.cos(math.pi * 2 * (1 / 24)), R * math.cos(math.pi * (1 / 6)), R * math.sin(math.pi * (1 / 6)) * math.sin(math.pi * 2 * (1 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (1 / 24), math.pi * (1 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (1 / 6)) * math.cos(math.pi * 2 * (2 / 24)), R * math.cos(math.pi * (1 / 6)), R * math.sin(math.pi * (1 / 6)) * math.sin(math.pi * 2 * (2 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (2 / 24), math.pi * (1 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (1 / 6)) * math.cos(math.pi * 2 * (3 / 24)), R * math.cos(math.pi * (1 / 6)), R * math.sin(math.pi * (1 / 6)) * math.sin(math.pi * 2 * (3 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (3 / 24), math.pi * (1 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (1 / 6)) * math.cos(math.pi * 2 * (4 / 24)), R * math.cos(math.pi * (1 / 6)), R * math.sin(math.pi * (1 / 6)) * math.sin(math.pi * 2 * (4 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (4 / 24), math.pi * (1 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (1 / 6)) * math.cos(math.pi * 2 * (5 / 24)), R * math.cos(math.pi * (1 / 6)), R * math.sin(math.pi * (1 / 6)) * math.sin(math.pi * 2 * (5 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (5 / 24), math.pi * (1 / 6)), Material = Enum.Material.Slate, Color = SLATE2, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (1 / 6)) * math.cos(math.pi * 2 * (6 / 24)), R * math.cos(math.pi * (1 / 6)), R * math.sin(math.pi * (1 / 6)) * math.sin(math.pi * 2 * (6 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (6 / 24), math.pi * (1 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (1 / 6)) * math.cos(math.pi * 2 * (7 / 24)), R * math.cos(math.pi * (1 / 6)), R * math.sin(math.pi * (1 / 6)) * math.sin(math.pi * 2 * (7 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (7 / 24), math.pi * (1 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0.12 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (1 / 6)) * math.cos(math.pi * 2 * (8 / 24)), R * math.cos(math.pi * (1 / 6)), R * math.sin(math.pi * (1 / 6)) * math.sin(math.pi * 2 * (8 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (8 / 24), math.pi * (1 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (1 / 6)) * math.cos(math.pi * 2 * (9 / 24)), R * math.cos(math.pi * (1 / 6)), R * math.sin(math.pi * (1 / 6)) * math.sin(math.pi * 2 * (9 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (9 / 24), math.pi * (1 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (1 / 6)) * math.cos(math.pi * 2 * (10 / 24)), R * math.cos(math.pi * (1 / 6)), R * math.sin(math.pi * (1 / 6)) * math.sin(math.pi * 2 * (10 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (10 / 24), math.pi * (1 / 6)), Material = Enum.Material.Slate, Color = SLATE2, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (1 / 6)) * math.cos(math.pi * 2 * (11 / 24)), R * math.cos(math.pi * (1 / 6)), R * math.sin(math.pi * (1 / 6)) * math.sin(math.pi * 2 * (11 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (11 / 24), math.pi * (1 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (1 / 6)) * math.cos(math.pi * 2 * (12 / 24)), R * math.cos(math.pi * (1 / 6)), R * math.sin(math.pi * (1 / 6)) * math.sin(math.pi * 2 * (12 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (12 / 24), math.pi * (1 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (1 / 6)) * math.cos(math.pi * 2 * (13 / 24)), R * math.cos(math.pi * (1 / 6)), R * math.sin(math.pi * (1 / 6)) * math.sin(math.pi * 2 * (13 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (13 / 24), math.pi * (1 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (1 / 6)) * math.cos(math.pi * 2 * (14 / 24)), R * math.cos(math.pi * (1 / 6)), R * math.sin(math.pi * (1 / 6)) * math.sin(math.pi * 2 * (14 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (14 / 24), math.pi * (1 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0.12 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (1 / 6)) * math.cos(math.pi * 2 * (15 / 24)), R * math.cos(math.pi * (1 / 6)), R * math.sin(math.pi * (1 / 6)) * math.sin(math.pi * 2 * (15 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (15 / 24), math.pi * (1 / 6)), Material = Enum.Material.Slate, Color = SLATE2, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (1 / 6)) * math.cos(math.pi * 2 * (16 / 24)), R * math.cos(math.pi * (1 / 6)), R * math.sin(math.pi * (1 / 6)) * math.sin(math.pi * 2 * (16 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (16 / 24), math.pi * (1 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (1 / 6)) * math.cos(math.pi * 2 * (17 / 24)), R * math.cos(math.pi * (1 / 6)), R * math.sin(math.pi * (1 / 6)) * math.sin(math.pi * 2 * (17 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (17 / 24), math.pi * (1 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (1 / 6)) * math.cos(math.pi * 2 * (18 / 24)), R * math.cos(math.pi * (1 / 6)), R * math.sin(math.pi * (1 / 6)) * math.sin(math.pi * 2 * (18 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (18 / 24), math.pi * (1 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (1 / 6)) * math.cos(math.pi * 2 * (19 / 24)), R * math.cos(math.pi * (1 / 6)), R * math.sin(math.pi * (1 / 6)) * math.sin(math.pi * 2 * (19 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (19 / 24), math.pi * (1 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (1 / 6)) * math.cos(math.pi * 2 * (20 / 24)), R * math.cos(math.pi * (1 / 6)), R * math.sin(math.pi * (1 / 6)) * math.sin(math.pi * 2 * (20 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (20 / 24), math.pi * (1 / 6)), Material = Enum.Material.Slate, Color = SLATE2, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (1 / 6)) * math.cos(math.pi * 2 * (21 / 24)), R * math.cos(math.pi * (1 / 6)), R * math.sin(math.pi * (1 / 6)) * math.sin(math.pi * 2 * (21 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (21 / 24), math.pi * (1 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0.12 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (1 / 6)) * math.cos(math.pi * 2 * (22 / 24)), R * math.cos(math.pi * (1 / 6)), R * math.sin(math.pi * (1 / 6)) * math.sin(math.pi * 2 * (22 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (22 / 24), math.pi * (1 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (1 / 6)) * math.cos(math.pi * 2 * (23 / 24)), R * math.cos(math.pi * (1 / 6)), R * math.sin(math.pi * (1 / 6)) * math.sin(math.pi * 2 * (23 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (23 / 24), math.pi * (1 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (2 / 6)) * math.cos(math.pi * 2 * (0 / 24)), R * math.cos(math.pi * (2 / 6)), R * math.sin(math.pi * (2 / 6)) * math.sin(math.pi * 2 * (0 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (0 / 24), math.pi * (2 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (2 / 6)) * math.cos(math.pi * 2 * (1 / 24)), R * math.cos(math.pi * (2 / 6)), R * math.sin(math.pi * (2 / 6)) * math.sin(math.pi * 2 * (1 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (1 / 24), math.pi * (2 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (2 / 6)) * math.cos(math.pi * 2 * (2 / 24)), R * math.cos(math.pi * (2 / 6)), R * math.sin(math.pi * (2 / 6)) * math.sin(math.pi * 2 * (2 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (2 / 24), math.pi * (2 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (2 / 6)) * math.cos(math.pi * 2 * (3 / 24)), R * math.cos(math.pi * (2 / 6)), R * math.sin(math.pi * (2 / 6)) * math.sin(math.pi * 2 * (3 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (3 / 24), math.pi * (2 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (2 / 6)) * math.cos(math.pi * 2 * (4 / 24)), R * math.cos(math.pi * (2 / 6)), R * math.sin(math.pi * (2 / 6)) * math.sin(math.pi * 2 * (4 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (4 / 24), math.pi * (2 / 6)), Material = Enum.Material.Slate, Color = SLATE2, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (2 / 6)) * math.cos(math.pi * 2 * (5 / 24)), R * math.cos(math.pi * (2 / 6)), R * math.sin(math.pi * (2 / 6)) * math.sin(math.pi * 2 * (5 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (5 / 24), math.pi * (2 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (2 / 6)) * math.cos(math.pi * 2 * (6 / 24)), R * math.cos(math.pi * (2 / 6)), R * math.sin(math.pi * (2 / 6)) * math.sin(math.pi * 2 * (6 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (6 / 24), math.pi * (2 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0.12 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (2 / 6)) * math.cos(math.pi * 2 * (7 / 24)), R * math.cos(math.pi * (2 / 6)), R * math.sin(math.pi * (2 / 6)) * math.sin(math.pi * 2 * (7 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (7 / 24), math.pi * (2 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (2 / 6)) * math.cos(math.pi * 2 * (8 / 24)), R * math.cos(math.pi * (2 / 6)), R * math.sin(math.pi * (2 / 6)) * math.sin(math.pi * 2 * (8 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (8 / 24), math.pi * (2 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (2 / 6)) * math.cos(math.pi * 2 * (9 / 24)), R * math.cos(math.pi * (2 / 6)), R * math.sin(math.pi * (2 / 6)) * math.sin(math.pi * 2 * (9 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (9 / 24), math.pi * (2 / 6)), Material = Enum.Material.Slate, Color = SLATE2, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (2 / 6)) * math.cos(math.pi * 2 * (10 / 24)), R * math.cos(math.pi * (2 / 6)), R * math.sin(math.pi * (2 / 6)) * math.sin(math.pi * 2 * (10 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (10 / 24), math.pi * (2 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (2 / 6)) * math.cos(math.pi * 2 * (11 / 24)), R * math.cos(math.pi * (2 / 6)), R * math.sin(math.pi * (2 / 6)) * math.sin(math.pi * 2 * (11 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (11 / 24), math.pi * (2 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (2 / 6)) * math.cos(math.pi * 2 * (12 / 24)), R * math.cos(math.pi * (2 / 6)), R * math.sin(math.pi * (2 / 6)) * math.sin(math.pi * 2 * (12 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (12 / 24), math.pi * (2 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (2 / 6)) * math.cos(math.pi * 2 * (13 / 24)), R * math.cos(math.pi * (2 / 6)), R * math.sin(math.pi * (2 / 6)) * math.sin(math.pi * 2 * (13 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (13 / 24), math.pi * (2 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0.12 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (2 / 6)) * math.cos(math.pi * 2 * (14 / 24)), R * math.cos(math.pi * (2 / 6)), R * math.sin(math.pi * (2 / 6)) * math.sin(math.pi * 2 * (14 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (14 / 24), math.pi * (2 / 6)), Material = Enum.Material.Slate, Color = SLATE2, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (2 / 6)) * math.cos(math.pi * 2 * (15 / 24)), R * math.cos(math.pi * (2 / 6)), R * math.sin(math.pi * (2 / 6)) * math.sin(math.pi * 2 * (15 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (15 / 24), math.pi * (2 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (2 / 6)) * math.cos(math.pi * 2 * (16 / 24)), R * math.cos(math.pi * (2 / 6)), R * math.sin(math.pi * (2 / 6)) * math.sin(math.pi * 2 * (16 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (16 / 24), math.pi * (2 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (2 / 6)) * math.cos(math.pi * 2 * (17 / 24)), R * math.cos(math.pi * (2 / 6)), R * math.sin(math.pi * (2 / 6)) * math.sin(math.pi * 2 * (17 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (17 / 24), math.pi * (2 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (2 / 6)) * math.cos(math.pi * 2 * (18 / 24)), R * math.cos(math.pi * (2 / 6)), R * math.sin(math.pi * (2 / 6)) * math.sin(math.pi * 2 * (18 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (18 / 24), math.pi * (2 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (2 / 6)) * math.cos(math.pi * 2 * (19 / 24)), R * math.cos(math.pi * (2 / 6)), R * math.sin(math.pi * (2 / 6)) * math.sin(math.pi * 2 * (19 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (19 / 24), math.pi * (2 / 6)), Material = Enum.Material.Slate, Color = SLATE2, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (2 / 6)) * math.cos(math.pi * 2 * (20 / 24)), R * math.cos(math.pi * (2 / 6)), R * math.sin(math.pi * (2 / 6)) * math.sin(math.pi * 2 * (20 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (20 / 24), math.pi * (2 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0.12 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (2 / 6)) * math.cos(math.pi * 2 * (21 / 24)), R * math.cos(math.pi * (2 / 6)), R * math.sin(math.pi * (2 / 6)) * math.sin(math.pi * 2 * (21 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (21 / 24), math.pi * (2 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (2 / 6)) * math.cos(math.pi * 2 * (22 / 24)), R * math.cos(math.pi * (2 / 6)), R * math.sin(math.pi * (2 / 6)) * math.sin(math.pi * 2 * (22 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (22 / 24), math.pi * (2 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (2 / 6)) * math.cos(math.pi * 2 * (23 / 24)), R * math.cos(math.pi * (2 / 6)), R * math.sin(math.pi * (2 / 6)) * math.sin(math.pi * 2 * (23 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (23 / 24), math.pi * (2 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (3 / 6)) * math.cos(math.pi * 2 * (0 / 24)), R * math.cos(math.pi * (3 / 6)), R * math.sin(math.pi * (3 / 6)) * math.sin(math.pi * 2 * (0 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (0 / 24), math.pi * (3 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (3 / 6)) * math.cos(math.pi * 2 * (1 / 24)), R * math.cos(math.pi * (3 / 6)), R * math.sin(math.pi * (3 / 6)) * math.sin(math.pi * 2 * (1 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (1 / 24), math.pi * (3 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (3 / 6)) * math.cos(math.pi * 2 * (2 / 24)), R * math.cos(math.pi * (3 / 6)), R * math.sin(math.pi * (3 / 6)) * math.sin(math.pi * 2 * (2 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (2 / 24), math.pi * (3 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (3 / 6)) * math.cos(math.pi * 2 * (3 / 24)), R * math.cos(math.pi * (3 / 6)), R * math.sin(math.pi * (3 / 6)) * math.sin(math.pi * 2 * (3 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (3 / 24), math.pi * (3 / 6)), Material = Enum.Material.Slate, Color = SLATE2, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (3 / 6)) * math.cos(math.pi * 2 * (4 / 24)), R * math.cos(math.pi * (3 / 6)), R * math.sin(math.pi * (3 / 6)) * math.sin(math.pi * 2 * (4 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (4 / 24), math.pi * (3 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (3 / 6)) * math.cos(math.pi * 2 * (5 / 24)), R * math.cos(math.pi * (3 / 6)), R * math.sin(math.pi * (3 / 6)) * math.sin(math.pi * 2 * (5 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (5 / 24), math.pi * (3 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0.12 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (3 / 6)) * math.cos(math.pi * 2 * (6 / 24)), R * math.cos(math.pi * (3 / 6)), R * math.sin(math.pi * (3 / 6)) * math.sin(math.pi * 2 * (6 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (6 / 24), math.pi * (3 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (3 / 6)) * math.cos(math.pi * 2 * (7 / 24)), R * math.cos(math.pi * (3 / 6)), R * math.sin(math.pi * (3 / 6)) * math.sin(math.pi * 2 * (7 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (7 / 24), math.pi * (3 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (3 / 6)) * math.cos(math.pi * 2 * (8 / 24)), R * math.cos(math.pi * (3 / 6)), R * math.sin(math.pi * (3 / 6)) * math.sin(math.pi * 2 * (8 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (8 / 24), math.pi * (3 / 6)), Material = Enum.Material.Slate, Color = SLATE2, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (3 / 6)) * math.cos(math.pi * 2 * (9 / 24)), R * math.cos(math.pi * (3 / 6)), R * math.sin(math.pi * (3 / 6)) * math.sin(math.pi * 2 * (9 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (9 / 24), math.pi * (3 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (3 / 6)) * math.cos(math.pi * 2 * (10 / 24)), R * math.cos(math.pi * (3 / 6)), R * math.sin(math.pi * (3 / 6)) * math.sin(math.pi * 2 * (10 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (10 / 24), math.pi * (3 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (3 / 6)) * math.cos(math.pi * 2 * (11 / 24)), R * math.cos(math.pi * (3 / 6)), R * math.sin(math.pi * (3 / 6)) * math.sin(math.pi * 2 * (11 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (11 / 24), math.pi * (3 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (3 / 6)) * math.cos(math.pi * 2 * (12 / 24)), R * math.cos(math.pi * (3 / 6)), R * math.sin(math.pi * (3 / 6)) * math.sin(math.pi * 2 * (12 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (12 / 24), math.pi * (3 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0.12 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (3 / 6)) * math.cos(math.pi * 2 * (13 / 24)), R * math.cos(math.pi * (3 / 6)), R * math.sin(math.pi * (3 / 6)) * math.sin(math.pi * 2 * (13 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (13 / 24), math.pi * (3 / 6)), Material = Enum.Material.Slate, Color = SLATE2, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (3 / 6)) * math.cos(math.pi * 2 * (14 / 24)), R * math.cos(math.pi * (3 / 6)), R * math.sin(math.pi * (3 / 6)) * math.sin(math.pi * 2 * (14 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (14 / 24), math.pi * (3 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (3 / 6)) * math.cos(math.pi * 2 * (15 / 24)), R * math.cos(math.pi * (3 / 6)), R * math.sin(math.pi * (3 / 6)) * math.sin(math.pi * 2 * (15 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (15 / 24), math.pi * (3 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (3 / 6)) * math.cos(math.pi * 2 * (16 / 24)), R * math.cos(math.pi * (3 / 6)), R * math.sin(math.pi * (3 / 6)) * math.sin(math.pi * 2 * (16 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (16 / 24), math.pi * (3 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (3 / 6)) * math.cos(math.pi * 2 * (17 / 24)), R * math.cos(math.pi * (3 / 6)), R * math.sin(math.pi * (3 / 6)) * math.sin(math.pi * 2 * (17 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (17 / 24), math.pi * (3 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (3 / 6)) * math.cos(math.pi * 2 * (18 / 24)), R * math.cos(math.pi * (3 / 6)), R * math.sin(math.pi * (3 / 6)) * math.sin(math.pi * 2 * (18 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (18 / 24), math.pi * (3 / 6)), Material = Enum.Material.Slate, Color = SLATE2, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (3 / 6)) * math.cos(math.pi * 2 * (19 / 24)), R * math.cos(math.pi * (3 / 6)), R * math.sin(math.pi * (3 / 6)) * math.sin(math.pi * 2 * (19 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (19 / 24), math.pi * (3 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0.12 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (3 / 6)) * math.cos(math.pi * 2 * (20 / 24)), R * math.cos(math.pi * (3 / 6)), R * math.sin(math.pi * (3 / 6)) * math.sin(math.pi * 2 * (20 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (20 / 24), math.pi * (3 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (3 / 6)) * math.cos(math.pi * 2 * (21 / 24)), R * math.cos(math.pi * (3 / 6)), R * math.sin(math.pi * (3 / 6)) * math.sin(math.pi * 2 * (21 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (21 / 24), math.pi * (3 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (3 / 6)) * math.cos(math.pi * 2 * (22 / 24)), R * math.cos(math.pi * (3 / 6)), R * math.sin(math.pi * (3 / 6)) * math.sin(math.pi * 2 * (22 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (22 / 24), math.pi * (3 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (3 / 6)) * math.cos(math.pi * 2 * (23 / 24)), R * math.cos(math.pi * (3 / 6)), R * math.sin(math.pi * (3 / 6)) * math.sin(math.pi * 2 * (23 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (23 / 24), math.pi * (3 / 6)), Material = Enum.Material.Slate, Color = SLATE2, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (4 / 6)) * math.cos(math.pi * 2 * (0 / 24)), R * math.cos(math.pi * (4 / 6)), R * math.sin(math.pi * (4 / 6)) * math.sin(math.pi * 2 * (0 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (0 / 24), math.pi * (4 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (4 / 6)) * math.cos(math.pi * 2 * (1 / 24)), R * math.cos(math.pi * (4 / 6)), R * math.sin(math.pi * (4 / 6)) * math.sin(math.pi * 2 * (1 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (1 / 24), math.pi * (4 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (4 / 6)) * math.cos(math.pi * 2 * (2 / 24)), R * math.cos(math.pi * (4 / 6)), R * math.sin(math.pi * (4 / 6)) * math.sin(math.pi * 2 * (2 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (2 / 24), math.pi * (4 / 6)), Material = Enum.Material.Slate, Color = SLATE2, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (4 / 6)) * math.cos(math.pi * 2 * (3 / 24)), R * math.cos(math.pi * (4 / 6)), R * math.sin(math.pi * (4 / 6)) * math.sin(math.pi * 2 * (3 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (3 / 24), math.pi * (4 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (4 / 6)) * math.cos(math.pi * 2 * (4 / 24)), R * math.cos(math.pi * (4 / 6)), R * math.sin(math.pi * (4 / 6)) * math.sin(math.pi * 2 * (4 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (4 / 24), math.pi * (4 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0.12 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (4 / 6)) * math.cos(math.pi * 2 * (5 / 24)), R * math.cos(math.pi * (4 / 6)), R * math.sin(math.pi * (4 / 6)) * math.sin(math.pi * 2 * (5 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (5 / 24), math.pi * (4 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (4 / 6)) * math.cos(math.pi * 2 * (6 / 24)), R * math.cos(math.pi * (4 / 6)), R * math.sin(math.pi * (4 / 6)) * math.sin(math.pi * 2 * (6 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (6 / 24), math.pi * (4 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (4 / 6)) * math.cos(math.pi * 2 * (7 / 24)), R * math.cos(math.pi * (4 / 6)), R * math.sin(math.pi * (4 / 6)) * math.sin(math.pi * 2 * (7 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (7 / 24), math.pi * (4 / 6)), Material = Enum.Material.Slate, Color = SLATE2, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (4 / 6)) * math.cos(math.pi * 2 * (8 / 24)), R * math.cos(math.pi * (4 / 6)), R * math.sin(math.pi * (4 / 6)) * math.sin(math.pi * 2 * (8 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (8 / 24), math.pi * (4 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (4 / 6)) * math.cos(math.pi * 2 * (9 / 24)), R * math.cos(math.pi * (4 / 6)), R * math.sin(math.pi * (4 / 6)) * math.sin(math.pi * 2 * (9 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (9 / 24), math.pi * (4 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (4 / 6)) * math.cos(math.pi * 2 * (10 / 24)), R * math.cos(math.pi * (4 / 6)), R * math.sin(math.pi * (4 / 6)) * math.sin(math.pi * 2 * (10 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (10 / 24), math.pi * (4 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (4 / 6)) * math.cos(math.pi * 2 * (11 / 24)), R * math.cos(math.pi * (4 / 6)), R * math.sin(math.pi * (4 / 6)) * math.sin(math.pi * 2 * (11 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (11 / 24), math.pi * (4 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0.12 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (4 / 6)) * math.cos(math.pi * 2 * (12 / 24)), R * math.cos(math.pi * (4 / 6)), R * math.sin(math.pi * (4 / 6)) * math.sin(math.pi * 2 * (12 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (12 / 24), math.pi * (4 / 6)), Material = Enum.Material.Slate, Color = SLATE2, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (4 / 6)) * math.cos(math.pi * 2 * (13 / 24)), R * math.cos(math.pi * (4 / 6)), R * math.sin(math.pi * (4 / 6)) * math.sin(math.pi * 2 * (13 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (13 / 24), math.pi * (4 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (4 / 6)) * math.cos(math.pi * 2 * (14 / 24)), R * math.cos(math.pi * (4 / 6)), R * math.sin(math.pi * (4 / 6)) * math.sin(math.pi * 2 * (14 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (14 / 24), math.pi * (4 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (4 / 6)) * math.cos(math.pi * 2 * (15 / 24)), R * math.cos(math.pi * (4 / 6)), R * math.sin(math.pi * (4 / 6)) * math.sin(math.pi * 2 * (15 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (15 / 24), math.pi * (4 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (4 / 6)) * math.cos(math.pi * 2 * (16 / 24)), R * math.cos(math.pi * (4 / 6)), R * math.sin(math.pi * (4 / 6)) * math.sin(math.pi * 2 * (16 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (16 / 24), math.pi * (4 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (4 / 6)) * math.cos(math.pi * 2 * (17 / 24)), R * math.cos(math.pi * (4 / 6)), R * math.sin(math.pi * (4 / 6)) * math.sin(math.pi * 2 * (17 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (17 / 24), math.pi * (4 / 6)), Material = Enum.Material.Slate, Color = SLATE2, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (4 / 6)) * math.cos(math.pi * 2 * (18 / 24)), R * math.cos(math.pi * (4 / 6)), R * math.sin(math.pi * (4 / 6)) * math.sin(math.pi * 2 * (18 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (18 / 24), math.pi * (4 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0.12 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (4 / 6)) * math.cos(math.pi * 2 * (19 / 24)), R * math.cos(math.pi * (4 / 6)), R * math.sin(math.pi * (4 / 6)) * math.sin(math.pi * 2 * (19 / 224)))) * CFrame.Angles(0, -math.pi * 2 * (19 / 24), math.pi * (4 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (4 / 6)) * math.cos(math.pi * 2 * (20 / 24)), R * math.cos(math.pi * (4 / 6)), R * math.sin(math.pi * (4 / 6)) * math.sin(math.pi * 2 * (20 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (20 / 24), math.pi * (4 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (4 / 6)) * math.cos(math.pi * 2 * (21 / 24)), R * math.cos(math.pi * (4 / 6)), R * math.sin(math.pi * (4 / 6)) * math.sin(math.pi * 2 * (21 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (21 / 24), math.pi * (4 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (4 / 6)) * math.cos(math.pi * 2 * (22 / 24)), R * math.cos(math.pi * (4 / 6)), R * math.sin(math.pi * (4 / 6)) * math.sin(math.pi * 2 * (22 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (22 / 24), math.pi * (4 / 6)), Material = Enum.Material.Slate, Color = SLATE2, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (4 / 6)) * math.cos(math.pi * 2 * (23 / 24)), R * math.cos(math.pi * (4 / 6)), R * math.sin(math.pi * (4 / 6)) * math.sin(math.pi * 2 * (23 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (23 / 24), math.pi * (4 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (5 / 6)) * math.cos(math.pi * 2 * (0 / 24)), R * math.cos(math.pi * (5 / 6)), R * math.sin(math.pi * (5 / 6)) * math.sin(math.pi * 2 * (0 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (0 / 24), math.pi * (5 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (5 / 6)) * math.cos(math.pi * 2 * (1 / 24)), R * math.cos(math.pi * (5 / 6)), R * math.sin(math.pi * (5 / 6)) * math.sin(math.pi * 2 * (1 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (1 / 24), math.pi * (5 / 6)), Material = Enum.Material.Slate, Color = SLATE2, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (5 / 6)) * math.cos(math.pi * 2 * (2 / 24)), R * math.cos(math.pi * (5 / 6)), R * math.sin(math.pi * (5 / 6)) * math.sin(math.pi * 2 * (2 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (2 / 24), math.pi * (5 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (5 / 6)) * math.cos(math.pi * 2 * (3 / 24)), R * math.cos(math.pi * (5 / 6)), R * math.sin(math.pi * (5 / 6)) * math.sin(math.pi * 2 * (3 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (3 / 24), math.pi * (5 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0.12 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (5 / 6)) * math.cos(math.pi * 2 * (4 / 24)), R * math.cos(math.pi * (5 / 6)), R * math.sin(math.pi * (5 / 6)) * math.sin(math.pi * 2 * (4 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (4 / 24), math.pi * (5 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (5 / 6)) * math.cos(math.pi * 2 * (5 / 24)), R * math.cos(math.pi * (5 / 6)), R * math.sin(math.pi * (5 / 6)) * math.sin(math.pi * 2 * (5 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (5 / 24), math.pi * (5 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (5 / 6)) * math.cos(math.pi * 2 * (6 / 24)), R * math.cos(math.pi * (5 / 6)), R * math.sin(math.pi * (5 / 6)) * math.sin(math.pi * 2 * (6 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (6 / 24), math.pi * (5 / 6)), Material = Enum.Material.Slate, Color = SLATE2, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (5 / 6)) * math.cos(math.pi * 2 * (7 / 24)), R * math.cos(math.pi * (5 / 6)), R * math.sin(math.pi * (5 / 6)) * math.sin(math.pi * 2 * (7 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (7 / 24), math.pi * (5 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (5 / 6)) * math.cos(math.pi * 2 * (8 / 24)), R * math.cos(math.pi * (5 / 6)), R * math.sin(math.pi * (5 / 6)) * math.sin(math.pi * 2 * (8 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (8 / 24), math.pi * (5 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (5 / 6)) * math.cos(math.pi * 2 * (9 / 24)), R * math.cos(math.pi * (5 / 6)), R * math.sin(math.pi * (5 / 6)) * math.sin(math.pi * 2 * (9 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (9 / 24), math.pi * (5 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (5 / 6)) * math.cos(math.pi * 2 * (10 / 24)), R * math.cos(math.pi * (5 / 6)), R * math.sin(math.pi * (5 / 6)) * math.sin(math.pi * 2 * (10 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (10 / 24), math.pi * (5 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0.12 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (5 / 6)) * math.cos(math.pi * 2 * (11 / 24)), R * math.cos(math.pi * (5 / 6)), R * math.sin(math.pi * (5 / 6)) * math.sin(math.pi * 2 * (11 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (11 / 24), math.pi * (5 / 6)), Material = Enum.Material.Slate, Color = SLATE2, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (5 / 6)) * math.cos(math.pi * 2 * (12 / 24)), R * math.cos(math.pi * (5 / 6)), R * math.sin(math.pi * (5 / 6)) * math.sin(math.pi * 2 * (12 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (12 / 24), math.pi * (5 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (5 / 6)) * math.cos(math.pi * 2 * (13 / 24)), R * math.cos(math.pi * (5 / 6)), R * math.sin(math.pi * (5 / 6)) * math.sin(math.pi * 2 * (13 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (13 / 24), math.pi * (5 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (5 / 6)) * math.cos(math.pi * 2 * (14 / 24)), R * math.cos(math.pi * (5 / 6)), R * math.sin(math.pi * (5 / 6)) * math.sin(math.pi * 2 * (14 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (14 / 24), math.pi * (5 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (5 / 6)) * math.cos(math.pi * 2 * (15 / 24)), R * math.cos(math.pi * (5 / 6)), R * math.sin(math.pi * (5 / 6)) * math.sin(math.pi * 2 * (15 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (15 / 24), math.pi * (5 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (5 / 6)) * math.cos(math.pi * 2 * (16 / 24)), R * math.cos(math.pi * (5 / 6)), R * math.sin(math.pi * (5 / 6)) * math.sin(math.pi * 2 * (16 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (16 / 24), math.pi * (5 / 6)), Material = Enum.Material.Slate, Color = SLATE2, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (5 / 6)) * math.cos(math.pi * 2 * (17 / 24)), R * math.cos(math.pi * (5 / 6)), R * math.sin(math.pi * (5 / 6)) * math.sin(math.pi * 2 * (17 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (17 / 24), math.pi * (5 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0.12 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (5 / 6)) * math.cos(math.pi * 2 * (18 / 24)), R * math.cos(math.pi * (5 / 6)), R * math.sin(math.pi * (5 / 6)) * math.sin(math.pi * 2 * (18 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (18 / 24), math.pi * (5 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (5 / 6)) * math.cos(math.pi * 2 * (19 / 24)), R * math.cos(math.pi * (5 / 6)), R * math.sin(math.pi * (5 / 6)) * math.sin(math.pi * 2 * (19 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (19 / 24), math.pi * (5 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (5 / 6)) * math.cos(math.pi * 2 * (20 / 24)), R * math.cos(math.pi * (5 / 6)), R * math.sin(math.pi * (5 / 6)) * math.sin(math.pi * 2 * (20 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (20 / 24), math.pi * (5 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (5 / 6)) * math.cos(math.pi * 2 * (21 / 24)), R * math.cos(math.pi * (5 / 6)), R * math.sin(math.pi * (5 / 6)) * math.sin(math.pi * 2 * (21 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (21 / 24), math.pi * (5 / 6)), Material = Enum.Material.Slate, Color = SLATE2, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (5 / 6)) * math.cos(math.pi * 2 * (22 / 24)), R * math.cos(math.pi * (5 / 6)), R * math.sin(math.pi * (5 / 6)) * math.sin(math.pi * 2 * (22 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (22 / 24), math.pi * (5 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0 })
    place(F, { Size = Vector3.new(20, 22, 8), CFrame = CFrame.new(CAVE_POS + Vector3.new(R * math.sin(math.pi * (5 / 6)) * math.cos(math.pi * 2 * (23 / 24)), R * math.cos(math.pi * (5 / 6)), R * math.sin(math.pi * (5 / 6)) * math.sin(math.pi * 2 * (23 / 24)))) * CFrame.Angles(0, -math.pi * 2 * (23 / 24), math.pi * (5 / 6)), Material = Enum.Material.Slate, Color = SLATE, Transparency = 0 })
    -- 顶部收口 8 块, 球壳不漏天, 不是一块巨大平板
    place(F, { Size = Vector3.new(18, 8, 18), CFrame = CFrame.new(CAVE_POS + Vector3.new(math.cos((0 / 6) * math.pi * 2) * 34, 132, math.sin((0 / 6) * math.pi * 2) * 34)), Material = Enum.Material.Slate, Color = DARK })
    place(F, { Size = Vector3.new(18, 8, 18), CFrame = CFrame.new(CAVE_POS + Vector3.new(math.cos((1 / 6) * math.pi * 2) * 34, 132, math.sin((1 / 6) * math.pi * 2) * 34)), Material = Enum.Material.Slate, Color = DARK })
    place(F, { Size = Vector3.new(18, 8, 18), CFrame = CFrame.new(CAVE_POS + Vector3.new(math.cos((2 / 6) * math.pi * 2) * 34, 132, math.sin((2 / 6) * math.pi * 2) * 34)), Material = Enum.Material.Slate, Color = DARK })
    place(F, { Size = Vector3.new(18, 8, 18), CFrame = CFrame.new(CAVE_POS + Vector3.new(math.cos((3 / 6) * math.pi * 2) * 34, 132, math.sin((3 / 6) * math.pi * 2) * 34)), Material = Enum.Material.Slate, Color = DARK })
    place(F, { Size = Vector3.new(18, 8, 18), CFrame = CFrame.new(CAVE_POS + Vector3.new(math.cos((4 / 6) * math.pi * 2) * 34, 132, math.sin((4 / 6) * math.pi * 2) * 34)), Material = Enum.Material.Slate, Color = DARK })
    place(F, { Size = Vector3.new(18, 8, 18), CFrame = CFrame.new(CAVE_POS + Vector3.new(math.cos((5 / 6) * math.pi * 2) * 34, 132, math.sin((5 / 6) * math.pi * 2) * 34)), Material = Enum.Material.Slate, Color = DARK })
    -- 内壁 12 盏青光小灯, 挂壳不挂人
    lightRing(F, CAVE_POS, 118, 26, 12, CYAN)
    -- 环形走廊 12 段, 贴着球壳内壁一圈
    place(F, { Size = Vector3.new(16, 2, 10), CFrame = CFrame.new(CAVE_POS + Vector3.new(math.cos((5 / 8) * math.pi * 2) * 96, 0, math.sin((5 / 8) * math.pi * 2) * 96)) * CFrame.Angles(0, -(5 / 8) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = SLATE2 })
    place(F, { Size = Vector3.new(16, 2, 10), CFrame = CFrame.new(CAVE_POS + Vector3.new(math.cos((6 / 8) * math.pi * 2) * 96, 0, math.sin((6 / 8) * math.pi * 2) * 96)) * CFrame.Angles(0, -(6 / 8) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = SLATE2 })
    place(F, { Size = Vector3.new(16, 2, 10), CFrame = CFrame.new(CAVE_POS + Vector3.new(math.cos((7 / 8) * math.pi * 2) * 96, 0, math.sin((7 / 8) * math.pi * 2) * 96)) * CFrame.Angles(0, -(7 / 8) * math.pi * 2, 0), Material = Enum.Material.Metal, Color = SLATE2 })
    return F
end
-- >>>>>>>>>> 第 7 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 8 段开始 <<<<<<<<<<
-- 接第 7 段, 按顺序拼接
-- 依赖: place, makeLetter 内定义, nearWatch, buildGate, altarBusy, flow
-- 第 8 段: 诡异基地祭坛, 可互动核心, SONIC 贴内壁, 漂亮返回门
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
local function buildCaveAltar(F)
    -- 祭坛 4 层递减圆台, 中心留互动核心
    place(F, { Shape = Enum.PartType.Cylinder, Size = Vector3.new(3, 76, 76), CFrame = CFrame.new(CAVE_POS + Vector3.new(0, 2, 0)) * CFrame.Angles(0, 0, math.pi * 0.5), Material = Enum.Material.Slate, Color = SLATE2 })
    place(F, { Shape = Enum.PartType.Cylinder, Size = Vector3.new(3, 60, 60), CFrame = CFrame.new(CAVE_POS + Vector3.new(0, 5, 0)) * CFrame.Angles(0, 0, math.pi * 0.5), Material = Enum.Material.Slate, Color = SLATE2 })
    place(F, { Shape = Enum.PartType.Cylinder, Size = Vector3.new(3, 44, 44), CFrame = CFrame.new(CAVE_POS + Vector3.new(0, 8, 0)) * CFrame.Angles(0, 0, math.pi * 0.5), Material = Enum.Material.Slate, Color = SLATE2 })
    place(F, { Shape = Enum.PartType.Cylinder, Size = Vector3.new(3, 28, 28), CFrame = CFrame.new(CAVE_POS + Vector3.new(0, 11, 0)) * CFrame.Angles(0, 0, math.pi * 0.5), Material = Enum.Material.Slate, Color = SLATE2 })
    -- 地面同心符文圈 16 块贴地小方块
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CAVE_POS + Vector3.new(math.cos((0 / 16) * math.pi * 2) * 56, 1, math.sin((0 / 16) * math.pi * 2) * 56)) * CFrame.Angles(0, -(0 / 16) * math.pi * 2, 0), Material = Enum.Material.Neon, Color = CYAN, Transparency = 0.3 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CAVE_POS + Vector3.new(math.cos((1 / 16) * math.pi * 2) * 56, 1, math.sin((1 / 16) * math.pi * 2) * 56)) * CFrame.Angles(0, -(1 / 16) * math.pi * 2, 0), Material = Enum.Material.Neon, Color = CYAN, Transparency = 0.3 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CAVE_POS + Vector3.new(math.cos((2 / 16) * math.pi * 2) * 56, 1, math.sin((2 / 16) * math.pi * 2) * 56)) * CFrame.Angles(0, -(2 / 16) * math.pi * 2, 0), Material = Enum.Material.Neon, Color = CYAN, Transparency = 0.3 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CAVE_POS + Vector3.new(math.cos((3 / 16) * math.pi * 2) * 56, 1, math.sin((3 / 16) * math.pi * 2) * 56)) * CFrame.Angles(0, -(3 / 16) * math.pi * 2, 0), Material = Enum.Material.Neon, Color = CYAN, Transparency = 0.3 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CAVE_POS + Vector3.new(math.cos((4 / 16) * math.pi * 2) * 56, 1, math.sin((4 / 16) * math.pi * 2) * 56)) * CFrame.Angles(0, -(4 / 16) * math.pi * 2, 0), Material = Enum.Material.Neon, Color = CYAN, Transparency = 0.3 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CAVE_POS + Vector3.new(math.cos((5 / 16) * math.pi * 2) * 56, 1, math.sin((5 / 16) * math.pi * 2) * 56)) * CFrame.Angles(0, -(5 / 16) * math.pi * 2, 0), Material = Enum.Material.Neon, Color = CYAN, Transparency = 0.3 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CAVE_POS + Vector3.new(math.cos((6 / 16) * math.pi * 2) * 56, 1, math.sin((6 / 16) * math.pi * 2) * 56)) * CFrame.Angles(0, -(6 / 16) * math.pi * 2, 0), Material = Enum.Material.Neon, Color = CYAN, Transparency = 0.3 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CAVE_POS + Vector3.new(math.cos((7 / 16) * math.pi * 2) * 56, 1, math.sin((7 / 16) * math.pi * 2) * 56)) * CFrame.Angles(0, -(7 / 16) * math.pi * 2, 0), Material = Enum.Material.Neon, Color = CYAN, Transparency = 0.3 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CAVE_POS + Vector3.new(math.cos((8 / 16) * math.pi * 2) * 56, 1, math.sin((8 / 16) * math.pi * 2) * 56)) * CFrame.Angles(0, -(8 / 16) * math.pi * 2, 0), Material = Enum.Material.Neon, Color = CYAN, Transparency = 0.3 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CAVE_POS + Vector3.new(math.cos((9 / 16) * math.pi * 2) * 56, 1, math.sin((9 / 16) * math.pi * 2) * 56)) * CFrame.Angles(0, -(9 / 16) * math.pi * 2, 0), Material = Enum.Material.Neon, Color = CYAN, Transparency = 0.3 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CAVE_POS + Vector3.new(math.cos((10 / 16) * math.pi * 2) * 56, 1, math.sin((10 / 16) * math.pi * 2) * 56)) * CFrame.Angles(0, -(10 / 16) * math.pi * 2, 0), Material = Enum.Material.Neon, Color = CYAN, Transparency = 0.3 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CAVE_POS + Vector3.new(math.cos((11 / 16) * math.pi * 2) * 56, 1, math.sin((11 / 16) * math.pi * 2) * 56)) * CFrame.Angles(0, -(11 / 16) * math.pi * 2, 0), Material = Enum.Material.Neon, Color = CYAN, Transparency = 0.3 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CAVE_POS + Vector3.new(math.cos((12 / 16) * math.pi * 2) * 56, 1, math.sin((12 / 16) * math.pi * 2) * 56)) * CFrame.Angles(0, -(12 / 16) * math.pi * 2, 0), Material = Enum.Material.Neon, Color = CYAN, Transparency = 0.3 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CAVE_POS + Vector3.new(math.cos((13 / 16) * math.pi * 2) * 56, 1, math.sin((13 / 16) * math.pi * 2) * 56)) * CFrame.Angles(0, -(13 / 16) * math.pi * 2, 0), Material = Enum.Material.Neon, Color = CYAN, Transparency = 0.3 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CAVE_POS + Vector3.new(math.cos((14 / 16) * math.pi * 2) * 56, 1, math.sin((14 / 16) * math.pi * 2) * 56)) * CFrame.Angles(0, -(14 / 16) * math.pi * 2, 0), Material = Enum.Material.Neon, Color = CYAN, Transparency = 0.3 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CAVE_POS + Vector3.new(math.cos((15 / 16) * math.pi * 2) * 56, 1, math.sin((15 / 16) * math.pi * 2) * 56)) * CFrame.Angles(0, -(15 / 16) * math.pi * 2, 0), Material = Enum.Material.Neon, Color = CYAN, Transparency = 0.3 })
    -- 双锥发光核心, 可交互
    local coreA = place(F, { Size = Vector3.new(9, 9, 9), CFrame = CFrame.new(CAVE_POS + Vector3.new(0, 20, 0)) * CFrame.Angles(0, math.rad(45), math.rad(45)), Material = Enum.Material.Neon, Color = CYAN, Transparency = 0.22 })
    local coreB = place(F, { Size = Vector3.new(7, 7, 7), CFrame = CFrame.new(CAVE_POS + Vector3.new(0, 20, 0)) * CFrame.Angles(math.rad(45), 0, 0), Material = Enum.Material.Glass, Color = GLASS, Transparency = 0.3 })
    local clight = Instance.new("PointLight")
    clight.Color = CYAN
    clight.Range = 95
    clight.Brightness = 2
    clight.Parent = coreA
    -- SONIC 放大后规整贴到后方内壁, 不再散乱飘半空
    local tp = CAVE_POS + Vector3.new(-30, 30, -46)
    makeLetter(F, "S", tp + Vector3.new(0, 0, 0), CYAN)
    makeLetter(F, "O", tp + Vector3.new(19, 0, 0), CYAN)
    makeLetter(F, "N", tp + Vector3.new(38, 0, 0), CYAN)
    makeLetter(F, "I", tp + Vector3.new(58, 0, 0), CYAN)
    makeLetter(F, "C", tp + Vector3.new(72, 0, 0), CYAN)
    -- 矮水晶贴地, 不做巨大浅蓝竖条
    place(F, { Size = Vector3.new(3, 10 + 0, 3), CFrame = CFrame.new(CAVE_POS + Vector3.new(math.cos((0 / 8) * math.pi * 2) * 70, 5, math.sin((0 / 8) * math.pi * 2) * 70)) * CFrame.Angles(math.rad(6), (0 / 8) * math.pi * 2, math.rad(-6)), Material = Enum.Material.Glass, Color = GLASS, Transparency = 0.32 })
    place(F, { Size = Vector3.new(3, 10 + 4, 3), CFrame = CFrame.new(CAVE_POS + Vector3.new(math.cos((1 / 8) * math.pi * 2) * 70, 5, math.sin((1 / 8) * math.pi * 2) * 70)) * CFrame.Angles(math.rad(6), (1 / 8) * math.pi * 2, math.rad(-6)), Material = Enum.Material.Glass, Color = GLASS, Transparency = 0.32 })
    place(F, { Size = Vector3.new(3, 10 + 8, 3), CFrame = CFrame.new(CAVE_POS + Vector3.new(math.cos((2 / 8) * math.pi * 2) * 70, 5, math.sin((2 / 8) * math.pi * 2) * 70)) * CFrame.Angles(math.rad(6), (2 / 8) * math.pi * 2, math.rad(-6)), Material = Enum.Material.Glass, Color = GLASS, Transparency = 0.32 })
    place(F, { Size = Vector3.new(3, 10 + 0, 3), CFrame = CFrame.new(CAVE_POS + Vector3.new(math.cos((3 / 8) * math.pi * 2) * 70, 5, math.sin((3 / 8) * math.pi * 2) * 70)) * CFrame.Angles(math.rad(6), (3 / 8) * math.pi * 2, math.rad(-6)), Material = Enum.Material.Glass, Color = GLASS, Transparency = 0.32 })
    place(F, { Size = Vector3.new(3, 10 + 4, 3), CFrame = CFrame.new(CAVE_POS + Vector3.new(math.cos((4 / 8) * math.pi * 2) * 70, 5, math.sin((4 / 8) * math.pi * 2) * 70)) * CFrame.Angles(math.rad(6), (4 / 8) * math.pi * 2, math.rad(-6)), Material = Enum.Material.Glass, Color = GLASS, Transparency = 0.32 })
    place(F, { Size = Vector3.new(3, 10 + 8, 3), CFrame = CFrame.new(CAVE_POS + Vector3.new(math.cos((5 / 8) * math.pi * 2) * 70, 5, math.sin((5 / 8) * math.pi * 2) * 70)) * CFrame.Angles(math.rad(6), (5 / 8) * math.pi * 2, math.rad(-6)), Material = Enum.Material.Glass, Color = GLASS, Transparency = 0.32 })
    place(F, { Size = Vector3.new(3, 10 + 0, 3), CFrame = CFrame.new(CAVE_POS + Vector3.new(math.cos((6 / 8) * math.pi * 2) * 70, 5, math.sin((6 / 8) * math.pi * 2) * 70)) * CFrame.Angles(math.rad(6), (6 / 8) * math.pi * 2, math.rad(-6)), Material = Enum.Material.Glass, Color = GLASS, Transparency = 0.32 })
    place(F, { Size = Vector3.new(3, 10 + 4, 3), CFrame = CFrame.new(CAVE_POS + Vector3.new(math.cos((7 / 8) * math.pi * 2) * 70, 5, math.sin((7 / 8) * math.pi * 2) * 70)) * CFrame.Angles(math.rad(6), (7 / 8) * math.pi * 2, math.rad(-6)), Material = Enum.Material.Glass, Color = GLASS, Transparency = 0.32 })
    -- 可互动一: 靠近祭坛核心按提示, 12 块物理方块升起并旋转
    local prompt = Instance.new("ProximityPrompt")
    prompt.ActionText = "激活祭坛"
    prompt.ObjectText = "S O N I C 核心"
    prompt.HoldDuration = 0
    prompt.MaxActivationDistance = 16
    prompt.Parent = coreA
    prompt.Triggered:Connect(function()
        if altarBusy then return end
        altarBusy = true
        setBtn("活")
        local risers = {}
        for i = 0, 11 do
            local a = (i / 12) * math.pi * 2
            local low = CFrame.new(CAVE_POS + Vector3.new(math.cos(a) * 30, 2, math.sin(a) * 30))
            local high = low + Vector3.new(0, 26, 0)
            local p = place(F, { Size = Vector3.new(4, 4, 4), CFrame = low, Material = Enum.Material.Neon, Color = MINT, Transparency = 1 })
            table.insert(risers, { part = p, high = high })
        end
        for _, d in ipairs(risers) do
            tweenTo(d.part, d.high, 0.18, 0.7, Enum.EasingStyle.Back)
            task.wait(0.04)
        end
        spinPart(coreA, 4, 1.2)
        pulsePart(coreB, 0.05, 0.6, 2)
        for _, d in ipairs(risers) do
            tweenTo(d.part, d.high - Vector3.new(0, 26, 0), 1, 0.6)
        end
        task.wait(0.7)
        for _, d in ipairs(risers) do
            pcall(function() d.part:Destroy() end)
        end
        setBtn("洞")
        altarBusy = false
    end)
    -- 可互动二: 走到返回区才拼出薄荷绿返回拱门
    nearWatch(BACK_SPOT, 22, function()
        if backGateFolder then return end
        local cf = CFrame.new(CAVE_POS + Vector3.new(0, 2, 88))
        backGateFolder = buildGate(F, cf, MINT, function()
            if flow.toSky then flow.toSky() end
        end)
    end)
    return F
end
-- 说明: 本段所有方块都是物理 Part, 不用粒子, 不在玩家身上生成任何东西
-- 说明: 颜色统一走第 1 段常量, 避免各处硬编码导致色调打架
-- 说明: 每段 function 与 end 在本段内闭合, 跨段只靠拼接顺序调用
-- 说明: 拖拽阈值 3 保留, 点按钮不会把面板拖跑
-- 说明: 所有灯光挂在场景物件上, 玩家胸口不会被半透明球盖灰
-- 说明: 神殿 y=600, 矿洞 y=1500, 两处互不穿帮
-- 说明: 靠近才生成门, 不进场就凭空摆一块门板
-- 说明: 拼装动画用 TweenService 驱动物理方块, 不堆特效
-- 说明: 作者署名 李佳 (yuh5710t) 常驻悬浮球
-- 说明: 项目名只叫 S O N I C, 不加任何后缀
-- 说明: 变量状态只在第 1 段声明一次, 后面段不重置
-- 说明: 收起时所有方块散开淡出, 散完才拆 Folder
-- 说明: 本段所有方块都是物理 Part, 不用粒子, 不在玩家身上生成任何东西
-- 说明: 颜色统一走第 1 段常量, 避免各处硬编码导致色调打架
-- 说明: 每段 function 与 end 在本段内闭合, 跨段只靠拼接顺序调用
-- 说明: 拖拽阈值 3 保留, 点按钮不会把面板拖跑
-- 说明: 所有灯光挂在场景物件上, 玩家胸口不会被半透明球盖灰
-- 说明: 神殿 y=600, 矿洞 y=1500, 两处互不穿帮
-- 说明: 靠近才生成门, 不进场就凭空摆一块门板
-- 说明: 拼装动画用 TweenService 驱动物理方块, 不堆特效
-- 说明: 作者署名 李佳 (yuh5710t) 常驻悬浮球
-- 说明: 项目名只叫 S O N I C, 不加任何后缀
-- 说明: 变量状态只在第 1 段声明一次, 后面段不重置
-- 说明: 收起时所有方块散开淡出, 散完才拆 Folder
-- 说明: 本段所有方块都是物理 Part, 不用粒子, 不在玩家身上生成任何东西
-- 说明: 颜色统一走第 1 段常量, 避免各处硬编码导致色调打架
-- 说明: 每段 function 与 end 在本段内闭合, 跨段只靠拼接顺序调用
-- 说明: 拖拽阈值 3 保留, 点按钮不会把面板拖跑
-- 说明: 所有灯光挂在场景物件上, 玩家胸口不会被半透明球盖灰
-- 说明: 神殿 y=600, 矿洞 y=1500, 两处互不穿帮
-- 说明: 靠近才生成门, 不进场就凭空摆一块门板
-- 说明: 拼装动画用 TweenService 驱动物理方块, 不堆特效
-- 说明: 作者署名 李佳 (yuh5710t) 常驻悬浮球
-- 说明: 项目名只叫 S O N I C, 不加任何后缀
-- 说明: 变量状态只在第 1 段声明一次, 后面段不重置
-- >>>>>>>>>> 第 8 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 9 段开始 <<<<<<<<<<
-- 接第 8 段, 按顺序拼接, 最后一段
-- 依赖: fadeOut, grabParts, GateCleanup, buildCaveShell, buildCaveAltar
-- 第 9 段: 走进矿洞, 收起动画, 回传原位, 圆球点击
-- 走进神殿拱门后: 建球壳与祭坛, 落在祭坛前, 圆球显示 洞
flow.toCave = function()
    if busy then return end
    busy = true
    if not caveFolder then
        local F = Instance.new("Folder")
        F.Name = "SonicCave"
        F.Parent = workspace
        caveFolder = F
        buildCaveShell(F)
        buildCaveAltar(F)
        flyIn(grabParts(F), 1.4)
    end
    local hrp = getHRP()
    if hrp then
        freezeChar(true)
        hrp.CFrame = CFrame.new(CAVE_POS + Vector3.new(0, 5, 44), CAVE_POS)
        freezeChar(false)
    end
    setBtn("洞")
    busy = false
end
-- 从矿洞回神殿: 只把人送回落地点, 不拆场景
flow.toSky = function()
    if busy then return end
    busy = true
    local hrp = getHRP()
    if hrp then
        freezeChar(true)
        hrp.CFrame = CFrame.new(LAND_POS, SKY_POS)
        freezeChar(false)
    end
    setBtn("回")
    busy = false
end
-- 收起动画: 门先收, 神殿与球壳分两批散开淡出, 散完才拆
local function collapseAll()
    if gateFolder then
        GateCleanup(gateFolder)
        gateFolder = nil
    end
    if backGateFolder then
        GateCleanup(backGateFolder)
        backGateFolder = nil
    end
    if skyFolder then
        fadeOut(grabParts(skyFolder), 1.0)
    end
    task.wait(0.2)
    if caveFolder then
        fadeOut(grabParts(caveFolder), 1.2)
    end
    if skyFolder then
        pcall(function() skyFolder:Destroy() end)
        skyFolder = nil
    end
    if caveFolder then
        pcall(function() caveFolder:Destroy() end)
        caveFolder = nil
    end
    palaceOrb = nil
    altarBusy = false
end
-- 点第二下圆球: 先看收起, 再把人送回原位
local function goBack()
    if busy then return end
    busy = true
    setBtn("收")
    local hrp = getHRP()
    if hrp then freezeChar(true) end
    collapseAll()
    if hrp and savedCF then
        hrp.CFrame = savedCF
    end
    if hrp then freezeChar(false) end
    inside = false
    setBtn("传")
    busy = false
end
-- 点击双兼容: 有 Activated 用 Activated, 没有就退 MouseButton1Click
local clickSignal = btn.Activated or btn.MouseButton1Click
clickSignal:Connect(function()
    if inside then
        goBack()
    else
        goToSky()
    end
end)
-- 说明: 本段所有方块都是物理 Part, 不用粒子, 不在玩家身上生成任何东西
-- 说明: 颜色统一走第 1 段常量, 避免各处硬编码导致色调打架
-- 说明: 每段 function 与 end 在本段内闭合, 跨段只靠拼接顺序调用
-- 说明: 拖拽阈值 3 保留, 点按钮不会把面板拖跑
-- 说明: 所有灯光挂在场景物件上, 玩家胸口不会被半透明球盖灰
-- 说明: 神殿 y=600, 矿洞 y=1500, 两处互不穿帮
-- 说明: 靠近才生成门, 不进场就凭空摆一块门板
-- 说明: 拼装动画用 TweenService 驱动物理方块, 不堆特效
-- 说明: 作者署名 李佳 (yuh5710t) 常驻悬浮球
-- 说明: 项目名只叫 S O N I C, 不加任何后缀
-- 说明: 变量状态只在第 1 段声明一次, 后面段不重置
-- 说明: 收起时所有方块散开淡出, 散完才拆 Folder
-- 说明: 本段所有方块都是物理 Part, 不用粒子, 不在玩家身上生成任何东西
-- 说明: 颜色统一走第 1 段常量, 避免各处硬编码导致色调打架
-- 说明: 每段 function 与 end 在本段内闭合, 跨段只靠拼接顺序调用
-- 说明: 拖拽阈值 3 保留, 点按钮不会把面板拖跑
-- 说明: 所有灯光挂在场景物件上, 玩家胸口不会被半透明球盖灰
-- 说明: 神殿 y=600, 矿洞 y=1500, 两处互不穿帮
-- 说明: 靠近才生成门, 不进场就凭空摆一块门板
-- 说明: 拼装动画用 TweenService 驱动物理方块, 不堆特效
-- 说明: 作者署名 李佳 (yuh5710t) 常驻悬浮球
-- 说明: 项目名只叫 S O N I C, 不加任何后缀
-- 说明: 变量状态只在第 1 段声明一次, 后面段不重置
-- 说明: 收起时所有方块散开淡出, 散完才拆 Folder
-- 说明: 本段所有方块都是物理 Part, 不用粒子, 不在玩家身上生成任何东西
-- 说明: 颜色统一走第 1 段常量, 避免各处硬编码导致色调打架
-- 说明: 每段 function 与 end 在本段内闭合, 跨段只靠拼接顺序调用
-- 说明: 拖拽阈值 3 保留, 点按钮不会把面板拖跑
-- 说明: 所有灯光挂在场景物件上, 玩家胸口不会被半透明球盖灰
-- 说明: 神殿 y=600, 矿洞 y=1500, 两处互不穿帮
-- 说明: 靠近才生成门, 不进场就凭空摆一块门板
-- 说明: 拼装动画用 TweenService 驱动物理方块, 不堆特效
-- 说明: 作者署名 李佳 (yuh5710t) 常驻悬浮球
-- 说明: 项目名只叫 S O N I C, 不加任何后缀
-- 说明: 变量状态只在第 1 段声明一次, 后面段不重置
-- 说明: 收起时所有方块散开淡出, 散完才拆 Folder
-- 说明: 本段所有方块都是物理 Part, 不用粒子, 不在玩家身上生成任何东西
-- 说明: 颜色统一走第 1 段常量, 避免各处硬编码导致色调打架
-- 说明: 每段 function 与 end 在本段内闭合, 跨段只靠拼接顺序调用
-- 说明: 拖拽阈值 3 保留, 点按钮不会把面板拖跑
-- 说明: 所有灯光挂在场景物件上, 玩家胸口不会被半透明球盖灰
-- 说明: 神殿 y=600, 矿洞 y=1500, 两处互不穿帮
-- 说明: 靠近才生成门, 不进场就凭空摆一块门板
-- 说明: 拼装动画用 TweenService 驱动物理方块, 不堆特效
-- 说明: 作者署名 李佳 (yuh5710t) 常驻悬浮球
-- 说明: 项目名只叫 S O N I C, 不加任何后缀
-- 说明: 变量状态只在第 1 段声明一次, 后面段不重置
-- 说明: 收起时所有方块散开淡出, 散完才拆 Folder
-- 说明: 本段所有方块都是物理 Part, 不用粒子, 不在玩家身上生成任何东西
-- 说明: 颜色统一走第 1 段常量, 避免各处硬编码导致色调打架
-- 说明: 每段 function 与 end 在本段内闭合, 跨段只靠拼接顺序调用
-- 说明: 拖拽阈值 3 保留, 点按钮不会把面板拖跑
-- >>>>>>>>>> 第 9 段结束 / 全部完成 <<<<<<<<<<
