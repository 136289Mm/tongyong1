-- >>>>>>>>>> 第 01 段开始 <<<<<<<<<<
pcall(function() print("[凤凰] boot 0 / 脚本已执行") end)
local _old = nil
if type(getgenv) == "function" then
	_old = getgenv().FENGHUANG
end
if _old and _old.Unload then
	pcall(_old.Unload)
end
if not game:IsLoaded() then
	game.Loaded:Wait()
end
local P = game:GetService("Players")
local TS = game:GetService("TweenService")
local RS = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local HS = game:GetService("HttpService")
local LP = P.LocalPlayer
S = {}
S.P, S.TS, S.RS, S.UIS, S.HS, S.LP = P, TS, RS, UIS, HS, LP
S.conn, S.buttons, S.skinTargets, S.texts, S.toasts = {}, {}, {}, {}, {}
S.tabItems, S.pages, S.PageH = {}, {}, {}
S.Ready, S.KeyShown, S.Admin = false, false, false
S.captureKey, S.dragWin, S.dragging = nil, nil, nil
S.Font = (function() local ok,f=pcall(function() return Enum.Font.SourceHanSans end); if ok and f then return f end; return Enum.Font.Gotham end)()
S.FontTitle = (function() local ok,f=pcall(function() return Enum.Font.Antique end); if ok and f then return f end; return Enum.Font.Garamond end)()
S.Gothic = S.FontTitle
S.GothicAsset = nil
S.FontMono = (function() local ok,f=pcall(function() return Enum.Font.Code end); if ok and f then return f end; return S.Font end)()
S.Fixed = { Ink=Color3.fromRGB(26,30,44), Sub=Color3.fromRGB(84,92,116), Accent=Color3.fromRGB(162,88,72), Good=Color3.fromRGB(46,138,108), Warn=Color3.fromRGB(180,116,48), Bad=Color3.fromRGB(176,66,80), Dot=Color3.fromRGB(162,88,72) }
S.Def = { Key="", SaveKey=false, Theme="Mist", Skin="Cream", Mode="Moe", Hue=0.58, Val=0.97, Soft=0.18, Corner=14, StrokeW=1, TextScale=1.1, Density=1, Scale=1.0, Layout="Flow", NotifySide="Right", Quiet=false, Watermark=true, Glow=true, Ripple=false, AutoSave=true, Tooltip=true, Compact=false, Bind="RightShift", CommandBind="F2", MoeSweet=0.7, SigmaEdge=0.5, AnimSpeed=1, AnimDur=1.8, ToastMax=3, KeyTries=3, Contrast=1, Perf=false, FX=3, Reduced=false }
S.State = {}
for k, v in pairs(S.Def) do
	S.State[k] = v
end
function S.Load()
	local d = nil
	pcall(function()
		if type(isfile) == "function" and isfile("fenghuang_state.json") and type(readfile) == "function" then
			d = HS:JSONDecode(readfile("fenghuang_state.json"))
		end
	end)
	if type(d) ~= "table" then
		pcall(function()
			if type(getgenv) == "function" then
				d = getgenv().FENGHUANG_STATE
			end
		end)
	end
	if type(d) == "table" then
		for k, v in pairs(d) do
			if S.Def[k] ~= nil then
				S.State[k] = v
			end
		end
	end
end
function S.Save()
	pcall(function()
		if type(writefile) == "function" then
			writefile("fenghuang_state.json", HS:JSONEncode(S.State))
		end
	end)
	pcall(function()
		if type(getgenv) == "function" then
			getgenv().FENGHUANG_STATE = S.State
		end
	end)
end
function S.Reset()
	for k, v in pairs(S.Def) do
		S.State[k] = v
	end
end
S.Load()
function S.C(cls, props, parent)
	local o = Instance.new(cls)
	for k, v in pairs(props) do
		o[k] = v
	end
	if parent then
		o.Parent = parent
	end
	return o
end
function S.Corner(p, r)
	return S.C("UICorner", { CornerRadius = UDim.new(0, r or S.State.Corner) }, p)
end
function S.Stroke(p, th, col, alpha)
	local st = S.C("UIStroke", { Thickness = th or S.State.StrokeW, Color = col or Color3.fromRGB(200, 205, 220), Transparency = alpha or 0 }, p)
	table.insert(S.skinTargets, { obj = st, role = "line" })
	return st
end
function S.Tw(o, props, t, st, dr)
	return TS:Create(o, TweenInfo.new(t or 0.25, st or Enum.EasingStyle.Quart, dr or Enum.EasingDirection.Out), props)
end
function S.Connect(sig, fn)
	local c = sig:Connect(fn)
	table.insert(S.conn, c)
	return c
end
function S.Log(msg)
	if not S.State.Quiet then
		print("[凤凰] " .. tostring(msg))
	end
end
function S.Err(msg) print("[凤凰:错误] " .. tostring(msg)) end
function S.Try(fn, tag) local ok, e = pcall(fn); if not ok then S.Err(tag .. " 失败: " .. tostring(e)) end; return ok end
S.Tk = (type(task) == "table" and type(task.spawn) == "function" and task) or {
	spawn = (type(spawn) == "function" and spawn) or function(fn) coroutine.resume(coroutine.create(fn)) end,
	wait = (type(wait) == "function" and wait) or function() return 0 end,
	delay = (type(delay) == "function" and delay) or function(t, fn) coroutine.resume(coroutine.create(fn)) end,
}
function S.Hex2C(h)
	return Color3.fromRGB(math.floor(h / 65536) % 256, math.floor(h / 256) % 256, h % 256)
end
function S.C2Hex(c)
	return math.floor(c.R * 255 + 0.5) * 65536 + math.floor(c.G * 255 + 0.5) * 256 + math.floor(c.B * 255 + 0.5)
end
function S.PickHost()
	local tries = {}
	pcall(function() if type(gethui) == "function" then local h = gethui(); if h then table.insert(tries, h) end end end)
	pcall(function() local h = LP:FindFirstChildOfClass("PlayerGui"); if h then table.insert(tries, h) end end)
	pcall(function() table.insert(tries, game:GetService("CoreGui")) end)
	for _, h in ipairs(tries) do
		local ok = pcall(function() local p = Instance.new("ScreenGui"); p.Name = "FENGHUANG_PROBE"; p.Parent = h; p:Destroy() end)
		if ok then return h end
	end
