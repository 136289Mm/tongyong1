-- >>>>>>>>>> 第 1 段开始 <<<<<<<<<<
local _prev = nil
if type(getgenv) == "function" then
	_prev = getgenv().MUSASHI
end
if _prev and _prev.Unload then
	pcall(_prev.Unload)
end
if not game:IsLoaded() then
	game.Loaded:Wait()
end
G = {}
G.P = game:GetService("Players")
G.TS = game:GetService("TweenService")
G.RS = game:GetService("RunService")
G.UIS = game:GetService("UserInputService")
G.HS = game:GetService("HttpService")
G.L = game:GetService("Lighting")
G.CG = game:GetService("CoreGui")
G.LP = G.P.LocalPlayer
G.conn = {}
G.step = {}
G.grad = {}
G.stroke = {}
G.body = {}
G.toasts = {}
G.tgl = {}
G.Accent = Color3.fromRGB(94, 231, 255)
G.Accent2 = Color3.fromRGB(166, 126, 255)
G.Glass = Color3.fromRGB(11, 14, 20)
G.Glass2 = Color3.fromRGB(18, 22, 34)
G.Glass3 = Color3.fromRGB(26, 31, 46)
G.White = Color3.fromRGB(245, 247, 255)
G.Dim = Color3.fromRGB(148, 154, 172)
G.Danger = Color3.fromRGB(255, 92, 112)
G.Black = Color3.fromRGB(0, 0, 0)
G.Clock = 0
G.GradAcc = 0
G.Flow = 60
G.Dir = 1
G.RateCap = 12
G.Mode = 3
G.PickMode = 3
G.WaterOn = true
G.Blur = true
G.WaterAcc = 0
G.WaterDone = false
G.Font = (function()
	local ok, f = pcall(function()
		return Enum.Font.SourceHanSans
	end)
	if ok and f then
		return f
	end
	return Enum.Font.Garamond
end)()
G.SonicFont = (function()
	local ok, f = pcall(function()
		return Enum.Font.FredokaOne
	end)
	if ok and f then
		return f
	end
	return Enum.Font.GothamBold
end)()
function G.C(cls, props, parent)
	local o = Instance.new(cls)
	for k, v in pairs(props) do
		o[k] = v
	end
	if parent then
		o.Parent = parent
	end
	return o
end
function G.Corner(p, r)
	return G.C("UICorner", { CornerRadius = UDim.new(0, r or 12) }, p)
end
function G.Stroke(p, t, th, col)
	return G.C("UIStroke", { Color = col or G.White, Transparency = t or 0.85, Thickness = th or 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, p)
end
function G.Grad(p, c1, c2, rot)
	return G.C("UIGradient", { Color = ColorSequence.new(c1, c2), Rotation = rot or 0 }, p)
end
function G.Tw(o, props, t, st, dr)
	return G.TS:Create(o, TweenInfo.new(t or 0.25, st or Enum.EasingStyle.Quart, dr or Enum.EasingDirection.Out), props)
end
function G.Hex2C(h)
	return Color3.fromRGB(math.floor(h / 65536) % 256, math.floor(h / 256) % 256, h % 256)
end
function G.C2Hex(c)
	local r = math.floor(c.R * 255 + 0.5)
	local g = math.floor(c.G * 255 + 0.5)
	local b = math.floor(c.B * 255 + 0.5)
	return r * 65536 + g * 256 + b
end
function G.Lbl(parent, props, base)
	local o = G.C("TextLabel", props, parent)
	table.insert(G.body, { obj = o, base = base or 11 })
	return o
end
function G.connect(sig, fn)
	local c = sig:Connect(fn)
	table.insert(G.conn, c)
	return c
end
local Host0 = G.LP:FindFirstChildOfClass("PlayerGui") or G.CG
pcall(function()
	if type(gethui) == "function" then
		Host0 = gethui() or Host0
	end
end)
if Host0:FindFirstChild("LiE_V1_UI") then
	Host0.LiE_V1_UI:Destroy()
end
G.SG = G.C("ScreenGui", { Name = "LiE_V1_UI", ResetOnSpawn = false, IgnoreGuiInset = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 100 }, Host0)
G.Host = Host0
G.TC = { G.Hex2C(0x5EE7FF), G.Hex2C(0xA67EFF), G.Hex2C(0xFF78C8) }
G.Build = "宫本武藏 / SONIC 1.3.1"
print("[SONIC] seg 1 ok")
-- >>>>>>>>>> 第 1 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 2 段开始 <<<<<<<<<<
G.Def = {
	Theme1 = 0x5EE7FF, Theme2 = 0xA67EFF, Theme3 = 0xFF78C8,
	Mode = 3, PickMode = 3, Flow = 60, Dir = 1, RateCap = 12,
	Water = true, Blur = true, BlurSize = 8, MainAlpha = 0.18,
	StrokeW = 1.4, StrokeA = 0.35, Corner = 22, IslandW = 96,
	IslandAlpha = 0.25, IslandTop = true, PanelW = 420, PanelH = 340,
	FontScale = 1.0, RadarOn = true, RadarRange = 250, ListDense = 1,
	AnimSpeed = 1.0, LockLayout = false, WalkSpeed = 16, JumpPower = 50,
	FOV = 70, Gravity = 196.2, ClockTime = 14,
	Fly = false, Noclip = false, InfJump = false, ESP = false,
	AntiAFK = false, ClickTP = false, Bright = false, NoFog = false,
}
G.State = {}
for k, v in pairs(G.Def) do
	G.State[k] = v
end
function G.Load()
	local d = nil
	pcall(function()
		if type(isfile) == "function" and isfile("musashi_state.json") and type(readfile) == "function" then
			d = G.HS:JSONDecode(readfile("musashi_state.json"))
		end
	end)
	if type(d) ~= "table" then
		pcall(function()
			if type(getgenv) == "function" then
				d = getgenv().MUSASHI_STATE
			end
		end)
	end
	if type(d) == "table" then
		for k, v in pairs(d) do
			if G.Def[k] ~= nil then
				G.State[k] = v
			end
		end
	end
end
function G.Save()
	pcall(function()
		if type(writefile) == "function" then
			writefile("musashi_state.json", G.HS:JSONEncode(G.State))
		end
	end)
	pcall(function()
		if type(getgenv) == "function" then
			getgenv().MUSASHI_STATE = G.State
		end
	end)
end
function G.Reset()
	for k, v in pairs(G.Def) do
		G.State[k] = v
	end
end
G.Load()
function G.applyState()
	local s = G.State
	G.Mode = s.Mode or 3
	G.PickMode = s.PickMode or 3
	G.Flow = s.Flow or 60
	G.Dir = s.Dir or 1
	G.RateCap = s.RateCap or 12
	G.WaterOn = s.Water ~= false
	G.Blur = s.Blur ~= false
	G.TC = { G.Hex2C(s.Theme1), G.Hex2C(s.Theme2), G.Hex2C(s.Theme3) }
	pcall(function()
		if G.Main and G.Main.Parent then
			G.Main.BackgroundTransparency = s.MainAlpha
			G.Main.Size = UDim2.fromOffset(s.PanelW, s.PanelH)
		end
	end)
	pcall(function()
		if G.MainCorner and G.MainCorner.Parent then
			G.MainCorner.CornerRadius = UDim.new(0, s.Corner)
		end
	end)
	pcall(function()
		if G.Island and G.Island.Parent then
			G.Island.Size = UDim2.fromOffset(s.IslandW, 30)
			G.Island.BackgroundTransparency = s.IslandAlpha
			G.Island.Position = s.IslandTop and UDim2.new(0.5, 0, 0, 12) or UDim2.new(0.5, 0, 1, -42)
		end
	end)
	pcall(function()
		for _, st in ipairs(G.stroke) do
			if st and st.Parent then
				st.Thickness = s.StrokeW
			end
		end
	end)
	pcall(function()
		if G.BlurFX and G.BlurFX.Parent then
			G.BlurFX.Enabled = G.Blur
			G.BlurFX.Size = G.Blur and s.BlurSize or 0
		end
	end)
	pcall(function()
		if G.Radar and G.Radar.Parent then
			G.Radar.Visible = s.RadarOn
		end
	end)
	pcall(function()
		for _, it in ipairs(G.body) do
			if it.obj and it.obj.Parent then
				it.obj.TextSize = math.max(7, math.floor(it.base * (s.FontScale or 1) + 0.5))
			end
		end
	end)
	pcall(function()
		if G.tgl.water then
			G.tgl.water.Text = G.WaterOn and "水候 开" or "水候 关"
		end
		if G.tgl.blur then
			G.tgl.blur.Text = G.Blur and "模糊 开" or "模糊 关"
		end
		if G.tgl.radar then
			G.tgl.radar.Text = s.RadarOn and "雷达 开" or "雷达 关"
		end
	end)
	pcall(function()
		if G.refreshPreview then
			G.refreshPreview()
		end
	end)
end
function G.set(k, v)
	G.State[k] = v
	G.applyState()
	G.Save()
end
G.applyState()
print("[SONIC] seg 2 ok")
-- >>>>>>>>>> 第 2 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 3 段开始 <<<<<<<<<<
function G.replay()
	task.spawn(function()
		pcall(function()
			if G.Intro and G.Intro.Parent then
				G.Intro:Destroy()
			end
			local sp = G.State.AnimSpeed or 1
			local function w(t)
				task.wait(t / sp)
			end
			local a1 = G.C("Frame", { Name = "IntroRoot", Size = UDim2.fromScale(1, 1), BackgroundColor3 = G.Black, BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 100 }, G.SG)
			G.Intro = a1
			local a2 = G.C("CanvasGroup", { Name = "IntroCard", Size = UDim2.fromOffset(0, 196), Position = UDim2.new(0.5, 0, 0.5, 0), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = G.Glass2, BackgroundTransparency = 0.06, GroupTransparency = 1, BorderSizePixel = 0, ZIndex = 101 }, a1)
			G.Corner(a2, 18)
			G.Stroke(a2, 0.35, 1.2, G.Accent)
			G.C("Frame", { Size = UDim2.new(1, -32, 0, 1), Position = UDim2.fromOffset(16, 1), BackgroundColor3 = G.White, BackgroundTransparency = 0.76, BorderSizePixel = 0, ZIndex = 102 }, a2)
			local stripe = G.C("Frame", { Size = UDim2.new(1, 0, 0, 3), Position = UDim2.fromOffset(0, 0), BackgroundColor3 = G.Accent, BorderSizePixel = 0, ZIndex = 102 }, a2)
			G.C("UIGradient", { Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, G.Accent), ColorSequenceKeypoint.new(0.5, G.White), ColorSequenceKeypoint.new(1, G.Accent2) }) }, stripe)
			local a3 = G.C("TextLabel", { Size = UDim2.new(1, 0, 0, 46), Position = UDim2.new(0, 0, 0.06, 0), BackgroundTransparency = 1, Text = "\x53\x4F\x4E\x49\x43", TextColor3 = G.White, TextSize = 44, Font = G.SonicFont, TextTransparency = 1, ZIndex = 103 }, a2)
			G.C("UIGradient", { Rotation = -32, Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(8, 46, 176)), ColorSequenceKeypoint.new(0.46, Color3.fromRGB(40, 120, 255)), ColorSequenceKeypoint.new(0.5, G.White), ColorSequenceKeypoint.new(0.54, Color3.fromRGB(40, 120, 255)), ColorSequenceKeypoint.new(1, G.Accent) }) }, a3)
			G.C("UIStroke", { Color = G.White, Thickness = 1.4, Transparency = 0.35 }, a3)
			local a4 = G.C("TextLabel", { Size = UDim2.new(1, 0, 0, 14), Position = UDim2.new(0, 0, 0.30, 0), BackgroundTransparency = 1, Text = "M U S A S H I   /   L I   J I A", TextColor3 = G.Accent, TextSize = 11, Font = Enum.Font.GothamBold, TextTransparency = 1, ZIndex = 103 }, a2)
			local steps = { "初始化运行时", "载入功能模块", "构建界面骨架", "应用已存配置" }
			local marks = {}
			for i = 1, 4 do
				local row = G.C("Frame", { Size = UDim2.new(1, -48, 0, 18), Position = UDim2.fromOffset(24, 66 + (i - 1) * 20), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 103 }, a2)
				local box = G.C("Frame", { Size = UDim2.fromOffset(9, 9), Position = UDim2.fromOffset(0, 4), BackgroundColor3 = G.Glass3, BorderSizePixel = 0, ZIndex = 104 }, row)
				G.Corner(box, 2)
				local tx = G.C("TextLabel", { Size = UDim2.new(1, -20, 0, 18), Position = UDim2.fromOffset(18, 0), BackgroundTransparency = 1, Text = string.format("%02d   %s", i, steps[i]), TextColor3 = G.Dim, TextSize = 10, Font = G.Font, TextXAlignment = Enum.TextXAlignment.Left, TextTransparency = 1, ZIndex = 104 }, row)
				marks[i] = { box = box, tx = tx }
			end
			local a6 = G.C("Frame", { Size = UDim2.new(1, -48, 0, 3), Position = UDim2.fromOffset(24, 152), BackgroundColor3 = Color3.fromRGB(40, 44, 56), BorderSizePixel = 0, ZIndex = 103 }, a2)
			G.Corner(a6, 2)
			local a7 = G.C("Frame", { Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = G.Accent, BorderSizePixel = 0, ZIndex = 104 }, a6)
			G.Corner(a7, 2)
			G.C("UIGradient", { Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, G.Accent), ColorSequenceKeypoint.new(0.5, G.White), ColorSequenceKeypoint.new(1, G.Accent2) }) }, a7)
			local a8 = G.C("TextLabel", { Size = UDim2.fromOffset(120, 14), Position = UDim2.fromOffset(24, 164), BackgroundTransparency = 1, Text = "0%   准备中", TextColor3 = G.Dim, TextSize = 9, Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Left, TextTransparency = 1, ZIndex = 104 }, a2)
			local a9 = G.C("TextLabel", { Size = UDim2.fromOffset(120, 14), Position = UDim2.new(1, -144, 0, 164), BackgroundTransparency = 1, Text = "李佳(yuh5710t)", TextColor3 = G.Dim, TextSize = 9, Font = G.Font, TextXAlignment = Enum.TextXAlignment.Right, TextTransparency = 1, ZIndex = 104 }, a2)
			G.Tw(a1, { BackgroundTransparency = 0 }, 0.28):Play()
			w(0.28)
			G.Tw(a2, { Size = UDim2.fromOffset(460, 196), GroupTransparency = 0 }, 0.42, Enum.EasingStyle.Back):Play()
			w(0.30)
			G.Tw(a3, { TextTransparency = 0 }, 0.36):Play()
			G.Tw(a4, { TextTransparency = 0 }, 0.36):Play()
			G.Tw(a8, { TextTransparency = 0 }, 0.30):Play()
			G.Tw(a9, { TextTransparency = 0 }, 0.30):Play()
			for i = 1, 4 do
				G.Tw(marks[i].tx, { TextTransparency = 0 }, 0.22):Play()
				w(0.12)
				marks[i].box.BackgroundColor3 = G.Accent
				marks[i].tx.TextColor3 = G.White
				G.Tw(a7, { Size = UDim2.new(i / 4, 0, 1, 0) }, 0.24, Enum.EasingStyle.Quad):Play()
				a8.Text = tostring(i * 25) .. "%   " .. steps[i]
				w(0.14)
			end
			a8.Text = "100%   就绪"
			w(0.28)
			G.Tw(a2, { GroupTransparency = 1, Position = UDim2.new(0.5, 0, 0.47, 0) }, 0.38, Enum.EasingStyle.Quad):Play()
			G.Tw(a1, { BackgroundTransparency = 1 }, 0.42):Play()
			w(0.46)
			a1:Destroy()
			G.Intro = nil
		end)
	end)
