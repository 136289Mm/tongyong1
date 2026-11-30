-- >>>>>>>>>> 第 01 段开始 <<<<<<<<<<
-- S O N I C | 作者: 李佳 (yuh5710t) | 天空神殿
-- 第 01 段: 基础服务, 配色, 工具函数, 前向声明 | 原生 Instance.new / 无外链 / 无第三方库
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local player = Players.LocalPlayer
local pg = player:WaitForChild("PlayerGui")

local CENTER = Vector3.new(0, 600, 0)
local VIEW_POS = Vector3.new(0, 622, 205)
local LAND_POS = Vector3.new(0, 606, 52)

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
local ACCENT = Color3.fromRGB(120, 168, 255)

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
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.8407) * 49, 20, math.sin(2.8407) * 49)) * CFrame.Angles(0, -2.8407, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.1577) * 58, 2, math.sin(3.1577) * 58)) * CFrame.Angles(0, -3.1577, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.4747) * 67, 5, math.sin(3.4747) * 67)) * CFrame.Angles(0, -3.4747, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.7917) * 76, 8, math.sin(3.7917) * 76)) * CFrame.Angles(0, -3.7917, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.1087) * 85, 11, math.sin(4.1087) * 85)) * CFrame.Angles(0, -4.1087, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.4257) * 94, 14, math.sin(4.4257) * 94)) * CFrame.Angles(0, -4.4257, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.7427) * 103, 17, math.sin(4.7427) * 103)) * CFrame.Angles(0, -4.7427, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.0597) * 112, 20, math.sin(5.0597) * 112)) * CFrame.Angles(0, -5.0597, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.3767) * 40, 2, math.sin(5.3767) * 40)) * CFrame.Angles(0, -5.3767, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.6937) * 49, 5, math.sin(5.6937) * 49)) * CFrame.Angles(0, -5.6937, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(6.0107) * 58, 8, math.sin(6.0107) * 58)) * CFrame.Angles(0, -6.0107, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.0445) * 67, 11, math.sin(0.0445) * 67)) * CFrame.Angles(0, -0.0445, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.3615) * 76, 14, math.sin(0.3615) * 76)) * CFrame.Angles(0, -0.3615, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.6785) * 85, 17, math.sin(0.6785) * 85)) * CFrame.Angles(0, -0.6785, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.9955) * 94, 20, math.sin(0.9955) * 94)) * CFrame.Angles(0, -0.9955, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.3125) * 103, 2, math.sin(1.3125) * 103)) * CFrame.Angles(0, -1.3125, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.6295) * 112, 5, math.sin(1.6295) * 112)) * CFrame.Angles(0, -1.6295, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.9465) * 40, 8, math.sin(1.9465) * 40)) * CFrame.Angles(0, -1.9465, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.2635) * 49, 11, math.sin(2.2635) * 49)) * CFrame.Angles(0, -2.2635, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.5805) * 58, 14, math.sin(2.5805) * 58)) * CFrame.Angles(0, -2.5805, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.8975) * 67, 17, math.sin(2.8975) * 67)) * CFrame.Angles(0, -2.8975, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.2145) * 76, 20, math.sin(3.2145) * 76)) * CFrame.Angles(0, -3.2145, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.5315) * 85, 2, math.sin(3.5315) * 85)) * CFrame.Angles(0, -3.5315, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.8485) * 94, 5, math.sin(3.8485) * 94)) * CFrame.Angles(0, -3.8485, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.1655) * 103, 8, math.sin(4.1655) * 103)) * CFrame.Angles(0, -4.1655, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.4825) * 112, 11, math.sin(4.4825) * 112)) * CFrame.Angles(0, -4.4825, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.7995) * 40, 14, math.sin(4.7995) * 40)) * CFrame.Angles(0, -4.7995, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.1165) * 49, 17, math.sin(5.1165) * 49)) * CFrame.Angles(0, -5.1165, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.4335) * 58, 20, math.sin(5.4335) * 58)) * CFrame.Angles(0, -5.4335, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.7505) * 67, 2, math.sin(5.7505) * 67)) * CFrame.Angles(0, -5.7505, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(6.0675) * 76, 5, math.sin(6.0675) * 76)) * CFrame.Angles(0, -6.0675, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.1014) * 85, 8, math.sin(0.1014) * 85)) * CFrame.Angles(0, -0.1014, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.4184) * 94, 11, math.sin(0.4184) * 94)) * CFrame.Angles(0, -0.4184, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.7354) * 103, 14, math.sin(0.7354) * 103)) * CFrame.Angles(0, -0.7354, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.0524) * 112, 17, math.sin(1.0524) * 112)) * CFrame.Angles(0, -1.0524, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.3694) * 40, 20, math.sin(1.3694) * 40)) * CFrame.Angles(0, -1.3694, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.6864) * 49, 2, math.sin(1.6864) * 49)) * CFrame.Angles(0, -1.6864, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.0034) * 58, 5, math.sin(2.0034) * 58)) * CFrame.Angles(0, -2.0034, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.3204) * 67, 8, math.sin(2.3204) * 67)) * CFrame.Angles(0, -2.3204, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.6374) * 76, 11, math.sin(2.6374) * 76)) * CFrame.Angles(0, -2.6374, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.9544) * 85, 14, math.sin(2.9544) * 85)) * CFrame.Angles(0, -2.9544, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.2714) * 94, 17, math.sin(3.2714) * 94)) * CFrame.Angles(0, -3.2714, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.5884) * 103, 20, math.sin(3.5884) * 103)) * CFrame.Angles(0, -3.5884, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.9054) * 112, 2, math.sin(3.9054) * 112)) * CFrame.Angles(0, -3.9054, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.2224) * 40, 5, math.sin(4.2224) * 40)) * CFrame.Angles(0, -4.2224, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.5394) * 49, 8, math.sin(4.5394) * 49)) * CFrame.Angles(0, -4.5394, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.8564) * 58, 11, math.sin(4.8564) * 58)) * CFrame.Angles(0, -4.8564, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.1734) * 67, 14, math.sin(5.1734) * 67)) * CFrame.Angles(0, -5.1734, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.4904) * 76, 17, math.sin(5.4904) * 76)) * CFrame.Angles(0, -5.4904, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.8074) * 85, 20, math.sin(5.8074) * 85)) * CFrame.Angles(0, -5.8074, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(6.1244) * 94, 2, math.sin(6.1244) * 94)) * CFrame.Angles(0, -6.1244, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.1582) * 103, 5, math.sin(0.1582) * 103)) * CFrame.Angles(0, -0.1582, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.4752) * 112, 8, math.sin(0.4752) * 112)) * CFrame.Angles(0, -0.4752, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.7922) * 40, 11, math.sin(0.7922) * 40)) * CFrame.Angles(0, -0.7922, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.1092) * 49, 14, math.sin(1.1092) * 49)) * CFrame.Angles(0, -1.1092, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.4262) * 58, 17, math.sin(1.4262) * 58)) * CFrame.Angles(0, -1.4262, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.7432) * 67, 20, math.sin(1.7432) * 67)) * CFrame.Angles(0, -1.7432, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.0602) * 76, 2, math.sin(2.0602) * 76)) * CFrame.Angles(0, -2.0602, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.3772) * 85, 5, math.sin(2.3772) * 85)) * CFrame.Angles(0, -2.3772, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.6942) * 94, 8, math.sin(2.6942) * 94)) * CFrame.Angles(0, -2.6942, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.0112) * 103, 11, math.sin(3.0112) * 103)) * CFrame.Angles(0, -3.0112, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.3282) * 112, 14, math.sin(3.3282) * 112)) * CFrame.Angles(0, -3.3282, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.6452) * 40, 17, math.sin(3.6452) * 40)) * CFrame.Angles(0, -3.6452, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.9622) * 49, 20, math.sin(3.9622) * 49)) * CFrame.Angles(0, -3.9622, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.2792) * 58, 2, math.sin(4.2792) * 58)) * CFrame.Angles(0, -4.2792, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.5962) * 67, 5, math.sin(4.5962) * 67)) * CFrame.Angles(0, -4.5962, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.9132) * 76, 8, math.sin(4.9132) * 76)) * CFrame.Angles(0, -4.9132, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.2302) * 85, 11, math.sin(5.2302) * 85)) * CFrame.Angles(0, -5.2302, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.5472) * 94, 14, math.sin(5.5472) * 94)) * CFrame.Angles(0, -5.5472, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.8642) * 103, 17, math.sin(5.8642) * 103)) * CFrame.Angles(0, -5.8642, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(6.1812) * 112, 20, math.sin(6.1812) * 112)) * CFrame.Angles(0, -6.1812, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.215) * 40, 2, math.sin(0.215) * 40)) * CFrame.Angles(0, -0.215, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.532) * 49, 5, math.sin(0.532) * 49)) * CFrame.Angles(0, -0.532, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.849) * 58, 8, math.sin(0.849) * 58)) * CFrame.Angles(0, -0.849, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.166) * 67, 11, math.sin(1.166) * 67)) * CFrame.Angles(0, -1.166, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.483) * 76, 14, math.sin(1.483) * 76)) * CFrame.Angles(0, -1.483, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.8) * 85, 17, math.sin(1.8) * 85)) * CFrame.Angles(0, -1.8, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.117) * 94, 20, math.sin(2.117) * 94)) * CFrame.Angles(0, -2.117, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.434) * 103, 2, math.sin(2.434) * 103)) * CFrame.Angles(0, -2.434, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.751) * 112, 5, math.sin(2.751) * 112)) * CFrame.Angles(0, -2.751, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.068) * 40, 8, math.sin(3.068) * 40)) * CFrame.Angles(0, -3.068, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.385) * 49, 11, math.sin(3.385) * 49)) * CFrame.Angles(0, -3.385, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.702) * 58, 14, math.sin(3.702) * 58)) * CFrame.Angles(0, -3.702, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.019) * 67, 17, math.sin(4.019) * 67)) * CFrame.Angles(0, -4.019, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.336) * 76, 20, math.sin(4.336) * 76)) * CFrame.Angles(0, -4.336, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.653) * 85, 2, math.sin(4.653) * 85)) * CFrame.Angles(0, -4.653, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.97) * 94, 5, math.sin(4.97) * 94)) * CFrame.Angles(0, -4.97, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.287) * 103, 8, math.sin(5.287) * 103)) * CFrame.Angles(0, -5.287, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.604) * 112, 11, math.sin(5.604) * 112)) * CFrame.Angles(0, -5.604, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.921) * 40, 14, math.sin(5.921) * 40)) * CFrame.Angles(0, -5.921, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(6.238) * 49, 17, math.sin(6.238) * 49)) * CFrame.Angles(0, -6.238, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.2718) * 58, 20, math.sin(0.2718) * 58)) * CFrame.Angles(0, -0.2718, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
end
table.insert(DECOR_FNS, decor01)
-- >>>>>>>>>> 第 01 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 02 段开始 <<<<<<<<<<
-- S O N I C | 作者: 李佳 (yuh5710t) | 天空神殿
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
iconLabel.Text = "01"
iconLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
iconLabel.TextScaled = true
iconLabel.Font = Enum.Font.GothamBold
iconLabel.Parent = iconBox

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.fromOffset(400, 44)
titleLabel.Position = UDim2.fromOffset(200, 46)
titleLabel.BackgroundTransparency = 1
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Text = "天空神殿"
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
descLabel.Text = "云上王座 / 玻璃地板可俯视下方 / 大将与侍女守殿 / 王座真能坐"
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
local function decor02(F)
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.6815) * 58, 17, math.sin(5.6815) * 58)) * CFrame.Angles(0, -5.6815, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.9985) * 67, 20, math.sin(5.9985) * 67)) * CFrame.Angles(0, -5.9985, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.0323) * 76, 2, math.sin(0.0323) * 76)) * CFrame.Angles(0, -0.0323, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.3493) * 85, 5, math.sin(0.3493) * 85)) * CFrame.Angles(0, -0.3493, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.6663) * 94, 8, math.sin(0.6663) * 94)) * CFrame.Angles(0, -0.6663, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.9833) * 103, 11, math.sin(0.9833) * 103)) * CFrame.Angles(0, -0.9833, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.3003) * 112, 14, math.sin(1.3003) * 112)) * CFrame.Angles(0, -1.3003, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.6173) * 40, 17, math.sin(1.6173) * 40)) * CFrame.Angles(0, -1.6173, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.9343) * 49, 20, math.sin(1.9343) * 49)) * CFrame.Angles(0, -1.9343, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.2513) * 58, 2, math.sin(2.2513) * 58)) * CFrame.Angles(0, -2.2513, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.5683) * 67, 5, math.sin(2.5683) * 67)) * CFrame.Angles(0, -2.5683, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.8853) * 76, 8, math.sin(2.8853) * 76)) * CFrame.Angles(0, -2.8853, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.2023) * 85, 11, math.sin(3.2023) * 85)) * CFrame.Angles(0, -3.2023, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.5193) * 94, 14, math.sin(3.5193) * 94)) * CFrame.Angles(0, -3.5193, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.8363) * 103, 17, math.sin(3.8363) * 103)) * CFrame.Angles(0, -3.8363, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.1533) * 112, 20, math.sin(4.1533) * 112)) * CFrame.Angles(0, -4.1533, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.4703) * 40, 2, math.sin(4.4703) * 40)) * CFrame.Angles(0, -4.4703, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.7873) * 49, 5, math.sin(4.7873) * 49)) * CFrame.Angles(0, -4.7873, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.1043) * 58, 8, math.sin(5.1043) * 58)) * CFrame.Angles(0, -5.1043, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.4213) * 67, 11, math.sin(5.4213) * 67)) * CFrame.Angles(0, -5.4213, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.7383) * 76, 14, math.sin(5.7383) * 76)) * CFrame.Angles(0, -5.7383, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(6.0553) * 85, 17, math.sin(6.0553) * 85)) * CFrame.Angles(0, -6.0553, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.0891) * 94, 20, math.sin(0.0891) * 94)) * CFrame.Angles(0, -0.0891, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.4061) * 103, 2, math.sin(0.4061) * 103)) * CFrame.Angles(0, -0.4061, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.7231) * 112, 5, math.sin(0.7231) * 112)) * CFrame.Angles(0, -0.7231, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.0401) * 40, 8, math.sin(1.0401) * 40)) * CFrame.Angles(0, -1.0401, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.3571) * 49, 11, math.sin(1.3571) * 49)) * CFrame.Angles(0, -1.3571, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.6741) * 58, 14, math.sin(1.6741) * 58)) * CFrame.Angles(0, -1.6741, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.9911) * 67, 17, math.sin(1.9911) * 67)) * CFrame.Angles(0, -1.9911, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.3081) * 76, 20, math.sin(2.3081) * 76)) * CFrame.Angles(0, -2.3081, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.6251) * 85, 2, math.sin(2.6251) * 85)) * CFrame.Angles(0, -2.6251, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.9421) * 94, 5, math.sin(2.9421) * 94)) * CFrame.Angles(0, -2.9421, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.2591) * 103, 8, math.sin(3.2591) * 103)) * CFrame.Angles(0, -3.2591, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.5761) * 112, 11, math.sin(3.5761) * 112)) * CFrame.Angles(0, -3.5761, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.8931) * 40, 14, math.sin(3.8931) * 40)) * CFrame.Angles(0, -3.8931, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.2101) * 49, 17, math.sin(4.2101) * 49)) * CFrame.Angles(0, -4.2101, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.5271) * 58, 20, math.sin(4.5271) * 58)) * CFrame.Angles(0, -4.5271, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.8441) * 67, 2, math.sin(4.8441) * 67)) * CFrame.Angles(0, -4.8441, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.1611) * 76, 5, math.sin(5.1611) * 76)) * CFrame.Angles(0, -5.1611, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.4781) * 85, 8, math.sin(5.4781) * 85)) * CFrame.Angles(0, -5.4781, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.7951) * 94, 11, math.sin(5.7951) * 94)) * CFrame.Angles(0, -5.7951, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(6.1121) * 103, 14, math.sin(6.1121) * 103)) * CFrame.Angles(0, -6.1121, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.1459) * 112, 17, math.sin(0.1459) * 112)) * CFrame.Angles(0, -0.1459, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.4629) * 40, 20, math.sin(0.4629) * 40)) * CFrame.Angles(0, -0.4629, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.7799) * 49, 2, math.sin(0.7799) * 49)) * CFrame.Angles(0, -0.7799, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.0969) * 58, 5, math.sin(1.0969) * 58)) * CFrame.Angles(0, -1.0969, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.4139) * 67, 8, math.sin(1.4139) * 67)) * CFrame.Angles(0, -1.4139, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.7309) * 76, 11, math.sin(1.7309) * 76)) * CFrame.Angles(0, -1.7309, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.0479) * 85, 14, math.sin(2.0479) * 85)) * CFrame.Angles(0, -2.0479, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.3649) * 94, 17, math.sin(2.3649) * 94)) * CFrame.Angles(0, -2.3649, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.6819) * 103, 20, math.sin(2.6819) * 103)) * CFrame.Angles(0, -2.6819, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.9989) * 112, 2, math.sin(2.9989) * 112)) * CFrame.Angles(0, -2.9989, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.3159) * 40, 5, math.sin(3.3159) * 40)) * CFrame.Angles(0, -3.3159, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.6329) * 49, 8, math.sin(3.6329) * 49)) * CFrame.Angles(0, -3.6329, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.9499) * 58, 11, math.sin(3.9499) * 58)) * CFrame.Angles(0, -3.9499, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.2669) * 67, 14, math.sin(4.2669) * 67)) * CFrame.Angles(0, -4.2669, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.5839) * 76, 17, math.sin(4.5839) * 76)) * CFrame.Angles(0, -4.5839, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.9009) * 85, 20, math.sin(4.9009) * 85)) * CFrame.Angles(0, -4.9009, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.2179) * 94, 2, math.sin(5.2179) * 94)) * CFrame.Angles(0, -5.2179, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.5349) * 103, 5, math.sin(5.5349) * 103)) * CFrame.Angles(0, -5.5349, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.8519) * 112, 8, math.sin(5.8519) * 112)) * CFrame.Angles(0, -5.8519, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(6.1689) * 40, 11, math.sin(6.1689) * 40)) * CFrame.Angles(0, -6.1689, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.2027) * 49, 14, math.sin(0.2027) * 49)) * CFrame.Angles(0, -0.2027, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.5197) * 58, 17, math.sin(0.5197) * 58)) * CFrame.Angles(0, -0.5197, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.8367) * 67, 20, math.sin(0.8367) * 67)) * CFrame.Angles(0, -0.8367, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.1537) * 76, 2, math.sin(1.1537) * 76)) * CFrame.Angles(0, -1.1537, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.4707) * 85, 5, math.sin(1.4707) * 85)) * CFrame.Angles(0, -1.4707, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.7877) * 94, 8, math.sin(1.7877) * 94)) * CFrame.Angles(0, -1.7877, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.1047) * 103, 11, math.sin(2.1047) * 103)) * CFrame.Angles(0, -2.1047, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.4217) * 112, 14, math.sin(2.4217) * 112)) * CFrame.Angles(0, -2.4217, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.7387) * 40, 17, math.sin(2.7387) * 40)) * CFrame.Angles(0, -2.7387, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.0557) * 49, 20, math.sin(3.0557) * 49)) * CFrame.Angles(0, -3.0557, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.3727) * 58, 2, math.sin(3.3727) * 58)) * CFrame.Angles(0, -3.3727, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.6897) * 67, 5, math.sin(3.6897) * 67)) * CFrame.Angles(0, -3.6897, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.0067) * 76, 8, math.sin(4.0067) * 76)) * CFrame.Angles(0, -4.0067, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.3237) * 85, 11, math.sin(4.3237) * 85)) * CFrame.Angles(0, -4.3237, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.6407) * 94, 14, math.sin(4.6407) * 94)) * CFrame.Angles(0, -4.6407, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.9577) * 103, 17, math.sin(4.9577) * 103)) * CFrame.Angles(0, -4.9577, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.2747) * 112, 20, math.sin(5.2747) * 112)) * CFrame.Angles(0, -5.2747, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.5917) * 40, 2, math.sin(5.5917) * 40)) * CFrame.Angles(0, -5.5917, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.9087) * 49, 5, math.sin(5.9087) * 49)) * CFrame.Angles(0, -5.9087, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(6.2257) * 58, 8, math.sin(6.2257) * 58)) * CFrame.Angles(0, -6.2257, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.2595) * 67, 11, math.sin(0.2595) * 67)) * CFrame.Angles(0, -0.2595, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.5765) * 76, 14, math.sin(0.5765) * 76)) * CFrame.Angles(0, -0.5765, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
end
table.insert(DECOR_FNS, decor02)
-- >>>>>>>>>> 第 02 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 03 段开始 <<<<<<<<<<
-- S O N I C | 作者: 李佳 (yuh5710t) | 天空神殿
-- 第 03 段: 打勾 / 传送 / 撤离按钮, 三连点击就地绑定, 拖拽防抖 | 原生 Instance.new / 无外链 / 无第三方库

local picked = false
local checkBtn = Instance.new("TextButton")
checkBtn.Size = UDim2.fromOffset(170, 50)
checkBtn.Position = UDim2.fromOffset(28, 232)
checkBtn.BackgroundColor3 = Color3.fromRGB(40, 42, 62)
checkBtn.Text = "[ ] 选定此图"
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
goBtn.Text = "传送进入"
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

local lastBall = 0
local function openPanel()
    panel.Visible = true
    ball.Visible = false
end
local function onBall()
    if tick() - lastBall < 0.35 then return end
    lastBall = tick()
    openPanel()
end

-- 点击三种信号就地绑定, 不让绑定落到最后一段
local function bind(obj, ev, fn)
    pcall(function()
        local sig = obj[ev]
        if sig then sig:Connect(fn) end
    end)
end
bind(ball, "MouseButton1Click", onBall)
bind(ball, "TouchTap", onBall)
bind(ball, "Activated", onBall)

local lastCheck = 0
local function onCheck()
    if tick() - lastCheck < 0.35 then return end
    lastCheck = tick()
    picked = not picked
    checkBtn.Text = picked and "[x] 已选定" or "[ ] 选定此图"
    checkBtn.BackgroundColor3 = picked and MINT or Color3.fromRGB(40, 42, 62)
end
bind(checkBtn, "MouseButton1Click", onCheck)
bind(checkBtn, "TouchTap", onCheck)
bind(checkBtn, "Activated", onCheck)

local lastGo = 0
local function onGo()
    if tick() - lastGo < 0.4 then return end
    lastGo = tick()
    if not picked then
        picked = true
        checkBtn.Text = "[x] 已选定"
        checkBtn.BackgroundColor3 = MINT
    end
    if goToScene then task.spawn(goToScene) end
end
bind(goBtn, "MouseButton1Click", onGo)
bind(goBtn, "TouchTap", onGo)
bind(goBtn, "Activated", onGo)

local lastBack = 0
local function onBack()
    if tick() - lastBack < 0.4 then return end
    lastBack = tick()
    if goBack then task.spawn(goBack) end
end
bind(backBtn, "MouseButton1Click", onBack)
bind(backBtn, "TouchTap", onBack)
bind(backBtn, "Activated", onBack)

bind(minBtn, "MouseButton1Click", function()
    panel.Visible = false
    ball.Visible = true
end)
local enlarged = false
bind(bigBtn, "MouseButton1Click", function()
    enlarged = not enlarged
    panel.Size = enlarged and UDim2.fromOffset(760, 430) or UDim2.fromOffset(620, 360)
end)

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
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.239) * 67, 14, math.sin(2.239) * 67)) * CFrame.Angles(0, -2.239, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.556) * 76, 17, math.sin(2.556) * 76)) * CFrame.Angles(0, -2.556, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.873) * 85, 20, math.sin(2.873) * 85)) * CFrame.Angles(0, -2.873, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.19) * 94, 2, math.sin(3.19) * 94)) * CFrame.Angles(0, -3.19, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.507) * 103, 5, math.sin(3.507) * 103)) * CFrame.Angles(0, -3.507, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.824) * 112, 8, math.sin(3.824) * 112)) * CFrame.Angles(0, -3.824, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.141) * 40, 11, math.sin(4.141) * 40)) * CFrame.Angles(0, -4.141, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.458) * 49, 14, math.sin(4.458) * 49)) * CFrame.Angles(0, -4.458, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.775) * 58, 17, math.sin(4.775) * 58)) * CFrame.Angles(0, -4.775, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.092) * 67, 20, math.sin(5.092) * 67)) * CFrame.Angles(0, -5.092, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.409) * 76, 2, math.sin(5.409) * 76)) * CFrame.Angles(0, -5.409, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.726) * 85, 5, math.sin(5.726) * 85)) * CFrame.Angles(0, -5.726, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(6.043) * 94, 8, math.sin(6.043) * 94)) * CFrame.Angles(0, -6.043, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.0768) * 103, 11, math.sin(0.0768) * 103)) * CFrame.Angles(0, -0.0768, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.3938) * 112, 14, math.sin(0.3938) * 112)) * CFrame.Angles(0, -0.3938, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.7108) * 40, 17, math.sin(0.7108) * 40)) * CFrame.Angles(0, -0.7108, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.0278) * 49, 20, math.sin(1.0278) * 49)) * CFrame.Angles(0, -1.0278, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.3448) * 58, 2, math.sin(1.3448) * 58)) * CFrame.Angles(0, -1.3448, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.6618) * 67, 5, math.sin(1.6618) * 67)) * CFrame.Angles(0, -1.6618, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.9788) * 76, 8, math.sin(1.9788) * 76)) * CFrame.Angles(0, -1.9788, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.2958) * 85, 11, math.sin(2.2958) * 85)) * CFrame.Angles(0, -2.2958, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.6128) * 94, 14, math.sin(2.6128) * 94)) * CFrame.Angles(0, -2.6128, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.9298) * 103, 17, math.sin(2.9298) * 103)) * CFrame.Angles(0, -2.9298, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.2468) * 112, 20, math.sin(3.2468) * 112)) * CFrame.Angles(0, -3.2468, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.5638) * 40, 2, math.sin(3.5638) * 40)) * CFrame.Angles(0, -3.5638, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.8808) * 49, 5, math.sin(3.8808) * 49)) * CFrame.Angles(0, -3.8808, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.1978) * 58, 8, math.sin(4.1978) * 58)) * CFrame.Angles(0, -4.1978, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.5148) * 67, 11, math.sin(4.5148) * 67)) * CFrame.Angles(0, -4.5148, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.8318) * 76, 14, math.sin(4.8318) * 76)) * CFrame.Angles(0, -4.8318, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.1488) * 85, 17, math.sin(5.1488) * 85)) * CFrame.Angles(0, -5.1488, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.4658) * 94, 20, math.sin(5.4658) * 94)) * CFrame.Angles(0, -5.4658, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.7828) * 103, 2, math.sin(5.7828) * 103)) * CFrame.Angles(0, -5.7828, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(6.0998) * 112, 5, math.sin(6.0998) * 112)) * CFrame.Angles(0, -6.0998, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.1336) * 40, 8, math.sin(0.1336) * 40)) * CFrame.Angles(0, -0.1336, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.4506) * 49, 11, math.sin(0.4506) * 49)) * CFrame.Angles(0, -0.4506, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.7676) * 58, 14, math.sin(0.7676) * 58)) * CFrame.Angles(0, -0.7676, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
end
table.insert(DECOR_FNS, decor03)
-- >>>>>>>>>> 第 03 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 04 段开始 <<<<<<<<<<
-- S O N I C | 作者: 李佳 (yuh5710t) | 天空神殿
-- 第 04 段: 专属启动动画与常驻环境动画 | 原生 Instance.new / 无外链 / 无第三方库
-- 专属启动动画 + 环境常动, 不是死板静态堆块
local function introSky(F)
    local parts = grabParts(F, 64)
    for i, d in ipairs(parts) do
        d.part.CFrame = d.target + Vector3.new(0, 120 + (i % 7) * 14, 0)
        d.part.Transparency = 1
    end
    for i, d in ipairs(parts) do
        tweenTo(d.part, { CFrame = d.target, Transparency = d.orig }, 1.5, Enum.EasingStyle.Bounce)
        task.wait(0.02)
    end
    for i = 0, 13 do
        local a = (i / 14) * math.pi * 2
        local beam = place(F, { Size = Vector3.new(2, 46, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(a) * 58, 30, math.sin(a) * 58)), Material = Enum.Material.Neon, Color = GLASS, Transparency = 0.7 })
        tweenTo(beam, { Transparency = 0.15 }, 0.9)
        task.wait(0.05)
    end
    task.wait(1.7)
