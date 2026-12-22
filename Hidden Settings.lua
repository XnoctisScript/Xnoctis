--// clean shell — topbar settings toggle + baseplate switch (mobile first)
--// LocalScript in StarterPlayerScripts, or paste into an executor

--// services (Delta-safe cloneref)
local _cloneref = (type(cloneref) == "function" and cloneref) or function(x) return x end
local function getService(name)
	local ok, svc = pcall(game.GetService, game, name)
	if ok and svc then
		local ok2, ref = pcall(_cloneref, svc)
		return (ok2 and ref) or svc
	end
	return nil
end

-- Parent comparisons require the original service identity.
local Players = game:GetService("Players")
local TweenService = getService("TweenService")
local UserInputService = getService("UserInputService")
local GuiService = getService("GuiService")
local TeleportService = getService("TeleportService")
local TextChatService = getService("TextChatService")
local SoundService = getService("SoundService")
local RunService = getService("RunService")
local HttpService = getService("HttpService")

--// clean up previous execution so re-executing in Delta never stacks connections/frames
if type(_G.__CleanShellCleanup) == "table" then
	for _, fn in ipairs(_G.__CleanShellCleanup) do
		pcall(fn)
	end
end
local _csCleanup = {}
_G.__CleanShellCleanup = _csCleanup

local function trackConn(conn)
	if conn then
		table.insert(_csCleanup, function()
			pcall(function() conn:Disconnect() end)
		end)
	end
	return conn
end

local function csHttpGet(url)
	local ok, res = pcall(function()
		return game:HttpGet(url)
	end)
	if ok and type(res) == "string" and res ~= "" then
		return res
	end
	local reqFn = (type(request) == "function" and request)
		or (type(http_request) == "function" and http_request)
		or (type(syn) == "table" and type(syn.request) == "function" and syn.request)
		or (type(http) == "table" and type(http.request) == "function" and http.request)
	if reqFn then
		local ok2, resp = pcall(reqFn, { Url = url, Method = "GET" })
		if ok2 and type(resp) == "table" and type(resp.Body) == "string" and resp.Body ~= "" then
			return resp.Body
		end
	end
	return nil
end

--// exact pre-resolved Novoline Fluent sprites (0ms load, zero HTTP delay)
_G.CleanShell_MoltoSprites = _G.CleanShell_MoltoSprites or {}
_G.CleanShell_MoltoSprites["star-24-filled"]         = { "rbxassetid://82133411511278", Vector2.new(200, 475), Vector2.new(24, 24) }
_G.CleanShell_MoltoSprites["search-24-filled"]       = { "rbxassetid://98811228165688", Vector2.new(650, 150), Vector2.new(24, 24) }
_G.CleanShell_MoltoSprites["copy-24-filled"]         = { "rbxassetid://114216721090112", Vector2.new(750, 275), Vector2.new(24, 24) }
_G.CleanShell_MoltoSprites["chevron-down-24-filled"] = { "rbxassetid://74041490113793", Vector2.new(775, 400), Vector2.new(24, 24) }
_G.CleanShell_MoltoSprites["stop-24-filled"]         = { "rbxassetid://82133411511278", Vector2.new(625, 200), Vector2.new(24, 24) }
_G.CleanShell_MoltoSprites["emoji-laugh-24-filled"]    = { "rbxassetid://114798289658154", Vector2.new(975, 525), Vector2.new(24, 24) }
_G.CleanShell_MoltoSprites["person-walking-24-filled"] = { "rbxassetid://127226716834487", Vector2.new(675, 225), Vector2.new(24, 24) }
_G.CleanShell_MoltoSprites["run-24-filled"]            = { "rbxassetid://98811228165688", Vector2.new(125, 475), Vector2.new(24, 24) }
_G.CleanShell_MoltoSprites["fire-24-filled"]           = { "rbxassetid://82690228777015", Vector2.new(200, 225), Vector2.new(24, 24) }
_G.CleanShell_MoltoSprites["couch-24-filled"]          = { "rbxassetid://114216721090112", Vector2.new(825, 225), Vector2.new(24, 24) }
_G.CleanShell_MoltoSprites["backpack-24-filled"]       = { "rbxassetid://95972751519131", Vector2.new(75, 350), Vector2.new(24, 24) }
_G.CleanShell_MoltoSprites["heart-24-filled"]          = { "rbxassetid://82690228777015", Vector2.new(700, 775), Vector2.new(24, 24) }

task.spawn(function()
	local cp = getService("ContentProvider")
	if cp then
		pcall(cp.PreloadAsync, cp, {
			"rbxassetid://82133411511278",
			"rbxassetid://98811228165688",
			"rbxassetid://114216721090112",
			"rbxassetid://74041490113793",
			"rbxassetid://114798289658154",
			"rbxassetid://127226716834487",
			"rbxassetid://82690228777015",
			"rbxassetid://95972751519131",
		})
	end
end)

local function csApplyMoltoSprite(img, s)
	if not img or not img.Parent or not s then return end
	if type(s[1]) == "string" and s[1] ~= "" then
		local g = img:FindFirstChild("NvGlyph")
		if g then g.Visible = false end
		img.Image = s[1]
		img.ImageRectOffset = s[2] or Vector2.zero
		img.ImageRectSize = s[3] or Vector2.zero
	elseif s[4] then
		img.Image = ""
		img.ImageRectOffset = Vector2.zero
		img.ImageRectSize = Vector2.zero
		local g = img:FindFirstChild("NvGlyph")
		if not g then
			g = Instance.new("TextLabel")
			g.Name = "NvGlyph"
			g.BackgroundTransparency = 1
			g.BorderSizePixel = 0
			g.AnchorPoint = Vector2.new(0.5, 0.5)
			g.Position = UDim2.fromScale(0.5, 0.5)
			g.Size = UDim2.fromScale(1, 1)
			g.TextScaled = true
			g.Text = ""
			g.ZIndex = img.ZIndex
			local function sync()
				g.TextColor3 = img.ImageColor3
				g.TextTransparency = img.ImageTransparency
			end
			img:GetPropertyChangedSignal("ImageColor3"):Connect(sync)
			img:GetPropertyChangedSignal("ImageTransparency"):Connect(sync)
			img:GetPropertyChangedSignal("ZIndex"):Connect(function() g.ZIndex = img.ZIndex end)
			sync()
			g.Parent = img
		end
		if g.FontFace ~= s[4] then g.FontFace = s[4] end
		if g.Text ~= s[5] then g.Text = s[5] end
		g.Visible = true
	end
end

local function csGetMoltoSprites(names, onReady)
	local sprites = _G.CleanShell_MoltoSprites or {}
	_G.CleanShell_MoltoSprites = sprites
	local missing = {}
	for _, n in ipairs(names) do
		if not sprites[n] then
			table.insert(missing, n)
		end
	end
	if #missing == 0 then
		if onReady then onReady(sprites) end
		return
	end
	task.spawn(function()
		while _G.CleanShell_MoltoLoading do
			task.wait(0.05)
		end
		local stillMissing = {}
		for _, n in ipairs(missing) do
			if not sprites[n] then
				table.insert(stillMissing, n)
			end
		end
		if #stillMissing > 0 then
			_G.CleanShell_MoltoLoading = true
			for attempt = 1, 3 do
				pcall(function()
					local lib = _G.CleanShell_MoltoLib
					if not lib then
						local body = csHttpGet("https://molto.pages.dev/source.lua")
						local fn = body and loadstring(body)
						local ok, loaded = fn and pcall(fn)
						if ok and type(loaded) == "table" and type(loaded.GetAsset) == "function" then
							lib = loaded
							_G.CleanShell_MoltoLib = lib
						end
					end
					if lib then
						pcall(lib.PreloadAsync, stillMissing, "fluent")
						for _, n in ipairs(stillMissing) do
							local aOk, a = pcall(lib.GetAsset, n, "fluent")
							if aOk and type(a) == "table" and type(a.Url) == "string" and a.Url ~= "" then
								sprites[n] = { a.Url, a.ImageRectOffset or Vector2.zero, a.ImageRectSize or Vector2.zero }
							end
						end
					end
				end)
				if _G.CleanShell_MoltoLib or attempt == 3 then break end
				task.wait(attempt * 1.2)
			end
			_G.CleanShell_MoltoLoading = false
		end
		if onReady then onReady(sprites) end
	end)
end

--// pre-warm Molto filled icons in background so icons are ready immediately
csGetMoltoSprites({ "search-24-filled", "star-24-filled", "copy-24-filled", "chevron-down-24-filled", "stop-24-filled", "couch-24-filled", "backpack-24-filled", "heart-24-filled", "fire-24-filled" })

--// hidden settings folder persistence (resize + toggles, survives .rj / re-execute)
local HS_DIR  = "hidden settings"
local HS_FILE = HS_DIR .. "/config.json"
local _hsIsFile    = isfile or (getgenv and getgenv().isfile)
local _hsReadFile  = readfile or (getgenv and getgenv().readfile)
local _hsWriteFile = writefile or (getgenv and getgenv().writefile)
local _hsIsFolder  = isfolder or (getgenv and getgenv().isfolder)
local _hsMakeFolder = makefolder or (getgenv and getgenv().makefolder)

local csConfig = {
	resize = { Settings = 1, Movement = 1, Player = 1, AnimPack = 1, UGCEmotes = 1 },
	toggles = {
		TPTool = false,
		InfJump = false,
		Baseplate = false,
		Sneak = false,
		Glitch = false,
		Spin = false,
		CFrameSpeed = 1.0,
	},
}

local function csEnsureHiddenDir()
	if _hsMakeFolder and (not _hsIsFolder or not _hsIsFolder(HS_DIR)) then
		pcall(_hsMakeFolder, HS_DIR)
	end
end
csEnsureHiddenDir()

if _hsIsFile and _hsReadFile and _hsIsFile(HS_FILE) then
	pcall(function()
		local decoded = HttpService:JSONDecode(_hsReadFile(HS_FILE))
		if type(decoded) == "table" then
			if type(decoded.resize) == "table" then
				for k, v in pairs(decoded.resize) do
					if type(v) == "number" then
						csConfig.resize[k] = math.clamp(v, 0.55, 1.45)
					end
				end
			end
			if type(decoded.toggles) == "table" then
				for k, v in pairs(decoded.toggles) do
					if k == "CFrameSpeed" and type(v) == "number" then
						csConfig.toggles.CFrameSpeed = math.clamp(v, 0.2, 18.0)
					elseif k ~= "AntiVCB" and type(v) == "boolean" then
						csConfig.toggles[k] = v
					end
				end
			end
		end
	end)
end

local _hsSaveToken = 0
local function csSaveConfig(immediate)
	if not _hsWriteFile then return end
	local function doWrite()
		pcall(function()
			csEnsureHiddenDir()
			_hsWriteFile(HS_FILE, HttpService:JSONEncode(csConfig))
		end)
	end
	if immediate then
		_hsSaveToken = _hsSaveToken + 1
		doWrite()
		return
	end
	_hsSaveToken = _hsSaveToken + 1
	local myTok = _hsSaveToken
	task.delay(0.25, function()
		if _hsSaveToken == myTok then
			doWrite()
		end
	end)
end

--// boot guards — executor may fire before the player exists
local player = Players.LocalPlayer
if not player then
	local waited = 0
	repeat
		task.wait(0.25)
		waited = waited + 0.25
	until Players.LocalPlayer or waited > 10
	player = Players.LocalPlayer
end

if not player then
	warn("[CleanShell] no LocalPlayer — run this from inside a game")
	return
end

local playerGui = player:FindFirstChild("PlayerGui")
if not playerGui then
	playerGui = player:WaitForChild("PlayerGui", 10)
end

if not playerGui then
	warn("[CleanShell] PlayerGui never showed")
	return
end

--// icon pack (fluent white set)
local ICONS = {
	settings  = "rbxassetid://10734950309",
	settings2 = "rbxassetid://8997386997",
	sliders   = "rbxassetid://7734058803",
	menu      = "rbxassetid://7733993211",
	close     = "rbxassetid://7743878857",
}

--// palette (coregui dark)
local SURFACE      = Color3.fromRGB(23, 23, 26)
local TRACK        = Color3.fromRGB(40, 40, 46)
local TRACK_ON     = Color3.fromRGB(72, 72, 84)
local ICON         = Color3.fromRGB(255, 255, 255)
local TEXT_MAIN    = Color3.fromRGB(244, 244, 248)

--// topbar metrics & responsive mobile scaling
local TOPBAR = 44
local function csGetViewportSize()
	if gui and gui.AbsoluteSize.X > 10 and gui.AbsoluteSize.Y > 10 then
		return gui.AbsoluteSize
	end
	local cam = workspace.CurrentCamera
	if cam and cam.ViewportSize.X > 10 and cam.ViewportSize.Y > 10 then
		return cam.ViewportSize
	end
	return Vector2.new(800, 400)
end

local function csGetResponsiveScale(baseW, baseH)
	local vs = csGetViewportSize()
	local minDim = math.min(vs.X, vs.Y)
	local isPhone = minDim > 0 and (minDim < 600 or (UserInputService.TouchEnabled and minDim < 650))
	local isTablet = UserInputService.TouchEnabled and minDim >= 650
	if isPhone then
		local s = math.min(0.86, (vs.X * 0.86) / baseW, (vs.Y * 0.74) / baseH)
		return math.clamp(s, 0.42, 0.86)
	elseif isTablet then
		local s = math.min(1, (vs.X * 0.88) / baseW, (vs.Y * 0.82) / baseH)
		return math.clamp(s, 0.65, 1)
	end
	local s = math.min(1, (vs.X - 24) / baseW, (vs.Y - 24) / baseH)
	return math.clamp(s, 0.55, 1)
end

local function csAttachResponsiveScale(frame, baseW, baseH, screenGuiRef, scaleInst)
	local sc = scaleInst or Instance.new("UIScale", frame)
	local function refresh()
		if frame and frame.Parent then
			local zoom = frame:GetAttribute("CS_UserZoom") or 1
			local newScale = csGetResponsiveScale(baseW, baseH) * zoom
			sc.Scale = newScale
			-- Keep dragged panel inside visible bounds across phone rotations / resizes
			local vs = csGetViewportSize()
			local halfW = (baseW * newScale) * 0.5
			local halfH = (baseH * newScale) * 0.5
			local p = frame.Position
			local cx = p.X.Scale * vs.X + p.X.Offset
			local cy = p.Y.Scale * vs.Y + p.Y.Offset
			local minX = math.min(vs.X * 0.5, halfW + 8)
			local maxX = math.max(vs.X * 0.5, vs.X - halfW - 8)
			local minY = math.min(vs.Y * 0.5, halfH + 8)
			local maxY = math.max(vs.Y * 0.5, vs.Y - halfH - 8)
			local clampedX = math.clamp(cx, minX, maxX)
			local clampedY = math.clamp(cy, minY, maxY)
			if math.abs(clampedX - cx) > 1 or math.abs(clampedY - cy) > 1 then
				frame.Position = UDim2.new(p.X.Scale, p.X.Offset + (clampedX - cx), p.Y.Scale, p.Y.Offset + (clampedY - cy))
			end
		end
	end
	refresh()
	if screenGuiRef then
		trackConn(screenGuiRef:GetPropertyChangedSignal("AbsoluteSize"):Connect(refresh))
	end
	local camConn = nil
	local function bindCam()
		if camConn then camConn:Disconnect() camConn = nil end
		local cam = workspace.CurrentCamera
		if cam then
			camConn = trackConn(cam:GetPropertyChangedSignal("ViewportSize"):Connect(refresh))
		end
	end
	bindCam()
	trackConn(workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(bindCam))
	task.defer(refresh)
	return sc
end

local _csActiveResize = nil
trackConn(UserInputService.InputChanged:Connect(function(input)
	local r = _csActiveResize
	if not r then return end
	if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then
		return
	end
	local dx = input.Position.X - r.startMouse.X
	local dy = input.Position.Y - r.startMouse.Y
	local sc = (r.scaleInst and r.scaleInst.Scale > 0) and r.scaleInst.Scale or 1

	if r.mode == "scale" then
		local baseSc = csGetResponsiveScale(r.baseW, r.baseH)
		local deltaZ = math.max(dx / (r.baseW * baseSc), dy / (r.baseH * baseSc))
		if dx < 0 and dy < 0 then
			deltaZ = math.min(dx / (r.baseW * baseSc), dy / (r.baseH * baseSc))
		end
		local newZoom = math.clamp(r.startZoom + deltaZ, 0.55, 1.45)
		r.frame:SetAttribute("CS_UserZoom", newZoom)
		if r.scaleInst then
			r.scaleInst.Scale = baseSc * newZoom
		end
	else
		local nw = math.clamp(r.startW + (dx / sc), r.minW, r.maxW)
		local nh = math.clamp(r.startH + (dy / sc), r.minH, r.maxH)
		local adw = nw - r.startW
		local adh = nh - r.startH
		r.frame.Size = UDim2.fromOffset(math.floor(nw + 0.5), math.floor(nh + 0.5))
		r.frame.Position = UDim2.new(
			r.startPos.X.Scale, r.startPos.X.Offset + (adw * sc) * 0.5,
			r.startPos.Y.Scale, r.startPos.Y.Offset + (adh * sc) * 0.5
		)
	end
end))

trackConn(UserInputService.InputEnded:Connect(function(input)
	local r = _csActiveResize
	if r and (input == r.input or input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
		if r.saveKey and r.mode == "scale" then
			csConfig.resize[r.saveKey] = r.frame:GetAttribute("CS_UserZoom") or 1
			csSaveConfig()
		end
		_csActiveResize = nil
		_G.CleanShell_Resizing = false
	end
end))

local function csAttachResizable(frame, baseW, baseH, scaleInst, opts)
	opts = opts or {}
	local mode = opts.mode or "size"
	local saveKey = opts.saveKey
	local minW = opts.minW or 210
	local maxW = opts.maxW or 480
	local minH = opts.minH or 240
	local maxH = opts.maxH or 680

	if saveKey and mode == "scale" then
		local savedZoom = tonumber(csConfig.resize[saveKey])
		if savedZoom then
			savedZoom = math.clamp(savedZoom, 0.55, 1.45)
			frame:SetAttribute("CS_UserZoom", savedZoom)
			if scaleInst then
				scaleInst.Scale = csGetResponsiveScale(baseW, baseH) * savedZoom
			end
		end
	end

	local corner = Instance.new("TextButton")
	corner.Name = "ResizeCorner"
	corner.Size = UDim2.fromOffset(30, 30)
	corner.AnchorPoint = Vector2.new(1, 1)
	corner.Position = UDim2.fromScale(1, 1)
	corner.BackgroundTransparency = 1
	corner.BorderSizePixel = 0
	corner.AutoButtonColor = false
	corner.Text = ""
	corner.ZIndex = 60
	corner.Parent = frame

	local lastTap = 0

	corner.InputBegan:Connect(function(input)
		if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
			return
		end
		local now = os.clock()
		if (now - lastTap) < 0.3 then
			lastTap = 0
			if mode == "scale" then
				frame:SetAttribute("CS_UserZoom", 1)
				if scaleInst then
					scaleInst.Scale = csGetResponsiveScale(baseW, baseH)
				end
				if saveKey then
					csConfig.resize[saveKey] = 1
					csSaveConfig()
				end
			else
				frame.Size = UDim2.fromOffset(baseW, baseH)
			end
			return
		end
		lastTap = now
		_G.CleanShell_Resizing = true
		_csActiveResize = {
			input = input,
			frame = frame,
			baseW = baseW,
			baseH = baseH,
			scaleInst = scaleInst,
			mode = mode,
			saveKey = saveKey,
			minW = minW,
			maxW = maxW,
			minH = minH,
			maxH = maxH,
			startMouse = Vector2.new(input.Position.X, input.Position.Y),
			startW = frame.Size.X.Offset > 0 and frame.Size.X.Offset or baseW,
			startH = frame.Size.Y.Offset > 0 and frame.Size.Y.Offset or baseH,
			startPos = frame.Position,
			startZoom = frame:GetAttribute("CS_UserZoom") or 1,
		}
	end)
end

local function getTopbarMetrics()
	local vs = csGetViewportSize()
	local minDim = math.min(vs.X, vs.Y)
	local isPhone = UserInputService.TouchEnabled or (minDim > 0 and minDim < 500)
	local btnSize = isPhone and 38 or TOPBAR
	local inset = GuiService:GetGuiInset()
	local topY = (inset.Y >= (btnSize + 4))
		and (inset.Y - btnSize - 2)
		or 8

	local rightOffset = isPhone and 22 or 20
	local ok, tb = pcall(function()
		return GuiService.TopbarInset
	end)
	local cam = workspace.CurrentCamera
	local rawW = (cam and cam.ViewportSize.X > 10) and cam.ViewportSize.X or vs.X
	if ok and typeof(tb) == "Rect" and rawW > 10 and tb.Max.X > (rawW * 0.4) and tb.Max.X < (rawW - 12) then
		rightOffset = (rawW - tb.Max.X) + 8
	end
	rightOffset = math.clamp(rightOffset, 16, math.max(16, math.floor(vs.X * 0.35)))

	return UDim2.new(1, -rightOffset, 0, topY), btnSize
end

local function getTopbarPosition()
	local pos = getTopbarMetrics()
	return pos
end

--// ui container — prefer Delta's gethui() / get_hidden_gui() so CoreGui & topbar can't conflict
local uiContainer = playerGui
local coreGuiRef = getService("CoreGui")
do
	local hidden
	if type(gethui) == "function" then
		local ok, hui = pcall(gethui)
		if ok and hui then hidden = hui end
	elseif type(get_hidden_gui) == "function" then
		local ok, hui = pcall(get_hidden_gui)
		if ok and hui then hidden = hui end
	elseif coreGuiRef then
		hidden = coreGuiRef
	end
	if hidden then
		uiContainer = hidden
	end
end

local function csProtectGui(screenGui)
	pcall(function() screenGui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets end)
	if uiContainer == coreGuiRef and type(syn) == "table" and type(syn.protect_gui) == "function" then
		pcall(syn.protect_gui, screenGui)
	end
	screenGui.Parent = uiContainer
end

--// kill stale copy from a previous execute
for _, container in ipairs({ uiContainer, coreGuiRef, playerGui }) do
	if container then
		pcall(function()
			for _, child in ipairs(container:GetChildren()) do
				if child:IsA("ScreenGui") and (child.Name == "CleanShell" or child.Name == "CleanShellDock" or child.Name == "UGCEmotesGui" or child.Name == "AnimationsPackGui" or child.Name == "MovementGui" or child.Name == "PlayerPanelGui") then
					child:Destroy()
				end
			end
		end)
	end
end

--// root
local gui = Instance.new("ScreenGui")
gui.Name = "CleanShell"
gui.ResetOnSpawn = false
gui.DisplayOrder = 50
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
csProtectGui(gui)

--// bottom-right minimized tab dock (own full-bleed ScreenGui so pills always touch true screen edge on notched phones)
local csDockGui = Instance.new("ScreenGui")
csDockGui.Name = "CleanShellDock"
csDockGui.ResetOnSpawn = false
csDockGui.DisplayOrder = 54
csDockGui.IgnoreGuiInset = true
csDockGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
pcall(function() csDockGui.ScreenInsets = Enum.ScreenInsets.None end)
if uiContainer == coreGuiRef and type(syn) == "table" and type(syn.protect_gui) == "function" then
	pcall(syn.protect_gui, csDockGui)
end
csDockGui.Parent = uiContainer

local csDock = Instance.new("Frame")
csDock.Name = "MinimizedDock"
csDock.AnchorPoint = Vector2.new(1, 1)
csDock.Position = UDim2.new(1, 16, 1, -16)
csDock.Size = UDim2.fromOffset(0, 0)
csDock.AutomaticSize = Enum.AutomaticSize.XY
csDock.BackgroundTransparency = 1
csDock.ZIndex = 45
csDock.Parent = csDockGui

local csDockLayout = Instance.new("UIListLayout", csDock)
csDockLayout.FillDirection = Enum.FillDirection.Vertical
csDockLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
csDockLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
csDockLayout.SortOrder = Enum.SortOrder.LayoutOrder
csDockLayout.Padding = UDim.new(0, 6)

local csDockScale = Instance.new("UIScale", csDock)
local function refreshDockScale()
	local vs = csGetViewportSize()
	local minDim = math.min(vs.X, vs.Y)
	local isMob = UserInputService.TouchEnabled or (minDim > 0 and minDim < 600)
	csDockScale.Scale = isMob and math.clamp(minDim / 460, 0.72, 0.95) or 1
	csDock.Position = isMob and UDim2.new(1, 16, 1, -140) or UDim2.new(1, 16, 1, -16)
end
refreshDockScale()
trackConn(gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(refreshDockScale))

local csDockPills = {}
local csDockOrder = 0
local function csSetTabMinimized(tabId, title, iconKey, isMin, onRestore)
	local pill = csDockPills[tabId]
	if not isMin then
		if pill then
			pill.Visible = false
		end
		return
	end
	if not pill then
		csDockOrder = csDockOrder + 1
		pill = Instance.new("TextButton")
		pill.Name = "Dock_" .. tabId
		pill.Size = UDim2.fromOffset(0, 32)
		pill.AutomaticSize = Enum.AutomaticSize.X
		pill.BackgroundColor3 = Color3.new(1, 1, 1)
		pill.BackgroundTransparency = 0
		pill.BorderSizePixel = 0
		pill.AutoButtonColor = false
		pill.Text = ""
		pill.LayoutOrder = csDockOrder
		pill.ZIndex = 46
		pill.Parent = csDock
		Instance.new("UICorner", pill).CornerRadius = UDim.new(1, 0)

		local pGrad = Instance.new("UIGradient", pill)
		pGrad.Rotation = 0
		pGrad.Color = ColorSequence.new(Color3.fromRGB(10, 10, 12), Color3.fromRGB(24, 24, 27))
		pGrad.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.08),
			NumberSequenceKeypoint.new(0.7, 0.14),
			NumberSequenceKeypoint.new(1, 0.36),
		})

		local pStroke = Instance.new("UIStroke", pill)
		pStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		pStroke.Color = Color3.new(1, 1, 1)
		pStroke.Thickness = 1
		pStroke.Transparency = 0.86
		pcall(function() pStroke.BorderStrokePosition = Enum.BorderStrokePosition.Inner end)

		local pad = Instance.new("UIPadding", pill)
		pad.PaddingLeft = UDim.new(0, 5)
		pad.PaddingRight = UDim.new(0, 30)

		local rowLayout = Instance.new("UIListLayout", pill)
		rowLayout.FillDirection = Enum.FillDirection.Horizontal
		rowLayout.VerticalAlignment = Enum.VerticalAlignment.Center
		rowLayout.SortOrder = Enum.SortOrder.LayoutOrder
		rowLayout.Padding = UDim.new(0, 8)

		local badge = Instance.new("Frame")
		badge.Size = UDim2.fromOffset(22, 22)
		badge.BackgroundColor3 = Color3.new(1, 1, 1)
		badge.BackgroundTransparency = 0.90
		badge.BorderSizePixel = 0
		badge.LayoutOrder = 1
		badge.ZIndex = 47
		badge.Parent = pill
		Instance.new("UICorner", badge).CornerRadius = UDim.new(1, 0)

		local ico = Instance.new("ImageLabel")
		ico.AnchorPoint = Vector2.new(0.5, 0.5)
		ico.Position = UDim2.fromScale(0.5, 0.5)
		ico.Size = UDim2.fromOffset(13, 13)
		ico.BackgroundTransparency = 1
		ico.ImageColor3 = TEXT_MAIN
		ico.ScaleType = Enum.ScaleType.Fit
		ico.ZIndex = 48
		ico.Parent = badge
		local spr = _G.CleanShell_MoltoSprites and _G.CleanShell_MoltoSprites[iconKey]
		if spr then
			csApplyMoltoSprite(ico, spr)
		end

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.fromOffset(0, 32)
		lbl.AutomaticSize = Enum.AutomaticSize.X
		lbl.BackgroundTransparency = 1
		lbl.Font = Enum.Font.GothamBold
		lbl.TextSize = 12
		lbl.TextColor3 = TEXT_MAIN
		lbl.Text = title
		lbl.LayoutOrder = 2
		lbl.ZIndex = 47
		lbl.Parent = pill

		csDockPills[tabId] = pill
	end

	pill:SetAttribute("CS_HasRestore", true)
	if not pill:GetAttribute("CS_Bound") then
		pill:SetAttribute("CS_Bound", true)
		pill.Activated:Connect(function()
			pill.Visible = false
			local fn = pill:GetAttribute("CS_TabId")
			if _G.CleanShell_DockRestore and _G.CleanShell_DockRestore[fn] then
				_G.CleanShell_DockRestore[fn]()
			end
		end)
	end
	pill:SetAttribute("CS_TabId", tabId)
	_G.CleanShell_DockRestore = _G.CleanShell_DockRestore or {}
	_G.CleanShell_DockRestore[tabId] = onRestore
	pill.Visible = true
end

--// main panel (Novoline _nv_utilitySurface + panelKit glass)
local NV_WHITE = Color3.new(1, 1, 1)
local NV_ON_TRACK = Color3.fromRGB(242, 242, 244)
local NV_INK = Color3.fromRGB(18, 18, 20)

local panel = Instance.new("Frame")
panel.Name = "Panel"
panel.AnchorPoint = Vector2.new(0.5, 0.5)
panel.Position = UDim2.fromScale(0.5, 0.5)
panel.Size = UDim2.fromOffset(280, 416)
panel.BackgroundColor3 = NV_WHITE
panel.BackgroundTransparency = 0
panel.BorderSizePixel = 0
panel.Visible = false
panel.Parent = gui

Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 28)

local mainGrad = Instance.new("UIGradient", panel)
mainGrad.Rotation = 90
mainGrad.Color = ColorSequence.new(Color3.fromRGB(8, 8, 9), Color3.fromRGB(26, 26, 28))
mainGrad.Transparency = NumberSequence.new(0.08)

local panelEdge = Instance.new("UIStroke", panel)
panelEdge.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
panelEdge.Color = NV_WHITE
panelEdge.Thickness = 1
panelEdge.Transparency = 0
pcall(function() panelEdge.BorderStrokePosition = Enum.BorderStrokePosition.Inner end)
local panelRim = Instance.new("UIGradient", panelEdge)
panelRim.Rotation = 90
panelRim.Color = ColorSequence.new(NV_WHITE)
panelRim.Transparency = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 0.84),
	NumberSequenceKeypoint.new(0.5, 0.92),
	NumberSequenceKeypoint.new(1, 0.78),
})

local panelScale = Instance.new("UIScale")
panelScale.Parent = panel
csAttachResponsiveScale(panel, 280, 416, gui, panelScale)
csAttachResizable(panel, 280, 416, panelScale, { mode = "scale", saveKey = "Settings" })

--// header
local header = Instance.new("TextLabel")
header.Name = "Header"
header.Size = UDim2.new(1, -40, 0, 48)
header.Position = UDim2.new(0, 20, 0, 2)
header.BackgroundTransparency = 1
header.Font = Enum.Font.GothamBold
header.TextSize = 14
header.TextColor3 = TEXT_MAIN
header.TextXAlignment = Enum.TextXAlignment.Left
header.Text = "Settings"
header.ZIndex = 2
header.Parent = panel

--// grouped glass card for all rows
local groupCard = Instance.new("Frame")
groupCard.Name = "GroupCard"
groupCard.Size = UDim2.new(1, -28, 0, 352)
groupCard.Position = UDim2.new(0, 14, 0, 50)
groupCard.BackgroundColor3 = NV_WHITE
groupCard.BackgroundTransparency = 0.955
groupCard.BorderSizePixel = 0
groupCard.ZIndex = 2
groupCard.Parent = panel
Instance.new("UICorner", groupCard).CornerRadius = UDim.new(0, 14)

local function addRowDivider() end

--// baseplate row
local row = Instance.new("TextButton")
row.Name = "BaseplateRow"
row.Size = UDim2.new(1, 0, 0, 44)
row.Position = UDim2.new(0, 0, 0, 308)
row.BackgroundTransparency = 1
row.BorderSizePixel = 0
row.AutoButtonColor = false
row.Text = ""
row.ZIndex = 2
row.Parent = groupCard
addRowDivider(row)

local rowTitle = Instance.new("TextLabel")
rowTitle.Name = "RowTitle"
rowTitle.Size = UDim2.new(1, -80, 1, 0)
rowTitle.Position = UDim2.new(0, 14, 0, 0)
rowTitle.BackgroundTransparency = 1
rowTitle.Font = Enum.Font.GothamBold
rowTitle.TextSize = 13
rowTitle.TextColor3 = TEXT_MAIN
rowTitle.TextXAlignment = Enum.TextXAlignment.Left
rowTitle.Text = "Baseplate"
rowTitle.ZIndex = 3
rowTitle.Parent = row

--// switch track + knob (Novoline style)
local TRACK_W, TRACK_H = 42, 22
local KNOB_PAD, KNOB_SIZE = 2, 18
local KNOB_OFF = UDim2.new(0, KNOB_PAD, 0.5, 0)
local KNOB_ON = UDim2.new(0, TRACK_W - KNOB_SIZE - KNOB_PAD, 0.5, 0)

local track = Instance.new("Frame")
track.Name = "Track"
track.Size = UDim2.fromOffset(TRACK_W, TRACK_H)
track.AnchorPoint = Vector2.new(1, 0.5)
track.Position = UDim2.new(1, -14, 0.5, 0)
track.BackgroundColor3 = NV_WHITE
track.BackgroundTransparency = 0.86
track.BorderSizePixel = 0
track.ZIndex = 3
track.Parent = row

Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)

local knob = Instance.new("Frame")
knob.Name = "Knob"
knob.Size = UDim2.fromOffset(KNOB_SIZE, KNOB_SIZE)
knob.AnchorPoint = Vector2.new(0, 0.5)
knob.Position = KNOB_OFF
knob.BackgroundColor3 = ICON
knob.BorderSizePixel = 0
knob.ZIndex = 4
knob.Parent = track

Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