end
G.replay()
print("[SONIC] seg 3 ok")
-- >>>>>>>>>> 第 3 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 4 段开始 <<<<<<<<<<
function G.themeSeq(t)
	if not G.TC then
		G.TC = { Color3.fromRGB(94, 231, 255), Color3.fromRGB(166, 126, 255), Color3.fromRGB(255, 120, 200) }
	end
	t = (t or 0) % 6
	local s = math.floor(t)
	local k = t - s
	k = k * k * (3 - 2 * k)
	local c1 = G.TC[1]
	local c2 = G.TC[2]
	local c3 = G.TC[3]
	local a
	local b
	local c
	if G.Mode == 2 then
		if s % 2 == 0 then
			a = c1:Lerp(c2, k)
			b = c2:Lerp(c1, k)
			c = c1
		else
			a = c2:Lerp(c1, k)
			b = c1:Lerp(c2, k)
			c = c2
		end
	else
		local m = s % 3
		if m == 0 then
			a = c1:Lerp(c2, k)
			b = c2:Lerp(c3, k)
			c = c3:Lerp(c1, k)
		elseif m == 1 then
			a = c2:Lerp(c3, k)
			b = c3:Lerp(c1, k)
			c = c1:Lerp(c2, k)
		else
			a = c3:Lerp(c1, k)
			b = c1:Lerp(c2, k)
			c = c2:Lerp(c3, k)
		end
	end
	return ColorSequence.new({ ColorSequenceKeypoint.new(0, a), ColorSequenceKeypoint.new(0.5, b), ColorSequenceKeypoint.new(1, c) })
end
function G.mkStroke(p, th)
	local st = Instance.new("UIStroke")
	st.Thickness = th or (G.State and G.State.StrokeW) or 1.4
	st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	st.Color = Color3.new(1, 1, 1)
	st.Parent = p
	local gr = Instance.new("UIGradient")
	gr.Color = G.themeSeq(0)
	gr.Parent = st
	table.insert(G.grad, gr)
	table.insert(G.stroke, st)
	return st, gr
end
local q1 = G.C("Sound", { SoundId = "rbxassetid://9120091126", Volume = 0.35 }, G.SG)
local q2 = G.C("Sound", { SoundId = "rbxassetid://18141499866", Volume = 0.35 }, G.SG)
G.SG.DescendantAdded:Connect(function(v)
	pcall(function()
		if v:IsA("TextButton") or v:IsA("ImageButton") then
			v.Activated:Connect(function()
				pcall(function()
					q1.TimePosition = 0
					q2.TimePosition = 0
					q1:Play()
					q2:Play()
				end)
			end)
		end
	end)
end)
G.Island = G.C("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 12), Size = UDim2.fromOffset(96, 30), BackgroundColor3 = G.Glass2, BackgroundTransparency = 0.25, BorderSizePixel = 0, ZIndex = 50, Active = true }, G.SG)
G.Corner(G.Island, 15)
G.mkStroke(G.Island, 1.4)
local q3 = G.C("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 12, 0.5, 0), Size = UDim2.fromOffset(7, 7), BackgroundColor3 = G.Accent, BorderSizePixel = 0, ZIndex = 52 }, G.Island)
G.Corner(q3, 4)
G.C("TextLabel", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 26, 0.5, 0), Size = UDim2.fromOffset(62, 20), BackgroundTransparency = 1, Text = "\x53\x4F\x4E\x49\x43", TextColor3 = G.White, TextSize = 13, Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 52 }, G.Island)
print("[SONIC] seg 4 ok")
-- >>>>>>>>>> 第 4 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 5 段开始 <<<<<<<<<<
G.FpsL = nil
G.PingL = nil
local fa = 0
local ff = 0
local pa = 0
local pi = nil
local rot = 0
G.connect(G.RS.RenderStepped, function(dt)
	G.Clock = (G.Clock or 0) + dt
	G.GradAcc = (G.GradAcc or 0) + dt
	if G.GradAcc >= 0.033 then
		local stp = G.GradAcc
		G.GradAcc = 0
		rot = (rot + (G.Flow or 60) * (G.Dir or 1) * stp) % 360
		local sq = G.themeSeq(G.Clock * 0.8)
		local ox = math.sin(G.Clock * 1.1) * 0.10
		local oy = math.cos(G.Clock * 0.9) * 0.04
		for i = #G.grad, 1, -1 do
			local g = G.grad[i]
			if g and g.Parent then
				g.Color = sq
				g.Rotation = rot
				g.Offset = Vector2.new(ox, oy)
			else
				table.remove(G.grad, i)
			end
		end
	end
	for _, fn in ipairs(G.step) do
		fn(dt)
	end
	fa = fa + dt
	ff = ff + 1
	if fa >= 0.75 then
		local v = tostring(math.floor(ff / fa + 0.5))
		fa = 0
		ff = 0
		if G.FpsL and G.FpsL.Parent then
			G.FpsL.Text = "FPS " .. v
		end
	end
	pa = pa + dt
	if pa >= 1 then
		pa = 0
		local pg = 0
		pcall(function()
			if not (pi and pi.Parent) then
				local stt = game:GetService("Stats")
				local nt = stt:FindFirstChild("Network")
				local ss = nt and nt:FindFirstChild("ServerStatsItem")
				pi = ss and ss:FindFirstChild("Data Ping") or nil
			end
			if pi then
				pg = tonumber(pi:GetValue()) or 0
			end
		end)
		if pg <= 0 then
			pcall(function()
				pg = G.LP:GetNetworkPing() * 1000
			end)
		end
		if pg > 0 and G.PingL and G.PingL.Parent then
			G.PingL.Text = tostring(math.floor(pg + 0.5)) .. " ms"
		end
	end
end)
print("[SONIC] seg 5 ok")
-- >>>>>>>>>> 第 5 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 6 段开始 <<<<<<<<<<
G.Main = G.C("Frame", { Name = "MainPanel", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, -50, 0.5, 0), Size = UDim2.fromOffset(G.State.PanelW, G.State.PanelH), BackgroundColor3 = G.Glass2, BackgroundTransparency = G.State.MainAlpha, BorderSizePixel = 0, ClipsDescendants = false, Visible = false, Active = true, ZIndex = 10 }, G.SG)
G.MainCorner = G.Corner(G.Main, G.State.Corner)
G.mkStroke(G.Main, 2.5)
G.C("Frame", { Size = UDim2.new(1, -24, 0, 1), Position = UDim2.fromOffset(12, 1), BackgroundColor3 = G.White, BackgroundTransparency = 0.8, BorderSizePixel = 0, ZIndex = 11 }, G.Main)
G.BlurFX = G.C("BlurEffect", { Name = "SONIC_BlurFX", Size = 0, Enabled = false }, G.L)
function G.open()
	G.Main.Visible = true
	G.Main.Size = UDim2.fromOffset(G.State.PanelW + 25, G.State.PanelH + 20)
	G.Tw(G.Main, { Size = UDim2.fromOffset(G.State.PanelW, G.State.PanelH) }, 0.22, Enum.EasingStyle.Back):Play()
	if G.Blur then
		pcall(function()
			G.BlurFX.Enabled = true
			G.Tw(G.BlurFX, { Size = G.State.BlurSize }, 0.22):Play()
		end)
	end