end
local function ambientMap()
task.spawn(function()
    while ambientRunning and sceneFolder and sceneFolder.Parent do
        local F = sceneFolder
        for _, c in ipairs(F:GetDescendants()) do
            if c.Name == "RuneRing" then
                pcall(function() c.CFrame = c.CFrame * CFrame.Angles(0, math.rad(1.4), 0) end)
            end
            if c.Name == "Chime" then
                pcall(function() c.CFrame = c.CFrame * CFrame.Angles(math.rad(0.8), 0, 0) end)
            end
        end
        task.wait(0.07)
    end
end)
end
local function decor04(F)
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.0798) * 76, 11, math.sin(5.0798) * 76)) * CFrame.Angles(0, -5.0798, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.3968) * 85, 14, math.sin(5.3968) * 85)) * CFrame.Angles(0, -5.3968, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.7138) * 94, 17, math.sin(5.7138) * 94)) * CFrame.Angles(0, -5.7138, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(6.0308) * 103, 20, math.sin(6.0308) * 103)) * CFrame.Angles(0, -6.0308, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.0646) * 112, 2, math.sin(0.0646) * 112)) * CFrame.Angles(0, -0.0646, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.3816) * 40, 5, math.sin(0.3816) * 40)) * CFrame.Angles(0, -0.3816, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.6986) * 49, 8, math.sin(0.6986) * 49)) * CFrame.Angles(0, -0.6986, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.0156) * 58, 11, math.sin(1.0156) * 58)) * CFrame.Angles(0, -1.0156, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.3326) * 67, 14, math.sin(1.3326) * 67)) * CFrame.Angles(0, -1.3326, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.6496) * 76, 17, math.sin(1.6496) * 76)) * CFrame.Angles(0, -1.6496, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.9666) * 85, 20, math.sin(1.9666) * 85)) * CFrame.Angles(0, -1.9666, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.2836) * 94, 2, math.sin(2.2836) * 94)) * CFrame.Angles(0, -2.2836, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.6006) * 103, 5, math.sin(2.6006) * 103)) * CFrame.Angles(0, -2.6006, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.9176) * 112, 8, math.sin(2.9176) * 112)) * CFrame.Angles(0, -2.9176, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.2346) * 40, 11, math.sin(3.2346) * 40)) * CFrame.Angles(0, -3.2346, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.5516) * 49, 14, math.sin(3.5516) * 49)) * CFrame.Angles(0, -3.5516, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.8686) * 58, 17, math.sin(3.8686) * 58)) * CFrame.Angles(0, -3.8686, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.1856) * 67, 20, math.sin(4.1856) * 67)) * CFrame.Angles(0, -4.1856, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.5026) * 76, 2, math.sin(4.5026) * 76)) * CFrame.Angles(0, -4.5026, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.8196) * 85, 5, math.sin(4.8196) * 85)) * CFrame.Angles(0, -4.8196, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.1366) * 94, 8, math.sin(5.1366) * 94)) * CFrame.Angles(0, -5.1366, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.4536) * 103, 11, math.sin(5.4536) * 103)) * CFrame.Angles(0, -5.4536, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.7706) * 112, 14, math.sin(5.7706) * 112)) * CFrame.Angles(0, -5.7706, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(6.0876) * 40, 17, math.sin(6.0876) * 40)) * CFrame.Angles(0, -6.0876, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.1214) * 49, 20, math.sin(0.1214) * 49)) * CFrame.Angles(0, -0.1214, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.4384) * 58, 2, math.sin(0.4384) * 58)) * CFrame.Angles(0, -0.4384, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.7554) * 67, 5, math.sin(0.7554) * 67)) * CFrame.Angles(0, -0.7554, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.0724) * 76, 8, math.sin(1.0724) * 76)) * CFrame.Angles(0, -1.0724, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.3894) * 85, 11, math.sin(1.3894) * 85)) * CFrame.Angles(0, -1.3894, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.7064) * 94, 14, math.sin(1.7064) * 94)) * CFrame.Angles(0, -1.7064, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.0234) * 103, 17, math.sin(2.0234) * 103)) * CFrame.Angles(0, -2.0234, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.3404) * 112, 20, math.sin(2.3404) * 112)) * CFrame.Angles(0, -2.3404, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.6574) * 40, 2, math.sin(2.6574) * 40)) * CFrame.Angles(0, -2.6574, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.9744) * 49, 5, math.sin(2.9744) * 49)) * CFrame.Angles(0, -2.9744, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.2914) * 58, 8, math.sin(3.2914) * 58)) * CFrame.Angles(0, -3.2914, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.6084) * 67, 11, math.sin(3.6084) * 67)) * CFrame.Angles(0, -3.6084, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.9254) * 76, 14, math.sin(3.9254) * 76)) * CFrame.Angles(0, -3.9254, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.2424) * 85, 17, math.sin(4.2424) * 85)) * CFrame.Angles(0, -4.2424, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.5594) * 94, 20, math.sin(4.5594) * 94)) * CFrame.Angles(0, -4.5594, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.8764) * 103, 2, math.sin(4.8764) * 103)) * CFrame.Angles(0, -4.8764, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.1934) * 112, 5, math.sin(5.1934) * 112)) * CFrame.Angles(0, -5.1934, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.5104) * 40, 8, math.sin(5.5104) * 40)) * CFrame.Angles(0, -5.5104, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.8274) * 49, 11, math.sin(5.8274) * 49)) * CFrame.Angles(0, -5.8274, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(6.1444) * 58, 14, math.sin(6.1444) * 58)) * CFrame.Angles(0, -6.1444, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.1782) * 67, 17, math.sin(0.1782) * 67)) * CFrame.Angles(0, -0.1782, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.4952) * 76, 20, math.sin(0.4952) * 76)) * CFrame.Angles(0, -0.4952, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.8122) * 85, 2, math.sin(0.8122) * 85)) * CFrame.Angles(0, -0.8122, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.1292) * 94, 5, math.sin(1.1292) * 94)) * CFrame.Angles(0, -1.1292, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.4462) * 103, 8, math.sin(1.4462) * 103)) * CFrame.Angles(0, -1.4462, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.7632) * 112, 11, math.sin(1.7632) * 112)) * CFrame.Angles(0, -1.7632, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.0802) * 40, 14, math.sin(2.0802) * 40)) * CFrame.Angles(0, -2.0802, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.3972) * 49, 17, math.sin(2.3972) * 49)) * CFrame.Angles(0, -2.3972, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.7142) * 58, 20, math.sin(2.7142) * 58)) * CFrame.Angles(0, -2.7142, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.0312) * 67, 2, math.sin(3.0312) * 67)) * CFrame.Angles(0, -3.0312, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.3482) * 76, 5, math.sin(3.3482) * 76)) * CFrame.Angles(0, -3.3482, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.6652) * 85, 8, math.sin(3.6652) * 85)) * CFrame.Angles(0, -3.6652, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.9822) * 94, 11, math.sin(3.9822) * 94)) * CFrame.Angles(0, -3.9822, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.2992) * 103, 14, math.sin(4.2992) * 103)) * CFrame.Angles(0, -4.2992, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.6162) * 112, 17, math.sin(4.6162) * 112)) * CFrame.Angles(0, -4.6162, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.9332) * 40, 20, math.sin(4.9332) * 40)) * CFrame.Angles(0, -4.9332, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.2502) * 49, 2, math.sin(5.2502) * 49)) * CFrame.Angles(0, -5.2502, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.5672) * 58, 5, math.sin(5.5672) * 58)) * CFrame.Angles(0, -5.5672, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.8842) * 67, 8, math.sin(5.8842) * 67)) * CFrame.Angles(0, -5.8842, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(6.2012) * 76, 11, math.sin(6.2012) * 76)) * CFrame.Angles(0, -6.2012, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.235) * 85, 14, math.sin(0.235) * 85)) * CFrame.Angles(0, -0.235, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.552) * 94, 17, math.sin(0.552) * 94)) * CFrame.Angles(0, -0.552, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.869) * 103, 20, math.sin(0.869) * 103)) * CFrame.Angles(0, -0.869, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.186) * 112, 2, math.sin(1.186) * 112)) * CFrame.Angles(0, -1.186, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.503) * 40, 5, math.sin(1.503) * 40)) * CFrame.Angles(0, -1.503, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.82) * 49, 8, math.sin(1.82) * 49)) * CFrame.Angles(0, -1.82, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.137) * 58, 11, math.sin(2.137) * 58)) * CFrame.Angles(0, -2.137, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.454) * 67, 14, math.sin(2.454) * 67)) * CFrame.Angles(0, -2.454, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.771) * 76, 17, math.sin(2.771) * 76)) * CFrame.Angles(0, -2.771, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.088) * 85, 20, math.sin(3.088) * 85)) * CFrame.Angles(0, -3.088, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.405) * 94, 2, math.sin(3.405) * 94)) * CFrame.Angles(0, -3.405, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.722) * 103, 5, math.sin(3.722) * 103)) * CFrame.Angles(0, -3.722, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.039) * 112, 8, math.sin(4.039) * 112)) * CFrame.Angles(0, -4.039, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.356) * 40, 11, math.sin(4.356) * 40)) * CFrame.Angles(0, -4.356, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.673) * 49, 14, math.sin(4.673) * 49)) * CFrame.Angles(0, -4.673, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.99) * 58, 17, math.sin(4.99) * 58)) * CFrame.Angles(0, -4.99, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.307) * 67, 20, math.sin(5.307) * 67)) * CFrame.Angles(0, -5.307, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.624) * 76, 2, math.sin(5.624) * 76)) * CFrame.Angles(0, -5.624, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.941) * 85, 5, math.sin(5.941) * 85)) * CFrame.Angles(0, -5.941, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(6.258) * 94, 8, math.sin(6.258) * 94)) * CFrame.Angles(0, -6.258, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.2918) * 103, 11, math.sin(0.2918) * 103)) * CFrame.Angles(0, -0.2918, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.6088) * 112, 14, math.sin(0.6088) * 112)) * CFrame.Angles(0, -0.6088, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.9258) * 40, 17, math.sin(0.9258) * 40)) * CFrame.Angles(0, -0.9258, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.2428) * 49, 20, math.sin(1.2428) * 49)) * CFrame.Angles(0, -1.2428, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.5598) * 58, 2, math.sin(1.5598) * 58)) * CFrame.Angles(0, -1.5598, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.8768) * 67, 5, math.sin(1.8768) * 67)) * CFrame.Angles(0, -1.8768, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.1938) * 76, 8, math.sin(2.1938) * 76)) * CFrame.Angles(0, -2.1938, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.5108) * 85, 11, math.sin(2.5108) * 85)) * CFrame.Angles(0, -2.5108, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.8278) * 94, 14, math.sin(2.8278) * 94)) * CFrame.Angles(0, -2.8278, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.1448) * 103, 17, math.sin(3.1448) * 103)) * CFrame.Angles(0, -3.1448, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.4618) * 112, 20, math.sin(3.4618) * 112)) * CFrame.Angles(0, -3.4618, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.7788) * 40, 2, math.sin(3.7788) * 40)) * CFrame.Angles(0, -3.7788, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.0958) * 49, 5, math.sin(4.0958) * 49)) * CFrame.Angles(0, -4.0958, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.4128) * 58, 8, math.sin(4.4128) * 58)) * CFrame.Angles(0, -4.4128, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.7298) * 67, 11, math.sin(4.7298) * 67)) * CFrame.Angles(0, -4.7298, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.0468) * 76, 14, math.sin(5.0468) * 76)) * CFrame.Angles(0, -5.0468, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.3638) * 85, 17, math.sin(5.3638) * 85)) * CFrame.Angles(0, -5.3638, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.6808) * 94, 20, math.sin(5.6808) * 94)) * CFrame.Angles(0, -5.6808, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.9978) * 103, 2, math.sin(5.9978) * 103)) * CFrame.Angles(0, -5.9978, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.0316) * 112, 5, math.sin(0.0316) * 112)) * CFrame.Angles(0, -0.0316, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.3486) * 40, 8, math.sin(0.3486) * 40)) * CFrame.Angles(0, -0.3486, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.6656) * 49, 11, math.sin(0.6656) * 49)) * CFrame.Angles(0, -0.6656, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.9826) * 58, 14, math.sin(0.9826) * 58)) * CFrame.Angles(0, -0.9826, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.2996) * 67, 17, math.sin(1.2996) * 67)) * CFrame.Angles(0, -1.2996, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.6166) * 76, 20, math.sin(1.6166) * 76)) * CFrame.Angles(0, -1.6166, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.9336) * 85, 2, math.sin(1.9336) * 85)) * CFrame.Angles(0, -1.9336, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.2506) * 94, 5, math.sin(2.2506) * 94)) * CFrame.Angles(0, -2.2506, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.5676) * 103, 8, math.sin(2.5676) * 103)) * CFrame.Angles(0, -2.5676, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.8846) * 112, 11, math.sin(2.8846) * 112)) * CFrame.Angles(0, -2.8846, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.2016) * 40, 14, math.sin(3.2016) * 40)) * CFrame.Angles(0, -3.2016, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.5186) * 49, 17, math.sin(3.5186) * 49)) * CFrame.Angles(0, -3.5186, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.8356) * 58, 20, math.sin(3.8356) * 58)) * CFrame.Angles(0, -3.8356, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.1526) * 67, 2, math.sin(4.1526) * 67)) * CFrame.Angles(0, -4.1526, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.4696) * 76, 5, math.sin(4.4696) * 76)) * CFrame.Angles(0, -4.4696, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.7866) * 85, 8, math.sin(4.7866) * 85)) * CFrame.Angles(0, -4.7866, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.1036) * 94, 11, math.sin(5.1036) * 94)) * CFrame.Angles(0, -5.1036, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.4206) * 103, 14, math.sin(5.4206) * 103)) * CFrame.Angles(0, -5.4206, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.7376) * 112, 17, math.sin(5.7376) * 112)) * CFrame.Angles(0, -5.7376, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(6.0546) * 40, 20, math.sin(6.0546) * 40)) * CFrame.Angles(0, -6.0546, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.0885) * 49, 2, math.sin(0.0885) * 49)) * CFrame.Angles(0, -0.0885, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.4055) * 58, 5, math.sin(0.4055) * 58)) * CFrame.Angles(0, -0.4055, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.7225) * 67, 8, math.sin(0.7225) * 67)) * CFrame.Angles(0, -0.7225, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.0395) * 76, 11, math.sin(1.0395) * 76)) * CFrame.Angles(0, -1.0395, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.3565) * 85, 14, math.sin(1.3565) * 85)) * CFrame.Angles(0, -1.3565, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.6735) * 94, 17, math.sin(1.6735) * 94)) * CFrame.Angles(0, -1.6735, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.9905) * 103, 20, math.sin(1.9905) * 103)) * CFrame.Angles(0, -1.9905, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.3075) * 112, 2, math.sin(2.3075) * 112)) * CFrame.Angles(0, -2.3075, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.6245) * 40, 5, math.sin(2.6245) * 40)) * CFrame.Angles(0, -2.6245, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.9415) * 49, 8, math.sin(2.9415) * 49)) * CFrame.Angles(0, -2.9415, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.2585) * 58, 11, math.sin(3.2585) * 58)) * CFrame.Angles(0, -3.2585, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.5755) * 67, 14, math.sin(3.5755) * 67)) * CFrame.Angles(0, -3.5755, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.8925) * 76, 17, math.sin(3.8925) * 76)) * CFrame.Angles(0, -3.8925, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.2095) * 85, 20, math.sin(4.2095) * 85)) * CFrame.Angles(0, -4.2095, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.5265) * 94, 2, math.sin(4.5265) * 94)) * CFrame.Angles(0, -4.5265, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.8435) * 103, 5, math.sin(4.8435) * 103)) * CFrame.Angles(0, -4.8435, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.1605) * 112, 8, math.sin(5.1605) * 112)) * CFrame.Angles(0, -5.1605, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.4775) * 40, 11, math.sin(5.4775) * 40)) * CFrame.Angles(0, -5.4775, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.7945) * 49, 14, math.sin(5.7945) * 49)) * CFrame.Angles(0, -5.7945, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(6.1115) * 58, 17, math.sin(6.1115) * 58)) * CFrame.Angles(0, -6.1115, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.1453) * 67, 20, math.sin(0.1453) * 67)) * CFrame.Angles(0, -0.1453, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.4623) * 76, 2, math.sin(0.4623) * 76)) * CFrame.Angles(0, -0.4623, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.7793) * 85, 5, math.sin(0.7793) * 85)) * CFrame.Angles(0, -0.7793, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.0963) * 94, 8, math.sin(1.0963) * 94)) * CFrame.Angles(0, -1.0963, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.4133) * 103, 11, math.sin(1.4133) * 103)) * CFrame.Angles(0, -1.4133, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.7303) * 112, 14, math.sin(1.7303) * 112)) * CFrame.Angles(0, -1.7303, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.0473) * 40, 17, math.sin(2.0473) * 40)) * CFrame.Angles(0, -2.0473, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.3643) * 49, 20, math.sin(2.3643) * 49)) * CFrame.Angles(0, -2.3643, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.6813) * 58, 2, math.sin(2.6813) * 58)) * CFrame.Angles(0, -2.6813, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.9983) * 67, 5, math.sin(2.9983) * 67)) * CFrame.Angles(0, -2.9983, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.3153) * 76, 8, math.sin(3.3153) * 76)) * CFrame.Angles(0, -3.3153, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.6323) * 85, 11, math.sin(3.6323) * 85)) * CFrame.Angles(0, -3.6323, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.9493) * 94, 14, math.sin(3.9493) * 94)) * CFrame.Angles(0, -3.9493, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.2663) * 103, 17, math.sin(4.2663) * 103)) * CFrame.Angles(0, -4.2663, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
end
table.insert(DECOR_FNS, decor04)
-- >>>>>>>>>> 第 04 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 05 段开始 <<<<<<<<<<
-- S O N I C | 作者: 李佳 (yuh5710t) | 天空神殿
-- 第 05 段: 贴地地基与外圈铺装 | 原生 Instance.new / 无外链 / 无第三方库
-- 地基: 全部贴地, 不悬空, 装饰件关碰撞关阴影
place(F, { Shape = Enum.PartType.Cylinder, Size = Vector3.new(5, 230, 230), CFrame = CFrame.new(CENTER + Vector3.new(0, -3, 0)) * CFrame.Angles(0, 0, math.pi * 0.5), Material = Enum.Material.Glass, Color = GLASS, Transparency = 0.45 })
place(F, { Shape = Enum.PartType.Cylinder, Size = Vector3.new(4, 196, 196), CFrame = CFrame.new(CENTER + Vector3.new(0, 1, 0)) * CFrame.Angles(0, 0, math.pi * 0.5), Material = Enum.Material.Marble, Color = MARBLE, Transparency = 0.3 })
for i = 0, 23 do
    local a = (i / 24) * math.pi * 2
    place(F, { Size = Vector3.new(3, 7, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(a) * 108, 6, math.sin(a) * 108)), Material = Enum.Material.Metal, Color = GOLD })