local baseplateOn = false

local function StopBaseplate()
	local env = (type(getgenv) == "function" and getgenv()) or _G
	env.__CS_BaseplateActive = false
	env.__MicUpBaseplateExtenderPayload = nil
	if type(env.__CS_BaseplateClones) == "table" then
		for k, part in pairs(env.__CS_BaseplateClones) do
			if part and part.Parent then
				pcall(function() part:Destroy() end)
			end
			env.__CS_BaseplateClones[k] = nil
		end
	end
end

-- Ensure no leftover baseplate clones from a previous run remain when toggle starts OFF
StopBaseplate()
table.insert(_csCleanup, StopBaseplate)

local function RunBaseplate()
    task.spawn(function()
        local PLACE_ID = 6884319169
        local env = (type(getgenv) == "function" and getgenv()) or _G
        env.__CS_BaseplateActive = true
        env.__CS_BaseplateRunId = (env.__CS_BaseplateRunId or 0) + 1
        local myRunId = env.__CS_BaseplateRunId

        local PAYLOAD = ([[
local PLACE_ID = %d
local myRunId = %d
local env = (type(getgenv) == "function" and getgenv()) or _G

if game.PlaceId ~= PLACE_ID then
    warn("[BaseplateExtender] Skipped - PlaceId " .. tostring(game.PlaceId) .. " is not Mic Up (" .. PLACE_ID .. ")")
else
    if not game:IsLoaded() then game.Loaded:Wait() end

    local Players = game:GetService("Players")
    local plr = Players.LocalPlayer

    local original = workspace:WaitForChild("Baseplate")
    local sizeX, sizeZ = original.Size.X, original.Size.Z
    local RADIUS = 3

    local clones = env.__CS_BaseplateClones or {}
    env.__CS_BaseplateClones = clones

    local function ensureTile(gx, gz)
        if not env.__CS_BaseplateActive or env.__CS_BaseplateRunId ~= myRunId then return end
        local k = gx .. "," .. gz
        if clones[k] and clones[k].Parent then return end
        local clone = Instance.new("Part")
        clone.Name = "CS_BaseplateTile"
        clone.Size = original.Size
        clone.Material = original.Material
        clone.Color = original.Color
        clone.Anchored = true
        clone.CanCollide = true
        clone.CFrame = original.CFrame * CFrame.new(gx * sizeX, 0, gz * sizeZ)
        clone.Parent = workspace
        clones[k] = clone
    end

    local function update()
        if not env.__CS_BaseplateActive or env.__CS_BaseplateRunId ~= myRunId then return end
        local char = plr.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if not hrp then return end

        local localPos = original.CFrame:PointToObjectSpace(hrp.Position)
        local centerX = math.floor(localPos.X / sizeX + 0.5)
        local centerZ = math.floor(localPos.Z / sizeZ + 0.5)

        for gx = centerX - RADIUS, centerX + RADIUS do
            for gz = centerZ - RADIUS, centerZ + RADIUS do
                if not (gx == 0 and gz == 0) then
                    ensureTile(gx, gz)
                end
            end
        end

        for k, part in pairs(clones) do
            if not part.Parent or (part.Position - hrp.Position).Magnitude > sizeX * (RADIUS + 2) then
                if part.Parent then part:Destroy() end
                clones[k] = nil
            end
        end
    end

    task.spawn(function()
        while original.Parent and env.__CS_BaseplateActive and env.__CS_BaseplateRunId == myRunId do
            update()
            task.wait(1)
        end
    end)

    print("[BaseplateExtender] PlaceId OK - extending baseplate around player")
end

local queueFn = (type(queue_on_teleport) == "function" and queue_on_teleport)
    or (type(queueonteleport) == "function" and queueonteleport)
    or (type(syn) == "table" and type(syn.queue_on_teleport) == "function" and syn.queue_on_teleport)
    or (type(fluxus) == "table" and type(fluxus.queue_on_teleport) == "function" and fluxus.queue_on_teleport)

if queueFn and env.__MicUpBaseplateExtenderPayload and env.__CS_BaseplateActive then
    pcall(queueFn, env.__MicUpBaseplateExtenderPayload)
end
]]):format(PLACE_ID, myRunId)

        env.__MicUpBaseplateExtenderPayload = PAYLOAD
        local fn, err = loadstring(PAYLOAD)
        if fn then
            fn()
        else
            warn("[BaseplateExtender] Failed to load payload: " .. tostring(err))
        end
    end)
end
_G.RunBaseplate = RunBaseplate

--// switch visuals
local function setSwitch(on, skipAnim)
	local target = on and KNOB_ON or KNOB_OFF
	local trackGoal = {
		BackgroundColor3 = on and NV_ON_TRACK or NV_WHITE,
		BackgroundTransparency = on and 0 or 0.86,
	}
	local knobColor = on and NV_INK or ICON
	if skipAnim then
		knob.Position = target
		knob.BackgroundColor3 = knobColor
		track.BackgroundColor3 = trackGoal.BackgroundColor3
		track.BackgroundTransparency = trackGoal.BackgroundTransparency
	else
		TweenService:Create(
			knob,
			TweenInfo.new(0.18, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
			{ Position = target, BackgroundColor3 = knobColor }
		):Play()
		TweenService:Create(
			track,
			TweenInfo.new(0.18, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
			trackGoal
		):Play()
	end
end

--// restore saved Baseplate toggle state
if csConfig.toggles.Baseplate == true then
	baseplateOn = true
	setSwitch(true, true)
	RunBaseplate()
else
	setSwitch(false, true)
end

row.Activated:Connect(function()
	baseplateOn = not baseplateOn
	csConfig.toggles.Baseplate = baseplateOn
	csSaveConfig(true)
	setSwitch(baseplateOn)
	if baseplateOn then
		RunBaseplate()
	else
		StopBaseplate()
	end
end)

--// helper to build action rows in the groupCard
local function createActionRow(name, labelText, posY, hasDivider, badgeText)
	local btn = Instance.new("TextButton")
	btn.Name = name
	btn.Size = UDim2.new(1, 0, 0, 44)
	btn.Position = UDim2.new(0, 0, 0, posY)
	btn.BackgroundTransparency = 1
	btn.BorderSizePixel = 0
	btn.AutoButtonColor = false
	btn.Text = ""
	btn.ZIndex = 2
	btn.Parent = groupCard
	if hasDivider ~= false then
		addRowDivider(btn)
	end

	local title = Instance.new("TextLabel")
	title.Name = "RowTitle"
	title.Size = UDim2.new(1, -88, 1, 0)
	title.Position = UDim2.new(0, 14, 0, 0)
	title.BackgroundTransparency = 1
	title.Font = Enum.Font.GothamBold
	title.TextSize = 13
	title.TextColor3 = TEXT_MAIN
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.Text = labelText
	title.ZIndex = 3
	title.Parent = btn

	local badge = Instance.new("TextLabel")
	badge.Name = "Badge"
	badge.Size = UDim2.fromOffset(54, 26)
	badge.AnchorPoint = Vector2.new(1, 0.5)
	badge.Position = UDim2.new(1, -14, 0.5, 0)
	badge.BackgroundColor3 = NV_WHITE
	badge.BackgroundTransparency = 0.92
	badge.BorderSizePixel = 0
	badge.Font = Enum.Font.GothamBold
	badge.TextSize = 11.5
	badge.TextColor3 = TEXT_MAIN
	badge.Text = badgeText or "Open"
	badge.ZIndex = 3
	badge.Parent = btn

	Instance.new("UICorner", badge).CornerRadius = UDim.new(1, 0)
	local badgeStroke = Instance.new("UIStroke", badge)
	badgeStroke.Color = NV_WHITE
	badgeStroke.Thickness = 1
	badgeStroke.Transparency = 0.85
	badgeStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

	btn.MouseButton1Down:Connect(function()
		TweenService:Create(badge, TweenInfo.new(0.08), { BackgroundTransparency = 0.84 }):Play()
	end)
	btn.MouseButton1Up:Connect(function()
		TweenService:Create(badge, TweenInfo.new(0.16), { BackgroundTransparency = 0.92 }):Play()
	end)

	return btn
end

--// helper to build toggle rows in the groupCard
local function createToggleRow(name, labelText, posY, onChanged, hasDivider)
	local btn = Instance.new("TextButton")
	btn.Name = name
	btn.Size = UDim2.new(1, 0, 0, 44)
	btn.Position = UDim2.new(0, 0, 0, posY)
	btn.BackgroundTransparency = 1
	btn.BorderSizePixel = 0
	btn.AutoButtonColor = false
	btn.Text = ""
	btn.ZIndex = 2
	btn.Parent = groupCard
	if hasDivider ~= false then
		addRowDivider(btn)
	end

	local title = Instance.new("TextLabel")
	title.Name = "RowTitle"
	title.Size = UDim2.new(1, -80, 1, 0)
	title.Position = UDim2.new(0, 14, 0, 0)
	title.BackgroundTransparency = 1
	title.Font = Enum.Font.GothamBold
	title.TextSize = 13
	title.TextColor3 = TEXT_MAIN
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.Text = labelText
	title.ZIndex = 3
	title.Parent = btn

	local rowTrack = Instance.new("Frame")
	rowTrack.Name = "Track"
	rowTrack.Size = UDim2.fromOffset(TRACK_W, TRACK_H)
	rowTrack.AnchorPoint = Vector2.new(1, 0.5)
	rowTrack.Position = UDim2.new(1, -14, 0.5, 0)
	rowTrack.BackgroundColor3 = NV_WHITE
	rowTrack.BackgroundTransparency = 0.86
	rowTrack.BorderSizePixel = 0
	rowTrack.ZIndex = 3
	rowTrack.Parent = btn

	Instance.new("UICorner", rowTrack).CornerRadius = UDim.new(1, 0)

	local rowKnob = Instance.new("Frame")
	rowKnob.Name = "Knob"
	rowKnob.Size = UDim2.fromOffset(KNOB_SIZE, KNOB_SIZE)
	rowKnob.AnchorPoint = Vector2.new(0, 0.5)
	rowKnob.Position = KNOB_OFF
	rowKnob.BackgroundColor3 = ICON
	rowKnob.BorderSizePixel = 0
	rowKnob.ZIndex = 4
	rowKnob.Parent = rowTrack

	Instance.new("UICorner", rowKnob).CornerRadius = UDim.new(1, 0)

	local isOn = false
	local function setVisual(on)
		isOn = on
		TweenService:Create(
			rowKnob,
			TweenInfo.new(0.18, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
			{ Position = on and KNOB_ON or KNOB_OFF, BackgroundColor3 = on and NV_INK or ICON }
		):Play()
		TweenService:Create(
			rowTrack,
			TweenInfo.new(0.18, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
			{ BackgroundColor3 = on and NV_ON_TRACK or NV_WHITE, BackgroundTransparency = on and 0 or 0.86 }
		):Play()
	end

	btn.Activated:Connect(function()
		local nextState = not isOn
		if onChanged then
			local allowed = onChanged(nextState, setVisual)
			if allowed == false then
				return
			end
		end
		setVisual(nextState)
	end)

	return btn, setVisual
end

local ugcEmotesRow = createActionRow("UGCEmotesRow", "UGC Emotes", 88, true)
local animPackRow = createActionRow("AnimPackRow", "Animation Pack", 132, true)
local movementRow = createActionRow("MovementRow", "Movement", 176, true)
local playerRow = createActionRow("PlayerRow", "Player", 220, true)

--// Anti-VCB (exact RunAntiVCB from SYNK.lua)
local antiVcbStarted = false
local function RunAntiVCB()
    task.spawn(function()
        pcall(function()
            local identifyexecutorname = (identifyexecutor and identifyexecutor()) or "Unknown"
            local clonereference = cloneref or function(...) return ... end
            local clonefunction = clonefunction or function(...) return ... end

            local voicechatservice = clonereference(game:GetService("VoiceChatService"))
            local voicechatinternal = clonereference(game:GetService("VoiceChatInternal"))
            local coregui = game:GetService("CoreGui")
            local players = game:GetService("Players")
            local localplayer = players.LocalPlayer
            local getconnectionsfunc = (type(getconnections) == "function") and clonefunction(getconnections) or nil

            local mutedimage = "rbxasset://textures/ui/VoiceChat/MicLight/Muted.png"
            local hiddenfolder = Instance.new("Folder", game:GetService("RobloxReplicatedStorage"))

            local function finddescendant(root, name, timeout)
                if not root then
                    return nil
                end

                local found = root:FindFirstChild(name, true)
                if found then
                    return found
                end

                local deadline = os.clock() + (timeout or 15)
                while os.clock() < deadline do
                    task.wait(0.25)
                    found = root:FindFirstChild(name, true)
                    if found then
                        return found
                    end
                end

                return nil
            end

            local function getcoreguimenu()
                local topbarapp = finddescendant(coregui, "TopBarApp", 15)
                if not topbarapp then
                    return nil
                end

                local unibarleft = finddescendant(topbarapp, "UnibarLeftFrame", 10)
                if not unibarleft then
                    return nil
                end

                return unibarleft:FindFirstChild("UnibarMenu")
                    or unibarleft:FindFirstChild("ChromeMenu")
                    or finddescendant(unibarleft, "UnibarMenu", 3)
                    or finddescendant(unibarleft, "ChromeMenu", 3)
            end

            local function getmicbutton()
                local menu = getcoreguimenu()
                if not menu then
                    return nil, nil
                end

                local button = finddescendant(menu, "toggle_mic_mute", 10)
                return button, button and button.Parent or nil
            end

            local micmutebutton, unibarcontainer = getmicbutton()

            local function geticonlabel(button)
                button = button or micmutebutton
                if not button then
                    return nil
                end

                local iconframe = finddescendant(button, "IntegrationIconFrame", 5)
                local icon = iconframe and finddescendant(iconframe, "IntegrationIcon", 5)
                if not icon then
                    return nil
                end

                return icon:FindFirstChild("1") or icon:FindFirstChildWhichIsA("ImageLabel", true)
            end

            local function getcurrentmutestate()
                return voicechatinternal:IsPublishPaused()
            end

            local function setmutestate(state)
                voicechatinternal:PublishPause(state)
            end

            if not micmutebutton then
                voicechatservice:joinVoice()
                micmutebutton, unibarcontainer = getmicbutton()
            end

            if not micmutebutton then return print("Mic button not found") end

            local micLbl = geticonlabel()
            if micLbl then
                repeat
                    task.wait(2)
                    micLbl = geticonlabel()
                until not micLbl or not micLbl.Parent or micLbl.Image ~= mutedimage
            end

            voicechatservice:leaveVoice()
            task.wait(2)

            local connections = getconnectionsfunc(voicechatinternal.StateChanged)
            for i = 7, #connections do
                if connections[i] then connections[i]:Disable() end
            end

            task.wait(2)
            voicechatservice:joinVoice()

            micmutebutton, unibarcontainer = getmicbutton()

            if micmutebutton and unibarcontainer then
                local clonedmutebutton = micmutebutton:Clone()
                micmutebutton.Parent = hiddenfolder
                clonedmutebutton.Name = "toggle_mic_mute_new"
                clonedmutebutton.Parent = unibarcontainer

                local clonedicon = geticonlabel(clonedmutebutton)
                local originalicon = geticonlabel(micmutebutton)

                setmutestate(true)
                clonedicon.Image = mutedimage

                clonedmutebutton:WaitForChild("IconHitArea_toggle_mic_mute", 15).Activated:Connect(function()
                    local newstate = not getcurrentmutestate()
                    setmutestate(newstate)
                    if newstate then
                        clonedicon.Image = mutedimage
                    else
                        clonedicon.Image = originalicon.Image
                    end
                end)
            end
        end)
    end)
end

local antiVcbRow = createActionRow("AntiVCBRow", "Anti-VCB", 264, true, "Run")
antiVcbRow.Activated:Connect(function()
	if antiVcbStarted then
		return
	end
	antiVcbStarted = true
	local badge = antiVcbRow:FindFirstChild("Badge")
	if badge then
		badge.Text = "Active"
	end
	RunAntiVCB()
end)

--// TP Tool (inventory tool toggle, mobile + PC, SYNK teleport physics)
local tpToolEnabled = false
local tpToolInstance = nil
local tpTouchConn = nil
local tpLastTapTime = 0
local tpRayParams = RaycastParams.new()
tpRayParams.FilterType = Enum.RaycastFilterType.Exclude
tpRayParams.IgnoreWater = false

local function executeTeleportPhysics(screenPos)
	local char = player.Character
	if not char then return end
	local hm = char:FindFirstChildOfClass("Humanoid")
	local root = char:FindFirstChild("HumanoidRootPart") or (hm and hm.RootPart)
	if not root then return end

	local cam = workspace.CurrentCamera
	if not cam then return end
	local pos = screenPos or UserInputService:GetMouseLocation()
	local unitRay = cam:ViewportPointToRay(pos.X, pos.Y)

	tpRayParams.FilterDescendantsInstances = { char }

	local targetPosition = nil
	local hitNormal = nil
	if unitRay then
		local result = workspace:Raycast(unitRay.Origin, unitRay.Direction * 2500, tpRayParams)
		if result and result.Instance and result.Instance:IsA("BasePart") then
			targetPosition = result.Position
			hitNormal = result.Normal
		end
	end

	if not targetPosition then
		local mouse = player:GetMouse()
		if mouse then
			local targetPart = mouse.Target
			if targetPart and targetPart:IsA("BasePart") and not targetPart:IsDescendantOf(char) then
				targetPosition = mouse.Hit.Position
			end
		end
	end

	if not targetPosition then return end

	if hm and hm.SeatPart then
		hm.Sit = false
	end

	local isR15 = (hm and hm.RigType == Enum.HumanoidRigType.R15)
	local standingOffset = 3.1
	if hm then
		if isR15 and hm.HipHeight and hm.HipHeight > 0 then
			standingOffset = hm.HipHeight + (root.Size.Y / 2) + 0.1
		else
			local leg = char:FindFirstChild("Right Leg") or char:FindFirstChild("Left Leg")
			local legHeight = (leg and leg.Size.Y) or 2.0
			standingOffset = legHeight + (root.Size.Y / 2) + 0.1
		end
	end

	local wallOffset = (hitNormal and hitNormal.Y < 0.5) and (hitNormal * 1.5) or Vector3.zero
	local finalPos = targetPosition + wallOffset + Vector3.new(0, standingOffset, 0)

	local horizontalDiff = Vector3.new(root.Position.X - targetPosition.X, 0, root.Position.Z - targetPosition.Z)
	if horizontalDiff.Magnitude > 0.1 then
		root.CFrame = CFrame.new(finalPos, Vector3.new(root.Position.X, finalPos.Y, root.Position.Z)) * CFrame.Angles(0, math.pi, 0)
	else
		root.CFrame = CFrame.new(finalPos) * root.CFrame.Rotation
	end

	if hm and hm.MoveDirection.Magnitude > 0.05 then
		local walkSpeed = (hm.WalkSpeed and hm.WalkSpeed > 0) and hm.WalkSpeed or 16
		root.AssemblyLinearVelocity = hm.MoveDirection.Unit * walkSpeed
	else
		root.AssemblyLinearVelocity = Vector3.zero
	end
	root.AssemblyAngularVelocity = Vector3.zero
end

local function removeTPTool()
	if tpTouchConn then
		tpTouchConn:Disconnect()
		tpTouchConn = nil
	end
	if tpToolInstance then
		pcall(function() tpToolInstance:Destroy() end)
		tpToolInstance = nil
	end
	local bp = player:FindFirstChildOfClass("Backpack")
	if bp then
		for _, item in ipairs(bp:GetChildren()) do
			if item:IsA("Tool") and item.Name == "TP" and item:GetAttribute("CleanShellTP") then
				item:Destroy()
			end
		end
	end
	if player.Character then
		for _, item in ipairs(player.Character:GetChildren()) do
			if item:IsA("Tool") and item.Name == "TP" and item:GetAttribute("CleanShellTP") then
				item:Destroy()
			end
		end
	end
end

local function giveTPTool()
	removeTPTool()
	local bp = player:FindFirstChildOfClass("Backpack") or player:WaitForChild("Backpack", 5)
	if not bp or not tpToolEnabled then return end

	local tool = Instance.new("Tool")
	tool.Name = "TP"
	tool.RequiresHandle = false
	tool.CanBeDropped = false
	tool.ToolTip = "Tap anywhere to teleport"
	tool:SetAttribute("CleanShellTP", true)

	tool.Equipped:Connect(function()
		if tpTouchConn then tpTouchConn:Disconnect() end
		tpTouchConn = UserInputService.TouchTapInWorld:Connect(function(touchPos, processedByUI)
			if processedByUI or not tpToolEnabled then return end
			tpLastTapTime = os.clock()
			executeTeleportPhysics(touchPos)
		end)
	end)

	tool.Unequipped:Connect(function()
		if tpTouchConn then
			tpTouchConn:Disconnect()
			tpTouchConn = nil
		end
	end)

	tool.Activated:Connect(function()
		if not tpToolEnabled then return end
		if (os.clock() - tpLastTapTime) < 0.15 then return end
		executeTeleportPhysics()
	end)

	tool.Parent = bp
	tpToolInstance = tool
end

trackConn(player.CharacterAdded:Connect(function()
	if tpToolEnabled then
		task.wait(0.2)
		if tpToolEnabled then
			giveTPTool()
		end
	end
end))

local _, setTpVisual = createToggleRow("TPToolRow", "TP Tool", 0, function(nextState)
	tpToolEnabled = nextState
	csConfig.toggles.TPTool = nextState
	csSaveConfig(true)
	if nextState then
		giveTPTool()
	else
		removeTPTool()
	end
	return true
end, false)
if csConfig.toggles.TPTool == true then
	tpToolEnabled = true
	setTpVisual(true)
	task.defer(giveTPTool)
end

--// Inf Jump toggle
local infJumpEnabled = false
trackConn(UserInputService.JumpRequest:Connect(function()
	if not infJumpEnabled then return end
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum and hum.Health > 0 then
		hum:ChangeState(Enum.HumanoidStateType.Jumping)
	end
end))

local _, setInfJumpVisual = createToggleRow("InfJumpRow", "Inf Jump", 44, function(nextState)
	infJumpEnabled = nextState
	csConfig.toggles.InfJump = nextState
	csSaveConfig(true)
	return true
end, false)
if csConfig.toggles.InfJump == true then
	infJumpEnabled = true
	setInfJumpVisual(true)
end

--// SYNK Sneak & Glitch Engines + Mobile Floating Toggle Buttons
do
	local LocalPlayer = player
	_G.SneakDirectEnabled = true

-- SNEAK SYSTEM (anti-glitch full noclip, upright Gyro, room floor return)
-- ============================================================================
local _G_SneakState = {
    TweenDuration = 1.0,
    SneakKeybind = Enum.KeyCode.N,
    descentSpeed = 16.0,
    ascentSpeed = 16.0,
    listeningForKey = false,
    noclipEnabled = false,
    isTweening = false,
    isUnderground = false,
    isHolding = false,
    isDescending = false,
    isAscending = false,
    currentY = 0,
    undergroundY = -6,
    savedGroundY = 3.0,
    baseplateY = -6,
    descendConn = nil,
    ascendConn = nil,
    steppedNoclipConn = nil,
    walkConn = nil,
    baseplateFollowConn = nil,
    currentBodyPos = nil,
    currentBodyGyro = nil,
    yHoldBodyPos = nil,
    yHoldBodyGyro = nil,
    secondBaseplate = nil,
    controlGui = nil,
    charAddedConn = nil,
    inputConnection = nil,
    inputEndedConn = nil,
    focusConn = nil,
    updateKeybindText = nil,
    toggleSneak = nil,
    stopSneak = nil,
    setGuiVisible = nil,
    tweenPlayerToBaseplate = nil,
    tweenPlayerToOriginalGround = nil,
    getHeightToBaseplate = nil,
    cleanupSneakGui = nil,
    enableNoclip = nil,
    disableNoclip = nil,
    startDescending = nil,
    stopDescending = nil,
    startAscending = nil,
    ensureBaseplate = nil,
    getSurfaceGroundY = nil,
    isEngineInitialized = false
}

function InitSneakEngine()
    if _G_SneakState.isEngineInitialized then
        return
    end
    _G_SneakState.isEngineInitialized = true

    -- O(1) Cached baseplate reference (0 workspace searches / 0 property writes)
    local function ensureBaseplate()
        local bp = _G_SneakState.secondBaseplate
        if bp and bp.Parent and bp:IsA("BasePart") then
            return bp
        end
        bp = workspace:FindFirstChild("SecondBaseplate")
        if not bp or not bp:IsA("BasePart") or not bp.Parent then
            bp = Instance.new("Part")
            bp.Name = "SecondBaseplate"
            bp.Size = Vector3.new(1024, 1, 1024)
            bp.Position = Vector3.new(108.033035, -6, -24.9428463)
            bp.Anchored = true
            bp.CanCollide = true
            bp.Transparency = 1
            bp.Material = Enum.Material.SmoothPlastic
            bp.TopSurface = Enum.SurfaceType.Smooth
            bp.BottomSurface = Enum.SurfaceType.Smooth
            bp.Parent = workspace
        end
        _G_SneakState.secondBaseplate = bp
        return bp
    end
    _G_SneakState.ensureBaseplate = ensureBaseplate
    ensureBaseplate()

    -- Zero-allocation part cache (0 garbage allocations at 240+ FPS)
    local _cachedSneakParts = {}
    local _charDescendantConn = nil

    local function refreshSneakPartsCache(char)
        table.clear(_cachedSneakParts)
        if not char then return end
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") then
                table.insert(_cachedSneakParts, part)
            end
        end
    end

    -- Full Noclip while underground: uses conditional write guard (only writes if CanCollide == true)
    local function enableNoclip()
        if _G_SneakState.steppedNoclipConn then
            _G_SneakState.steppedNoclipConn:Disconnect()
            _G_SneakState.steppedNoclipConn = nil
        end
        if _charDescendantConn then
            _charDescendantConn:Disconnect()
            _charDescendantConn = nil
        end
        _G_SneakState.noclipEnabled = true

        local c = LocalPlayer.Character
        refreshSneakPartsCache(c)
        if c then
            _charDescendantConn = c.DescendantAdded:Connect(function(desc)
                if desc:IsA("BasePart") then
                    table.insert(_cachedSneakParts, desc)
                end
            end)
        end

        _G_SneakState.steppedNoclipConn = RunService.Stepped:Connect(function()
            if not _G_SneakState.noclipEnabled then return end
            for i = 1, #_cachedSneakParts do
                local part = _cachedSneakParts[i]
                if part and part.Parent and part.CanCollide then
                    part.CanCollide = false
                end
            end
        end)
    end

    local function disableNoclip()
        _G_SneakState.noclipEnabled = false
        if _G_SneakState.steppedNoclipConn then
            _G_SneakState.steppedNoclipConn:Disconnect()
            _G_SneakState.steppedNoclipConn = nil
        end
        if _charDescendantConn then
            _charDescendantConn:Disconnect()
            _charDescendantConn = nil
        end
        pcall(function()
            for i = 1, #_cachedSneakParts do
                local part = _cachedSneakParts[i]
                if part and part.Parent then
                    local name = part.Name
                    if name:find("Leg") or name:find("Foot") or name:find("Torso") or name == "Head" then
                        if not part.CanCollide then
                            part.CanCollide = true
                        end
                    elseif name == "HumanoidRootPart" then
                        part.CanCollide = false
                    end
                end
            end
        end)
    end
    _G_SneakState.enableNoclip = enableNoclip
    _G_SneakState.disableNoclip = disableNoclip

    local function getHeightToBaseplate()
        local bp = ensureBaseplate()
        local baseplateSurfaceY = bp.Position.Y + (bp.Size.Y / 2)
        local feetOffset = 3
        return baseplateSurfaceY + feetOffset
    end
    _G_SneakState.getHeightToBaseplate = getHeightToBaseplate

    -- Dynamic Baseplate Follower: only active while underground, throttled to >20 studs delta (0 CPU overhead on surface)
    local function startBaseplateFollower()
        if _G_SneakState.baseplateFollowConn then
            _G_SneakState.baseplateFollowConn:Disconnect()
            _G_SneakState.baseplateFollowConn = nil
        end
        local _bpChar, _bpHrp = nil, nil
        _G_SneakState.baseplateFollowConn = RunService.Heartbeat:Connect(function()
            if not _G_SneakState.isUnderground or _G_SneakState.isTweening then return end
            local c = LocalPlayer.Character
            if c ~= _bpChar or not _bpHrp or not _bpHrp.Parent then
                _bpChar = c
                _bpHrp = c and c:FindFirstChild("HumanoidRootPart")
            end
            local hrp = _bpHrp
            local bp = _G_SneakState.secondBaseplate
            if not bp or not bp.Parent then
                bp = ensureBaseplate()
            end
            if hrp and bp and bp.Parent then
                local hp, bpp = hrp.Position, bp.Position
                local dx = hp.X - bpp.X
                local dz = hp.Z - bpp.Z
                if (dx * dx + dz * dz) > 400 then
                    bp.Position = Vector3.new(hp.X, -6, hp.Z)
                end
            end
        end)
    end

    local function stopBaseplateFollower()
        if _G_SneakState.baseplateFollowConn then
            _G_SneakState.baseplateFollowConn:Disconnect()
            _G_SneakState.baseplateFollowConn = nil
        end
    end

    -- Function to tween the player down to the baseplate (from sneak.lua)
    local function tweenPlayerToBaseplate()
        if not _G.SneakDirectEnabled then return end
        if _G_SneakState.isTweening then return end
        _G_SneakState.isTweening = true

        if _G_SneakState.tweenConn then
            _G_SneakState.tweenConn:Disconnect()
            _G_SneakState.tweenConn = nil
        end

        local character = LocalPlayer.Character
        local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if not character or not humanoidRootPart or not humanoid then
            _G_SneakState.isTweening = false
            return
        end

        for _, obj in ipairs(humanoidRootPart:GetChildren()) do
            if obj:IsA("BodyPosition") or obj:IsA("BodyGyro") then
                pcall(function() obj:Destroy() end)
            end
        end

        local bp = ensureBaseplate()
        bp.Position = Vector3.new(humanoidRootPart.Position.X, -6, humanoidRootPart.Position.Z)

        -- Save starting ground level
        _G_SneakState.savedGroundY = humanoidRootPart.Position.Y

        -- Save original orientation
        local originalCFrame = humanoidRootPart.CFrame
        local originalLookVector = originalCFrame.LookVector

        -- Set PlatformStand to true to prevent Humanoid floor collision fighting
        humanoid.PlatformStand = true
        enableNoclip()

        local targetPosition = Vector3.new(
            humanoidRootPart.Position.X,
            getHeightToBaseplate(),
            humanoidRootPart.Position.Z
        )

        local targetCFrame = CFrame.new(targetPosition, targetPosition + originalLookVector)

        local bodyPosition = Instance.new("BodyPosition")
        bodyPosition.MaxForce = Vector3.new(100000, 100000, 100000)
        bodyPosition.Position = targetPosition
        bodyPosition.P = 10000
        bodyPosition.D = 1000
        bodyPosition.Parent = humanoidRootPart
        _G_SneakState.currentBodyPos = bodyPosition

        local bodyGyro = Instance.new("BodyGyro")
        bodyGyro.MaxTorque = Vector3.new(100000, 100000, 100000)
        bodyGyro.CFrame = targetCFrame
        bodyGyro.P = 10000
        bodyGyro.D = 1000
        bodyGyro.Parent = humanoidRootPart
        _G_SneakState.currentBodyGyro = bodyGyro

        local startTime = os.clock()
        local connection
        connection = RunService.Heartbeat:Connect(function()
            if not humanoidRootPart or not humanoidRootPart.Parent then
                if connection then connection:Disconnect() end
                return
            end

            local timedOut = (os.clock() - startTime) > 2.5
            if timedOut or (humanoidRootPart.Position - targetPosition).Magnitude < 1.2 or humanoidRootPart.Position.Y <= (targetPosition.Y + 0.3) then
                _G_SneakState.isTweening = false
                _G_SneakState.isUnderground = true
                humanoid.PlatformStand = false

                if bodyPosition and bodyPosition.Parent then
                    bodyPosition:Destroy()
                end
                if bodyGyro and bodyGyro.Parent then
                    bodyGyro:Destroy()
                end
                _G_SneakState.currentBodyPos = nil
                _G_SneakState.currentBodyGyro = nil
                if connection then
                    connection:Disconnect()
                    _G_SneakState.tweenConn = nil
                end

                startBaseplateFollower()
            end
        end)
        _G_SneakState.tweenConn = connection
    end
    _G_SneakState.tweenPlayerToBaseplate = tweenPlayerToBaseplate
    _G_SneakState.startDescending = tweenPlayerToBaseplate

    -- Surface ground raycast detection (prevents getting stuck or hitting ceilings)
    local function getSurfaceGroundY()
        local character = LocalPlayer.Character
        local hrp = character and character:FindFirstChild("HumanoidRootPart")
        local defaultY = _G_SneakState.savedGroundY or 3.0
        if not hrp then return defaultY end

        local rayParams = RaycastParams.new()
        rayParams.FilterType = Enum.RaycastFilterType.Exclude
        local filterList = {character}
        if _G_SneakState.secondBaseplate then
            table.insert(filterList, _G_SneakState.secondBaseplate)
        end
        rayParams.FilterDescendantsInstances = filterList

        local checkY = math.max(defaultY + 5, hrp.Position.Y + 15)
        local startPos = Vector3.new(hrp.Position.X, checkY, hrp.Position.Z)
        local rayResult = workspace:Raycast(startPos, Vector3.new(0, -60, 0), rayParams)
        if rayResult and rayResult.Position then
            return rayResult.Position.Y + 3.0
        end
        return defaultY
    end
    _G_SneakState.getSurfaceGroundY = getSurfaceGroundY

    -- Function to tween the player back to the original ground (from sneak.lua)
    local function tweenPlayerToOriginalGround()
        if _G_SneakState.isTweening then return end
        _G_SneakState.isTweening = true

        if _G_SneakState.tweenConn then
            _G_SneakState.tweenConn:Disconnect()
            _G_SneakState.tweenConn = nil
        end

        local character = LocalPlayer.Character
        local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if not character or not humanoidRootPart or not humanoid then
            _G_SneakState.isTweening = false
            return
        end

        for _, obj in ipairs(humanoidRootPart:GetChildren()) do
            if obj:IsA("BodyPosition") or obj:IsA("BodyGyro") then
                pcall(function() obj:Destroy() end)
            end
        end

        local originalCFrame = humanoidRootPart.CFrame
        local originalLookVector = originalCFrame.LookVector

        humanoid.PlatformStand = true

        local targetY = getSurfaceGroundY()
        local targetPosition = Vector3.new(
            humanoidRootPart.Position.X,
            targetY,
            humanoidRootPart.Position.Z
        )

        local targetCFrame = CFrame.new(targetPosition, targetPosition + originalLookVector)

        local bodyPosition = Instance.new("BodyPosition")
        bodyPosition.MaxForce = Vector3.new(100000, 100000, 100000)
        bodyPosition.Position = targetPosition
        bodyPosition.P = 10000
        bodyPosition.D = 1000
        bodyPosition.Parent = humanoidRootPart
        _G_SneakState.currentBodyPos = bodyPosition

        local bodyGyro = Instance.new("BodyGyro")
        bodyGyro.MaxTorque = Vector3.new(100000, 100000, 100000)
        bodyGyro.CFrame = targetCFrame
        bodyGyro.P = 10000
        bodyGyro.D = 1000
        bodyGyro.Parent = humanoidRootPart
        _G_SneakState.currentBodyGyro = bodyGyro

        local startTime = os.clock()
        local connection
        connection = RunService.Heartbeat:Connect(function()
            if not humanoidRootPart or not humanoidRootPart.Parent then
                if connection then connection:Disconnect() end
                return
            end

            local timedOut = (os.clock() - startTime) > 2.5
            if timedOut or (humanoidRootPart.Position - targetPosition).Magnitude < 1.2 or humanoidRootPart.Position.Y >= (targetPosition.Y - 0.3) then
                _G_SneakState.isTweening = false
                _G_SneakState.isUnderground = false
                humanoid.PlatformStand = false

                if bodyPosition and bodyPosition.Parent then
                    bodyPosition:Destroy()
                end
                if bodyGyro and bodyGyro.Parent then
                    bodyGyro:Destroy()
                end
                _G_SneakState.currentBodyPos = nil
                _G_SneakState.currentBodyGyro = nil
                if connection then
                    connection:Disconnect()
                    _G_SneakState.tweenConn = nil
                end

                stopBaseplateFollower()
                disableNoclip()
            end
        end)
        _G_SneakState.tweenConn = connection
    end
    _G_SneakState.tweenPlayerToOriginalGround = tweenPlayerToOriginalGround
    _G_SneakState.startAscending = tweenPlayerToOriginalGround

    -- Robust stop/cleanup function called when toggle is switched off
    local function stopSneak(teleportToSurface)
        if _G_SneakState.tweenConn then
            _G_SneakState.tweenConn:Disconnect()
            _G_SneakState.tweenConn = nil
        end
        if _G_SneakState.descendConn then
            _G_SneakState.descendConn:Disconnect()
            _G_SneakState.descendConn = nil
        end
        if _G_SneakState.ascendConn then
            _G_SneakState.ascendConn:Disconnect()
            _G_SneakState.ascendConn = nil
        end

        stopBaseplateFollower()

        local character = LocalPlayer.Character
        local hrp = character and character:FindFirstChild("HumanoidRootPart")
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")

        if hrp then
            for _, obj in ipairs(hrp:GetChildren()) do
                if obj:IsA("BodyPosition") or obj:IsA("BodyGyro") then
                    pcall(function() obj:Destroy() end)
                end
            end
        end
        _G_SneakState.currentBodyPos = nil
        _G_SneakState.currentBodyGyro = nil

        if humanoid then
            humanoid.PlatformStand = false
        end

        local wasActive = _G_SneakState.isUnderground or _G_SneakState.isTweening
        _G_SneakState.isTweening = false
        _G_SneakState.isUnderground = false
        _G_SneakState.isHolding = false
        _G_SneakState.isDescending = false
        _G_SneakState.isAscending = false

        if teleportToSurface and wasActive and hrp then
            local targetY = getSurfaceGroundY()
            if hrp.Position.Y < (targetY - 0.5) then
                hrp.CFrame = CFrame.new(hrp.Position.X, targetY, hrp.Position.Z) * hrp.CFrame.Rotation
            end
        end

        disableNoclip()
    end
    _G_SneakState.stopSneak = stopSneak

    local function performSneakToggle()
        if not _G.SneakDirectEnabled then return end
        if _G_SneakState.isTweening then return end
        if _G_SneakState.isUnderground then
            tweenPlayerToOriginalGround()
        else
            tweenPlayerToBaseplate()
        end
    end
    _G_SneakState.toggleSneak = performSneakToggle

    -- Ensure no standalone BaseplateControlGUI shows on screen
    local function cleanupSneakGui()
        pcall(function()
            local pgui = LocalPlayer and LocalPlayer:FindFirstChildOfClass("PlayerGui")
            if pgui then
                local g = pgui:FindFirstChild("BaseplateControlGUI")
                if g then g:Destroy() end
            end
        end)
        pcall(function()
            local cg = game:GetService("CoreGui")
            if cg then
                local g = cg:FindFirstChild("BaseplateControlGUI")
                if g then g:Destroy() end
            end
        end)
        pcall(function()
            if typeof(gethui) == "function" then
                local hui = gethui()
                if hui then
                    local g = hui:FindFirstChild("BaseplateControlGUI")
                    if g then g:Destroy() end
                end
            end
        end)
    end
    cleanupSneakGui()
    _G_SneakState.cleanupSneakGui = cleanupSneakGui

    -- Keybind listeners: Hold to go down, Release to stay, Press when underground to come up slowly
    if not _G_SneakState.inputConnection then
        _G_SneakState.inputConnection = UserInputService.InputBegan:Connect(function(input, gameProcessed)
            if _G_SneakState.listeningForKey then
                if input.UserInputType == Enum.UserInputType.Keyboard then
                    _G_SneakState.listeningForKey = false
                    _G_SneakState.SneakKeybind = input.KeyCode
                    if _G_SneakState.updateKeybindText then
                        _G_SneakState.updateKeybindText(tostring(input.KeyCode.Name))
                    end
                    pcall(function() if SaveSYNKConfig then SaveSYNKConfig() end end)
                end
                return
            end
            if gameProcessed or UserInputService:GetFocusedTextBox() or _G.IsBindingKey then return end
            if not _G.SneakDirectEnabled then return end
            if input.UserInputType == Enum.UserInputType.Keyboard then
                local bind = _G_SneakState.SneakKeybind or Enum.KeyCode.N
                if input.KeyCode == bind then
                    performSneakToggle()
                end
            end
        end)
    end

    -- CharacterAdded reconnect
    if not _G_SneakState.charAddedConn then
        _G_SneakState.charAddedConn = LocalPlayer.CharacterAdded:Connect(function()
            if _G_SneakState.descendConn then
                _G_SneakState.descendConn:Disconnect()
                _G_SneakState.descendConn = nil
            end
            if _G_SneakState.ascendConn then
                _G_SneakState.ascendConn:Disconnect()
                _G_SneakState.ascendConn = nil
            end
            if _G_SneakState.steppedNoclipConn then
                _G_SneakState.steppedNoclipConn:Disconnect()
                _G_SneakState.steppedNoclipConn = nil
            end
            local c = LocalPlayer.Character
            local hrp = c and c:FindFirstChild("HumanoidRootPart")
            if hrp then
                for _, obj in ipairs(hrp:GetChildren()) do
                    if obj:IsA("BodyPosition") or obj:IsA("BodyGyro") then
                        pcall(function() obj:Destroy() end)
                    end
                end
            end
            _G_SneakState.isHolding = false
            _G_SneakState.isDescending = false
            _G_SneakState.isAscending = false
            _G_SneakState.isTweening = false
            _G_SneakState.isUnderground = false
            disableNoclip()
        end)
    end
end
InitSneakEngine()

local _G_GlitchState = {
    glitchActive = false,
    glitchKeybind = Enum.KeyCode.X,
    listeningForKey = false,
    updateKeybindText = nil,
    globalConnBeg = nil,
    globalConnEnd = nil,
    charConn = nil,
    diedConn = nil,
    camConn = nil,
    loopThread = nil,
    appliedOffset = Vector3.zero,
    camAnchor = nil,
}

function updateGlitchUIState(active)
    if _G.GlitchStatusText then
        if active then
            _G.GlitchStatusText.Text = "ACTIVE"
            _G.GlitchStatusText.TextColor3 = Color3.fromRGB(255, 255, 255)
        else
            _G.GlitchStatusText.Text = "INACTIVE"
            _G.GlitchStatusText.TextColor3 = Color3.fromRGB(180, 185, 200)
        end
    end
end

local function applyGlitchOffset(hrp, nextOffset)
    local prevOffset = _G_GlitchState.appliedOffset or Vector3.zero
    if hrp and hrp.Parent then
        hrp.CFrame = hrp.CFrame + (nextOffset - prevOffset)
    end
    _G_GlitchState.appliedOffset = nextOffset
end

local function restoreGlitchOffset()
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    applyGlitchOffset(hrp, Vector3.zero)
end

local function cleanupGlitchCamera()
    if _G_GlitchState.camConn then
        pcall(function() _G_GlitchState.camConn:Disconnect() end)
        _G_GlitchState.camConn = nil
    end

    local cam = game:GetService("Workspace").CurrentCamera
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")

    if cam then
        cam.CameraType = Enum.CameraType.Custom
        if hum and hum.Health > 0 then
            cam.CameraSubject = hum
        end
    end

    if _G_GlitchState.camAnchor then
        pcall(function() _G_GlitchState.camAnchor:Destroy() end)
        _G_GlitchState.camAnchor = nil
    end
end

function ToggleGlitch(state)
    if state == nil then
        _G_GlitchState.glitchActive = not _G_GlitchState.glitchActive
    else
        _G_GlitchState.glitchActive = state
    end

    updateGlitchUIState(_G_GlitchState.glitchActive)

    if _G_GlitchState.glitchActive then
        if _G_GlitchState.loopThread then
            pcall(task.cancel, _G_GlitchState.loopThread)
            _G_GlitchState.loopThread = nil
        end
        restoreGlitchOffset()
        cleanupGlitchCamera()

        local char = LocalPlayer.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")

        if not hrp or (hum and hum.Health <= 0) then
            _G_GlitchState.glitchActive = false
            updateGlitchUIState(false)
            return false
        end

        local cam = game:GetService("Workspace").CurrentCamera
        local anchor = Instance.new("Part")
        anchor.Name = "SYNK_GlitchCamAnchor"
        anchor.Size = Vector3.new(0.1, 0.1, 0.1)
        anchor.Transparency = 1
        anchor.CanCollide = false
        anchor.CanTouch = false
        anchor.CanQuery = false
        anchor.CastShadow = false
        anchor.Anchored = true
        anchor.CFrame = CFrame.new(hrp.Position + Vector3.new(0, 1.5, 0))
        anchor.Parent = workspace
        _G_GlitchState.camAnchor = anchor

        if cam then
            cam.CameraType = Enum.CameraType.Custom
            cam.CameraSubject = anchor
        end

        -- Keep camera smoothly locked onto the character's un-glitched world position
        local _gCamChar, _gCamHrp = nil, nil
        local _gCamUp = Vector3.new(0, 1.5, 0)
        _G_GlitchState.camConn = RunService.RenderStepped:Connect(function()
            if not _G_GlitchState.glitchActive then return end
            local currentChar = LocalPlayer.Character
            if currentChar ~= _gCamChar or not _gCamHrp or not _gCamHrp.Parent then
                _gCamChar = currentChar
                _gCamHrp = currentChar and currentChar:FindFirstChild("HumanoidRootPart")
            end
            local currentAnchor = _G_GlitchState.camAnchor
            if _gCamHrp and currentAnchor and currentAnchor.Parent then
                local offset = _G_GlitchState.appliedOffset or Vector3.zero
                currentAnchor.CFrame = CFrame.new((_gCamHrp.Position - offset) + _gCamUp)
            end
        end)

        local stepOffsets = { 10, -10, 0 }
        _G_GlitchState.loopThread = task.spawn(function()
            while _G_GlitchState.glitchActive do
                local currentChar = LocalPlayer.Character
                local currentHrp = currentChar and currentChar:FindFirstChild("HumanoidRootPart")
                local currentHum = currentChar and currentChar:FindFirstChildOfClass("Humanoid")
                if not currentHrp or (currentHum and currentHum.Health <= 0) then
                    break
                end

                local rv = currentHrp.CFrame.RightVector
                local flat = Vector3.new(rv.X, 0, rv.Z)
                local cycleRight = (flat.Magnitude > 0.01) and flat.Unit or Vector3.new(1, 0, 0)

                local alive = true
                for _, mul in ipairs(stepOffsets) do
                    if not _G_GlitchState.glitchActive then
                        alive = false
                        break
                    end
                    currentChar = LocalPlayer.Character
                    currentHrp = currentChar and currentChar:FindFirstChild("HumanoidRootPart")
                    currentHum = currentChar and currentChar:FindFirstChildOfClass("Humanoid")
                    if not currentHrp or (currentHum and currentHum.Health <= 0) then
                        alive = false
                        break
                    end
                    applyGlitchOffset(currentHrp, cycleRight * mul)
                    task.wait(0.01)
                end
                if not alive then break end
            end

            restoreGlitchOffset()
            cleanupGlitchCamera()
            _G_GlitchState.loopThread = nil
        end)
    else
        if _G_GlitchState.loopThread then
            pcall(task.cancel, _G_GlitchState.loopThread)
            _G_GlitchState.loopThread = nil
        end
        restoreGlitchOffset()
        cleanupGlitchCamera()
    end
    return _G_GlitchState.glitchActive
end

function InitGlitchEngine()
    if not _G_GlitchState.charConn then
        local function bindCharacterDied(char)
            if not char then return end
            if _G_GlitchState.diedConn then
                _G_GlitchState.diedConn:Disconnect()
                _G_GlitchState.diedConn = nil
            end
            local hum = char:WaitForChild("Humanoid", 5) or char:FindFirstChildOfClass("Humanoid")
            if hum then
                _G_GlitchState.diedConn = hum.Died:Connect(function()
                    if _G_GlitchState.glitchActive then
                        if ToggleGlitchDirect then
                            ToggleGlitchDirect(false)
                        else
                            ToggleGlitch(false)
                        end
                    end
                end)
            end
        end

        _G_GlitchState.charConn = LocalPlayer.CharacterAdded:Connect(bindCharacterDied)
        if LocalPlayer.Character then
            task.spawn(bindCharacterDied, LocalPlayer.Character)
        end
    end
end

	InitGlitchEngine()

	--// Dedicated Movement GUI (Sneak, Glitch, CFrame Speed)
	local movementGui = Instance.new("ScreenGui")
	movementGui.Name = "MovementGui"
	movementGui.ResetOnSpawn = false
	movementGui.DisplayOrder = 55
	movementGui.IgnoreGuiInset = true
	movementGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	movementGui.Enabled = false
	csProtectGui(movementGui)

	local mPanel = Instance.new("Frame")
	mPanel.Name = "MovementPanel"
	mPanel.AnchorPoint = Vector2.new(0.5, 0.5)
	mPanel.Position = UDim2.fromScale(0.5, 0.48)
	mPanel.Size = UDim2.fromOffset(280, 250)
	mPanel.BackgroundColor3 = NV_WHITE
	mPanel.BackgroundTransparency = 0
	mPanel.BorderSizePixel = 0
	mPanel.ClipsDescendants = true
	mPanel.Parent = movementGui
	local mScale = csAttachResponsiveScale(mPanel, 280, 250, movementGui)
	csAttachResizable(mPanel, 280, 250, mScale, { mode = "scale", saveKey = "Movement" })
	Instance.new("UICorner", mPanel).CornerRadius = UDim.new(0, 28)

	local mGrad = Instance.new("UIGradient", mPanel)
	mGrad.Rotation = 90
	mGrad.Color = ColorSequence.new(Color3.fromRGB(8, 8, 9), Color3.fromRGB(26, 26, 28))
	mGrad.Transparency = NumberSequence.new(0.08)

	local mEdge = Instance.new("UIStroke", mPanel)
	mEdge.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	mEdge.Color = NV_WHITE
	mEdge.Thickness = 1
	mEdge.Transparency = 0
	pcall(function() mEdge.BorderStrokePosition = Enum.BorderStrokePosition.Inner end)
	local mRim = Instance.new("UIGradient", mEdge)
	mRim.Rotation = 90
	mRim.Color = ColorSequence.new(NV_WHITE)
	mRim.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.84),
		NumberSequenceKeypoint.new(0.5, 0.92),
		NumberSequenceKeypoint.new(1, 0.78),
	})

	local mBar = Instance.new("Frame")
	mBar.Name = "TopBar"
	mBar.Size = UDim2.new(1, 0, 0, 40)
	mBar.BackgroundTransparency = 1
	mBar.Parent = mPanel

	do
		local dragging, dragStart, startPos = false, Vector2.zero, mPanel.Position
		mBar.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				if _G.SYNK_IsSlidingToClose then return end
				dragging = true
				dragStart = input.Position
				startPos = mPanel.Position
				local endConn
				endConn = input.Changed:Connect(function()
					if input.UserInputState == Enum.UserInputState.End then
						dragging = false
						if endConn then endConn:Disconnect() end
					end
				end)
			end
		end)
		trackConn(UserInputService.InputChanged:Connect(function(input)
			if not dragging or _G.SYNK_IsSlidingToClose then return end
			if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
				local delta = input.Position - dragStart
				if delta.Magnitude >= 4 then
					mPanel.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
				end
			end
		end))
	end

	local mGroup = Instance.new("Frame")
	mGroup.Name = "GroupCard"
	mGroup.Size = UDim2.new(1, -28, 0, 138)
	mGroup.Position = UDim2.new(0, 14, 0, 42)
	mGroup.BackgroundColor3 = NV_WHITE
	mGroup.BackgroundTransparency = 0.955
	mGroup.BorderSizePixel = 0
	mGroup.ZIndex = 2
	mGroup.Parent = mPanel
	Instance.new("UICorner", mGroup).CornerRadius = UDim.new(0, 14)

	local function makeMovementToggle(labelText, posY, onToggle)
		local btn = Instance.new("TextButton")
		btn.Size = UDim2.new(1, 0, 0, 46)
		btn.Position = UDim2.new(0, 0, 0, posY)
		btn.BackgroundTransparency = 1
		btn.BorderSizePixel = 0
		btn.AutoButtonColor = false
		btn.Text = ""
		btn.ZIndex = 2
		btn.Parent = mGroup

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -80, 1, 0)
		lbl.Position = UDim2.new(0, 14, 0, 0)
		lbl.BackgroundTransparency = 1
		lbl.Font = Enum.Font.GothamBold
		lbl.TextSize = 13
		lbl.TextColor3 = TEXT_MAIN
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.Text = labelText
		lbl.ZIndex = 3
		lbl.Parent = btn

		local rTrack = Instance.new("Frame")
		rTrack.Size = UDim2.fromOffset(TRACK_W, TRACK_H)
		rTrack.AnchorPoint = Vector2.new(1, 0.5)
		rTrack.Position = UDim2.new(1, -14, 0.5, 0)
		rTrack.BackgroundColor3 = NV_WHITE
		rTrack.BackgroundTransparency = 0.86
		rTrack.BorderSizePixel = 0
		rTrack.ZIndex = 3
		rTrack.Parent = btn
		Instance.new("UICorner", rTrack).CornerRadius = UDim.new(1, 0)

		local rKnob = Instance.new("Frame")
		rKnob.Size = UDim2.fromOffset(KNOB_SIZE, KNOB_SIZE)
		rKnob.AnchorPoint = Vector2.new(0, 0.5)
		rKnob.Position = KNOB_OFF
		rKnob.BackgroundColor3 = ICON
		rKnob.BorderSizePixel = 0
		rKnob.ZIndex = 4
		rKnob.Parent = rTrack
		Instance.new("UICorner", rKnob).CornerRadius = UDim.new(1, 0)

		local isOn = false
		local function setVis(on)
			isOn = on
			TweenService:Create(rKnob, TweenInfo.new(0.18, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
				Position = on and KNOB_ON or KNOB_OFF,
				BackgroundColor3 = on and NV_INK or ICON,
			}):Play()
			TweenService:Create(rTrack, TweenInfo.new(0.18, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
				BackgroundColor3 = on and NV_ON_TRACK or NV_WHITE,
				BackgroundTransparency = on and 0 or 0.86,
			}):Play()
		end

		btn.Activated:Connect(function()
			local nextVal = not isOn
			local ok = onToggle(nextVal)
			if ok ~= false then
				setVis(nextVal)
			end
		end)

		return setVis
	end

	local setSneakVis = makeMovementToggle("Sneak", 92, function(on)
		if _G_SneakState.isTweening then return false end
		csConfig.toggles.Sneak = on
		csSaveConfig(true)
		if on then
			if not _G_SneakState.isUnderground and _G_SneakState.toggleSneak then
				_G_SneakState.toggleSneak()
			end
		else
			if _G_SneakState.isUnderground and _G_SneakState.toggleSneak then
				_G_SneakState.toggleSneak()
			end
		end
		return true
	end)

	local setGlitchVis = makeMovementToggle("Glitch", 46, function(on)
		csConfig.toggles.Glitch = on
		csSaveConfig(true)
		ToggleGlitch(on)
		return true
	end)

	local spinActive = false
	local spinConn = nil
	local SPIN_SPEED = 10
	local function setSpin(on)
		spinActive = on
		if spinConn then
			spinConn:Disconnect()
			spinConn = nil
		end
		local c = LocalPlayer.Character
		local h = c and c:FindFirstChildOfClass("Humanoid")
		if on then
			if h then h.AutoRotate = false end
			local spChar, spHum, spHrp = nil, nil, nil
			spinConn = trackConn(RunService.Heartbeat:Connect(function(dt)
				if not spinActive then return end
				local char = LocalPlayer.Character
				if char ~= spChar or not spHum or not spHum.Parent or not spHrp or not spHrp.Parent then
					spChar = char
					spHum = char and char:FindFirstChildOfClass("Humanoid")
					spHrp = char and ((spHum and spHum.RootPart) or char:FindFirstChild("HumanoidRootPart"))
				end
				if not spHrp or not spHum or spHum.Health <= 0 then return end
				if spHum.AutoRotate then spHum.AutoRotate = false end
				local vel = spHrp.AssemblyLinearVelocity
				spHrp.CFrame = spHrp.CFrame * CFrame.Angles(0, SPIN_SPEED * dt, 0)
				spHrp.AssemblyLinearVelocity = vel
			end))
		else
			if h then h.AutoRotate = true end
		end
	end

	local setSpinVis = makeMovementToggle("Spin", 0, function(on)
		csConfig.toggles.Spin = on
		csSaveConfig(true)
		setSpin(on)
		return true
	end)

	task.defer(function()
		if csConfig.toggles.Sneak == true and not _G_SneakState.isUnderground and _G_SneakState.toggleSneak then
			setSneakVis(true)
			_G_SneakState.toggleSneak()
		end
		if csConfig.toggles.Glitch == true then
			setGlitchVis(true)
			ToggleGlitch(true)
		end
		if csConfig.toggles.Spin == true then
			setSpinVis(true)
			setSpin(true)
		end
	end)

	movementRow.Activated:Connect(function()
		movementGui.Enabled = not movementGui.Enabled
		if movementGui.Enabled then
			csSetTabMinimized("Movement", "Movement", "run-24-filled", false)
		end
	end)