end
function G.close()
	G.Tw(G.Main, { Size = UDim2.fromOffset(G.State.PanelW, 0) }, 0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In):Play()
	task.delay(0.18, function()
		G.Main.Visible = false
	end)
	pcall(function()
		G.Tw(G.BlurFX, { Size = 0 }, 0.18):Play()
		task.delay(0.18, function()
			G.BlurFX.Enabled = false
		end)
	end)
end
function G.kill()
	pcall(function()
		G.Save()
	end)
	pcall(function()
		if G.ncConn then
			G.ncConn:Disconnect()
		end
		for _, c in ipairs(G.conn) do
			c:Disconnect()
		end
	end)
	table.clear(G.conn)
	table.clear(G.step)
	table.clear(G.grad)
	table.clear(G.stroke)
	table.clear(G.body)
	table.clear(G.toasts)
	pcall(function()
		G.BlurFX:Destroy()
	end)
	pcall(function()
		G.SG:Destroy()
	end)
	pcall(function()
		if type(getgenv) == "function" and getgenv().MUSASHI == G then
			getgenv().MUSASHI = nil
		end
	end)
	print("[SONIC] Unload ok")
end
print("[SONIC] seg 6 ok")
-- >>>>>>>>>> 第 6 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 7 段开始 <<<<<<<<<<
G.MainContent = G.C("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0 }, G.Main)
G.C("TextLabel", { Position = UDim2.fromOffset(14, 10), Size = UDim2.fromOffset(230, 20), BackgroundTransparency = 1, Text = "SONIC | 李佳(yuh5710t)", TextColor3 = G.White, TextSize = 15, Font = G.Font, TextXAlignment = Enum.TextXAlignment.Left }, G.MainContent)
local sb = G.C("Frame", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 10), Size = UDim2.fromOffset(120, 20), BackgroundTransparency = 1, BorderSizePixel = 0 }, G.MainContent)
G.FpsL = G.C("TextLabel", { Position = UDim2.fromOffset(0, 0), Size = UDim2.fromOffset(58, 20), BackgroundTransparency = 1, Text = "FPS --", TextColor3 = G.Accent, TextSize = 12, Font = G.Font, TextXAlignment = Enum.TextXAlignment.Right }, sb)
G.PingL = G.C("TextLabel", { Position = UDim2.fromOffset(62, 0), Size = UDim2.fromOffset(58, 20), BackgroundTransparency = 1, Text = "-- ms", TextColor3 = G.Accent, TextSize = 12, Font = G.Font, TextXAlignment = Enum.TextXAlignment.Right }, sb)
G.Side = G.C("Frame", { Name = "RightTabs", Position = UDim2.new(1, 6, 0, 0), Size = UDim2.fromOffset(92, 340), BackgroundColor3 = G.Glass2, BackgroundTransparency = 0.25, BorderSizePixel = 0, ZIndex = 30 }, G.Main)
G.Corner(G.Side, 16)
G.mkStroke(G.Side, 1.5)
local dh = G.C("Frame", { Size = UDim2.new(1, -12, 0, 16), Position = UDim2.fromOffset(6, 4), BackgroundColor3 = G.Glass3, BackgroundTransparency = 0.3, BorderSizePixel = 0, Active = true, ZIndex = 32 }, G.Side)
G.Corner(dh, 8)
G.mkStroke(dh, 1)
G.C("TextLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "=", TextColor3 = G.Dim, TextSize = 14, Font = Enum.Font.GothamBold, ZIndex = 33 }, dh)
local function mini(y, txt, fn)
	local b = G.C("TextButton", { Size = UDim2.new(1, -12, 0, 26), Position = UDim2.fromOffset(6, y), BackgroundColor3 = G.Glass3, BackgroundTransparency = 0.3, BorderSizePixel = 0, Text = txt, TextColor3 = G.White, TextSize = 12, Font = G.Font, AutoButtonColor = false, ZIndex = 31 }, G.Side)
	G.Corner(b, 8)
	G.mkStroke(b, 1)
	b.Activated:Connect(function()
		pcall(fn)
	end)
	return b
end
mini(268, "收起", G.close)
mini(300, "删除", G.kill)
local dS = false
local sY = 0
local bY = 0
dh.InputBegan:Connect(function(i)
	if G.State.LockLayout then
		return
	end
	local t = i.UserInputType == Enum.UserInputType.Touch
	local m = i.UserInputType == Enum.UserInputType.MouseButton1
	if t or m then
		dS = true
		sY = i.Position.Y
		bY = G.Side.Position.Y.Offset
		dh.BackgroundTransparency = 0.1
	end
end)
G.connect(G.UIS.InputChanged, function(i)
	if dS then
		local t = i.UserInputType == Enum.UserInputType.Touch
		local m = i.UserInputType == Enum.UserInputType.MouseMovement
		if t or m then
			local dy = i.Position.Y - sY
			local ny = math.clamp(bY + dy, -260, 260)
			G.Side.Position = UDim2.new(1, 6, 0, ny)
		end
	end
end)
G.connect(G.UIS.InputEnded, function(i)
	local t = i.UserInputType == Enum.UserInputType.Touch
	local m = i.UserInputType == Enum.UserInputType.MouseButton1
	if t or m then
		dS = false
		dh.BackgroundTransparency = 0.3
	end
end)
G.Island.InputBegan:Connect(function(i)
	local t = i.UserInputType == Enum.UserInputType.Touch
	local m = i.UserInputType == Enum.UserInputType.MouseButton1
	if t or m then
		if G.Main.Visible then
			G.close()
		else
			G.open()
		end
	end
end)
print("[SONIC] seg 7 ok")
-- >>>>>>>>>> 第 7 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 8 段开始 <<<<<<<<<<
local Content = G.C("Frame", { Position = UDim2.fromOffset(14, 36), Size = UDim2.new(1, -28, 1, -46), BackgroundTransparency = 1, BorderSizePixel = 0 }, G.MainContent)
G.rows = G.C("ScrollingFrame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 2, ScrollBarImageColor3 = G.Dim, ScrollingEnabled = true, CanvasSize = UDim2.fromOffset(0, 400) }, Content)
G.pages = {}
G.curBtn = nil
G.curPage = "公告"
function G.calcH(pg)
	local h = 0
	for _, c in ipairs(pg:GetChildren()) do
		if c:IsA("GuiObject") then
			local bt = c.Position.Y.Offset + c.Size.Y.Offset
			if bt > h then
				h = bt
			end
		end
	end
	return h + 28
end
function G.refresh()
	local pg = G.pages[G.curPage]
	if pg then
		G.rows.CanvasSize = UDim2.fromOffset(0, G.calcH(pg))
	end
end
function G.show(n)
	G.curPage = n
	for _, pg in pairs(G.pages) do
		pg.Visible = false
	end
	local pg = G.pages[n]
	if pg then
		pg.Visible = true
		G.refresh()
		G.rows.CanvasPosition = Vector2.new(0, 0)
	end
end
local function mk()
	return G.C("Frame", { Size = UDim2.new(1, 0, 0, 1600), BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false }, G.rows)
end
G.Ann = mk()
G.Appear = mk()
G.ScriptPage = mk()
G.GenPage = mk()
G.CfgPage = mk()
G.pages["公告"] = G.Ann
G.pages["外观"] = G.Appear
G.pages["脚本"] = G.ScriptPage
G.pages["通用"] = G.GenPage
G.pages["配置"] = G.CfgPage
local function side(y, n)
	local b = G.C("TextButton", { Position = UDim2.fromOffset(6, y), Size = UDim2.new(1, -12, 0, 28), BackgroundColor3 = G.Glass3, BackgroundTransparency = 0.3, BorderSizePixel = 0, Text = n, TextColor3 = G.White, TextSize = 13, Font = G.Font, AutoButtonColor = false, ZIndex = 31 }, G.Side)
	G.Corner(b, 8)
	b.Activated:Connect(function()
		if G.curBtn then
			G.curBtn.BackgroundColor3 = G.Glass3
		end
		b.BackgroundColor3 = G.Accent
		G.curBtn = b
		G.show(n)
	end)
	return b
end
local s1 = side(28, "公告")
side(62, "外观")
side(96, "脚本")
side(130, "通用")
side(164, "配置")
local ac = G.C("Frame", { Size = UDim2.new(1, -8, 0, 96), Position = UDim2.fromOffset(4, 8), BackgroundColor3 = G.Glass2, BackgroundTransparency = 0.16, BorderSizePixel = 0 }, G.Ann)
G.Corner(ac, 12)
G.mkStroke(ac, 1)
G.Lbl(ac, { Size = UDim2.new(1, -16, 0, 20), Position = UDim2.fromOffset(8, 6), BackgroundTransparency = 1, Text = "宫本武藏 / 使用说明", TextColor3 = G.Accent, TextSize = 12, Font = G.Font, TextXAlignment = Enum.TextXAlignment.Left }, 12)
G.Lbl(ac, { Size = UDim2.new(1, -16, 0, 64), Position = UDim2.fromOffset(8, 28), BackgroundTransparency = 1, Text = "点灵动岛展开，右侧竖条可拖动。\n外观改完即存；配置页的「加载配置」会把存档写回界面。\n脚本页是能直接点的功能，不是说明。\n水候启后十秒首讯，其后约三十分钟一讯。", TextColor3 = G.White, TextSize = 11, Font = G.Font, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true }, 11)
s1.BackgroundColor3 = G.Accent
G.curBtn = s1
G.Ann.Visible = true
print("[SONIC] seg 8 ok")
-- >>>>>>>>>> 第 8 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 9 段开始 <<<<<<<<<<
function G.dropToast(q)
	for i, c in ipairs(G.toasts) do
		if c == q then
			table.remove(G.toasts, i)
			break
		end
	end
	G.reflow()
end
function G.reflow()
	for i, c in ipairs(G.toasts) do
		pcall(function()
			if c and c.Parent then
				G.Tw(c, { Position = UDim2.new(1, -16, 1, -16 - (i - 1) * 84) }, 0.26, Enum.EasingStyle.Back):Play()
			end
		end)
	end
end
function G.note(t, x, dur)
	dur = dur or 5
	task.spawn(function()
		pcall(function()
			local pos = UDim2.new(1, -16, 1, -16)
			local q = G.C("CanvasGroup", { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, 40, 1, -16), Size = UDim2.fromOffset(324, 74), BackgroundColor3 = G.Glass2, BackgroundTransparency = 0.06, GroupTransparency = 0, BorderSizePixel = 0, ZIndex = 300 }, G.SG)
			G.Corner(q, 12)
			local qst = G.C("UIStroke", { Color = G.Accent, Thickness = 1.1, Transparency = 0.55 }, q)
			G.C("UIGradient", { Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, G.Accent), ColorSequenceKeypoint.new(0.55, G.White), ColorSequenceKeypoint.new(1, G.Accent2) }) }, qst)
			local bar = G.C("Frame", { Size = UDim2.fromOffset(4, 54), Position = UDim2.fromOffset(10, 10), BackgroundColor3 = G.Accent, BorderSizePixel = 0, ZIndex = 301 }, q)
			G.Corner(bar, 2)
			G.C("UIGradient", { Rotation = 90, Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, G.Accent), ColorSequenceKeypoint.new(1, G.Accent2) }) }, bar)
			local ico = G.C("Frame", { Size = UDim2.fromOffset(26, 26), Position = UDim2.fromOffset(22, 12), BackgroundColor3 = G.Glass3, BorderSizePixel = 0, ZIndex = 301 }, q)
			G.Corner(ico, 13)
			G.mkStroke(ico, 1)
			G.C("TextLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "漱", TextColor3 = G.Accent, TextSize = 13, Font = G.Font, ZIndex = 302 }, ico)
			G.C("TextLabel", { Size = UDim2.new(1, -76, 0, 18), Position = UDim2.fromOffset(56, 10), BackgroundTransparency = 1, Text = t, TextColor3 = G.Accent, TextSize = 12, Font = G.Font, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 301 }, q)
			G.C("TextLabel", { Size = UDim2.new(1, -76, 0, 34), Position = UDim2.fromOffset(56, 28), BackgroundTransparency = 1, Text = x, TextColor3 = G.White, TextSize = 10, Font = G.Font, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true, ZIndex = 301 }, q)
			local line = G.C("Frame", { Size = UDim2.new(1, -20, 0, 2), Position = UDim2.fromOffset(10, 68), BackgroundColor3 = G.Glass3, BorderSizePixel = 0, ZIndex = 301 }, q)
			G.Corner(line, 1)
			local fill = G.C("Frame", { Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = G.Accent, BorderSizePixel = 0, ZIndex = 302 }, line)
			G.Corner(fill, 1)
			G.C("UIGradient", { Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, G.Accent), ColorSequenceKeypoint.new(1, G.Accent2) }) }, fill)
			table.insert(G.toasts, 1, q)
			G.reflow()
			G.Tw(q, { Position = pos }, 0.32, Enum.EasingStyle.Back):Play()
			while #G.toasts > 3 do
				local old = table.remove(G.toasts)
				pcall(function()
					old:Destroy()
				end)
			end
			G.Tw(fill, { Size = UDim2.new(0, 0, 1, 0) }, dur, Enum.EasingStyle.Linear):Play()
			task.wait(dur)
			G.Tw(q, { GroupTransparency = 1, Position = UDim2.new(1, 40, 1, -16) }, 0.34, Enum.EasingStyle.Quad):Play()
			task.wait(0.36)
			G.dropToast(q)
			q:Destroy()
		end)
	end)
