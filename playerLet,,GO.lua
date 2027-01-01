local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer or Players.PlayerAdded:Wait()

local function GetEnv()
	if typeof(getgenv) == "function" then
		local ok, env = pcall(getgenv)
		if ok and type(env) == "table" then
			return env
		end
	end
	return _G
end

local Env = GetEnv()
Env.EV = Env.EV or _G.EV or {}
_G.EV = Env.EV
local EV = Env.EV
EV.Tabs = EV.Tabs or {}

local KIDS_OPTIONS = {
	{ Label = "DinoKid Lost Child", Name = "Lost Child" },
	{ Label = "KrakenKid Lost Child2", Name = "Lost Child2" },
	{ Label = "SquidKid Lost Child3", Name = "Lost Child3" },
	{ Label = "KoalaKid Lost Child4", Name = "Lost Child4" },
}

local function safeUiCall(parent, fnName, opts)
	if type(parent) ~= "table" then return nil end
	local fn = parent[fnName]
	if typeof(fn) ~= "function" then return nil end
	local ok, res = pcall(fn, parent, opts)
	return ok and res or nil
end

local function addRangeSlider(sec, opts)
	if type(sec) ~= "table" then return nil end
	local sliderOpts = {
		Title = opts.Title,
		Min = opts.Min,
		Max = opts.Max,
		Step = opts.Step or 1,
		Default = opts.Default,
		Value = {
			Min = opts.Min,
			Max = opts.Max,
			Default = opts.Default,
		},
		Callback = opts.Callback,
	}
	for _, methodName in ipairs({ "Slider", "AddSlider", "CreateSlider" }) do
		if typeof(sec[methodName]) == "function" then
			local sl = safeUiCall(sec, methodName, sliderOpts)
			if sl then return sl end
		end
	end
	return nil
end

local function resolveTab(Window, titleText)
	for _, fnName in ipairs({ "Tab", "AddTab", "CreateTab" }) do
		local fn = Window[fnName]
		if typeof(fn) == "function" then
			local ok, tab = pcall(fn, Window, {
				Title = titleText,
				Icon = "user",
				Locked = false,
			})
			if ok and tab then return tab end
		end
	end
	return nil
end

local function getCharacterParts()
	local char = LocalPlayer and LocalPlayer.Character
	if not char then return nil, nil, nil end
	local hum = char:FindFirstChildOfClass("Humanoid")
	local root = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChildWhichIsA("BasePart")
	return char, hum, root
end

local function teleportCharacterToPosition(targetPos)
	if typeof(targetPos) ~= "Vector3" then return false end
	local char, _, root = getCharacterParts()
	if not char or not root then return false end

	root.AssemblyLinearVelocity = Vector3.zero
	local okPivot = pcall(function()
		char:PivotTo(CFrame.new(targetPos))
	end)
	if not okPivot then
		root.CFrame = CFrame.new(targetPos)
	end
	return true
end

local function getModelOrPartPosition(inst)
	if not inst or not inst.Parent then return nil end
	if inst:IsA("BasePart") then
		return inst.Position
	end
	if inst:IsA("Model") or inst:IsA("Folder") then
		local root = inst:FindFirstChild("HumanoidRootPart")
			or inst:FindFirstChild("Torso")
			or inst:FindFirstChild("Head")
			or (inst:IsA("Model") and inst.PrimaryPart or nil)
			or inst:FindFirstChildWhichIsA("BasePart", true)
		if root and root:IsA("BasePart") then
			return root.Position
		end
		if inst:IsA("Model") then
			local okPivot, cf = pcall(function() return inst:GetPivot() end)
			if okPivot and typeof(cf) == "CFrame" then
				return cf.Position
			end
		end
	end
	return nil
end

local function findMainFireInstance()
	local map = workspace:FindFirstChild("Map")
	local campground = map and map:FindFirstChild("Campground")
	if campground then
		local directCamp = campground:FindFirstChild("MainFire", true)
		if directCamp then
			return directCamp
		end
	end
	return workspace:FindFirstChild("MainFire", true)
end

local function findCampfirePosition()
	local mainFire = findMainFireInstance()
	if mainFire then
		local p = getModelOrPartPosition(mainFire)
		if p then
			return p + Vector3.new(0, 4.5, 0)
		end
	end

	local map = workspace:FindFirstChild("Map")
	local campground = map and map:FindFirstChild("Campground")
	if campground then
		local p = getModelOrPartPosition(campground)
		if p then return p + Vector3.new(0, 6, 0) end
	end

	return Vector3.new(0, 10, 0)