end

--// CFrame Speed glass slider card inside MovementGui (with 1.0x default lock)
do
	local cframeSpeed = math.clamp(tonumber(csConfig.toggles.CFrameSpeed) or 1.0, 0.2, 18.0)
	local CF_MIN, CF_MAX = 0.2, 18.0
	local CF_TRACK_H = 10
	local CF_THUMB = Vector2.new(30, 18)
	local CF_HELD = Vector2.new(36, 20)
	local CF_HOLD = TweenInfo.new(0.3, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
	local CF_MOVE = TweenInfo.new(0.14, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	local CF_JUMP = TweenInfo.new(0.3, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)

	local mTargetPanel = uiContainer:FindFirstChild("MovementGui") and uiContainer.MovementGui:FindFirstChild("MovementPanel")
	local mTargetBar = mTargetPanel and mTargetPanel:FindFirstChild("TopBar")
	if mTargetBar then
		task.defer(function()
			CreateSlideToClose(mTargetBar, function()
				if mTargetPanel and mTargetPanel.Parent then
					mTargetPanel.Parent.Enabled = false
					csSetTabMinimized("Movement", "Movement", "run-24-filled", true, function()
						if mTargetPanel and mTargetPanel.Parent then
							mTargetPanel.Parent.Enabled = true
						end
					end)
				end
			end, {
				Width = 32,
				Height = 14,
				Position = UDim2.new(1, -20, 0.5, 1),
				AnchorPoint = Vector2.new(1, 0.5),
				ZIndex = 42,
				TrackColor = NV_WHITE,
				TrackTransparency = 0.92,
				StrokeColor = NV_WHITE,
				StrokeTransparency = 0.86,
			})
		end)
	end
	local cfCard = Instance.new("Frame")
	cfCard.Name = "CFrameSpeedCard"
	cfCard.Size = UDim2.new(1, -28, 0, 42)
	cfCard.Position = UDim2.new(0, 14, 0, 192)
	cfCard.BackgroundColor3 = NV_WHITE
	cfCard.BackgroundTransparency = 0.955
	cfCard.BorderSizePixel = 0
	cfCard.ZIndex = 2
	cfCard.Parent = mTargetPanel
	Instance.new("UICorner", cfCard).CornerRadius = UDim.new(0, 14)

	local cfTrack = Instance.new("Frame")
	cfTrack.Name = "Track"
	cfTrack.AnchorPoint = Vector2.new(0, 0.5)
	cfTrack.Position = UDim2.new(0, 14, 0.5, 0)
	cfTrack.Size = UDim2.new(1, -28, 0, CF_TRACK_H)
	cfTrack.BackgroundColor3 = NV_WHITE
	cfTrack.BackgroundTransparency = 0.88
	cfTrack.BorderSizePixel = 0
	cfTrack.ZIndex = 3
	cfTrack.Parent = cfCard
	Instance.new("UICorner", cfTrack).CornerRadius = UDim.new(1, 0)

	local defR = (1.0 - CF_MIN) / (CF_MAX - CF_MIN)
	local cfTick = Instance.new("Frame")
	cfTick.Name = "DefaultTick"
	cfTick.AnchorPoint = Vector2.new(0.5, 0.5)
	cfTick.Position = UDim2.new(defR, CF_THUMB.X / 2 - defR * CF_THUMB.X, 0.5, 0)
	cfTick.Size = UDim2.new(0, 2, 1, 4)
	cfTick.BackgroundColor3 = NV_WHITE
	cfTick.BackgroundTransparency = 0.55
	cfTick.BorderSizePixel = 0
	cfTick.ZIndex = 4
	cfTick.Parent = cfTrack
	Instance.new("UICorner", cfTick).CornerRadius = UDim.new(1, 0)

	local cfFill = Instance.new("Frame")
	cfFill.Name = "Fill"
	cfFill.BackgroundColor3 = NV_WHITE
	cfFill.BorderSizePixel = 0
	cfFill.ZIndex = 4
	cfFill.Parent = cfTrack
	Instance.new("UICorner", cfFill).CornerRadius = UDim.new(1, 0)
	local cfGrad = Instance.new("UIGradient", cfFill)
	cfGrad.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.78),
		NumberSequenceKeypoint.new(1, 0),
	})

	local cfKnob = Instance.new("Frame")
	cfKnob.Name = "Thumb"
	cfKnob.AnchorPoint = Vector2.new(0.5, 0.5)
	cfKnob.Size = UDim2.fromOffset(CF_THUMB.X, CF_THUMB.Y)
	cfKnob.BackgroundColor3 = NV_WHITE
	cfKnob.BackgroundTransparency = 0
	cfKnob.BorderSizePixel = 0
	cfKnob.ZIndex = 5
	cfKnob.Parent = cfTrack
	Instance.new("UICorner", cfKnob).CornerRadius = UDim.new(1, 0)

	local cfRim = Instance.new("UIStroke", cfKnob)
	cfRim.Color = NV_WHITE
	cfRim.Thickness = 1
	cfRim.Transparency = 1
	cfRim.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

	local cfHit = Instance.new("TextButton")
	cfHit.Name = "Adjust"
	cfHit.Text = ""
	cfHit.BackgroundTransparency = 1
	cfHit.AutoButtonColor = false
	cfHit.AnchorPoint = Vector2.new(0.5, 0.5)
	cfHit.Position = UDim2.fromScale(0.5, 0.5)
	cfHit.Size = UDim2.new(1, CF_THUMB.X, 0, 32)
	cfHit.ZIndex = 6
	cfHit.Parent = cfTrack

	local cfHeartbeat = nil
	local function syncCFrameLoop()
		if cframeSpeed == 1.0 then
			if cfHeartbeat then
				cfHeartbeat:Disconnect()
				cfHeartbeat = nil
			end
			return
		end
		if not cfHeartbeat then
			local cfChar, cfHum, cfHrp = nil, nil, nil
			local stClimb = Enum.HumanoidStateType.Climbing
			local stSeat = Enum.HumanoidStateType.Seated
			local stPlat = Enum.HumanoidStateType.PlatformStanding
			cfHeartbeat = trackConn(RunService.Stepped:Connect(function(_, dt)
				local char = player.Character
				if char ~= cfChar or not cfHum or not cfHum.Parent or not cfHrp or not cfHrp.Parent then
					cfChar = char
					cfHum = char and char:FindFirstChildOfClass("Humanoid")
					cfHrp = char and ((cfHum and cfHum.RootPart) or char:FindFirstChild("HumanoidRootPart"))
				end
				if not cfHrp or not cfHum or cfHum.Health <= 0 or cfHum.Sit then return end
				local moveDir = cfHum.MoveDirection
				local mx, mz = moveDir.X, moveDir.Z
				local magSq = mx * mx + mz * mz
				if magSq <= 0.0001 then return end
				local st = cfHum:GetState()
				if st == stClimb or st == stSeat or st == stPlat then return end
				local invMag = 1 / math.sqrt(magSq)
				local baseWs = (cfHum.WalkSpeed > 0) and cfHum.WalkSpeed or 16
				local stepDist = baseWs * (cframeSpeed - 1.0) * dt
				local vel = cfHrp.AssemblyLinearVelocity
				cfHrp.CFrame = cfHrp.CFrame + Vector3.new(mx * invMag * stepDist, 0, mz * invMag * stepDist)
				cfHrp.AssemblyLinearVelocity = vel
			end))
		end
	end

	local heldCf, slidingCf, cfPointer = false, false, nil
	local function setCfHeld(on)
		local sz = on and CF_HELD or CF_THUMB
		TweenService:Create(cfKnob, CF_HOLD, { Size = UDim2.fromOffset(sz.X, sz.Y), BackgroundTransparency = on and 0.72 or 0 }):Play()
		TweenService:Create(cfRim, CF_HOLD, { Transparency = on and 0.3 or 1 }):Play()
	end

	local function renderCfSlider(info)
		local r = (cframeSpeed - CF_MIN) / (CF_MAX - CF_MIN)
		local hw = heldCf and CF_HELD.X or CF_THUMB.X
		local off = hw / 2 - r * hw
		local fillGoal = { Size = UDim2.new(r, off, 1, 0) }
		local thumbGoal = { Position = UDim2.new(r, off, 0.5, 0) }
		if info then
			TweenService:Create(cfFill, info, fillGoal):Play()
			TweenService:Create(cfKnob, info, thumbGoal):Play()
		else
			cfFill.Size = fillGoal.Size
			cfKnob.Position = thumbGoal.Position
		end
	end

	local wasLockedCf = true
	local function setCfSpeed(v, info)
		local snapped = math.clamp(math.floor(v * 10 + 0.5) / 10, CF_MIN, CF_MAX)
		if snapped == cframeSpeed then return end
		cframeSpeed = snapped
		renderCfSlider(info)
		if cframeSpeed == 1.0 and not wasLockedCf then
			wasLockedCf = true
			cfFill.BackgroundTransparency = 0.35
			TweenService:Create(cfFill, CF_HOLD, { BackgroundTransparency = 0 }):Play()
		elseif cframeSpeed ~= 1.0 then
			wasLockedCf = false
		end
		syncCFrameLoop()
		csConfig.toggles.CFrameSpeed = cframeSpeed
	end

	local function updateCfFromX(x, info)
		local w, hw = cfTrack.AbsoluteSize.X, cfKnob.AbsoluteSize.X
		if w <= hw then return end
		local r = math.clamp((x - cfTrack.AbsolutePosition.X - hw / 2) / (w - hw), 0, 1)
		local raw = CF_MIN + r * (CF_MAX - CF_MIN)
		if math.abs(raw - 1.0) <= 0.35 then
			raw = 1.0
		end
		setCfSpeed(raw, info or CF_MOVE)
	end

	local function stopCfDrag()
		if not slidingCf then return end
		slidingCf, cfPointer, heldCf = false, nil, false
		_G.CleanShell_SlidingCF = false
		setCfHeld(false)
		renderCfSlider(CF_HOLD)
		csSaveConfig()
	end

	cfHit.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			slidingCf, cfPointer, heldCf = true, input, true
			_G.CleanShell_SlidingCF = true
			setCfHeld(true)
			updateCfFromX(input.Position.X, CF_JUMP)
			renderCfSlider(CF_HOLD)
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if not slidingCf then return end
		if input == cfPointer or (cfPointer and cfPointer.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement) then
			updateCfFromX(input.Position.X)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input == cfPointer or (cfPointer and cfPointer.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseButton1) then
			stopCfDrag()
		end
	end)
	renderCfSlider(nil)
	syncCFrameLoop()