end
print("[SONIC] seg 9 ok")
-- >>>>>>>>>> 第 9 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 10 段开始 <<<<<<<<<<
G.SC = { G.TC[1], G.TC[2], G.TC[3] }
G.CurSlot = 1
G.dragPad = false
G.Lbl(G.Appear, { Size = UDim2.new(1, -8, 0, 22), Position = UDim2.fromOffset(4, 6), BackgroundTransparency = 1, Text = "外观 / 循环配色", TextColor3 = G.White, TextSize = 13, Font = G.Font, TextXAlignment = Enum.TextXAlignment.Left }, 13)
G.Lbl(G.Appear, { Size = UDim2.new(1, -8, 0, 18), Position = UDim2.fromOffset(4, 30), BackgroundTransparency = 1, Text = "循环模式", TextColor3 = G.Dim, TextSize = 12, Font = G.Font, TextXAlignment = Enum.TextXAlignment.Left }, 12)
G.ModeBtns = {}
local mn = { "两色循环", "三色循环" }
for i = 1, 2 do
	local b = G.C("TextButton", { Size = UDim2.fromOffset(74, 26), Position = UDim2.fromOffset(4 + (i - 1) * 80, 50), BackgroundColor3 = G.Glass3, BackgroundTransparency = 0.3, BorderSizePixel = 0, Text = mn[i], TextColor3 = G.White, TextSize = 12, Font = G.Font, AutoButtonColor = false }, G.Appear)
	G.Corner(b, 8)
	G.mkStroke(b, 1)
	G.ModeBtns[i] = b
end
G.Lbl(G.Appear, { Size = UDim2.new(1, -8, 0, 18), Position = UDim2.fromOffset(4, 84), BackgroundTransparency = 1, Text = "编辑色槽 / 点槽后拖色盘", TextColor3 = G.Dim, TextSize = 12, Font = G.Font, TextXAlignment = Enum.TextXAlignment.Left }, 12)
G.SlotBtns = {}
for i = 1, 3 do
	local b = G.C("TextButton", { Size = UDim2.fromOffset(48, 26), Position = UDim2.fromOffset(4 + (i - 1) * 52, 104), BackgroundColor3 = G.Glass3, BackgroundTransparency = 0.3, BorderSizePixel = 0, Text = "色" .. i, TextColor3 = G.White, TextSize = 12, Font = G.Font, AutoButtonColor = false }, G.Appear)
	G.Corner(b, 8)
	G.mkStroke(b, 1)
	G.SlotBtns[i] = b
end
G.HexBox = G.C("TextBox", { Size = UDim2.fromOffset(102, 26), Position = UDim2.fromOffset(166, 104), BackgroundColor3 = G.Glass3, BackgroundTransparency = 0.28, BorderSizePixel = 0, Text = "#5EE7FF", PlaceholderText = "#RRGGBB", TextColor3 = G.Accent, TextSize = 11, Font = Enum.Font.GothamBold, ClearTextOnFocus = false }, G.Appear)
G.Corner(G.HexBox, 6)
local pv = G.C("Frame", { Size = UDim2.new(1, -8, 0, 18), Position = UDim2.fromOffset(4, 138), BackgroundTransparency = 1, BorderSizePixel = 0 }, G.Appear)
G.PB = {}
for i = 1, 3 do
	local f = G.C("Frame", { Size = UDim2.new(1 / 3, -2, 1, 0), Position = UDim2.new((i - 1) / 3, 0, 0, 0), BackgroundColor3 = G.SC[i], BorderSizePixel = 0 }, pv)
	G.Corner(f, 4)
	G.PB[i] = f