end

local function findChildModelByName(targetName)
	local lowerTarget = targetName:lower()
	for _, rootObj in ipairs({ workspace:FindFirstChild("Characters"), workspace:FindFirstChild("NPCs"), workspace }) do
		if rootObj then
			for _, desc in ipairs(rootObj:GetDescendants()) do
				if desc.Name:lower() == lowerTarget and (desc:IsA("Model") or desc:IsA("BasePart")) then
					local pos = getModelOrPartPosition(desc)
					if pos then
						return pos + Vector3.new(0, 3, 0)
					end
				end
			end
		end
	end
	return nil
end

local function Init(Window, WindUI)
	if type(Window) ~= "table" then return nil end

	local alive = true
	local speedEnabled = false
	local speedValue = 16
	local infJumpEnabled = false
	local fovValue = 70
	local antiVoidEnabled = false
	local autoCampfireNightEnabled = false
	local lastCampfireTeleportTick = 0

	local selectedKidIndex = 1
	local activePopup = nil
	local outsideConn = nil

	local function closePopup()
		if outsideConn then
			pcall(function() outsideConn:Disconnect() end)
			outsideConn = nil
		end
		if activePopup and activePopup.Parent then
			pcall(function() activePopup:Destroy() end)
		end
		activePopup = nil
	end

	local function openKidSelectPopup()
		if activePopup then
			closePopup()
			return
		end
		local parentGui = nil
		local okCore = pcall(function()
			local f = Instance.new("Folder")
			f.Parent = CoreGui
			f:Destroy()
		end)
		parentGui = okCore and CoreGui or (LocalPlayer and LocalPlayer:FindFirstChildOfClass("PlayerGui"))
		if not parentGui then return end

		local sg = Instance.new("ScreenGui")
		sg.Name = "EV_PlayerKidSelect"
		sg.ResetOnSpawn = false
		sg.IgnoreGuiInset = true
		sg.DisplayOrder = 999992
		sg.Parent = parentGui
		activePopup = sg

		local box = Instance.new("Frame")
		box.Size = UDim2.fromOffset(260, 180)
		box.Position = UDim2.new(0.5, -130, 0.5, -90)
		box.BackgroundColor3 = Color3.fromRGB(22, 24, 30)
		box.BorderSizePixel = 0
		box.Parent = sg
		Instance.new("UICorner", box).CornerRadius = UDim.new(0, 10)

		local stroke = Instance.new("UIStroke")
		stroke.Color = Color3.fromRGB(220, 50, 70)
		stroke.Thickness = 1.2
		stroke.Transparency = 0.35
		stroke.Parent = box

		local list = Instance.new("Frame")
		list.Size = UDim2.new(1, -16, 1, -16)
		list.Position = UDim2.fromOffset(8, 8)
		list.BackgroundTransparency = 1
		list.Parent = box

		local layout = Instance.new("UIListLayout")
		layout.Padding = UDim.new(0, 6)
		layout.Parent = list

		for idx, opt in ipairs(KIDS_OPTIONS) do
			local row = Instance.new("TextButton")
			row.Size = UDim2.new(1, 0, 0, 34)
			row.BackgroundColor3 = (selectedKidIndex == idx) and Color3.fromRGB(45, 92, 62) or Color3.fromRGB(30, 33, 40)
			row.BorderSizePixel = 0
			row.Font = Enum.Font.GothamMedium
			row.TextSize = 13
			row.TextXAlignment = Enum.TextXAlignment.Left
			row.TextColor3 = Color3.fromRGB(245, 245, 248)
			row.Text = ((selectedKidIndex == idx) and "  ● " or "  ○ ") .. opt.Label
			row.Parent = list
			Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6)

			row.MouseButton1Click:Connect(function()
				selectedKidIndex = idx
				closePopup()
			end)
		end

		outsideConn = UserInputService.InputBegan:Connect(function(input, gp)
			if gp then return end
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				local p = input.Position
				local bp = box.AbsolutePosition
				local bs = box.AbsoluteSize
				if p.X < bp.X or p.X > bp.X + bs.X or p.Y < bp.Y or p.Y > bp.Y + bs.Y then
					closePopup()
				end
			end
		end)
	end

	local Tab = resolveTab(Window, "Gracz")
	if not Tab then return nil end

	local moveSec = safeUiCall(Tab, "Section", {
		Title = "Ruch i Kamera",
		Side = "Left",
		Opened = true,
	}) or Tab

	addRangeSlider(moveSec, {
		Title = "Speed (1 - 250)",
		Min = 1,
		Max = 250,
		Step = 1,
		Default = speedValue,
		Callback = function(val)
			speedValue = math.clamp(tonumber(val) or 16, 1, 250)
			speedEnabled = true
			local _, hum = getCharacterParts()
			if hum then
				hum.WalkSpeed = speedValue
			end
		end,
	})

	safeUiCall(moveSec, "Toggle", {
		Title = "Nieskończony skok",
		Value = false,
		Callback = function(state)
			infJumpEnabled = state == true
		end,
	})

	addRangeSlider(moveSec, {
		Title = "FOV (1 - 180)",
		Min = 1,
		Max = 180,
		Step = 1,
		Default = fovValue,
		Callback = function(val)
			fovValue = math.clamp(tonumber(val) or 70, 1, 180)
			local cam = workspace.CurrentCamera
			if cam then
				cam.FieldOfView = fovValue
			end
		end,
	})

	safeUiCall(moveSec, "Toggle", {
		Title = "Anty-Void (Y: -120 do -100 -> Y +35)",
		Value = false,
		Callback = function(state)
			antiVoidEnabled = state == true
		end,
	})

	local tpSec = safeUiCall(Tab, "Section", {
		Title = "Teleporty",
		Side = "Right",
		Opened = true,
	}) or Tab

	safeUiCall(tpSec, "Button", {
		Title = "Wybierz dziecko (Lista)",
		Callback = function()
			openKidSelectPopup()
		end,
	})

	safeUiCall(tpSec, "Button", {
		Title = "Teleport do wybranego dziecka",
		Callback = function()
			local opt = KIDS_OPTIONS[selectedKidIndex]
			if not opt then return end
			local pos = findChildModelByName(opt.Name)
			if pos then
				teleportCharacterToPosition(pos)
			end
		end,
	})

	safeUiCall(tpSec, "Button", {
		Title = "Teleport: Ognisko (MainFire)",
		Callback = function()
			teleportCharacterToPosition(findCampfirePosition())
		end,
	})

	safeUiCall(tpSec, "Toggle", {
		Title = "Auto powrót do ogniska po zmroku",
		Value = false,
		Callback = function(state)
			autoCampfireNightEnabled = state == true
		end,
	})

	local jumpConn = UserInputService.JumpRequest:Connect(function()
		if not alive or not infJumpEnabled then return end
		local _, hum = getCharacterParts()
		if hum then
			hum:ChangeState(Enum.HumanoidStateType.Jumping)
		end
	end)

	local loopConn = RunService.Heartbeat:Connect(function()
		if not alive then return end
		local _, hum, root = getCharacterParts()

		if speedEnabled and hum and hum.WalkSpeed ~= speedValue then
			hum.WalkSpeed = speedValue
		end

		local cam = workspace.CurrentCamera
		if cam and cam.FieldOfView ~= fovValue then
			cam.FieldOfView = fovValue
		end

		-- Anty-Void: jeśli Y jest między -120 a -100, cofa na Y = +35 bez zmiany X i Z
		if antiVoidEnabled and root then
			local pos = root.Position
			if pos.Y >= -120 and pos.Y <= -100 then
				root.AssemblyLinearVelocity = Vector3.zero
				root.CFrame = CFrame.new(pos.X, 35, pos.Z)
			end
		end

		-- Auto powrót do ogniska MainFire po zmroku
		if autoCampfireNightEnabled and root then
			local t = Lighting.ClockTime
			local isNight = (t >= 18.2 or t <= 5.8)
			local now = os.clock()
			if isNight and (now - lastCampfireTeleportTick) >= 15 then
				lastCampfireTeleportTick = now
				teleportCharacterToPosition(findCampfirePosition())
			end
		end
	end)

	local function cleanup()
		alive = false
		speedEnabled = false
		infJumpEnabled = false
		antiVoidEnabled = false
		autoCampfireNightEnabled = false
		closePopup()
		if jumpConn then pcall(function() jumpConn:Disconnect() end) end
		if loopConn then pcall(function() loopConn:Disconnect() end) end
	end

	EV.Tabs.Player = {
		Tab = Tab,
		Cleanup = cleanup,
	}

	return Tab
end

return Init