end

--// Dedicated Player GUI (search + clickable DisplayNames + zero-delay Headsit / Backpack / Kiss)
do
	--// Zero-delay Player Weld engine (ported from TungTung-main/src/jobs/helpers/player-weld/init.lua)
	local WS = workspace
	local LP = player
	local sethiddenproperty = sethiddenproperty or set_hidden_property or set_hidden_prop
	local WeldInstanceHandleNew = nil
	pcall(function()
		if InstanceHandle and type(InstanceHandle.new) == "function" then
			WeldInstanceHandleNew = InstanceHandle.new
		end
	end)

	local OriginalFPDH = WS.FallenPartsDestroyHeight
	if OriginalFPDH ~= OriginalFPDH then OriginalFPDH = -500 end

	local AnimateWasDisabled = false
	local CurrentWeld = nil
	local WeldIntent = { active = false, presetKey = nil, target = nil }
	local StopGeneration = 0
	local lastSafeCF = nil
	local WeldLocationCache = {}
	local WeldSweepCache = { pts = {}, builtAt = 0 }
	local AnimObjCache = {}

	local WELD_PRESETS = {
		facebang = {
			offset = CFrame.new(0, 2.5, -3.8) * CFrame.Angles(0, math.rad(180), 0),
			anim15 = 71544115611242,
			anim6 = 71544115611242,
			animFallbacks = { 85194549268064, 4555808220, 109168916859109 },
			osc = { distance = 2.9, period = 0.22 },
			refMode = "head",
		},
		headsit = {
			offset = CFrame.new(0, 2.85, 0),
			anim15 = 102488906664350,
			anim6 = 102488906664350,
			animFallbacks = { 2506281703, 2510238627, 507768375, 180426354 },
			refMode = "head",
		},
		backpack = {
			offset = CFrame.new(0, 0.65, 0.45) * CFrame.Angles(0, math.rad(180), 0),
			anim15 = 76929033611942,
			anim6 = 76929033611942,
			animFallbacks = { 2506281703, 2510238627, 507768375, 180426354 },
			refMode = "torso",
		},
		kiss = {
			offset = CFrame.new(0.45, 2.85, 0),
			anim15 = 136320110391690,
			anim6 = 136320110391690,
			animFallbacks = { 78356083553148, 81124524945738, 3576686446, 3019619673, 15849372443 },
			refMode = "head",
		},
	}

	-- Preload primary weld animations in background so they start immediately
	task.spawn(function()
		local cp = getService("ContentProvider")
		if not cp then return end
		local toPreload = {}
		for _, preset in pairs(WELD_PRESETS) do
			local anim = AnimObjCache[preset.anim15]
			if not anim then
				anim = Instance.new("Animation")
				anim.AnimationId = "rbxassetid://" .. tostring(preset.anim15)
				AnimObjCache[preset.anim15] = anim
			end
			table.insert(toPreload, anim)
		end
		pcall(cp.PreloadAsync, cp, toPreload)
	end)

	local function getCachedAnim(animId)
		local anim = AnimObjCache[animId]
		if not anim then
			anim = Instance.new("Animation")
			anim.AnimationId = "rbxassetid://" .. tostring(animId)
			AnimObjCache[animId] = anim
		end
		return anim
	end

	local function isR15(plr)
		local c = plr and plr.Character
		local h = c and c:FindFirstChildOfClass("Humanoid")
		return (h and h.RigType == Enum.HumanoidRigType.R15) or false
	end

	local function stopDefaultTracks(c)
		local hum = c and c:FindFirstChildOfClass("Humanoid")
		if not hum then return end
		local animator = hum:FindFirstChildOfClass("Animator")
		if animator then
			local ok, tracks = pcall(function() return animator:GetPlayingAnimationTracks() end)
			if ok and tracks then
				for _, t in ipairs(tracks) do
					pcall(function() t:Stop(0) end)
					pcall(function() t:Destroy() end)
				end
			end
		end
		local ok2, tracks2 = pcall(function() return hum:GetPlayingAnimationTracks() end)
		if ok2 and tracks2 then
			for _, t in ipairs(tracks2) do
				pcall(function() t:Stop(0) end)
				pcall(function() t:Destroy() end)
			end
		end
	end

	local function killAnimate(c)
		if not c then return end
		local animate = c:FindFirstChild("Animate")
		if animate and not animate.Disabled then
			animate.Disabled = true
			AnimateWasDisabled = true
		end
		stopDefaultTracks(c)
	end

	local function restoreAnimate(c)
		if not AnimateWasDisabled then return end
		if c then
			local animate = c:FindFirstChild("Animate")
			if animate then animate.Disabled = false end
		end
		AnimateWasDisabled = false
	end

	local function forcePhysicsState(hum)
		if not hum then return end
		pcall(function() hum:SetStateEnabled(Enum.HumanoidStateType.Physics, true) end)
		pcall(function() hum:ChangeState(Enum.HumanoidStateType.Physics) end)
	end

	local function tryPlayOnce(animator, animId, hum, priority)
		local anim = getCachedAnim(animId)
		local okLoad, track = pcall(function() return animator:LoadAnimation(anim) end)
		if (not okLoad or not track) and game.GetObjects then
			pcall(function()
				local objs = game:GetObjects("rbxassetid://" .. tostring(animId))
				for _, obj in ipairs(objs) do
					local found = obj:IsA("Animation") and obj or obj:FindFirstChildWhichIsA("Animation", true)
					if found and found.AnimationId ~= "" then
						anim.AnimationId = found.AnimationId
						okLoad, track = pcall(function() return animator:LoadAnimation(anim) end)
						break
					end
				end
			end)
		end
		if not okLoad or not track then return nil, nil, false end

		local pri = priority or Enum.AnimationPriority.Action4
		pcall(function() track.Priority = pri end)
		pcall(function() track.Looped = true end)
		pcall(function() track:AdjustSpeed(1) end)
		forcePhysicsState(hum)

		local okPlay = pcall(function() track:Play(0) end)
		if not okPlay then
			pcall(function() track:Stop(0) end)
			pcall(function() track:Destroy() end)
			return nil, nil, false
		end

		local started = tick()
		while tick() - started < 0.15 do
			local ip = false
			pcall(function() ip = track.IsPlaying end)
			if ip then return track, anim, true end
			task.wait(0.02)
		end

		if hum then
			local ok2, track2 = pcall(function() return hum:LoadAnimation(anim) end)
			if ok2 and track2 then
				pcall(function() track2.Priority = pri end)
				pcall(function() track2.Looped = true end)
				pcall(function() track2:Play(0) end)
				local s2 = tick()
				while tick() - s2 < 0.12 do
					local ip = false
					pcall(function() ip = track2.IsPlaying end)
					if ip then
						pcall(function() track:Stop(0) end)
						pcall(function() track:Destroy() end)
						return track2, anim, true
					end
					task.wait(0.02)
				end
				pcall(function() track2:Stop(0) end)
				pcall(function() track2:Destroy() end)
			end
		end

		pcall(function() track:Stop(0) end)
		pcall(function() track:Destroy() end)
		return nil, nil, false
	end

	local function loadPlayableAnim(animator, animId, fallbacks, hum, isCancelled)
		if not animator or not animId then return nil, nil end
		local cands = { animId }
		for _, f in ipairs(fallbacks or {}) do table.insert(cands, f) end
		for _, id in ipairs(cands) do
			if isCancelled and isCancelled() then return nil, nil end
			local track, anim, ok = tryPlayOnce(animator, id, hum, Enum.AnimationPriority.Action4)
			if ok then return track, anim end
		end
		return nil, nil
	end

	local function isValidAnyCF(cf)
		if not cf then return false end
		local p = cf.Position
		if p.X ~= p.X or p.Y ~= p.Y or p.Z ~= p.Z then return false end
		if p.Magnitude > 1e7 then return false end
		return true
	end

	local function isLocalOwnedWeldModel(m)
		if not m then return true end
		if LP and m == LP.Character then return true end
		local n = m.Name
		return n == "CocaReanimation" or n == "AngoorReanimation" or n == "CocoVanishGhost" or n == "ReanimationClone"
	end

	local function findTargetReanimRig(plr)
		if not plr or plr == LP then return nil end
		local tName = plr.Name
		local tDisp = plr.DisplayName or tName
		local names = {
			tName .. "_Reanim", tName .. "Reanim", tName .. "_Fake", tName .. "Clone",
			tName .. "Rig", tName .. "_Clone", tName .. " Dummy", tName .. "_Ghost",
			tDisp .. "_Fake", tDisp .. "_Clone",
		}
		for _, cn in ipairs(names) do
			local m = WS:FindFirstChild(cn) or (WS.CurrentCamera and WS.CurrentCamera:FindFirstChild(cn))
			if m and m:IsA("Model") and not isLocalOwnedWeldModel(m) then
				local ref = m:FindFirstChild("UpperTorso") or m:FindFirstChild("Torso") or m:FindFirstChild("Head") or m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart
				if ref and ref:IsA("BasePart") and isValidAnyCF(ref.CFrame) then
					return m
				end
			end
		end
		return nil
	end

	local function pickTargetRef(tchar, mode)
		if not tchar then return nil end
		local hrp = tchar:FindFirstChild("HumanoidRootPart")
		local upper = tchar:FindFirstChild("UpperTorso") or tchar:FindFirstChild("Torso")
		local lower = tchar:FindFirstChild("LowerTorso")
		local head = tchar:FindFirstChild("Head") or tchar:FindFirstChild("head", true)

		if mode == "head" and head and head:IsA("BasePart") and isValidAnyCF(head.CFrame) then
			return head
		end
		if hrp and hrp:IsA("BasePart") and isValidAnyCF(hrp.CFrame) then
			if upper and upper:IsA("BasePart") and isValidAnyCF(upper.CFrame) and (hrp.Position - upper.Position).Magnitude > 25 then
				return upper
			elseif head and head:IsA("BasePart") and isValidAnyCF(head.CFrame) and (hrp.Position - head.Position).Magnitude > 25 then
				return head
			end
			return hrp
		end
		local order = (mode == "head") and { head, upper, lower, tchar.PrimaryPart } or { upper, lower, head, tchar.PrimaryPart }
		for _, p in ipairs(order) do
			if p and p:IsA("BasePart") and p.Parent and isValidAnyCF(p.CFrame) then return p end
		end
		local hum = tchar:FindFirstChildOfClass("Humanoid")
		if hum and hum.SeatPart and hum.SeatPart:IsA("BasePart") and isValidAnyCF(hum.SeatPart.CFrame) then
			return hum.SeatPart
		end
		for _, d in ipairs(tchar:GetDescendants()) do
			if d:IsA("BasePart") and d.Parent and isValidAnyCF(d.CFrame) then return d end
		end
		return nil
	end

	local function findWeldTargetCharAndPart(plr, mode)
		if not plr or plr.Parent ~= Players then return nil, nil end
		local ch = plr.Character
		if ch and ch.Parent then
			local part = pickTargetRef(ch, mode)
			if part and part.Parent then
				local hum = ch:FindFirstChildOfClass("Humanoid")
				if hum and hum.Health <= 0 then
					local rig = findTargetReanimRig(plr)
					if rig then
						local rPart = pickTargetRef(rig, mode)
						if rPart and rPart.Parent then return rig, rPart end
					end
				end
				return ch, part
			end
		end
		local rig = findTargetReanimRig(plr)
		if rig and rig.Parent then
			local rPart = pickTargetRef(rig, mode)
			if rPart and rPart.Parent then return rig, rPart end
		end
		return ch, nil
	end

	local function setWeldLocCache(userId, cf, t, live)
		local entry = WeldLocationCache[userId]
		if entry then
			entry.cf = cf
			entry.t = t
			entry.live = live
		else
			WeldLocationCache[userId] = { cf = cf, t = t, live = live }
		end
	end

	local function getBestWeldTargetCF(plr, mode)
		if not plr or plr.Parent ~= Players then return nil, nil end
		local ch, part = findWeldTargetCharAndPart(plr, mode)
		if part and part.Parent and isValidAnyCF(part.CFrame) then
			setWeldLocCache(plr.UserId, part.CFrame, tick(), true)
			return part.CFrame, part
		end
		if ch and ch.Parent then
			local okP, pCF = pcall(function() return ch:GetPivot() end)
			if okP and isValidAnyCF(pCF) and pCF.Position.Magnitude > 0.5 then
				setWeldLocCache(plr.UserId, pCF, tick(), false)
				return pCF, nil
			end
		end
		local cached = WeldLocationCache[plr.UserId]
		if cached and isValidAnyCF(cached.cf) then return cached.cf, nil end
		return nil, nil
	end

	local function getWeldSweepPoints()
		local now = tick()
		if #WeldSweepCache.pts > 0 and (now - WeldSweepCache.builtAt) < 8 then
			return WeldSweepCache.pts
		end
		WeldSweepCache.builtAt = now
		local pts = {}
		for _, op in ipairs(Players:GetPlayers()) do
			if op ~= LP and op.Character then
				local pr = op.Character:FindFirstChild("HumanoidRootPart") or op.Character:FindFirstChildWhichIsA("BasePart")
				if pr and isValidAnyCF(pr.CFrame) then pts[#pts + 1] = pr.CFrame end
			end
		end
		WeldSweepCache.pts = pts
		return pts
	end

	do
		-- Spread cache refreshes across frames instead of scanning everyone at once.
		local batch, cursor, nextScan = {}, 1, 0
		trackConn(RunService.Heartbeat:Connect(function(dt)
			local now = os.clock()
			local interval = WeldIntent.active and 0.2 or 0.5
			if cursor > #batch then
				if now < nextScan then return end
				batch, cursor, nextScan = Players:GetPlayers(), 1, now + interval
			end
			local count = math.clamp(math.ceil(#batch * dt / interval), 1, 8)
			for i = cursor, math.min(#batch, cursor + count - 1) do
				local p = batch[i]
				if p ~= LP then pcall(getBestWeldTargetCF, p, "torso") end
			end
			cursor += count
		end))
	end

	local function breakWeldSeatsAndJoints(char, hum)
		if not char then return end
		hum = hum or char:FindFirstChildOfClass("Humanoid")
		pcall(function()
			if hum then
				local sp = hum.SeatPart
				if sp and sp:IsA("BasePart") then
					for _, ch in ipairs(sp:GetChildren()) do
						if ch:IsA("JointInstance") or ch:IsA("WeldConstraint") or ch.Name == "SeatWeld" then
							pcall(function() ch:Destroy() end)
						end
					end
				end
				if hum.Sit then hum.Sit = false end
			end
			for _, d in ipairs(char:GetDescendants()) do
				if d:IsA("SeatWeld") or d.Name == "SeatWeld" then
					pcall(function() d:Destroy() end)
				elseif d:IsA("BasePart") then
					local okJ, joints = pcall(function() return d:GetJoints() end)
					if okJ and joints then
						for _, j in ipairs(joints) do
							if j:IsA("JointInstance") or j:IsA("WeldConstraint") then
								local p0, p1 = j.Part0, j.Part1
								local m0 = p0 and p0:IsDescendantOf(char)
								local m1 = p1 and p1:IsDescendantOf(char)
								if (m0 and p1 and not m1) or (m1 and p0 and not m0) then
									pcall(function() j:Destroy() end)
								end
							end
						end
					end
				end
			end
		end)
	end

	local avOn, avCharAddedConn, avCharConns, avHealthConns = false, nil, {}, {}
	local function avForceAlive(h)
		if not h or not h.Parent then return end
		pcall(function()
			if h.MaxHealth <= 0 then h.MaxHealth = 100 end
			if h.Health < h.MaxHealth then h.Health = h.MaxHealth end
			if h.PlatformStand then h.PlatformStand = false end
			if h.Sit then h.Sit = false end
		end)
	end
	local function avHookHumanoid(h)
		if not h or not h.Parent then return end
		pcall(function() h:SetStateEnabled(Enum.HumanoidStateType.Dead, false) end)
		pcall(function() h:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false) end)
		pcall(function() h:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false) end)
		table.insert(avHealthConns, h.HealthChanged:Connect(function(hp)
			if avOn and hp < h.MaxHealth then task.defer(function() avForceAlive(h) end) end
		end))
		table.insert(avHealthConns, h.Died:Connect(function()
			if avOn then task.wait(0.02) avForceAlive(h) end
		end))
	end
	local function avUnhookChar()
		for _, c in ipairs(avCharConns) do pcall(function() c:Disconnect() end) end
		for _, c in ipairs(avHealthConns) do pcall(function() c:Disconnect() end) end
		avCharConns = {}
		avHealthConns = {}
	end
	local function avHookChar(c)
		if not c then return end
		avCharConns = {}
		avHealthConns = {}
		local hum = c:FindFirstChildOfClass("Humanoid")
		if hum then avHookHumanoid(hum) end
		table.insert(avCharConns, c.ChildAdded:Connect(function(ch)
			if ch:IsA("Humanoid") then avHookHumanoid(ch) end
		end))
	end
	local function avStart()
		if avOn then return end
		avOn = true
		pcall(function() WS.FallenPartsDestroyHeight = -math.huge end)
		avHookChar(LP.Character)
		avCharAddedConn = LP.CharacterAdded:Connect(function(c)
			if not avOn then return end
			task.wait(0.3)
			avUnhookChar()
			avHookChar(c)
			pcall(function() WS.FallenPartsDestroyHeight = -math.huge end)
		end)
	end
	local function avStop()
		if not avOn then return end
		avOn = false
		if avCharAddedConn then avCharAddedConn:Disconnect() avCharAddedConn = nil end
		avUnhookChar()
	end

	local function createZeroDelayWeld(targetPart, offset, animId, animFallbacks, targetPlayer, refMode, osc)
		local character = LP.Character
		if not character then return nil end
		local root = character:FindFirstChild("HumanoidRootPart") or character:FindFirstChildWhichIsA("BasePart")
		local humanoid = character:FindFirstChildWhichIsA("Humanoid")
		if not root or not humanoid then return nil end

		pcall(function() WS.FallenPartsDestroyHeight = -math.huge end)
		pcall(function() humanoid.PlatformStand = true end)
		pcall(function() humanoid.AutoRotate = false end)
		breakWeldSeatsAndJoints(character, humanoid)
		forcePhysicsState(humanoid)
		killAnimate(character)

		local cachedParts = {}
		for _, v in ipairs(character:GetDescendants()) do
			if v:IsA("BasePart") then
				cachedParts[#cachedParts + 1] = v
				v.CanCollide = false
				v.CanTouch = false
				v.CanQuery = false
				v.Massless = true
				v.Anchored = false
			end
		end

		local weld = { destroyed = false, targetPlayer = targetPlayer, lastLockCF = nil }
		local hbConn, stepConn, descConn = nil, nil, nil
		local animTrack = nil
		local animLoading = false
		local animAttempts = 0
		local clock = 0
		local lastStreamReq = 0
		local sweepIdx = 0
		local lastSweepHop = 0
		local TWO_PI = math.pi * 2
		local ZERO_VEC = Vector3.zero
		local activeTargetPart = targetPart
		local cachedTargetChar = targetPlayer and targetPlayer.Character or nil
		local cachedTargetHum = cachedTargetChar and cachedTargetChar:FindFirstChildOfClass("Humanoid") or nil
		local cachedAnimate = character:FindFirstChild("Animate")
		local lastRepFocus, lastRepRoot, lastRepRef = nil, nil, nil
		local lastFpdhCheck = 0
		local renderTagPre = "CS_OmniWeldPre_" .. tostring(math.random(100000, 999999))
		local renderTagPost = "CS_OmniWeldPost_" .. tostring(math.random(100000, 999999))

		local function ensureFpdh()
			if WS.FallenPartsDestroyHeight ~= -math.huge then
				WS.FallenPartsDestroyHeight = -math.huge
			end
		end

		local function ensureAnimAsync(force)
			if not animId or weld.destroyed or animLoading then return end
			if animTrack and not force then
				local ip = false
				pcall(function() ip = animTrack.IsPlaying end)
				if ip then return end
			end
			animAttempts = animAttempts + 1
			if not force and animAttempts % 12 ~= 0 and animTrack then return end

			animLoading = true
			task.spawn(function()
				if weld.destroyed then animLoading = false return end
				local animator = character:FindFirstChildWhichIsA("Animator", true)
				if not animator and humanoid then
					animator = Instance.new("Animator")
					animator.Parent = humanoid
				end
				if not animator then animLoading = false return end

				local track = loadPlayableAnim(animator, animId, animFallbacks, humanoid, function() return weld.destroyed end)
				if weld.destroyed then
					if track then
						pcall(track.Stop, track, 0)
						pcall(track.Destroy, track)
					end
					animLoading = false
					return
				end
				if track then
					if animTrack and animTrack ~= track then
						pcall(animTrack.Stop, animTrack, 0)
						pcall(animTrack.Destroy, animTrack)
					end
					animTrack = track
				end
				animLoading = false
			end)
		end

		local function applyLockCFrame(destCF, tPart, matchVel)
			if not destCF or not isValidAnyCF(destCF) then return end
			weld.lastLockCF = destCF
			if root.Anchored then root.Anchored = false end
			root.CFrame = destCF
			local jitterY = math.sin(clock * 24) * 0.02
			if matchVel and tPart and tPart.Parent then
				local tv = tPart.AssemblyLinearVelocity
				if tv.Magnitude < 300 then
					root.AssemblyLinearVelocity = Vector3.new(tv.X * 0.75, tv.Y * 0.75 + jitterY, tv.Z * 0.75)
				else
					root.AssemblyLinearVelocity = Vector3.new(0, jitterY, 0)
				end
			else
				root.AssemblyLinearVelocity = Vector3.new(0, jitterY, 0)
			end
			root.AssemblyAngularVelocity = ZERO_VEC
			if tPart and tPart.Parent then
				if tPart ~= lastRepFocus then
					lastRepFocus = tPart
					LP.ReplicationFocus = tPart
				end
				if sethiddenproperty then
					if tPart ~= lastRepRoot then
						lastRepRoot = tPart
						pcall(sethiddenproperty, root, "PhysicsRepRootPart", tPart)
						if WeldInstanceHandleNew then
							local okH, h = pcall(WeldInstanceHandleNew, tPart)
							lastRepRef = okH and h or nil
							if lastRepRef then
								pcall(sethiddenproperty, root, "PhysicsRepRootRef", lastRepRef)
							end
						end
					end
					pcall(sethiddenproperty, root, "NetworkIsSleeping", false)
				end
			end
		end

		local function resolveAndStep(dt)
			if weld.destroyed then return end
			if not character or not character.Parent or character ~= LP.Character then
				if weld.Destroy then weld:Destroy() end
				return
			end
			if dt then clock = clock + dt end
			local nowClk = os.clock()
			if nowClk - lastFpdhCheck > 0.25 then
				lastFpdhCheck = nowClk
				pcall(ensureFpdh)
			end

			local livePart = nil
			if targetPlayer and targetPlayer.Parent == Players then
				local tChar = targetPlayer.Character
				if tChar == cachedTargetChar and activeTargetPart and activeTargetPart.Parent and activeTargetPart:IsDescendantOf(tChar) and (not cachedTargetHum or not cachedTargetHum.Parent or cachedTargetHum.Health > 0) then
					local cf = activeTargetPart.CFrame
					if isValidAnyCF(cf) then
						livePart = activeTargetPart
						setWeldLocCache(targetPlayer.UserId, cf, tick(), true)
					end
				end
				if not livePart then
					local ch, p = findWeldTargetCharAndPart(targetPlayer, refMode or "torso")
					cachedTargetChar = ch
					cachedTargetHum = ch and ch:FindFirstChildOfClass("Humanoid") or nil
					if p and p.Parent and isValidAnyCF(p.CFrame) then
						livePart = p
						activeTargetPart = p
						setWeldLocCache(targetPlayer.UserId, p.CFrame, tick(), true)
					end
				end
			elseif activeTargetPart and activeTargetPart.Parent and isValidAnyCF(activeTargetPart.CFrame) then
				livePart = activeTargetPart
			end

			local locOff = offset
			if osc and osc.period and osc.period > 0 then
				local phase = (math.sin(clock * TWO_PI / osc.period) + 1) * 0.5
				locOff = offset * CFrame.new(0, 0, -osc.distance * phase)
			end

			if livePart then
				applyLockCFrame(livePart.CFrame * locOff, livePart, true)
				return
			end

			if targetPlayer and targetPlayer.Parent == Players then
				local now = tick()
				local knownCF = getBestWeldTargetCF(targetPlayer, refMode or "torso")
				if knownCF and isValidAnyCF(knownCF) then
					if now - lastStreamReq > 0.25 then
						lastStreamReq = now
						task.spawn(function()
							pcall(LP.RequestStreamAroundAsync, LP, knownCF.Position, 1.5)
						end)
					end
					applyLockCFrame(knownCF * locOff, nil, false)
				else
					if now - lastSweepHop > 0.12 then
						lastSweepHop = now
						local pts = getWeldSweepPoints()
						if #pts > 0 then
							sweepIdx = (sweepIdx % #pts) + 1
							local hopCF = pts[sweepIdx] + Vector3.new(0, 4, 0)
							task.spawn(function()
								pcall(LP.RequestStreamAroundAsync, LP, hopCF.Position, 1.0)
							end)
							applyLockCFrame(hopCF, nil, false)
						elseif weld.lastLockCF then
							applyLockCFrame(weld.lastLockCF, nil, false)
						end
					elseif weld.lastLockCF then
						applyLockCFrame(weld.lastLockCF, nil, false)
					end
				end
			elseif weld.lastLockCF then
				applyLockCFrame(weld.lastLockCF, nil, false)
			end
		end

		descConn = character.DescendantAdded:Connect(function(v)
			if weld.destroyed then return end
			if v:IsA("BasePart") then
				cachedParts[#cachedParts + 1] = v
				v.CanCollide = false
				v.CanTouch = false
				v.CanQuery = false
				v.Massless = true
				v.Anchored = false
			elseif v.Name == "Animate" and v.Parent == character then
				cachedAnimate = v
			elseif v:IsA("SeatWeld") or v.Name == "SeatWeld" then
				pcall(v.Destroy, v)
			end
		end)

		-- Instant frame-0 lock + render bindings BEFORE loading animation
		resolveAndStep(0)
		pcall(function()
			RunService:BindToRenderStep(renderTagPre, Enum.RenderPriority.Camera.Value - 1, function()
				resolveAndStep(nil)
			end)
			RunService:BindToRenderStep(renderTagPost, Enum.RenderPriority.Character.Value + 1, function()
				resolveAndStep(nil)
			end)
		end)

		stepConn = RunService.Stepped:Connect(function()
			if weld.destroyed then return end
			for i = 1, #cachedParts do
				local p = cachedParts[i]
				if p and p.Parent then
					if p.CanCollide then p.CanCollide = false end
					if p.CanTouch then p.CanTouch = false end
					if p.CanQuery then p.CanQuery = false end
					if not p.Massless then p.Massless = true end
					if p.Anchored then p.Anchored = false end
				end
			end
			if humanoid and humanoid.Sit then
				humanoid.Sit = false
			end
			if weld.lastLockCF and root and root.Parent then
				root.CFrame = weld.lastLockCF
			end
		end)

		hbConn = RunService.Heartbeat:Connect(function(dt)
			if weld.destroyed then return end
			if not character or not character.Parent or character ~= LP.Character then
				if weld.Destroy then weld:Destroy() end
				return
			end
			if cachedAnimate and cachedAnimate.Parent and not cachedAnimate.Disabled then
				cachedAnimate.Disabled = true
				AnimateWasDisabled = true
			end
			resolveAndStep(dt)
			ensureAnimAsync(false)
			if not humanoid.PlatformStand then
				humanoid.PlatformStand = true
			end
		end)

		-- Non-blocking animation load (weld is already active on frame 0!)
		ensureAnimAsync(true)

		function weld:Destroy()
			if self.destroyed then return end
			self.destroyed = true
			pcall(function() RunService:UnbindFromRenderStep(renderTagPre) end)
			pcall(function() RunService:UnbindFromRenderStep(renderTagPost) end)
			if hbConn then pcall(function() hbConn:Disconnect() end) hbConn = nil end
			if stepConn then pcall(function() stepConn:Disconnect() end) stepConn = nil end
			if descConn then pcall(function() descConn:Disconnect() end) descConn = nil end
			if animTrack then
				pcall(function() animTrack:Stop(0.15) end)
				pcall(function() animTrack:Destroy() end)
				animTrack = nil
			end
			pcall(function() LP.ReplicationFocus = nil end)
			if root and root.Parent then
				if sethiddenproperty then
					pcall(function() sethiddenproperty(root, "PhysicsRepRootPart", nil) end)
					pcall(function() sethiddenproperty(root, "PhysicsRepRootRef", nil) end)
				end
				root.Anchored = false
				root.AssemblyLinearVelocity = Vector3.zero
				root.AssemblyAngularVelocity = Vector3.zero
			end
			local c = LP.Character
			if c then
				for _, p in ipairs(c:GetDescendants()) do
					if p:IsA("BasePart") then
						p.Massless = false
						p.CanTouch = true
						p.CanQuery = true
						if p.Name == "HumanoidRootPart" or p.Name == "Torso" or p.Name == "UpperTorso" or p.Name == "LowerTorso" or p.Name == "Head" then
							p.CanCollide = true
						end
					end
				end
				local h = c:FindFirstChildOfClass("Humanoid")
				if h then
					pcall(function() h.PlatformStand = false end)
					pcall(function() h.Sit = false end)
					pcall(function() h.AutoRotate = true end)
				end
			end
			restoreAnimate(c or LP.Character)
		end

		return weld
	end

	local function unweld()
		if CurrentWeld then
			pcall(function() CurrentWeld:Destroy() end)
			CurrentWeld = nil
		end
		if AnimateWasDisabled and LP.Character then
			pcall(function() restoreAnimate(LP.Character) end)
		end
		local r = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
		if r and r.Position.Y < -250 then
			local base = WS:FindFirstChild("Baseplate")
			local sp = WS:FindFirstChildWhichIsA("SpawnLocation", true)
			local safe = lastSafeCF
				or (base and CFrame.new(base.Position + Vector3.new(0, 6, 0)))
				or (sp and (sp.CFrame + Vector3.new(0, 4, 0)))
				or CFrame.new(0, 35, 0)
			r.CFrame = safe
			r.AssemblyLinearVelocity = Vector3.zero
			r.AssemblyAngularVelocity = Vector3.zero
		end
		pcall(function() WS.FallenPartsDestroyHeight = OriginalFPDH end)
	end

	local updateActionBarVisuals = nil

	local function stopPlayerWeld()
		StopGeneration = StopGeneration + 1
		WeldIntent.active = false
		WeldIntent.presetKey = nil
		WeldIntent.target = nil
		unweld()
		avStop()
		pcall(function() WS.FallenPartsDestroyHeight = OriginalFPDH end)
		local h = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
		if h then
			if h.PlatformStand then h.PlatformStand = false end
			if h.Sit then h.Sit = false end
			pcall(function() h:ChangeState(Enum.HumanoidStateType.Running) end)
		end
		if updateActionBarVisuals then updateActionBarVisuals() end
	end

	local function togglePlayerWeld(mode, targetPlr)
		if WeldIntent.active and WeldIntent.presetKey == mode and WeldIntent.target == targetPlr then
			stopPlayerWeld()
			return
		end
		stopPlayerWeld()
		if not targetPlr or targetPlr.Parent ~= Players or targetPlr == LP then
			return
		end
		local preset = WELD_PRESETS[mode]
		if not preset then return end

		local myRoot = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
		if myRoot then lastSafeCF = myRoot.CFrame end

		local animId = isR15(LP) and preset.anim15 or preset.anim6
		local _, tRoot = findWeldTargetCharAndPart(targetPlr, preset.refMode or "torso")

		WeldIntent.active = true
		WeldIntent.presetKey = mode
		WeldIntent.target = targetPlr
		avStart()

		-- Synchronous creation for TRUE ZERO DELAY
		CurrentWeld = createZeroDelayWeld(tRoot, preset.offset, animId, preset.animFallbacks, targetPlr, preset.refMode or "torso", preset.osc)
		if updateActionBarVisuals then updateActionBarVisuals() end
	end

	--// Player Panel UI
	local playerPanelGui = Instance.new("ScreenGui")
	playerPanelGui.Name = "PlayerPanelGui"
	playerPanelGui.ResetOnSpawn = false
	playerPanelGui.DisplayOrder = 55
	playerPanelGui.IgnoreGuiInset = true
	playerPanelGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	playerPanelGui.Enabled = false
	csProtectGui(playerPanelGui)

	local pPanel = Instance.new("Frame")
	pPanel.Name = "PlayerPanel"
	pPanel.AnchorPoint = Vector2.new(0.5, 0.5)
	pPanel.Position = UDim2.fromScale(0.5, 0.5)
	pPanel.Size = UDim2.fromOffset(280, 360)
	pPanel.BackgroundColor3 = NV_WHITE
	pPanel.BackgroundTransparency = 0
	pPanel.BorderSizePixel = 0
	pPanel.ClipsDescendants = true
	pPanel.Parent = playerPanelGui

	local pScale = csAttachResponsiveScale(pPanel, 280, 360, playerPanelGui)
	csAttachResizable(pPanel, 280, 360, pScale, { mode = "scale", saveKey = "Player" })
	Instance.new("UICorner", pPanel).CornerRadius = UDim.new(0, 28)

	local pGrad = Instance.new("UIGradient", pPanel)
	pGrad.Rotation = 90
	pGrad.Color = ColorSequence.new(Color3.fromRGB(8, 8, 9), Color3.fromRGB(26, 26, 28))
	pGrad.Transparency = NumberSequence.new(0.08)

	local pEdge = Instance.new("UIStroke", pPanel)
	pEdge.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	pEdge.Color = NV_WHITE
	pEdge.Thickness = 1
	pEdge.Transparency = 0
	pcall(function() pEdge.BorderStrokePosition = Enum.BorderStrokePosition.Inner end)
	local pRim = Instance.new("UIGradient", pEdge)
	pRim.Rotation = 90
	pRim.Color = ColorSequence.new(NV_WHITE)
	pRim.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.84),
		NumberSequenceKeypoint.new(0.5, 0.92),
		NumberSequenceKeypoint.new(1, 0.78),
	})

	local pBar = Instance.new("Frame")
	pBar.Name = "TopBar"
	pBar.Size = UDim2.new(1, 0, 0, 40)
	pBar.BackgroundTransparency = 1
	pBar.ZIndex = 3
	pBar.Parent = pPanel

	do
		local dragging, dragStart, startPos = false, Vector2.zero, pPanel.Position
		pBar.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				if _G.SYNK_IsSlidingToClose then return end
				dragging = true
				dragStart = input.Position
				startPos = pPanel.Position
				local endConn
				endConn = input.Changed:Connect(function()
					if input.UserInputState == Enum.UserInputState.End then
						dragging = false
						if endConn then endConn:Disconnect() end
					end
				end)
			end
		end)
		trackConn(UserInputService.InputChanged:Connect(function(input)
			if not dragging or _G.SYNK_IsSlidingToClose then return end
			if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
				local delta = input.Position - dragStart
				if delta.Magnitude >= 4 then
					pPanel.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
				end
			end
		end))
	end

	task.defer(function()
		CreateSlideToClose(pBar, function()
			if playerPanelGui and playerPanelGui.Parent then
				playerPanelGui.Enabled = false
				csSetTabMinimized("Player", "Player", "person-walking-24-filled", true, function()
					if playerPanelGui and playerPanelGui.Parent then
						playerPanelGui.Enabled = true
					end
				end)
			end
		end, {
			Width = 32,
			Height = 14,
			Position = UDim2.new(1, -20, 0.5, 1),
			AnchorPoint = Vector2.new(1, 0.5),
			ZIndex = 42,
			TrackColor = NV_WHITE,
			TrackTransparency = 0.92,
			StrokeColor = NV_WHITE,
			StrokeTransparency = 0.86,
		})
	end)

	-- Search bar pill (matches UGCEmotesGui style)
	local pSearchPill = Instance.new("Frame")
	pSearchPill.Name = "SearchPill"
	pSearchPill.Size = UDim2.new(1, -28, 0, 34)
	pSearchPill.Position = UDim2.new(0, 14, 0, 40)
	pSearchPill.BackgroundColor3 = NV_WHITE
	pSearchPill.BackgroundTransparency = 0.93
	pSearchPill.BorderSizePixel = 0
	pSearchPill.ZIndex = 3
	pSearchPill.Parent = pPanel
	Instance.new("UICorner", pSearchPill).CornerRadius = UDim.new(1, 0)

	local pSearchIcon = Instance.new("ImageLabel")
	pSearchIcon.Size = UDim2.fromOffset(14, 14)
	pSearchIcon.Position = UDim2.new(0, 12, 0.5, 0)
	pSearchIcon.AnchorPoint = Vector2.new(0, 0.5)
	pSearchIcon.BackgroundTransparency = 1
	pSearchIcon.ImageColor3 = Color3.fromRGB(165, 165, 175)
	pSearchIcon.ScaleType = Enum.ScaleType.Fit
	pSearchIcon.ZIndex = 4
	pSearchIcon.Parent = pSearchPill
	local sSpr = _G.CleanShell_MoltoSprites and _G.CleanShell_MoltoSprites["search-24-filled"]
	if sSpr then csApplyMoltoSprite(pSearchIcon, sSpr) end

	local pSearchBox = Instance.new("TextBox")
	pSearchBox.Name = "SearchBox"
	pSearchBox.Size = UDim2.new(1, -38, 1, 0)
	pSearchBox.Position = UDim2.new(0, 32, 0, 0)
	pSearchBox.BackgroundTransparency = 1
	pSearchBox.PlaceholderText = "Search player"
	pSearchBox.PlaceholderColor3 = Color3.fromRGB(145, 145, 155)
	pSearchBox.Font = Enum.Font.GothamMedium
	pSearchBox.TextSize = 12
	pSearchBox.TextColor3 = TEXT_MAIN
	pSearchBox.TextXAlignment = Enum.TextXAlignment.Left
	pSearchBox.ClearTextOnFocus = false
	pSearchBox.Text = ""
	pSearchBox.ZIndex = 4
	pSearchBox.Parent = pSearchPill

	local pListCard = Instance.new("Frame")
	pListCard.Name = "PlayerListCard"
	pListCard.Size = UDim2.new(1, -28, 1, -96)
	pListCard.Position = UDim2.new(0, 14, 0, 82)
	pListCard.BackgroundColor3 = NV_WHITE
	pListCard.BackgroundTransparency = 0.955
	pListCard.BorderSizePixel = 0
	pListCard.ZIndex = 2
	pListCard.Parent = pPanel
	Instance.new("UICorner", pListCard).CornerRadius = UDim.new(0, 14)

	local pScroll = Instance.new("ScrollingFrame")
	pScroll.Name = "PlayerList"
	pScroll.Size = UDim2.new(1, 0, 1, 0)
	pScroll.BackgroundTransparency = 1
	pScroll.BorderSizePixel = 0
	pScroll.ScrollBarThickness = 3
	pScroll.ScrollBarImageColor3 = NV_WHITE
	pScroll.ScrollBarImageTransparency = 0.72
	pScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
	pScroll.AutomaticCanvasSize = Enum.AutomaticSize.None
	pScroll.ClipsDescendants = true
	pScroll.Active = true
	pScroll.ScrollingDirection = Enum.ScrollingDirection.Y
	pScroll.ZIndex = 3
	pScroll.Parent = pListCard

	local pPad = Instance.new("UIPadding", pScroll)
	pPad.PaddingTop = UDim.new(0, 6)
	pPad.PaddingBottom = UDim.new(0, 6)
	pPad.PaddingLeft = UDim.new(0, 6)
	pPad.PaddingRight = UDim.new(0, 6)

	local pLayout = Instance.new("UIListLayout", pScroll)
	pLayout.FillDirection = Enum.FillDirection.Vertical
	pLayout.SortOrder = Enum.SortOrder.LayoutOrder
	pLayout.Padding = UDim.new(0, 4)

	-- Bottom 4-icon action bar (shown when another player is selected)
	local pActionBar = Instance.new("Frame")
	pActionBar.Name = "ActionBar"
	pActionBar.Size = UDim2.new(1, -28, 0, 48)
	pActionBar.AnchorPoint = Vector2.new(0, 1)
	pActionBar.Position = UDim2.new(0, 14, 1, -14)
	pActionBar.BackgroundColor3 = NV_WHITE
	pActionBar.BackgroundTransparency = 0.955
	pActionBar.BorderSizePixel = 0
	pActionBar.Visible = false
	pActionBar.ZIndex = 8
	pActionBar.Parent = pPanel
	Instance.new("UICorner", pActionBar).CornerRadius = UDim.new(0, 14)

	local pActionLayout = Instance.new("UIListLayout", pActionBar)
	pActionLayout.FillDirection = Enum.FillDirection.Horizontal
	pActionLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	pActionLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	pActionLayout.SortOrder = Enum.SortOrder.LayoutOrder
	pActionLayout.Padding = UDim.new(0, 6)

	local selectedPlayer = nil
	_G.CleanShell_SelectedPlayer = nil
	local playerButtons = {}
	local displayNameConns = {}
	local actionButtons = {}

	local ACTION_DEFS = {
		{ mode = "facebang", icon = "fire-24-filled"     },
		{ mode = "headsit",  icon = "couch-24-filled"    },
		{ mode = "backpack", icon = "backpack-24-filled" },
		{ mode = "kiss",     icon = "heart-24-filled"    },
	}

	updateActionBarVisuals = function()
		local showBar = (selectedPlayer ~= nil and selectedPlayer ~= LP and selectedPlayer.Parent == Players)
		pActionBar.Visible = showBar
		pListCard.Size = showBar and UDim2.new(1, -28, 1, -152) or UDim2.new(1, -28, 1, -96)
		for mode, ab in pairs(actionButtons) do
			local isActive = (WeldIntent.active and WeldIntent.presetKey == mode and WeldIntent.target == selectedPlayer)
			ab.button.BackgroundColor3 = NV_WHITE
			ab.button.BackgroundTransparency = isActive and 0 or 0.94
			ab.button.TextColor3 = isActive and NV_INK or NV_WHITE
			ab.icon.ImageColor3 = isActive and NV_INK or Color3.fromRGB(215, 215, 222)
		end
	end

	for i, def in ipairs(ACTION_DEFS) do
		local abtn = Instance.new("TextButton")
		abtn.Name = "Action_" .. def.mode
		abtn.Size = UDim2.new(0, 50, 0, 40)
		abtn.BackgroundColor3 = NV_WHITE
		abtn.BackgroundTransparency = 0.94
		abtn.BorderSizePixel = 0
		abtn.AutoButtonColor = false
		abtn.Text = ""
		abtn.LayoutOrder = i
		abtn.ZIndex = 9
		abtn.Parent = pActionBar
		Instance.new("UICorner", abtn).CornerRadius = UDim.new(0, 10)

		local ico = Instance.new("ImageLabel")
		ico.Size = UDim2.fromOffset(22, 22)
		ico.AnchorPoint = Vector2.new(0.5, 0.5)
		ico.Position = UDim2.fromScale(0.5, 0.5)
		ico.BackgroundTransparency = 1
		ico.ImageColor3 = Color3.fromRGB(215, 215, 222)
		ico.ScaleType = Enum.ScaleType.Fit
		ico.ZIndex = 10
		ico.Parent = abtn

		local spr = _G.CleanShell_MoltoSprites and _G.CleanShell_MoltoSprites[def.icon]
		if spr then
			csApplyMoltoSprite(ico, spr)
		end
		-- Keep controls readable even when an asset is unavailable.
		abtn.TextSize = 12
		abtn.Font = Enum.Font.GothamBold
		abtn.TextColor3 = NV_WHITE
		local caption = ({"Fire", "Sit", "Pack", "Kiss"})[i]
		local function syncIcon()
			local ready = ico.Image ~= "" and ico.IsLoaded
			ico.Visible = ready
			abtn.Text = ready and "" or caption
		end
		ico:GetPropertyChangedSignal("IsLoaded"):Connect(syncIcon)
		syncIcon()
		abtn.Activated:Connect(function()
			if selectedPlayer and selectedPlayer ~= LP then
				togglePlayerWeld(def.mode, selectedPlayer)
			end
		end)

		actionButtons[def.mode] = { button = abtn, icon = ico, iconKey = def.icon }
	end

	local function applySearchFilter()
		local q = string.lower(pSearchBox.Text or "")
		local count = 0
		for _, entry in pairs(playerButtons) do
			local visible = q == "" or string.find(entry.dn, q, 1, true) ~= nil or string.find(entry.un, q, 1, true) ~= nil
			entry.button.Visible = visible
			if visible then count += 1 end
		end
		-- Logical offsets remain stable when UIScale changes.
		pScroll.CanvasSize = UDim2.fromOffset(0, math.max(0, count * 42 - 4) + 12)
	end

	pSearchBox:GetPropertyChangedSignal("Text"):Connect(applySearchFilter)

	local highlighted
	local function updateSelectionVisuals()
		local entry = playerButtons[selectedPlayer]
		if highlighted and highlighted ~= entry then
			highlighted.button.BackgroundTransparency = 1
			highlighted.stroke.Transparency = 1
		end
		highlighted = entry
		if entry then
			entry.button.BackgroundTransparency = 0.84
			entry.stroke.Transparency = 0.72
		end
		updateActionBarVisuals()
	end

	local function resortPlayers()
		local list = {}
		for plr in pairs(playerButtons) do
			table.insert(list, plr)
		end
		table.sort(list, function(a, b)
			local da = playerButtons[a].dn
			local db = playerButtons[b].dn
			if da ~= db then return da < db end
			return playerButtons[a].un < playerButtons[b].un
		end)
		for i, plr in ipairs(list) do
			local entry = playerButtons[plr]
			if entry and entry.button then
				entry.button.LayoutOrder = i
			end
		end
	end

	local function addPlayerEntry(plr, batching)
		if not plr or playerButtons[plr] then return end

		local btn = Instance.new("TextButton")
		btn.Name = "Plr_" .. tostring(plr.UserId)
		btn.Size = UDim2.new(1, 0, 0, 38)
		btn.BackgroundColor3 = NV_WHITE
		btn.BackgroundTransparency = 1
		btn.BorderSizePixel = 0
		btn.AutoButtonColor = false
		btn.Text = ""
		btn.ZIndex = 4
		btn.Parent = pScroll
		Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 10)

		local stroke = Instance.new("UIStroke", btn)
		stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		stroke.Color = NV_WHITE
		stroke.Thickness = 1
		stroke.Transparency = 1

		local lbl = Instance.new("TextLabel")
		lbl.Name = "DisplayName"
		lbl.Size = UDim2.new(1, -24, 1, 0)
		lbl.Position = UDim2.new(0, 12, 0, 0)
		lbl.BackgroundTransparency = 1
		lbl.Font = Enum.Font.GothamBold
		lbl.TextSize = 13
		lbl.TextColor3 = TEXT_MAIN
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.TextTruncate = Enum.TextTruncate.AtEnd
		lbl.Text = plr.DisplayName
		lbl.ZIndex = 5
		lbl.Parent = btn

		btn.Activated:Connect(function()
			if selectedPlayer == plr then
				selectedPlayer = nil
				if WeldIntent.active then
					stopPlayerWeld()
				end
			else
				selectedPlayer = plr
			end
			_G.CleanShell_SelectedPlayer = selectedPlayer
			updateSelectionVisuals()
		end)

		playerButtons[plr] = { button = btn, stroke = stroke, label = lbl, dn = plr.DisplayName:lower(), un = plr.Name:lower() }
		displayNameConns[plr] = plr:GetPropertyChangedSignal("DisplayName"):Connect(function()
			if playerButtons[plr] and playerButtons[plr].label then
				playerButtons[plr].label.Text = plr.DisplayName
				playerButtons[plr].dn = plr.DisplayName:lower()
				resortPlayers()
				applySearchFilter()
			end
		end)

		if not batching then
			resortPlayers()
			applySearchFilter()
		end
	end

	local function removePlayerEntry(plr)
		if WeldIntent.active and WeldIntent.target == plr then
			stopPlayerWeld()
		end
		if displayNameConns[plr] then
			pcall(function() displayNameConns[plr]:Disconnect() end)
			displayNameConns[plr] = nil
		end
		local entry = playerButtons[plr]
		if entry then
			if entry.button then entry.button:Destroy() end
			playerButtons[plr] = nil
		end
		WeldLocationCache[plr.UserId] = nil
		applySearchFilter()
		if selectedPlayer == plr then
			highlighted = nil
			selectedPlayer = nil
			_G.CleanShell_SelectedPlayer = nil
			updateSelectionVisuals()
		end
	end

	table.insert(_csCleanup, function()
		stopPlayerWeld()
		for plr, conn in pairs(displayNameConns) do
			pcall(function() conn:Disconnect() end)
			displayNameConns[plr] = nil
		end
		for id, anim in pairs(AnimObjCache) do
			pcall(function() anim:Destroy() end)
			AnimObjCache[id] = nil
		end
		_G.CleanShell_SelectedPlayer = nil
	end)

	for _, plr in ipairs(Players:GetPlayers()) do
		addPlayerEntry(plr, true)
	end
	resortPlayers()
	applySearchFilter()
	trackConn(Players.PlayerAdded:Connect(addPlayerEntry))
	trackConn(Players.PlayerRemoving:Connect(removePlayerEntry))

	playerRow.Activated:Connect(function()
		playerPanelGui.Enabled = not playerPanelGui.Enabled
		if playerPanelGui.Enabled then
			csSetTabMinimized("Player", "Player", "person-walking-24-filled", false)
		end
	end)