end
G.FlowBar = G.C("Frame", { Size = UDim2.new(1, -8, 0, 6), Position = UDim2.fromOffset(4, 158), BackgroundColor3 = G.White, BorderSizePixel = 0 }, G.Appear)
G.Corner(G.FlowBar, 3)
G.FlowGrad = G.C("UIGradient", { Color = G.themeSeq(0) }, G.FlowBar)
G.Pad = G.C("Frame", { Size = UDim2.fromOffset(150, 150), Position = UDim2.new(0.5, -75, 0, 174), BackgroundColor3 = G.White, BorderSizePixel = 0, Active = true }, G.Appear)
G.Corner(G.Pad, 12)
G.mkStroke(G.Pad, 1.5)
G.C("UIGradient", { Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)), ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255, 255, 0)), ColorSequenceKeypoint.new(0.34, Color3.fromRGB(0, 255, 0)), ColorSequenceKeypoint.new(0.51, Color3.fromRGB(0, 255, 255)), ColorSequenceKeypoint.new(0.68, Color3.fromRGB(0, 0, 255)), ColorSequenceKeypoint.new(0.85, Color3.fromRGB(255, 0, 255)), ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 0)) }) }, G.Pad)
local sh = G.C("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0 }, G.Pad)
G.Corner(sh, 12)
G.C("UIGradient", { Rotation = 90, Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, G.White), ColorSequenceKeypoint.new(0.5, G.White), ColorSequenceKeypoint.new(1, G.Black) }), Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.5, 1), NumberSequenceKeypoint.new(1, 0) }) }, sh)
G.Knob = G.C("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.fromOffset(18, 18), BackgroundColor3 = G.White, BorderSizePixel = 0, ZIndex = 5 }, G.Pad)
G.Corner(G.Knob, 9)
G.C("UIStroke", { Color = Color3.fromRGB(20, 20, 30), Thickness = 2 }, G.Knob)
G.ApplyBtn = G.C("TextButton", { Size = UDim2.fromOffset(120, 28), Position = UDim2.new(0.5, -60, 0, 332), BackgroundColor3 = G.Glass3, BackgroundTransparency = 0.3, BorderSizePixel = 0, Text = "应用配色", TextColor3 = G.White, TextSize = 14, Font = G.Font, AutoButtonColor = false }, G.Appear)
G.Corner(G.ApplyBtn, 8)
G.mkStroke(G.ApplyBtn, 1.2)
print("[SONIC] seg 10 ok")
-- >>>>>>>>>> 第 10 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 11 段开始 <<<<<<<<<<
function G.applyTheme(md, c1, c2, c3)
	G.State.Mode = md == 2 and 2 or 3
	G.State.PickMode = G.PickMode or 3
	G.State.Theme1 = G.C2Hex(c1)
	G.State.Theme2 = G.C2Hex(c2)
	G.State.Theme3 = G.C2Hex(c3)
	G.State.Flow = G.Flow
	G.applyState()
	G.Save()
end
function G.refreshPreview()
	pcall(function()
		for i = 1, 3 do
			G.PB[i].BackgroundColor3 = G.SC[i]
			G.PB[i].BackgroundTransparency = (G.PickMode == 2 and i == 3) and 0.75 or 0
		end
		for i = 1, 3 do
			G.SlotBtns[i].BackgroundColor3 = (i == G.CurSlot) and G.Accent or G.Glass3
		end
		G.ModeBtns[1].BackgroundColor3 = (G.PickMode == 2) and G.Accent or G.Glass3
		G.ModeBtns[2].BackgroundColor3 = (G.PickMode == 3) and G.Accent or G.Glass3
		G.FlowGrad.Color = G.themeSeq(0)
		G.HexBox.Text = string.format("#%06X", G.C2Hex(G.SC[G.CurSlot]))
	end)
end
function G.updatePad(x, y)
	pcall(function()
		local rx = math.clamp((x - G.Pad.AbsolutePosition.X) / G.Pad.AbsoluteSize.X, 0, 1)
		local ry = math.clamp((y - G.Pad.AbsolutePosition.Y) / G.Pad.AbsoluteSize.Y, 0, 1)
		G.Knob.Position = UDim2.new(rx, 0, ry, 0)
		local c = Color3.fromHSV(rx, 1, 1 - ry * 0.72)
		G.SC[G.CurSlot] = c
		G.refreshPreview()
	end)
end
G.Pad.InputBegan:Connect(function(i)
	local t = i.UserInputType == Enum.UserInputType.Touch
	local m = i.UserInputType == Enum.UserInputType.MouseButton1
	if t or m then
		G.dragPad = true
		G.updatePad(i.Position.X, i.Position.Y)
	end
end)
G.connect(G.UIS.InputChanged, function(i)
	if G.dragPad then
		local t = i.UserInputType == Enum.UserInputType.Touch
		local m = i.UserInputType == Enum.UserInputType.MouseMovement
		if t or m then
			G.updatePad(i.Position.X, i.Position.Y)
		end
	end
end)
G.connect(G.UIS.InputEnded, function(i)
	local t = i.UserInputType == Enum.UserInputType.Touch
	local m = i.UserInputType == Enum.UserInputType.MouseButton1
	if t or m then
		G.dragPad = false
	end
end)
for i = 1, 2 do
	G.ModeBtns[i].Activated:Connect(function()
		G.PickMode = i == 1 and 2 or 3
		G.set("PickMode", G.PickMode)
		G.set("Mode", G.PickMode)
		G.refreshPreview()
	end)
end
for i = 1, 3 do
	G.SlotBtns[i].Activated:Connect(function()
		G.CurSlot = i
		G.refreshPreview()
	end)
end
G.HexBox.FocusLost:Connect(function()
	pcall(function()
		local h = G.HexBox.Text:gsub("#", "")
		local n = tonumber(h, 16)
		if n then
			G.SC[G.CurSlot] = G.Hex2C(n)
			G.refreshPreview()
		else
			G.note("漱玉 · 外观", "色值格式应为 #RRGGBB")
		end
	end)
end)
G.ApplyBtn.Activated:Connect(function()
	G.applyTheme(G.PickMode, G.SC[1], G.SC[2], G.SC[3])
	G.ApplyBtn.Text = "已应用"
	G.note("漱玉 · 外观", "配色已写入存档，重启保留")
	task.delay(1.2, function()
		pcall(function()
			G.ApplyBtn.Text = "应用配色"
		end)
	end)
end)
G.refreshPreview()
print("[SONIC] seg 11 ok")
-- >>>>>>>>>> 第 11 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 12 段开始 <<<<<<<<<<
local function lb(x, y, w, txt, fn)
	local b = G.C("TextButton", { Size = UDim2.fromOffset(w, 26), Position = UDim2.fromOffset(x, y), BackgroundColor3 = G.Glass3, BackgroundTransparency = 0.28, BorderSizePixel = 0, Text = txt, TextColor3 = G.White, TextSize = 11, Font = G.Font, AutoButtonColor = false }, G.Appear)
	G.Corner(b, 8)
	G.mkStroke(b, 1)
	b.Activated:Connect(function()
		pcall(fn)
	end)
	return b
end
local function num(k, d, lo, hi)
	G.set(k, math.clamp((G.State[k] or 0) + d, lo, hi))
end
G.Lbl(G.Appear, { Size = UDim2.new(1, -8, 0, 18), Position = UDim2.fromOffset(4, 368), BackgroundTransparency = 1, Text = "外观微调 / 第一组", TextColor3 = G.Dim, TextSize = 12, Font = G.Font, TextXAlignment = Enum.TextXAlignment.Left }, 12)
lb(4, 390, 76, "背景更透", function()
	num("MainAlpha", 0.08, 0, 0.9)
end)
lb(86, 390, 76, "背景更实", function()
	num("MainAlpha", -0.08, 0, 0.9)
end)
G.tgl.blur = lb(168, 390, 76, "模糊 开", function()
	G.set("Blur", not G.State.Blur)
	G.tgl.blur.Text = G.State.Blur and "模糊 开" or "模糊 关"
end)
lb(250, 390, 76, "模糊+", function()
	num("BlurSize", 2, 0, 24)
end)
lb(4, 422, 76, "描边加粗", function()
	num("StrokeW", 0.4, 0.5, 6)
end)
lb(86, 422, 76, "描边变细", function()
	num("StrokeW", -0.4, 0.5, 6)
end)
lb(168, 422, 76, "流速加快", function()
	num("Flow", 20, 20, 300)
end)
lb(250, 422, 76, "流速减慢", function()
	num("Flow", -20, 20, 300)
end)
lb(4, 454, 76, "反向流动", function()
	G.set("Dir", -G.State.Dir)
end)
lb(86, 454, 76, "圆角+", function()
	num("Corner", 4, 8, 40)
end)
lb(168, 454, 76, "圆角-", function()
	num("Corner", -4, 8, 40)
end)
lb(250, 454, 76, "岛宽+", function()
	num("IslandW", 22, 96, 180)
end)
lb(4, 486, 76, "面板宽+", function()
	num("PanelW", 20, 360, 540)
end)
lb(86, 486, 76, "面板宽-", function()
	num("PanelW", -20, 360, 540)
end)
lb(168, 486, 76, "面板高+", function()
	num("PanelH", 20, 300, 480)
end)
lb(250, 486, 76, "面板高-", function()
	num("PanelH", -20, 300, 480)
end)
G.Lbl(G.Appear, { Size = UDim2.new(1, -8, 0, 18), Position = UDim2.fromOffset(4, 520), BackgroundTransparency = 1, Text = "外观微调 / 第二组", TextColor3 = G.Dim, TextSize = 12, Font = G.Font, TextXAlignment = Enum.TextXAlignment.Left }, 12)
local fsc = { 0.9, 1.0, 1.1, 1.2 }
lb(4, 542, 76, "字号档", function()
	local i = 1
	for j, v in ipairs(fsc) do
		if v == G.State.FontScale then
			i = j
		end
	end
	G.set("FontScale", fsc[i % 4 + 1])
end)
lb(86, 542, 76, "岛置顶/底", function()
	G.set("IslandTop", not G.State.IslandTop)
end)
lb(168, 542, 76, "岛更透", function()
	num("IslandAlpha", 0.12, 0, 0.9)
end)
lb(250, 542, 76, "岛更实", function()
	num("IslandAlpha", -0.12, 0, 0.9)
end)
lb(4, 574, 76, "描边更淡", function()
	num("StrokeA", 0.1, 0, 0.9)
end)
lb(86, 574, 76, "描边更亮", function()
	num("StrokeA", -0.1, 0, 0.9)
end)
G.tgl.radar = lb(168, 574, 76, "雷达 开", function()
	G.set("RadarOn", not G.State.RadarOn)
	G.tgl.radar.Text = G.State.RadarOn and "雷达 开" or "雷达 关"
end)
lb(250, 574, 76, "量程档", function()
	local r = G.State.RadarRange
	G.set("RadarRange", r == 100 and 250 or (r == 250 and 500 or 100))
end)
lb(4, 606, 76, "列表密度", function()
	G.set("ListDense", G.State.ListDense == 1 and 2 or 1)
	G.rebuild()
end)
lb(86, 606, 76, "动画速度", function()
	local a = G.State.AnimSpeed
	G.set("AnimSpeed", a == 1 and 1.5 or (a == 1.5 and 0.6 or 1))
end)
lb(168, 606, 76, "锁定布局", function()
	G.set("LockLayout", not G.State.LockLayout)
end)
lb(250, 606, 76, "随机配色", function()
	G.SC[1] = Color3.fromHSV(math.random(), 0.85, 0.95)
	G.SC[2] = Color3.fromHSV(math.random(), 0.85, 0.95)
	G.SC[3] = Color3.fromHSV(math.random(), 0.85, 0.95)
	G.applyTheme(G.PickMode, G.SC[1], G.SC[2], G.SC[3])
end)
print("[SONIC] seg 12 ok")
-- >>>>>>>>>> 第 12 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 13 段开始 <<<<<<<<<<
G.ExportBox = G.C("TextBox", { Size = UDim2.new(1, -8, 0, 28), Position = UDim2.fromOffset(4, 640), BackgroundColor3 = G.Glass3, BackgroundTransparency = 0.28, BorderSizePixel = 0, Text = "", PlaceholderText = "#RRGGBB,#RRGGBB,#RRGGBB", TextColor3 = G.White, TextSize = 11, Font = G.Font, ClearTextOnFocus = false }, G.Appear)
G.Corner(G.ExportBox, 6)
local function xb(x, y, w, txt, fn)
	local b = G.C("TextButton", { Size = UDim2.fromOffset(w, 26), Position = UDim2.fromOffset(x, y), BackgroundColor3 = G.Glass3, BackgroundTransparency = 0.28, BorderSizePixel = 0, Text = txt, TextColor3 = G.White, TextSize = 11, Font = G.Font, AutoButtonColor = false }, G.Appear)
	G.Corner(b, 8)
	G.mkStroke(b, 1)
	b.Activated:Connect(function()
		pcall(fn)
	end)
	return b
end
xb(4, 674, 76, "导出主题", function()
	G.ExportBox.Text = string.format("#%06X,#%06X,#%06X", G.State.Theme1, G.State.Theme2, G.State.Theme3)
	G.note("漱玉 · 外观", "主题串已生成，可复制")
end)
xb(86, 674, 76, "导入主题", function()
	local t = {}
	for h in G.ExportBox.Text:gmatch("#(%x%x%x%x%x%x)") do
		table.insert(t, tonumber(h, 16))
	end
	if #t == 3 then
		G.SC[1] = G.Hex2C(t[1])
		G.SC[2] = G.Hex2C(t[2])
		G.SC[3] = G.Hex2C(t[3])
		G.applyTheme(G.PickMode, G.SC[1], G.SC[2], G.SC[3])
		G.refreshPreview()
		G.note("漱玉 · 外观", "三色已导入并存档")
	else
		G.note("漱玉 · 外观", "需要三个 #RRGGBB，用逗号隔开")
	end
end)
xb(168, 674, 76, "复制串", function()
	if type(setclipboard) == "function" then
		setclipboard(G.ExportBox.Text)
	end
end)
xb(250, 674, 76, "重置外观", function()
	G.SC[1] = Color3.fromRGB(94, 231, 255)
	G.SC[2] = Color3.fromRGB(166, 126, 255)
	G.SC[3] = Color3.fromRGB(255, 120, 200)
	G.set("Flow", 60)
	G.set("Dir", 1)
	G.set("MainAlpha", 0.18)
	G.set("Corner", 22)
	G.set("StrokeW", 1.4)
	G.applyTheme(3, G.SC[1], G.SC[2], G.SC[3])
	G.note("漱玉 · 外观", "外观已回默认")
end)
G.Lbl(G.Appear, { Size = UDim2.new(1, -8, 0, 18), Position = UDim2.fromOffset(4, 710), BackgroundTransparency = 1, Text = "预设主题 / 10 套 / 明度已均衡", TextColor3 = G.Dim, TextSize = 12, Font = G.Font, TextXAlignment = Enum.TextXAlignment.Left }, 12)
local ps = {
	{ "深海", 0x006EDC, 0x00D2CD, 0x2850BE },
	{ "极光", 0x5AEBA5, 0x8291F5, 0xEB82D7 },
	{ "熔岩", 0xF56E32, 0xF5C350, 0xBE4646 },
	{ "墨玉", 0x2D3C50, 0x557391, 0xA5B9CD },
	{ "樱雪", 0xF5AFC8, 0xF5E1EB, 0xCD96B9 },
	{ "鎏金", 0xCDA550, 0xF0D791, 0xA07846 },
	{ "青瓷", 0x7FC8BC, 0xBFE3D0, 0x4E8C96 },
	{ "暮紫", 0x8B6BC7, 0xD0A8E8, 0x4A3A7A },
	{ "赤霄", 0xE05252, 0xF2A07A, 0x8C2F3C },
	{ "雪原", 0xDCE8F2, 0xFFFFFF, 0x9FB4C8 },
}
for i = 1, 10 do
	local col = (i - 1) % 3
	local row = math.floor((i - 1) / 3)
	local b = G.C("TextButton", { Size = UDim2.fromOffset(76, 26), Position = UDim2.fromOffset(4 + col * 82, 730 + row * 30), BackgroundColor3 = G.Glass3, BackgroundTransparency = 0.28, BorderSizePixel = 0, Text = ps[i][1], TextColor3 = G.White, TextSize = 11, Font = G.Font, AutoButtonColor = false }, G.Appear)
	G.Corner(b, 8)
	G.mkStroke(b, 1)
	b.Activated:Connect(function()
		G.SC[1] = G.Hex2C(ps[i][2])
		G.SC[2] = G.Hex2C(ps[i][3])
		G.SC[3] = G.Hex2C(ps[i][4])
		G.applyTheme(G.PickMode, G.SC[1], G.SC[2], G.SC[3])
		G.refreshPreview()
	end)
end
function G.balance()
	local h = {}
	local s = {}
	local v = {}
	local sv = 0
	for i = 1, 3 do
		h[i], s[i], v[i] = Color3.toHSV(G.SC[i])
		sv = sv + v[i]
	end
	local m = sv / 3
	local ms = (s[1] + s[2] + s[3]) / 3
	for i = 1, 3 do
		G.SC[i] = Color3.fromHSV(h[i], math.clamp(s[i] * 0.4 + ms * 0.6, 0.35, 0.95), math.clamp(v[i] * 0.35 + m * 0.65, 0.35, 0.95))
	end
	G.applyTheme(G.PickMode, G.SC[1], G.SC[2], G.SC[3])
end
function G.evenHue()
	local base, s, v = Color3.toHSV(G.SC[1])
	for i = 1, 3 do
		G.SC[i] = Color3.fromHSV((base + (i - 1) / 3) % 1, math.clamp(s, 0.55, 0.9), math.clamp(v, 0.6, 0.95))
	end
	G.applyTheme(3, G.SC[1], G.SC[2], G.SC[3])
end
xb(4, 850, 116, "亮度均衡", function()
	G.balance()
	G.note("漱玉 · 维和", "三色明度已向均值收敛")
end)
xb(132, 850, 116, "色相均分", function()
	G.evenHue()
	G.note("漱玉 · 维和", "三色色相已按 120 度均分")
end)
xb(256, 850, 116, "统一描边", function()
	G.set("StrokeW", 1.2)
	G.set("Corner", 22)
	G.set("Flow", 60)
	G.set("Dir", 1)
end)
print("[SONIC] seg 13 ok")
-- >>>>>>>>>> 第 13 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 14 段开始 <<<<<<<<<<
G.Lbl(G.Appear, { Size = UDim2.new(1, -8, 0, 22), Position = UDim2.fromOffset(4, 888), BackgroundTransparency = 1, Text = "军用雷达 / 红点=其他玩家", TextColor3 = G.White, TextSize = 13, Font = G.Font, TextXAlignment = Enum.TextXAlignment.Left }, 13)
G.Radar = G.C("Frame", { Size = UDim2.fromOffset(180, 180), Position = UDim2.new(0.5, -90, 0, 914), BackgroundColor3 = Color3.fromRGB(6, 20, 12), BorderSizePixel = 0, ClipsDescendants = true }, G.Appear)
G.Corner(G.Radar, 999)
G.mkStroke(G.Radar, 1.5)
for i = 1, 5 do
	local d = 180 - i * 28
	local r = G.C("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.fromOffset(d, d), BackgroundTransparency = 1, BorderSizePixel = 0 }, G.Radar)
	G.Corner(r, 999)
	G.C("UIStroke", { Color = Color3.fromRGB(0, 255, 130), Thickness = 1, Transparency = 0.38 + i * 0.09 }, r)
end
G.C("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.fromOffset(176, 1), BackgroundColor3 = Color3.fromRGB(0, 255, 130), BackgroundTransparency = 0.62, BorderSizePixel = 0 }, G.Radar)
G.C("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.fromOffset(1, 176), BackgroundColor3 = Color3.fromRGB(0, 255, 130), BackgroundTransparency = 0.62, BorderSizePixel = 0 }, G.Radar)
local dr = { "N", "NE", "E", "SE", "S", "SW", "W", "NW" }
for i = 1, 8 do
	local a = math.rad((i - 1) * 45 - 90)
	G.C("TextLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, math.cos(a) * 76, 0.5, math.sin(a) * 76), Size = UDim2.fromOffset(22, 12), BackgroundTransparency = 1, Text = dr[i], TextColor3 = Color3.fromRGB(0, 255, 130), TextSize = 9, Font = Enum.Font.GothamBold }, G.Radar)
	G.C("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, math.cos(a) * 86, 0.5, math.sin(a) * 86), Size = UDim2.fromOffset(4, 2), BackgroundColor3 = Color3.fromRGB(0, 255, 130), BackgroundTransparency = 0.4, BorderSizePixel = 0, Rotation = (i - 1) * 45 }, G.Radar)
end
local dt = { "50", "100", "150", "200" }
for i = 1, 4 do
	G.C("TextLabel", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0.5, 5, 0.5, -i * 21), Size = UDim2.fromOffset(26, 10), BackgroundTransparency = 1, Text = dt[i], TextColor3 = Color3.fromRGB(0, 255, 130), TextSize = 8, Font = Enum.Font.Gotham }, G.Radar)
end
local sd = G.C("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.fromOffset(10, 10), BackgroundColor3 = Color3.fromRGB(0, 200, 255), BorderSizePixel = 0, ZIndex = 4 }, G.Radar)
G.Corner(sd, 5)
G.SelfStroke = G.C("UIStroke", { Color = G.White, Thickness = 1.5 }, sd)
G.RadarLive = G.C("TextLabel", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -6), Size = UDim2.fromOffset(160, 12), BackgroundTransparency = 1, Text = "MUSASHI / MIL RADAR / LIVE", TextColor3 = Color3.fromRGB(0, 255, 130), TextSize = 8, Font = Enum.Font.GothamBold, ZIndex = 4 }, G.Radar)
G.DotLayer = G.C("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 3 }, G.Radar)
G.radarDots = {}
function G.makeDot(p)
	local d = G.C("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(9, 9), BackgroundColor3 = Color3.fromRGB(255, 50, 50), BorderSizePixel = 0, Visible = false }, G.DotLayer)
	G.Corner(d, 5)
	G.C("UIStroke", { Color = Color3.fromRGB(255, 90, 90), Thickness = 3, Transparency = 0.5 }, d)
	G.radarDots[p] = d
end
print("[SONIC] seg 14 ok")
-- >>>>>>>>>> 第 14 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 15 段开始 <<<<<<<<<<
G.Lbl(G.Appear, { Size = UDim2.new(1, -8, 0, 22), Position = UDim2.fromOffset(4, 1104), BackgroundTransparency = 1, Text = "本服玩家 / 点击传送", TextColor3 = G.White, TextSize = 13, Font = G.Font, TextXAlignment = Enum.TextXAlignment.Left }, 13)
G.ListWrap = G.C("Frame", { Size = UDim2.new(1, -8, 0, 60), Position = UDim2.fromOffset(4, 1128), BackgroundTransparency = 1, BorderSizePixel = 0 }, G.Appear)
G.C("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4) }, G.ListWrap)
function G.tp(p)
	pcall(function()
		local t = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
		local m = G.LP.Character and G.LP.Character:FindFirstChild("HumanoidRootPart")
		if t and m and G.LP.Character then
			G.LP.Character:PivotTo(t.CFrame + Vector3.new(0, 3, 0))
		end
	end)
end
function G.rebuild()
	pcall(function()
		for _, c in ipairs(G.ListWrap:GetChildren()) do
			if c:IsA("TextButton") then
				c:Destroy()
			end
		end
		for p, d in pairs(G.radarDots) do
			if not p.Parent then
				d:Destroy()
				G.radarDots[p] = nil
			end
		end
		local n = 0
		local hh = G.State.ListDense == 2 and 22 or 28
		for _, p in ipairs(G.P:GetPlayers()) do
			if p ~= G.LP then
				if not G.radarDots[p] then
					G.makeDot(p)
				end
				n = n + 1
				local b = G.C("TextButton", { Size = UDim2.new(1, 0, 0, hh), BackgroundColor3 = G.Glass3, BackgroundTransparency = 0.28, BorderSizePixel = 0, Text = p.DisplayName .. " (" .. p.Name .. ")", TextColor3 = G.White, TextSize = 12, Font = G.Font, AutoButtonColor = false }, G.ListWrap)
				G.Corner(b, 8)
				b.Activated:Connect(function()
					G.tp(p)
				end)
			end
		end
		G.ListWrap.Size = UDim2.new(1, -8, 0, n * (hh + 4) + 8)
		G.RadarLive.Text = "MUSASHI / LIVE / " .. tostring(n) .. " HOSTILE / " .. tostring(G.State.RadarRange)
		G.refresh()
	end)
end
G.connect(G.P.PlayerAdded, function()
	G.rebuild()
end)
G.connect(G.P.PlayerRemoving, function()
	G.rebuild()
end)
function G.waterMsg(first)
	local t = first and "漱玉 · 初讯" or "漱玉 · 水候"
	local x = first and "李佳君：启后十秒，宜进温汤一盏，以润喉腑、定清神。" or "李佳君：水候又至，约每三十分钟一讯。烦请少饮温水，勿待渴极；宫本武藏同候。"
	G.note(t, x, 8)
end
table.insert(G.step, function(dt)
	if not G.WaterOn then
		return
	end
	G.WaterAcc = (G.WaterAcc or 0) + dt
	if not G.WaterDone then
		if G.WaterAcc >= 10 then
			G.WaterDone = true
			G.WaterAcc = 0
			G.waterMsg(true)
		end
	elseif G.WaterAcc >= 1800 then
		G.WaterAcc = 0
		G.waterMsg(false)
	end
end)
table.insert(G.step, function()
	pcall(function()
		G.SelfStroke.Transparency = 0.2 + 0.6 * (0.5 + 0.5 * math.sin(G.Clock * 3))
		local me = G.LP.Character and G.LP.Character:FindFirstChild("HumanoidRootPart")
		if not me then
			return
		end
		local cap = (G.State.RadarRange or 250) / 250 * 80
		for p, d in pairs(G.radarDots) do
			local t = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
			if t and d and d.Parent then
				local dx = (t.Position.X - me.Position.X) * 0.32
				local dz = (t.Position.Z - me.Position.Z) * 0.32
				local sq = dx * dx + dz * dz
				if sq > cap * cap then
					local k = cap / math.sqrt(sq)
					dx = dx * k
					dz = dz * k
				end
				d.Position = UDim2.new(0.5, dx, 0.5, dz)
				d.Visible = true
			elseif d then
				d.Visible = false
			end
		end
	end)
end)
G.rebuild()
print("[SONIC] seg 15 ok")
-- >>>>>>>>>> 第 15 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 16 段开始 <<<<<<<<<<
function G.hum()
	local c = G.LP.Character
	return c and c:FindFirstChildOfClass("Humanoid")
end
function G.root()
	local c = G.LP.Character
	return c and (c:FindFirstChild("HumanoidRootPart") or c.PrimaryPart)
end
local sc = G.C("Frame", { Size = UDim2.new(1, -8, 0, 232), Position = UDim2.fromOffset(4, 8), BackgroundColor3 = G.Glass2, BackgroundTransparency = 0.16, BorderSizePixel = 0 }, G.ScriptPage)
G.Corner(sc, 12)
G.mkStroke(sc, 1)
G.Lbl(sc, { Size = UDim2.new(1, -16, 0, 20), Position = UDim2.fromOffset(8, 6), BackgroundTransparency = 1, Text = "脚本 / 角色", TextColor3 = G.Accent, TextSize = 12, Font = G.Font, TextXAlignment = Enum.TextXAlignment.Left }, 12)
G.ScrText = G.Lbl(sc, { Size = UDim2.new(1, -16, 0, 30), Position = UDim2.fromOffset(8, 28), BackgroundTransparency = 1, Text = "", TextColor3 = G.Dim, TextSize = 11, Font = G.Font, TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true }, 11)
local function sync()
	pcall(function()
		local h = G.hum()
		G.ScrText.Text = "速度 " .. tostring(h and math.floor(h.WalkSpeed) or G.State.WalkSpeed)
			.. "   跳跃 " .. tostring(h and math.floor(h.JumpPower or h.JumpHeight) or G.State.JumpPower)
			.. "   FOV " .. tostring(G.State.FOV) .. "   重力 " .. tostring(G.State.Gravity)
	end)
end
G.syncScr = sync
local function sb(x, y, w, txt, fn)
	local b = G.C("TextButton", { Size = UDim2.fromOffset(w, 28), Position = UDim2.fromOffset(x, y), BackgroundColor3 = G.Glass3, BackgroundTransparency = 0.28, BorderSizePixel = 0, Text = txt, TextColor3 = G.White, TextSize = 11, Font = G.Font, AutoButtonColor = false }, sc)
	G.Corner(b, 8)
	G.mkStroke(b, 1)
	b.Activated:Connect(function()
		pcall(function()
			fn()
			sync()
		end)
	end)
	return b
end
sb(8, 62, 116, "速度 +8", function()
	local h = G.hum()
	if h then
		h.WalkSpeed = math.clamp(h.WalkSpeed + 8, 0, 200)
		G.set("WalkSpeed", h.WalkSpeed)
	end
end)
sb(132, 62, 116, "速度 -8", function()
	local h = G.hum()
	if h then
		h.WalkSpeed = math.clamp(h.WalkSpeed - 8, 0, 200)
		G.set("WalkSpeed", h.WalkSpeed)
	end
end)
sb(256, 62, 116, "速度 16", function()
	local h = G.hum()
	if h then
		h.WalkSpeed = 16
		G.set("WalkSpeed", 16)
	end
end)
sb(8, 96, 116, "跳跃 +10", function()
	local h = G.hum()
	if h then
		local v = math.clamp((h.JumpPower or 50) + 10, 0, 200)
		pcall(function()
			h.JumpPower = v
		end)
		pcall(function()
			h.JumpHeight = v / 2
		end)
		G.set("JumpPower", v)
	end
end)
sb(132, 96, 116, "跳跃 -10", function()
	local h = G.hum()
	if h then
		local v = math.clamp((h.JumpPower or 50) - 10, 0, 200)
		pcall(function()
			h.JumpPower = v
		end)
		G.set("JumpPower", v)
	end
end)
sb(256, 96, 116, "重置角色", function()
	pcall(function()
		G.LP:LoadCharacter()
	end)
end)
sb(8, 130, 116, "无限跳", function()
	G.set("InfJump", not G.State.InfJump)
	G.note("漱玉 · 脚本", "无限跳 " .. (G.State.InfJump and "开" or "关"))
end)
sb(132, 130, 116, "飞行", function()
	G.set("Fly", not G.State.Fly)
	G.note("漱玉 · 脚本", "飞行 " .. (G.State.Fly and "开 / WASD+空格+Ctrl" or "关"))
end)
sb(256, 130, 116, "穿墙", function()
	G.set("Noclip", not G.State.Noclip)
	G.note("漱玉 · 脚本", "穿墙 " .. (G.State.Noclip and "开" or "关"))
end)
sb(8, 164, 116, "防挂机", function()
	G.set("AntiAFK", not G.State.AntiAFK)
	G.note("漱玉 · 脚本", "防挂机 " .. (G.State.AntiAFK and "开" or "关"))
end)
sb(132, 164, 116, "重生", function()
	local h = G.hum()
	if h then
		h.Health = 0
	end
end)
sb(256, 164, 116, "显示坐标", function()
	local r = G.root()
	if r then
		local p = r.Position
		G.note("漱玉 · 脚本", string.format("%.1f / %.1f / %.1f", p.X, p.Y, p.Z))
	end
end)
sync()
print("[SONIC] seg 16 ok")
-- >>>>>>>>>> 第 16 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 17 段开始 <<<<<<<<<<
local wc = G.C("Frame", { Size = UDim2.new(1, -8, 0, 200), Position = UDim2.fromOffset(4, 252), BackgroundColor3 = G.Glass2, BackgroundTransparency = 0.16, BorderSizePixel = 0 }, G.ScriptPage)
G.Corner(wc, 12)
G.mkStroke(wc, 1)
G.Lbl(wc, { Size = UDim2.new(1, -16, 0, 20), Position = UDim2.fromOffset(8, 6), BackgroundTransparency = 1, Text = "脚本 / 视觉与世界", TextColor3 = G.Accent, TextSize = 12, Font = G.Font, TextXAlignment = Enum.TextXAlignment.Left }, 12)
local function wb(x, y, w, txt, fn)
	local b = G.C("TextButton", { Size = UDim2.fromOffset(w, 28), Position = UDim2.fromOffset(x, y), BackgroundColor3 = G.Glass3, BackgroundTransparency = 0.28, BorderSizePixel = 0, Text = txt, TextColor3 = G.White, TextSize = 11, Font = G.Font, AutoButtonColor = false }, wc)
	G.Corner(b, 8)
	G.mkStroke(b, 1)
	b.Activated:Connect(function()
		pcall(function()
			fn()
			if G.syncScr then
				G.syncScr()
			end
		end)
	end)
	return b
end
wb(8, 32, 116, "玩家高亮", function()
	G.set("ESP", not G.State.ESP)
	G.note("漱玉 · 脚本", "玩家高亮 " .. (G.State.ESP and "开" or "关"))
end)
wb(132, 32, 116, "全图提亮", function()
	G.set("Bright", not G.State.Bright)
	pcall(function()
		G.L.Brightness = G.State.Bright and 3 or 1
		G.L.Ambient = G.State.Bright and Color3.fromRGB(180, 180, 180) or Color3.fromRGB(0, 0, 0)
		G.L.GlobalShadows = not G.State.Bright
	end)
end)
wb(256, 32, 116, "去雾", function()
	G.set("NoFog", not G.State.NoFog)
	pcall(function()
		G.L.FogEnd = G.State.NoFog and 1e6 or 1000
		G.L.FogStart = G.State.NoFog and 1e6 or 0
	end)
end)
wb(8, 66, 116, "FOV +10", function()
	local v = math.clamp(G.State.FOV + 10, 30, 120)
	G.set("FOV", v)
	pcall(function()
		workspace.CurrentCamera.FieldOfView = v
	end)
end)
wb(132, 66, 116, "FOV -10", function()
	local v = math.clamp(G.State.FOV - 10, 30, 120)
	G.set("FOV", v)
	pcall(function()
		workspace.CurrentCamera.FieldOfView = v
	end)
end)
wb(256, 66, 116, "FOV 70", function()
	G.set("FOV", 70)
	pcall(function()
		workspace.CurrentCamera.FieldOfView = 70
	end)
end)
wb(8, 100, 116, "重力档", function()
	local g = G.State.Gravity
	G.set("Gravity", g == 196.2 and 100 or (g == 100 and 0 or (g == 0 and 400 or 196.2)))
	pcall(function()
		workspace.Gravity = G.State.Gravity
	end)
end)
wb(132, 100, 116, "时钟档", function()
	local t = G.State.ClockTime
	G.set("ClockTime", t == 6 and 12 or (t == 12 and 18 or (t == 18 and 22 or 6)))
	pcall(function()
		G.L.ClockTime = G.State.ClockTime
	end)
end)
wb(256, 100, 116, "点击传送", function()
	G.set("ClickTP", not G.State.ClickTP)
	G.note("漱玉 · 脚本", "点击传送 " .. (G.State.ClickTP and "开 / 点地面移动" or "关"))
end)
wb(8, 134, 116, "夜视", function()
	pcall(function()
		G.L.Ambient = Color3.fromRGB(120, 120, 120)
		G.L.OutdoorAmbient = Color3.fromRGB(120, 120, 120)
		G.L.Brightness = 2
	end)
	G.note("漱玉 · 脚本", "环境光已抬升")
end)
wb(132, 134, 116, "恢复世界", function()
	pcall(function()
		G.L.Brightness = 1
		G.L.Ambient = Color3.fromRGB(0, 0, 0)
		G.L.OutdoorAmbient = Color3.fromRGB(70, 70, 70)
		G.L.GlobalShadows = true
		G.L.FogEnd = 1000
		G.L.FogStart = 0
		G.L.ClockTime = 14
		workspace.Gravity = 196.2
		workspace.CurrentCamera.FieldOfView = 70
	end)
	G.set("FOV", 70)
	G.set("Gravity", 196.2)
	G.set("ClockTime", 14)
	G.set("Bright", false)
	G.set("NoFog", false)
	G.note("漱玉 · 脚本", "世界参数已回默认")
end)
wb(256, 134, 116, "关全部", function()
	for _, k in ipairs({ "Fly", "Noclip", "InfJump", "ESP", "AntiAFK", "ClickTP" }) do
		G.State[k] = false
	end
	G.Save()
	G.note("漱玉 · 脚本", "所有开关已关闭")
end)
G.Lbl(wc, { Size = UDim2.new(1, -16, 0, 26), Position = UDim2.fromOffset(8, 168), BackgroundTransparency = 1, Text = "按钮即时生效，状态写进存档；危险与否自行判断，单机自用。", TextColor3 = G.Dim, TextSize = 10, Font = G.Font, TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true }, 10)
print("[SONIC] seg 17 ok")
-- >>>>>>>>>> 第 17 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 18 段开始 <<<<<<<<<<
G.connect(G.UIS.JumpRequest, function()
	if not G.State.InfJump then return end
	pcall(function()
		local h = G.hum()
		if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
	end)
end)
local mouse = G.LP:GetMouse()
G.connect(mouse.Button1Down, function()
	if not G.State.ClickTP then return end
	pcall(function()
		local t = mouse.Target
		local c = G.LP.Character
		if t and c then c:PivotTo(CFrame.new(mouse.Hit.Position + Vector3.new(0, 3, 0))) end
	end)
end)
G.connect(G.LP.Idled, function()
	if not G.State.AntiAFK then return end
	pcall(function()
		local vu = game:GetService("VirtualUser")
		vu:CaptureController()
		vu:ClickButton2(Vector2.new())
	end)
end)
function G.espOne(p)
	pcall(function()
		if p == G.LP or not p.Character then
			return
		end
		if p.Character:FindFirstChild("MS_HL") then
			return
		end
		local h = Instance.new("Highlight")
		h.Name = "MS_HL"
		h.FillColor = G.Accent
		h.OutlineColor = G.White
		h.FillTransparency = 0.65
		h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		h.Parent = p.Character
	end)
end
function G.espClear()
	pcall(function()
		for _, p in ipairs(G.P:GetPlayers()) do
			if p.Character then
				local h = p.Character:FindFirstChild("MS_HL")
				if h then
					h:Destroy()
				end
			end
		end
	end)
end
G.connect(G.P.PlayerAdded, function(p)
	if G.State.ESP then
		task.delay(1, function()
			G.espOne(p)
		end)
	end
end)
table.insert(G.step, function(dt)
	pcall(function()
		local need = G.State.ESP
		if need then
			for _, p in ipairs(G.P:GetPlayers()) do
				G.espOne(p)
			end
			G.espDirty = true
		elseif G.espDirty ~= false then
			G.espClear()
			G.espDirty = false
		end
	end)
	pcall(function()
		if G.State.Noclip and not G.ncConn then
			G.ncConn = G.RS.Stepped:Connect(function()
				pcall(function()
					local c = G.LP.Character
					if not c then
						return
					end
					for _, v in ipairs(c:GetDescendants()) do
						if v:IsA("BasePart") then
							v.CanCollide = false
						end
					end
				end)
			end)
		elseif not G.State.Noclip and G.ncConn then
			G.ncConn:Disconnect()
			G.ncConn = nil
			pcall(function()
				local c = G.LP.Character
				if c then
					for _, v in ipairs(c:GetDescendants()) do
						if v:IsA("BasePart") then
							v.CanCollide = true
						end
					end
				end
			end)
		end
	end)
	pcall(function()
		if not G.State.Fly then
			return
		end
		local r = G.root()
		if not r then
			return
		end
		local cf = workspace.CurrentCamera.CFrame
		local mv = Vector3.new(0, 0, 0)
		if G.UIS:IsKeyDown(Enum.KeyCode.W) then
			mv = mv + cf.LookVector
		end
		if G.UIS:IsKeyDown(Enum.KeyCode.S) then
			mv = mv - cf.LookVector
		end
		if G.UIS:IsKeyDown(Enum.KeyCode.D) then
			mv = mv + cf.RightVector
		end
		if G.UIS:IsKeyDown(Enum.KeyCode.A) then
			mv = mv - cf.RightVector
		end
		local up = 0
		if G.UIS:IsKeyDown(Enum.KeyCode.Space) then
			up = 1
		end
		if G.UIS:IsKeyDown(Enum.KeyCode.LeftControl) then
			up = -1
		end
		mv = Vector3.new(mv.X, 0, mv.Z)
		if mv.Magnitude > 0 then
			mv = mv.Unit
		end
		local sp = G.State.WalkSpeed * 1.6
		r.AssemblyLinearVelocity = Vector3.new(mv.X * sp, up * sp, mv.Z * sp)
	end)
end)
print("[SONIC] seg 18 ok")
-- >>>>>>>>>> 第 18 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 19 段开始 <<<<<<<<<<
local gc = G.C("Frame", { Size = UDim2.new(1, -8, 0, 186), Position = UDim2.fromOffset(4, 8), BackgroundColor3 = G.Glass2, BackgroundTransparency = 0.16, BorderSizePixel = 0 }, G.GenPage)
G.Corner(gc, 12)
G.mkStroke(gc, 1)
G.Lbl(gc, { Size = UDim2.new(1, -16, 0, 20), Position = UDim2.fromOffset(8, 6), BackgroundTransparency = 1, Text = "通用 / 账号与版本", TextColor3 = G.Accent, TextSize = 12, Font = G.Font, TextXAlignment = Enum.TextXAlignment.Left }, 12)
G.Lbl(gc, { Size = UDim2.new(1, -16, 0, 64), Position = UDim2.fromOffset(8, 28), BackgroundTransparency = 1, Text = "用户名    " .. G.LP.Name .. "\n用户ID    " .. tostring(G.LP.UserId) .. "\n构建    " .. G.Build .. "\n存档    musashi_state.json", TextColor3 = G.White, TextSize = 11, Font = G.Font, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true }, 11)
local function gbtn(x, y, w, txt, fn)
	local b = G.C("TextButton", { Size = UDim2.fromOffset(w, 28), Position = UDim2.fromOffset(x, y), BackgroundColor3 = G.Glass3, BackgroundTransparency = 0.28, BorderSizePixel = 0, Text = txt, TextColor3 = G.White, TextSize = 11, Font = G.Font, AutoButtonColor = false }, gc)
	G.Corner(b, 8)
	G.mkStroke(b, 1)
	b.Activated:Connect(function()
		pcall(fn)
	end)
	return b
end
gbtn(8, 96, 116, "复制用户名", function()
	if type(setclipboard) == "function" then
		setclipboard(G.LP.Name)
	end
end)
gbtn(132, 96, 116, "复制用户ID", function()
	if type(setclipboard) == "function" then
		setclipboard(tostring(G.LP.UserId))
	end
end)
gbtn(256, 96, 116, "复制资料", function()
	if type(setclipboard) == "function" then
		setclipboard(string.format("https://www.roblox.com/users/%d/profile", G.LP.UserId))
	end
end)
gbtn(8, 132, 116, "亮度均衡", function()
	G.balance()
	G.note("漱玉 · 通用", "三色明度已收敛")
end)
gbtn(132, 132, 116, "色相均分", function()
	G.evenHue()
	G.note("漱玉 · 通用", "三色已按 120 度均分")
end)
gbtn(256, 132, 116, "重播动画", function()
	G.replay()
end)
local bc = G.C("Frame", { Size = UDim2.new(1, -8, 0, 94), Position = UDim2.fromOffset(4, 206), BackgroundColor3 = G.Glass2, BackgroundTransparency = 0.16, BorderSizePixel = 0 }, G.GenPage)
G.Corner(bc, 12)
G.mkStroke(bc, 1)
G.Lbl(bc, { Size = UDim2.new(1, -16, 0, 20), Position = UDim2.fromOffset(8, 5), BackgroundTransparency = 1, Text = "通用 / 说明", TextColor3 = G.Accent, TextSize = 12, Font = G.Font, TextXAlignment = Enum.TextXAlignment.Left }, 12)
G.Lbl(bc, { Size = UDim2.new(1, -16, 0, 62), Position = UDim2.fromOffset(8, 26), BackgroundTransparency = 1, Text = "脚本页每个按钮直接跑通用 API，失败只跳过不崩主界面。\n外观任何改动即时写盘；配置页「加载配置」把存档写回全部控件。\n提示卡在右下角，最多叠三条，带色条与进度。\n水候为通用补水节奏，按体感调整即可。", TextColor3 = G.White, TextSize = 11, Font = G.Font, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true }, 11)
print("[SONIC] seg 19 ok")
-- >>>>>>>>>> 第 19 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 20 段开始 <<<<<<<<<<
local fc = G.C("Frame", { Size = UDim2.new(1, -8, 0, 288), Position = UDim2.fromOffset(4, 8), BackgroundColor3 = G.Glass2, BackgroundTransparency = 0.16, BorderSizePixel = 0 }, G.CfgPage)
G.Corner(fc, 12)
G.mkStroke(fc, 1)
G.Lbl(fc, { Size = UDim2.new(1, -16, 0, 20), Position = UDim2.fromOffset(8, 6), BackgroundTransparency = 1, Text = "配置 / 存档与档位", TextColor3 = G.Accent, TextSize = 12, Font = G.Font, TextXAlignment = Enum.TextXAlignment.Left }, 12)
G.CfgText = G.Lbl(fc, { Size = UDim2.new(1, -16, 0, 40), Position = UDim2.fromOffset(8, 28), BackgroundTransparency = 1, Text = "", TextColor3 = G.Dim, TextSize = 11, Font = G.Font, TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true }, 11)
local function cbtn(x, y, w, txt, fn)
	local b = G.C("TextButton", { Size = UDim2.fromOffset(w, 28), Position = UDim2.fromOffset(x, y), BackgroundColor3 = G.Glass3, BackgroundTransparency = 0.28, BorderSizePixel = 0, Text = txt, TextColor3 = G.White, TextSize = 11, Font = G.Font, AutoButtonColor = false }, fc)
	G.Corner(b, 8)
	G.mkStroke(b, 1)
	b.Activated:Connect(function()
		pcall(fn)
	end)
	return b
end
function G.syncCfg()
	pcall(function()
		local s = G.State
		G.CfgText.Text = "帧率 " .. tostring(s.RateCap) .. "Hz   流速 " .. tostring(s.Flow)
			.. "   字号 x" .. tostring(s.FontScale) .. "   面板 " .. tostring(s.PanelW) .. "x" .. tostring(s.PanelH)
			.. "\n水候 " .. (s.Water and "开" or "关") .. "   模糊 " .. (s.Blur and "开" or "关")
			.. "   雷达 " .. (s.RadarOn and "开" or "关") .. "   布局 " .. (s.LockLayout and "锁" or "自由")
	end)
end
cbtn(8, 74, 116, "保存配置", function()
	G.Save()
	G.note("漱玉 · 配置", "已写盘，重启自动读回")
	G.syncCfg()
end)
cbtn(132, 74, 116, "加载配置", function()
	G.Load()
	G.applyState()
	G.SC[1] = G.TC[1]
	G.SC[2] = G.TC[2]
	G.SC[3] = G.TC[3]
	G.refreshPreview()
	G.rebuild()
	G.syncCfg()
	G.note("漱玉 · 配置", "存档已写回界面")
end)
cbtn(256, 74, 116, "恢复默认", function()
	G.Reset()
	G.applyState()
	G.SC[1] = G.TC[1]
	G.SC[2] = G.TC[2]
	G.SC[3] = G.TC[3]
	G.refreshPreview()
	G.rebuild()
	G.Save()
	G.syncCfg()
	G.note("漱玉 · 配置", "全部回默认并写盘")
end)
cbtn(8, 108, 116, "帧率档", function()
	local r = G.State.RateCap
	G.set("RateCap", r == 12 and 24 or (r == 24 and 60 or 12))
	G.syncCfg()
end)
cbtn(132, 108, 116, "字号档", function()
	local a = { 0.9, 1.0, 1.1, 1.2 }
	local i = 1
	for j, v in ipairs(a) do
		if v == G.State.FontScale then
			i = j
		end
	end
	G.set("FontScale", a[i % 4 + 1])
	G.syncCfg()
end)
cbtn(256, 108, 116, "水候开关", function()
	G.set("Water", not G.State.Water)
	G.syncCfg()
end)
cbtn(8, 142, 116, "模糊开关", function()
	G.set("Blur", not G.State.Blur)
	G.syncCfg()
end)
cbtn(132, 142, 116, "雷达开关", function()
	G.set("RadarOn", not G.State.RadarOn)
	G.syncCfg()
end)
cbtn(256, 142, 116, "流速归中", function()
	G.set("Flow", 60)
	G.set("Dir", 1)
	G.syncCfg()
end)
cbtn(8, 176, 116, "圆角归一", function()
	G.set("Corner", 22)
	G.syncCfg()
end)
cbtn(132, 176, 116, "描边归一", function()
	G.set("StrokeW", 1.2)
	G.syncCfg()
end)
cbtn(256, 176, 116, "面板归一", function()
	G.set("PanelW", 420)
	G.set("PanelH", 340)
	G.syncCfg()
end)
cbtn(8, 210, 116, "动画重播", function()
	G.replay()
end)
cbtn(132, 210, 116, "动画速度", function()
	local a = G.State.AnimSpeed
	G.set("AnimSpeed", a == 1 and 1.5 or (a == 1.5 and 0.6 or 1))
	G.syncCfg()
end)
cbtn(256, 210, 116, "锁定布局", function()
	G.set("LockLayout", not G.State.LockLayout)
	G.syncCfg()
end)
cbtn(8, 244, 116, "量程档", function()
	local r = G.State.RadarRange
	G.set("RadarRange", r == 100 and 250 or (r == 250 and 500 or 100))
	G.rebuild()
	G.syncCfg()
end)
cbtn(132, 244, 116, "列表密度", function()
	G.set("ListDense", G.State.ListDense == 1 and 2 or 1)
	G.rebuild()
	G.syncCfg()
end)
cbtn(256, 244, 116, "完整退场", G.kill)
G.syncCfg()
print("[SONIC] seg 20 ok")
-- >>>>>>>>>> 第 20 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 21 段开始 <<<<<<<<<<
local hc = G.C("Frame", { Size = UDim2.new(1, -8, 0, 84), Position = UDim2.fromOffset(4, 308), BackgroundColor3 = G.Glass2, BackgroundTransparency = 0.16, BorderSizePixel = 0 }, G.CfgPage)
G.Corner(hc, 12)
G.mkStroke(hc, 1)
G.Lbl(hc, { Size = UDim2.new(1, -16, 0, 20), Position = UDim2.fromOffset(8, 5), BackgroundTransparency = 1, Text = "配置 / 存档机制", TextColor3 = G.Accent, TextSize = 12, Font = G.Font, TextXAlignment = Enum.TextXAlignment.Left }, 12)
G.Lbl(hc, { Size = UDim2.new(1, -16, 0, 52), Position = UDim2.fromOffset(8, 26), BackgroundTransparency = 1, Text = "改任意项即写 musashi_state.json，并同步到执行器环境兜底。\n开机读盘后统一回放；「加载配置」走同一条回放，不再是假按钮。\n文件不可写时仍可同会话读回，跨会话才会丢失。", TextColor3 = G.White, TextSize = 11, Font = G.Font, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true }, 11)
G.SC[1] = G.TC[1]
G.SC[2] = G.TC[2]
G.SC[3] = G.TC[3]
G.applyState()
G.refreshPreview()
G.rebuild()
G.syncCfg()
G.Save()
G.Unload = G.kill
pcall(function()
	if type(getgenv) == "function" then
		getgenv().MUSASHI = G
	end
end)
task.delay(0.6, function()
	pcall(function()
		G.note("漱玉 · 就绪", "宫本武藏已载入，配置已回放；五标签可用。", 6)
	end)
end)
print("[SONIC] seg 21 ok / 宫本武藏 就绪 / 五标签 / 存档已回放")
-- >>>>>>>>>> 第 21 段结束 <<<<<<<<<<