end
local function decor05(F)
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.6373) * 85, 8, math.sin(1.6373) * 85)) * CFrame.Angles(0, -1.6373, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.9543) * 94, 11, math.sin(1.9543) * 94)) * CFrame.Angles(0, -1.9543, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.2713) * 103, 14, math.sin(2.2713) * 103)) * CFrame.Angles(0, -2.2713, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.5883) * 112, 17, math.sin(2.5883) * 112)) * CFrame.Angles(0, -2.5883, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.9053) * 40, 20, math.sin(2.9053) * 40)) * CFrame.Angles(0, -2.9053, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.2223) * 49, 2, math.sin(3.2223) * 49)) * CFrame.Angles(0, -3.2223, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.5393) * 58, 5, math.sin(3.5393) * 58)) * CFrame.Angles(0, -3.5393, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.8563) * 67, 8, math.sin(3.8563) * 67)) * CFrame.Angles(0, -3.8563, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.1733) * 76, 11, math.sin(4.1733) * 76)) * CFrame.Angles(0, -4.1733, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.4903) * 85, 14, math.sin(4.4903) * 85)) * CFrame.Angles(0, -4.4903, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.8073) * 94, 17, math.sin(4.8073) * 94)) * CFrame.Angles(0, -4.8073, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.1243) * 103, 20, math.sin(5.1243) * 103)) * CFrame.Angles(0, -5.1243, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.4413) * 112, 2, math.sin(5.4413) * 112)) * CFrame.Angles(0, -5.4413, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.7583) * 40, 5, math.sin(5.7583) * 40)) * CFrame.Angles(0, -5.7583, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(6.0753) * 49, 8, math.sin(6.0753) * 49)) * CFrame.Angles(0, -6.0753, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.1091) * 58, 11, math.sin(0.1091) * 58)) * CFrame.Angles(0, -0.1091, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.4261) * 67, 14, math.sin(0.4261) * 67)) * CFrame.Angles(0, -0.4261, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.7431) * 76, 17, math.sin(0.7431) * 76)) * CFrame.Angles(0, -0.7431, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.0601) * 85, 20, math.sin(1.0601) * 85)) * CFrame.Angles(0, -1.0601, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.3771) * 94, 2, math.sin(1.3771) * 94)) * CFrame.Angles(0, -1.3771, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.6941) * 103, 5, math.sin(1.6941) * 103)) * CFrame.Angles(0, -1.6941, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.0111) * 112, 8, math.sin(2.0111) * 112)) * CFrame.Angles(0, -2.0111, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.3281) * 40, 11, math.sin(2.3281) * 40)) * CFrame.Angles(0, -2.3281, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.6451) * 49, 14, math.sin(2.6451) * 49)) * CFrame.Angles(0, -2.6451, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.9621) * 58, 17, math.sin(2.9621) * 58)) * CFrame.Angles(0, -2.9621, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.2791) * 67, 20, math.sin(3.2791) * 67)) * CFrame.Angles(0, -3.2791, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.5961) * 76, 2, math.sin(3.5961) * 76)) * CFrame.Angles(0, -3.5961, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.9131) * 85, 5, math.sin(3.9131) * 85)) * CFrame.Angles(0, -3.9131, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.2301) * 94, 8, math.sin(4.2301) * 94)) * CFrame.Angles(0, -4.2301, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.5471) * 103, 11, math.sin(4.5471) * 103)) * CFrame.Angles(0, -4.5471, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.8641) * 112, 14, math.sin(4.8641) * 112)) * CFrame.Angles(0, -4.8641, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.1811) * 40, 17, math.sin(5.1811) * 40)) * CFrame.Angles(0, -5.1811, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.4981) * 49, 20, math.sin(5.4981) * 49)) * CFrame.Angles(0, -5.4981, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.8151) * 58, 2, math.sin(5.8151) * 58)) * CFrame.Angles(0, -5.8151, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(6.1321) * 67, 5, math.sin(6.1321) * 67)) * CFrame.Angles(0, -6.1321, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.1659) * 76, 8, math.sin(0.1659) * 76)) * CFrame.Angles(0, -0.1659, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.4829) * 85, 11, math.sin(0.4829) * 85)) * CFrame.Angles(0, -0.4829, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.7999) * 94, 14, math.sin(0.7999) * 94)) * CFrame.Angles(0, -0.7999, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.1169) * 103, 17, math.sin(1.1169) * 103)) * CFrame.Angles(0, -1.1169, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.4339) * 112, 20, math.sin(1.4339) * 112)) * CFrame.Angles(0, -1.4339, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.7509) * 40, 2, math.sin(1.7509) * 40)) * CFrame.Angles(0, -1.7509, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.0679) * 49, 5, math.sin(2.0679) * 49)) * CFrame.Angles(0, -2.0679, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.3849) * 58, 8, math.sin(2.3849) * 58)) * CFrame.Angles(0, -2.3849, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.7019) * 67, 11, math.sin(2.7019) * 67)) * CFrame.Angles(0, -2.7019, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.0189) * 76, 14, math.sin(3.0189) * 76)) * CFrame.Angles(0, -3.0189, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.3359) * 85, 17, math.sin(3.3359) * 85)) * CFrame.Angles(0, -3.3359, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.6529) * 94, 20, math.sin(3.6529) * 94)) * CFrame.Angles(0, -3.6529, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.9699) * 103, 2, math.sin(3.9699) * 103)) * CFrame.Angles(0, -3.9699, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.2869) * 112, 5, math.sin(4.2869) * 112)) * CFrame.Angles(0, -4.2869, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.6039) * 40, 8, math.sin(4.6039) * 40)) * CFrame.Angles(0, -4.6039, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.9209) * 49, 11, math.sin(4.9209) * 49)) * CFrame.Angles(0, -4.9209, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.2379) * 58, 14, math.sin(5.2379) * 58)) * CFrame.Angles(0, -5.2379, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.5549) * 67, 17, math.sin(5.5549) * 67)) * CFrame.Angles(0, -5.5549, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.8719) * 76, 20, math.sin(5.8719) * 76)) * CFrame.Angles(0, -5.8719, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(6.1889) * 85, 2, math.sin(6.1889) * 85)) * CFrame.Angles(0, -6.1889, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.2227) * 94, 5, math.sin(0.2227) * 94)) * CFrame.Angles(0, -0.2227, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.5397) * 103, 8, math.sin(0.5397) * 103)) * CFrame.Angles(0, -0.5397, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.8567) * 112, 11, math.sin(0.8567) * 112)) * CFrame.Angles(0, -0.8567, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.1737) * 40, 14, math.sin(1.1737) * 40)) * CFrame.Angles(0, -1.1737, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.4907) * 49, 17, math.sin(1.4907) * 49)) * CFrame.Angles(0, -1.4907, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.8077) * 58, 20, math.sin(1.8077) * 58)) * CFrame.Angles(0, -1.8077, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.1247) * 67, 2, math.sin(2.1247) * 67)) * CFrame.Angles(0, -2.1247, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.4417) * 76, 5, math.sin(2.4417) * 76)) * CFrame.Angles(0, -2.4417, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.7587) * 85, 8, math.sin(2.7587) * 85)) * CFrame.Angles(0, -2.7587, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.0757) * 94, 11, math.sin(3.0757) * 94)) * CFrame.Angles(0, -3.0757, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.3927) * 103, 14, math.sin(3.3927) * 103)) * CFrame.Angles(0, -3.3927, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.7097) * 112, 17, math.sin(3.7097) * 112)) * CFrame.Angles(0, -3.7097, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.0267) * 40, 20, math.sin(4.0267) * 40)) * CFrame.Angles(0, -4.0267, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.3437) * 49, 2, math.sin(4.3437) * 49)) * CFrame.Angles(0, -4.3437, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.6607) * 58, 5, math.sin(4.6607) * 58)) * CFrame.Angles(0, -4.6607, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.9777) * 67, 8, math.sin(4.9777) * 67)) * CFrame.Angles(0, -4.9777, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.2947) * 76, 11, math.sin(5.2947) * 76)) * CFrame.Angles(0, -5.2947, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.6117) * 85, 14, math.sin(5.6117) * 85)) * CFrame.Angles(0, -5.6117, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.9287) * 94, 17, math.sin(5.9287) * 94)) * CFrame.Angles(0, -5.9287, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(6.2457) * 103, 20, math.sin(6.2457) * 103)) * CFrame.Angles(0, -6.2457, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.2796) * 112, 2, math.sin(0.2796) * 112)) * CFrame.Angles(0, -0.2796, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.5966) * 40, 5, math.sin(0.5966) * 40)) * CFrame.Angles(0, -0.5966, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.9136) * 49, 8, math.sin(0.9136) * 49)) * CFrame.Angles(0, -0.9136, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.2306) * 58, 11, math.sin(1.2306) * 58)) * CFrame.Angles(0, -1.2306, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.5476) * 67, 14, math.sin(1.5476) * 67)) * CFrame.Angles(0, -1.5476, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.8646) * 76, 17, math.sin(1.8646) * 76)) * CFrame.Angles(0, -1.8646, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.1816) * 85, 20, math.sin(2.1816) * 85)) * CFrame.Angles(0, -2.1816, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.4986) * 94, 2, math.sin(2.4986) * 94)) * CFrame.Angles(0, -2.4986, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.8156) * 103, 5, math.sin(2.8156) * 103)) * CFrame.Angles(0, -2.8156, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.1326) * 112, 8, math.sin(3.1326) * 112)) * CFrame.Angles(0, -3.1326, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.4496) * 40, 11, math.sin(3.4496) * 40)) * CFrame.Angles(0, -3.4496, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.7666) * 49, 14, math.sin(3.7666) * 49)) * CFrame.Angles(0, -3.7666, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.0836) * 58, 17, math.sin(4.0836) * 58)) * CFrame.Angles(0, -4.0836, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.4006) * 67, 20, math.sin(4.4006) * 67)) * CFrame.Angles(0, -4.4006, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.7176) * 76, 2, math.sin(4.7176) * 76)) * CFrame.Angles(0, -4.7176, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.0346) * 85, 5, math.sin(5.0346) * 85)) * CFrame.Angles(0, -5.0346, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.3516) * 94, 8, math.sin(5.3516) * 94)) * CFrame.Angles(0, -5.3516, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.6686) * 103, 11, math.sin(5.6686) * 103)) * CFrame.Angles(0, -5.6686, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.9856) * 112, 14, math.sin(5.9856) * 112)) * CFrame.Angles(0, -5.9856, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.0194) * 40, 17, math.sin(0.0194) * 40)) * CFrame.Angles(0, -0.0194, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.3364) * 49, 20, math.sin(0.3364) * 49)) * CFrame.Angles(0, -0.3364, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.6534) * 58, 2, math.sin(0.6534) * 58)) * CFrame.Angles(0, -0.6534, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.9704) * 67, 5, math.sin(0.9704) * 67)) * CFrame.Angles(0, -0.9704, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.2874) * 76, 8, math.sin(1.2874) * 76)) * CFrame.Angles(0, -1.2874, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.6044) * 85, 11, math.sin(1.6044) * 85)) * CFrame.Angles(0, -1.6044, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.9214) * 94, 14, math.sin(1.9214) * 94)) * CFrame.Angles(0, -1.9214, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.2384) * 103, 17, math.sin(2.2384) * 103)) * CFrame.Angles(0, -2.2384, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.5554) * 112, 20, math.sin(2.5554) * 112)) * CFrame.Angles(0, -2.5554, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.8724) * 40, 2, math.sin(2.8724) * 40)) * CFrame.Angles(0, -2.8724, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.1894) * 49, 5, math.sin(3.1894) * 49)) * CFrame.Angles(0, -3.1894, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.5064) * 58, 8, math.sin(3.5064) * 58)) * CFrame.Angles(0, -3.5064, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.8234) * 67, 11, math.sin(3.8234) * 67)) * CFrame.Angles(0, -3.8234, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.1404) * 76, 14, math.sin(4.1404) * 76)) * CFrame.Angles(0, -4.1404, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.4574) * 85, 17, math.sin(4.4574) * 85)) * CFrame.Angles(0, -4.4574, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.7744) * 94, 20, math.sin(4.7744) * 94)) * CFrame.Angles(0, -4.7744, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.0914) * 103, 2, math.sin(5.0914) * 103)) * CFrame.Angles(0, -5.0914, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.4084) * 112, 5, math.sin(5.4084) * 112)) * CFrame.Angles(0, -5.4084, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.7254) * 40, 8, math.sin(5.7254) * 40)) * CFrame.Angles(0, -5.7254, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(6.0424) * 49, 11, math.sin(6.0424) * 49)) * CFrame.Angles(0, -6.0424, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.0762) * 58, 14, math.sin(0.0762) * 58)) * CFrame.Angles(0, -0.0762, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.3932) * 67, 17, math.sin(0.3932) * 67)) * CFrame.Angles(0, -0.3932, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.7102) * 76, 20, math.sin(0.7102) * 76)) * CFrame.Angles(0, -0.7102, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.0272) * 85, 2, math.sin(1.0272) * 85)) * CFrame.Angles(0, -1.0272, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.3442) * 94, 5, math.sin(1.3442) * 94)) * CFrame.Angles(0, -1.3442, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.6612) * 103, 8, math.sin(1.6612) * 103)) * CFrame.Angles(0, -1.6612, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.9782) * 112, 11, math.sin(1.9782) * 112)) * CFrame.Angles(0, -1.9782, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.2952) * 40, 14, math.sin(2.2952) * 40)) * CFrame.Angles(0, -2.2952, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.6122) * 49, 17, math.sin(2.6122) * 49)) * CFrame.Angles(0, -2.6122, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.9292) * 58, 20, math.sin(2.9292) * 58)) * CFrame.Angles(0, -2.9292, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.2462) * 67, 2, math.sin(3.2462) * 67)) * CFrame.Angles(0, -3.2462, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.5632) * 76, 5, math.sin(3.5632) * 76)) * CFrame.Angles(0, -3.5632, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.8802) * 85, 8, math.sin(3.8802) * 85)) * CFrame.Angles(0, -3.8802, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.1972) * 94, 11, math.sin(4.1972) * 94)) * CFrame.Angles(0, -4.1972, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.5142) * 103, 14, math.sin(4.5142) * 103)) * CFrame.Angles(0, -4.5142, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.8312) * 112, 17, math.sin(4.8312) * 112)) * CFrame.Angles(0, -4.8312, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.1482) * 40, 20, math.sin(5.1482) * 40)) * CFrame.Angles(0, -5.1482, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.4652) * 49, 2, math.sin(5.4652) * 49)) * CFrame.Angles(0, -5.4652, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.7822) * 58, 5, math.sin(5.7822) * 58)) * CFrame.Angles(0, -5.7822, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(6.0992) * 67, 8, math.sin(6.0992) * 67)) * CFrame.Angles(0, -6.0992, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.133) * 76, 11, math.sin(0.133) * 76)) * CFrame.Angles(0, -0.133, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.45) * 85, 14, math.sin(0.45) * 85)) * CFrame.Angles(0, -0.45, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.767) * 94, 17, math.sin(0.767) * 94)) * CFrame.Angles(0, -0.767, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.084) * 103, 20, math.sin(1.084) * 103)) * CFrame.Angles(0, -1.084, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.401) * 112, 2, math.sin(1.401) * 112)) * CFrame.Angles(0, -1.401, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.718) * 40, 5, math.sin(1.718) * 40)) * CFrame.Angles(0, -1.718, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.035) * 49, 8, math.sin(2.035) * 49)) * CFrame.Angles(0, -2.035, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.352) * 58, 11, math.sin(2.352) * 58)) * CFrame.Angles(0, -2.352, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.669) * 67, 14, math.sin(2.669) * 67)) * CFrame.Angles(0, -2.669, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.986) * 76, 17, math.sin(2.986) * 76)) * CFrame.Angles(0, -2.986, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.303) * 85, 20, math.sin(3.303) * 85)) * CFrame.Angles(0, -3.303, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.62) * 94, 2, math.sin(3.62) * 94)) * CFrame.Angles(0, -3.62, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.937) * 103, 5, math.sin(3.937) * 103)) * CFrame.Angles(0, -3.937, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.254) * 112, 8, math.sin(4.254) * 112)) * CFrame.Angles(0, -4.254, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.571) * 40, 11, math.sin(4.571) * 40)) * CFrame.Angles(0, -4.571, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.888) * 49, 14, math.sin(4.888) * 49)) * CFrame.Angles(0, -4.888, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.205) * 58, 17, math.sin(5.205) * 58)) * CFrame.Angles(0, -5.205, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.522) * 67, 20, math.sin(5.522) * 67)) * CFrame.Angles(0, -5.522, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.839) * 76, 2, math.sin(5.839) * 76)) * CFrame.Angles(0, -5.839, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(6.156) * 85, 5, math.sin(6.156) * 85)) * CFrame.Angles(0, -6.156, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.1898) * 94, 8, math.sin(0.1898) * 94)) * CFrame.Angles(0, -0.1898, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.5068) * 103, 11, math.sin(0.5068) * 103)) * CFrame.Angles(0, -0.5068, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.8238) * 112, 14, math.sin(0.8238) * 112)) * CFrame.Angles(0, -0.8238, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.1408) * 40, 17, math.sin(1.1408) * 40)) * CFrame.Angles(0, -1.1408, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.4578) * 49, 20, math.sin(1.4578) * 49)) * CFrame.Angles(0, -1.4578, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.7748) * 58, 2, math.sin(1.7748) * 58)) * CFrame.Angles(0, -1.7748, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.0918) * 67, 5, math.sin(2.0918) * 67)) * CFrame.Angles(0, -2.0918, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.4088) * 76, 8, math.sin(2.4088) * 76)) * CFrame.Angles(0, -2.4088, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.7258) * 85, 11, math.sin(2.7258) * 85)) * CFrame.Angles(0, -2.7258, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.0428) * 94, 14, math.sin(3.0428) * 94)) * CFrame.Angles(0, -3.0428, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.3598) * 103, 17, math.sin(3.3598) * 103)) * CFrame.Angles(0, -3.3598, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.6768) * 112, 20, math.sin(3.6768) * 112)) * CFrame.Angles(0, -3.6768, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.9938) * 40, 2, math.sin(3.9938) * 40)) * CFrame.Angles(0, -3.9938, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.3108) * 49, 5, math.sin(4.3108) * 49)) * CFrame.Angles(0, -4.3108, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.6278) * 58, 8, math.sin(4.6278) * 58)) * CFrame.Angles(0, -4.6278, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.9448) * 67, 11, math.sin(4.9448) * 67)) * CFrame.Angles(0, -4.9448, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.2618) * 76, 14, math.sin(5.2618) * 76)) * CFrame.Angles(0, -5.2618, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.5788) * 85, 17, math.sin(5.5788) * 85)) * CFrame.Angles(0, -5.5788, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.8958) * 94, 20, math.sin(5.8958) * 94)) * CFrame.Angles(0, -5.8958, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(6.2128) * 103, 2, math.sin(6.2128) * 103)) * CFrame.Angles(0, -6.2128, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.2466) * 112, 5, math.sin(0.2466) * 112)) * CFrame.Angles(0, -0.2466, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.5636) * 40, 8, math.sin(0.5636) * 40)) * CFrame.Angles(0, -0.5636, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.8806) * 49, 11, math.sin(0.8806) * 49)) * CFrame.Angles(0, -0.8806, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.1976) * 58, 14, math.sin(1.1976) * 58)) * CFrame.Angles(0, -1.1976, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.5146) * 67, 17, math.sin(1.5146) * 67)) * CFrame.Angles(0, -1.5146, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.8316) * 76, 20, math.sin(1.8316) * 76)) * CFrame.Angles(0, -1.8316, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.1486) * 85, 2, math.sin(2.1486) * 85)) * CFrame.Angles(0, -2.1486, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.4656) * 94, 5, math.sin(2.4656) * 94)) * CFrame.Angles(0, -2.4656, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.7826) * 103, 8, math.sin(2.7826) * 103)) * CFrame.Angles(0, -2.7826, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.0996) * 112, 11, math.sin(3.0996) * 112)) * CFrame.Angles(0, -3.0996, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.4166) * 40, 14, math.sin(3.4166) * 40)) * CFrame.Angles(0, -3.4166, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
end
table.insert(DECOR_FNS, decor05)
-- >>>>>>>>>> 第 05 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 06 段开始 <<<<<<<<<<
-- S O N I C | 作者: 李佳 (yuh5710t) | 天空神殿
-- 第 06 段: 主体建筑与分组模型 | 原生 Instance.new / 无外链 / 无第三方库
-- 主体建模: 分组 Model, 先设属性后设 Parent
local temple = Instance.new("Model")
temple.Name = "Temple"
temple.Parent = F
for i = 0, 11 do
    local a = (i / 12) * math.pi * 2
    local x = math.cos(a) * 78
    local z = math.sin(a) * 78
    place(temple, { Shape = Enum.PartType.Cylinder, Size = Vector3.new(24, 6, 6), CFrame = CFrame.new(CENTER + Vector3.new(x, 17, z)) * CFrame.Angles(0, 0, math.pi * 0.5), Material = Enum.Material.Marble, Color = WHITE })
    place(temple, { Size = Vector3.new(10, 4, 10), CFrame = CFrame.new(CENTER + Vector3.new(x, 30, z)), Material = Enum.Material.Metal, Color = GOLD })
end
for i = 0, 3 do
    local r = 68 - i * 13
    place(temple, { Shape = Enum.PartType.Cylinder, Size = Vector3.new(4, r * 2, r * 2), CFrame = CFrame.new(CENTER + Vector3.new(0, 34 + i * 8, 0)) * CFrame.Angles(0, 0, math.pi * 0.5), Material = Enum.Material.Marble, Color = MARBLE, Transparency = 0.16 })
end
place(temple, { Shape = Enum.PartType.Ball, Size = Vector3.new(9, 9, 9), CFrame = CFrame.new(CENTER + Vector3.new(0, 64, 0)), Material = Enum.Material.Metal, Color = GOLD })
local ring = place(temple, { Shape = Enum.PartType.Cylinder, Size = Vector3.new(1, 84, 84), CFrame = CFrame.new(CENTER + Vector3.new(0, 52, 0)) * CFrame.Angles(0, 0, math.pi * 0.5), Material = Enum.Material.Neon, Color = GLASS, Transparency = 0.55 })
ring.Name = "RuneRing"
local tBase = place(temple, { Size = Vector3.new(32, 5, 28), CFrame = CFrame.new(CENTER + Vector3.new(0, 10, -24)), Material = Enum.Material.Marble, Color = WHITE })
place(temple, { Size = Vector3.new(16, 4, 14), CFrame = tBase.CFrame + Vector3.new(0, 5, 0), Material = Enum.Material.Marble, Color = MARBLE2 })
place(temple, { Size = Vector3.new(16, 22, 5), CFrame = tBase.CFrame + Vector3.new(0, 15, -11), Material = Enum.Material.Marble, Color = WHITE })
place(temple, { Size = Vector3.new(20, 3, 4), CFrame = tBase.CFrame + Vector3.new(0, 27, -11), Material = Enum.Material.Metal, Color = GOLD })
for s = -1, 1, 2 do
    place(temple, { Size = Vector3.new(4, 11, 14), CFrame = tBase.CFrame + Vector3.new(s * 10, 8, 0), Material = Enum.Material.Marble, Color = MARBLE2 })
    local chime = place(temple, { Size = Vector3.new(2, 14, 2), CFrame = CFrame.new(CENTER + Vector3.new(s * 20, 22, -24)), Material = Enum.Material.Metal, Color = GOLD })
    chime.Name = "Chime"
end
local function decor06(F)
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.478) * 94, 5, math.sin(4.478) * 94)) * CFrame.Angles(0, -4.478, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.795) * 103, 8, math.sin(4.795) * 103)) * CFrame.Angles(0, -4.795, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.112) * 112, 11, math.sin(5.112) * 112)) * CFrame.Angles(0, -5.112, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.429) * 40, 14, math.sin(5.429) * 40)) * CFrame.Angles(0, -5.429, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.746) * 49, 17, math.sin(5.746) * 49)) * CFrame.Angles(0, -5.746, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(6.063) * 58, 20, math.sin(6.063) * 58)) * CFrame.Angles(0, -6.063, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.0969) * 67, 2, math.sin(0.0969) * 67)) * CFrame.Angles(0, -0.0969, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.4139) * 76, 5, math.sin(0.4139) * 76)) * CFrame.Angles(0, -0.4139, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.7309) * 85, 8, math.sin(0.7309) * 85)) * CFrame.Angles(0, -0.7309, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.0479) * 94, 11, math.sin(1.0479) * 94)) * CFrame.Angles(0, -1.0479, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.3649) * 103, 14, math.sin(1.3649) * 103)) * CFrame.Angles(0, -1.3649, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.6819) * 112, 17, math.sin(1.6819) * 112)) * CFrame.Angles(0, -1.6819, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.9989) * 40, 20, math.sin(1.9989) * 40)) * CFrame.Angles(0, -1.9989, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.3159) * 49, 2, math.sin(2.3159) * 49)) * CFrame.Angles(0, -2.3159, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.6329) * 58, 5, math.sin(2.6329) * 58)) * CFrame.Angles(0, -2.6329, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.9499) * 67, 8, math.sin(2.9499) * 67)) * CFrame.Angles(0, -2.9499, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.2669) * 76, 11, math.sin(3.2669) * 76)) * CFrame.Angles(0, -3.2669, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.5839) * 85, 14, math.sin(3.5839) * 85)) * CFrame.Angles(0, -3.5839, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.9009) * 94, 17, math.sin(3.9009) * 94)) * CFrame.Angles(0, -3.9009, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.2179) * 103, 20, math.sin(4.2179) * 103)) * CFrame.Angles(0, -4.2179, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.5349) * 112, 2, math.sin(4.5349) * 112)) * CFrame.Angles(0, -4.5349, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.8519) * 40, 5, math.sin(4.8519) * 40)) * CFrame.Angles(0, -4.8519, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.1689) * 49, 8, math.sin(5.1689) * 49)) * CFrame.Angles(0, -5.1689, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.4859) * 58, 11, math.sin(5.4859) * 58)) * CFrame.Angles(0, -5.4859, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.8029) * 67, 14, math.sin(5.8029) * 67)) * CFrame.Angles(0, -5.8029, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(6.1199) * 76, 17, math.sin(6.1199) * 76)) * CFrame.Angles(0, -6.1199, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.1537) * 85, 20, math.sin(0.1537) * 85)) * CFrame.Angles(0, -0.1537, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.4707) * 94, 2, math.sin(0.4707) * 94)) * CFrame.Angles(0, -0.4707, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.7877) * 103, 5, math.sin(0.7877) * 103)) * CFrame.Angles(0, -0.7877, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.1047) * 112, 8, math.sin(1.1047) * 112)) * CFrame.Angles(0, -1.1047, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.4217) * 40, 11, math.sin(1.4217) * 40)) * CFrame.Angles(0, -1.4217, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.7387) * 49, 14, math.sin(1.7387) * 49)) * CFrame.Angles(0, -1.7387, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.0557) * 58, 17, math.sin(2.0557) * 58)) * CFrame.Angles(0, -2.0557, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.3727) * 67, 20, math.sin(2.3727) * 67)) * CFrame.Angles(0, -2.3727, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.6897) * 76, 2, math.sin(2.6897) * 76)) * CFrame.Angles(0, -2.6897, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.0067) * 85, 5, math.sin(3.0067) * 85)) * CFrame.Angles(0, -3.0067, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.3237) * 94, 8, math.sin(3.3237) * 94)) * CFrame.Angles(0, -3.3237, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.6407) * 103, 11, math.sin(3.6407) * 103)) * CFrame.Angles(0, -3.6407, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.9577) * 112, 14, math.sin(3.9577) * 112)) * CFrame.Angles(0, -3.9577, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.2747) * 40, 17, math.sin(4.2747) * 40)) * CFrame.Angles(0, -4.2747, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.5917) * 49, 20, math.sin(4.5917) * 49)) * CFrame.Angles(0, -4.5917, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.9087) * 58, 2, math.sin(4.9087) * 58)) * CFrame.Angles(0, -4.9087, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.2257) * 67, 5, math.sin(5.2257) * 67)) * CFrame.Angles(0, -5.2257, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.5427) * 76, 8, math.sin(5.5427) * 76)) * CFrame.Angles(0, -5.5427, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.8597) * 85, 11, math.sin(5.8597) * 85)) * CFrame.Angles(0, -5.8597, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(6.1767) * 94, 14, math.sin(6.1767) * 94)) * CFrame.Angles(0, -6.1767, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.2105) * 103, 17, math.sin(0.2105) * 103)) * CFrame.Angles(0, -0.2105, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.5275) * 112, 20, math.sin(0.5275) * 112)) * CFrame.Angles(0, -0.5275, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.8445) * 40, 2, math.sin(0.8445) * 40)) * CFrame.Angles(0, -0.8445, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.1615) * 49, 5, math.sin(1.1615) * 49)) * CFrame.Angles(0, -1.1615, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.4785) * 58, 8, math.sin(1.4785) * 58)) * CFrame.Angles(0, -1.4785, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.7955) * 67, 11, math.sin(1.7955) * 67)) * CFrame.Angles(0, -1.7955, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.1125) * 76, 14, math.sin(2.1125) * 76)) * CFrame.Angles(0, -2.1125, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.4295) * 85, 17, math.sin(2.4295) * 85)) * CFrame.Angles(0, -2.4295, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.7465) * 94, 20, math.sin(2.7465) * 94)) * CFrame.Angles(0, -2.7465, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.0635) * 103, 2, math.sin(3.0635) * 103)) * CFrame.Angles(0, -3.0635, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.3805) * 112, 5, math.sin(3.3805) * 112)) * CFrame.Angles(0, -3.3805, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.6975) * 40, 8, math.sin(3.6975) * 40)) * CFrame.Angles(0, -3.6975, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.0145) * 49, 11, math.sin(4.0145) * 49)) * CFrame.Angles(0, -4.0145, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.3315) * 58, 14, math.sin(4.3315) * 58)) * CFrame.Angles(0, -4.3315, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.6485) * 67, 17, math.sin(4.6485) * 67)) * CFrame.Angles(0, -4.6485, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.9655) * 76, 20, math.sin(4.9655) * 76)) * CFrame.Angles(0, -4.9655, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.2825) * 85, 2, math.sin(5.2825) * 85)) * CFrame.Angles(0, -5.2825, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.5995) * 94, 5, math.sin(5.5995) * 94)) * CFrame.Angles(0, -5.5995, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.9165) * 103, 8, math.sin(5.9165) * 103)) * CFrame.Angles(0, -5.9165, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(6.2335) * 112, 11, math.sin(6.2335) * 112)) * CFrame.Angles(0, -6.2335, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.2673) * 40, 14, math.sin(0.2673) * 40)) * CFrame.Angles(0, -0.2673, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.5843) * 49, 17, math.sin(0.5843) * 49)) * CFrame.Angles(0, -0.5843, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.9013) * 58, 20, math.sin(0.9013) * 58)) * CFrame.Angles(0, -0.9013, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.2183) * 67, 2, math.sin(1.2183) * 67)) * CFrame.Angles(0, -1.2183, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.5353) * 76, 5, math.sin(1.5353) * 76)) * CFrame.Angles(0, -1.5353, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.8523) * 85, 8, math.sin(1.8523) * 85)) * CFrame.Angles(0, -1.8523, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.1693) * 94, 11, math.sin(2.1693) * 94)) * CFrame.Angles(0, -2.1693, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.4863) * 103, 14, math.sin(2.4863) * 103)) * CFrame.Angles(0, -2.4863, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.8033) * 112, 17, math.sin(2.8033) * 112)) * CFrame.Angles(0, -2.8033, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.1203) * 40, 20, math.sin(3.1203) * 40)) * CFrame.Angles(0, -3.1203, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.4373) * 49, 2, math.sin(3.4373) * 49)) * CFrame.Angles(0, -3.4373, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.7543) * 58, 5, math.sin(3.7543) * 58)) * CFrame.Angles(0, -3.7543, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.0713) * 67, 8, math.sin(4.0713) * 67)) * CFrame.Angles(0, -4.0713, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.3883) * 76, 11, math.sin(4.3883) * 76)) * CFrame.Angles(0, -4.3883, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.7053) * 85, 14, math.sin(4.7053) * 85)) * CFrame.Angles(0, -4.7053, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.0223) * 94, 17, math.sin(5.0223) * 94)) * CFrame.Angles(0, -5.0223, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.3393) * 103, 20, math.sin(5.3393) * 103)) * CFrame.Angles(0, -5.3393, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.6563) * 112, 2, math.sin(5.6563) * 112)) * CFrame.Angles(0, -5.6563, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.9733) * 40, 5, math.sin(5.9733) * 40)) * CFrame.Angles(0, -5.9733, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.0071) * 49, 8, math.sin(0.0071) * 49)) * CFrame.Angles(0, -0.0071, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.3241) * 58, 11, math.sin(0.3241) * 58)) * CFrame.Angles(0, -0.3241, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.6411) * 67, 14, math.sin(0.6411) * 67)) * CFrame.Angles(0, -0.6411, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.9581) * 76, 17, math.sin(0.9581) * 76)) * CFrame.Angles(0, -0.9581, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.2751) * 85, 20, math.sin(1.2751) * 85)) * CFrame.Angles(0, -1.2751, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.5921) * 94, 2, math.sin(1.5921) * 94)) * CFrame.Angles(0, -1.5921, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.9091) * 103, 5, math.sin(1.9091) * 103)) * CFrame.Angles(0, -1.9091, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.2261) * 112, 8, math.sin(2.2261) * 112)) * CFrame.Angles(0, -2.2261, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.5431) * 40, 11, math.sin(2.5431) * 40)) * CFrame.Angles(0, -2.5431, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.8601) * 49, 14, math.sin(2.8601) * 49)) * CFrame.Angles(0, -2.8601, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.1771) * 58, 17, math.sin(3.1771) * 58)) * CFrame.Angles(0, -3.1771, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.4941) * 67, 20, math.sin(3.4941) * 67)) * CFrame.Angles(0, -3.4941, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.8111) * 76, 2, math.sin(3.8111) * 76)) * CFrame.Angles(0, -3.8111, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.1281) * 85, 5, math.sin(4.1281) * 85)) * CFrame.Angles(0, -4.1281, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.4451) * 94, 8, math.sin(4.4451) * 94)) * CFrame.Angles(0, -4.4451, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.7621) * 103, 11, math.sin(4.7621) * 103)) * CFrame.Angles(0, -4.7621, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.0791) * 112, 14, math.sin(5.0791) * 112)) * CFrame.Angles(0, -5.0791, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.3961) * 40, 17, math.sin(5.3961) * 40)) * CFrame.Angles(0, -5.3961, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.7131) * 49, 20, math.sin(5.7131) * 49)) * CFrame.Angles(0, -5.7131, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(6.0301) * 58, 2, math.sin(6.0301) * 58)) * CFrame.Angles(0, -6.0301, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.0639) * 67, 5, math.sin(0.0639) * 67)) * CFrame.Angles(0, -0.0639, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.3809) * 76, 8, math.sin(0.3809) * 76)) * CFrame.Angles(0, -0.3809, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.6979) * 85, 11, math.sin(0.6979) * 85)) * CFrame.Angles(0, -0.6979, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.0149) * 94, 14, math.sin(1.0149) * 94)) * CFrame.Angles(0, -1.0149, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.3319) * 103, 17, math.sin(1.3319) * 103)) * CFrame.Angles(0, -1.3319, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.6489) * 112, 20, math.sin(1.6489) * 112)) * CFrame.Angles(0, -1.6489, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.9659) * 40, 2, math.sin(1.9659) * 40)) * CFrame.Angles(0, -1.9659, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.2829) * 49, 5, math.sin(2.2829) * 49)) * CFrame.Angles(0, -2.2829, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.5999) * 58, 8, math.sin(2.5999) * 58)) * CFrame.Angles(0, -2.5999, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.9169) * 67, 11, math.sin(2.9169) * 67)) * CFrame.Angles(0, -2.9169, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.2339) * 76, 14, math.sin(3.2339) * 76)) * CFrame.Angles(0, -3.2339, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.5509) * 85, 17, math.sin(3.5509) * 85)) * CFrame.Angles(0, -3.5509, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.8679) * 94, 20, math.sin(3.8679) * 94)) * CFrame.Angles(0, -3.8679, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.1849) * 103, 2, math.sin(4.1849) * 103)) * CFrame.Angles(0, -4.1849, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.5019) * 112, 5, math.sin(4.5019) * 112)) * CFrame.Angles(0, -4.5019, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.8189) * 40, 8, math.sin(4.8189) * 40)) * CFrame.Angles(0, -4.8189, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.1359) * 49, 11, math.sin(5.1359) * 49)) * CFrame.Angles(0, -5.1359, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.4529) * 58, 14, math.sin(5.4529) * 58)) * CFrame.Angles(0, -5.4529, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.7699) * 67, 17, math.sin(5.7699) * 67)) * CFrame.Angles(0, -5.7699, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(6.0869) * 76, 20, math.sin(6.0869) * 76)) * CFrame.Angles(0, -6.0869, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.1207) * 85, 2, math.sin(0.1207) * 85)) * CFrame.Angles(0, -0.1207, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.4377) * 94, 5, math.sin(0.4377) * 94)) * CFrame.Angles(0, -0.4377, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.7547) * 103, 8, math.sin(0.7547) * 103)) * CFrame.Angles(0, -0.7547, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.0717) * 112, 11, math.sin(1.0717) * 112)) * CFrame.Angles(0, -1.0717, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.3887) * 40, 14, math.sin(1.3887) * 40)) * CFrame.Angles(0, -1.3887, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.7057) * 49, 17, math.sin(1.7057) * 49)) * CFrame.Angles(0, -1.7057, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.0227) * 58, 20, math.sin(2.0227) * 58)) * CFrame.Angles(0, -2.0227, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.3397) * 67, 2, math.sin(2.3397) * 67)) * CFrame.Angles(0, -2.3397, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.6567) * 76, 5, math.sin(2.6567) * 76)) * CFrame.Angles(0, -2.6567, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.9737) * 85, 8, math.sin(2.9737) * 85)) * CFrame.Angles(0, -2.9737, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.2907) * 94, 11, math.sin(3.2907) * 94)) * CFrame.Angles(0, -3.2907, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.6077) * 103, 14, math.sin(3.6077) * 103)) * CFrame.Angles(0, -3.6077, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.9247) * 112, 17, math.sin(3.9247) * 112)) * CFrame.Angles(0, -3.9247, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.2417) * 40, 20, math.sin(4.2417) * 40)) * CFrame.Angles(0, -4.2417, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.5587) * 49, 2, math.sin(4.5587) * 49)) * CFrame.Angles(0, -4.5587, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.8757) * 58, 5, math.sin(4.8757) * 58)) * CFrame.Angles(0, -4.8757, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.1927) * 67, 8, math.sin(5.1927) * 67)) * CFrame.Angles(0, -5.1927, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.5097) * 76, 11, math.sin(5.5097) * 76)) * CFrame.Angles(0, -5.5097, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.8267) * 85, 14, math.sin(5.8267) * 85)) * CFrame.Angles(0, -5.8267, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(6.1437) * 94, 17, math.sin(6.1437) * 94)) * CFrame.Angles(0, -6.1437, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.1776) * 103, 20, math.sin(0.1776) * 103)) * CFrame.Angles(0, -0.1776, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.4946) * 112, 2, math.sin(0.4946) * 112)) * CFrame.Angles(0, -0.4946, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.8116) * 40, 5, math.sin(0.8116) * 40)) * CFrame.Angles(0, -0.8116, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.1286) * 49, 8, math.sin(1.1286) * 49)) * CFrame.Angles(0, -1.1286, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.4456) * 58, 11, math.sin(1.4456) * 58)) * CFrame.Angles(0, -1.4456, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.7626) * 67, 14, math.sin(1.7626) * 67)) * CFrame.Angles(0, -1.7626, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.0796) * 76, 17, math.sin(2.0796) * 76)) * CFrame.Angles(0, -2.0796, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.3966) * 85, 20, math.sin(2.3966) * 85)) * CFrame.Angles(0, -2.3966, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.7136) * 94, 2, math.sin(2.7136) * 94)) * CFrame.Angles(0, -2.7136, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.0306) * 103, 5, math.sin(3.0306) * 103)) * CFrame.Angles(0, -3.0306, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.3476) * 112, 8, math.sin(3.3476) * 112)) * CFrame.Angles(0, -3.3476, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.6646) * 40, 11, math.sin(3.6646) * 40)) * CFrame.Angles(0, -3.6646, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.9816) * 49, 14, math.sin(3.9816) * 49)) * CFrame.Angles(0, -3.9816, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.2986) * 58, 17, math.sin(4.2986) * 58)) * CFrame.Angles(0, -4.2986, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.6156) * 67, 20, math.sin(4.6156) * 67)) * CFrame.Angles(0, -4.6156, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.9326) * 76, 2, math.sin(4.9326) * 76)) * CFrame.Angles(0, -4.9326, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.2496) * 85, 5, math.sin(5.2496) * 85)) * CFrame.Angles(0, -5.2496, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.5666) * 94, 8, math.sin(5.5666) * 94)) * CFrame.Angles(0, -5.5666, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.8836) * 103, 11, math.sin(5.8836) * 103)) * CFrame.Angles(0, -5.8836, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(6.2006) * 112, 14, math.sin(6.2006) * 112)) * CFrame.Angles(0, -6.2006, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
end
table.insert(DECOR_FNS, decor06)
-- >>>>>>>>>> 第 06 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 07 段开始 <<<<<<<<<<
-- S O N I C | 作者: 李佳 (yuh5710t) | 天空神殿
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

spawnNoob(F, "守殿大将", CENTER + Vector3.new(-16, 8, 18), Color3.fromRGB(72, 92, 148), { "大人且慢 殿中玻璃可俯视下界", "王座已擦净 请落座", "三军听令 不得惊扰" }, false)
spawnNoob(F, "守殿大将", CENTER + Vector3.new(16, 8, 18), Color3.fromRGB(72, 92, 148), { "长兵在此 无人敢越", "风自下来 云不遮眼" }, false)
spawnNoob(F, "侍女", CENTER + Vector3.new(-9, 8, 2), Color3.fromRGB(214, 168, 196), { "茶还温着 大人", "台阶慢些 莫踩裙角" }, false)
spawnNoob(F, "侍女", CENTER + Vector3.new(9, 8, 2), Color3.fromRGB(214, 168, 196), { "帘子刚换了新的", "要添一盏灯吗" }, false)
spawnNoob(F, "侍女", CENTER + Vector3.new(0, 8, 30), Color3.fromRGB(198, 178, 214), { "欢迎回殿" }, false)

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
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.0356) * 103, 2, math.sin(1.0356) * 103)) * CFrame.Angles(0, -1.0356, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.3526) * 112, 5, math.sin(1.3526) * 112)) * CFrame.Angles(0, -1.3526, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.6696) * 40, 8, math.sin(1.6696) * 40)) * CFrame.Angles(0, -1.6696, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.9866) * 49, 11, math.sin(1.9866) * 49)) * CFrame.Angles(0, -1.9866, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.3036) * 58, 14, math.sin(2.3036) * 58)) * CFrame.Angles(0, -2.3036, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.6206) * 67, 17, math.sin(2.6206) * 67)) * CFrame.Angles(0, -2.6206, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.9376) * 76, 20, math.sin(2.9376) * 76)) * CFrame.Angles(0, -2.9376, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.2546) * 85, 2, math.sin(3.2546) * 85)) * CFrame.Angles(0, -3.2546, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.5716) * 94, 5, math.sin(3.5716) * 94)) * CFrame.Angles(0, -3.5716, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.8886) * 103, 8, math.sin(3.8886) * 103)) * CFrame.Angles(0, -3.8886, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.2056) * 112, 11, math.sin(4.2056) * 112)) * CFrame.Angles(0, -4.2056, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.5226) * 40, 14, math.sin(4.5226) * 40)) * CFrame.Angles(0, -4.5226, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.8396) * 49, 17, math.sin(4.8396) * 49)) * CFrame.Angles(0, -4.8396, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.1566) * 58, 20, math.sin(5.1566) * 58)) * CFrame.Angles(0, -5.1566, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.4736) * 67, 2, math.sin(5.4736) * 67)) * CFrame.Angles(0, -5.4736, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.7906) * 76, 5, math.sin(5.7906) * 76)) * CFrame.Angles(0, -5.7906, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(6.1076) * 85, 8, math.sin(6.1076) * 85)) * CFrame.Angles(0, -6.1076, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.1414) * 94, 11, math.sin(0.1414) * 94)) * CFrame.Angles(0, -0.1414, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.4584) * 103, 14, math.sin(0.4584) * 103)) * CFrame.Angles(0, -0.4584, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.7754) * 112, 17, math.sin(0.7754) * 112)) * CFrame.Angles(0, -0.7754, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.0924) * 40, 20, math.sin(1.0924) * 40)) * CFrame.Angles(0, -1.0924, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.4094) * 49, 2, math.sin(1.4094) * 49)) * CFrame.Angles(0, -1.4094, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.7264) * 58, 5, math.sin(1.7264) * 58)) * CFrame.Angles(0, -1.7264, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.0434) * 67, 8, math.sin(2.0434) * 67)) * CFrame.Angles(0, -2.0434, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.3604) * 76, 11, math.sin(2.3604) * 76)) * CFrame.Angles(0, -2.3604, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.6774) * 85, 14, math.sin(2.6774) * 85)) * CFrame.Angles(0, -2.6774, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.9944) * 94, 17, math.sin(2.9944) * 94)) * CFrame.Angles(0, -2.9944, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.3114) * 103, 20, math.sin(3.3114) * 103)) * CFrame.Angles(0, -3.3114, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.6284) * 112, 2, math.sin(3.6284) * 112)) * CFrame.Angles(0, -3.6284, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.9454) * 40, 5, math.sin(3.9454) * 40)) * CFrame.Angles(0, -3.9454, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.2624) * 49, 8, math.sin(4.2624) * 49)) * CFrame.Angles(0, -4.2624, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.5794) * 58, 11, math.sin(4.5794) * 58)) * CFrame.Angles(0, -4.5794, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.8964) * 67, 14, math.sin(4.8964) * 67)) * CFrame.Angles(0, -4.8964, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.2134) * 76, 17, math.sin(5.2134) * 76)) * CFrame.Angles(0, -5.2134, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.5304) * 85, 20, math.sin(5.5304) * 85)) * CFrame.Angles(0, -5.5304, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.8474) * 94, 2, math.sin(5.8474) * 94)) * CFrame.Angles(0, -5.8474, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(6.1644) * 103, 5, math.sin(6.1644) * 103)) * CFrame.Angles(0, -6.1644, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.1982) * 112, 8, math.sin(0.1982) * 112)) * CFrame.Angles(0, -0.1982, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.5152) * 40, 11, math.sin(0.5152) * 40)) * CFrame.Angles(0, -0.5152, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.8322) * 49, 14, math.sin(0.8322) * 49)) * CFrame.Angles(0, -0.8322, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.1492) * 58, 17, math.sin(1.1492) * 58)) * CFrame.Angles(0, -1.1492, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.4662) * 67, 20, math.sin(1.4662) * 67)) * CFrame.Angles(0, -1.4662, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.7832) * 76, 2, math.sin(1.7832) * 76)) * CFrame.Angles(0, -1.7832, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.1002) * 85, 5, math.sin(2.1002) * 85)) * CFrame.Angles(0, -2.1002, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.4172) * 94, 8, math.sin(2.4172) * 94)) * CFrame.Angles(0, -2.4172, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.7342) * 103, 11, math.sin(2.7342) * 103)) * CFrame.Angles(0, -2.7342, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.0512) * 112, 14, math.sin(3.0512) * 112)) * CFrame.Angles(0, -3.0512, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.3682) * 40, 17, math.sin(3.3682) * 40)) * CFrame.Angles(0, -3.3682, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.6852) * 49, 20, math.sin(3.6852) * 49)) * CFrame.Angles(0, -3.6852, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.0022) * 58, 2, math.sin(4.0022) * 58)) * CFrame.Angles(0, -4.0022, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.3192) * 67, 5, math.sin(4.3192) * 67)) * CFrame.Angles(0, -4.3192, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.6362) * 76, 8, math.sin(4.6362) * 76)) * CFrame.Angles(0, -4.6362, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.9532) * 85, 11, math.sin(4.9532) * 85)) * CFrame.Angles(0, -4.9532, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.2702) * 94, 14, math.sin(5.2702) * 94)) * CFrame.Angles(0, -5.2702, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.5872) * 103, 17, math.sin(5.5872) * 103)) * CFrame.Angles(0, -5.5872, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.9042) * 112, 20, math.sin(5.9042) * 112)) * CFrame.Angles(0, -5.9042, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(6.2212) * 40, 2, math.sin(6.2212) * 40)) * CFrame.Angles(0, -6.2212, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.255) * 49, 5, math.sin(0.255) * 49)) * CFrame.Angles(0, -0.255, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.572) * 58, 8, math.sin(0.572) * 58)) * CFrame.Angles(0, -0.572, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.889) * 67, 11, math.sin(0.889) * 67)) * CFrame.Angles(0, -0.889, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.206) * 76, 14, math.sin(1.206) * 76)) * CFrame.Angles(0, -1.206, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.523) * 85, 17, math.sin(1.523) * 85)) * CFrame.Angles(0, -1.523, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.84) * 94, 20, math.sin(1.84) * 94)) * CFrame.Angles(0, -1.84, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.157) * 103, 2, math.sin(2.157) * 103)) * CFrame.Angles(0, -2.157, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.474) * 112, 5, math.sin(2.474) * 112)) * CFrame.Angles(0, -2.474, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.791) * 40, 8, math.sin(2.791) * 40)) * CFrame.Angles(0, -2.791, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.108) * 49, 11, math.sin(3.108) * 49)) * CFrame.Angles(0, -3.108, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.425) * 58, 14, math.sin(3.425) * 58)) * CFrame.Angles(0, -3.425, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.742) * 67, 17, math.sin(3.742) * 67)) * CFrame.Angles(0, -3.742, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.059) * 76, 20, math.sin(4.059) * 76)) * CFrame.Angles(0, -4.059, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.376) * 85, 2, math.sin(4.376) * 85)) * CFrame.Angles(0, -4.376, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.693) * 94, 5, math.sin(4.693) * 94)) * CFrame.Angles(0, -4.693, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.01) * 103, 8, math.sin(5.01) * 103)) * CFrame.Angles(0, -5.01, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.327) * 112, 11, math.sin(5.327) * 112)) * CFrame.Angles(0, -5.327, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.644) * 40, 14, math.sin(5.644) * 40)) * CFrame.Angles(0, -5.644, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.961) * 49, 17, math.sin(5.961) * 49)) * CFrame.Angles(0, -5.961, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(6.278) * 58, 20, math.sin(6.278) * 58)) * CFrame.Angles(0, -6.278, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.3118) * 67, 2, math.sin(0.3118) * 67)) * CFrame.Angles(0, -0.3118, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.6288) * 76, 5, math.sin(0.6288) * 76)) * CFrame.Angles(0, -0.6288, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.9458) * 85, 8, math.sin(0.9458) * 85)) * CFrame.Angles(0, -0.9458, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.2628) * 94, 11, math.sin(1.2628) * 94)) * CFrame.Angles(0, -1.2628, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.5798) * 103, 14, math.sin(1.5798) * 103)) * CFrame.Angles(0, -1.5798, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.8968) * 112, 17, math.sin(1.8968) * 112)) * CFrame.Angles(0, -1.8968, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.2138) * 40, 20, math.sin(2.2138) * 40)) * CFrame.Angles(0, -2.2138, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.5308) * 49, 2, math.sin(2.5308) * 49)) * CFrame.Angles(0, -2.5308, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.8478) * 58, 5, math.sin(2.8478) * 58)) * CFrame.Angles(0, -2.8478, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.1648) * 67, 8, math.sin(3.1648) * 67)) * CFrame.Angles(0, -3.1648, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.4818) * 76, 11, math.sin(3.4818) * 76)) * CFrame.Angles(0, -3.4818, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.7988) * 85, 14, math.sin(3.7988) * 85)) * CFrame.Angles(0, -3.7988, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
end
table.insert(DECOR_FNS, decor07)
-- >>>>>>>>>> 第 07 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 08 段开始 <<<<<<<<<<
-- S O N I C | 作者: 李佳 (yuh5710t) | 天空神殿
-- 第 08 段: 座位与近距交互 | 原生 Instance.new / 无外链 / 无第三方库
-- 交互: 座位 / 近距门 / 可拨弄物件, 全部双保险触发
local seat = Instance.new("Seat")
seat.Name = "ThroneSeat"
seat.Anchored = true
seat.Size = Vector3.new(14, 2, 12)
seat.CFrame = CFrame.new(CENTER + Vector3.new(0, 16, -24))
seat.Material = Enum.Material.Marble
seat.Color = MARBLE2
seat.Parent = F
seat:GetPropertyChangedSignal("Occupant"):Connect(function()
    if seat.Occupant then
        for _, n in ipairs(npcList) do
            if n.model.Name == "守殿大将" then pcall(n.say) end
        end
    end
end)
local function decor08(F)
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.8763) * 112, 20, math.sin(3.8763) * 112)) * CFrame.Angles(0, -3.8763, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.1933) * 40, 2, math.sin(4.1933) * 40)) * CFrame.Angles(0, -4.1933, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.5103) * 49, 5, math.sin(4.5103) * 49)) * CFrame.Angles(0, -4.5103, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.8273) * 58, 8, math.sin(4.8273) * 58)) * CFrame.Angles(0, -4.8273, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.1443) * 67, 11, math.sin(5.1443) * 67)) * CFrame.Angles(0, -5.1443, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.4613) * 76, 14, math.sin(5.4613) * 76)) * CFrame.Angles(0, -5.4613, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.7783) * 85, 17, math.sin(5.7783) * 85)) * CFrame.Angles(0, -5.7783, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(6.0953) * 94, 20, math.sin(6.0953) * 94)) * CFrame.Angles(0, -6.0953, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.1291) * 103, 2, math.sin(0.1291) * 103)) * CFrame.Angles(0, -0.1291, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.4461) * 112, 5, math.sin(0.4461) * 112)) * CFrame.Angles(0, -0.4461, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.7631) * 40, 8, math.sin(0.7631) * 40)) * CFrame.Angles(0, -0.7631, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.0801) * 49, 11, math.sin(1.0801) * 49)) * CFrame.Angles(0, -1.0801, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.3971) * 58, 14, math.sin(1.3971) * 58)) * CFrame.Angles(0, -1.3971, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.7141) * 67, 17, math.sin(1.7141) * 67)) * CFrame.Angles(0, -1.7141, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.0311) * 76, 20, math.sin(2.0311) * 76)) * CFrame.Angles(0, -2.0311, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.3481) * 85, 2, math.sin(2.3481) * 85)) * CFrame.Angles(0, -2.3481, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.6651) * 94, 5, math.sin(2.6651) * 94)) * CFrame.Angles(0, -2.6651, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.9821) * 103, 8, math.sin(2.9821) * 103)) * CFrame.Angles(0, -2.9821, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.2991) * 112, 11, math.sin(3.2991) * 112)) * CFrame.Angles(0, -3.2991, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.6161) * 40, 14, math.sin(3.6161) * 40)) * CFrame.Angles(0, -3.6161, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.9331) * 49, 17, math.sin(3.9331) * 49)) * CFrame.Angles(0, -3.9331, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.2501) * 58, 20, math.sin(4.2501) * 58)) * CFrame.Angles(0, -4.2501, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.5671) * 67, 2, math.sin(4.5671) * 67)) * CFrame.Angles(0, -4.5671, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.8841) * 76, 5, math.sin(4.8841) * 76)) * CFrame.Angles(0, -4.8841, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.2011) * 85, 8, math.sin(5.2011) * 85)) * CFrame.Angles(0, -5.2011, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.5181) * 94, 11, math.sin(5.5181) * 94)) * CFrame.Angles(0, -5.5181, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.8351) * 103, 14, math.sin(5.8351) * 103)) * CFrame.Angles(0, -5.8351, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(6.1521) * 112, 17, math.sin(6.1521) * 112)) * CFrame.Angles(0, -6.1521, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.186) * 40, 20, math.sin(0.186) * 40)) * CFrame.Angles(0, -0.186, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.503) * 49, 2, math.sin(0.503) * 49)) * CFrame.Angles(0, -0.503, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.82) * 58, 5, math.sin(0.82) * 58)) * CFrame.Angles(0, -0.82, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.137) * 67, 8, math.sin(1.137) * 67)) * CFrame.Angles(0, -1.137, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.454) * 76, 11, math.sin(1.454) * 76)) * CFrame.Angles(0, -1.454, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.771) * 85, 14, math.sin(1.771) * 85)) * CFrame.Angles(0, -1.771, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.088) * 94, 17, math.sin(2.088) * 94)) * CFrame.Angles(0, -2.088, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.405) * 103, 20, math.sin(2.405) * 103)) * CFrame.Angles(0, -2.405, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.722) * 112, 2, math.sin(2.722) * 112)) * CFrame.Angles(0, -2.722, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.039) * 40, 5, math.sin(3.039) * 40)) * CFrame.Angles(0, -3.039, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.356) * 49, 8, math.sin(3.356) * 49)) * CFrame.Angles(0, -3.356, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.673) * 58, 11, math.sin(3.673) * 58)) * CFrame.Angles(0, -3.673, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.99) * 67, 14, math.sin(3.99) * 67)) * CFrame.Angles(0, -3.99, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.307) * 76, 17, math.sin(4.307) * 76)) * CFrame.Angles(0, -4.307, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.624) * 85, 20, math.sin(4.624) * 85)) * CFrame.Angles(0, -4.624, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.941) * 94, 2, math.sin(4.941) * 94)) * CFrame.Angles(0, -4.941, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.258) * 103, 5, math.sin(5.258) * 103)) * CFrame.Angles(0, -5.258, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.575) * 112, 8, math.sin(5.575) * 112)) * CFrame.Angles(0, -5.575, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.892) * 40, 11, math.sin(5.892) * 40)) * CFrame.Angles(0, -5.892, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(6.209) * 49, 14, math.sin(6.209) * 49)) * CFrame.Angles(0, -6.209, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.2428) * 58, 17, math.sin(0.2428) * 58)) * CFrame.Angles(0, -0.2428, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.5598) * 67, 20, math.sin(0.5598) * 67)) * CFrame.Angles(0, -0.5598, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.8768) * 76, 2, math.sin(0.8768) * 76)) * CFrame.Angles(0, -0.8768, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.1938) * 85, 5, math.sin(1.1938) * 85)) * CFrame.Angles(0, -1.1938, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.5108) * 94, 8, math.sin(1.5108) * 94)) * CFrame.Angles(0, -1.5108, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.8278) * 103, 11, math.sin(1.8278) * 103)) * CFrame.Angles(0, -1.8278, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.1448) * 112, 14, math.sin(2.1448) * 112)) * CFrame.Angles(0, -2.1448, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.4618) * 40, 17, math.sin(2.4618) * 40)) * CFrame.Angles(0, -2.4618, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.7788) * 49, 20, math.sin(2.7788) * 49)) * CFrame.Angles(0, -2.7788, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.0958) * 58, 2, math.sin(3.0958) * 58)) * CFrame.Angles(0, -3.0958, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.4128) * 67, 5, math.sin(3.4128) * 67)) * CFrame.Angles(0, -3.4128, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.7298) * 76, 8, math.sin(3.7298) * 76)) * CFrame.Angles(0, -3.7298, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.0468) * 85, 11, math.sin(4.0468) * 85)) * CFrame.Angles(0, -4.0468, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.3638) * 94, 14, math.sin(4.3638) * 94)) * CFrame.Angles(0, -4.3638, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.6808) * 103, 17, math.sin(4.6808) * 103)) * CFrame.Angles(0, -4.6808, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.9978) * 112, 20, math.sin(4.9978) * 112)) * CFrame.Angles(0, -4.9978, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.3148) * 40, 2, math.sin(5.3148) * 40)) * CFrame.Angles(0, -5.3148, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.6318) * 49, 5, math.sin(5.6318) * 49)) * CFrame.Angles(0, -5.6318, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.9488) * 58, 8, math.sin(5.9488) * 58)) * CFrame.Angles(0, -5.9488, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(6.2658) * 67, 11, math.sin(6.2658) * 67)) * CFrame.Angles(0, -6.2658, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.2996) * 76, 14, math.sin(0.2996) * 76)) * CFrame.Angles(0, -0.2996, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.6166) * 85, 17, math.sin(0.6166) * 85)) * CFrame.Angles(0, -0.6166, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.9336) * 94, 20, math.sin(0.9336) * 94)) * CFrame.Angles(0, -0.9336, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.2506) * 103, 2, math.sin(1.2506) * 103)) * CFrame.Angles(0, -1.2506, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.5676) * 112, 5, math.sin(1.5676) * 112)) * CFrame.Angles(0, -1.5676, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.8846) * 40, 8, math.sin(1.8846) * 40)) * CFrame.Angles(0, -1.8846, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.2016) * 49, 11, math.sin(2.2016) * 49)) * CFrame.Angles(0, -2.2016, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.5186) * 58, 14, math.sin(2.5186) * 58)) * CFrame.Angles(0, -2.5186, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.8356) * 67, 17, math.sin(2.8356) * 67)) * CFrame.Angles(0, -2.8356, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.1526) * 76, 20, math.sin(3.1526) * 76)) * CFrame.Angles(0, -3.1526, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.4696) * 85, 2, math.sin(3.4696) * 85)) * CFrame.Angles(0, -3.4696, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.7866) * 94, 5, math.sin(3.7866) * 94)) * CFrame.Angles(0, -3.7866, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.1036) * 103, 8, math.sin(4.1036) * 103)) * CFrame.Angles(0, -4.1036, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.4206) * 112, 11, math.sin(4.4206) * 112)) * CFrame.Angles(0, -4.4206, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.7376) * 40, 14, math.sin(4.7376) * 40)) * CFrame.Angles(0, -4.7376, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.0546) * 49, 17, math.sin(5.0546) * 49)) * CFrame.Angles(0, -5.0546, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.3716) * 58, 20, math.sin(5.3716) * 58)) * CFrame.Angles(0, -5.3716, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.6886) * 67, 2, math.sin(5.6886) * 67)) * CFrame.Angles(0, -5.6886, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(6.0056) * 76, 5, math.sin(6.0056) * 76)) * CFrame.Angles(0, -6.0056, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.0394) * 85, 8, math.sin(0.0394) * 85)) * CFrame.Angles(0, -0.0394, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.3564) * 94, 11, math.sin(0.3564) * 94)) * CFrame.Angles(0, -0.3564, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.6734) * 103, 14, math.sin(0.6734) * 103)) * CFrame.Angles(0, -0.6734, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.9904) * 112, 17, math.sin(0.9904) * 112)) * CFrame.Angles(0, -0.9904, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.3074) * 40, 20, math.sin(1.3074) * 40)) * CFrame.Angles(0, -1.3074, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.6244) * 49, 2, math.sin(1.6244) * 49)) * CFrame.Angles(0, -1.6244, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.9414) * 58, 5, math.sin(1.9414) * 58)) * CFrame.Angles(0, -1.9414, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.2584) * 67, 8, math.sin(2.2584) * 67)) * CFrame.Angles(0, -2.2584, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.5754) * 76, 11, math.sin(2.5754) * 76)) * CFrame.Angles(0, -2.5754, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.8924) * 85, 14, math.sin(2.8924) * 85)) * CFrame.Angles(0, -2.8924, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.2094) * 94, 17, math.sin(3.2094) * 94)) * CFrame.Angles(0, -3.2094, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.5264) * 103, 20, math.sin(3.5264) * 103)) * CFrame.Angles(0, -3.5264, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.8434) * 112, 2, math.sin(3.8434) * 112)) * CFrame.Angles(0, -3.8434, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.1604) * 40, 5, math.sin(4.1604) * 40)) * CFrame.Angles(0, -4.1604, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.4774) * 49, 8, math.sin(4.4774) * 49)) * CFrame.Angles(0, -4.4774, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.7944) * 58, 11, math.sin(4.7944) * 58)) * CFrame.Angles(0, -4.7944, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.1114) * 67, 14, math.sin(5.1114) * 67)) * CFrame.Angles(0, -5.1114, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.4284) * 76, 17, math.sin(5.4284) * 76)) * CFrame.Angles(0, -5.4284, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.7454) * 85, 20, math.sin(5.7454) * 85)) * CFrame.Angles(0, -5.7454, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(6.0624) * 94, 2, math.sin(6.0624) * 94)) * CFrame.Angles(0, -6.0624, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.0962) * 103, 5, math.sin(0.0962) * 103)) * CFrame.Angles(0, -0.0962, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.4132) * 112, 8, math.sin(0.4132) * 112)) * CFrame.Angles(0, -0.4132, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.7302) * 40, 11, math.sin(0.7302) * 40)) * CFrame.Angles(0, -0.7302, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.0472) * 49, 14, math.sin(1.0472) * 49)) * CFrame.Angles(0, -1.0472, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.3642) * 58, 17, math.sin(1.3642) * 58)) * CFrame.Angles(0, -1.3642, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.6812) * 67, 20, math.sin(1.6812) * 67)) * CFrame.Angles(0, -1.6812, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.9982) * 76, 2, math.sin(1.9982) * 76)) * CFrame.Angles(0, -1.9982, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.3152) * 85, 5, math.sin(2.3152) * 85)) * CFrame.Angles(0, -2.3152, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.6322) * 94, 8, math.sin(2.6322) * 94)) * CFrame.Angles(0, -2.6322, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.9492) * 103, 11, math.sin(2.9492) * 103)) * CFrame.Angles(0, -2.9492, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.2662) * 112, 14, math.sin(3.2662) * 112)) * CFrame.Angles(0, -3.2662, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.5832) * 40, 17, math.sin(3.5832) * 40)) * CFrame.Angles(0, -3.5832, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.9002) * 49, 20, math.sin(3.9002) * 49)) * CFrame.Angles(0, -3.9002, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.2172) * 58, 2, math.sin(4.2172) * 58)) * CFrame.Angles(0, -4.2172, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.5342) * 67, 5, math.sin(4.5342) * 67)) * CFrame.Angles(0, -4.5342, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.8512) * 76, 8, math.sin(4.8512) * 76)) * CFrame.Angles(0, -4.8512, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.1682) * 85, 11, math.sin(5.1682) * 85)) * CFrame.Angles(0, -5.1682, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.4852) * 94, 14, math.sin(5.4852) * 94)) * CFrame.Angles(0, -5.4852, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.8022) * 103, 17, math.sin(5.8022) * 103)) * CFrame.Angles(0, -5.8022, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(6.1192) * 112, 20, math.sin(6.1192) * 112)) * CFrame.Angles(0, -6.1192, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.153) * 40, 2, math.sin(0.153) * 40)) * CFrame.Angles(0, -0.153, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.47) * 49, 5, math.sin(0.47) * 49)) * CFrame.Angles(0, -0.47, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.787) * 58, 8, math.sin(0.787) * 58)) * CFrame.Angles(0, -0.787, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.104) * 67, 11, math.sin(1.104) * 67)) * CFrame.Angles(0, -1.104, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.421) * 76, 14, math.sin(1.421) * 76)) * CFrame.Angles(0, -1.421, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.738) * 85, 17, math.sin(1.738) * 85)) * CFrame.Angles(0, -1.738, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.055) * 94, 20, math.sin(2.055) * 94)) * CFrame.Angles(0, -2.055, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.372) * 103, 2, math.sin(2.372) * 103)) * CFrame.Angles(0, -2.372, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.689) * 112, 5, math.sin(2.689) * 112)) * CFrame.Angles(0, -2.689, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.006) * 40, 8, math.sin(3.006) * 40)) * CFrame.Angles(0, -3.006, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.323) * 49, 11, math.sin(3.323) * 49)) * CFrame.Angles(0, -3.323, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.64) * 58, 14, math.sin(3.64) * 58)) * CFrame.Angles(0, -3.64, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.957) * 67, 17, math.sin(3.957) * 67)) * CFrame.Angles(0, -3.957, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.274) * 76, 20, math.sin(4.274) * 76)) * CFrame.Angles(0, -4.274, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.591) * 85, 2, math.sin(4.591) * 85)) * CFrame.Angles(0, -4.591, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.908) * 94, 5, math.sin(4.908) * 94)) * CFrame.Angles(0, -4.908, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.225) * 103, 8, math.sin(5.225) * 103)) * CFrame.Angles(0, -5.225, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.542) * 112, 11, math.sin(5.542) * 112)) * CFrame.Angles(0, -5.542, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.859) * 40, 14, math.sin(5.859) * 40)) * CFrame.Angles(0, -5.859, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(6.176) * 49, 17, math.sin(6.176) * 49)) * CFrame.Angles(0, -6.176, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.2098) * 58, 20, math.sin(0.2098) * 58)) * CFrame.Angles(0, -0.2098, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.5268) * 67, 2, math.sin(0.5268) * 67)) * CFrame.Angles(0, -0.5268, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.8438) * 76, 5, math.sin(0.8438) * 76)) * CFrame.Angles(0, -0.8438, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.1608) * 85, 8, math.sin(1.1608) * 85)) * CFrame.Angles(0, -1.1608, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.4778) * 94, 11, math.sin(1.4778) * 94)) * CFrame.Angles(0, -1.4778, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.7948) * 103, 14, math.sin(1.7948) * 103)) * CFrame.Angles(0, -1.7948, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.1118) * 112, 17, math.sin(2.1118) * 112)) * CFrame.Angles(0, -2.1118, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.4288) * 40, 20, math.sin(2.4288) * 40)) * CFrame.Angles(0, -2.4288, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.7458) * 49, 2, math.sin(2.7458) * 49)) * CFrame.Angles(0, -2.7458, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.0628) * 58, 5, math.sin(3.0628) * 58)) * CFrame.Angles(0, -3.0628, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.3798) * 67, 8, math.sin(3.3798) * 67)) * CFrame.Angles(0, -3.3798, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.6968) * 76, 11, math.sin(3.6968) * 76)) * CFrame.Angles(0, -3.6968, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.0138) * 85, 14, math.sin(4.0138) * 85)) * CFrame.Angles(0, -4.0138, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.3308) * 94, 17, math.sin(4.3308) * 94)) * CFrame.Angles(0, -4.3308, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.6478) * 103, 20, math.sin(4.6478) * 103)) * CFrame.Angles(0, -4.6478, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.9648) * 112, 2, math.sin(4.9648) * 112)) * CFrame.Angles(0, -4.9648, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.2818) * 40, 5, math.sin(5.2818) * 40)) * CFrame.Angles(0, -5.2818, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.5988) * 49, 8, math.sin(5.5988) * 49)) * CFrame.Angles(0, -5.5988, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.9158) * 58, 11, math.sin(5.9158) * 58)) * CFrame.Angles(0, -5.9158, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(6.2328) * 67, 14, math.sin(6.2328) * 67)) * CFrame.Angles(0, -6.2328, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.2667) * 76, 17, math.sin(0.2667) * 76)) * CFrame.Angles(0, -0.2667, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.5837) * 85, 20, math.sin(0.5837) * 85)) * CFrame.Angles(0, -0.5837, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.9007) * 94, 2, math.sin(0.9007) * 94)) * CFrame.Angles(0, -0.9007, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.2177) * 103, 5, math.sin(1.2177) * 103)) * CFrame.Angles(0, -1.2177, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.5347) * 112, 8, math.sin(1.5347) * 112)) * CFrame.Angles(0, -1.5347, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.8517) * 40, 11, math.sin(1.8517) * 40)) * CFrame.Angles(0, -1.8517, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.1687) * 49, 14, math.sin(2.1687) * 49)) * CFrame.Angles(0, -2.1687, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.4857) * 58, 17, math.sin(2.4857) * 58)) * CFrame.Angles(0, -2.4857, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.8027) * 67, 20, math.sin(2.8027) * 67)) * CFrame.Angles(0, -2.8027, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
end
table.insert(DECOR_FNS, decor08)
-- >>>>>>>>>> 第 08 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 09 段开始 <<<<<<<<<<
-- S O N I C | 作者: 李佳 (yuh5710t) | 天空神殿
-- 第 09 段: 专属传送入场动画 + 专属撤离收图动画 | 原生 Instance.new / 无外链 / 无第三方库
-- 传送入场动画: 本图专属, 与其余四张不重样
local function travelSky(hrp, F)
    local rail = Instance.new("Folder")
    rail.Name = "Rail"
    rail.Parent = F
    for i = 0, 15 do
        local z = VIEW_POS.Z - i * ((VIEW_POS.Z - LAND_POS.Z) / 15)
        local seg = place(rail, { Size = Vector3.new(12, 1, 9), CFrame = CFrame.new(CENTER.X, CENTER.Y - 2 + math.sin(i * 0.4) * 2, z) * CFrame.Angles(math.rad(18), 0, 0), Material = Enum.Material.Glass, Color = GLASS, Transparency = 0.8 })
        seg.CFrame = seg.CFrame + Vector3.new(0, 60 - i * 2, 0)
        tweenTo(seg, { CFrame = seg.CFrame - Vector3.new(0, 60 - i * 2, 0), Transparency = 0.28 }, 0.7, Enum.EasingStyle.Back)
        task.wait(0.045)
    end
    task.wait(0.8)
    for i = 1, 8 do
        local t = i / 8
        local z = VIEW_POS.Z + (LAND_POS.Z - VIEW_POS.Z) * t
        tweenTo(hrp, { CFrame = CFrame.new(Vector3.new(CENTER.X, CENTER.Y + 6 - 6 * t, z), CENTER) }, 0.16, Enum.EasingStyle.Linear)
        task.wait(0.17)
    end
    tweenTo(hrp, { CFrame = CFrame.new(LAND_POS, CENTER) }, 0.4, Enum.EasingStyle.Bounce)
    task.wait(0.45)
    for _, c in ipairs(rail:GetChildren()) do
        if c:IsA("BasePart") then tweenTo(c, { Transparency = 1 }, 0.5) end
    end
    task.wait(0.55)
    pcall(function() rail:Destroy() end)
end

-- 撤离 / 收地图动画: 本图专属, 与启动、返回都不重样
local function evacSky(F)
    local parts = grabParts(F, 90)
    for i, d in ipairs(parts) do
        tweenTo(d.part, { CFrame = CFrame.new(CENTER) * CFrame.Angles(0, math.rad(i * 7), 0) + Vector3.new(0, 18 + i * 0.3, 0) }, 0.6, Enum.EasingStyle.Quad)
        task.wait(0.008)
    end
    task.wait(0.65)
    for i, d in ipairs(parts) do
        local a = math.rad(i * 13.7)
        tweenTo(d.part, { CFrame = d.target + Vector3.new(math.cos(a) * 220, 160 + math.sin(a) * 90, math.sin(a) * 220), Transparency = 1 }, 1.1)
        task.wait(0.006)
    end
    task.wait(1.2)
end
local function decor09(F)
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.4339) * 40, 17, math.sin(0.4339) * 40)) * CFrame.Angles(0, -0.4339, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.7509) * 49, 20, math.sin(0.7509) * 49)) * CFrame.Angles(0, -0.7509, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.0679) * 58, 2, math.sin(1.0679) * 58)) * CFrame.Angles(0, -1.0679, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.3849) * 67, 5, math.sin(1.3849) * 67)) * CFrame.Angles(0, -1.3849, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.7019) * 76, 8, math.sin(1.7019) * 76)) * CFrame.Angles(0, -1.7019, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.0189) * 85, 11, math.sin(2.0189) * 85)) * CFrame.Angles(0, -2.0189, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.3359) * 94, 14, math.sin(2.3359) * 94)) * CFrame.Angles(0, -2.3359, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.6529) * 103, 17, math.sin(2.6529) * 103)) * CFrame.Angles(0, -2.6529, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.9699) * 112, 20, math.sin(2.9699) * 112)) * CFrame.Angles(0, -2.9699, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.2869) * 40, 2, math.sin(3.2869) * 40)) * CFrame.Angles(0, -3.2869, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.6039) * 49, 5, math.sin(3.6039) * 49)) * CFrame.Angles(0, -3.6039, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.9209) * 58, 8, math.sin(3.9209) * 58)) * CFrame.Angles(0, -3.9209, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.2379) * 67, 11, math.sin(4.2379) * 67)) * CFrame.Angles(0, -4.2379, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.5549) * 76, 14, math.sin(4.5549) * 76)) * CFrame.Angles(0, -4.5549, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.8719) * 85, 17, math.sin(4.8719) * 85)) * CFrame.Angles(0, -4.8719, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.1889) * 94, 20, math.sin(5.1889) * 94)) * CFrame.Angles(0, -5.1889, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.5059) * 103, 2, math.sin(5.5059) * 103)) * CFrame.Angles(0, -5.5059, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.8229) * 112, 5, math.sin(5.8229) * 112)) * CFrame.Angles(0, -5.8229, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(6.1399) * 40, 8, math.sin(6.1399) * 40)) * CFrame.Angles(0, -6.1399, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.1737) * 49, 11, math.sin(0.1737) * 49)) * CFrame.Angles(0, -0.1737, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.4907) * 58, 14, math.sin(0.4907) * 58)) * CFrame.Angles(0, -0.4907, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.8077) * 67, 17, math.sin(0.8077) * 67)) * CFrame.Angles(0, -0.8077, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.1247) * 76, 20, math.sin(1.1247) * 76)) * CFrame.Angles(0, -1.1247, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.4417) * 85, 2, math.sin(1.4417) * 85)) * CFrame.Angles(0, -1.4417, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.7587) * 94, 5, math.sin(1.7587) * 94)) * CFrame.Angles(0, -1.7587, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.0757) * 103, 8, math.sin(2.0757) * 103)) * CFrame.Angles(0, -2.0757, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.3927) * 112, 11, math.sin(2.3927) * 112)) * CFrame.Angles(0, -2.3927, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.7097) * 40, 14, math.sin(2.7097) * 40)) * CFrame.Angles(0, -2.7097, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.0267) * 49, 17, math.sin(3.0267) * 49)) * CFrame.Angles(0, -3.0267, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.3437) * 58, 20, math.sin(3.3437) * 58)) * CFrame.Angles(0, -3.3437, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.6607) * 67, 2, math.sin(3.6607) * 67)) * CFrame.Angles(0, -3.6607, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.9777) * 76, 5, math.sin(3.9777) * 76)) * CFrame.Angles(0, -3.9777, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.2947) * 85, 8, math.sin(4.2947) * 85)) * CFrame.Angles(0, -4.2947, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.6117) * 94, 11, math.sin(4.6117) * 94)) * CFrame.Angles(0, -4.6117, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.9287) * 103, 14, math.sin(4.9287) * 103)) * CFrame.Angles(0, -4.9287, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.2457) * 112, 17, math.sin(5.2457) * 112)) * CFrame.Angles(0, -5.2457, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.5627) * 40, 20, math.sin(5.5627) * 40)) * CFrame.Angles(0, -5.5627, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.8797) * 49, 2, math.sin(5.8797) * 49)) * CFrame.Angles(0, -5.8797, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(6.1967) * 58, 5, math.sin(6.1967) * 58)) * CFrame.Angles(0, -6.1967, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.2305) * 67, 8, math.sin(0.2305) * 67)) * CFrame.Angles(0, -0.2305, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.5475) * 76, 11, math.sin(0.5475) * 76)) * CFrame.Angles(0, -0.5475, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.8645) * 85, 14, math.sin(0.8645) * 85)) * CFrame.Angles(0, -0.8645, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.1815) * 94, 17, math.sin(1.1815) * 94)) * CFrame.Angles(0, -1.1815, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.4985) * 103, 20, math.sin(1.4985) * 103)) * CFrame.Angles(0, -1.4985, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.8155) * 112, 2, math.sin(1.8155) * 112)) * CFrame.Angles(0, -1.8155, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.1325) * 40, 5, math.sin(2.1325) * 40)) * CFrame.Angles(0, -2.1325, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.4495) * 49, 8, math.sin(2.4495) * 49)) * CFrame.Angles(0, -2.4495, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.7665) * 58, 11, math.sin(2.7665) * 58)) * CFrame.Angles(0, -2.7665, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.0835) * 67, 14, math.sin(3.0835) * 67)) * CFrame.Angles(0, -3.0835, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.4005) * 76, 17, math.sin(3.4005) * 76)) * CFrame.Angles(0, -3.4005, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.7175) * 85, 20, math.sin(3.7175) * 85)) * CFrame.Angles(0, -3.7175, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.0345) * 94, 2, math.sin(4.0345) * 94)) * CFrame.Angles(0, -4.0345, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.3515) * 103, 5, math.sin(4.3515) * 103)) * CFrame.Angles(0, -4.3515, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.6685) * 112, 8, math.sin(4.6685) * 112)) * CFrame.Angles(0, -4.6685, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.9855) * 40, 11, math.sin(4.9855) * 40)) * CFrame.Angles(0, -4.9855, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.3025) * 49, 14, math.sin(5.3025) * 49)) * CFrame.Angles(0, -5.3025, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.6195) * 58, 17, math.sin(5.6195) * 58)) * CFrame.Angles(0, -5.6195, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.9365) * 67, 20, math.sin(5.9365) * 67)) * CFrame.Angles(0, -5.9365, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(6.2535) * 76, 2, math.sin(6.2535) * 76)) * CFrame.Angles(0, -6.2535, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.2873) * 85, 5, math.sin(0.2873) * 85)) * CFrame.Angles(0, -0.2873, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.6043) * 94, 8, math.sin(0.6043) * 94)) * CFrame.Angles(0, -0.6043, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.9213) * 103, 11, math.sin(0.9213) * 103)) * CFrame.Angles(0, -0.9213, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.2383) * 112, 14, math.sin(1.2383) * 112)) * CFrame.Angles(0, -1.2383, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.5553) * 40, 17, math.sin(1.5553) * 40)) * CFrame.Angles(0, -1.5553, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.8723) * 49, 20, math.sin(1.8723) * 49)) * CFrame.Angles(0, -1.8723, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.1893) * 58, 2, math.sin(2.1893) * 58)) * CFrame.Angles(0, -2.1893, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.5063) * 67, 5, math.sin(2.5063) * 67)) * CFrame.Angles(0, -2.5063, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.8233) * 76, 8, math.sin(2.8233) * 76)) * CFrame.Angles(0, -2.8233, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.1403) * 85, 11, math.sin(3.1403) * 85)) * CFrame.Angles(0, -3.1403, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.4573) * 94, 14, math.sin(3.4573) * 94)) * CFrame.Angles(0, -3.4573, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.7743) * 103, 17, math.sin(3.7743) * 103)) * CFrame.Angles(0, -3.7743, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.0913) * 112, 20, math.sin(4.0913) * 112)) * CFrame.Angles(0, -4.0913, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.4083) * 40, 2, math.sin(4.4083) * 40)) * CFrame.Angles(0, -4.4083, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.7253) * 49, 5, math.sin(4.7253) * 49)) * CFrame.Angles(0, -4.7253, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.0423) * 58, 8, math.sin(5.0423) * 58)) * CFrame.Angles(0, -5.0423, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.3593) * 67, 11, math.sin(5.3593) * 67)) * CFrame.Angles(0, -5.3593, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.6763) * 76, 14, math.sin(5.6763) * 76)) * CFrame.Angles(0, -5.6763, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.9933) * 85, 17, math.sin(5.9933) * 85)) * CFrame.Angles(0, -5.9933, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.0271) * 94, 20, math.sin(0.0271) * 94)) * CFrame.Angles(0, -0.0271, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.3441) * 103, 2, math.sin(0.3441) * 103)) * CFrame.Angles(0, -0.3441, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.6611) * 112, 5, math.sin(0.6611) * 112)) * CFrame.Angles(0, -0.6611, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.9781) * 40, 8, math.sin(0.9781) * 40)) * CFrame.Angles(0, -0.9781, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.2951) * 49, 11, math.sin(1.2951) * 49)) * CFrame.Angles(0, -1.2951, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.6121) * 58, 14, math.sin(1.6121) * 58)) * CFrame.Angles(0, -1.6121, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.9291) * 67, 17, math.sin(1.9291) * 67)) * CFrame.Angles(0, -1.9291, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.2461) * 76, 20, math.sin(2.2461) * 76)) * CFrame.Angles(0, -2.2461, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.5631) * 85, 2, math.sin(2.5631) * 85)) * CFrame.Angles(0, -2.5631, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.8801) * 94, 5, math.sin(2.8801) * 94)) * CFrame.Angles(0, -2.8801, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.1971) * 103, 8, math.sin(3.1971) * 103)) * CFrame.Angles(0, -3.1971, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.5141) * 112, 11, math.sin(3.5141) * 112)) * CFrame.Angles(0, -3.5141, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.8311) * 40, 14, math.sin(3.8311) * 40)) * CFrame.Angles(0, -3.8311, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.1481) * 49, 17, math.sin(4.1481) * 49)) * CFrame.Angles(0, -4.1481, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.4651) * 58, 20, math.sin(4.4651) * 58)) * CFrame.Angles(0, -4.4651, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.7821) * 67, 2, math.sin(4.7821) * 67)) * CFrame.Angles(0, -4.7821, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.0991) * 76, 5, math.sin(5.0991) * 76)) * CFrame.Angles(0, -5.0991, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.4161) * 85, 8, math.sin(5.4161) * 85)) * CFrame.Angles(0, -5.4161, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.7331) * 94, 11, math.sin(5.7331) * 94)) * CFrame.Angles(0, -5.7331, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(6.0501) * 103, 14, math.sin(6.0501) * 103)) * CFrame.Angles(0, -6.0501, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.0839) * 112, 17, math.sin(0.0839) * 112)) * CFrame.Angles(0, -0.0839, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.4009) * 40, 20, math.sin(0.4009) * 40)) * CFrame.Angles(0, -0.4009, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.7179) * 49, 2, math.sin(0.7179) * 49)) * CFrame.Angles(0, -0.7179, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.0349) * 58, 5, math.sin(1.0349) * 58)) * CFrame.Angles(0, -1.0349, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.3519) * 67, 8, math.sin(1.3519) * 67)) * CFrame.Angles(0, -1.3519, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.6689) * 76, 11, math.sin(1.6689) * 76)) * CFrame.Angles(0, -1.6689, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.9859) * 85, 14, math.sin(1.9859) * 85)) * CFrame.Angles(0, -1.9859, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.3029) * 94, 17, math.sin(2.3029) * 94)) * CFrame.Angles(0, -2.3029, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.6199) * 103, 20, math.sin(2.6199) * 103)) * CFrame.Angles(0, -2.6199, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.9369) * 112, 2, math.sin(2.9369) * 112)) * CFrame.Angles(0, -2.9369, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.2539) * 40, 5, math.sin(3.2539) * 40)) * CFrame.Angles(0, -3.2539, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.5709) * 49, 8, math.sin(3.5709) * 49)) * CFrame.Angles(0, -3.5709, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.8879) * 58, 11, math.sin(3.8879) * 58)) * CFrame.Angles(0, -3.8879, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.2049) * 67, 14, math.sin(4.2049) * 67)) * CFrame.Angles(0, -4.2049, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.5219) * 76, 17, math.sin(4.5219) * 76)) * CFrame.Angles(0, -4.5219, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.8389) * 85, 20, math.sin(4.8389) * 85)) * CFrame.Angles(0, -4.8389, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.1559) * 94, 2, math.sin(5.1559) * 94)) * CFrame.Angles(0, -5.1559, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.4729) * 103, 5, math.sin(5.4729) * 103)) * CFrame.Angles(0, -5.4729, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.7899) * 112, 8, math.sin(5.7899) * 112)) * CFrame.Angles(0, -5.7899, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(6.1069) * 40, 11, math.sin(6.1069) * 40)) * CFrame.Angles(0, -6.1069, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.1408) * 49, 14, math.sin(0.1408) * 49)) * CFrame.Angles(0, -0.1408, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.4578) * 58, 17, math.sin(0.4578) * 58)) * CFrame.Angles(0, -0.4578, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.7748) * 67, 20, math.sin(0.7748) * 67)) * CFrame.Angles(0, -0.7748, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.0918) * 76, 2, math.sin(1.0918) * 76)) * CFrame.Angles(0, -1.0918, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.4088) * 85, 5, math.sin(1.4088) * 85)) * CFrame.Angles(0, -1.4088, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.7258) * 94, 8, math.sin(1.7258) * 94)) * CFrame.Angles(0, -1.7258, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.0428) * 103, 11, math.sin(2.0428) * 103)) * CFrame.Angles(0, -2.0428, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.3598) * 112, 14, math.sin(2.3598) * 112)) * CFrame.Angles(0, -2.3598, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.6768) * 40, 17, math.sin(2.6768) * 40)) * CFrame.Angles(0, -2.6768, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.9938) * 49, 20, math.sin(2.9938) * 49)) * CFrame.Angles(0, -2.9938, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.3108) * 58, 2, math.sin(3.3108) * 58)) * CFrame.Angles(0, -3.3108, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.6278) * 67, 5, math.sin(3.6278) * 67)) * CFrame.Angles(0, -3.6278, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.9448) * 76, 8, math.sin(3.9448) * 76)) * CFrame.Angles(0, -3.9448, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.2618) * 85, 11, math.sin(4.2618) * 85)) * CFrame.Angles(0, -4.2618, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.5788) * 94, 14, math.sin(4.5788) * 94)) * CFrame.Angles(0, -4.5788, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.8958) * 103, 17, math.sin(4.8958) * 103)) * CFrame.Angles(0, -4.8958, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.2128) * 112, 20, math.sin(5.2128) * 112)) * CFrame.Angles(0, -5.2128, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.5298) * 40, 2, math.sin(5.5298) * 40)) * CFrame.Angles(0, -5.5298, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.8468) * 49, 5, math.sin(5.8468) * 49)) * CFrame.Angles(0, -5.8468, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(6.1638) * 58, 8, math.sin(6.1638) * 58)) * CFrame.Angles(0, -6.1638, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.1976) * 67, 11, math.sin(0.1976) * 67)) * CFrame.Angles(0, -0.1976, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.5146) * 76, 14, math.sin(0.5146) * 76)) * CFrame.Angles(0, -0.5146, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.8316) * 85, 17, math.sin(0.8316) * 85)) * CFrame.Angles(0, -0.8316, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.1486) * 94, 20, math.sin(1.1486) * 94)) * CFrame.Angles(0, -1.1486, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.4656) * 103, 2, math.sin(1.4656) * 103)) * CFrame.Angles(0, -1.4656, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.7826) * 112, 5, math.sin(1.7826) * 112)) * CFrame.Angles(0, -1.7826, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.0996) * 40, 8, math.sin(2.0996) * 40)) * CFrame.Angles(0, -2.0996, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.4166) * 49, 11, math.sin(2.4166) * 49)) * CFrame.Angles(0, -2.4166, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.7336) * 58, 14, math.sin(2.7336) * 58)) * CFrame.Angles(0, -2.7336, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.0506) * 67, 17, math.sin(3.0506) * 67)) * CFrame.Angles(0, -3.0506, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.3676) * 76, 20, math.sin(3.3676) * 76)) * CFrame.Angles(0, -3.3676, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
end
table.insert(DECOR_FNS, decor09)
-- >>>>>>>>>> 第 09 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 10 段开始 <<<<<<<<<<
-- S O N I C | 作者: 李佳 (yuh5710t) | 天空神殿
-- 第 10 段: 主流程, 状态机, 兜底绑定 | 原生 Instance.new / 无外链 / 无第三方库
-- 主流程: 赋值前向声明, 统一调用装饰函数, 状态机收尾
local function buildScene()
    local F = Instance.new("Folder")
    F.Name = "SonicScene_sky"
    F.Parent = workspace
    sceneFolder = F
    for _, fn in ipairs(DECOR_FNS) do
        pcall(fn, F)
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
    ball.Text = "看"
    local F = buildScene()
    startAmbient()
    pcall(function() introSky(F) end)
    pcall(function() travelSky(hrp, F) end)
    freezeChar(false)
    inside = true
    ball.Text = "回"
    busy = false
end

collapseScene = function()
    if not sceneFolder then return end
    ambientRunning = false
    local F = sceneFolder
    pcall(function() evacSky(F) end)
    local ok = pcall(function() sceneFolder:Destroy() end)
    if not ok then sceneFolder = nil end
    sceneFolder = nil
    ambientRunning = false
    npcList = {}
end

goBack = function()
    if busy then return end
    busy = true
    ball.Text = "收"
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

-- 兜底再绑一次, 防止执行器只跑到尾段时前面信号没连上
bind(ball, "MouseButton1Click", onBall)
bind(ball, "TouchTap", onBall)
bind(ball, "Activated", onBall)
bind(goBtn, "MouseButton1Click", onGo)
bind(goBtn, "TouchTap", onGo)
bind(goBtn, "Activated", onGo)
bind(backBtn, "MouseButton1Click", onBack)
bind(backBtn, "TouchTap", onBack)
bind(backBtn, "Activated", onBack)
local function decor10(F)
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.2746) * 49, 14, math.sin(3.2746) * 49)) * CFrame.Angles(0, -3.2746, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.5916) * 58, 17, math.sin(3.5916) * 58)) * CFrame.Angles(0, -3.5916, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.9086) * 67, 20, math.sin(3.9086) * 67)) * CFrame.Angles(0, -3.9086, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.2256) * 76, 2, math.sin(4.2256) * 76)) * CFrame.Angles(0, -4.2256, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.5426) * 85, 5, math.sin(4.5426) * 85)) * CFrame.Angles(0, -4.5426, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.8596) * 94, 8, math.sin(4.8596) * 94)) * CFrame.Angles(0, -4.8596, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.1766) * 103, 11, math.sin(5.1766) * 103)) * CFrame.Angles(0, -5.1766, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.4936) * 112, 14, math.sin(5.4936) * 112)) * CFrame.Angles(0, -5.4936, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.8106) * 40, 17, math.sin(5.8106) * 40)) * CFrame.Angles(0, -5.8106, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(6.1276) * 49, 20, math.sin(6.1276) * 49)) * CFrame.Angles(0, -6.1276, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.1614) * 58, 2, math.sin(0.1614) * 58)) * CFrame.Angles(0, -0.1614, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.4784) * 67, 5, math.sin(0.4784) * 67)) * CFrame.Angles(0, -0.4784, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.7954) * 76, 8, math.sin(0.7954) * 76)) * CFrame.Angles(0, -0.7954, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.1124) * 85, 11, math.sin(1.1124) * 85)) * CFrame.Angles(0, -1.1124, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.4294) * 94, 14, math.sin(1.4294) * 94)) * CFrame.Angles(0, -1.4294, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.7464) * 103, 17, math.sin(1.7464) * 103)) * CFrame.Angles(0, -1.7464, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.0634) * 112, 20, math.sin(2.0634) * 112)) * CFrame.Angles(0, -2.0634, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.3804) * 40, 2, math.sin(2.3804) * 40)) * CFrame.Angles(0, -2.3804, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.6974) * 49, 5, math.sin(2.6974) * 49)) * CFrame.Angles(0, -2.6974, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.0144) * 58, 8, math.sin(3.0144) * 58)) * CFrame.Angles(0, -3.0144, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.3314) * 67, 11, math.sin(3.3314) * 67)) * CFrame.Angles(0, -3.3314, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.6484) * 76, 14, math.sin(3.6484) * 76)) * CFrame.Angles(0, -3.6484, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.9654) * 85, 17, math.sin(3.9654) * 85)) * CFrame.Angles(0, -3.9654, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.2824) * 94, 20, math.sin(4.2824) * 94)) * CFrame.Angles(0, -4.2824, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.5994) * 103, 2, math.sin(4.5994) * 103)) * CFrame.Angles(0, -4.5994, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.9164) * 112, 5, math.sin(4.9164) * 112)) * CFrame.Angles(0, -4.9164, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.2334) * 40, 8, math.sin(5.2334) * 40)) * CFrame.Angles(0, -5.2334, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.5504) * 49, 11, math.sin(5.5504) * 49)) * CFrame.Angles(0, -5.5504, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.8674) * 58, 14, math.sin(5.8674) * 58)) * CFrame.Angles(0, -5.8674, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(6.1844) * 67, 17, math.sin(6.1844) * 67)) * CFrame.Angles(0, -6.1844, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.2182) * 76, 20, math.sin(0.2182) * 76)) * CFrame.Angles(0, -0.2182, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.5352) * 85, 2, math.sin(0.5352) * 85)) * CFrame.Angles(0, -0.5352, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.8522) * 94, 5, math.sin(0.8522) * 94)) * CFrame.Angles(0, -0.8522, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.1692) * 103, 8, math.sin(1.1692) * 103)) * CFrame.Angles(0, -1.1692, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.4862) * 112, 11, math.sin(1.4862) * 112)) * CFrame.Angles(0, -1.4862, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.8032) * 40, 14, math.sin(1.8032) * 40)) * CFrame.Angles(0, -1.8032, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.1202) * 49, 17, math.sin(2.1202) * 49)) * CFrame.Angles(0, -2.1202, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.4372) * 58, 20, math.sin(2.4372) * 58)) * CFrame.Angles(0, -2.4372, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.7542) * 67, 2, math.sin(2.7542) * 67)) * CFrame.Angles(0, -2.7542, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.0712) * 76, 5, math.sin(3.0712) * 76)) * CFrame.Angles(0, -3.0712, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.3882) * 85, 8, math.sin(3.3882) * 85)) * CFrame.Angles(0, -3.3882, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.7052) * 94, 11, math.sin(3.7052) * 94)) * CFrame.Angles(0, -3.7052, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.0222) * 103, 14, math.sin(4.0222) * 103)) * CFrame.Angles(0, -4.0222, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.3392) * 112, 17, math.sin(4.3392) * 112)) * CFrame.Angles(0, -4.3392, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.6562) * 40, 20, math.sin(4.6562) * 40)) * CFrame.Angles(0, -4.6562, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.9732) * 49, 2, math.sin(4.9732) * 49)) * CFrame.Angles(0, -4.9732, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.2902) * 58, 5, math.sin(5.2902) * 58)) * CFrame.Angles(0, -5.2902, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.6072) * 67, 8, math.sin(5.6072) * 67)) * CFrame.Angles(0, -5.6072, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.9242) * 76, 11, math.sin(5.9242) * 76)) * CFrame.Angles(0, -5.9242, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(6.2412) * 85, 14, math.sin(6.2412) * 85)) * CFrame.Angles(0, -6.2412, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.275) * 94, 17, math.sin(0.275) * 94)) * CFrame.Angles(0, -0.275, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.592) * 103, 20, math.sin(0.592) * 103)) * CFrame.Angles(0, -0.592, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.909) * 112, 2, math.sin(0.909) * 112)) * CFrame.Angles(0, -0.909, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.226) * 40, 5, math.sin(1.226) * 40)) * CFrame.Angles(0, -1.226, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.543) * 49, 8, math.sin(1.543) * 49)) * CFrame.Angles(0, -1.543, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.86) * 58, 11, math.sin(1.86) * 58)) * CFrame.Angles(0, -1.86, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.177) * 67, 14, math.sin(2.177) * 67)) * CFrame.Angles(0, -2.177, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.494) * 76, 17, math.sin(2.494) * 76)) * CFrame.Angles(0, -2.494, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.811) * 85, 20, math.sin(2.811) * 85)) * CFrame.Angles(0, -2.811, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.128) * 94, 2, math.sin(3.128) * 94)) * CFrame.Angles(0, -3.128, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.445) * 103, 5, math.sin(3.445) * 103)) * CFrame.Angles(0, -3.445, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.762) * 112, 8, math.sin(3.762) * 112)) * CFrame.Angles(0, -3.762, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.079) * 40, 11, math.sin(4.079) * 40)) * CFrame.Angles(0, -4.079, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.396) * 49, 14, math.sin(4.396) * 49)) * CFrame.Angles(0, -4.396, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.713) * 58, 17, math.sin(4.713) * 58)) * CFrame.Angles(0, -4.713, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.03) * 67, 20, math.sin(5.03) * 67)) * CFrame.Angles(0, -5.03, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.347) * 76, 2, math.sin(5.347) * 76)) * CFrame.Angles(0, -5.347, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.664) * 85, 5, math.sin(5.664) * 85)) * CFrame.Angles(0, -5.664, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.981) * 94, 8, math.sin(5.981) * 94)) * CFrame.Angles(0, -5.981, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.0149) * 103, 11, math.sin(0.0149) * 103)) * CFrame.Angles(0, -0.0149, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.3319) * 112, 14, math.sin(0.3319) * 112)) * CFrame.Angles(0, -0.3319, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.6489) * 40, 17, math.sin(0.6489) * 40)) * CFrame.Angles(0, -0.6489, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.9659) * 49, 20, math.sin(0.9659) * 49)) * CFrame.Angles(0, -0.9659, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.2829) * 58, 2, math.sin(1.2829) * 58)) * CFrame.Angles(0, -1.2829, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.5999) * 67, 5, math.sin(1.5999) * 67)) * CFrame.Angles(0, -1.5999, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.9169) * 76, 8, math.sin(1.9169) * 76)) * CFrame.Angles(0, -1.9169, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.2339) * 85, 11, math.sin(2.2339) * 85)) * CFrame.Angles(0, -2.2339, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.5509) * 94, 14, math.sin(2.5509) * 94)) * CFrame.Angles(0, -2.5509, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.8679) * 103, 17, math.sin(2.8679) * 103)) * CFrame.Angles(0, -2.8679, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.1849) * 112, 20, math.sin(3.1849) * 112)) * CFrame.Angles(0, -3.1849, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.5019) * 40, 2, math.sin(3.5019) * 40)) * CFrame.Angles(0, -3.5019, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.8189) * 49, 5, math.sin(3.8189) * 49)) * CFrame.Angles(0, -3.8189, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.1359) * 58, 8, math.sin(4.1359) * 58)) * CFrame.Angles(0, -4.1359, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.4529) * 67, 11, math.sin(4.4529) * 67)) * CFrame.Angles(0, -4.4529, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.7699) * 76, 14, math.sin(4.7699) * 76)) * CFrame.Angles(0, -4.7699, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.0869) * 85, 17, math.sin(5.0869) * 85)) * CFrame.Angles(0, -5.0869, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.4039) * 94, 20, math.sin(5.4039) * 94)) * CFrame.Angles(0, -5.4039, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.7209) * 103, 2, math.sin(5.7209) * 103)) * CFrame.Angles(0, -5.7209, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(6.0379) * 112, 5, math.sin(6.0379) * 112)) * CFrame.Angles(0, -6.0379, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.0717) * 40, 8, math.sin(0.0717) * 40)) * CFrame.Angles(0, -0.0717, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.3887) * 49, 11, math.sin(0.3887) * 49)) * CFrame.Angles(0, -0.3887, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.7057) * 58, 14, math.sin(0.7057) * 58)) * CFrame.Angles(0, -0.7057, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.0227) * 67, 17, math.sin(1.0227) * 67)) * CFrame.Angles(0, -1.0227, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.3397) * 76, 20, math.sin(1.3397) * 76)) * CFrame.Angles(0, -1.3397, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.6567) * 85, 2, math.sin(1.6567) * 85)) * CFrame.Angles(0, -1.6567, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(1.9737) * 94, 5, math.sin(1.9737) * 94)) * CFrame.Angles(0, -1.9737, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.2907) * 103, 8, math.sin(2.2907) * 103)) * CFrame.Angles(0, -2.2907, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.6077) * 112, 11, math.sin(2.6077) * 112)) * CFrame.Angles(0, -2.6077, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(2.9247) * 40, 14, math.sin(2.9247) * 40)) * CFrame.Angles(0, -2.9247, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.2417) * 49, 17, math.sin(3.2417) * 49)) * CFrame.Angles(0, -3.2417, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.5587) * 58, 20, math.sin(3.5587) * 58)) * CFrame.Angles(0, -3.5587, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(3.8757) * 67, 2, math.sin(3.8757) * 67)) * CFrame.Angles(0, -3.8757, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.1927) * 76, 5, math.sin(4.1927) * 76)) * CFrame.Angles(0, -4.1927, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.5097) * 85, 8, math.sin(4.5097) * 85)) * CFrame.Angles(0, -4.5097, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(4.8267) * 94, 11, math.sin(4.8267) * 94)) * CFrame.Angles(0, -4.8267, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.1437) * 103, 14, math.sin(5.1437) * 103)) * CFrame.Angles(0, -5.1437, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.4607) * 112, 17, math.sin(5.4607) * 112)) * CFrame.Angles(0, -5.4607, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(5, 1, 5), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(5.7777) * 40, 20, math.sin(5.7777) * 40)) * CFrame.Angles(0, -5.7777, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(6.0947) * 49, 2, math.sin(6.0947) * 49)) * CFrame.Angles(0, -6.0947, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(3, 1, 3), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.1285) * 58, 5, math.sin(0.1285) * 58)) * CFrame.Angles(0, -0.1285, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
    place(F, { Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(CENTER + Vector3.new(math.cos(0.4455) * 67, 8, math.sin(0.4455) * 67)) * CFrame.Angles(0, -0.4455, 0), Material = Enum.Material.Marble, Color = GOLD, Transparency = 0.12 })
end
table.insert(DECOR_FNS, decor10)
-- >>>>>>>>>> 第 10 段结束 / 全部完成 <<<<<<<<<<