end

--// SYNK UGC Emotes & Animation Pack (inserted below)
local ScreenGui = gui
local LocalPlayer = player
local ParentGui = uiContainer

local function CreateSlideToClose(parent, onClose, options)
    options = options or {}
    local trackWidth = options.Width or 32
    local trackHeight = options.Height or 14
    local knobWidth = options.KnobWidth or 12
    local knobHeight = options.KnobHeight or 10
    local padX = options.PadX or 2
    local zIndex = options.ZIndex or 45
    local thresholdRatio = options.Threshold or 0.40

    local minX = padX
    local maxX = trackWidth - knobWidth - padX
    local slideDistance = maxX - minX

    local trackColor = options.TrackColor or Color3.fromRGB(18, 18, 23)
    local trackTrans = options.TrackTransparency or 0
    local strokeColor = options.StrokeColor or Color3.fromRGB(30, 30, 38)
    local strokeTrans = options.StrokeTransparency or 0

    -- Track Container (Pure Neutral Dark Gray)
    local track = Instance.new("Frame")
    track.Name = "SlideToCloseTrack"
    track.Size = UDim2.new(0, trackWidth, 0, trackHeight)
    track.Position = options.Position or UDim2.new(1, -14, 0.5, 0)
    track.AnchorPoint = options.AnchorPoint or Vector2.new(1, 0.5)
    track.BackgroundColor3 = trackColor
    track.BackgroundTransparency = trackTrans
    track.BorderSizePixel = 0
    track.Active = true
    track.ZIndex = zIndex
    track.Parent = parent

    local trackCorner = Instance.new("UICorner")
    trackCorner.CornerRadius = UDim.new(1, 0)
    trackCorner.Parent = track

    local trackStroke = Instance.new("UIStroke")
    trackStroke.Color = strokeColor
    trackStroke.Transparency = strokeTrans
    trackStroke.Thickness = 1
    trackStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    trackStroke.Parent = track

    -- Sliding Knob (Pure White Pill)
    local knob = Instance.new("Frame")
    knob.Name = "SlideKnob"
    knob.Size = UDim2.new(0, knobWidth, 0, knobHeight)
    knob.Position = UDim2.new(0, minX, 0.5, 0)
    knob.AnchorPoint = Vector2.new(0, 0.5)
    knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    knob.BorderSizePixel = 0
    knob.Active = true
    knob.ZIndex = zIndex + 1
    knob.Parent = track

    local knobCorner = Instance.new("UICorner")
    knobCorner.CornerRadius = UDim.new(1, 0)
    knobCorner.Parent = knob

    -- Dragging State & Interactions
    local dragging = false
    local startInputX = 0
    local initialInputX = 0
    local currentX = minX
    local isClosed = false
    local moveConn, endConn

    local function cleanupConnections()
        _G.SYNK_IsSlidingToClose = false
        if moveConn then moveConn:Disconnect() moveConn = nil end
        if endConn then endConn:Disconnect() endConn = nil end
    end

    local function executeClose()
        if isClosed then return end
        isClosed = true
        _G.SYNK_IsSlidingToClose = false
        TweenService:Create(knob, TweenInfo.new(0.12, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
            Position = UDim2.new(0, maxX, 0.5, 0)
        }):Play()
        task.delay(0.12, function()
            if onClose then
                local ok, err = pcall(onClose)
                if not ok then
                    warn("[SYNK SlideToClose Error]:", err)
                    pcall(function()
                        if parent and parent.Parent and parent.Parent:IsA("GuiObject") then
                            parent.Parent:Destroy()
                        end
                    end)
                end
            else
                pcall(function()
                    if parent and parent.Parent and parent.Parent:IsA("GuiObject") then
                        parent.Parent:Destroy()
                    end
                end)
            end
            isClosed = false
            currentX = minX
            knob.Position = UDim2.new(0, minX, 0.5, 0)
        end)
    end

    local function isPointerDown(input)
        return input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch
    end

    local function isPointerMove(input)
        return input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch
    end

    local function onDragStart(input)
        if isClosed then return end
        dragging = true
        _G.SYNK_IsSlidingToClose = true
        initialInputX = input.Position.X
        startInputX = input.Position.X - currentX

        cleanupConnections()
        _G.SYNK_IsSlidingToClose = true

        moveConn = UserInputService.InputChanged:Connect(function(moveInput)
            if not dragging or isClosed then return end
            if isPointerMove(moveInput) then
                local rawX = moveInput.Position.X - startInputX
                currentX = math.clamp(rawX, minX, maxX)
                knob.Position = UDim2.new(0, currentX, 0.5, 0)
            end
        end)

        endConn = UserInputService.InputEnded:Connect(function(endInput)
            if isPointerDown(endInput) then
                dragging = false
                cleanupConnections()
                if isClosed then return end

                local totalDistance = math.abs(endInput.Position.X - initialInputX)
                local progress = (currentX - minX) / math.max(slideDistance, 1)
                if progress >= thresholdRatio or totalDistance < 6 then
                    executeClose()
                else
                    currentX = minX
                    TweenService:Create(knob, TweenInfo.new(0.22, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                        Position = UDim2.new(0, minX, 0.5, 0)
                    }):Play()
                end
            end
        end)
    end

    knob.InputBegan:Connect(function(input)
        if isPointerDown(input) then
            onDragStart(input)
        end
    end)

    track.InputBegan:Connect(function(input)
        if isPointerDown(input) then
            onDragStart(input)
        end
    end)

    -- Hover animations
    track.MouseEnter:Connect(function()
        if not dragging and not isClosed then
            TweenService:Create(knob, TweenInfo.new(0.15), { BackgroundColor3 = Color3.fromRGB(225, 225, 225) }):Play()
            TweenService:Create(trackStroke, TweenInfo.new(0.15), { Color = Color3.fromRGB(48, 48, 60) }):Play()
        end
    end)

    track.MouseLeave:Connect(function()
        if not dragging and not isClosed then
            TweenService:Create(knob, TweenInfo.new(0.15), { BackgroundColor3 = Color3.fromRGB(255, 255, 255) }):Play()
            TweenService:Create(trackStroke, TweenInfo.new(0.15), { Color = strokeColor }):Play()
        end
    end)

    return track
end

-- Smart Window Dragging (Ignores SlideToClose, buttons, and slider elements)
local function isInteractiveUnderPoint(frame, inputPos)
    if _G.SYNK_IsSlidingToClose then return true end
    if not frame then return false end
    for _, child in ipairs(frame:GetDescendants()) do
        if child:IsA("GuiObject") and child.Visible then
            local isInteractive = child:IsA("GuiButton") 
                or child:IsA("TextBox") 
                or child.Active
                or child.Name:find("Slide") 
                or child.Name:find("Close") 
                or child.Name:find("Track") 
                or child.Name:find("Knob")
                or child.Name:find("Toggle")
                or child.Name:find("Switch")
                or child.Name:find("Btn")
                or child.Name:find("Button")
            if isInteractive then
                local ap = child.AbsolutePosition
                local as = child.AbsoluteSize
                if as.X > 0 and as.Y > 0 then
                    if inputPos.X >= (ap.X - 8) and inputPos.X <= (ap.X + as.X + 8) and
                       inputPos.Y >= (ap.Y - 8) and inputPos.Y <= (ap.Y + as.Y + 8) then
                        return true
                    end
                end
            end
        end
    end
    return false
end

local function makeDraggable(clickFrame, objectToMove)
    objectToMove = objectToMove or clickFrame
    local dragStart, startPos
    local moveConn, endConn

    local function cleanupDrag()
        if moveConn then moveConn:Disconnect(); moveConn = nil end
        if endConn then endConn:Disconnect(); endConn = nil end
    end

    clickFrame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            if _G.SYNK_IsSlidingToClose then return end
            if isInteractiveUnderPoint(clickFrame, input.Position) then return end
            dragStart = input.Position
            startPos = objectToMove.Position

            cleanupDrag()

            moveConn = UserInputService.InputChanged:Connect(function(moveInput)
                if _G.SYNK_IsSlidingToClose then
                    cleanupDrag()
                    return
                end
                if moveInput.UserInputType == Enum.UserInputType.MouseMovement then
                    local delta = moveInput.Position - dragStart
                    objectToMove.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
                end
            end)

            endConn = UserInputService.InputEnded:Connect(function(endInput)
                if endInput.UserInputType == Enum.UserInputType.MouseButton1 then
                    cleanupDrag()
                end
            end)
        end
    end)
end

_G.makeDraggable = makeDraggable
_G.CreateSlideToClose = CreateSlideToClose
if getgenv then
    pcall(function()
        getgenv().makeDraggable = makeDraggable
        getgenv().CreateSlideToClose = CreateSlideToClose
    end)
end