end
local Host = S.PickHost()
if not Host then S.Err("宿主探测失败，直挂 CoreGui"); pcall(function() Host = game:GetService("CoreGui") end) end
pcall(function() local o = Host:FindFirstChild("FENGHUANG_UI"); if o then o:Destroy() end end)
S.Host = Host
local sgok, sgerr = pcall(function()
	S.SG = S.C("ScreenGui", { Name = "FENGHUANG_UI", ResetOnSpawn = false, IgnoreGuiInset = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 100 }, Host)
end)
if not sgok then S.Err("ScreenGui 挂载失败: " .. tostring(sgerr)) end
if not S.SG then S.Err("宿主不可用，界面无法创建") end
function S.Seal(k) S.SealAt = k
	pcall(function()
		local ph = S.SG and S.SG:FindFirstChild("SONIC_SealPH"); if k >= 6 and ph then ph:Destroy() end
		if k < 6 and not S.Win then
			local w = S.C("Frame", { Name = "SONIC_SealPH", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.fromOffset(340, 132), BackgroundColor3 = Color3.fromRGB(250, 250, 252), BorderSizePixel = 0, ZIndex = 5 }, S.SG); S.Corner(w, 14); S.C("TextLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "S  O  N  I  C   前缀 " .. tostring(k), TextColor3 = (S.Fixed and S.Fixed.Ink) or Color3.fromRGB(30, 32, 40), TextSize = 15, Font = S.Gothic or Enum.Font.Garamond, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 6 }, w); S.Win = w
		end; if k < 22 and S.Win then S.Win.Visible = true; if S.KeyLayer then S.KeyLayer.Visible = false end end
	end); S.Log("seg " .. string.format("%02d", k) .. " 封口 / 前缀 " .. tostring(k) .. " 可启动")
end
S.Log("seg 01 ok / 宿主 " .. tostring(Host and Host.Name or "nil"))
S.Seal(1)
-- >>>>>>>>>> 第 01 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 02 段开始 <<<<<<<<<<
-- 真机兼容：部分执行器没有 CanvasGroup，降级为 Frame
S.HasCanvas = (function() local ok = pcall(function() local x = Instance.new("CanvasGroup"); x:Destroy() end); return ok end)()
function S.SetGT(o,v) if o then pcall(function() if S.HasCanvas then o.GroupTransparency=v else o.BackgroundTransparency=v end end) end end
if not S.HasCanvas then
	S.Log("boot / CanvasGroup 不可用，已降级 Frame"); local _c,_t = S.C, S.Tw
	function S.C(cls,p,q) if cls=="CanvasGroup" then cls="Frame" end; if p and p.GroupTransparency~=nil then p.BackgroundTransparency=p.GroupTransparency; p.GroupTransparency=nil end; return _c(cls,p,q) end
	function S.Tw(o,p,t,st,dr) if p and p.GroupTransparency~=nil then p.BackgroundTransparency=p.GroupTransparency; p.GroupTransparency=nil end; return _t(o,p,t,st,dr) end
end
S.Skins = {}
S.Skins.Cream = { name = "奶油", side = "Moe", bg = Color3.fromRGB(250, 241, 232), hi = Color3.fromRGB(255, 224, 208), border = Color3.fromRGB(226, 196, 178), radius = 18 }
S.Skins.Sakura = { name = "樱糖", side = "Moe", bg = Color3.fromRGB(255, 235, 243), hi = Color3.fromRGB(255, 205, 224), border = Color3.fromRGB(233, 170, 196), radius = 20 }
S.Skins.Berry = { name = "莓果", side = "Moe", bg = Color3.fromRGB(246, 232, 244), hi = Color3.fromRGB(225, 190, 230), border = Color3.fromRGB(186, 142, 190), radius = 18 }
S.Skins.Cloud = { name = "云绒", side = "Moe", bg = Color3.fromRGB(240, 246, 252), hi = Color3.fromRGB(214, 232, 248), border = Color3.fromRGB(176, 202, 226), radius = 22 }
S.Skins.Titan = { name = "钛黑", side = "Sigma", bg = Color3.fromRGB(232, 236, 240), hi = Color3.fromRGB(198, 208, 218), border = Color3.fromRGB(96, 110, 128), radius = 6 }
S.Skins.Tungsten = { name = "钨钢", side = "Sigma", bg = Color3.fromRGB(226, 232, 236), hi = Color3.fromRGB(186, 200, 210), border = Color3.fromRGB(84, 100, 118), radius = 4 }
S.Skins.Abyss = { name = "深海", side = "Sigma", bg = Color3.fromRGB(224, 234, 240), hi = Color3.fromRGB(176, 200, 214), border = Color3.fromRGB(62, 96, 124), radius = 6 }
S.Skins.Gold = { name = "暗金", side = "Sigma", bg = Color3.fromRGB(240, 234, 220), hi = Color3.fromRGB(220, 202, 164), border = Color3.fromRGB(148, 124, 76), radius = 5 }
S.Themes = {}
S.Themes.Mist = { h = 0.58, s = 0.18, v = 0.97 }
S.Themes.Pearl = { h = 0.92, s = 0.14, v = 0.98 }
S.Themes.Steel = { h = 0.56, s = 0.10, v = 0.95 }
S.Themes.Lilac = { h = 0.75, s = 0.16, v = 0.97 }
S.Themes.Sand = { h = 0.09, s = 0.16, v = 0.98 }
S.Themes.Frost = { h = 0.50, s = 0.13, v = 0.98 }
function S.Palette()
	local h = S.State.Hue
	local s = S.State.Soft
	local v = S.State.Val
	return {
		Bg = Color3.fromHSV(h, s * 0.30, v),
		Card = Color3.fromHSV(h, s * 0.18, math.clamp(v + 0.015, 0, 1)),
		Line = Color3.fromHSV(h, s * 0.55, math.clamp(v - 0.16, 0, 1)),
		Glow = Color3.fromHSV(h, math.clamp(s + 0.35, 0, 1), math.clamp(v - 0.22, 0, 1)),
		Edge = Color3.fromHSV(h, s * 0.70, math.clamp(v - 0.30, 0, 1)),
		Tint = Color3.fromHSV(h, s * 0.90, math.clamp(v - 0.12, 0, 1)),
	}
end
function S.Skin()
	return S.Skins[S.State.Skin] or S.Skins.Cream
end
function S.Paint(o, role)
	table.insert(S.skinTargets, { obj = o, role = role })
	return o
end
function S.ApplyPalette()
	local p = S.Palette()
	local sk = S.Skin()
	for i = #S.skinTargets, 1, -1 do
		local it = S.skinTargets[i]
		pcall(function()
			if not (it.obj and it.obj.Parent) then
				table.remove(S.skinTargets, i)
				return
			end
			local o = it.obj
			if it.role == "bg" then
				o.BackgroundColor3 = p.Bg
			elseif it.role == "card" then
				o.BackgroundColor3 = p.Card
			elseif it.role == "line" then
				if o:IsA("UIStroke") then o.Color = p.Line else o.BackgroundColor3 = p.Line end
			elseif it.role == "edge" then
				o.BackgroundColor3 = p.Edge
			elseif it.role == "glow" then
				o.BackgroundColor3 = p.Glow
			elseif it.role == "tint" then
				o.BackgroundColor3 = p.Tint
			elseif it.role == "btn" then
				o.BackgroundColor3 = sk.bg
				local c = o:FindFirstChildOfClass("UICorner")
				if c then c.CornerRadius = UDim.new(0, sk.radius) end
				local st = o:FindFirstChildOfClass("UIStroke")
				if st then st.Color = sk.border end
			end
		end)
	end
end
function S.ApplyText()
	for i = #S.texts, 1, -1 do
		local it = S.texts[i]
		pcall(function()
			if it.obj and it.obj.Parent then
				it.obj.TextSize = math.max(7, math.floor(it.base * S.State.TextScale + 0.5))
			else
				table.remove(S.texts, i)
			end
		end)
	end
end
function S.Apply()
	S.ApplyPalette()
	S.ApplyText()
	pcall(function()
		if S.WinScale then S.WinScale.Scale = S.State.Scale end
	end)
	pcall(function()
		if S.GlowBar then S.GlowBar.Visible = S.State.Glow end
	end)
	pcall(function()
		if S.Watermark then S.Watermark.Visible = S.State.Watermark end
	end)
	if S.ApplyLayout then
		pcall(S.ApplyLayout)
	end
end
function S.Set(k, v)
	S.State[k] = v
	S.Apply()
	if S.State.AutoSave then S.Save() end
end
function S.SetTheme(name)
	local t = S.Themes[name]
	if not t then return end
	S.State.Theme = name
	S.State.Hue = t.h
	S.State.Soft = t.s
	S.State.Val = t.v
	S.Set("Theme", name)
end
function S.SetSkin(name)
	local sk = S.Skins[name]
	if not sk then return end
	S.State.Skin = name
	S.State.Mode = sk.side
	S.Set("Skin", name)
	S.ApplyPalette()
	if S.SkinLabel then S.SkinLabel.Text = "当前皮肤  " .. sk.name .. " / " .. sk.side end
	S.Notify("SONIC", "按键皮肤已切到 " .. sk.name, "Good")
end
function S.SetHue(h)
	S.State.Hue = h
	S.Set("Hue", h)
end
S.Log("seg 02 ok")
S.Seal(2)
-- >>>>>>>>>> 第 02 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 03 段开始 <<<<<<<<<<
function S.Text(parent, props, base)
	local o = S.C("TextLabel", props, parent)
	table.insert(S.texts, { obj = o, base = base or 11 })
	pcall(function() if props.Font == S.Gothic and S.GothicAsset and Font and Font.new then o.FontFace = Font.new(S.GothicAsset) end end)
	return o
end
function S.Pane(parent, h, title)
	local f = S.C("Frame", { Size = UDim2.new(1, -16, 0, h), BackgroundColor3 = Color3.fromRGB(250, 250, 252), BorderSizePixel = 0, ClipsDescendants = true }, parent)
	S.Paint(f, "card")
	S.Corner(f, S.State.Corner)
	S.Stroke(f, 1, nil, 0.4)
	if title and title ~= "" then
		S.Text(f, { Size = UDim2.new(1, -20, 0, 20), Position = UDim2.fromOffset(10, 7), BackgroundTransparency = 1, Text = title, TextColor3 = S.Fixed.Accent, TextSize = 13, Font = S.FontTitle, TextXAlignment = Enum.TextXAlignment.Left }, 13)
		local ln = S.C("Frame", { Size = UDim2.new(1, -20, 0, 1), Position = UDim2.fromOffset(10, 28), BackgroundColor3 = Color3.fromRGB(210, 214, 226), BorderSizePixel = 0 }, f)
		S.Paint(ln, "line")
	end
	return f
end
function S.Divider(parent, y, word)
	local f = S.C("Frame", { Size = UDim2.new(1, -20, 0, 1), Position = UDim2.fromOffset(10, y), BackgroundColor3 = Color3.fromRGB(210, 214, 226), BorderSizePixel = 0, BackgroundTransparency = 0.3 }, parent)
	S.Paint(f, "line")
	if word and word ~= "" then
		S.Text(parent, { Size = UDim2.new(1, -20, 0, 16), Position = UDim2.fromOffset(10, y - 8), BackgroundTransparency = 1, Text = word, TextColor3 = S.Fixed.Sub, TextSize = 9, Font = S.Font, TextXAlignment = Enum.TextXAlignment.Center }, 9)
	end
	return f
end
function S.Label(parent, pos, w, txt, col, base, font)
	return S.Text(parent, { Position = pos, Size = w, BackgroundTransparency = 1, Text = txt, TextColor3 = col or S.Fixed.Ink, TextSize = base or 11, Font = font or S.Font, TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true }, base or 11)
end
function S.Stat(parent, pos, w, label, value)
	S.Label(parent, pos, UDim2.new(0.5, 0, 0, 20), label, S.Fixed.Sub, 10)
	local v = S.Text(parent, { Position = UDim2.new(0.5, 0, pos.Y.Scale, pos.Y.Offset), Size = UDim2.new(0.5, -6, 0, 20), BackgroundTransparency = 1, Text = tostring(value), TextColor3 = S.Fixed.Accent, TextSize = 11, Font = S.FontMono, TextXAlignment = Enum.TextXAlignment.Right }, 11)
	return v
end
function S.Progress(parent, pos, w, val)
	local bg = S.C("Frame", { Position = pos, Size = UDim2.new(w, 0, 0, 6), BackgroundColor3 = Color3.fromRGB(220, 224, 234), BorderSizePixel = 0 }, parent)
	S.Corner(bg, 3)
	S.Paint(bg, "line")
	local fill = S.C("Frame", { Size = UDim2.new(math.clamp(val, 0, 1), 0, 1, 0), BackgroundColor3 = S.Fixed.Accent, BorderSizePixel = 0 }, bg)
	S.Corner(fill, 3)
	return fill
end
function S.Btn(parent, pos, size, text, fn, tip)
	local b = S.C("TextButton", { Position = pos, Size = size, BackgroundColor3 = Color3.fromRGB(240, 240, 244), BorderSizePixel = 0, Text = text, TextColor3 = S.Fixed.Ink, TextSize = 11, Font = S.Font, AutoButtonColor = false, TextWrapped = true, ZIndex = 5 }, parent)
	S.Corner(b, 16)
	S.C("UIStroke", { Thickness = 1, Color = Color3.fromRGB(210, 214, 226), Transparency = 0 }, b)
	S.Paint(b, "btn")
	table.insert(S.buttons, b)
	if fn then
		b.Activated:Connect(function()
			pcall(fn)
		end)
	end
	if tip and S.Tooltip then
		pcall(function() S.Tooltip(b, tip) end)
	end
	if S.State.Ripple then
		b.MouseEnter:Connect(function()
			pcall(function() S.Tw(b, { BackgroundTransparency = 0.12 }, 0.12):Play() end)
		end)
		b.MouseLeave:Connect(function()
			pcall(function() S.Tw(b, { BackgroundTransparency = 0 }, 0.16):Play() end)
		end)
	end
	return b
end
function S.Section(parent, y, txt)
	S.Text(parent, { Position = UDim2.fromOffset(10, y), Size = UDim2.new(1, -20, 0, 18), BackgroundTransparency = 1, Text = string.upper(txt), TextColor3 = S.Fixed.Accent, TextSize = 11, Font = S.FontTitle, TextXAlignment = Enum.TextXAlignment.Left }, 11)
	local ln = S.C("Frame", { Position = UDim2.fromOffset(10, y + 19), Size = UDim2.new(1, -20, 0, 1), BackgroundColor3 = Color3.fromRGB(210, 214, 226), BorderSizePixel = 0, BackgroundTransparency = 0.4 }, parent)
	S.Paint(ln, "line")
end
function S.Elem(page, h)
	local f = S.C("Frame", { Size = UDim2.new(1, -16, 0, h), BackgroundTransparency = 1, BorderSizePixel = 0 }, page)
	S.PageH[page] = (S.PageH[page] or 0) + h + 8
	page.Size = UDim2.new(1, 0, 0, S.PageH[page])
	return f
end
S.Log("seg 03 ok")
S.Seal(3)
-- >>>>>>>>>> 第 03 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 04 段开始 <<<<<<<<<<
S.Connect(UIS.InputChanged, function(i) if S.dragging then pcall(function() S.dragging(i) end) end end)
S.Connect(UIS.InputEnded, function() S.dragging = nil end)
function S.Tooltip(obj, msg)
	if not S.State.Tooltip then return end
	if not S.TipBox then
		S.TipBox = S.C("CanvasGroup", { Size = UDim2.fromOffset(230, 46), BackgroundColor3 = Color3.fromRGB(250, 250, 252), BackgroundTransparency = 0.04, BorderSizePixel = 0, ZIndex = 500, Visible = false }, S.SG)
		S.Corner(S.TipBox, 8)
		S.Stroke(S.TipBox, 1, nil, 0.3)
		S.TipText = S.Text(S.TipBox, { Size = UDim2.new(1, -16, 1, -8), Position = UDim2.fromOffset(8, 4), BackgroundTransparency = 1, Text = "", TextColor3 = S.Fixed.Ink, TextSize = 10, Font = S.Font, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true, ZIndex = 501 }, 10)
	end
	obj.MouseEnter:Connect(function() pcall(function() S.TipText.Text = msg; S.TipBox.Visible = true end) end)
	obj.MouseLeave:Connect(function() pcall(function() S.TipBox.Visible = false end) end)
	obj.MouseMoved:Connect(function(x, y) pcall(function() local sx=S.SG.AbsoluteSize.X; local sy=S.SG.AbsoluteSize.Y; S.TipBox.Position = UDim2.fromOffset(math.clamp(x+14,4,sx-234), math.clamp(y+16,4,sy-50)) end) end)
end
function S.Toggle(parent, pos, w, label, get, set)
	local b = S.Btn(parent, pos, UDim2.new(w, 0, 0, 28), "", nil, "点击切换 " .. label)
	local function sync()
		pcall(function() b.Text = label .. "   " .. (get() and "● 开" or "○ 关") end)
	end
	b.Activated:Connect(function()
		pcall(function()
			set(not get())
			sync()
		end)
	end)
	sync()
	return b
end
function S.Slider(parent, pos, w, label, get, set, lo, hi)
	local bg = S.C("Frame", { Position = pos, Size = UDim2.new(w, 0, 0, 30), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 4 }, parent)
	S.Text(bg, { Size = UDim2.new(1, 0, 0, 14), Position = UDim2.fromOffset(0, 0), BackgroundTransparency = 1, Text = label, TextColor3 = S.Fixed.Sub, TextSize = 9, Font = S.Font, TextXAlignment = Enum.TextXAlignment.Left }, 9)
	local bar = S.C("Frame", { Position = UDim2.fromOffset(0, 19), Size = UDim2.new(1, -10, 0, 5), BackgroundColor3 = Color3.fromRGB(220, 224, 234), BorderSizePixel = 0 }, bg)
	S.Corner(bar, 3)
	S.Paint(bar, "line")
	local fill = S.C("Frame", { Size = UDim2.new(0.5, 0, 1, 0), BackgroundColor3 = S.Fixed.Accent, BorderSizePixel = 0 }, bar)
	S.Corner(fill, 3)
	local knob = S.C("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(12, 12), BackgroundColor3 = S.Fixed.Accent, BorderSizePixel = 0, ZIndex = 6 }, bar)
	S.Corner(knob, 6)
	S.C("UIStroke", { Thickness = 1, Color = Color3.fromRGB(255, 255, 255) }, knob)
	local val = S.Text(bg, { Position = UDim2.new(1, -64, 0, 0), Size = UDim2.fromOffset(64, 14), BackgroundTransparency = 1, Text = "", TextColor3 = S.Fixed.Accent, TextSize = 9, Font = S.FontMono, TextXAlignment = Enum.TextXAlignment.Right }, 9)
	local function sync()
		pcall(function()
			local t = math.clamp((get() - lo) / (hi - lo), 0, 1)
			fill.Size = UDim2.new(t, 0, 1, 0)
			knob.Position = UDim2.new(t, 0, 0.5, 0)
			val.Text = string.format("%.2f", get())
		end)
	end
	local function upd(x)
		local t = math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
		set(lo + (hi - lo) * t)
		sync()
	end
	bar.InputBegan:Connect(function(i)
		local t = i.UserInputType == Enum.UserInputType.Touch
		local m = i.UserInputType == Enum.UserInputType.MouseButton1
		if t or m then
			upd(i.Position.X)
			S.dragging = function(j)
				local tt = j.UserInputType == Enum.UserInputType.Touch
				local mm = j.UserInputType == Enum.UserInputType.MouseMovement
				if tt or mm then upd(j.Position.X) end
			end
		end
	end)
	sync()
	return bg
end
function S.Dropdown(parent, pos, w, label, options, get, set, multi)
	local b = S.Btn(parent, pos, UDim2.new(w, 0, 0, 28), "", nil, "点击展开 " .. label)
	local function txt()
		local v = get()
		if type(v) == "table" then return label .. "   " .. table.concat(v, ",") end
		return label .. "   " .. tostring(v)
	end
	local function sync() pcall(function() b.Text = txt() end) end
	local function open()
		if S.DropOpen then pcall(function() S.DropOpen:Destroy() end) end
		local hostW = math.floor((type(w) == "number" and w or 0.5) * 380)
		local host = S.C("Frame", { Size = UDim2.fromOffset(hostW, math.min(#options * 26 + 8, 190)), BackgroundColor3 = Color3.fromRGB(250, 250, 252), BorderSizePixel = 0, ZIndex = 450 }, S.SG)
		S.Corner(host, 8)
		S.Stroke(host, 1, nil, 0.2)
		local ap = b.AbsolutePosition
		host.Position = UDim2.fromOffset(math.clamp(ap.X, 4, S.SG.AbsoluteSize.X - 200), math.clamp(ap.Y + 30, 4, S.SG.AbsoluteSize.Y - 200))
		S.DropOpen = host
		local ly = S.C("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2) }, host)
		ly.HorizontalAlignment = Enum.HorizontalAlignment.Center
		for _, op in ipairs(options) do
			local ob = S.Btn(host, UDim2.fromOffset(0, 0), UDim2.new(1, -8, 0, 24), op, function()
				if multi then
					local cur = get()
					if type(cur) ~= "table" then cur = {} end
					local found = false
					for i, v in ipairs(cur) do
						if v == op then table.remove(cur, i) found = true break end
					end
					if not found then table.insert(cur, op) end
					set(cur)
				else
					set(op)
				end
				sync()
				pcall(function() host:Destroy() end)
				S.DropOpen = nil
			end)
			ob.ZIndex = 451
		end
	end
	b.Activated:Connect(function() pcall(open) end)
	sync()
	return b
end
function S.Input(parent, pos, w, label, hint, get, set, numeric)
	local box = S.C("TextBox", { Position = pos, Size = UDim2.new(w, 0, 0, 28), BackgroundColor3 = Color3.fromRGB(246, 247, 250), BorderSizePixel = 0, Text = tostring(get() or ""), PlaceholderText = hint or label, TextColor3 = S.Fixed.Ink, PlaceholderColor3 = S.Fixed.Sub, TextSize = 11, Font = S.FontMono, ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left }, parent)
	S.Corner(box, 8)
	S.C("UIStroke", { Thickness = 1, Color = Color3.fromRGB(210, 214, 226) }, box)
	box.FocusLost:Connect(function()
		pcall(function()
			local v = box.Text
			if numeric then
				local n = tonumber(v)
				if not n then box.Text = tostring(get()); return end
				set(n)
			else
				set(v)
			end
		end)
	end)
	return box
end
function S.Keybind(parent, pos, w, label, get, set)
	local b = S.Btn(parent, pos, UDim2.new(w, 0, 0, 28), "", nil, "点击后按任意键完成绑定")
	local function sync() pcall(function() b.Text = label .. "   " .. tostring(get()) end) end
	b.Activated:Connect(function()
		b.Text = label .. "   [按键中]"
		S.captureKey = function(k)
			set(k)
			S.captureKey = nil
			sync()
		end
	end)
	sync()
	return b
end
S.Log("seg 04 ok")
S.Seal(4)
-- >>>>>>>>>> 第 04 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 05 段开始 <<<<<<<<<<
function S.Notify(title, msg, kind, action)
	kind = kind or "Info"
	local col = S.Fixed.Accent
	if kind == "Good" then col = S.Fixed.Good elseif kind == "Warn" then col = S.Fixed.Warn elseif kind == "Bad" then col = S.Fixed.Bad end
	local side = S.State.NotifySide
	local q = S.C("CanvasGroup", { AnchorPoint = Vector2.new(side == "Left" and 0 or 1, 1), Position = UDim2.new(side == "Left" and 0 or 1, side == "Left" and 16 or 400, 1, -16), Size = UDim2.fromOffset(300, 66), BackgroundColor3 = Color3.fromRGB(250, 250, 252), BackgroundTransparency = 0.03, BorderSizePixel = 0, ZIndex = 400 }, S.SG)
	S.Corner(q, 10)
	S.Stroke(q, 1, nil, 0.25)
	local bar = S.C("Frame", { Size = UDim2.fromOffset(3, 50), Position = UDim2.fromOffset(8, 8), BackgroundColor3 = col, BorderSizePixel = 0 }, q)
	S.Corner(bar, 2)
	S.Text(q, { Position = UDim2.fromOffset(18, 6), Size = UDim2.new(1, -28, 0, 18), BackgroundTransparency = 1, Text = title, TextColor3 = col, TextSize = 11, Font = S.FontTitle, TextXAlignment = Enum.TextXAlignment.Left }, 11)
	S.Text(q, { Position = UDim2.fromOffset(18, 24), Size = UDim2.new(1, -28, 0, 28), BackgroundTransparency = 1, Text = msg, TextColor3 = S.Fixed.Ink, TextSize = 10, Font = S.Font, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true }, 10)
	local line = S.C("Frame", { Position = UDim2.fromOffset(8, 60), Size = UDim2.new(1, -16, 0, 2), BackgroundColor3 = Color3.fromRGB(220, 224, 234), BorderSizePixel = 0 }, q)
	local fill = S.C("Frame", { Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = col, BorderSizePixel = 0 }, line)
	table.insert(S.toasts, 1, q)
	while #S.toasts > (S.State.ToastMax or 3) do
		local old = table.remove(S.toasts)
		pcall(function() old:Destroy() end)
	end
	for i, c in ipairs(S.toasts) do
		pcall(function()
			local y = -16 - (i - 1) * 76
			S.Tw(c, { Position = UDim2.new(side == "Left" and 0 or 1, side == "Left" and 16 or -16, 1, y) }, 0.26, Enum.EasingStyle.Back):Play()
		end)
	end
	S.Tw(fill, { Size = UDim2.new(0, 0, 1, 0) }, 4.5, Enum.EasingStyle.Linear):Play()
	if action then
		local ab = S.Btn(q, UDim2.new(1, -70, 0, 34), UDim2.fromOffset(62, 22), "执行", action)
		ab.ZIndex = 402
	end
	S.Tk.delay(4.6, function()
		pcall(function()
			for i, c in ipairs(S.toasts) do
				if c == q then table.remove(S.toasts, i) break end
			end
			S.Tw(q, { GroupTransparency = 1 }, 0.3):Play()
			S.Tk.delay(0.32, function() pcall(function() q:Destroy() end) end)
		end)
	end)
end
function S.Confirm(msg, onYes)
	local layer = S.C("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 420 }, S.SG)
	local card = S.C("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.fromOffset(300, 130), BackgroundColor3 = Color3.fromRGB(250, 250, 252), BorderSizePixel = 0, ZIndex = 421 }, layer)
	S.Corner(card, 12)
	S.Stroke(card, 1.2, nil, 0.2)
	S.Text(card, { Position = UDim2.fromOffset(14, 12), Size = UDim2.new(1, -28, 0, 22), BackgroundTransparency = 1, Text = "SONIC / 确认", TextColor3 = S.Fixed.Accent, TextSize = 13, Font = S.FontTitle, TextXAlignment = Enum.TextXAlignment.Left }, 13)
	S.Text(card, { Position = UDim2.fromOffset(14, 38), Size = UDim2.new(1, -28, 0, 44), BackgroundTransparency = 1, Text = msg, TextColor3 = S.Fixed.Ink, TextSize = 11, Font = S.Font, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true }, 11)
	S.Btn(card, UDim2.fromOffset(14, 92), UDim2.fromOffset(130, 28), "确定", function()
		pcall(onYes)
		pcall(function() layer:Destroy() end)
	end)
	S.Btn(card, UDim2.fromOffset(156, 92), UDim2.fromOffset(130, 28), "取消", function()
		pcall(function() layer:Destroy() end)
	end)
end
function S.Export()
	return HS:JSONEncode(S.State)
end
function S.Import(str)
	local ok, d = pcall(function() return HS:JSONDecode(str) end)
	if not ok or type(d) ~= "table" then
		S.Notify("SONIC", "配置串无效", "Bad")
		return
	end
	for k, v in pairs(d) do
		if S.Def[k] ~= nil then S.State[k] = v end
	end
	S.Apply()
	S.Save()
	S.Notify("SONIC", "配置串已导入并回放", "Good")
end
function S.FilterTabs(q)
	q = string.lower(q or "")
	for _, it in ipairs(S.tabItems) do
		local hay = string.lower(it.name .. " " .. it.sub .. " " .. (it.short or "") .. " " .. (it.cat or ""))
		it.hit = q == "" or string.find(hay, q, 1, true) ~= nil
	end
	S.ReflowMenu()
end
function S.RunCommand(raw)
	local raw2 = tostring(raw or "")
	local parts = {}
	for w in raw2:gmatch("%S+") do table.insert(parts, w) end
	local c = string.lower(parts[1] or "")
	local a = parts[2] or ""
	if c == "help" or c == "" then
		S.Notify("命令", "help / theme / skin / moe / sigma / save / load / reset / replay / notify / scale / quiet / unload", "Info", function() S.ShowTab("命令") end)
	elseif c == "open" then
		S.OpenMain()
	elseif c == "close" or c == "hide" then
		S.CloseMain()
	elseif c == "theme" then
		S.SetTheme(a); S.Notify("命令", "主题 " .. a, "Good")
	elseif c == "skin" then
		S.SetSkin(a)
	elseif c == "moe" then
		S.Set("Mode", "Moe"); S.SetSkin("Sakura"); S.ShowTab("萌妹专区")
	elseif c == "sigma" then
		S.Set("Mode", "Sigma"); S.SetSkin("Titan"); S.ShowTab("西格玛专区")
	elseif c == "save" then
		S.Save(); S.Notify("命令", "已写盘", "Good")
	elseif c == "load" then
		S.Load(); S.Apply(); S.Notify("命令", "存档已回放", "Good")
	elseif c == "reset" then
		S.Confirm("恢复全部默认？", function() S.Reset(); S.Apply(); S.Save(); S.Notify("命令", "已回默认", "Good") end)
	elseif c == "export" then
		if type(setclipboard) == "function" then setclipboard(S.Export()) end
		S.Notify("命令", "配置串已生成", "Good")
	elseif c == "import" then
		S.Import(a)
	elseif c == "replay" then
		S.BuildIntro()
	elseif c == "notify" then
		S.Notify("命令", table.concat(parts, " ", 2), "Info")
	elseif c == "scale" then
		S.Set("Scale", math.clamp(tonumber(a) or 0.9, 0.6, 1.4))
	elseif c == "quiet" then
		S.Set("Quiet", not S.State.Quiet)
	elseif c == "goto" then
		if S.pages[a] then S.ShowTab(a) end
	elseif c == "unload" then
		S.Unload()
	else
		S.Notify("命令", "未知命令  " .. c, "Warn")
	end
end
function S.Unload()
	pcall(function()
		for _, c in ipairs(S.conn) do c:Disconnect() end
	end)
	pcall(function()
		if S.DropOpen then S.DropOpen:Destroy() end
	end)
	table.clear(S.conn)
	pcall(function() S.SG:Destroy() end)
	pcall(function()
		if type(getgenv) == "function" and getgenv().FENGHUANG == S then getgenv().FENGHUANG = nil end
	end)
	S.Log("Unload ok")
end
S.Log("seg 05 ok")
S.Seal(5)
-- >>>>>>>>>> 第 05 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 06 段开始 <<<<<<<<<<
S.Win = S.C("CanvasGroup", { Name = "MainWindow", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.54, 0), Size = UDim2.fromOffset(540, 350), BackgroundColor3 = Color3.fromRGB(248, 249, 252), BackgroundTransparency = 0.02, BorderSizePixel = 0, Visible = true, Active = true, GroupTransparency = 1, ZIndex = 10 }, S.SG)
S.Paint(S.Win, "bg")
S.Corner(S.Win, 18)
S.Stroke(S.Win, 1.2, nil, 0.25)
S.WinScale = S.C("UIScale", { Scale = S.State.Scale }, S.Win)
S.GlowBar = S.C("Frame", { Size = UDim2.new(1, -24, 0, 2), Position = UDim2.fromOffset(12, 0), BackgroundColor3 = Color3.fromRGB(180, 200, 230), BorderSizePixel = 0, ZIndex = 11 }, S.Win)
S.Paint(S.GlowBar, "glow")
local top = S.C("Frame", { Size = UDim2.new(1, 0, 0, 52), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 12 }, S.Win)
S.Text(top, { Position = UDim2.fromOffset(14, 6), Size = UDim2.fromOffset(230, 24), BackgroundTransparency = 1, Text = "S O N I C", TextColor3 = S.Fixed.Ink, TextSize = 22, Font = S.FontTitle, TextXAlignment = Enum.TextXAlignment.Left }, 22)
S.Text(top, { Position = UDim2.fromOffset(15, 30), Size = UDim2.fromOffset(230, 14), BackgroundTransparency = 1, Text = "沉 底   /   2.0", TextColor3 = S.Fixed.Sub, TextSize = 8, Font = S.FontMono, TextXAlignment = Enum.TextXAlignment.Left }, 8)
S.Search = S.C("TextBox", { Position = UDim2.new(0.5, -70, 0, 12), Size = UDim2.fromOffset(140, 26), BackgroundColor3 = Color3.fromRGB(244, 246, 250), BorderSizePixel = 0, Text = "", PlaceholderText = "搜分类 / 短名", PlaceholderColor3 = S.Fixed.Sub, TextColor3 = S.Fixed.Ink, TextSize = 10, Font = S.Font, ClearTextOnFocus = false }, top)
S.Corner(S.Search, 8)
S.C("UIStroke", { Thickness = 1, Color = Color3.fromRGB(214, 218, 230) }, S.Search)
S.Connect(S.Search:GetPropertyChangedSignal("Text"), function()
	pcall(function() S.FilterTabs(S.Search.Text) end)
end)
S.Btn(top, UDim2.new(1, -150, 0, 12), UDim2.fromOffset(42, 26), "命令", function() S.ShowTab("命令") end, "打开命令面板")
S.Btn(top, UDim2.new(1, -102, 0, 12), UDim2.fromOffset(42, 26), "收起", function() S.Minimize() end, "折叠为顶栏")
S.Btn(top, UDim2.new(1, -54, 0, 12), UDim2.fromOffset(42, 26), "关闭", function() S.CloseMain() end, "隐藏窗口，按绑定键呼出")
S.Short = { ["首页"]="首页", ["萌妹专区"]="萌妹", ["西格玛专区"]="西格玛", ["按键皮肤"]="皮肤", ["颜色配置"]="颜色", ["UI 组件"]="组件", ["配置"]="配置", ["命令"]="命令", ["更新日志"]="日志", ["关于"]="关于", ["配色方案"]="方案", ["UI 指数"]="指数", ["动效"]="动效", ["源甲"]="源甲", ["源乙"]="源乙" }
S.Alias = {} for k, v in pairs(S.Short) do S.Alias[v] = k end
S.Groups = { { "总览", { "首页" } }, { "性格", { "萌妹专区", "西格玛专区" } }, { "外观", { "颜色配置", "配色方案", "按键皮肤", "动效" } }, { "工具", { "UI 组件", "命令" } }, { "源", { "源甲", "源乙" } }, { "系统", { "配置", "UI 指数", "更新日志", "关于" } } }
S.Collapsed, S.MenuHeads = {}, nil
S.TabBar = S.C("Frame", { Position = UDim2.fromOffset(10, 58), Size = UDim2.fromOffset(132, 258), BackgroundColor3 = Color3.fromRGB(244, 246, 250), BorderSizePixel = 0, ZIndex = 12 }, S.Win)
S.Paint(S.TabBar, "card")
S.Corner(S.TabBar, 12)
S.Stroke(S.TabBar, 1, nil, 0.4)
S.TabList = S.C("ScrollingFrame", { Position = UDim2.fromOffset(4, 4), Size = UDim2.new(1, -8, 1, -8), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 2, CanvasSize = UDim2.fromOffset(0, 0), ZIndex = 13 }, S.TabBar)
S.C("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 3), HorizontalAlignment = Enum.HorizontalAlignment.Center }, S.TabList)
S.TopBar = top
S.Watermark = S.Text(S.TabBar, { Position = UDim2.fromOffset(8, 234), Size = UDim2.new(1, -16, 0, 20), BackgroundTransparency = 1, Text = "SONIC  /  凤凰", TextColor3 = S.Fixed.Sub, TextSize = 8, Font = S.FontTitle }, 8)
S.Body = S.C("Frame", { Position = UDim2.fromOffset(150, 58), Size = UDim2.new(1, -160, 1, -88), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 12 }, S.Win)
S.Rows = S.C("ScrollingFrame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = S.Fixed.Sub, CanvasSize = UDim2.fromOffset(0, 0), ScrollingEnabled = true, ZIndex = 13 }, S.Body)
S.C("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 0), HorizontalAlignment = Enum.HorizontalAlignment.Center }, S.Rows)
local foot = S.C("Frame", { Position = UDim2.new(0, 10, 1, -26), Size = UDim2.new(1, -20, 0, 20), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 12 }, S.Win)
S.Foot = foot
local fl = S.C("Frame", { Size = UDim2.new(1, 0, 0, 1), Position = UDim2.fromOffset(0, 0), BackgroundColor3 = Color3.fromRGB(214, 218, 230), BorderSizePixel = 0, BackgroundTransparency = 0.5 }, foot)
S.Paint(fl, "line")
local dot = S.C("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 4), Size = UDim2.fromOffset(6, 6), BackgroundColor3 = S.Fixed.Dot, BorderSizePixel = 0 }, foot)
S.Corner(dot, 3)
S.Status = S.Text(foot, { Position = UDim2.fromOffset(12, 4), Size = UDim2.new(1, -140, 0, 14), BackgroundTransparency = 1, Text = "", TextColor3 = S.Fixed.Sub, TextSize = 9, Font = S.Font, TextXAlignment = Enum.TextXAlignment.Left }, 9)
S.Text(foot, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 4), Size = UDim2.fromOffset(120, 14), BackgroundTransparency = 1, Text = "v3.0 / SONIC", TextColor3 = S.Fixed.Sub, TextSize = 9, Font = S.FontMono, TextXAlignment = Enum.TextXAlignment.Right }, 9)
function S.AddTab(name, sub, idx)
	local page = S.C("Frame", { Size = UDim2.new(1, 0, 0, 0), BackgroundTransparency = 1, BorderSizePixel = 0 }, nil)
	S.C("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 8), HorizontalAlignment = Enum.HorizontalAlignment.Center }, page)
	S.pages[name] = page
	S.PageH[page] = 0
	local short = S.Short[name] or name
	local mini = string.match(sub, "^%s*([^/]+)") or sub
	mini = string.match(mini, "^%s*(.-)%s*$") or mini
	local b = S.C("TextButton", { Size = UDim2.new(1, -8, 0, 30), BackgroundColor3 = Color3.fromRGB(246, 247, 250), BorderSizePixel = 0, Text = "", TextColor3 = S.Fixed.Ink, TextSize = 11, Font = S.Font, AutoButtonColor = false, ZIndex = 14 }, S.TabList)
	S.Corner(b, 8)
	local t1 = S.Text(b, { Position = UDim2.fromOffset(10, 2), Size = UDim2.new(1, -20, 0, 15), BackgroundTransparency = 1, Text = string.format("%02d   %s", idx, short), TextColor3 = S.Fixed.Ink, TextSize = 10, Font = S.Font, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 15 }, 10)
	local t2 = S.Text(b, { Position = UDim2.fromOffset(10, 17), Size = UDim2.new(1, -20, 0, 11), BackgroundTransparency = 1, Text = mini, TextColor3 = S.Fixed.Sub, TextSize = 8, Font = S.FontMono, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 15 }, 8)
	local mark = S.C("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 2, 0.5, 0), Size = UDim2.fromOffset(2, 18), BackgroundColor3 = S.Fixed.Accent, BorderSizePixel = 0, Visible = false, ZIndex = 16 }, b)
	S.Corner(mark, 1)
	b.Activated:Connect(function() pcall(function() S.ShowTab(name) end) end)
	pcall(function() S.Tooltip(b, name .. "  /  " .. sub) end)
	table.insert(S.tabItems, { name = name, sub = sub, short = short, btn = b, mark = mark, t1 = t1, t2 = t2 })
	return page
end
function S.ShowTab(name)
	name = S.Alias[name] or name
	local page = S.pages[name]
	if not page then return end
	for _, p in pairs(S.pages) do p.Parent = nil end
	page.Parent = S.Rows
	S.Rows.CanvasSize = UDim2.fromOffset(0, (S.PageH[page] or 0) + 24)
	S.Rows.CanvasPosition = Vector2.new(0, 0)
	S.curTab = name
	for _, it in ipairs(S.tabItems) do
		pcall(function() it.mark.Visible = (it.name == name) end)
	end
	pcall(function() S.Status.Text = (S.Short[name] or name) .. "  /  绑定 " .. tostring(S.State.Bind) .. "  /  命令 " .. tostring(S.State.CommandBind) end)
end
function S.ReflowMenu()
	if not S.MenuHeads then return end
	local h = 6
	for _, g in ipairs(S.MenuHeads) do
		local open, any = not S.Collapsed[g.cat], false
		for _, it in ipairs(g.items) do if it.hit == nil then it.hit = true end; if it.hit and open then any = true end end
		g.head.Parent = any and S.TabList or nil
		if any then h = h + 19 end
		for _, it in ipairs(g.items) do
			local show = it.hit and open
			it.btn.Parent = show and S.TabList or nil
			if show then h = h + 33 end
		end
	end
	S.TabList.CanvasSize = UDim2.fromOffset(0, h + 6)
end
function S.ToggleGroup(cat) S.Collapsed[cat] = not S.Collapsed[cat]; S.ReflowMenu() end
function S.BuildMenu()
	if S.MenuHeads then for _, g in ipairs(S.MenuHeads) do pcall(function() g.head:Destroy() end) end end
	S.MenuHeads = {}
	local byName = {}
	for _, it in ipairs(S.tabItems) do byName[it.name] = it end
	local order = 0
	for gi, g in ipairs(S.Groups) do
		local cat = g[1]
		local head = S.C("TextButton", { Size = UDim2.new(1, -8, 0, 16), BackgroundTransparency = 1, BorderSizePixel = 0, Text = "", AutoButtonColor = false, ZIndex = 14 }, S.TabList)
		S.Text(head, { Position = UDim2.fromOffset(10, 1), Size = UDim2.new(1, -20, 0, 14), BackgroundTransparency = 1, Text = string.format("%d   %s   ·", gi, cat), TextColor3 = S.Fixed.Sub, TextSize = 8, Font = S.FontTitle, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 15 }, 8)
		local bar = S.C("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 2, 0.5, 0), Size = UDim2.fromOffset(2, 10), BackgroundColor3 = S.Fixed.Accent, BorderSizePixel = 0, ZIndex = 15 }, head); S.Corner(bar, 1)
		order = order + 1; head.LayoutOrder = order
		local items = {}
		for _, nm in ipairs(g[2]) do
			local it = byName[nm]
			if it then order = order + 1; it.btn.LayoutOrder = order; it.btn.Parent = S.TabList; it.cat = cat; table.insert(items, it) end
		end
		head.Activated:Connect(function() pcall(function() S.ToggleGroup(cat) end) end)
		table.insert(S.MenuHeads, { head = head, items = items, cat = cat })
	end
	S.ReflowMenu()
end
function S.OpenMain()
	S.Win.Visible = true
	S.SetGT(S.Win, 1)
	S.Tw(S.Win, { GroupTransparency = 0 }, 0.32):Play()
	S.Ready = true
	pcall(function() S.Notify("SONIC", "已就绪 · 配置已回放 · 卡密通过", "Good") end)
end
function S.CloseMain()
	S.Tw(S.Win, { GroupTransparency = 1 }, 0.22):Play()
	S.Tk.delay(0.24, function() pcall(function() S.Win.Visible = false end) end)
end
S.Tk.delay(2.2, function()
	pcall(function()
		if not S.Ready and not S.KeyShown then
			S.Win.Visible = true
			S.SetGT(S.Win, 0)
			if S.SealAt and S.SealAt < 22 then S.Log("前缀模式：主窗直出（校验门按设计不弹）") else S.Err("启动看门狗：主窗已强制显示（校验门未弹出）") end
		end
	end)
end)
S.Log("seg 06 ok")
S.Seal(6)
-- >>>>>>>>>> 第 06 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 07 段开始 <<<<<<<<<<
S.KEY = "196203"
function S.BuildIntro()
	pcall(function() if S.Gate and S.Gate.Parent then S.Gate:Destroy() end end)
	if S.State.Perf or S.State.Reduced then
		S.Gate = nil
		S.Try(S.ShowKey, "ShowKey")
		return
	end
	local sp = S.State.AnimSpeed or 1
	local dur = (S.State.AnimDur or 1.8) / 1.8
	local fx = math.clamp(math.floor(S.State.FX or 3), 1, 3)
	local function w(t) S.Tk.wait(math.max(0.02, t / sp * dur)) end
	local layer = S.C("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, Active = false, ZIndex = 210 }, S.SG)
	S.Gate, S.Intro = layer, layer
	S.KeyShown = false
	local card = S.C("CanvasGroup", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.47, 0), Size = UDim2.fromOffset(430, 176), BackgroundColor3 = Color3.fromRGB(250, 250, 252), BackgroundTransparency = 0.02, GroupTransparency = 1, BorderSizePixel = 0, ZIndex = 211 }, layer)
	S.Corner(card, 18)
	S.Stroke(card, 1.1, nil, 0.22)
	local halo = S.C("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.30, 0), Size = UDim2.fromOffset(24, 24), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 212 }, card)
	S.Corner(halo, 999)
	local rip = {}
	for i = 1, fx do
		local r = S.C("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.30, 0), Size = UDim2.fromOffset(18, 18), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 212 }, card)
		S.Corner(r, 999)
		S.C("UIStroke", { Thickness = 1.4, Color = S.Fixed.Accent, Transparency = 0.35 }, r)
		rip[i] = r
	end
	local mark = S.Text(card, { Position = UDim2.fromOffset(16, 54), Size = UDim2.new(1, -32, 0, 48), BackgroundTransparency = 1, Text = "S  O  N  I  C", TextColor3 = S.Fixed.Ink, TextSize = 34, Font = S.Gothic, TextTransparency = 1, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 213 }, 34)
	local band = S.C("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 108), Size = UDim2.fromOffset(0, 2), BackgroundColor3 = S.Fixed.Accent, BorderSizePixel = 0, ZIndex = 213 }, card)
	S.Corner(band, 1)
	S.C("UIGradient", { Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, S.Fixed.Accent), ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 255, 255)), ColorSequenceKeypoint.new(1, S.Fixed.Accent) }) }, band)
	local sub = S.Text(card, { Position = UDim2.fromOffset(16, 118), Size = UDim2.new(1, -32, 0, 16), BackgroundTransparency = 1, Text = "代 号   ·   凤 凰", TextColor3 = S.Fixed.Sub, TextSize = 10, Font = S.FontMono, TextTransparency = 1, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 213 }, 10)
	local dots = {}
	for i = 1, 3 do
		local d = S.C("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, (i - 2) * 14, 0, 146), Size = UDim2.fromOffset(5, 5), BackgroundColor3 = S.Fixed.Accent, BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 213 }, card)
		S.Corner(d, 3)
		dots[i] = d
	end
	S.Tw(card, { GroupTransparency = 0 }, 0.28):Play()
	w(0.10)
	S.Tw(mark, { TextTransparency = 0 }, 0.34, Enum.EasingStyle.Quart):Play()
	S.Tw(band, { Size = UDim2.fromOffset(340, 2) }, 0.42, Enum.EasingStyle.Quart):Play()
	for i = 1, fx do
		local j = i
		S.Tk.delay(0.09 * (j - 1), function()
			pcall(function()
				S.Tw(rip[j], { Size = UDim2.fromOffset(96, 96) }, 0.52, Enum.EasingStyle.Quad):Play()
				local st = rip[j]:FindFirstChildOfClass("UIStroke")
				if st then S.Tw(st, { Transparency = 1 }, 0.52):Play() end
			end)
		end)
	end
	for i = 1, 3 do
		local j = i
		S.Tk.delay(0.07 * (j - 1), function() pcall(function() S.Tw(dots[j], { BackgroundTransparency = 0 }, 0.20):Play() end) end)
	end
	S.Tw(sub, { TextTransparency = 0 }, 0.26):Play()
	w(0.52)
	S.Tw(card, { Position = UDim2.new(0.5, 0, 0.495, 0) }, 0.26, Enum.EasingStyle.Quad):Play()
	w(0.16)
	S.Tw(card, { GroupTransparency = 1 }, 0.30, Enum.EasingStyle.Quad):Play()
	w(0.30)
	pcall(function() layer:Destroy() end)
	S.Gate, S.Intro = nil, nil
	S.Try(S.ShowKey, "ShowKey")
end
function S.ShowKey()
	if S.Ready or S.KeyShown then return end
	S.KeyShown = true
	pcall(function() if S.KeyLayer and S.KeyLayer.Parent then S.KeyLayer:Destroy() end end)
	local layer = S.C("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, Active = false, ZIndex = 220 }, S.SG)
	S.KeyLayer = layer
	local card = S.C("CanvasGroup", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.53, 0), Size = UDim2.fromOffset(348, 222), BackgroundColor3 = Color3.fromRGB(250, 250, 252), BackgroundTransparency = 0.02, GroupTransparency = 1, BorderSizePixel = 0, ZIndex = 221 }, layer)
	S.Corner(card, 16)
	S.Stroke(card, 1.1, nil, 0.22)
	S.Text(card, { Position = UDim2.fromOffset(16, 14), Size = UDim2.new(1, -32, 0, 30), BackgroundTransparency = 1, Text = "S O N I C", TextColor3 = S.Fixed.Ink, TextSize = 24, Font = S.Gothic, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 222 }, 24)
	S.Text(card, { Position = UDim2.fromOffset(16, 44), Size = UDim2.new(1, -32, 0, 14), BackgroundTransparency = 1, Text = "A C C E S S   /   一 次 比 对", TextColor3 = S.Fixed.Sub, TextSize = 9, Font = S.FontMono, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 222 }, 9)
	local ln = S.C("Frame", { Position = UDim2.fromOffset(16, 62), Size = UDim2.new(1, -32, 0, 1), BackgroundColor3 = Color3.fromRGB(214, 218, 230), BackgroundTransparency = 0.5, BorderSizePixel = 0, ZIndex = 222 }, card)
	S.Paint(ln, "line")
	local box = S.C("TextBox", { Position = UDim2.fromOffset(16, 80), Size = UDim2.new(1, -32, 0, 36), BackgroundColor3 = Color3.fromRGB(244, 246, 250), BorderSizePixel = 0, Text = "", PlaceholderText = "输入访问码", PlaceholderColor3 = S.Fixed.Sub, TextColor3 = S.Fixed.Ink, TextSize = 14, Font = S.FontMono, ClearTextOnFocus = false, ZIndex = 222 }, card)
	S.Corner(box, 8)
	S.C("UIStroke", { Thickness = 1, Color = Color3.fromRGB(210, 214, 226) }, box)
	S.KeyBox = box
	S.KeyHint = S.Text(card, { Position = UDim2.fromOffset(16, 120), Size = UDim2.new(1, -32, 0, 16), BackgroundTransparency = 1, Text = "", TextColor3 = S.Fixed.Sub, TextSize = 9, Font = S.FontMono, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 222 }, 9)
	S.Btn(card, UDim2.fromOffset(16, 140), UDim2.new(1, -32, 0, 32), "进 入", function() S.CheckKey(box.Text) end, "校验后进入主界面")
	S.Text(card, { Position = UDim2.fromOffset(16, 184), Size = UDim2.new(1, -32, 0, 14), BackgroundTransparency = 1, Text = "李佳(yuh5710t)   ·   SONIC 3.0   ·   凤凰", TextColor3 = S.Fixed.Sub, TextSize = 8, Font = S.Font, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 222 }, 8)
	S.Tw(card, { GroupTransparency = 0, Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.fromOffset(360, 230) }, 0.36, Enum.EasingStyle.Quart):Play()
end
function S.CheckKey(real)
	if tostring(real or "") ~= S.KEY then
		pcall(function()
			if S.KeyBox then S.KeyBox.Text = "" end
			if S.KeyHint then S.KeyHint.Text = "未通过 · 请重新输入" end
		end)
		return
	end
	S.Try(function()
		if S.KeyLayer and S.KeyLayer.Parent then
			local c = S.KeyLayer:FindFirstChildOfClass("CanvasGroup")
			if c then S.Tw(c, { GroupTransparency = 1, Position = UDim2.new(0.5, 0, 0.47, 0) }, 0.28, Enum.EasingStyle.Quad):Play() end
		end
	end, "KeyFade")
	S.Tk.delay(0.30, function()
		pcall(function() if S.KeyLayer and S.KeyLayer.Parent then S.KeyLayer:Destroy() end end)
		S.KeyLayer = nil
		S.Try(S.OpenMain, "OpenMain")
	end)
end
S.Log("seg 07 ok / 动画层与门锁层已分离")
S.Seal(7)
-- >>>>>>>>>> 第 07 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 08 段开始 <<<<<<<<<<
local pg = S.AddTab("首页", "Home / 状态与快捷", 1)
do
	local e = S.Elem(pg, 86)
	local c = S.Pane(e, 86, "SONIC  /  凤凰")
	S.Label(c, UDim2.fromOffset(12, 34), UDim2.new(1, -24, 0, 44), "高洁其名，沉静其形。亮雾为底、衬线为骨、细线为脉；不铺黑、不堆特效。菜单功能色锁定，换肤只改结构与底彩。", S.Fixed.Ink, 10)
end
do
	local e = S.Elem(pg, 96)
	local c = S.Pane(e, 96, "运行时 / Runtime")
	S.Stat(c, UDim2.fromOffset(12, 34), 0, "账号", S.LP.Name)
	S.Stat(c, UDim2.fromOffset(12, 56), 0, "用户 ID", S.LP.UserId)
	S.Stat(c, UDim2.fromOffset(12, 78), 0, "版本号", "1.4")
end
do
	local e = S.Elem(pg, 74)
	local c = S.Pane(e, 74, "配置状态 / State")
	S.Progress(c, UDim2.fromOffset(12, 38), 0.95, 0.72)
	S.Label(c, UDim2.fromOffset(12, 52), UDim2.new(1, -24, 0, 16), "存档 fenghuang_state.json  ·  自动保存  ·  开机回放", S.Fixed.Sub, 9)
end
do
	local e = S.Elem(pg, 86)
	local c = S.Pane(e, 86, "快捷 / Quick")
	S.Btn(c, UDim2.fromOffset(12, 34), UDim2.new(0.5, -16, 0, 28), "换一套主题", function()
		local names = { "Mist", "Pearl", "Steel", "Lilac", "Sand", "Frost" }
		local i = 1
		for j, n in ipairs(names) do if n == S.State.Theme then i = j end end
		S.SetTheme(names[i % 6 + 1])
	end)
	S.Btn(c, UDim2.new(0.5, 4, 0, 34), UDim2.new(0.5, -16, 0, 28), "随机皮肤", function()
		local ks = { "Cream", "Sakura", "Berry", "Cloud", "Titan", "Tungsten", "Abyss", "Gold" }
		S.SetSkin(ks[math.random(1, #ks)])
	end)
	S.Btn(c, UDim2.fromOffset(12, 66), UDim2.new(0.5, -16, 0, 24), "重播加载动画", function() S.BuildIntro() end)
	S.Btn(c, UDim2.new(0.5, 4, 0, 66), UDim2.new(0.5, -16, 0, 24), "命令面板", function() S.ShowTab("命令") end)
end
do
	local e = S.Elem(pg, 58)
	local c = S.Pane(e, 58, "提示 / Tip")
	S.Label(c, UDim2.fromOffset(12, 32), UDim2.new(1, -24, 0, 22), "右键唤出菜单 · F2 命令 · RightShift 呼出 · 顶部搜索框实时过滤目录", S.Fixed.Sub, 9)
end
S.Log("seg 08 ok")
S.Seal(8)
-- >>>>>>>>>> 第 08 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 09 段开始 <<<<<<<<<<
local pg = S.AddTab("萌妹专区", "Moe / 软甜圆润", 2)
S.MoePage = pg
do
	local e = S.Elem(pg, 66)
	local c = S.Pane(e, 66, "萌妹专区 / Pastel Ward")
	S.Label(c, UDim2.fromOffset(12, 32), UDim2.new(1, -24, 0, 30), "奶油 · 樱糖 · 莓果 · 云绒。大圆角、暖底、柔边，按键皮肤一键整套切换。", S.Fixed.Ink, 10)
end
do
	local e = S.Elem(pg, 92)
	local c = S.Pane(e, 92, "皮肤 / 四套")
	local ks = { "Cream", "Sakura", "Berry", "Cloud" }
	for i, k in ipairs(ks) do
		local x = 12 + ((i - 1) % 2) * 0
		local col = (i - 1) % 2
		local row = math.floor((i - 1) / 2)
		S.Btn(c, UDim2.new(0.5 * col, x, 0, 34 + row * 30), UDim2.new(0.5, -16, 0, 26), S.Skins[k].name, function() S.SetSkin(k) end, "萌妹皮肤 " .. k)
	end
end
do
	local e = S.Elem(pg, 82)
	local c = S.Pane(e, 82, "甜度 / Sweetness")
	S.Slider(c, UDim2.fromOffset(12, 34), 0.94, "柔度 Soft", function() return S.State.Soft end, function(v) S.Set("Soft", v) end, 0.05, 0.5)
	S.Slider(c, UDim2.fromOffset(12, 66), 0.94, "甜度 Moe", function() return S.State.MoeSweet end, function(v) S.Set("MoeSweet", v) end, 0, 1)
end
do
	local e = S.Elem(pg, 86)
	local c = S.Pane(e, 86, "结构 / Shape")
	S.Toggle(c, UDim2.fromOffset(12, 34), 0.46, "柔光带", function() return S.State.Glow end, function(v) S.Set("Glow", v) end)
	S.Toggle(c, UDim2.new(0.5, 4, 0, 34), 0.46, "圆润", function() return S.State.Corner >= 16 end, function(v) S.Set("Corner", v and 22 or 8) end)
	S.Btn(c, UDim2.fromOffset(12, 66), UDim2.new(0.5, -16, 0, 24), "圆角 +4", function() S.Set("Corner", math.clamp(S.State.Corner + 4, 6, 30)) end)
	S.Btn(c, UDim2.new(0.5, 4, 0, 66), UDim2.new(0.5, -16, 0, 24), "字号 +", function() S.Set("TextScale", math.clamp(S.State.TextScale + 0.1, 0.8, 1.4)) end)
end
do
	local e = S.Elem(pg, 92)
	local c = S.Pane(e, 92, "色相样本 / 点一下定起点")
	local hs = { 0.95, 0.02, 0.10, 0.45, 0.58, 0.72, 0.30, 0.86 }
	for i, h in ipairs(hs) do
		local col = (i - 1) % 4
		local row = math.floor((i - 1) / 4)
		local b = S.Btn(c, UDim2.new(0.25 * col, 12, 0, 34 + row * 30), UDim2.new(0.25, -16, 0, 24), "●", function()
			S.SetHue(h)
			S.Notify("萌妹专区", "色相已定 " .. string.format("%.2f", h), "Good")
		end)
		b.BackgroundColor3 = Color3.fromHSV(h, 0.45, 0.92)
	end
end
do
	local e = S.Elem(pg, 54)
	local c = S.Pane(e, 54, "一键萌化 / Preset")
	S.Btn(c, UDim2.fromOffset(12, 32), UDim2.new(1, -24, 0, 26), "整套应用：樱糖 + 圆润 + 柔光 + 甜度拉满", function()
		S.State.Mode = "Moe"
		S.State.Corner = 22
		S.State.Glow = true
		S.State.MoeSweet = 0.9
		S.SetSkin("Sakura")
		S.SetTheme("Pearl")
		S.Apply()
		S.Save()
		S.Notify("萌妹专区", "整套已应用并写盘", "Good")
	end)
end
S.Log("seg 09 ok")
S.Seal(9)
-- >>>>>>>>>> 第 09 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 10 段开始 <<<<<<<<<<
local pg = S.AddTab("西格玛专区", "Sigma / 冷硬克制", 3)
S.SigmaPage = pg
do
	local e = S.Elem(pg, 66)
	local c = S.Pane(e, 66, "西格玛专区 / Cold Ward")
	S.Label(c, UDim2.fromOffset(12, 32), UDim2.new(1, -24, 0, 30), "钛黑 · 钨钢 · 深海 · 暗金。锐角、冷线、低饱和，底仍是亮雾，不做大黑块。", S.Fixed.Ink, 10)
end
do
	local e = S.Elem(pg, 92)
	local c = S.Pane(e, 92, "皮肤 / 四套")
	local ks = { "Titan", "Tungsten", "Abyss", "Gold" }
	for i, k in ipairs(ks) do
		local col = (i - 1) % 2
		local row = math.floor((i - 1) / 2)
		S.Btn(c, UDim2.new(0.5 * col, 12, 0, 34 + row * 30), UDim2.new(0.5, -16, 0, 26), S.Skins[k].name, function() S.SetSkin(k) end, "西格玛皮肤 " .. k)
	end
end
do
	local e = S.Elem(pg, 82)
	local c = S.Pane(e, 82, "锐度 / Edge")
	S.Slider(c, UDim2.fromOffset(12, 34), 0.94, "锐边 Strength", function() return S.State.SigmaEdge end, function(v) S.Set("SigmaEdge", v) end, 0, 1)
	S.Slider(c, UDim2.fromOffset(12, 66), 0.94, "明度 Value", function() return S.State.Val end, function(v) S.Set("Val", v) end, 0.80, 1)
end
do
	local e = S.Elem(pg, 86)
	local c = S.Pane(e, 86, "结构 / Discipline")
	S.Toggle(c, UDim2.fromOffset(12, 34), 0.46, "极简", function() return S.State.Compact end, function(v) S.Set("Compact", v) end)
	S.Toggle(c, UDim2.new(0.5, 4, 0, 34), 0.46, "锐角", function() return S.State.Corner <= 8 end, function(v) S.Set("Corner", v and 6 or 14) end)
	S.Btn(c, UDim2.fromOffset(12, 66), UDim2.new(0.5, -16, 0, 24), "描边 +", function() S.Set("StrokeW", math.clamp(S.State.StrokeW + 0.5, 0.5, 3)) end)
	S.Btn(c, UDim2.new(0.5, 4, 0, 66), UDim2.new(0.5, -16, 0, 24), "密度 +", function() S.Set("Density", math.clamp(S.State.Density + 1, 1, 3)) end)
end
do
	local e = S.Elem(pg, 92)
	local c = S.Pane(e, 92, "冷色样本 / Steel Swatches")
	local hs = { 0.55, 0.58, 0.62, 0.50, 0.66, 0.70, 0.48, 0.10 }
	for i, h in ipairs(hs) do
		local col = (i - 1) % 4
		local row = math.floor((i - 1) / 4)
		local b = S.Btn(c, UDim2.new(0.25 * col, 12, 0, 34 + row * 30), UDim2.new(0.25, -16, 0, 24), "◆", function()
			S.SetHue(h)
			S.Notify("西格玛专区", "冷色相已定 " .. string.format("%.2f", h), "Info")
		end)
		b.BackgroundColor3 = Color3.fromHSV(h, 0.20, 0.82)
	end
end
do
	local e = S.Elem(pg, 54)
	local c = S.Pane(e, 54, "一键西格玛 / Preset")
	S.Btn(c, UDim2.fromOffset(12, 32), UDim2.new(1, -24, 0, 26), "整套应用：钛黑 + 锐角 + 极简 + 冷钢", function()
		S.State.Mode = "Sigma"
		S.State.Corner = 6
		S.State.Compact = true
		S.State.SigmaEdge = 0.8
		S.SetSkin("Titan")
		S.SetTheme("Steel")
		S.Apply()
		S.Save()
		S.Notify("西格玛专区", "整套已应用并写盘", "Info")
	end)
end
S.Log("seg 10 ok")
S.Seal(10)
-- >>>>>>>>>> 第 10 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 11 段开始 <<<<<<<<<<
local pg = S.AddTab("按键皮肤", "Skins / 8 套可换", 4)
do
	local e = S.Elem(pg, 72)
	local c = S.Pane(e, 72, "按键皮肤 / Button Skins")
	S.SkinLabel = S.Label(c, UDim2.fromOffset(12, 32), UDim2.new(1, -24, 0, 18), "", S.Fixed.Accent, 10, S.FontMono)
	S.Label(c, UDim2.fromOffset(12, 52), UDim2.new(1, -24, 0, 16), "皮肤只改底彩 / 圆角 / 描边，菜单功能色不动。", S.Fixed.Sub, 9)
end
do
	local e = S.Elem(pg, 132)
	local c = S.Pane(e, 132, "全部皮肤 / 两类性格")
	local ks = { "Cream", "Sakura", "Berry", "Cloud", "Titan", "Tungsten", "Abyss", "Gold" }
	for i, k in ipairs(ks) do
		local col = (i - 1) % 2
		local row = math.floor((i - 1) / 2)
		local sk = S.Skins[k]
		local b = S.Btn(c, UDim2.new(0.5 * col, 12, 0, 34 + row * 24), UDim2.new(0.5, -16, 0, 22), string.format("%s / %s", sk.name, sk.side), function()
			S.SetSkin(k)
			if S.SkinLabel then S.SkinLabel.Text = "当前皮肤  " .. sk.name .. " / " .. sk.side end
		end, "套用 " .. k)
		b.BackgroundColor3 = sk.bg
	end
end
do
	local e = S.Elem(pg, 74)
	local c = S.Pane(e, 74, "预览 / Live Preview")
	S.PreviewBtn = S.Btn(c, UDim2.fromOffset(12, 34), UDim2.new(1, -24, 0, 30), "这颗按钮就是当前皮肤的样子 · 点我弹提示", function()
		S.Notify("按键皮肤", "当前 " .. S.Skin().name .. " / " .. S.Skin().side, "Good")
	end, "皮肤实时预览")
end
do
	local e = S.Elem(pg, 66)
	local c = S.Pane(e, 66, "操作 / Actions")
	S.Btn(c, UDim2.fromOffset(12, 34), UDim2.new(0.5, -16, 0, 26), "随机一套", function()
		local ks = { "Cream", "Sakura", "Berry", "Cloud", "Titan", "Tungsten", "Abyss", "Gold" }
		S.SetSkin(ks[math.random(1, #ks)])
	end)
	S.Btn(c, UDim2.new(0.5, 4, 0, 34), UDim2.new(0.5, -16, 0, 26), "恢复奶油", function() S.SetSkin("Cream") end)
end
do
	local e = S.Elem(pg, 62)
	local c = S.Pane(e, 62, "皮肤 / 跳转")
	S.Btn(c, UDim2.fromOffset(12, 32), UDim2.new(1, -24, 0, 26), "打开配色方案", function() S.ShowTab("配色方案") end)
end
S.Log("seg 11 ok")
S.Seal(11)
-- >>>>>>>>>> 第 11 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 12 段开始 <<<<<<<<<<
local pg = S.AddTab("颜色配置", "Colors / HSV 与预设", 5)
do
	local e = S.Elem(pg, 116)
	local c = S.Pane(e, 116, "连续配色 / HSV")
	S.Slider(c, UDim2.fromOffset(12, 34), 0.94, "色相 Hue", function() return S.State.Hue end, function(v) S.Set("Hue", v) end, 0, 1)
	S.Slider(c, UDim2.fromOffset(12, 66), 0.94, "明度 Value", function() return S.State.Val end, function(v) S.Set("Val", v) end, 0.75, 1)
	S.Slider(c, UDim2.fromOffset(12, 98), 0.94, "柔度 Soft", function() return S.State.Soft end, function(v) S.Set("Soft", v) end, 0.02, 0.6)
end
do
	local e = S.Elem(pg, 62)
	local c = S.Pane(e, 62, "十六进制 / Hex")
	S.HexInput = S.Input(c, UDim2.fromOffset(12, 32), 0.58, "hex", "#RRGGBB", function() return "#" .. string.format("%06X", S.C2Hex(S.Palette().Bg)) end, function(v)
		local h = tostring(v):gsub("#", "")
		local n = tonumber(h, 16)
		if n then
			local col = S.Hex2C(n)
			local hh, ss, vv = Color3.toHSV(col)
			S.State.Hue = hh
			S.State.Soft = math.clamp(ss, 0.02, 0.6)
			S.State.Val = math.clamp(vv, 0.75, 1)
			S.Set("Hue", S.State.Hue)
			S.Notify("颜色配置", "HEX 已导入", "Good")
		else
			S.Notify("颜色配置", "格式应为 #RRGGBB", "Bad")
		end
	end, false)
	S.Btn(c, UDim2.new(0.62, 0, 0, 32), UDim2.new(0.38, -12, 0, 28), "复制当前色", function()
		if type(setclipboard) == "function" then setclipboard("#" .. string.format("%06X", S.C2Hex(S.Palette().Bg))) end
	end)
end
do
	local e = S.Elem(pg, 92)
	local c = S.Pane(e, 92, "六套预设 / Themes")
	local ns = { "Mist", "Pearl", "Steel", "Lilac", "Sand", "Frost" }
	for i, n in ipairs(ns) do
		local col = (i - 1) % 3
		local row = math.floor((i - 1) / 3)
		local b = S.Btn(c, UDim2.new(0.3333 * col, 12, 0, 34 + row * 30), UDim2.new(0.3333, -16, 0, 26), n, function() S.SetTheme(n) end)
		b.BackgroundColor3 = Color3.fromHSV(S.Themes[n].h, S.Themes[n].s, S.Themes[n].v)
	end
end
do
	local e = S.Elem(pg, 66)
	local c = S.Pane(e, 66, "均衡 / Balance")
	S.Btn(c, UDim2.fromOffset(12, 34), UDim2.new(0.5, -16, 0, 26), "亮度收敛", function()
		S.Set("Val", 0.95)
		S.Set("Soft", 0.16)
		S.Notify("颜色配置", "明度与柔度已向中值收敛", "Good")
	end)
	S.Btn(c, UDim2.new(0.5, 4, 0, 34), UDim2.new(0.5, -16, 0, 26), "色相互补", function()
		S.Set("Hue", (S.State.Hue + 0.5) % 1)
		S.Notify("颜色配置", "已跳到互补色相", "Good")
	end)
end
do
	local e = S.Elem(pg, 72)
	local c = S.Pane(e, 72, "主题串 / Export & Import")
	S.Btn(c, UDim2.fromOffset(12, 34), UDim2.new(0.5, -16, 0, 26), "导出配置串", function()
		if type(setclipboard) == "function" then setclipboard(S.Export()) end
		S.Notify("颜色配置", "配置串已生成", "Good")
	end)
	S.Btn(c, UDim2.new(0.5, 4, 0, 34), UDim2.new(0.5, -16, 0, 26), "导入并回放", function()
		S.Import(S.HexInput.Text)
	end)
end
S.Log("seg 12 ok")
S.Seal(12)
-- >>>>>>>>>> 第 12 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 13 段开始 <<<<<<<<<<
local pg = S.AddTab("UI 组件", "Widgets / 必备与高级", 6)
do
	local e = S.Elem(pg, 76)
	local c = S.Pane(e, 76, "开关 / Toggle & Checkbox")
	S.Toggle(c, UDim2.fromOffset(12, 34), 0.46, "示例开关", function() return S.State.Glow end, function(v) S.Set("Glow", v) end)
	S.Toggle(c, UDim2.new(0.5, 4, 0, 34), 0.46, "静默模式", function() return S.State.Quiet end, function(v) S.Set("Quiet", v) end)
end
do
	local e = S.Elem(pg, 66)
	local c = S.Pane(e, 66, "滑条 / Slider")
	S.Slider(c, UDim2.fromOffset(12, 34), 0.94, "界面缩放 Scale", function() return S.State.Scale end, function(v) S.Set("Scale", v) end, 0.6, 1.4)
end
do
	local e = S.Elem(pg, 82)
	local c = S.Pane(e, 82, "下拉 / Dropdown & Multi")
	S.Dropdown(c, UDim2.fromOffset(12, 34), 0.46, "排版", { "Flow", "Compact", "Grid" }, function() return S.State.Layout end, function(v) S.Set("Layout", v) end, false)
	S.MultiSel = { "Tabs" }
	S.Dropdown(c, UDim2.new(0.5, 4, 0, 34), 0.46, "通知位", { "Right", "Left" }, function() return S.MultiSel end, function(v)
		S.MultiSel = v
		if #v > 0 then S.Set("NotifySide", v[#v]) end
	end, true)
end
do
	local e = S.Elem(pg, 80)
	local c = S.Pane(e, 80, "输入 / Input 与键位 / Keybind")
	S.Input(c, UDim2.fromOffset(12, 34), 0.46, "数值", "仅数字", function() return S.State.Corner end, function(v) S.Set("Corner", math.clamp(v, 6, 30)) end, true)
	S.Keybind(c, UDim2.new(0.5, 4, 0, 34), 0.46, "呼出键", function() return S.State.Bind end, function(v) S.Set("Bind", v) end)
end
do
	local e = S.Elem(pg, 72)
	local c = S.Pane(e, 72, "进度 / Stat / Divider")
	S.Progress(c, UDim2.fromOffset(12, 36), 0.94, 0.64)
	S.Stat(c, UDim2.fromOffset(12, 48), 0, "组件数", "17 类")
	S.Divider(c, 68, "SEPARATOR")
end
do
	local e = S.Elem(pg, 92)
	local c = S.Pane(e, 92, "通知 / Notify 四型")
	local ks = { "Info", "Good", "Warn", "Bad" }
	for i, k in ipairs(ks) do
		local col = (i - 1) % 2
		local row = math.floor((i - 1) / 2)
		S.Btn(c, UDim2.new(0.5 * col, 12, 0, 34 + row * 30), UDim2.new(0.5, -16, 0, 26), k .. " 提示", function()
			S.Notify("SONIC", k .. " 型通知演示 · 带进度线与动作按钮", k, function() S.ShowTab("命令") end)
		end)
	end
end
do
	local e = S.Elem(pg, 86)
	local c = S.Pane(e, 86, "高级 / Tooltip · Confirm · Context")
	S.Btn(c, UDim2.fromOffset(12, 34), UDim2.new(0.5, -16, 0, 26), "悬停提示", function() S.Notify("组件", "把鼠标停在这颗按钮上看 Tooltip", "Info") end, "Tooltip 边缘自适应，绝不出屏")
	S.Btn(c, UDim2.new(0.5, 4, 0, 34), UDim2.new(0.5, -16, 0, 26), "确认弹窗", function() S.Confirm("演示一次确认弹窗？", function() S.Notify("组件", "已确认", "Good") end) end)
	S.Btn(c, UDim2.fromOffset(12, 66), UDim2.new(1, -24, 0, 24), "在主窗空白处点右键唤出菜单", function() S.Notify("组件", "右键菜单：在窗口内点鼠标右键", "Info") end)
end
S.Log("seg 13 ok")
S.Seal(13)
-- >>>>>>>>>> 第 13 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 14 段开始 <<<<<<<<<<
local pg = S.AddTab("配置", "Config / 存档与档位", 7)
do
	local e = S.Elem(pg, 86)
	local c = S.Pane(e, 86, "存档 / SaveManager")
	S.Btn(c, UDim2.fromOffset(12, 34), UDim2.new(0.3333, -16, 0, 26), "保存", function() S.Save(); S.Notify("配置", "已写盘，重启自动读回", "Good") end)
	S.Btn(c, UDim2.new(0.3333, 4, 0, 34), UDim2.new(0.3333, -16, 0, 26), "加载", function() S.Load(); S.Apply(); S.Notify("配置", "存档已写回界面", "Good") end)
	S.Btn(c, UDim2.new(0.6666, 8, 0, 34), UDim2.new(0.3333, -16, 0, 26), "回默认", function() S.Confirm("恢复全部默认？", function() S.Reset(); S.Apply(); S.Save(); S.Notify("配置", "已回默认并写盘", "Good") end) end)
	S.Btn(c, UDim2.fromOffset(12, 64), UDim2.new(0.5, -16, 0, 22), "导出配置串", function() if type(setclipboard) == "function" then setclipboard(S.Export()) end end)
	S.Btn(c, UDim2.new(0.5, 4, 0, 64), UDim2.new(0.5, -16, 0, 22), "导入配置串", function() S.Import(S.CfgInput and S.CfgInput.Text or "") end)
end
do
	local e = S.Elem(pg, 58)
	local c = S.Pane(e, 58, "配置串 / JSON")
	S.CfgInput = S.Input(c, UDim2.fromOffset(12, 32), 0.94, "config", "粘贴配置串后点上方的导入", function() return "" end, function() end, false)
end
do
	local e = S.Elem(pg, 104)
	local c = S.Pane(e, 104, "开关 / Flags")
	S.Toggle(c, UDim2.fromOffset(12, 34), 0.46, "自动保存", function() return S.State.AutoSave end, function(v) S.Set("AutoSave", v) end)
	S.Toggle(c, UDim2.new(0.5, 4, 0, 34), 0.46, "静默模式", function() return S.State.Quiet end, function(v) S.Set("Quiet", v) end)
	S.Toggle(c, UDim2.fromOffset(12, 64), 0.46, "水印", function() return S.State.Watermark end, function(v) S.Set("Watermark", v) end)
	S.Toggle(c, UDim2.new(0.5, 4, 0, 64), 0.46, "顶线光带", function() return S.State.Glow end, function(v) S.Set("Glow", v) end)
end
do
	local e = S.Elem(pg, 104)
	local c = S.Pane(e, 104, "档位 / Presets")
	S.Btn(c, UDim2.fromOffset(12, 34), UDim2.new(0.3333, -16, 0, 26), "缩放档", function()
		local a = { 0.7, 0.8, 0.9, 1.0, 1.2 }
		local i = 1
		for j, v in ipairs(a) do if v == S.State.Scale then i = j end end
		S.Set("Scale", a[i % 5 + 1])
	end)
	S.Btn(c, UDim2.new(0.3333, 4, 0, 34), UDim2.new(0.3333, -16, 0, 26), "字号档", function() S.Set("TextScale", math.clamp(S.State.TextScale + 0.1, 0.8, 1.4)) end)
	S.Btn(c, UDim2.new(0.6666, 8, 0, 34), UDim2.new(0.3333, -16, 0, 26), "布局档", function()
		local a = { "Flow", "Compact", "Grid" }
		local i = 1
		for j, v in ipairs(a) do if v == S.State.Layout then i = j end end
		S.Set("Layout", a[i % 3 + 1])
	end)
	S.Btn(c, UDim2.fromOffset(12, 64), UDim2.new(0.3333, -16, 0, 26), "通知侧", function() S.Set("NotifySide", S.State.NotifySide == "Right" and "Left" or "Right") end)
	S.Btn(c, UDim2.new(0.3333, 4, 0, 64), UDim2.new(0.3333, -16, 0, 26), "密度档", function() S.Set("Density", S.State.Density % 3 + 1) end)
	S.Btn(c, UDim2.new(0.6666, 8, 0, 64), UDim2.new(0.3333, -16, 0, 26), "描边档", function() S.Set("StrokeW", math.clamp(S.State.StrokeW + 0.5, 0.5, 3)) end)
end
do
	local e = S.Elem(pg, 72)
	local c = S.Pane(e, 72, "键位 / Keybinds")
	S.Keybind(c, UDim2.fromOffset(12, 34), 0.46, "呼出", function() return S.State.Bind end, function(v) S.Set("Bind", v) end)
	S.Keybind(c, UDim2.new(0.5, 4, 0, 34), 0.46, "命令", function() return S.State.CommandBind end, function(v) S.Set("CommandBind", v) end)
end
do
	local e = S.Elem(pg, 54)
	local c = S.Pane(e, 54, "生命周期 / Lifecycle")
	S.Btn(c, UDim2.fromOffset(12, 32), UDim2.new(1, -24, 0, 26), "完整退场 / Unload（断连接·清表·销毁）", function() S.Confirm("确定卸载 凤凰？", S.Unload) end)
end
S.Log("seg 14 ok")
S.Seal(14)
-- >>>>>>>>>> 第 14 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 15 段开始 <<<<<<<<<<
local pg = S.AddTab("命令", "Commands / 指令列表", 8)
do
	local e = S.Elem(pg, 84)
	local c = S.Pane(e, 84, "命令面板 / 指令输入")
	S.CmdInput = S.Input(c, UDim2.fromOffset(12, 34), 0.68, "cmd", "输入命令后回车，例如 theme Pearl", function() return "" end, function(v) S.RunCommand(v) end, false)
	S.Btn(c, UDim2.new(0.70, 4, 0, 34), UDim2.new(0.30, -16, 0, 28), "执行", function() S.RunCommand(S.CmdInput.Text) end)
	S.Label(c, UDim2.fromOffset(12, 62), UDim2.new(1, -24, 0, 16), "F2 也可唤出 · 输入框回车即执行 · 支持参数", S.Fixed.Sub, 9)
end
do
	local e = S.Elem(pg, 124)
	local c = S.Pane(e, 124, "基础指令 / 列表")
	S.Label(c, UDim2.fromOffset(12, 32), UDim2.new(1, -24, 0, 88), "help  打开 / 关闭 / 收起\nopen · close · hide · goto 页面名\ntheme 名称 · skin 名称 · moe · sigma\nsave · load · reset · export · import 串\nnotify 文本 · scale 0.9 · quiet · replay · unload", S.Fixed.Ink, 9, S.FontMono)
end
do
	local e = S.Elem(pg, 118)
	local c = S.Pane(e, 118, "门锁 / 纯校验")
	S.Label(c, UDim2.fromOffset(12, 32), UDim2.new(1, -24, 0, 82), "卡密只做一次比对，通过即进入主界面。\n无附加指令 · 无权限分级 · 不联网 · 不记录。\n命令面板走 F2，与门锁无关；动画可在「UI 指数」页重播。", S.Fixed.Ink, 9, S.FontMono)
end
do
	local e = S.Elem(pg, 92)
	local c = S.Pane(e, 92, "一键 / Shortcuts")
	S.Btn(c, UDim2.fromOffset(12, 34), UDim2.new(0.5, -16, 0, 26), "整套萌化", function() S.RunCommand("moe") end)
	S.Btn(c, UDim2.new(0.5, 4, 0, 34), UDim2.new(0.5, -16, 0, 26), "整套西格玛", function() S.RunCommand("sigma") end)
	S.Btn(c, UDim2.fromOffset(12, 64), UDim2.new(0.5, -16, 0, 24), "重播动画", function() S.RunCommand("replay") end)
	S.Btn(c, UDim2.new(0.5, 4, 0, 64), UDim2.new(0.5, -16, 0, 24), "回到首页", function() S.ShowTab("首页") end)
end
S.Log("seg 15 ok")
S.Seal(15)
-- >>>>>>>>>> 第 15 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 16 段开始 <<<<<<<<<<
local pg = S.AddTab("更新日志", "Changelog / 2.1", 9)
do
	local e = S.Elem(pg, 148)
	local c = S.Pane(e, 148, "Changelog / 2.1")
	S.Label(c, UDim2.fromOffset(12, 32), UDim2.new(1, -24, 0, 112), "2.1  目录重排：5 类分组 + 短标签 + 可折叠 + 搜索联动；\n     1.4  改名 凤凰；主窗缩到 540x350 并加 UIScale 档；\n     全部页面改流式布局 + 手动 Canvas，右侧不再溢出；\n     重做加载动画，亮雾薄板、衬线字、细线与三点，无黑幕；\n     校验门精简为纯门锁：一次比对，过就进；\n     新增萌妹 / 西格玛两类性格专区与 8 套按键皮肤；\n     补齐搜索、命令面板、右键菜单、Tooltip、Confirm、四型通知。\n1.3  修 nil 调用导致整份不启动；\n1.2  亮雾替换大黑底；1.1  双栏与换肤；1.0  首版。", S.Fixed.Ink, 9, S.FontMono)
end
local pg2 = S.AddTab("关于", "Credits / 署名", 10)
do
	local e = S.Elem(pg2, 108)
	local c = S.Pane(e, 108, "凤凰 / 沉底")
	S.Label(c, UDim2.fromOffset(12, 32), UDim2.new(1, -24, 0, 72), "作者  李佳(yuh5710t)\n代号  沉底  ·  英文名 凤凰\n气质  高洁 / 萌妹 / 正太 / 暗影哥特连笔\n实现  纯原生 Instance.new，零外链零图片零常驻帧回调", S.Fixed.Ink, 10)
end
do
	local e = S.Elem(pg2, 104)
	local c = S.Pane(e, 104, "组件清单 / 参考开源 UI 惯例")
	S.Label(c, UDim2.fromOffset(12, 32), UDim2.new(1, -24, 0, 68), "Window / Tab / Section / Divider / Label / Paragraph\nButton / Toggle / Checkbox / Slider / Dropdown / MultiDropdown\nInput / Keybind / ColorPicker(HSV+Hex) / Progress / Stat\nNotify(四型+动作) / Tooltip / ContextMenu / Confirm\nSearch / CommandPalette / KeySystem / SaveManager / ThemeManager", S.Fixed.Sub, 9, S.FontMono)
end
function S.ApplyLayout()
	pcall(function()
		local pad = S.State.Layout == "Compact" and 2 or (S.State.Layout == "Grid" and 12 or 8)
		for _, p in pairs(S.pages) do
			local ly = p:FindFirstChildOfClass("UIListLayout")
			if ly then ly.Padding = UDim.new(0, pad * S.State.Density) end
		end
	end)
end
S.Win.InputBegan:Connect(function(i)
	local t = i.UserInputType == Enum.UserInputType.Touch
	local m = i.UserInputType == Enum.UserInputType.MouseButton1
	if (t or m) and i.Position.Y < S.Win.AbsolutePosition.Y + 52 then
		S.dragWin = { sx = i.Position.X, sy = i.Position.Y, ox = S.Win.Position.X.Offset, oy = S.Win.Position.Y.Offset }
	end
end)
S.Connect(UIS.InputChanged, function(i)
	if S.dragWin then
		local t = i.UserInputType == Enum.UserInputType.Touch
		local m = i.UserInputType == Enum.UserInputType.MouseMovement
		if t or m then
			pcall(function()
				S.Win.Position = UDim2.new(0.5, S.dragWin.ox + i.Position.X - S.dragWin.sx, 0.54, S.dragWin.oy + i.Position.Y - S.dragWin.sy)
			end)
		end
	end
end)
S.Connect(UIS.InputEnded, function()
	S.dragWin = nil
end)
S.Connect(UIS.InputBegan, function(i, gp)
	if gp then return end
	if S.captureKey then
		local k = tostring(i.KeyCode.Name)
		pcall(function() S.captureKey(k) end)
		S.captureKey = nil
		return
	end
	local k = i.KeyCode.Name
	if k == S.State.Bind then
		if S.Win.Visible then S.CloseMain() else S.OpenMain() end
		return
	end
	if k == S.State.CommandBind then
		S.ShowTab("命令")
		pcall(function() S.CmdInput:CaptureFocus() end)
		return
	end
	if i.UserInputType == Enum.UserInputType.MouseButton2 then
		pcall(function()
			local ap = S.Win.AbsolutePosition
			local sz = S.Win.AbsoluteSize
			local x = i.Position.X
			local y = i.Position.Y
			if x < ap.X or x > ap.X + sz.X or y < ap.Y or y > ap.Y + sz.Y then return end
			if S.CtxOpen then S.CtxOpen:Destroy() end
			local menu = S.C("Frame", { Size = UDim2.fromOffset(160, 118), BackgroundColor3 = Color3.fromRGB(250, 250, 252), BorderSizePixel = 0, ZIndex = 460, Position = UDim2.fromOffset(math.clamp(x, 4, S.SG.AbsoluteSize.X - 164), math.clamp(y, 4, S.SG.AbsoluteSize.Y - 122)) }, S.SG)
			S.Corner(menu, 8)
			S.Stroke(menu, 1, nil, 0.2)
			S.CtxOpen = menu
			local items = { "换主题", "随机皮肤", "重播动画", "配置页" }
			local acts = { function() S.RunCommand("theme Pearl") end, function() S.RunCommand("skin Sakura") end, function() S.BuildIntro() end, function() S.ShowTab("配置") end }
			for j, name in ipairs(items) do
				S.Btn(menu, UDim2.fromOffset(6, 4 + (j - 1) * 28), UDim2.new(1, -12, 0, 24), name, function()
					pcall(acts[j])
					pcall(function() menu:Destroy() end)
					S.CtxOpen = nil
				end)
			end
		end)
	end
end)
S.Log("seg 16 ok")
S.Seal(16)
-- >>>>>>>>>> 第 16 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 17 段开始 <<<<<<<<<<
function S.ApplyText()
	for i = #S.texts, 1, -1 do
		local it = S.texts[i]
		pcall(function()
			if it.obj and it.obj.Parent then
				it.obj.TextSize = math.max(9, math.floor(it.base * (S.State.TextScale or 1.1) + 1.5))
			else table.remove(S.texts, i) end
		end)
	end
end
S.Schemes = {
	Cream={n="奶油桃",s="Moe",h=0.05,v=0.98,c={Color3.fromRGB(255,240,228),Color3.fromRGB(255,214,200),Color3.fromRGB(248,186,178),Color3.fromRGB(230,160,168),Color3.fromRGB(196,120,110)}},
	Sakura={n="樱糖",s="Moe",h=0.94,v=0.98,c={Color3.fromRGB(255,240,246),Color3.fromRGB(255,208,226),Color3.fromRGB(248,178,206),Color3.fromRGB(232,146,186),Color3.fromRGB(198,108,156)}},
	Berry={n="莓果",s="Moe",h=0.86,v=0.97,c={Color3.fromRGB(248,236,246),Color3.fromRGB(228,198,236),Color3.fromRGB(202,160,216),Color3.fromRGB(170,124,192),Color3.fromRGB(126,86,150)}},
	Cloud={n="云绒",s="Moe",h=0.56,v=0.99,c={Color3.fromRGB(240,248,254),Color3.fromRGB(214,234,250),Color3.fromRGB(182,214,240),Color3.fromRGB(146,188,226),Color3.fromRGB(106,150,198)}},
	Titan={n="钛黑",s="Sigma",h=0.58,v=0.96,c={Color3.fromRGB(236,240,244),Color3.fromRGB(204,214,224),Color3.fromRGB(162,180,196),Color3.fromRGB(118,140,160),Color3.fromRGB(74,96,116)}},
	Tungsten={n="钨钢",s="Sigma",h=0.55,v=0.95,c={Color3.fromRGB(230,236,240),Color3.fromRGB(196,208,216),Color3.fromRGB(152,172,184),Color3.fromRGB(108,132,148),Color3.fromRGB(66,88,104)}},
	Abyss={n="深海",s="Sigma",h=0.54,v=0.95,c={Color3.fromRGB(226,238,244),Color3.fromRGB(184,212,228),Color3.fromRGB(136,180,204),Color3.fromRGB(92,142,172),Color3.fromRGB(52,98,128)}},
	Gold={n="暗金",s="Sigma",h=0.11,v=0.97,c={Color3.fromRGB(244,238,224),Color3.fromRGB(226,210,176),Color3.fromRGB(202,176,126),Color3.fromRGB(166,136,84),Color3.fromRGB(116,92,52)}},
}
function S.ApplyScheme(k)
	local s = S.Schemes[k]
	if not s then return end
	S.State.Mode = s.s
	S.State.Hue = s.h
	S.State.Val = s.v
	S.State.Soft = 0.18
	S.Set("Hue", s.h)
	S.Set("Val", s.v)
	S.Set("Mode", s.s)
	S.ApplyPalette()
	S.Notify("SONIC", "配色方案「" .. s.n .. "」已整套应用", "Good")
end
local moe = { {255,196,214},{255,222,186},{224,196,244},{196,232,226},{255,236,210},{246,186,206},{214,220,250},{238,206,238} }
local sig = { {186,206,224},{158,188,206},{120,166,190},{206,198,172},{176,196,200},{142,176,186},{198,186,150},{168,196,216} }
local mi, si = 0, 0
local skinMap = {}
for _, v in pairs(S.Skins) do skinMap[v.name .. " / " .. v.side] = v.bg end
for _, it in ipairs(S.skinTargets) do
	pcall(function()
		if it.role == "btn" and it.obj and it.obj:IsA("TextButton") then
			local t = it.obj.Text
			local col = nil
			if t == "●" then mi = mi + 1; local r = moe[((mi - 1) % 8) + 1]; col = Color3.fromRGB(r[1], r[2], r[3])
			elseif t == "◆" then si = si + 1; local r = sig[((si - 1) % 8) + 1]; col = Color3.fromRGB(r[1], r[2], r[3])
			elseif S.Themes[t] then local q = S.Themes[t]; col = Color3.fromHSV(q.h, q.s, q.v)
			elseif skinMap[t] then col = skinMap[t] end
			if col then
				it.role = "swatch"
				it.obj.BackgroundColor3 = col
				it.obj.TextColor3 = Color3.fromRGB(30, 34, 48)
				local st = it.obj:FindFirstChildOfClass("UIStroke")
				if st then st.Color = col:Lerp(Color3.fromRGB(30, 34, 48), 0.3) end
			end
		end
	end)
end
function S.Sw(parent, pos, size, col, txt, fn)
	local b = S.C("TextButton", { Position = pos, Size = size, BackgroundColor3 = col, BorderSizePixel = 0, Text = txt or "", TextColor3 = Color3.fromRGB(30, 34, 48), TextSize = 10, Font = S.Font, AutoButtonColor = false, ZIndex = 20 }, parent)
	S.Corner(b, 6)
	S.C("UIStroke", { Thickness = 1, Color = col:Lerp(Color3.fromRGB(30, 34, 48), 0.28) }, b)
	S.Paint(b, "swatch")
	if fn then S.Connect(b.Activated, function() pcall(fn) end) end
	return b
end
local pg = S.AddTab("配色方案", "Schemes / 8 套整套应用", 11)
do
	local e = S.Elem(pg, 332)
	local c = S.Pane(e, 332, "配色方案 / 点名称整套应用 · 色块即真实色")
	local ks = { "Cream", "Sakura", "Berry", "Cloud", "Titan", "Tungsten", "Abyss", "Gold" }
	for i, k in ipairs(ks) do
		local s = S.Schemes[k]
		S.Btn(c, UDim2.fromOffset(10, 32 + (i - 1) * 36), UDim2.fromOffset(96, 28), s.n .. " / " .. s.s, function() S.ApplyScheme(k) end, "整套应用 " .. s.n)
		for j = 1, 5 do
			S.Sw(c, UDim2.fromOffset(112 + (j - 1) * 54, 32 + (i - 1) * 36), UDim2.fromOffset(48, 28), s.c[j], "", nil)
		end
	end
end
local pg2 = S.AddTab("UI 指数", "Metrics / 全面可调", 12)
do
	local e = S.Elem(pg2, 306)
	local c = S.Pane(e, 306, "UI 指数 / 性能 · 动画 · 外观 · 清晰度")
	S.Slider(c, UDim2.fromOffset(12, 34), 0.94, "界面缩放 Scale", function() return S.State.Scale end, function(v) S.Set("Scale", v) end, 0.6, 1.4)
	S.Slider(c, UDim2.fromOffset(12, 68), 0.94, "字号倍率 Text", function() return S.State.TextScale end, function(v) S.Set("TextScale", v) end, 0.8, 1.6)
	S.Slider(c, UDim2.fromOffset(12, 102), 0.94, "动画时长 AnimDur", function() return S.State.AnimDur end, function(v) S.Set("AnimDur", v) end, 0.8, 3.2)
	S.Slider(c, UDim2.fromOffset(12, 136), 0.94, "动画速度 AnimSpeed", function() return S.State.AnimSpeed end, function(v) S.Set("AnimSpeed", v) end, 0.5, 2.5)
	S.Slider(c, UDim2.fromOffset(12, 170), 0.94, "通知上限 ToastMax", function() return S.State.ToastMax end, function(v) S.Set("ToastMax", v) end, 1, 6)
	S.Slider(c, UDim2.fromOffset(12, 204), 0.94, "圆角 Corner", function() return S.State.Corner end, function(v) S.Set("Corner", v) end, 8, 30)
	S.Slider(c, UDim2.fromOffset(12, 238), 0.94, "布局密度 Density", function() return S.State.Density end, function(v) S.Set("Density", v) end, 1, 3)
	function S.PerfMode(v)
		S.Set("Perf", v)
		if v then
			S.State.Ripple = false; S.State.Tooltip = false; S.State.Glow = false; S.State.Watermark = false
			S.Set("AnimSpeed", 2)
		end
		S.Apply()
		S.Notify("SONIC", v and "性能模式：动效 / 提示 / 水印已关" or "已恢复完整动效", "Info")
	end
	S.Toggle(c, UDim2.fromOffset(12, 272), 0.46, "性能模式", function() return S.State.Perf end, S.PerfMode)
	S.Btn(c, UDim2.new(0.5, 4, 0, 272), UDim2.new(0.5, -16, 0, 28), "重播加载动画", function() S.BuildIntro() end)
end
S.Log("seg 17 ok / 凤凰 升级层 A")
S.Seal(17)
-- >>>>>>>>>> 第 17 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 18 段开始 <<<<<<<<<<
S.TopBtns = {}
for _, o in ipairs(S.TopBar:GetChildren()) do
	if o:IsA("TextButton") and (o.Text == "命令" or o.Text == "收起" or o.Text == "关闭") then table.insert(S.TopBtns, o) end
end
S.ExpandBtn = S.Btn(S.TopBar, UDim2.new(1, -54, 0, 12), UDim2.fromOffset(42, 26), "展开", function() S.Minimize() end, "从胶囊恢复")
S.ExpandBtn.Visible = false
S.Cap = S.C("Frame", { Position = UDim2.fromOffset(10, 2), Size = UDim2.fromOffset(196, 40), BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false, ZIndex = 20 }, S.Win)
S.CapTitle = S.Text(S.Cap, { Position = UDim2.fromOffset(8, 4), Size = UDim2.fromOffset(110, 20), BackgroundTransparency = 1, Text = "S O N I C", TextColor3 = S.Fixed.Ink, TextSize = 15, Font = S.Gothic, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 21 }, 15)
S.CapSub = S.Text(S.Cap, { Position = UDim2.fromOffset(8, 22), Size = UDim2.fromOffset(110, 14), BackgroundTransparency = 1, Text = "", TextColor3 = S.Fixed.Sub, TextSize = 8, Font = S.FontMono, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 21 }, 8)
S.CapDots = {}
for i = 1, 3 do
	local d = S.C("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 30 + (i - 2) * 10, 0.5, 0), Size = UDim2.fromOffset(5, 5), BackgroundColor3 = S.Fixed.Dot, BorderSizePixel = 0, ZIndex = 21 }, S.Cap)
	S.Corner(d, 3)
	S.CapDots[i] = d
end
function S.SkinCap()
	pcall(function()
		local sk = S.Skin()
		S.CapSub.Text = sk.name .. "  /  " .. sk.side
		if S.minimized then
			S.Win.BackgroundColor3 = sk.bg
			if S.WinStroke then S.WinStroke.Color = sk.border end
			if S.WinCorner then S.WinCorner.CornerRadius = UDim.new(0, math.min(sk.radius, 20)) end
		else
			S.Win.BackgroundColor3 = S.Palette().Bg
		end
	end)
end
pcall(function()
	S.WinCorner = S.Win:FindFirstChildOfClass("UICorner")
	S.WinStroke = S.Win:FindFirstChildOfClass("UIStroke")
end)
function S.MinFX()
	if S.State.Perf or S.State.Reduced then return end
	local fx = math.clamp(math.floor(S.State.FX or 3), 1, 3)
	local L = S.C("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, Active = false, ZIndex = 180 }, S.SG)
	local bar = S.C("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0), Size = UDim2.fromOffset(0, 2), BackgroundColor3 = S.Fixed.Accent, BorderSizePixel = 0, ZIndex = 181 }, L)
	S.Corner(bar, 1)
	S.C("UIGradient", { Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, S.Fixed.Accent), ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 255, 255)), ColorSequenceKeypoint.new(1, S.Fixed.Accent) }) }, bar)
	S.Tw(bar, { Size = UDim2.new(1, 0, 0, 2), BackgroundTransparency = 1 }, 0.46, Enum.EasingStyle.Quart):Play()
	for i = 1, fx do
		local r = S.C("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.fromOffset(20, 20), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 181 }, L)
		S.Corner(r, 999)
		local st = S.C("UIStroke", { Thickness = 1.6, Color = S.Fixed.Accent, Transparency = 0.4 }, r)
		S.Tk.delay(0.08 * (i - 1), function()
			pcall(function()
				S.Tw(r, { Size = UDim2.fromOffset(220, 220) }, 0.48, Enum.EasingStyle.Quad):Play()
				S.Tw(st, { Transparency = 1 }, 0.48):Play()
			end)
		end)
	end
	local glyph = S.C("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.fromOffset(14, 14), BackgroundColor3 = S.Fixed.Accent, BackgroundTransparency = 0.7, BorderSizePixel = 0, ZIndex = 181 }, L)
	S.Corner(glyph, 3)
	S.Tw(glyph, { Rotation = 180, BackgroundTransparency = 1, Size = UDim2.fromOffset(34, 34) }, 0.50, Enum.EasingStyle.Quart):Play()
	for i = 1, 3 do
		local j = i
		S.Tk.delay(0.10 + 0.07 * (j - 1), function()
			pcall(function() S.Tw(S.CapDots[j], { Size = UDim2.fromOffset(8, 8) }, 0.16):Play() end)
		end)
		S.Tk.delay(0.30 + 0.07 * (j - 1), function()
			pcall(function() S.Tw(S.CapDots[j], { Size = UDim2.fromOffset(5, 5) }, 0.16):Play() end)
		end)
	end
	if S.WinStroke then
		S.Tw(S.WinStroke, { Transparency = 0 }, 0.18):Play()
		S.Tk.delay(0.28, function() pcall(function() S.Tw(S.WinStroke, { Transparency = 0.35 }, 0.30):Play() end) end)
	end
	S.Tk.delay(0.72, function() pcall(function() L:Destroy() end) end)
end
function S.Minimize()
	S.minimized = not S.minimized
	local small = S.minimized
	pcall(function()
		S.MinFX()
		S.Body.Visible = not small
		S.TabBar.Visible = not small
		S.Foot.Visible = not small
		S.Search.Visible = not small
		S.Cap.Visible = small
		S.ExpandBtn.Visible = small
		for _, b in ipairs(S.TopBtns) do b.Visible = not small end
		S.Tw(S.Win, { Size = small and UDim2.fromOffset(216, 44) or UDim2.fromOffset(540, 350) }, 0.34, Enum.EasingStyle.Quart):Play()
		S.SkinCap()
		S.Notify("SONIC", small and "已收起为胶囊" or "已展开", "Info")
	end)
end
S.Log("seg 18 ok / 胶囊皮肤 + 七段组合特效")
S.Seal(18)
-- >>>>>>>>>> 第 18 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 19 段开始 <<<<<<<<<<
function S.SetActive(name)
	for _, it in ipairs(S.tabItems) do
		local on = it.name == name
		pcall(function()
			it.mark.Visible = on
			it.btn.BackgroundColor3 = on and S.Skin().hi or Color3.fromRGB(246, 247, 250)
			it.t1.Font = on and Enum.Font.GothamBold or S.Font
			it.t1.TextColor3 = on and S.Fixed.Ink or S.Fixed.Sub
			it.t2.TextColor3 = S.Fixed.Sub
		end)
	end
end
function S.ReflowMenu()
	if not S.MenuHeads then return end
	local h = 4
	for _, g in ipairs(S.MenuHeads) do
		local open, any = not S.Collapsed[g.cat], false
		for _, it in ipairs(g.items) do
			if it.hit == nil then it.hit = true end
			if it.hit and open then any = true end
		end
		g.head.Visible = any
		if any then h = h + 20 end
		for _, it in ipairs(g.items) do
			local show = it.hit and open
			it.btn.Visible = show
			if show then h = h + 30 end
		end
	end
	S.TabList.CanvasSize = UDim2.fromOffset(0, h + 10)
end
function S.ToggleGroup(cat)
	S.Collapsed[cat] = not S.Collapsed[cat]
	pcall(function()
		for _, g in ipairs(S.MenuHeads or {}) do
			if g.cat == cat and g.arrow then g.arrow.Text = S.Collapsed[cat] and "+" or "−" end
		end
	end)
	S.ReflowMenu()
end
function S.BuildMenu()
	if S.MenuHeads then for _, g in ipairs(S.MenuHeads) do pcall(function() g.head:Destroy() end) end end
	S.MenuHeads = {}
	local byName = {}
	for _, it in ipairs(S.tabItems) do byName[it.name] = it end
	local order = 0
	for gi, g in ipairs(S.Groups) do
		local cat = g[1]
		local head = S.C("TextButton", { Size = UDim2.new(1, -8, 0, 18), BackgroundTransparency = 1, BorderSizePixel = 0, Text = "", AutoButtonColor = false, ZIndex = 14 }, S.TabList)
		S.Text(head, { Position = UDim2.fromOffset(10, 2), Size = UDim2.new(1, -40, 0, 14), BackgroundTransparency = 1, Text = string.format("%d   %s", gi, cat), TextColor3 = S.Fixed.Sub, TextSize = 9, Font = S.FontTitle, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 15 }, 9)
		local arrow = S.Text(head, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -6, 0, 2), Size = UDim2.fromOffset(18, 14), BackgroundTransparency = 1, Text = "−", TextColor3 = S.Fixed.Sub, TextSize = 10, Font = S.FontMono, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 15 }, 10)
		local hair = S.C("Frame", { Position = UDim2.fromOffset(8, 17), Size = UDim2.new(1, -16, 0, 1), BackgroundColor3 = Color3.fromRGB(214, 218, 230), BackgroundTransparency = 0.55, BorderSizePixel = 0, ZIndex = 15 }, head)
		S.Paint(hair, "line")
		order = order + 1
		head.LayoutOrder = order
		local items = {}
		for _, nm in ipairs(g[2]) do
			local it = byName[nm]
			if it then
				order = order + 1
				it.btn.LayoutOrder = order
				it.btn.Size = UDim2.new(1, -8, 0, 28)
				it.btn.Visible = true
				it.cat = cat
				table.insert(items, it)
				pcall(function()
					S.Connect(it.btn.MouseEnter, function()
						pcall(function() if S.curTab ~= it.name then it.btn.BackgroundColor3 = Color3.fromRGB(236, 239, 246) end end)
					end)
					S.Connect(it.btn.MouseLeave, function()
						pcall(function() if S.curTab ~= it.name then it.btn.BackgroundColor3 = Color3.fromRGB(246, 247, 250) end end)
					end)
				end)
			end
		end
		head.Activated:Connect(function() pcall(function() S.ToggleGroup(cat) end) end)
		table.insert(S.MenuHeads, { head = head, arrow = arrow, items = items, cat = cat })
	end
	S.ReflowMenu()
	pcall(function() S.SetActive(S.curTab or "首页") end)
end
function S.RebindShow()
	local _showOld = S.ShowTab
	function S.ShowTab(n)
		_showOld(n)
		pcall(function() S.SetActive(S.curTab) end)
	end
end
S.RebindShow()
S.Log("seg 19 ok / 菜单按近年侧栏做法重排")
S.Seal(19)
-- >>>>>>>>>> 第 19 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 20 段开始 <<<<<<<<<<
S.Apply()
if S.SkinLabel then
	S.SkinLabel.Text = "当前皮肤  " .. S.Skin().name .. " / " .. S.Skin().side
end
S.BuildMenu()
S.ShowTab("首页")
S.Save()
S.Unload = S.Unload
pcall(function()
	if type(getgenv) == "function" then
		getgenv().FENGHUANG = S
	end
end)
S.Log("[凤凰] 启动链已移交第 22 段")
S.Log("seg 20 ok / SONIC 就绪 / 校验已就绪")
S.Seal(20)
-- >>>>>>>>>> 第 20 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 21 段开始 <<<<<<<<<<
S.Features = {
	A = { "反挂机", "玩家列表", "传送到玩家", "视觉亮度", "HitBox 追踪", "HitBox 显示", "近战", "搬运", "翻译执行", "缓存清理", "无敌模式", "模块运行" },
	B = { "主页", "通用设置", "自瞄", "碰撞箱修改", "工具箱", "甩飞", "模块集", "服务器", "传送器", "自由视角", "头顶特效", "人员面板" },
}
S.SrcPath = { A = "源甲_原件.lua", B = "源乙_原件.lua" }
S.Selected = { A = {}, B = {} }
function S.LoadSel()
	pcall(function()
		if type(readfile) ~= "function" or type(isfile) ~= "function" then return end
		if not isfile("sonic_selected.json") then return end
		local d = S.HS:JSONDecode(readfile("sonic_selected.json"))
		if type(d) == "table" then
			for _, w in ipairs({ "A", "B" }) do
				if type(d[w]) == "table" then S.Selected[w] = d[w] end
			end
		end
	end)
end
function S.SaveSel()
	pcall(function()
		if type(writefile) == "function" then writefile("sonic_selected.json", S.HS:JSONEncode(S.Selected)) end
	end)
end
S.LoadSel()
function S.PickCount(w)
	local n = 0
	for _, v in pairs(S.Selected[w] or {}) do if v then n = n + 1 end end
	return n
end
function S.ReadSrc(w)
	local loc = S.SrcPath[w] or ""
	if loc:match("^https?://") then
		if type(game.HttpGet) ~= "function" then error("当前环境不支持联网读取") end
		return game:HttpGet(loc)
	end
	if type(readfile) ~= "function" then error("当前环境不支持本地读取") end
	if type(isfile) == "function" and not isfile(loc) then error("找不到位置：" .. loc) end
	return readfile(loc)
end
function S.RunSrc(w, silent)
	S.Tk.spawn(function()
		local ok, err = pcall(function()
			local code = S.ReadSrc(w)
			if not code or #code < 16 then error("位置为空或文件过小") end
			local ld = (type(loadstring) == "function" and loadstring) or load
			local f = ld(code)
			if not f then error("编译失败") end
			f()
		end)
		if ok then
			S.Notify("SONIC", "源" .. w .. " 已按原样运行" .. (silent and "" or "（选中 " .. tostring(S.PickCount(w)) .. " 项）"), "Good")
		else
			S.Notify("SONIC", "源" .. w .. " 未开启：" .. tostring(err), "Warn")
		end
	end)
end
function S.RunPicked()
	local any = false
	for _, w in ipairs({ "A", "B" }) do
		if S.PickCount(w) > 0 then any = true S.RunSrc(w) end
	end
	if not any then S.Notify("SONIC", "还没选功能：先在上面勾几项", "Warn") end
end
local function featPage(name, idx, w, note)
	local pg = S.AddTab(name, "功能选择 / " .. note, idx)
	local e = S.Elem(pg, 230)
	local c = S.Pane(e, 230, "源" .. w .. "  /  选功能，不整包塞进来")
	S.Text(c, { Position = UDim2.fromOffset(12, 28), Size = UDim2.new(1, -24, 0, 30), BackgroundTransparency = 1, Text = "勾选决定要不要开启这一份原件；源码按原样整份运行，不切块、不内嵌、不改一行。", TextColor3 = S.Fixed.Sub, TextSize = 10, Font = S.Font, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true }, 10)
	S.Text(c, { Position = UDim2.fromOffset(12, 60), Size = UDim2.fromOffset(56, 20), BackgroundTransparency = 1, Text = "位置", TextColor3 = S.Fixed.Sub, TextSize = 10, Font = S.Font, TextXAlignment = Enum.TextXAlignment.Left }, 10)
	local loc = S.C("TextBox", { Position = UDim2.fromOffset(60, 58), Size = UDim2.new(1, -72, 0, 24), BackgroundColor3 = Color3.fromRGB(244, 246, 250), BorderSizePixel = 0, Text = S.SrcPath[w], PlaceholderText = "本地文件名或 http 链接", TextColor3 = S.Fixed.Ink, TextSize = 10, Font = S.FontMono, ClearTextOnFocus = false }, c)
	S.Corner(loc, 6)
	loc.FocusLost:Connect(function() S.SrcPath[w] = loc.Text end)
	S.Btn(c, UDim2.fromOffset(12, 88), UDim2.new(1, -24, 0, 28), "单 开 源" .. w, function() S.RunSrc(w, true) end, "按位置原样运行这一份")
	local rows = S.C("Frame", { Position = UDim2.fromOffset(12, 122), Size = UDim2.new(1, -24, 0, 100), BackgroundTransparency = 1, BorderSizePixel = 0 }, c)
	S.C("UIGridLayout", { CellSize = UDim2.new(0.5, -4, 0, 20), CellPadding = UDim2.fromOffset(4, 2), SortOrder = Enum.SortOrder.LayoutOrder }, rows)
	for i, fname in ipairs(S.Features[w]) do
		local key = tostring(i)
		local b = S.C("TextButton", { Size = UDim2.new(1, 0, 0, 20), BackgroundColor3 = Color3.fromRGB(244, 246, 250), BorderSizePixel = 0, Text = "", TextColor3 = S.Fixed.Ink, TextSize = 9, Font = S.Font, AutoButtonColor = false }, rows)
		S.Corner(b, 5)
		local lb = S.Text(b, { Position = UDim2.fromOffset(6, 2), Size = UDim2.new(1, -12, 0, 16), BackgroundTransparency = 1, Text = string.format("%02d  %s", i, fname), TextColor3 = S.Fixed.Sub, TextSize = 9, Font = S.Font, TextXAlignment = Enum.TextXAlignment.Left }, 9)
		local function sync()
			pcall(function()
				local on = S.Selected[w][key] == true
				b.BackgroundColor3 = on and S.Skin().hi or Color3.fromRGB(244, 246, 250)
				lb.TextColor3 = on and S.Fixed.Ink or S.Fixed.Sub
				lb.Text = (on and "[x]  " or "[ ]  ") .. string.format("%02d  %s", i, fname)
			end)
		end
		b.Activated:Connect(function()
			S.Selected[w][key] = not (S.Selected[w][key] == true)
			S.SaveSel()
			sync()
		end)
		sync()
	end
	return pg
end
featPage("源甲", 13, "A", "12 项可选")
featPage("源乙", 14, "B", "12 项可选")
local mg = S.AddTab("动效", "Motion / 强度与降级", 15)
do
	local e = S.Elem(mg, 120)
	local c = S.Pane(e, 120, "动效 / 强度 · 降级 · 开启已选")
	S.Slider(c, UDim2.fromOffset(12, 32), 0.94, "动效强度 FX", function() return S.State.FX or 3 end, function(v) S.Set("FX", math.floor(v + 0.5)) end, 1, 3)
	S.Toggle(c, UDim2.fromOffset(12, 70), 0.46, "减少动效 Reduced", function() return S.State.Reduced end, function(v) S.Set("Reduced", v) end)
	S.Btn(c, UDim2.new(0.5, 4, 0, 70), UDim2.new(0.5, -16, 0, 28), "开启已选功能", function() S.RunPicked() end, "只开勾过功能的那几份")
end
local _applyOld = S.Apply
function S.Apply(...)
	_applyOld(...)
	pcall(function() S.SetActive(S.curTab or "首页") end)
end
local _skinOld = S.SetSkin
function S.SetSkin(n)
	_skinOld(n)
	pcall(function() S.SetActive(S.curTab or "首页") end)
	pcall(S.SkinCap)
end
S.Connect(S.UIS.InputBegan, function(i)
	pcall(function()
		if i.KeyCode == Enum.KeyCode.F3 then S.RunSrc("A", true)
		elseif i.KeyCode == Enum.KeyCode.F4 then S.RunSrc("B", true) end
	end)
end)
S.BuildMenu()
S.ShowTab(S.curTab or "首页")
pcall(S.SkinCap)
S.Save()
S.Log("seg 21 ok / SONIC 3.0 就绪 / 6 类 / 功能选择器")
S.Seal(21)
-- >>>>>>>>>> 第 21 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 22 段开始 <<<<<<<<<<
function S.FinalBoot()
	pcall(function()
		if S.Win then S.Win.Visible = false end
		if S.KeyLayer and S.KeyLayer.Parent then S.KeyLayer:Destroy() end
		if S.Gate and S.Gate.Parent then S.Gate:Destroy() end
	end)
	S.KeyShown, S.Ready, S.Gate = false, false, nil
	-- 真机关键：动画里有 wait，必须放进 spawn，主 chunk 顶层 yield 会被执行器拦下
	S.Tk.spawn(function()
		local ok, err = pcall(function()
			if S.State and (S.State.Perf or S.State.Reduced) then
				S.Try(S.ShowKey, "ShowKey")
			else
				S.Try(S.BuildIntro, "BuildIntro")
			end
		end)
		if not ok then
			S.Err("FinalBoot: " .. tostring(err))
			S.Try(S.ShowKey, "ShowKey")
		end
	end)
	S.Tk.delay(1.2, function()
		S.Log("boot 1 / 动画层 " .. tostring(S.Gate and S.Gate.Parent ~= nil) .. " · 门锁 " .. tostring(S.KeyShown) .. " · 主窗 " .. tostring(S.Win and S.Win.Visible))
	end)
	-- 硬兜底：动画或转场任何一环挂掉，3.4 秒必出卡密层
	S.Tk.delay(3.4, function()
		if not S.Ready and not (S.KeyLayer and S.KeyLayer.Parent) then
			pcall(function() if S.Gate and S.Gate.Parent then S.Gate:Destroy() end end)
			S.Try(S.ShowKey, "ShowKey")
		end
	end)
	-- 终兜底：连卡密层都建不起来，也把主窗露出来，绝不白屏
	S.Tk.delay(5.2, function()
		if not S.Ready and not (S.KeyLayer and S.KeyLayer.Parent) then
			pcall(function()
				S.Win.Visible = true
				S.SetGT(S.Win, 0)
				S.Log("boot 2 / 终兜底：主窗已强制露出")
			end)
		end
	end)
	S.Tk.delay(2.5, function()
		if not S.KeyShown and not S.Ready then
			pcall(function() if S.Gate and S.Gate.Parent then S.Gate:Destroy() end end)
			S.Try(S.ShowKey, "ShowKey")
		end
	end)
	S.Tk.delay(4, function()
		if not S.Ready and not S.KeyShown and not (S.KeyLayer and S.KeyLayer.Parent) then
			S.Try(S.ShowKey, "ShowKey")
		end
	end)
end
function S.Snapshot()
	local n = 0
	for _ in pairs(S.pages or {}) do n = n + 1 end
	local c = 0
	for _ in ipairs(S.conn or {}) do c = c + 1 end
	local g = 0
	for _ in ipairs(S.Groups or {}) do g = g + 1 end
	S.Snap = {
		segments = S.SealAt or 22,
		pages = n,
		groups = g,
		conns = c,
		skinTargets = #(S.skinTargets or {}),
		features = { A = #((S.Features or {}).A or {}), B = #((S.Features or {}).B or {}) },
		selected = { A = S.PickCount and S.PickCount("A") or 0, B = S.PickCount and S.PickCount("B") or 0 },
	}
	return S.Snap
end
function S.Dump()
	local x = S.Snapshot()
	S.Log("运行态 / 段 " .. tostring(x.segments) .. " · 页 " .. tostring(x.pages)
		.. " · 分组 " .. tostring(x.groups) .. " · 连接 " .. tostring(x.conns)
		.. " · 皮肤靶 " .. tostring(x.skinTargets)
		.. " · 可选 " .. tostring(x.features.A) .. "+" .. tostring(x.features.B)
		.. " · 已选 " .. tostring(x.selected.A) .. "+" .. tostring(x.selected.B))
end
S.Snapshot()
S.Dump()
pcall(function()
	if S.Watermark then S.Watermark.Text = "SONIC  ·  v3.0  ·  22 段" end
end)
local _unloadOld = S.Unload
function S.Unload()
	S.Log("[凤凰] 退场 / 22 段连接统一断开")
	if _unloadOld then pcall(_unloadOld) end
	pcall(function()
		if type(getgenv) == "function" and getgenv().FENGHUANG == S then getgenv().FENGHUANG = nil end
	end)
end
pcall(function() S.BuildMenu() end)
pcall(function() S.ShowTab(S.curTab or "首页") end)
pcall(function() S.Save() end)
S.FinalBoot()
S.Log("seg 22 ok / SONIC 3.0 就绪 / 动画→卡密→菜单 / 22 段封口")
S.Seal(22)
-- >>>>>>>>>> 第 22 段结束 <<<<<<<<<<