function RunAnimationsPack()
    task.spawn(function()
        pcall(function()

            local HttpService = cloneref and cloneref(game:GetService("HttpService")) or game:GetService("HttpService")
            local RunService = cloneref and cloneref(game:GetService("RunService")) or game:GetService("RunService")
            local UserInputService = cloneref and cloneref(game:GetService("UserInputService")) or game:GetService("UserInputService")
            local Players = cloneref and cloneref(game:GetService("Players")) or game:GetService("Players")
            local CoreGui = (cloneref and cloneref(game:GetService("CoreGui"))) or game:GetService("CoreGui") or Players.LocalPlayer:WaitForChild("PlayerGui")
            local TweenService = cloneref and cloneref(game:GetService("TweenService")) or game:GetService("TweenService")
            local ContentProvider = cloneref and cloneref(game:GetService("ContentProvider")) or game:GetService("ContentProvider")

            local lp = Players.LocalPlayer
            local pgui = ParentGui or uiContainer or CoreGui:FindFirstChild("RobloxGui") or (lp and lp:FindFirstChild("PlayerGui")) or CoreGui

            local function notify(title, content)
            end

            local fallbackAnimations = {
                {
                    id = 667,
                    name = "Oldschool Animation Pack",
                    bundledItems = {
                        {"5319900634"}, {"5319909330"}, {"5319914476"}, {"5319917561"}, {"5319922112"}, {"5319927054"}, {"5319931619"}
                    }
                },
                {
                    id = 668,
                    name = "Ninja Animation Pack",
                    bundledItems = {
                        {"658832822"}, {"658839074"}, {"658844877"}, {"658834954"}, {"658837356"}, {"658831094"}, {"658842244"}
                    }
                },
                {
                    id = 669,
                    name = "Toy Animation Pack",
                    bundledItems = {
                        {"782820610"}, {"782842708"}, {"782847054"}, {"782843869"}, {"782846423"}, {"782819875"}, {"782845899"}
                    }
                },
                {
                    id = 700,
                    name = "Mage Animation Pack",
                    bundledItems = {
                        {"707742142"}, {"707829712"}, {"707853694"}, {"707833036"}, {"707851913"}, {"707740263"}, {"707850029"}
                    }
                },
                {
                    id = 701,
                    name = "Elder Animation Pack",
                    bundledItems = {
                        {"837837772"}, {"837841804"}, {"837844030"}, {"837842600"}, {"837843441"}, {"837836881"}, {"837843793"}
                    }
                }
            }

            if pgui:FindFirstChild("AnimationsPackGui") then
                pgui.AnimationsPackGui:Destroy()
            end

            local Theme = {
                Background = Color3.fromRGB(15, 15, 19),
                Card = Color3.fromRGB(20, 20, 25),
                Input = Color3.fromRGB(18, 18, 23),
                InputOff = Color3.fromRGB(16, 16, 20),
                Text = Color3.fromRGB(255, 255, 255),
                TextMuted = Color3.fromRGB(140, 140, 140),
                TextRow = Color3.fromRGB(220, 220, 220),
                Border = Color3.fromRGB(30, 30, 38),
                BtnBg = Color3.fromRGB(22, 22, 28),
                BtnBorder = Color3.fromRGB(30, 30, 38),
                CardHover = Color3.fromRGB(28, 28, 35),
                Accent = Color3.fromRGB(255, 255, 255)
            }

            local function createInstance(className, properties)
                local obj = Instance.new(className)
                for k, v in pairs(properties) do
                    if k ~= "Parent" then obj[k] = v end
                end
                if properties.Parent then obj.Parent = properties.Parent end
                return obj
            end

            local function createCorner(parent, radius)
                return createInstance("UICorner", { CornerRadius = UDim.new(0, radius or 16), Parent = parent })
            end

            local function createStroke(parent, color, thickness, transparency)
                return createInstance("UIStroke", {
                    Color = color or Theme.Border,
                    Thickness = thickness or 1,
                    Transparency = transparency or 0,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    Parent = parent
                })
            end

            local function createPadding(parent, t, b, l, r)
                return createInstance("UIPadding", {
                    PaddingTop = UDim.new(0, t or 0),
                    PaddingBottom = UDim.new(0, b or 0),
                    PaddingLeft = UDim.new(0, l or 0),
                    PaddingRight = UDim.new(0, r or 0),
                    Parent = parent
                })
            end



            local isAlreadyLoaded = (_G.SYNK_AnimationsPackData and #_G.SYNK_AnimationsPackData > 0)
            local State = {
                animationsData = isAlreadyLoaded and _G.SYNK_AnimationsPackData or {},
                AnimationCache = _G.SYNK_AnimationPackCache or {},
                isLoading = not isAlreadyLoaded
            }
            _G.SYNK_AnimationPackCache = State.AnimationCache

            local function normalizeCategory(cat)
                if not cat then return nil end
                local lower = tostring(cat):lower()
                if lower:find("swimidle") then return "swimidle"
                elseif lower:find("swim") then return "swim"
                elseif lower:find("idle") or lower:find("pose") then return "idle"
                elseif lower:find("walk") then return "walk"
                elseif lower:find("run") then return "run"
                elseif lower:find("jump") then return "jump"
                elseif lower:find("fall") then return "fall"
                elseif lower:find("climb") then return "climb"
                end
                return lower
            end

            local function detectCategory(animObj)
                local name = (animObj.Name or ""):lower()
                local pName = (animObj.Parent and animObj.Parent.Name or ""):lower()

                -- 1. Direct name checks
                if name:find("swimidle") then return "swimidle"
                elseif name:find("swim") then return "swim"
                elseif name:find("walk") then return "walk"
                elseif name:find("run") then return "run"
                elseif name:find("jump") then return "jump"
                elseif name:find("fall") then return "fall"
                elseif name:find("climb") then return "climb"
                elseif name:find("idle") or name:find("pose") or name:find("animation1") or name:find("animation2") then return "idle"
                end

                -- 2. Parent object checks
                if pName:find("swimidle") then return "swimidle"
                elseif pName:find("swim") then return "swim"
                elseif pName:find("walk") then return "walk"
                elseif pName:find("run") then return "run"
                elseif pName:find("jump") then return "jump"
                elseif pName:find("fall") then return "fall"
                elseif pName:find("climb") then return "climb"
                elseif pName:find("idle") or pName:find("pose") then return "idle"
                end

                -- 3. Sibling value checks (Roblox R15Anim folders usually contain a StringValue or Folder with the category name)
                if animObj.Parent then
                    for _, sib in ipairs(animObj.Parent:GetChildren()) do
                        if sib ~= animObj and (sib:IsA("StringValue") or sib:IsA("Folder")) then
                            local sName = sib.Name:lower()
                            if sName:find("swimidle") then return "swimidle"
                            elseif sName:find("swim") then return "swim"
                            elseif sName:find("walk") then return "walk"
                            elseif sName:find("run") then return "run"
                            elseif sName:find("jump") then return "jump"
                            elseif sName:find("fall") then return "fall"
                            elseif sName:find("climb") then return "climb"
                            elseif sName:find("idle") or sName:find("pose") then return "idle"
                            end
                        end
                    end
                end

                return nil
            end

            local function formatAnimId(id)
                if not id then return nil end
                local s = tostring(id)
                if s:find("rbxassetid://") or s:find("http") then
                    return s
                end
                return "http://www.roblox.com/asset/?id=" .. s
            end

            local function applyPackToCharacter(packData, humanoid, animate)
                local animator = humanoid:FindFirstChildOfClass("Animator")
                local tracks = (animator and animator:GetPlayingAnimationTracks()) or humanoid:GetPlayingAnimationTracks()
                for _, track in ipairs(tracks) do
                    pcall(function() track:Stop(0.15) end)
                end

                if packData.Idle and animate:FindFirstChild("idle") then
                    local id1 = type(packData.Idle) == "table" and (packData.Idle[1] or packData.Idle[2]) or packData.Idle
                    local id2 = type(packData.Idle) == "table" and (packData.Idle[2] or packData.Idle[1]) or packData.Idle
                    if animate.idle:FindFirstChild("Animation1") and id1 then
                        animate.idle.Animation1.AnimationId = formatAnimId(id1)
                    end
                    if animate.idle:FindFirstChild("Animation2") and id2 then
                        animate.idle.Animation2.AnimationId = formatAnimId(id2)
                    end
                end

                if packData.Walk and animate:FindFirstChild("walk") and animate.walk:FindFirstChild("WalkAnim") then
                    animate.walk.WalkAnim.AnimationId = formatAnimId(packData.Walk)
                end

                if packData.Run and animate:FindFirstChild("run") and animate.run:FindFirstChild("RunAnim") then
                    animate.run.RunAnim.AnimationId = formatAnimId(packData.Run)
                end

                if packData.Jump and animate:FindFirstChild("jump") and animate.jump:FindFirstChild("JumpAnim") then
                    animate.jump.JumpAnim.AnimationId = formatAnimId(packData.Jump)
                end

                if packData.Fall and animate:FindFirstChild("fall") and animate.fall:FindFirstChild("FallAnim") then
                    animate.fall.FallAnim.AnimationId = formatAnimId(packData.Fall)
                end

                if packData.Climb and animate:FindFirstChild("climb") and animate.climb:FindFirstChild("ClimbAnim") then
                    animate.climb.ClimbAnim.AnimationId = formatAnimId(packData.Climb)
                end

                if packData.Swim and animate:FindFirstChild("swim") and animate.swim:FindFirstChild("SwimAnim") then
                    animate.swim.SwimAnim.AnimationId = formatAnimId(packData.Swim)
                end

                if packData.SwimIdle and animate:FindFirstChild("swimidle") and animate.swimidle:FindFirstChild("SwimIdle") then
                    animate.swimidle.SwimIdle.AnimationId = formatAnimId(packData.SwimIdle)
                end

                task.spawn(function()
                    pcall(function()
                        if humanoid:GetState() == Enum.HumanoidStateType.Swimming then
                            humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
                            task.wait(0.04)
                            humanoid:ChangeState(Enum.HumanoidStateType.Swimming)
                        else
                            humanoid:ChangeState(Enum.HumanoidStateType.Freefall)
                            task.wait(0.04)
                            humanoid:ChangeState(Enum.HumanoidStateType.Running)
                        end
                    end)
                end)
            end

            local function resolveAnimationMappings(bundledItems)
                local mappings = {}
                local assetList = {}
                for _, group in pairs(bundledItems) do
                    if type(group) == "table" then
                        for _, id in pairs(group) do
                            table.insert(assetList, tostring(id))
                        end
                    else
                        table.insert(assetList, tostring(group))
                    end
                end

                if #assetList == 0 then return mappings end

                local completed = 0
                local total = #assetList

                for _, assetId in ipairs(assetList) do
                    task.spawn(function()
                        local success, objects = pcall(function()
                            return game:GetObjects("rbxassetid://" .. assetId)
                        end)
                        if success and objects and #objects > 0 then
                            local function inspectInstance(inst)
                                if inst:IsA("Animation") and inst.AnimationId and inst.AnimationId ~= "" then
                                    local cat = detectCategory(inst)
                                    if cat then
                                        table.insert(mappings, {
                                            category = cat,
                                            name = inst.Name,
                                            animationId = inst.AnimationId
                                        })
                                    end
                                end
                                for _, child in ipairs(inst:GetChildren()) do
                                    inspectInstance(child)
                                end
                            end

                            for _, obj in ipairs(objects) do
                                inspectInstance(obj)
                                pcall(function() obj:Destroy() end)
                            end
                        end
                        completed = completed + 1
                    end)
                end

                local timer = 0
                while completed < total and timer < 100 do
                    task.wait(0.02)
                    timer = timer + 1
                end

                return mappings
            end

            local isApplying = false
            local function applyAnimation(animationData, statusLabel)
                if isApplying then return end
                isApplying = true

                local origText = statusLabel and statusLabel.Text
                if statusLabel then statusLabel.Text = "Applying..." end

                task.spawn(function()
                    local ok, err = pcall(function()
                        local player = Players.LocalPlayer
                        local character = player.Character or (player.CharacterAdded and player.CharacterAdded:Wait())
                        if not character then
                            notify("Animation Error", "Character not found.")
                            return
                        end
                        local humanoid = character:FindFirstChildOfClass("Humanoid")
                        local animate = character:FindFirstChild("Animate")
                        
                        if not animate or not humanoid then
                            notify("Animation Error", "Animate script or Humanoid not found.")
                            return
                        end

                        local packName = animationData.name or ""
                        local bundleId = animationData.id
                        local cacheKey = tostring(bundleId)

                        local targetPack = State.AnimationCache[cacheKey]

                        -- 1. First prioritize resolving the UGC bundle's own assets
                        if not targetPack and animationData.bundledItems then
                            local mappings = resolveAnimationMappings(animationData.bundledItems)
                            if mappings and #mappings > 0 then
                                local ugcData = {}
                                for _, m in ipairs(mappings) do
                                    local cat = m.category or normalizeCategory(m.name)
                                    if cat == "idle" then
                                        if not ugcData.Idle then
                                            ugcData.Idle = { m.animationId }
                                        else
                                            table.insert(ugcData.Idle, m.animationId)
                                        end
                                    elseif cat == "walk" then
                                        ugcData.Walk = m.animationId
                                    elseif cat == "run" then
                                        ugcData.Run = m.animationId
                                    elseif cat == "jump" then
                                        ugcData.Jump = m.animationId
                                    elseif cat == "fall" then
                                        ugcData.Fall = m.animationId
                                    elseif cat == "climb" then
                                        ugcData.Climb = m.animationId
                                    elseif cat == "swim" then
                                        ugcData.Swim = m.animationId
                                    elseif cat == "swimidle" then
                                        ugcData.SwimIdle = m.animationId
                                    end
                                end

                                local hasAnyAnim = false
                                for _ in pairs(ugcData) do
                                    hasAnyAnim = true
                                    break
                                end
                                if hasAnyAnim then
                                    targetPack = ugcData
                                    State.AnimationCache[cacheKey] = ugcData
                                end
                            end
                        end

                        -- 2. Fallback to hardcoded default packs only if UGC resolution failed or had no bundled items
                        if not targetPack then
                            local origMatch = findOriginalPack(packName)
                            if origMatch then
                                targetPack = origMatch
                                State.AnimationCache[cacheKey] = origMatch
                            end
                        end

                        if not targetPack then
                            notify("Animation Error", "Failed to resolve animation assets for: " .. packName)
                            return
                        end

                        applyPackToCharacter(targetPack, humanoid, animate)
                        notify("Success", "Applied: " .. packName)
                    end)

                    pcall(function()
                        if statusLabel and origText then
                            statusLabel.Text = origText
                        end
                    end)
                    isApplying = false
                end)
            end

            local function sanitizeName(name)
                if not name then return "" end
                local clean = name:gsub("[\128-\255]", "")
                return clean:gsub("^%s+", ""):gsub("%s+$", "")
            end

            local function fetchAnimations(onLoaded)
                if _G.SYNK_AnimationsPackData and #_G.SYNK_AnimationsPackData > 0 then
                    State.animationsData = _G.SYNK_AnimationsPackData
                    if onLoaded then onLoaded() end
                    return
                end

                task.spawn(function()
                    local success, result = pcall(function()
                        local jsonContent = csHttpGet("https://raw.githubusercontent.com/7yd7/sniper-Emote/refs/heads/test/AnimationSniper.json")
                        if jsonContent and jsonContent ~= "" then
                            local ok, decoded = pcall(function()
                                return HttpService:JSONDecode(jsonContent)
                            end)
                            if not ok or not decoded then
                                local cleanJson = jsonContent:gsub("[\128-\255]", "")
                                decoded = HttpService:JSONDecode(cleanJson)
                            end
                            return decoded and decoded.data or {}
                        end
                    end)

                    if success and result and #result > 0 then
                        for idx, animPack in ipairs(result) do
                            if animPack.name then
                                animPack.name = sanitizeName(animPack.name)
                            end
                            if idx % 300 == 0 then
                                task.wait()
                            end
                        end
                        State.animationsData = result
                        _G.SYNK_AnimationsPackData = result
                    else
                        State.animationsData = fallbackAnimations
                    end
                    if onLoaded then onLoaded() end
                end)
            end

            local NV_WHITE = Color3.new(1, 1, 1)
            local normalSize = UDim2.new(0, 280, 0, 420)

            local screenGui = createInstance("ScreenGui", { Name = "AnimationsPackGui", ResetOnSpawn = false, DisplayOrder = 56, IgnoreGuiInset = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, Parent = pgui })
            pcall(function() screenGui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets end)
            local preloadContainer = createInstance("Frame", {
                Name = "PreloadContainer",
                Size = UDim2.fromOffset(1, 1),
                Position = UDim2.fromOffset(-9999, -9999),
                BackgroundTransparency = 1,
                Visible = true,
                Parent = screenGui
            })
            local mainFrame = createInstance("Frame", {
                Name = "MainFrame",
                Size = normalSize,
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0.5, 0.48),
                BackgroundColor3 = NV_WHITE,
                BackgroundTransparency = 0,
                BorderSizePixel = 0,
                ClipsDescendants = true,
                Parent = screenGui
            })
            local animScale = csAttachResponsiveScale(mainFrame, 280, 420, screenGui)
            csAttachResizable(mainFrame, 280, 420, animScale, { mode = "scale", saveKey = "AnimPack" })
            createCorner(mainFrame, 28)

            local mainGrad = createInstance("UIGradient", {
                Rotation = 90,
                Color = ColorSequence.new(Color3.fromRGB(8, 8, 9), Color3.fromRGB(26, 26, 28)),
                Transparency = NumberSequence.new(0.08),
                Parent = mainFrame
            })
            local mainEdge = createInstance("UIStroke", {
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                Color = NV_WHITE,
                Thickness = 1,
                Transparency = 0,
                Parent = mainFrame
            })
            pcall(function() mainEdge.BorderStrokePosition = Enum.BorderStrokePosition.Inner end)
            createInstance("UIGradient", {
                Rotation = 90,
                Color = ColorSequence.new(NV_WHITE),
                Transparency = NumberSequence.new({
                    NumberSequenceKeypoint.new(0, 0.84),
                    NumberSequenceKeypoint.new(0.5, 0.92),
                    NumberSequenceKeypoint.new(1, 0.78),
                }),
                Parent = mainEdge
            })

            local topBar = createInstance("Frame", { Name = "TopBar", Size = UDim2.new(1, 0, 0, 40), BackgroundTransparency = 1, Parent = mainFrame })

            CreateSlideToClose(topBar, function()
                screenGui.Enabled = false
                csSetTabMinimized("AnimPack", "Animation Pack", "person-walking-24-filled", true, function()
                    screenGui.Enabled = true
                end)
            end, {
                Width = 32,
                Height = 14,
                Position = UDim2.new(1, -20, 0.5, 2),
                AnchorPoint = Vector2.new(1, 0.5),
                ZIndex = 42,
                TrackColor = NV_WHITE,
                TrackTransparency = 0.92,
                StrokeColor = NV_WHITE,
                StrokeTransparency = 0.86,
            })

            do
                local dragging, dragStart, startPos = false, Vector2.zero, mainFrame.Position
                topBar.InputBegan:Connect(function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                        if _G.SYNK_IsSlidingToClose or isInteractiveUnderPoint(topBar, input.Position) then return end
                        dragging = true
                        dragStart = input.Position
                        startPos = mainFrame.Position
                        local endConn
                        endConn = input.Changed:Connect(function()
                            if input.UserInputState == Enum.UserInputState.End then
                                dragging = false
                                if endConn then endConn:Disconnect() end
                            end
                        end)
                    end
                end)
                trackConn(UserInputService.InputChanged:Connect(function(input)
                    if not dragging or _G.SYNK_IsSlidingToClose then return end
                    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
                        local delta = input.Position - dragStart
                        if delta.Magnitude >= 4 then
                            mainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
                        end
                    end
                end))
            end

            local bodyFrame = createInstance("Frame", {
                Name = "Body",
                Size = UDim2.new(1, -28, 1, -56),
                Position = UDim2.new(0, 14, 0, 42),
                BackgroundTransparency = 1,
                Parent = mainFrame
            })

            local searchRow = createInstance("Frame", {
                Size = UDim2.new(1, 0, 0, 36),
                Position = UDim2.fromOffset(0, 0),
                BackgroundColor3 = NV_WHITE,
                BackgroundTransparency = 0.93,
                BorderSizePixel = 0,
                Parent = bodyFrame
            })
            createCorner(searchRow, 18)

            local searchIcon = createInstance("ImageLabel", {
                Size = UDim2.fromOffset(15, 15),
                Position = UDim2.new(0, 12, 0.5, 0),
                AnchorPoint = Vector2.new(0, 0.5),
                BackgroundTransparency = 1,
                Image = "rbxassetid://10734943674",
                ImageColor3 = Color3.fromRGB(150, 150, 156),
                ScaleType = Enum.ScaleType.Fit,
                Parent = searchRow
            })
            csGetMoltoSprites({ "search-24-filled" }, function(sprites)
                local s = sprites["search-24-filled"]
                if s then
                    csApplyMoltoSprite(searchIcon, s)
                end
            end)

            local searchInput = createInstance("TextBox", {
                Name = "SearchInput",
                Size = UDim2.new(1, -40, 1, 0),
                Position = UDim2.new(0, 34, 0, 0),
                BackgroundTransparency = 1,
                Text = "",
                PlaceholderText = "Search animation pack",
                PlaceholderColor3 = Color3.fromRGB(150, 150, 156),
                Font = Enum.Font.GothamMedium,
                TextSize = 12,
                TextColor3 = Color3.fromRGB(244, 244, 248),
                TextXAlignment = Enum.TextXAlignment.Left,
                ClearTextOnFocus = false,
                Parent = searchRow
            })

            local sectionCard = createInstance("Frame", {
                Name = "SectionCard",
                Size = UDim2.new(1, 0, 1, -46),
                Position = UDim2.fromOffset(0, 46),
                BackgroundColor3 = NV_WHITE,
                BackgroundTransparency = 0.955,
                BorderSizePixel = 0,
                ClipsDescendants = true,
                Parent = bodyFrame
            })
            createCorner(sectionCard, 14)
            createPadding(sectionCard, 8, 8, 8, 8)

            local loadingContainer = createInstance("Frame", {
                Name = "LoadingContainer",
                Size = UDim2.fromScale(1, 1),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                Visible = not isAlreadyLoaded,
                Parent = sectionCard
            })

            local loadingLabel = createInstance("TextLabel", {
                Name = "LoadingLabel",
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.new(0.5, 0, 0.5, 0),
                Size = UDim2.new(1, 0, 0, 20),
                BackgroundTransparency = 1,
                Text = "Loading animations...",
                Font = Enum.Font.GothamMedium,
                TextSize = 12,
                TextColor3 = Color3.fromRGB(150, 150, 156),
                TextXAlignment = Enum.TextXAlignment.Center,
                Parent = loadingContainer
            })

            local scrollFrame = createInstance("ScrollingFrame", {
                Name = "ScrollFrame",
                Size = UDim2.fromScale(1, 1),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                ScrollBarThickness = 0,
                ScrollBarImageTransparency = 1,
                TopImage = "",
                MidImage = "",
                BottomImage = "",
                ClipsDescendants = true,
                CanvasSize = UDim2.new(0, 0, 0, 0),
                Visible = isAlreadyLoaded,
                Parent = sectionCard
            })

            local function setLoadingActive(active)
                loadingContainer.Visible = active
                scrollFrame.Visible = not active
            end

            local ANIM_DIR = "animation pack"
            local ANIM_FAV_FILE = ANIM_DIR .. "/favs.json"
            local LEGACY_ANIM_FAV = "ugc emotes/animpack_favs.json"
            local STAR_GOLD = Color3.fromRGB(245, 197, 66)
            local STAR_GRAY = Color3.fromRGB(96, 96, 102)
            local animPackFavs = _G.CleanShell_AnimPackFavs or {}
            _G.CleanShell_AnimPackFavs = animPackFavs
            local _isfile = isfile or (getgenv and getgenv().isfile)
            local _readfile = readfile or (getgenv and getgenv().readfile)
            local _writefile = writefile or (getgenv and getgenv().writefile)
            local _isfolder = isfolder or (getgenv and getgenv().isfolder)
            local _makefolder = makefolder or (getgenv and getgenv().makefolder)

            local function ensureAnimDir()
                if _makefolder and (not _isfolder or not _isfolder(ANIM_DIR)) then
                    pcall(_makefolder, ANIM_DIR)
                end
            end
            ensureAnimDir()

            if next(animPackFavs) == nil and _isfile and _readfile then
                local src = _isfile(ANIM_FAV_FILE) and ANIM_FAV_FILE or (_isfile(LEGACY_ANIM_FAV) and LEGACY_ANIM_FAV)
                if src then
                    pcall(function()
                        local dec = HttpService:JSONDecode(_readfile(src))
                        if type(dec) == "table" then
                            for k, v in pairs(dec) do
                                if v == true then animPackFavs[tostring(k)] = true end
                            end
                        end
                    end)
                    if src == LEGACY_ANIM_FAV and _writefile then
                        pcall(function()
                            ensureAnimDir()
                            _writefile(ANIM_FAV_FILE, HttpService:JSONEncode(animPackFavs))
                        end)
                    end
                end
            end

            local function saveAnimPackFavs()
                if _writefile then
                    pcall(function()
                        ensureAnimDir()
                        _writefile(ANIM_FAV_FILE, HttpService:JSONEncode(animPackFavs))
                    end)
                end
            end

            local ITEM_H = 42
            local activePackId = nil
            local hoverTweenInfo = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
            local animPool = {}
            local currentFilteredData = {}
            local lastStartIdx, lastEndIdx = -1, -1
            local filterList
            local updateAnimVirtualList

            local animStarPending = {}
            local function applyAnimStarIcon(img)
                local s = _G.CleanShell_MoltoSprites and _G.CleanShell_MoltoSprites["star-24-filled"]
                if s then
                    csApplyMoltoSprite(img, s)
                else
                    table.insert(animStarPending, img)
                end
            end

            csGetMoltoSprites({ "star-24-filled", "search-24-filled" }, function(sprites)
                local s = sprites["star-24-filled"]
                for _, img in ipairs(animStarPending) do
                    if s then
                        csApplyMoltoSprite(img, s)
                    elseif img and img.Parent then
                        local g = img:FindFirstChild("NvGlyph") or Instance.new("TextLabel", img)
                        g.Name = "NvGlyph"
                        g.BackgroundTransparency = 1
                        g.Size = UDim2.fromScale(1, 1)
                        g.Font = Enum.Font.GothamBold
                        g.TextScaled = true
                        g.Text = "★"
                        g.TextColor3 = img.ImageColor3
                        g.ZIndex = img.ZIndex
                        img:GetPropertyChangedSignal("ImageColor3"):Connect(function() g.TextColor3 = img.ImageColor3 end)
                    end
                end
                table.clear(animStarPending)
            end)

            local function createPoolSlot()
                local card = createInstance("TextButton", {
                    Size = UDim2.new(1, 0, 0, ITEM_H),
                    BackgroundColor3 = NV_WHITE,
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    Text = "",
                    AutoButtonColor = false,
                    Parent = scrollFrame
                })
                createCorner(card, 10)

                local cardLabel = createInstance("TextLabel", {
                    Size = UDim2.new(1, -48, 1, 0),
                    Position = UDim2.new(0, 12, 0, 0),
                    BackgroundTransparency = 1,
                    Text = "",
                    Font = Enum.Font.GothamBold,
                    TextSize = 12.5,
                    TextColor3 = Color3.fromRGB(244, 244, 248),
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    Parent = card
                })

                local starBtn = createInstance("ImageButton", {
                    Size = UDim2.fromOffset(18, 18),
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, -10, 0.5, 0),
                    BackgroundTransparency = 1,
                    Image = "",
                    ImageColor3 = STAR_GRAY,
                    ScaleType = Enum.ScaleType.Fit,
                    ZIndex = 22,
                    Parent = card
                })
                applyAnimStarIcon(starBtn)

                local slot = { card = card, label = cardLabel, starBtn = starBtn, pack = nil, idStr = nil }

                starBtn.Activated:Connect(function()
                    local idStr = slot.idStr
                    if not idStr then return end
                    animPackFavs[idStr] = not animPackFavs[idStr] or nil
                    saveAnimPackFavs()
                    filterList(searchInput.Text)
                end)

                card.Activated:Connect(function()
                    if not slot.pack then return end
                    activePackId = slot.idStr
                    updateAnimVirtualList(true)
                    applyAnimation(slot.pack, cardLabel)
                end)

                return slot
            end

            function updateAnimVirtualList(force)
                local total = #currentFilteredData
                if total == 0 then
                    lastStartIdx, lastEndIdx = -1, -1
                    for i = 1, #animPool do
                        animPool[i].card.Visible = false
                    end
                    return
                end
                local y = math.max(0, scrollFrame.CanvasPosition.Y)
                local sc = (animScale and animScale.Scale > 0) and animScale.Scale or 1
                local viewport = math.max(240, scrollFrame.AbsoluteWindowSize.Y / sc)

                local rawStart = math.floor(y / ITEM_H) + 1
                local startIndex = math.clamp(rawStart - 4, 1, total)
                local endIndex = math.min(total, rawStart + math.ceil(viewport / ITEM_H) + 10)

                if not force and startIndex == lastStartIdx and endIndex == lastEndIdx then
                    return
                end
                lastStartIdx, lastEndIdx = startIndex, endIndex

                local poolIdx = 1
                for i = startIndex, endIndex do
                    local p = animPool[poolIdx]
                    if not p then
                        p = createPoolSlot()
                        animPool[poolIdx] = p
                    end
                    local pack = currentFilteredData[i]
                    local idStr = pack._idStr or tostring(pack.id)

                    p.pack = pack
                    p.idStr = idStr
                    p.card.Visible = true
                    p.card.Position = UDim2.new(0, 0, 0, (i - 1) * ITEM_H)
                    p.card.BackgroundTransparency = (activePackId == idStr) and 0.92 or 1
                    p.label.Text = pack._display or pack.name or ""
                    p.starBtn.ImageColor3 = animPackFavs[idStr] and STAR_GOLD or STAR_GRAY

                    poolIdx = poolIdx + 1
                end

                for i = poolIdx, #animPool do
                    local p = animPool[i]
                    p.pack = nil
                    p.idStr = nil
                    p.card.Visible = false
                end
            end

            function filterList(searchTerm)
                local data = State.animationsData or {}
                for _, pack in ipairs(data) do
                    if not pack._lower then
                        local raw = pack.name or ""
                        pack._lower = raw:lower()
                        pack._idStr = tostring(pack.id)
                        local disp = raw:gsub("%s+[Aa]nimations?%s+[Pp]ack%s*$", "")
                        pack._display = (disp ~= "" and disp) or raw
                    end
                end

                local searchWords = {}
                if searchTerm and searchTerm ~= "" then
                    for word in searchTerm:lower():gmatch("%S+") do
                        table.insert(searchWords, word)
                    end
                end

                local favPacks, otherPacks = {}, {}
                local fCount, oCount = 0, 0
                local strFind = string.find
                local hasSearch = (#searchWords > 0)

                for i = 1, #data do
                    local pack = data[i]
                    local matches = true
                    if hasSearch then
                        local nameLower = pack._lower
                        for j = 1, #searchWords do
                            if not strFind(nameLower, searchWords[j], 1, true) then
                                matches = false
                                break
                            end
                        end
                    end
                    if matches then
                        if animPackFavs[pack._idStr] then
                            fCount = fCount + 1
                            favPacks[fCount] = pack
                        else
                            oCount = oCount + 1
                            otherPacks[oCount] = pack
                        end
                    end
                end

                local sorted = favPacks
                for i = 1, oCount do
                    fCount = fCount + 1
                    sorted[fCount] = otherPacks[i]
                end

                currentFilteredData = sorted
                scrollFrame.CanvasSize = UDim2.new(0, 0, 0, fCount * ITEM_H)
                scrollFrame.CanvasPosition = Vector2.zero
                updateAnimVirtualList(true)
            end

            local function buildList()
                filterList(searchInput.Text)
            end

            scrollFrame:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
                updateAnimVirtualList(false)
            end)
            scrollFrame:GetPropertyChangedSignal("AbsoluteWindowSize"):Connect(function()
                updateAnimVirtualList(true)
            end)

            -- Debounced search: 60ms delay ensures typing is 100% fluid with 0 frame drops
            local searchThread = nil
            searchInput:GetPropertyChangedSignal("Text"):Connect(function()
                if searchThread then
                    task.cancel(searchThread)
                    searchThread = nil
                end
                searchThread = task.delay(0.06, function()
                    searchThread = nil
                    filterList(searchInput.Text)
                end)
            end)

            if not isAlreadyLoaded then
                setLoadingActive(true)
                fetchAnimations(function()
                    setLoadingActive(false)
                    buildList()
                end)
            else
                setLoadingActive(false)
                buildList()
            end
        end)
    end)
end
local function RunUGCEmotes()
	local existing = uiContainer:FindFirstChild("UGCEmotesGui")
		or (playerGui and playerGui:FindFirstChild("UGCEmotesGui"))
	if existing then
		existing.Enabled = not existing.Enabled
		return
	end

	local HttpService = game:GetService("HttpService")
	local ContentProvider = game:GetService("ContentProvider")
	local isfileFn = isfile or (getgenv and getgenv().isfile)
	local readfileFn = readfile or (getgenv and getgenv().readfile)
	local writefileFn = writefile or (getgenv and getgenv().writefile)
	local isfolderFn = isfolder or (getgenv and getgenv().isfolder)
	local makefolderFn = makefolder or (getgenv and getgenv().makefolder)
	local clipFn = setclipboard or toclipboard or (syn and syn.write_clipboard)

	local UGC_DIR = "ugc emotes"
	local FAV_FILE = UGC_DIR .. "/favs.json"
	local SETTINGS_FILE = UGC_DIR .. "/settings.json"
	local LEGACY_FAV_FILE = "clean_ugc_favs.json"

	local function ensureUgcDir()
		if makefolderFn and (not isfolderFn or not isfolderFn(UGC_DIR)) then
			pcall(makefolderFn, UGC_DIR)
		end
	end
	ensureUgcDir()

	local favEmotes = _G.CleanShell_UGCFavs or {}
	_G.CleanShell_UGCFavs = favEmotes
	local ugcSettings = _G.CleanShell_UGCSettings or { speed = 1.0 }
	_G.CleanShell_UGCSettings = ugcSettings
	local resolvedCache = _G.UGC_Resolved_Cache or {}
	_G.UGC_Resolved_Cache = resolvedCache
	_G.CleanShell_BrokenEmotes = nil

	if next(favEmotes) == nil and isfileFn and readfileFn then
		local srcFile = isfileFn(FAV_FILE) and FAV_FILE or (isfileFn(LEGACY_FAV_FILE) and LEGACY_FAV_FILE)
		if srcFile then
			pcall(function()
				local decoded = HttpService:JSONDecode(readfileFn(srcFile))
				if type(decoded) == "table" then
					for k, v in pairs(decoded) do
						if type(k) == "number" then
							favEmotes[tostring(v)] = true
						elseif v == true then
							favEmotes[tostring(k)] = true
						end
					end
				end
			end)
			if srcFile == LEGACY_FAV_FILE and writefileFn then
				pcall(function()
					ensureUgcDir()
					writefileFn(FAV_FILE, HttpService:JSONEncode(favEmotes))
				end)
			end
		end
	end

	if isfileFn and readfileFn and isfileFn(SETTINGS_FILE) then
		pcall(function()
			local decoded = HttpService:JSONDecode(readfileFn(SETTINGS_FILE))
			if type(decoded) == "table" and tonumber(decoded.speed) then
				ugcSettings.speed = math.clamp(tonumber(decoded.speed), 0.1, 5.0)
			end
		end)
	end

	local function saveFavEmotes()
		if writefileFn then
			pcall(function()
				ensureUgcDir()
				writefileFn(FAV_FILE, HttpService:JSONEncode(favEmotes))
			end)
		end
	end

	local function saveUgcSettings()
		if writefileFn then
			pcall(function()
				ensureUgcDir()
				writefileFn(SETTINGS_FILE, HttpService:JSONEncode(ugcSettings))
			end)
		end
	end

	--// Novoline UGCPanel palette & metrics (exact _nv_utilitySurface + panelKit)
	local WHITE       = Color3.new(1, 1, 1)
	local STROKE_COL  = Color3.fromRGB(55, 55, 61)
	local MUTED_TXT   = Color3.fromRGB(150, 150, 156)
	local STOP_ICON   = TEXT_MAIN
	local STAR_GOLD   = Color3.fromRGB(245, 197, 66)
	local STAR_GRAY   = Color3.fromRGB(96, 96, 102)

	local function addStroke(parent, col, thick, trans)
		local s = Instance.new("UIStroke", parent)
		s.Color = col or STROKE_COL
		s.Thickness = thick or 1
		s.Transparency = trans or 0.45
		s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		return s
	end

	local moltoSprites = _G.CleanShell_MoltoSprites or {}
	_G.CleanShell_MoltoSprites = moltoSprites
	local moltoPending = {}

	local function applyMoltoIcon(img, iconName, fallbackId)
		local s = moltoSprites[iconName]
		if s then
			csApplyMoltoSprite(img, s)
			return
		end
		if fallbackId then
			img.Image = fallbackId
		end
		table.insert(moltoPending, { img = img, name = iconName })
	end

	csGetMoltoSprites({ "search-24-filled", "star-24-filled", "copy-24-filled", "chevron-down-24-filled", "stop-24-filled" }, function(sprites)
		for _, entry in ipairs(moltoPending) do
			local s = sprites[entry.name]
			if s then
				csApplyMoltoSprite(entry.img, s)
			elseif entry.name == "star-24-filled" and entry.img and entry.img.Parent then
				local g = entry.img:FindFirstChild("NvGlyph") or Instance.new("TextLabel", entry.img)
				g.Name = "NvGlyph"
				g.BackgroundTransparency = 1
				g.Size = UDim2.fromScale(1, 1)
				g.Font = Enum.Font.GothamBold
				g.TextScaled = true
				g.Text = "★"
				g.TextColor3 = entry.img.ImageColor3
				g.ZIndex = entry.img.ZIndex
				entry.img:GetPropertyChangedSignal("ImageColor3"):Connect(function() g.TextColor3 = entry.img.ImageColor3 end)
			end
		end
		table.clear(moltoPending)
	end)

	local ugcGui = Instance.new("ScreenGui")
	ugcGui.Name = "UGCEmotesGui"
	ugcGui.ResetOnSpawn = false
	ugcGui.DisplayOrder = 55
	ugcGui.IgnoreGuiInset = true
	ugcGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	csProtectGui(ugcGui)

	local PANEL_W, PANEL_H = 280, 472

	local panel = Instance.new("Frame")
	panel.Name = "UGCPanel"
	panel.AnchorPoint = Vector2.new(0.5, 0.5)
	panel.Position = UDim2.fromScale(0.5, 0.48)
	panel.Size = UDim2.fromOffset(PANEL_W, PANEL_H)
	panel.BackgroundColor3 = WHITE
	panel.BackgroundTransparency = 0
	panel.BorderSizePixel = 0
	panel.ClipsDescendants = true
	panel.Parent = ugcGui
	local ugcScale = csAttachResponsiveScale(panel, PANEL_W, PANEL_H, ugcGui)
	csAttachResizable(panel, PANEL_W, PANEL_H, ugcScale, { mode = "scale", saveKey = "UGCEmotes" })
	Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 28)

	local panelGrad = Instance.new("UIGradient", panel)
	panelGrad.Rotation = 90
	panelGrad.Color = ColorSequence.new(Color3.fromRGB(8, 8, 9), Color3.fromRGB(26, 26, 28))
	panelGrad.Transparency = NumberSequence.new(0.08)

	local panelEdge = Instance.new("UIStroke", panel)
	panelEdge.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	panelEdge.Color = WHITE
	panelEdge.Thickness = 1
	panelEdge.Transparency = 0
	pcall(function() panelEdge.BorderStrokePosition = Enum.BorderStrokePosition.Inner end)
	local panelRim = Instance.new("UIGradient", panelEdge)
	panelRim.Rotation = 90
	panelRim.Color = ColorSequence.new(WHITE)
	panelRim.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.84),
		NumberSequenceKeypoint.new(0.5, 0.92),
		NumberSequenceKeypoint.new(1, 0.78),
	})

	-- Title bar (draggable, no text)
	local abBar = Instance.new("Frame")
	abBar.Name = "TitleBar"
	abBar.Size = UDim2.new(1, 0, 0, 42)
	abBar.BackgroundTransparency = 1
	abBar.Parent = panel

	CreateSlideToClose(abBar, function()
		ugcGui.Enabled = false
		csSetTabMinimized("UGCEmotes", "UGC Emotes", "emoji-laugh-24-filled", true, function()
			ugcGui.Enabled = true
		end)
	end, {
		Width = 32,
		Height = 14,
		Position = UDim2.new(1, -20, 0.5, 1),
		AnchorPoint = Vector2.new(1, 0.5),
		ZIndex = 42,
		TrackColor = WHITE,
		TrackTransparency = 0.92,
		StrokeColor = WHITE,
		StrokeTransparency = 0.86,
	})

	-- Touch + Mouse drag
	local dragging, dragStart, startPos = false, Vector2.zero, panel.Position
	abBar.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			if _G.SYNK_IsSlidingToClose or isInteractiveUnderPoint(abBar, input.Position) then
				return
			end
			dragging = true
			dragStart = input.Position
			startPos = panel.Position
			local endConn
			endConn = input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
					if endConn then endConn:Disconnect() end
				end
			end)
		end
	end)
	trackConn(UserInputService.InputChanged:Connect(function(input)
		if not dragging or _G.SYNK_IsSlidingToClose then return end
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			local delta = input.Position - dragStart
			if delta.Magnitude >= 4 then
				panel.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
			end
		end
	end))

	-- Body
	local ugcBody = Instance.new("Frame")
	ugcBody.Name = "Body"
	ugcBody.Size = UDim2.new(1, -28, 1, -66)
	ugcBody.Position = UDim2.new(0, 14, 0, 50)
	ugcBody.BackgroundTransparency = 1
	ugcBody.Parent = panel

	-- Search + Stop row
	local searchPill = Instance.new("Frame")
	searchPill.Size = UDim2.new(1, -92, 0, 36)
	searchPill.Position = UDim2.fromOffset(0, 0)
	searchPill.BackgroundColor3 = WHITE
	searchPill.BackgroundTransparency = 0.93
	searchPill.BorderSizePixel = 0
	searchPill.Parent = ugcBody
	Instance.new("UICorner", searchPill).CornerRadius = UDim.new(1, 0)

	local searchIcon = Instance.new("ImageLabel")
	searchIcon.Size = UDim2.fromOffset(15, 15)
	searchIcon.Position = UDim2.new(0, 12, 0.5, 0)
	searchIcon.AnchorPoint = Vector2.new(0, 0.5)
	searchIcon.BackgroundTransparency = 1
	searchIcon.ImageColor3 = MUTED_TXT
	searchIcon.ScaleType = Enum.ScaleType.Fit
	searchIcon.Parent = searchPill
	applyMoltoIcon(searchIcon, "search-24-filled", "rbxassetid://10734943674")

	local searchBox = Instance.new("TextBox")
	searchBox.Size = UDim2.new(1, -38, 1, 0)
	searchBox.Position = UDim2.new(0, 32, 0, 0)
	searchBox.BackgroundTransparency = 1
	searchBox.PlaceholderText = "Search name or ID"
	searchBox.PlaceholderColor3 = MUTED_TXT
	searchBox.Font = Enum.Font.GothamMedium
	searchBox.TextSize = 12
	searchBox.TextColor3 = TEXT_MAIN
	searchBox.TextXAlignment = Enum.TextXAlignment.Left
	searchBox.ClearTextOnFocus = false
	searchBox.Text = ""
	searchBox.Parent = searchPill

	local stopBtn = Instance.new("TextButton")
	stopBtn.Size = UDim2.fromOffset(84, 36)
	stopBtn.Position = UDim2.new(1, 0, 0, 0)
	stopBtn.AnchorPoint = Vector2.new(1, 0)
	stopBtn.BackgroundColor3 = Color3.fromRGB(62, 20, 24)
	stopBtn.BackgroundTransparency = 0
	stopBtn.BorderSizePixel = 0
	stopBtn.AutoButtonColor = false
	stopBtn.Text = ""
	stopBtn.Parent = ugcBody
	Instance.new("UICorner", stopBtn).CornerRadius = UDim.new(0, 18)

	local stopIcon = Instance.new("ImageLabel")
	stopIcon.Size = UDim2.fromOffset(16, 16)
	stopIcon.Position = UDim2.fromOffset(14, 10)
	stopIcon.BackgroundTransparency = 1
	stopIcon.ImageColor3 = Color3.fromRGB(255, 96, 96)
	stopIcon.ScaleType = Enum.ScaleType.Fit
	stopIcon.Parent = stopBtn
	applyMoltoIcon(stopIcon, "stop-24-filled", nil)

	local stopLbl = Instance.new("TextLabel")
	stopLbl.Size = UDim2.new(1, -50, 1, 0)
	stopLbl.Position = UDim2.fromOffset(38, 0)
	stopLbl.BackgroundTransparency = 1
	stopLbl.Font = Enum.Font.GothamBold
	stopLbl.TextSize = 13
	stopLbl.TextColor3 = TEXT_MAIN
	stopLbl.TextXAlignment = Enum.TextXAlignment.Left
	stopLbl.Text = "Stop"
	stopLbl.Parent = stopBtn

	-- Chips: All / Favourites
	local function makeChip(text, xPos, w)
		local btn = Instance.new("TextButton")
		btn.Size = UDim2.fromOffset(w, 28)
		btn.Position = UDim2.fromOffset(xPos, 46)
		btn.BackgroundColor3 = WHITE
		btn.BackgroundTransparency = 0.92
		btn.BorderSizePixel = 0
		btn.AutoButtonColor = false
		btn.Font = Enum.Font.GothamBold
		btn.TextSize = 12
		btn.TextColor3 = TEXT_MAIN
		btn.Text = text
		btn.Parent = ugcBody
		Instance.new("UICorner", btn).CornerRadius = UDim.new(1, 0)
		local s = addStroke(btn, STROKE_COL, 1, 0.55)
		return btn, s
	end

	local allChip, allChipStroke = makeChip("All", 0, 60)
	local favChip, favChipStroke = makeChip("Favourites", 66, 92)

	-- List card
	local listCard = Instance.new("Frame")
	listCard.Size = UDim2.new(1, 0, 1, -146)
	listCard.Position = UDim2.fromOffset(0, 82)
	listCard.BackgroundColor3 = WHITE
	listCard.BackgroundTransparency = 0.955
	listCard.BorderSizePixel = 0
	listCard.ClipsDescendants = true
	listCard.Parent = ugcBody
	Instance.new("UICorner", listCard).CornerRadius = UDim.new(0, 14)

	-- Novoline glassSlider speed bar below listCard (no text, glass pointer + 1.0x lock)
	local emoteSpeed = tonumber(ugcSettings.speed) or 1.0
	local MIN_SPD, MAX_SPD = 0.1, 5.0
	local TRACK_H = 10
	local THUMB = Vector2.new(30, 18)
	local HELD = Vector2.new(36, 20)
	local HOLD = TweenInfo.new(0.3, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
	local MOVE = TweenInfo.new(0.14, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	local JUMP = TweenInfo.new(0.3, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)

	local speedCard = Instance.new("Frame")
	speedCard.Size = UDim2.new(1, 0, 0, 44)
	speedCard.Position = UDim2.new(0, 0, 1, -44)
	speedCard.BackgroundColor3 = WHITE
	speedCard.BackgroundTransparency = 0.955
	speedCard.BorderSizePixel = 0
	speedCard.Parent = ugcBody
	Instance.new("UICorner", speedCard).CornerRadius = UDim.new(0, 14)

	local sliderTrack = Instance.new("Frame")
	sliderTrack.Name = "Track"
	sliderTrack.AnchorPoint = Vector2.new(0, 0.5)
	sliderTrack.Position = UDim2.new(0, 14, 0.5, 0)
	sliderTrack.Size = UDim2.new(1, -28, 0, TRACK_H)
	sliderTrack.BackgroundColor3 = WHITE
	sliderTrack.BackgroundTransparency = 0.88
	sliderTrack.BorderSizePixel = 0
	sliderTrack.ZIndex = 22
	sliderTrack.Parent = speedCard
	Instance.new("UICorner", sliderTrack).CornerRadius = UDim.new(1, 0)

	local defaultR = (1.0 - MIN_SPD) / (MAX_SPD - MIN_SPD)
	local defaultTick = Instance.new("Frame")
	defaultTick.Name = "DefaultTick"
	defaultTick.AnchorPoint = Vector2.new(0.5, 0.5)
	defaultTick.Position = UDim2.new(defaultR, THUMB.X / 2 - defaultR * THUMB.X, 0.5, 0)
	defaultTick.Size = UDim2.new(0, 2, 1, 4)
	defaultTick.BackgroundColor3 = WHITE
	defaultTick.BackgroundTransparency = 0.55
	defaultTick.BorderSizePixel = 0
	defaultTick.ZIndex = 23
	defaultTick.Parent = sliderTrack
	Instance.new("UICorner", defaultTick).CornerRadius = UDim.new(1, 0)

	local sliderFill = Instance.new("Frame")
	sliderFill.Name = "Fill"
	sliderFill.BackgroundColor3 = WHITE
	sliderFill.BorderSizePixel = 0
	sliderFill.ZIndex = 23
	sliderFill.Parent = sliderTrack
	Instance.new("UICorner", sliderFill).CornerRadius = UDim.new(1, 0)
	local fillGrad = Instance.new("UIGradient", sliderFill)
	fillGrad.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.78),
		NumberSequenceKeypoint.new(1, 0),
	})

	local sliderKnob = Instance.new("Frame")
	sliderKnob.Name = "Thumb"
	sliderKnob.AnchorPoint = Vector2.new(0.5, 0.5)
	sliderKnob.Size = UDim2.fromOffset(THUMB.X, THUMB.Y)
	sliderKnob.BackgroundColor3 = WHITE
	sliderKnob.BackgroundTransparency = 0
	sliderKnob.BorderSizePixel = 0
	sliderKnob.ZIndex = 24
	sliderKnob.Parent = sliderTrack
	Instance.new("UICorner", sliderKnob).CornerRadius = UDim.new(1, 0)

	local knobRim = Instance.new("UIStroke", sliderKnob)
	knobRim.Color = WHITE
	knobRim.Thickness = 1
	knobRim.Transparency = 1
	knobRim.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

	local sliderHit = Instance.new("TextButton")
	sliderHit.Name = "Adjust"
	sliderHit.Text = ""
	sliderHit.BackgroundTransparency = 1
	sliderHit.AutoButtonColor = false
	sliderHit.AnchorPoint = Vector2.new(0.5, 0.5)
	sliderHit.Position = UDim2.fromScale(0.5, 0.5)
	sliderHit.Size = UDim2.new(1, THUMB.X, 0, 32)
	sliderHit.ZIndex = 25
	sliderHit.Parent = sliderTrack

	local emptyLabel = Instance.new("TextLabel")
	emptyLabel.Size = UDim2.new(1, -32, 0, 40)
	emptyLabel.Position = UDim2.fromOffset(16, 16)
	emptyLabel.BackgroundTransparency = 1
	emptyLabel.Font = Enum.Font.GothamMedium
	emptyLabel.TextSize = 12
	emptyLabel.TextColor3 = MUTED_TXT
	emptyLabel.TextXAlignment = Enum.TextXAlignment.Left
	emptyLabel.TextWrapped = true
	emptyLabel.Text = "No favourites yet. Tap the star on an emote to add it."
	emptyLabel.Visible = false
	emptyLabel.ZIndex = 22
	emptyLabel.Parent = listCard

	local scroll = Instance.new("ScrollingFrame")
	scroll.Size = UDim2.new(1, -12, 1, -20)
	scroll.Position = UDim2.new(0, 6, 0, 10)
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.ScrollBarThickness = 0
	scroll.ScrollBarImageTransparency = 1
	scroll.TopImage = ""
	scroll.MidImage = ""
	scroll.BottomImage = ""
	scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
	scroll.ZIndex = 21
	scroll.Parent = listCard

	scroll.ClipsDescendants = true

	--// SYNK UGC Emotes 3-Engine Playback Method
	local currentAnimTrack = nil
	local currentEmoteId = nil

	local heldSpeed, slidingSpeed, speedPointer = false, false, nil

	local function setKnobHeld(on)
		local sz = on and HELD or THUMB
		TweenService:Create(sliderKnob, HOLD, { Size = UDim2.fromOffset(sz.X, sz.Y), BackgroundTransparency = on and 0.72 or 0 }):Play()
		TweenService:Create(knobRim, HOLD, { Transparency = on and 0.3 or 1 }):Play()
	end

	local function renderSpeedSlider(info)
		local r = (emoteSpeed - MIN_SPD) / (MAX_SPD - MIN_SPD)
		local hw = heldSpeed and HELD.X or THUMB.X
		local off = hw / 2 - r * hw
		local fillGoal = { Size = UDim2.new(r, off, 1, 0) }
		local thumbGoal = { Position = UDim2.new(r, off, 0.5, 0) }
		if info then
			TweenService:Create(sliderFill, info, fillGoal):Play()
			TweenService:Create(sliderKnob, info, thumbGoal):Play()
		else
			sliderFill.Size = fillGoal.Size
			sliderKnob.Position = thumbGoal.Position
		end
	end

	local wasLockedDefault = true
	local function setEmoteSpeed(v, info)
		local snapped = math.clamp(math.floor(v * 10 + 0.5) / 10, MIN_SPD, MAX_SPD)
		if snapped == emoteSpeed then return end
		emoteSpeed = snapped
		renderSpeedSlider(info)
		if emoteSpeed == 1.0 and not wasLockedDefault then
			wasLockedDefault = true
			sliderFill.BackgroundTransparency = 0.35
			TweenService:Create(sliderFill, HOLD, { BackgroundTransparency = 0 }):Play()
		elseif emoteSpeed ~= 1.0 then
			wasLockedDefault = false
		end
		if currentAnimTrack then
			pcall(function() currentAnimTrack:AdjustSpeed(emoteSpeed) end)
		end
		local char = player.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local animator = hum and hum:FindFirstChildOfClass("Animator")
		if animator and currentEmoteId then
			for _, tr in ipairs(animator:GetPlayingAnimationTracks()) do
				if tr.Name == "UGCEmoteTrack" then
					pcall(function() tr:AdjustSpeed(emoteSpeed) end)
				end
			end
		end
	end

	local function updateSpeedFromX(x, info)
		local w, hw = sliderTrack.AbsoluteSize.X, sliderKnob.AbsoluteSize.X
		if w <= hw then return end
		local r = math.clamp((x - sliderTrack.AbsolutePosition.X - hw / 2) / (w - hw), 0, 1)
		local raw = MIN_SPD + r * (MAX_SPD - MIN_SPD)
		-- Magnetic snap/lock detent at default 1.0x
		if math.abs(raw - 1.0) <= 0.22 then
			raw = 1.0
		end
		setEmoteSpeed(raw, info or MOVE)
	end

	local function stopSpeedDrag()
		if not slidingSpeed then return end
		slidingSpeed, speedPointer, heldSpeed = false, nil, false
		setKnobHeld(false)
		renderSpeedSlider(HOLD)
		ugcSettings.speed = emoteSpeed
		saveUgcSettings()
	end

	sliderHit.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			slidingSpeed, speedPointer, heldSpeed = true, input, true
			setKnobHeld(true)
			updateSpeedFromX(input.Position.X, JUMP)
			renderSpeedSlider(HOLD)
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if not slidingSpeed then return end
		if input == speedPointer or (speedPointer and speedPointer.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement) then
			updateSpeedFromX(input.Position.X)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input == speedPointer or (speedPointer and speedPointer.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseButton1) then
			stopSpeedDrag()
		end
	end)
	renderSpeedSlider(nil)

	local function stopAllEmotes()
		if currentAnimTrack then
			pcall(function() currentAnimTrack:Stop(0.1) end)
			currentAnimTrack = nil
		end
		currentEmoteId = nil
		local char = player.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local animator = hum and hum:FindFirstChildOfClass("Animator")
		if animator then
			for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
				if track.Name == "UGCEmoteTrack" then
					pcall(function() track:Stop(0.1) end)
				end
			end
		end
	end
	stopBtn.Activated:Connect(stopAllEmotes)

	local function resolveEmoteToAnimationId(emoteId)
		local key = tostring(emoteId)
		if resolvedCache[key] then return resolvedCache[key] end

		local resolved = nil
		local s, objs = pcall(function() return game:GetObjects("rbxassetid://" .. key) end)
		if s and objs and #objs > 0 then
			for _, item in ipairs(objs) do
				if item:IsA("Animation") and item.AnimationId ~= "" then
					resolved = item.AnimationId
					break
				end
				for _, desc in ipairs(item:GetDescendants()) do
					if desc:IsA("Animation") and desc.AnimationId ~= "" then
						resolved = desc.AnimationId
						break
					end
				end
				if resolved then break end
			end
			for _, item in ipairs(objs) do pcall(function() item:Destroy() end) end
		end

		if not resolved or resolved == "" then
			resolved = "rbxassetid://" .. key
		end
		resolvedCache[key] = resolved
		return resolved
	end

	local function playEmote(emoteId, emoteName)
		local char = player.Character
		if not char then return end
		local hum = char:FindFirstChildOfClass("Humanoid")
		if not hum then return end
		local animator = hum:FindFirstChildOfClass("Animator") or Instance.new("Animator", hum)

		stopAllEmotes()
		currentEmoteId = tostring(emoteId)

		-- Helper to bind & lock speed on a playing emote track (zero-polling, event-driven)
		local function bindEmoteTrack(tr, reqId)
			tr.Name = "UGCEmoteTrack"
			tr.Priority = Enum.AnimationPriority.Action4
			tr.Looped = true
			pcall(function() tr:AdjustSpeed(emoteSpeed) end)
			currentAnimTrack = tr
			local spdConn
			spdConn = tr:GetPropertyChangedSignal("Speed"):Connect(function()
				if currentAnimTrack == tr and currentEmoteId == reqId and math.abs(tr.Speed - emoteSpeed) > 0.01 then
					pcall(function() tr:AdjustSpeed(emoteSpeed) end)
				end
			end)
			task.delay(0.05, function()
				if currentAnimTrack == tr and currentEmoteId == reqId then
					pcall(function() tr:AdjustSpeed(emoteSpeed) end)
				end
			end)
			tr.Stopped:Connect(function()
				if spdConn then spdConn:Disconnect() spdConn = nil end
				if currentAnimTrack == tr then
					currentAnimTrack = nil
					currentEmoteId = nil
				end
			end)
		end

		-- Engine 1: Native PlayEmoteAndGetAnimTrackById
		local track = nil
		local numId = tonumber(emoteId)
		local reqId = tostring(emoteId)
		if numId and numId > 0 then
			pcall(function()
				track = hum:PlayEmoteAndGetAnimTrackById(numId)
			end)
		end

		if track and typeof(track) == "Instance" and track:IsA("AnimationTrack") then
			if track.Length <= 0 then
				local t0 = os.clock()
				repeat task.wait(0.03) until track.Length > 0 or (os.clock() - t0) > 0.25 or currentEmoteId ~= reqId
			end
			if currentEmoteId ~= reqId then
				pcall(function() track:Stop(0) end)
				return
			end
			if track.Length > 0 then
				bindEmoteTrack(track, reqId)
				return
			else
				pcall(function() track:Stop(0) end)
			end
		end

		-- Engine 2: Asset Tree Resolution via GetObjects & Animator Load
		task.spawn(function()
			local currentReqId = reqId
			local rawAnimId = resolveEmoteToAnimationId(emoteId)
			local anim = Instance.new("Animation")
			anim.Name = "UGCEmoteAnimation"
			anim.AnimationId = rawAnimId

			local ok, loaded = pcall(function() return animator:LoadAnimation(anim) end)
			if currentEmoteId ~= currentReqId then
				if ok and loaded then pcall(function() loaded:Destroy() end) end
				return
			end

			if ok and loaded then
				loaded:Play(0.1, 1, emoteSpeed)
				bindEmoteTrack(loaded, currentReqId)
			else
				-- Engine 3: Fallback Native PlayEmote
				currentEmoteId = currentReqId
				pcall(function()
					hum:PlayEmote(tostring(emoteName or emoteId))
				end)
				task.delay(0.1, function()
					if currentEmoteId == currentReqId and animator then
						for _, tr in ipairs(animator:GetPlayingAnimationTracks()) do
							if tr.Priority == Enum.AnimationPriority.Action or tr.Name == "Emote" or tr.Name == "UGCEmoteTrack" then
								bindEmoteTrack(tr, currentReqId)
								break
							end
						end
					end
				end)
			end
		end)
	end

	trackConn(player.CharacterAdded:Connect(function()
		currentAnimTrack = nil
		currentEmoteId = nil
	end))

	--// Novoline curated emotes list
		local emotesList = {
{name = "Salute", id = 3360689775},
{name = "Applaud", id = 5915779043},
{name = "Tilt", id = 3360692915},
{name = "Yungblud Happier Jump", id = 15610015346},
{name = "Baby Queen - Bouncy Twirl", id = 14353423348},
{name = "Baby Queen - Face Frame", id = 14353421343},
{name = "Godlike", id = 3823158750},
{name = "KATSEYE - Touch", id = 139021427684680},
{name = "Biblically Accurate Emote", id = 133596366979822},
{name = "Rambunctious", id = 108128682361404},
{name = "Moon Walk", id = 79127989560307},
{name = "Bored", id = 5230661597},
{name = "Baby Queen - Strut", id = 14353425085},
{name = "d4vd - Backflip", id = 15694504637},
{name = "[Original] It's Gangnam Style!", id = 104142334418357},
{name = "Mae Stephens - Piano Hands", id = 16553249658},
{name = "Alo Yoga Pose - Lotus Position", id = 12507097350},
{name = "Cuco - Levitate", id = 15698511500},
{name = "Sleep", id = 4689362868},
{name = "Floating on clouds", id = 111426928948833},
{name = "The Weeknd Starboy Strut", id = 130245358716273},
{name = "Secret Handshake Dance", id = 120642514156293},
{name = "Victory Dance", id = 15506503658},
{name = "Shy", id = 3576717965},
{name = "Nyan Nyan!", id = 73796726960568},
{name = "Kicking Feet Sit", id = 78758922757947},
{name = "/e fly", id = 93511411593120},
{name = "R15 Death (Accurate)", id = 114899970878842},
{name = "Hero Landing", id = 5104377791},
{name = "Floss Dance", id = 5917570207},
{name = "Xaviersobased Emote", id = 131763631172236},
{name = "California Girl Dance", id = 132074413582912},
{name = "Olivia Rodrigo Head Bop", id = 15554010118},
{name = "Bubbly Sit", id = 112758073578333},
{name = "Monkey", id = 3716636630},
{name = "Onion", id = 123015710605336},
{name = "Curtsy", id = 4646306583},
{name = "Caramell", id = 85936805522788},
{name = "TWICE Feel Special", id = 14900153406},
{name = "Deltarune - Tenna Dance", id = 102492229412911},
{name = "Flopping Fish", id = 133142324349281},
{name = "Frosty Flair - Tommy Hilfiger", id = 10214406616},
{name = "Cute crouch", id = 120224229260879},
{name = "Festive Dance", id = 15679955281},
{name = "Sad", id = 4849502101},
{name = "V Pose - Tommy Hilfiger", id = 10214418283},
{name = "Garry's Dance", id = 92853367837757},
{name = "Make You Mine", id = 104485625389237},
{name = "Phut On", id = 139830733782518},
{name = "Tank Transformation", id = 132382355371060},
{name = "Scenario - LOVE SCENARIO", id = 103046131635200},
{name = "Bone Chillin' Bop", id = 15123050663},
{name = "Shattered", id = 124305244640379},
{name = "how did he hit every beat", id = 134311528115559},
{name = "Elton John - Heart Shuffle", id = 17748346932},
{name = "Quiet Waves", id = 7466046574},
{name = "Caramell Dansen", id = 96557878503341},
{name = "Dead", id = 139859849852362},
{name = "HUGO Let's Drive!", id = 17360720445},
{name = "Skibidi Toilet - Titan Speakerman Laser Spin", id = 103102322875221},
{name = "Shrug", id = 3576968026},
{name = "Gangnam Style", id = 130998336536045},
{name = "Helicopter Spin", id = 84555218084038},
{name = "Popular", id = 71302743123422},
{name = "DearALICE - Ariana", id = 133765015173412},
{name = "2 Phut Hon Dance", id = 115319301809339},
{name = "Be Not Afraid", id = 70635223083942},
{name = "Sturdy Dance - Ice Spice", id = 17746270218},
{name = "griddy", id = 129149402922241},
{name = "Hello", id = 3576686446},
{name = "Gangnam Style", id = 113547795536875},
{name = "Sit", id = 126614732606871},
{name = "Greatest", id = 3762654854},
{name = "HIPMOTION - Amaarae", id = 16572756230},
{name = "Sol de Janeiro - Samba", id = 16276506814},
{name = "Point2", id = 3576823880},
{name = "Family Man Death Pose", id = 78459263478161},
{name = "TWICE LIKEY", id = 14900151704},
{name = "Stadium", id = 3360686498},
{name = "Nicki Minaj Starships", id = 15571540519},
{name = "Cower", id = 4940597758},
{name = "Elton John - Elevate", id = 11394056822},
{name = "Virtual Singer Dance", id = 117734400993750},
{name = "Teto Territory", id = 97263450325496},
{name = "Haha", id = 4102315500},
{name = "Chappell Roan HOT TO GO!", id = 79312439851071},
{name = "Electro Swing", id = 105851216004006},
{name = "Mesmerizer", id = 92707348383277},
{name = "Deltarune - Tenna Swing Dance", id = 103139492736941},
{name = "Nicki Minaj Boom Boom Boom", id = 15571538346},
{name = "Olivia Rodrigo Fall Back to Float", id = 15554016057},
{name = "Floating", id = 70615023659736},
{name = "/e hidden animation", id = 136740085081295},
{name = "Helicopter", id = 119431985170060},
{name = "No-Clip/Speed Glitch", id = 87141651594092},
{name = "Beauty Touchdown", id = 16303091119},
{name = "Dizzy", id = 3934986896},
{name = "rolling crybaby", id = 130726889233022},
{name = "Elton John - Heart Skip", id = 11309263077},
{name = "Emote Loading. Please Wait... spinning Robloxian", id = 84511772437190},
{name = "Baby Queen - Air Guitar & Knee Slide", id = 14353417553},
{name = "Paris Hilton - Sliving For The Groove", id = 15392927897},
{name = "TWICE Takedown pt 1 from Kpop Demon Hunters", id = 94796833553521},
{name = "peter griffin death pose", id = 120437019363089},
{name = "Flex Walk", id = 15506506103},
{name = "Proud to be Expendable - Pressure", id = 90608224567833},
{name = "Team USA Breaking Emote", id = 18526338976},
{name = "Default Dance", id = 99818263438846},
{name = "Dani's Gangnam Style", id = 103197720369544},
{name = "TV Time Dance", id = 75017857395637},
{name = "Fashion Roadkill", id = 73683655527605},
{name = "Paris Hilton - Iconic IT-Grrrl", id = 15392932768},
{name = "Thanos Happy Jump - Squid Game", id = 82217023310738},
{name = "Possessed", id = 102610758906338},
{name = "Rat Dance", id = 95323795166399},
{name = "Gangnam Style", id = 127562607220778},
{name = "Helicopter", id = 129132611803602},
{name = "Dia Delicia Dance", id = 82345302788133},
{name = "Paris Hilton - Checking My Angles", id = 15392937495},
{name = "Zombie", id = 4212496830},
{name = "Best Mates EMOTE [LIMITED]", id = 113016438012253},
{name = "[Aura Farm] Wall Lean Idle", id = 110537281410647},
{name = "ILLIT - Magnetic", id = 92903522317071},
{name = "It's TV Time!", id = 122899100558551},
{name = "Rambunctious", id = 75528418031928},
{name = "Gojo Floating", id = 103040723950430},
{name = "Kickn around", id = 70788193750089},
{name = "High Wave", id = 5915776835},
{name = "Jojo", id = 84195923658292},
{name = "[ Limited]  HEADLESS EMOTE", id = 110731335896907},
{name = "Hip Bounce", id = 139271706064778},
{name = "Happy", id = 4849499887},
{name = "M3GAN's Dance", id = 127271798262177},
{name = "ONCE HOP HOP!", id = 104304182344567},
{name = "TWICE Takedown pt 2 from KPop Demon Hunters", id = 85623000473425},
{name = "Pickle Rick Dance", id = 84067050907557},
{name = "Caramelldansen", id = 86982022610765},
{name = "Im Talm Bout Innit", id = 117301403779781},
{name = "Maraschino Step", id = 84822284410814},
{name = "Laying Down - Daydreaming", id = 89174456614428},
{name = "OH WHO IS YOU", id = 91023138078288},
{name = "Prince Of Egypt Dance / What You Want", id = 107978036345855},
{name = "Golden Freddy Pose", id = 71363859760586},
{name = "Default Dance OG", id = 80877772569772},
{name = "HEADLESS HOOPER", id = 80436375269036},
{name = "Sit", id = 93262662842394},
{name = "6 7 Transformation", id = 75703899901487},
{name = "Stray Kids Walkin On Water", id = 100773414188482},
{name = "Become A Car!", id = 131544122623505},
{name = "Death Pose", id = 99005087791705},
{name = "MM2 Fake Dead", id = 132384701706046},
{name = "Discombobulated", id = 129916107176034},
{name = "Angry Stomp", id = 88598010609888},
{name = "xavier so based emote", id = 132508867759412},
{name = "Hide", id = 121167704249654},
{name = "Floating Human Spinner (LIMITED)", id = 137873580964093},
{name = "Belly Dance", id = 76700167742736},
{name = "levitate", id = 87826892596287},
{name = "Fake Dead (Troll Emote)", id = 70972410468289},
{name = "Young-hee Head Spin - Squid Game", id = 134615135651900},
{name = "Tommy - Archer", id = 13823339506},
{name = "IShowSpeed Dance", id = 109755476052324},
{name = "Skibidi", id = 124828909173982},
{name = "Fast Hands", id = 4272351660},
{name = "Speed Glitch+", id = 137006085779408},
{name = "Weird Spin", id = 89633087256727},
{name = "Fake Death (BEST)", id = 125032357496729},
{name = "Hug", id = 81177294287826},
{name = "P.B.J.T.", id = 88721672617892},
{name = "Xaviersobased Jig", id = 121259524934987},
{name = "PARROT PARTY DANCE", id = 121067808279598},
{name = "Show Dem Wrists - KSI", id = 7202898984},
{name = "Macarena", id = 120377619472998},
{name = "Jumping Wave", id = 4940602656},
{name = "Torture Dance", id = 94663026124741},
{name = "Get Sturdy", id = 120896030393583},
{name = "Sponge Dance", id = 137261874619072},
{name = "Plane", id = 119746055344304},
{name = "Cute Laying Down", id = 78620443286892},
{name = "Pose for the Pic", id = 108922782921118},
{name = "Heart Hands Pose 3.0", id = 131221550165951},
{name = "Caramel Hip Sway", id = 119454955259757},
{name = "Wake Up Call - KSI", id = 7202900159},
{name = "Griddy", id = 79752538807060},
{name = "head spin", id = 140466682449054},
{name = "Cute Sit", id = 96405718067779},
{name = "Power Blast", id = 4849497510},
{name = "Blue Shirt Guy Dancing", id = 89413575288931},
{name = "Aura Farm", id = 112924687333965},
{name = "Car Transformation", id = 100782362883099},
{name = "Space Dance", id = 102323907950469},
{name = "The Old Jitterbug", id = 110521067391235},
{name = "Druski Shuffle", id = 111304332281521},
{name = "Soda Pop - Saja Boys", id = 133600250245899},
{name = "Rasputin  Boney M.", id = 133477296392756},
{name = "[Aura Farm] Sit Idle", id = 122949892043249},
{name = "Jackpot Groove", id = 82739386299071},
{name = "Dreamer", id = 80422524668416},
{name = "Subject Three / AI Cat Chinese Dance", id = 97968838104258},
{name = "Macarena", id = 91274761264433},
{name = "Bodybuilder", id = 3994130516},
{name = "Dolphin Dance", id = 5938365243},
{name = "Jumpstyle", id = 99563839802389},
{name = "Caramelldansen", id = 85361710130557},
{name = "Ishowspeed shake", id = 74646784680842},
{name = "Beckon", id = 5230615437},
{name = "Magical Pose", id = 135489824748823},
{name = "Rat Dance", id = 98603994713783},
{name = "Baby Queen - Dramatic Bow", id = 14353419229},
{name = "Floating", id = 84052327668385},
{name = "Spin my Head", id = 97999370392804},
{name = "Rat Dance", id = 94319114655768},
{name = "Mr. Ant Tennas Dance - DELTARUNE", id = 86849720336961},
{name = "Die Lit!", id = 124754178569693},
{name = "Helicopter", id = 80544397800234},
{name = "MONSTER MASH", id = 100532972764499},
{name = "What You Want", id = 88922397617835},
{name = "Garry's Dance", id = 115810068374896},
{name = "Human Snake", id = 75842745124834},
{name = "Hakari Dance", id = 94451497143711},
{name = "Saja Boy Pose - Jinu", id = 73556976257737},
{name = "PROXIMA", id = 81390693780805},
{name = "Mini Kong", id = 17000058939},
{name = "BlockyKick Dance", id = 97629500912487},
{name = "Griddy", id = 112949099442762},
{name = "Jinu Pose - Saja Boys", id = 130641944883645},
{name = "Dep", id = 108474079699304},
{name = "Line Dance", id = 4049646104},
{name = "criss cross sit", id = 91423783304464},
{name = "[] Chill Sit", id = 90524692306889},
{name = "Rock n Roll", id = 15506496093},
{name = "GAG IT DEATH DROP", id = 134737246939931},
{name = "I'm Going To Die Here - Pressure", id = 128658037413893},
{name = "Relaxed Sit", id = 99568437064777},
{name = "Stargazing", id = 83018514370428},
{name = "ALTGO - Couldnt Care Less", id = 92859581691366},
{name = "Casual Sit", id = 94534169345613},
{name = "Paris Hilton Sanasa", id = 16126526506},
{name = "Caramel dance", id = 140037329261678},
{name = "Go Mufasa", id = 94118707925458},
{name = "Dani's BIRDBRAIN", id = 105730788757021},
{name = "Koto Nai Meme Dance", id = 91927498467600},
{name = "Hide Hidden Box Invisible Camo Emote Small tiny", id = 117450501566142},
{name = "Baby Dance", id = 4272484885},
{name = "Oppa Gangnam Style", id = 88024974500195},
{name = "Boxing Punch - KSI", id = 7202896732},
{name = "Watching silly videos (Or texting)", id = 128792127841374},
{name = "xavier so based dance", id = 87756443172440},
{name = "BirdBrain Teto", id = 116770268279002},
{name = "Hiding Human Box", id = 124935873390035},
{name = "Kicking Feet And Blushing", id = 94121796810251},
{name = "Hood Dance", id = 91945243106968},
{name = "Rolling Stones Guitar Strum", id = 18148839527},
{name = "Confused", id = 4940592718},
{name = "Sidekicks - George Ezra", id = 10370922566},
{name = "JUMP K-POP Dance Choreo", id = 111481711726876},
{name = "Big Papa Squat", id = 114443541753616},
{name = "Cursed Floating Rotating Head", id = 96927087453178},
{name = "Cute Lie", id = 114695623925996},
{name = "24 Hour Cinderella", id = 82407315928589},
{name = "What You Want", id = 100576647621125},
{name = "cute sit", id = 131875333242836},
{name = "Fashionable", id = 3576745472},
{name = "Otsukare Summer Dance", id = 79681561839536},
{name = "[BEST] Orange Justice", id = 133160900449608},
{name = "Ay-Yo Dance Move - NCT 127", id = 12804173616},
{name = "Cute Feet Kicks", id = 131643212415034},
{name = "SUMMER DANCE", id = 138929851868463},
{name = "[CUTE] Kayah's Pose", id = 124031351335869},
{name = "Elton John - Rock Out", id = 11753545334},
{name = "what happened bro", id = 137987340488409},
{name = "Territory", id = 114428584463004},
{name = "[HOT] Caramelldansen", id = 119868674917432},
{name = "Fastest Speedster Run", id = 133948663586698},
{name = "RAT DANCE", id = 133461102795137},
{name = "Tenna's Cabbage Dance", id = 140406175549428},
{name = "head walks away", id = 109664116234926},
{name = "MM2 Sit Emote", id = 103323241937359},
{name = "Head Banger", id = 81621254772462},
{name = "Shy Cute Pose", id = 133999268647970},
{name = "Im a mystery", id = 110833764398565},
{name = "Gojo Honored One", id = 121643381580730},
{name = "ISHOWSPEED DANCE", id = 82664964457620},
{name = "kawaii magical girl kpop idle pose", id = 126228947948058},
{name = "Jawny - Stomp", id = 16392120020},
{name = "Playing Dead", id = 131499177714385},
{name = "cute kawaii girly idle pose 2", id = 90831367043789},
{name = "Griffin Fall", id = 82749804870046},
{name = "Floating Relaxation", id = 78085025505710},
{name = "Ballroom Dance", id = 127507691649322},
{name = "Cute Kpop Poses", id = 90929823390861},
{name = "Candy Emote", id = 75773776265985},
{name = "Snow angels", id = 135922662345048},
{name = "Samba", id = 6869813008},
{name = "Folding, Hide [Animated]", id = 124481227791432},
{name = "Default Dance", id = 78792474294700},
{name = "Rock On", id = 5915782672},
{name = "Elevation", id = 134928834792631},
{name = "L Dance", id = 140333668677501},
{name = "cat loaf", id = 70978791982917},
{name = "Peter Griffin Pose (Family Guy Death Pose)", id = 134521545276284},
{name = "Beat Da Koto Nai", id = 130655908439646},
{name = "Proxima Creatura", id = 76503754262527},
{name = "talmbout INNIT", id = 78164771288203},
{name = "Torture Dance", id = 81780730637211},
{name = "Falling back Death", id = 99565933541178},
{name = "Popular", id = 76080208205057},
{name = "Wall Lean", id = 88969192102242},
{name = "Company Dance", id = 84061944625677},
{name = "Skinwalker", id = 82761302670038},
{name = "Macarena", id = 73946479113094},
{name = "Bring it around", id = 77975534812454},
{name = "Cute Anime Bouncy Dance", id = 107091254142209},
{name = "Jackpot Dance", id = 81005824258133},
{name = "Shimmer (ORIGINAL)", id = 114092281019046},
{name = "Cat Dance", id = 85051384683771},
{name = "Mr. Skier", id = 124664935927071},
{name = "Honored One", id = 128800625861321},
{name = "Caffeinated", id = 99453823712550},
{name = "Snoop Dance", id = 107012521566800},
{name = "Celebrate", id = 3994127840},
{name = "Unemployment Dance", id = 96847244958186},
{name = "Do That Thang", id = 98064631733787},
{name = "Classic R6 Dance Potion", id = 90334065717691},
{name = "Speed Try not to laugh", id = 101425980133974},
{name = "[BEST] Caramell Dansen", id = 84306405425879},
{name = "Rin", id = 78107150834426},
{name = "Hide And Seek", id = 110932994930898},
{name = "OOF", id = 89721517985713},
{name = "Rat dance", id = 121838903053629},
{name = "ericdoa - dance", id = 15698510244},
{name = "Whimsical Laying Down", id = 123282496097076},
{name = "Classic Retro Jump", id = 119095524735341},
{name = "Firework", id = 108099880348985},
{name = "Arsenal: Parker Pride", id = 107300313701198},
{name = "Head toss", id = 116838897398428},
{name = "Monster mash emote R15", id = 76250099012024},
{name = "JUMP - BP (KPOP)", id = 122404842843791},
{name = "E Girl", id = 84932726570047},
{name = "Wanna play?", id = 16646438742},
{name = "Dance If You're Peak", id = 138171891850624},
{name = "Sturdy NYC Dance", id = 122687759897103},
{name = "TMNT Dance", id = 18665886405},
{name = "chinese dance", id = 108408215437382},
{name = "Mr \"ant\" Tenna's Kick - Deltarune", id = 71912700800803},
{name = "Sit", id = 86588737455577},
{name = "Rampage (Lonely Lonely)", id = 101397505086633},
{name = "Girly Outfit-Check", id = 115584191221260},
{name = "Infinite R6 Backflips", id = 124970376117840},
{name = "Agree", id = 4849487550},
{name = "Push Up", id = 109763881381610},
{name = "AI Cat Dance", id = 131987997650304},
{name = "Gojo Honored One Floating Flying Toji Itadori Yuji", id = 85347533889715},
{name = "Horror Slow Turn", id = 131873902790140},
{name = "Deltarune Tenna Dance", id = 73715378215546},
{name = "Miku Beam Emote", id = 135545153917736},
{name = "Hugging Idle", id = 76904955984085},
{name = "Play Dead Troll Trick Emote mm2", id = 89115363544461},
{name = "Whip Nae Nae", id = 123955691598090},
{name = "Scenario - Roblox", id = 128771561752851},
{name = "Deactivated Sit", id = 125478215073174},
{name = "Shuffling", id = 115925652377890},
{name = "Rock Out - Bebe Rexha", id = 18225077553},
{name = "67 Transformation [NEW]", id = 96251764572550},
{name = "Dougie Meme Dance", id = 119256963154827},
{name = "sinking", id = 89227290900829},
{name = "Caramelldansen", id = 102348999290457},
{name = "float", id = 104491001585941},
{name = "Aura RNG Fly Idle", id = 78755795767408},
{name = "Uprise - Tommy Hilfiger", id = 10275057230},
{name = "/e dance2", id = 124072098165199},
{name = "TENNA", id = 84624658497647},
{name = "I Wanna Run Away", id = 129128109582733},
{name = "Superman Emote", id = 85748580511408},
{name = "Rat Dance", id = 124783960722552},
{name = "Hug", id = 102822553233176},
{name = "[BEST] Caramell Dansen", id = 87275228219621},
{name = "Jumpstyle Dance", id = 89614983665331},
{name = "Worm", id = 127882676467351},
{name = "Everybody Loves Me (Dougie)", id = 114756515400742},
{name = "Penguin dance", id = 84881027922455},
{name = "Dropper", id = 130358790702800},
{name = "Folding", id = 79314952379576},
{name = "Shadow DIO Jojo Pose", id = 119673857864183},
{name = "2013 Dance", id = 110226648097430},
{name = "Golden Freddy Glitch Emote", id = 122463450997235},
{name = "Play Dead", id = 135564949884122}
}

	local favsOnly = false
	local ugcPool = {}
	local ITEM_H = 40
	local currentSorted = {}

	local populateList
	local updateVirtualList
	local lastStartIdx, lastEndIdx = -1, -1

	local function createUgcBtn()
		local btn = Instance.new("TextButton")
		btn.Size = UDim2.new(1, 0, 0, ITEM_H)
		btn.BackgroundColor3 = Color3.new(1, 1, 1)
		btn.BackgroundTransparency = 1
		btn.BorderSizePixel = 0
		btn.Font = Enum.Font.GothamBold
		btn.TextSize = 13
		btn.TextColor3 = TEXT_MAIN
		btn.TextXAlignment = Enum.TextXAlignment.Left
		btn.TextTruncate = Enum.TextTruncate.AtEnd
		btn.ZIndex = 21
		btn.AutoButtonColor = false
		btn.Parent = scroll
		Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 12)

		local pad = Instance.new("UIPadding", btn)
		pad.PaddingLeft = UDim.new(0, 12)
		pad.PaddingRight = UDim.new(0, 38)

		local starBtn = Instance.new("ImageButton")
		starBtn.Size = UDim2.new(0, 18, 0, 18)
		starBtn.AnchorPoint = Vector2.new(1, 0.5)
		starBtn.Position = UDim2.new(1, 26, 0.5, 0)
		starBtn.BackgroundTransparency = 1
		starBtn.ScaleType = Enum.ScaleType.Fit
		starBtn.ZIndex = 22
		starBtn.Parent = btn
		applyMoltoIcon(starBtn, "star-24-filled")

		local slot = { btn = btn, starBtn = starBtn, em = nil, idStr = nil }

		starBtn.Activated:Connect(function()
			local idStr = slot.idStr
			if not idStr then return end
			favEmotes[idStr] = not favEmotes[idStr] or nil
			saveFavEmotes()
			if favsOnly then
				populateList(searchBox.Text)
			else
				starBtn.ImageColor3 = favEmotes[idStr] and STAR_GOLD or STAR_GRAY
			end
		end)

		btn.Activated:Connect(function()
			local em = slot.em
			if em then
				playEmote(em.id, em.name)
			end
		end)

		return slot
	end

	-- Reuse only the rows near the viewport. Keep a stable slot per visible index.
	function updateVirtualList(force)
		local total = #currentSorted
		local scale = math.max(ugcScale.Scale, 0.01)
		local height = math.max(240, scroll.AbsoluteWindowSize.Y / scale)
		local top = math.max(0, scroll.CanvasPosition.Y / scale)
		local capacity = math.ceil(height / ITEM_H) + 9
		local first = math.clamp(math.floor(top / ITEM_H) - 3, 1, math.max(1, total - capacity + 1))
		local last = math.min(total, first + capacity - 1)
		if not force and first == lastStartIdx and last == lastEndIdx then return end
		lastStartIdx, lastEndIdx = first, last
		for i = first, last do
			local slot = (i - 1) % capacity + 1
			local p = ugcPool[slot] or createUgcBtn()
			ugcPool[slot] = p
			local em = currentSorted[i]
			if force or p.em ~= em or p.index ~= i then
				p.em, p.index, p.idStr = em, i, em._idStr or tostring(em.id)
				p.btn.Position = UDim2.fromOffset(0, (i - 1) * ITEM_H)
				p.btn.Text = em.name
				p.starBtn.ImageColor3 = favEmotes[p.idStr] and STAR_GOLD or STAR_GRAY
				p.btn.Visible = true
			end
		end
		for i = last - first + 2, #ugcPool do
			local p = ugcPool[i]
			p.em, p.idStr = nil, nil
			p.btn.Visible = false
		end
	end
	scroll:GetPropertyChangedSignal("CanvasPosition"):Connect(function() updateVirtualList(false) end)
	scroll:GetPropertyChangedSignal("AbsoluteWindowSize"):Connect(function() updateVirtualList(true) end)
	ugcScale:GetPropertyChangedSignal("Scale"):Connect(function() updateVirtualList(true) end)

	local synkLoaded = false
	for _, em in ipairs(emotesList) do
		em._lower = em.name:lower()
		em._idStr = tostring(em.id)
	end

	local allEmotes = {}
	if _G.UGC_Emotes_SYNK and #_G.UGC_Emotes_SYNK > 0 then
		allEmotes = _G.UGC_Emotes_SYNK
		synkLoaded = true
	end

	local MAX_RESULTS = 150
	local popToken = 0
	function populateList(filter)
		popToken = popToken + 1
		local myPop = popToken
		filter = filter and filter:lower() or ""

		local function runScan()
			local favMatches = {}
			local otherMatches = {}
			local fCount, oCount = 0, 0
			local strFind = string.find
			local total = #allEmotes
			local doYield = total > 3000

			for i = 1, total do
				if popToken ~= myPop then return end
				local em = allEmotes[i]
				local idStr = em._idStr
				local isFav = favEmotes[idStr] == true
				if not favsOnly or isFav then
					if filter == "" or strFind(em._lower, filter, 1, true) or strFind(idStr, filter, 1, true) then
						if isFav then
							fCount = fCount + 1
							favMatches[fCount] = em
						elseif oCount < MAX_RESULTS then
							oCount = oCount + 1
							otherMatches[oCount] = em
							if not favsOnly and oCount >= MAX_RESULTS and fCount == 0 then
								if next(favEmotes) == nil then
									break
								end
							end
						end
					end
				end
				if doYield and i % 2500 == 0 then
					task.wait()
				end
			end

			if popToken ~= myPop then return end
			local sorted = favMatches
			for i = 1, oCount do
				if fCount >= MAX_RESULTS then break end
				fCount = fCount + 1
				sorted[fCount] = otherMatches[i]
			end

			currentSorted = sorted
			if not synkLoaded and total == 0 then
				emptyLabel.Visible = true
				emptyLabel.Text = "Loading emotes..."
			elseif favsOnly and fCount == 0 then
				emptyLabel.Visible = true
				emptyLabel.Text = filter == "" and "No favourites yet. Tap the star on an emote to add it." or "No favourites match your search."
			else
				emptyLabel.Visible = false
			end
			scroll.CanvasSize = UDim2.new(0, 0, 0, fCount * ITEM_H)
			scroll.CanvasPosition = Vector2.zero
			updateVirtualList(true)
		end

		if #allEmotes > 3000 then
			task.spawn(runScan)
		else
			runScan()
		end
	end

	--// Fetch full SYNK EmoteSniper.json catalog in background (chunked, 0 frame drops)
	if not synkLoaded then
		task.spawn(function()
			local ok, decoded = pcall(function()
				local raw = csHttpGet("https://raw.githubusercontent.com/7yd7/sniper-Emote/refs/heads/test/EmoteSniper.json")
				if raw and raw ~= "" then
					return HttpService:JSONDecode(raw).data
				end
			end)
			if ok and type(decoded) == "table" and #decoded > 0 then
				local list = table.create(#decoded)
				local count = 0
				for idx, item in ipairs(decoded) do
					local id = tonumber(item.id)
					if id and id > 0 then
						local idStr = tostring(id)
						local clean = tostring(item.name or ("Emote_" .. idStr))
							:gsub("[\128-\255]", "")
							:gsub("%[%s*%]", "")
							:gsub("^%s+", "")
							:gsub("%s+$", "")
						if clean == "" then clean = "Emote_" .. idStr end
						count = count + 1
						list[count] = {
							name = clean,
							id = id,
							_lower = clean:lower(),
							_idStr = idStr,
						}
					end
					if idx % 500 == 0 then
						task.wait()
					end
				end
				_G.UGC_Emotes_SYNK = list
				allEmotes = list
				synkLoaded = true
				populateList(searchBox.Text)
			else
				allEmotes = emotesList
				synkLoaded = true
				populateList(searchBox.Text)
			end
		end)
	end

	local function showFavs(on)
		favsOnly = on
		allChip.BackgroundTransparency = on and 1 or 0.92
		allChipStroke.Color = WHITE
		allChipStroke.Transparency = on and 1 or 0.85
		allChip.TextColor3 = on and MUTED_TXT or TEXT_MAIN

		favChip.BackgroundTransparency = on and 0.92 or 1
		favChipStroke.Color = WHITE
		favChipStroke.Transparency = on and 0.85 or 1
		favChip.TextColor3 = on and TEXT_MAIN or MUTED_TXT
		populateList(searchBox.Text)
	end

	allChip.Activated:Connect(function() showFavs(false) end)
	favChip.Activated:Connect(function() showFavs(true) end)
	showFavs(false)

	searchBox.FocusLost:Connect(function(enterPressed)
		local txt = searchBox.Text
		if enterPressed and tonumber(txt) then
			playEmote(tonumber(txt))
		end
	end)

	local searchToken = 0
	searchBox:GetPropertyChangedSignal("Text"):Connect(function()
		searchToken = searchToken + 1
		local myToken = searchToken
		local txt = searchBox.Text
		if txt == "" then
			populateList("")
			return
		end
		task.delay(0.06, function()
			if searchToken == myToken then
				populateList(txt)
			end
		end)
	end)
end

ugcEmotesRow.Activated:Connect(function()
	csSetTabMinimized("UGCEmotes", "UGC Emotes", "emoji-laugh-24-filled", false)
	if type(RunUGCEmotes) == "function" then
		RunUGCEmotes()
	end
end)

animPackRow.Activated:Connect(function()
	csSetTabMinimized("AnimPack", "Animation Pack", "person-walking-24-filled", false)
	if type(RunAnimationsPack) == "function" then
		RunAnimationsPack()
	end
end)

--// chat commands: .rj, .hide <display/name>, .unhide <display/name|all>
local hiddenUsers = {} -- [userId] = { conns = {}, muted = true }

local function levenshtein(a, b)
	local la, lb = #a, #b
	if la == 0 then return lb end
	if lb == 0 then return la end
	local prev = {}
	for j = 0, lb do prev[j] = j end
	for i = 1, la do
		local curr = { [0] = i }
		local ca = string.sub(a, i, i)
		for j = 1, lb do
			local cost = (ca == string.sub(b, j, j)) and 0 or 1
			curr[j] = math.min(prev[j] + 1, curr[j - 1] + 1, prev[j - 1] + cost)
		end
		prev = curr
	end
	return prev[lb]
end

local function findTargetPlayer(query)
	local q = string.lower((query or ""):gsub("^%s+", ""):gsub("%s+$", ""))
	if q == "" then return nil end

	local best, bestScore = nil, math.huge
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= player then
			local dn = string.lower(p.DisplayName or "")
			local un = string.lower(p.Name or "")

			if dn == q or un == q then
				return p
			end

			local score = math.huge
			if string.sub(dn, 1, #q) == q or string.sub(un, 1, #q) == q then
				score = 1
			elseif string.find(dn, q, 1, true) or string.find(un, q, 1, true) then
				score = 2
			else
				local d1 = levenshtein(q, dn)
				local d2 = levenshtein(q, un)
				local d = math.min(d1, d2)
				local maxLen = math.max(#q, math.min(#dn, #un))
				local maxAllowed = math.max(2, math.floor(maxLen * 0.45))
				if d <= maxAllowed then
					score = 10 + d
				end
			end

			if score < bestScore then
				bestScore = score
				best = p
			end
		end
	end
	return best
end

local function muteAudioObj(obj, mute)
	if obj:IsA("AudioDeviceInput") then
		pcall(function() obj.Muted = mute end)
		pcall(function()
			if mute then
				if obj:GetAttribute("CS_OrigVol") == nil then obj:SetAttribute("CS_OrigVol", obj.Volume) end
				obj.Volume = 0
			else
				local orig = obj:GetAttribute("CS_OrigVol")
				if orig ~= nil then obj.Volume = orig end
			end
		end)
	elseif obj:IsA("Sound") or obj:IsA("AudioFader") then
		pcall(function()
			if mute then
				if obj:GetAttribute("CS_OrigVol") == nil then obj:SetAttribute("CS_OrigVol", obj.Volume) end
				obj.Volume = 0
			else
				local orig = obj:GetAttribute("CS_OrigVol")
				if orig ~= nil then obj.Volume = orig end
			end
		end)
	elseif obj:IsA("AudioEmitter") then
		pcall(function()
			for _, w in ipairs(obj:GetConnectedWires("Input")) do
				if mute then
					if w:GetAttribute("CS_OrigEn") == nil then w:SetAttribute("CS_OrigEn", w.Enabled) end
					w.Enabled = false
				else
					local orig = w:GetAttribute("CS_OrigEn")
					if orig ~= nil then w.Enabled = orig end
				end
			end
		end)
	end
end

local function setVoiceMuted(target, mute)
	pcall(function()
		local vci = getService("VoiceChatInternal")
		if vci then
			if vci.SubscribePause then
				pcall(function() vci:SubscribePause(target.UserId, mute) end)
			end
			if vci.SubscribeBlock and mute then
				pcall(function() vci:SubscribeBlock(target.UserId) end)
			elseif vci.SubscribeUnblock and not mute then
				pcall(function() vci:SubscribeUnblock(target.UserId) end)
			end
		end
	end)

	local function scanAudio(root, checkPlayer)
		if not root then return end
		pcall(function()
			for _, obj in ipairs(root:GetDescendants()) do
				if obj:IsA("AudioDeviceInput") then
					if (not checkPlayer) or obj.Player == target then
						muteAudioObj(obj, mute)
					end
				elseif obj:IsA("Sound") or obj:IsA("AudioFader") or obj:IsA("AudioEmitter") then
					if (not checkPlayer) or (target.Character and obj:IsDescendantOf(target.Character)) then
						muteAudioObj(obj, mute)
					end
				end
			end
		end)
	end

	scanAudio(target, false)
	scanAudio(target.Character, false)
	scanAudio(SoundService, true)
	task.spawn(function()
		pcall(function()
			local descs = workspace:GetDescendants()
			local tChar = target.Character
			for i = 1, #descs do
				local obj = descs[i]
				if obj:IsA("AudioDeviceInput") and obj.Player == target then
					muteAudioObj(obj, mute)
				elseif tChar and (obj:IsA("Sound") or obj:IsA("AudioFader") or obj:IsA("AudioEmitter")) and obj:IsDescendantOf(tChar) then
					muteAudioObj(obj, mute)
				end
				if i % 350 == 0 then task.wait() end
			end
		end)
	end)
end

local function applyHideToObject(obj, hide)
	if obj:IsA("BasePart") then
		if hide then
			if obj:GetAttribute("CS_OrigTrans") == nil then
				obj:SetAttribute("CS_OrigTrans", obj.Transparency)
			end
			if obj:GetAttribute("CS_OrigShadow") == nil then
				obj:SetAttribute("CS_OrigShadow", obj.CastShadow)
			end
			obj.Transparency = 1
			obj.LocalTransparencyModifier = 1
			obj.CastShadow = false
		else
			local orig = obj:GetAttribute("CS_OrigTrans")
			if orig ~= nil then obj.Transparency = orig end
			obj.LocalTransparencyModifier = 0
			local origShadow = obj:GetAttribute("CS_OrigShadow")
			if origShadow ~= nil then obj.CastShadow = origShadow end
		end
	elseif obj:IsA("Humanoid") then
		if hide then
			if obj:GetAttribute("CS_OrigDist") == nil then
				obj:SetAttribute("CS_OrigDist", obj.DisplayDistanceType.Name)
			end
			if obj:GetAttribute("CS_OrigHealth") == nil then
				obj:SetAttribute("CS_OrigHealth", obj.HealthDisplayType.Name)
			end
			obj.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
			obj.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
		else
			local origDist = obj:GetAttribute("CS_OrigDist")
			if origDist and Enum.HumanoidDisplayDistanceType[origDist] then
				obj.DisplayDistanceType = Enum.HumanoidDisplayDistanceType[origDist]
			end
			local origHealth = obj:GetAttribute("CS_OrigHealth")
			if origHealth and Enum.HumanoidHealthDisplayType[origHealth] then
				obj.HealthDisplayType = Enum.HumanoidHealthDisplayType[origHealth]
			end
		end
	elseif obj:IsA("Decal") or obj:IsA("Texture") then
		if hide then
			if obj:GetAttribute("CS_OrigTrans") == nil then
				obj:SetAttribute("CS_OrigTrans", obj.Transparency)
			end
			obj.Transparency = 1
		else
			local orig = obj:GetAttribute("CS_OrigTrans")
			if orig ~= nil then obj.Transparency = orig end
		end
	elseif obj:IsA("BillboardGui") or obj:IsA("SurfaceGui") or obj:IsA("ParticleEmitter") or obj:IsA("Beam") or obj:IsA("Trail") or obj:IsA("Highlight") or obj:IsA("Light") then
		if hide then
			if obj:GetAttribute("CS_OrigEnabled") == nil then
				obj:SetAttribute("CS_OrigEnabled", obj.Enabled)
			end
			obj.Enabled = false
		else
			local orig = obj:GetAttribute("CS_OrigEnabled")
			if orig ~= nil then obj.Enabled = orig end
		end
	elseif obj:IsA("Sound") or obj:IsA("AudioFader") or obj:IsA("AudioEmitter") or obj:IsA("AudioDeviceInput") then
		muteAudioObj(obj, hide)
	end
end

local function hideCharacter(char)
	if not char then return end
	for _, obj in ipairs(char:GetDescendants()) do
		applyHideToObject(obj, true)
	end
end

local function hidePlayer(target)
	if not target or target == player then return end
	local uid = target.UserId
	if not hiddenUsers[uid] then
		hiddenUsers[uid] = { conns = {} }
	else
		for _, c in ipairs(hiddenUsers[uid].conns) do
			pcall(function() c:Disconnect() end)
		end
		hiddenUsers[uid].conns = {}
	end

	local state = hiddenUsers[uid]
	if target.Character then
		hideCharacter(target.Character)
		table.insert(state.conns, target.Character.DescendantAdded:Connect(function(obj)
			if hiddenUsers[uid] then
				applyHideToObject(obj, true)
			end
		end))
	end

	table.insert(state.conns, target.CharacterAdded:Connect(function(char)
		if not hiddenUsers[uid] then return end
		task.defer(function()
			if hiddenUsers[uid] and char.Parent then
				hideCharacter(char)
				table.insert(state.conns, char.DescendantAdded:Connect(function(obj)
					if hiddenUsers[uid] then
						applyHideToObject(obj, true)
					end
				end))
			end
		end)
	end))

	table.insert(state.conns, target.DescendantAdded:Connect(function(obj)
		if hiddenUsers[uid] and (obj:IsA("AudioDeviceInput") or obj:IsA("Sound") or obj:IsA("AudioFader") or obj:IsA("AudioEmitter")) then
			muteAudioObj(obj, true)
		end
	end))
	if SoundService then
		table.insert(state.conns, SoundService.DescendantAdded:Connect(function(obj)
			if hiddenUsers[uid] and obj:IsA("AudioDeviceInput") and obj.Player == target then
				muteAudioObj(obj, true)
			end
		end))
	end

	setVoiceMuted(target, true)
	print(string.format("[CleanShell] Hid & muted %s (@%s)", target.DisplayName, target.Name))
end

local function unhidePlayer(target)
	if not target then return end
	local uid = target.UserId
	local state = hiddenUsers[uid]
	if state then
		for _, c in ipairs(state.conns) do
			pcall(function() c:Disconnect() end)
		end
		hiddenUsers[uid] = nil
	end
	if target.Character then
		for _, obj in ipairs(target.Character:GetDescendants()) do
			applyHideToObject(obj, false)
		end
	end
	setVoiceMuted(target, false)
	print(string.format("[CleanShell] Unhid & unmuted %s (@%s)", target.DisplayName, target.Name))
end

local lastCmdMsg, lastCmdTime = "", 0
local function handleChatCommand(rawMsg)
	if type(rawMsg) ~= "string" then return end
	local msg = rawMsg:gsub("^%s+", ""):gsub("%s+$", "")
	if msg == "" or string.sub(msg, 1, 1) ~= "." then return end

	local now = os.clock()
	if msg == lastCmdMsg and (now - lastCmdTime) < 0.3 then
		return
	end
	lastCmdMsg, lastCmdTime = msg, now

	local lower = string.lower(msg)
	if lower == ".rj" or lower == ".rejoin" then
		csSaveConfig(true)
		print("[CleanShell] Rejoining server...")
		local ok = pcall(function()
			if game.JobId and game.JobId ~= "" then
				TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, player)
			else
				TeleportService:Teleport(game.PlaceId, player)
			end
		end)
		if not ok then
			pcall(function()
				TeleportService:Teleport(game.PlaceId, player)
			end)
		end
	elseif string.sub(lower, 1, 6) == ".hide " then
		local query = string.sub(msg, 7)
		local target = findTargetPlayer(query)
		if target then
			hidePlayer(target)
		else
			warn("[CleanShell] No player found matching: " .. query)
		end
	elseif string.sub(lower, 1, 8) == ".unhide " then
		local query = string.sub(msg, 9):gsub("^%s+", ""):gsub("%s+$", "")
		if string.lower(query) == "all" then
			for uid, _ in pairs(hiddenUsers) do
				local p = Players:GetPlayerByUserId(uid)
				if p then unhidePlayer(p) else hiddenUsers[uid] = nil end
			end
		else
			local target = findTargetPlayer(query)
			if target then
				unhidePlayer(target)
			end
		end
	end
end

trackConn(player.Chatted:Connect(handleChatCommand))
pcall(function()
	if TextChatService and TextChatService.SendingMessage then
		trackConn(TextChatService.SendingMessage:Connect(function(message)
			if message and message.Text then
				handleChatCommand(message.Text)
			end
		end))
	end
end)

--// topbar toggle, right side of the Roblox topbar UI
local toggle = Instance.new("TextButton")
toggle.Name = "Toggle"
toggle.AnchorPoint = Vector2.new(1, 0)
toggle.Position = getTopbarPosition()
toggle.Size = UDim2.fromOffset(TOPBAR, TOPBAR)
toggle.BackgroundColor3 = NV_WHITE
toggle.BackgroundTransparency = 0.16
toggle.BorderSizePixel = 0
toggle.AutoButtonColor = false
toggle.Text = ""
toggle.ZIndex = 30
toggle.Parent = gui

local toggleGrad = Instance.new("UIGradient", toggle)
toggleGrad.Rotation = 90
toggleGrad.Color = ColorSequence.new(Color3.fromRGB(24, 24, 28), Color3.fromRGB(12, 12, 15))

local toggleStroke = Instance.new("UIStroke", toggle)
toggleStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
toggleStroke.Color = NV_WHITE
toggleStroke.Thickness = 1
toggleStroke.Transparency = 0.86
pcall(function() toggleStroke.BorderStrokePosition = Enum.BorderStrokePosition.Inner end)

Instance.new("UICorner", toggle).CornerRadius = UDim.new(1, 0)

local icon = Instance.new("ImageLabel")
icon.Name = "Icon"
icon.AnchorPoint = Vector2.new(0.5, 0.5)
icon.Position = UDim2.fromScale(0.5, 0.5)
icon.Size = UDim2.fromOffset(24, 24)
icon.BackgroundTransparency = 1
icon.Image = ICONS.settings
icon.ImageColor3 = ICON
icon.ScaleType = Enum.ScaleType.Fit
icon.ZIndex = 31
icon.Parent = toggle

local function updateTopbarLayout()
	local pos, btnSize = getTopbarMetrics()
	toggle.Position = pos
	toggle.Size = UDim2.fromOffset(btnSize, btnSize)
	local icoSz = math.floor(btnSize * 0.55)
	icon.Size = UDim2.fromOffset(icoSz, icoSz)
end

pcall(function()
	trackConn(GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(updateTopbarLayout))
end)
trackConn(gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateTopbarLayout))
do
	local cam = workspace.CurrentCamera
	if cam then
		trackConn(cam:GetPropertyChangedSignal("ViewportSize"):Connect(updateTopbarLayout))
	end
end
task.defer(updateTopbarLayout)
task.delay(0.5, updateTopbarLayout)

--// open / close
local isOpen = false

local TI_OPEN  = TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local TI_CLOSE = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
local TI_ICON  = TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local TI_PRESS = TweenInfo.new(0.08)
local TI_REL   = TweenInfo.new(0.16)

local function setOpen(open)
	if open == isOpen then return end
	isOpen = open

	local targetScale = csGetResponsiveScale(280, 372) * (panel:GetAttribute("CS_UserZoom") or 1)
	if open then
		panel.Visible = true
		panelScale.Scale = targetScale * 0.92
		TweenService:Create(panelScale, TI_OPEN, { Scale = targetScale }):Play()
		TweenService:Create(icon, TI_ICON, { Rotation = 90 }):Play()
	else
		local close = TweenService:Create(panelScale, TI_CLOSE, { Scale = targetScale * 0.92 })
		close:Play()
		close.Completed:Once(function()
			if not isOpen then
				panel.Visible = false
			end
		end)
		TweenService:Create(icon, TI_ICON, { Rotation = 0 }):Play()
	end
end

toggle.Activated:Connect(function()
	setOpen(not isOpen)
end)

--// tap pulse, coregui feel
toggle.MouseButton1Down:Connect(function()
	TweenService:Create(toggle, TI_PRESS, { BackgroundTransparency = 0.38 }):Play()
end)

toggle.MouseButton1Up:Connect(function()
	TweenService:Create(toggle, TI_REL, { BackgroundTransparency = 0.16 }):Play()
end)

--// drag the panel, 4px dead zone so taps stay taps
local dragging = false
local dragStart = Vector2.zero
local startPos = UDim2.new()

panel.InputBegan:Connect(function(input)
	if _G.CleanShell_SlidingCF or _G.CleanShell_Resizing then return end
	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPos = panel.Position

		local endConn
		endConn = input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				dragging = false
				if endConn then endConn:Disconnect() end
			end
		end)
	end
end)

trackConn(UserInputService.InputChanged:Connect(function(input)
	if not dragging or _G.CleanShell_SlidingCF then
		return
	end

	if input.UserInputType == Enum.UserInputType.MouseMovement
		or input.UserInputType == Enum.UserInputType.Touch then
		local delta = input.Position - dragStart
		if delta.Magnitude < 4 then
			return
		end
		panel.Position = UDim2.new(
			startPos.X.Scale, startPos.X.Offset + delta.X,
			startPos.Y.Scale, startPos.Y.Offset + delta.Y
		)
	end
end))

--// remove zoom out limit by default
local UNLOCKED_ZOOM = 100000
pcall(function()
	player.CameraMaxZoomDistance = UNLOCKED_ZOOM
	trackConn(player:GetPropertyChangedSignal("CameraMaxZoomDistance"):Connect(function()
		if player.CameraMaxZoomDistance < UNLOCKED_ZOOM then
			player.CameraMaxZoomDistance = UNLOCKED_ZOOM
		end
	end))
end)

print("[CleanShell] loaded — baseplate extender ready, settings toggle live")
