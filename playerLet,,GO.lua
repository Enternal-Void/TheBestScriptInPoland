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

local FLY_MODES = {
	{ Id = "normal", Label = "Fly normal" },
	{ Id = "invisible", Label = "Fly niewidzialnosc" },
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
	if type(Window) ~= "table" then return nil end
	for _, fnName in ipairs({ "Tab", "AddTab", "CreateTab" }) do
		local fn = Window[fnName]
		if typeof(fn) == "function" then
			local ok, tab = pcall(fn, Window, {
				Title = titleText,
				Icon = "user",
				Locked = false,
			})
			if ok and type(tab) == "table" then
				return tab
			end
		end
	end
	return nil
end

local function getCharacterParts()
	local plr = LocalPlayer
	local char = plr and plr.Character
	if typeof(char) ~= "Instance" or not char.Parent then
		return nil, nil, nil
	end

	local hum = char:FindFirstChildOfClass("Humanoid")
	if typeof(hum) ~= "Instance" or not hum:IsA("Humanoid") then
		hum = nil
	end

	local root = char:FindFirstChild("HumanoidRootPart")
	if typeof(root) ~= "Instance" or not root:IsA("BasePart") then
		root = char:FindFirstChildWhichIsA("BasePart")
	end

	return char, hum, root
end

local function teleportCharacterToPosition(targetPos)
	if typeof(targetPos) ~= "Vector3" then return false end
	local char, _, root = getCharacterParts()
	if not char or not root then return false end

	pcall(function()
		root.AssemblyLinearVelocity = Vector3.zero
		root.AssemblyAngularVelocity = Vector3.zero
	end)

	local okPivot = pcall(function()
		if typeof(char.PivotTo) == "function" then
			char:PivotTo(CFrame.new(targetPos))
		else
			root.CFrame = CFrame.new(targetPos)
		end
	end)

	if not okPivot then
		pcall(function()
			root.CFrame = CFrame.new(targetPos)
		end)
	end
	return true
end

local function getModelOrPartPosition(inst)
	if typeof(inst) ~= "Instance" or not inst.Parent then return nil end
	if inst:IsA("BasePart") then
		return inst.Position
	end
	if inst:IsA("Model") or inst:IsA("Folder") then
		local root = inst:FindFirstChild("HumanoidRootPart")
			or inst:FindFirstChild("Torso")
			or inst:FindFirstChild("Head")
			or (inst:IsA("Model") and inst.PrimaryPart or nil)
			or inst:FindFirstChildWhichIsA("BasePart", true)
		if typeof(root) == "Instance" and root:IsA("BasePart") then
			return root.Position
		end
		if inst:IsA("Model") and typeof(inst.GetPivot) == "function" then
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
	if type(targetName) ~= "string" then return nil end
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

	-- Speed
	local speedEnabled = false
	local speedValue = 16
	local defaultWalkSpeed = 16

	-- Fly (normal / niewidzialnosc)
	local flyEnabled = false
	local flyModeIndex = 1
	local flySpeed = 50
	local ghostFakeModel = nil
	local ghostFakeRoot = nil
	local ghostVirtualPos = nil
	local ghostAnchorCFrame = nil
	local savedCameraSubject = nil

	-- FOV
	local fovEnabled = false
	local fovValue = 70
	local defaultFov = 70

	-- Noclip
	local noclipEnabled = false
	local savedPartCollisions = {}

	-- Anty-Void & Auto Ognisko
	local antiVoidEnabled = false
	local autoCampfireNightEnabled = false
	local lastCampfireTeleportTick = 0

	-- Dzieci
	local selectedKidIndex = 1

	local activePopup = nil
	local outsideConn = nil

	local function getCurrentFlyMode()
		local modeObj = FLY_MODES[flyModeIndex] or FLY_MODES[1]
		return modeObj.Id, modeObj.Label
	end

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

	local function destroyGhostFakeCharacter()
		if ghostFakeModel and ghostFakeModel.Parent then
			pcall(function() ghostFakeModel:Destroy() end)
		end
		ghostFakeModel = nil
		ghostFakeRoot = nil
	end

	local function restoreCameraSubject()
		local cam = workspace.CurrentCamera
		local _, hum = getCharacterParts()
		if typeof(cam) == "Instance" and cam:IsA("Camera") then
			pcall(function()
				cam.CameraType = Enum.CameraType.Custom
				if typeof(savedCameraSubject) == "Instance" and savedCameraSubject.Parent then
					cam.CameraSubject = savedCameraSubject
				elseif hum then
					cam.CameraSubject = hum
				end
			end)
		end
		savedCameraSubject = nil
	end

	local function createGhostFakeCharacter(sourceChar)
		destroyGhostFakeCharacter()
		if typeof(sourceChar) ~= "Instance" then return nil, nil end

		local okClone, cloneModel = pcall(function()
			sourceChar.Archivable = true
			local c = sourceChar:Clone()
			sourceChar.Archivable = false
			return c
		end)
		if not okClone or typeof(cloneModel) ~= "Instance" then return nil, nil end

		cloneModel.Name = "EV_GhostFlyPreview"
		local fakeRoot = cloneModel:FindFirstChild("HumanoidRootPart") or cloneModel:FindFirstChildWhichIsA("BasePart", true)
		for _, obj in ipairs(cloneModel:GetDescendants()) do
			if obj:IsA("BasePart") then
				pcall(function()
					obj.Anchored = true
					obj.CanCollide = false
					obj.CanTouch = false
					obj.CanQuery = false
					obj.Massless = true
				end)
			elseif obj:IsA("Humanoid") or obj:IsA("Script") or obj:IsA("LocalScript") then
				pcall(function() obj:Destroy() end)
			end
		end

		pcall(function()
			cloneModel.Parent = workspace
		end)
		ghostFakeModel = cloneModel
		ghostFakeRoot = fakeRoot
		return cloneModel, fakeRoot
	end

	local function setRealCharacterAnchored(anchored)
		local _, _, root = getCharacterParts()
		if not root then return end
		pcall(function()
			root.AssemblyLinearVelocity = Vector3.zero
			root.AssemblyAngularVelocity = Vector3.zero
			root.Anchored = (anchored == true)
		end)
	end

	local function stopFly()
		flyEnabled = false
		local _, hum, root = getCharacterParts()

		destroyGhostFakeCharacter()
		restoreCameraSubject()
		setRealCharacterAnchored(false)

		if ghostAnchorCFrame and root and root.Parent then
			pcall(function()
				root.AssemblyLinearVelocity = Vector3.zero
				root.CFrame = ghostAnchorCFrame
			end)
		end
		ghostAnchorCFrame = nil
		ghostVirtualPos = nil

		if hum and hum.Parent then
			pcall(function()
				hum.PlatformStand = false
				if typeof(hum.ChangeState) == "function" then
					hum:ChangeState(Enum.HumanoidStateType.GettingUp)
				end
			end)
		end
	end

	local function startFly()
		local char, hum, root = getCharacterParts()
		if not char or not root then
			flyEnabled = false
			return
		end

		flyEnabled = true
		local modeId = getCurrentFlyMode()
		if modeId == "invisible" then
			ghostAnchorCFrame = root.CFrame
			ghostVirtualPos = root.Position
			setRealCharacterAnchored(true)

			local _, fakeRoot = createGhostFakeCharacter(char)
			local cam = workspace.CurrentCamera
			if typeof(cam) == "Instance" and cam:IsA("Camera") then
				savedCameraSubject = cam.CameraSubject
				pcall(function()
					cam.CameraType = Enum.CameraType.Custom
					if typeof(fakeRoot) == "Instance" then
						cam.CameraSubject = fakeRoot
					elseif typeof(ghostFakeModel) == "Instance" then
						cam.CameraSubject = ghostFakeModel
					end
				end)
			end
		else
			destroyGhostFakeCharacter()
			restoreCameraSubject()
			setRealCharacterAnchored(false)
			if hum then
				pcall(function() hum.PlatformStand = true end)
			end
		end
	end

	local function applyNoclipState(enabled)
		noclipEnabled = (enabled == true)
		local char = LocalPlayer and LocalPlayer.Character
		if typeof(char) ~= "Instance" then return end

		if noclipEnabled then
			for _, desc in ipairs(char:GetDescendants()) do
				if desc:IsA("BasePart") then
					if savedPartCollisions[desc] == nil then
						savedPartCollisions[desc] = desc.CanCollide
					end
					pcall(function()
						desc.CanCollide = false
					end)
				end
			end
		else
			for part, oldCollide in pairs(savedPartCollisions) do
				pcall(function()
					if typeof(part) == "Instance" and part.Parent and part:IsA("BasePart") then
						part.CanCollide = (oldCollide == true)
					end
				end)
				savedPartCollisions[part] = nil
			end
		end
	end

	local function openSelectionPopup(mode)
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
		sg.Name = "EV_PlayerSelectionPopup"
		sg.ResetOnSpawn = false
		sg.IgnoreGuiInset = true
		sg.DisplayOrder = 999992
		sg.Parent = parentGui
		activePopup = sg

		local items = (mode == "fly_mode") and FLY_MODES or KIDS_OPTIONS
		local boxH = (#items * 40) + 16

		local box = Instance.new("Frame")
		box.Size = UDim2.fromOffset(270, boxH)
		box.Position = UDim2.new(0.5, -135, 0.5, -(boxH * 0.5))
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

		for idx, opt in ipairs(items) do
			local isSelected = (mode == "fly_mode") and (flyModeIndex == idx) or (selectedKidIndex == idx)
			local row = Instance.new("TextButton")
			row.Size = UDim2.new(1, 0, 0, 34)
			row.BackgroundColor3 = isSelected and Color3.fromRGB(45, 92, 62) or Color3.fromRGB(30, 33, 40)
			row.BorderSizePixel = 0
			row.Font = Enum.Font.GothamMedium
			row.TextSize = 13
			row.TextXAlignment = Enum.TextXAlignment.Left
			row.TextColor3 = Color3.fromRGB(245, 245, 248)
			row.Text = (isSelected and "  ● " or "  ○ ") .. tostring(opt.Label)
			row.Parent = list
			Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6)

			row.MouseButton1Click:Connect(function()
				if mode == "fly_mode" then
					flyModeIndex = idx
					if flyEnabled then
						stopFly()
						startFly()
					end
				else
					selectedKidIndex = idx
				end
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

	safeUiCall(moveSec, "Toggle", {
		Title = "Speed (Toggle)",
		Value = false,
		Callback = function(state)
			speedEnabled = (state == true)
			local _, hum = getCharacterParts()
			if hum then
				pcall(function()
					if speedEnabled then
						defaultWalkSpeed = (hum.WalkSpeed > 0) and hum.WalkSpeed or 16
						hum.WalkSpeed = speedValue
					else
						hum.WalkSpeed = defaultWalkSpeed
					end
				end)
			end
		end,
	})

	addRangeSlider(moveSec, {
		Title = "Speed (1 - 250)",
		Min = 1,
		Max = 250,
		Step = 1,
		Default = speedValue,
		Callback = function(val)
			speedValue = math.clamp(tonumber(val) or 16, 1, 250)
			if speedEnabled then
				local _, hum = getCharacterParts()
				if hum then
					pcall(function() hum.WalkSpeed = speedValue end)
				end
			end
		end,
	})

	safeUiCall(moveSec, "Toggle", {
		Title = "Nieskończony skok",
		Value = false,
		Callback = function(state)
			infJumpEnabled = (state == true)
		end,
	})

	safeUiCall(moveSec, "Toggle", {
		Title = "Fly",
		Value = false,
		Callback = function(state)
			if state == true then
				startFly()
			else
				stopFly()
			end
		end,
	})

	safeUiCall(moveSec, "Button", {
		Title = "Wybierz tryb Fly (Lista)",
		Callback = function()
			openSelectionPopup("fly_mode")
		end,
	})

	safeUiCall(moveSec, "Toggle", {
		Title = "FOV (Toggle)",
		Value = false,
		Callback = function(state)
			fovEnabled = (state == true)
			local cam = workspace.CurrentCamera
			if typeof(cam) == "Instance" and cam:IsA("Camera") then
				pcall(function()
					if fovEnabled then
						defaultFov = cam.FieldOfView
						cam.FieldOfView = fovValue
					else
						cam.FieldOfView = defaultFov
					end
				end)
			end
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
			if fovEnabled then
				local cam = workspace.CurrentCamera
				if typeof(cam) == "Instance" and cam:IsA("Camera") then
					pcall(function() cam.FieldOfView = fovValue end)
				end
			end
		end,
	})

	safeUiCall(moveSec, "Toggle", {
		Title = "Noclip",
		Value = false,
		Callback = function(state)
			applyNoclipState(state == true)
		end,
	})

	safeUiCall(moveSec, "Toggle", {
		Title = "Anty-Void (Y: -120 do -100 -> Y +35)",
		Value = false,
		Callback = function(state)
			antiVoidEnabled = (state == true)
		end,
	})

	local tpSec = safeUiCall(Tab, "Section", {
		Title = "Teleporty i Dzieci",
		Side = "Right",
		Opened = true,
	}) or Tab

	safeUiCall(tpSec, "Button", {
		Title = "Wybierz dziecko (1 na raz)",
		Callback = function()
			openSelectionPopup("kid")
		end,
	})

	safeUiCall(tpSec, "Button", {
		Title = "Teleport do wybranego dziecka",
		Callback = function()
			local opt = KIDS_OPTIONS[selectedKidIndex]
			if not opt then return end
			local pos = findChildModelByName(opt.Name)
			if pos then
				if flyEnabled and getCurrentFlyMode() == "invisible" then
					ghostVirtualPos = pos
					if ghostFakeModel and typeof(ghostFakeModel.PivotTo) == "function" then
						local cam = workspace.CurrentCamera
						local lookDir = (cam and cam.CFrame.LookVector) or Vector3.new(0, 0, -1)
						local flat = Vector3.new(lookDir.X, 0, lookDir.Z)
						local targetCf = (flat.Magnitude > 0.001) and CFrame.lookAt(pos, pos + flat) or CFrame.new(pos)
						pcall(function() ghostFakeModel:PivotTo(targetCf) end)
					end
				else
					teleportCharacterToPosition(pos)
				end
			end
		end,
	})

	safeUiCall(tpSec, "Button", {
		Title = "Teleport: Ognisko (MainFire)",
		Callback = function()
			local pos = findCampfirePosition()
			if flyEnabled and getCurrentFlyMode() == "invisible" then
				ghostVirtualPos = pos
				if ghostFakeModel and typeof(ghostFakeModel.PivotTo) == "function" then
					local cam = workspace.CurrentCamera
					local lookDir = (cam and cam.CFrame.LookVector) or Vector3.new(0, 0, -1)
					local flat = Vector3.new(lookDir.X, 0, lookDir.Z)
					local targetCf = (flat.Magnitude > 0.001) and CFrame.lookAt(pos, pos + flat) or CFrame.new(pos)
					pcall(function() ghostFakeModel:PivotTo(targetCf) end)
				end
			else
				teleportCharacterToPosition(pos)
			end
		end,
	})

	safeUiCall(tpSec, "Toggle", {
		Title = "Auto powrót do ogniska po zmroku",
		Value = false,
		Callback = function(state)
			autoCampfireNightEnabled = (state == true)
		end,
	})

	local jumpConn = UserInputService.JumpRequest:Connect(function()
		if not alive or not infJumpEnabled then return end
		local _, hum = getCharacterParts()
		if hum and typeof(hum.ChangeState) == "function" then
			pcall(function()
				hum:ChangeState(Enum.HumanoidStateType.Jumping)
			end)
		end
	end)

	local loopConn = RunService.Heartbeat:Connect(function(dt)
		if not alive then return end
		local okStep, stepErr = pcall(function()
			local char, hum, root = getCharacterParts()

			if speedEnabled and hum and hum.WalkSpeed ~= speedValue then
				hum.WalkSpeed = speedValue
			end

			local cam = workspace.CurrentCamera
			if typeof(cam) == "Instance" and cam:IsA("Camera") then
				if fovEnabled and cam.FieldOfView ~= fovValue then
					cam.FieldOfView = fovValue
				end
			end

			if noclipEnabled and char then
				for _, desc in ipairs(char:GetDescendants()) do
					if desc:IsA("BasePart") and desc.CanCollide then
						desc.CanCollide = false
					end
				end
			end

			if flyEnabled and typeof(cam) == "Instance" and cam:IsA("Camera") then
				local moveVec = Vector3.zero
				if UserInputService:IsKeyDown(Enum.KeyCode.W) then
					moveVec += cam.CFrame.LookVector
				end
				if UserInputService:IsKeyDown(Enum.KeyCode.S) then
					moveVec -= cam.CFrame.LookVector
				end
				if UserInputService:IsKeyDown(Enum.KeyCode.D) then
					moveVec += cam.CFrame.RightVector
				end
				if UserInputService:IsKeyDown(Enum.KeyCode.A) then
					moveVec -= cam.CFrame.RightVector
				end
				if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
					moveVec += Vector3.new(0, 1, 0)
				end
				if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
					moveVec -= Vector3.new(0, 1, 0)
				end

				if moveVec.Magnitude > 0 then
					moveVec = moveVec.Unit * (flySpeed * math.clamp(tonumber(dt) or 0.016, 0.001, 0.05))
				end

				local lookVec = cam.CFrame.LookVector
				local flatLook = Vector3.new(lookVec.X, 0, lookVec.Z)

				local modeId = getCurrentFlyMode()
				if modeId == "invisible" then
					local basePos = ghostVirtualPos or (root and root.Position) or Vector3.zero
					local nextPos = basePos + moveVec
					ghostVirtualPos = nextPos

					if ghostFakeModel and ghostFakeModel.Parent and typeof(ghostFakeModel.PivotTo) == "function" then
						local targetCf = (flatLook.Magnitude > 0.001)
							and CFrame.lookAt(nextPos, nextPos + flatLook)
							or CFrame.new(nextPos)
						ghostFakeModel:PivotTo(targetCf)
					end
				elseif root and root.Parent then
					root.AssemblyLinearVelocity = Vector3.zero
					local nextPos = root.Position + moveVec
					if flatLook.Magnitude > 0.001 then
						root.CFrame = CFrame.lookAt(nextPos, nextPos + flatLook)
					else
						root.CFrame = CFrame.new(nextPos)
					end
				end
			end

			if antiVoidEnabled and root and root.Parent then
				local pos = root.Position
				if pos.Y >= -120 and pos.Y <= -100 then
					root.AssemblyLinearVelocity = Vector3.zero
					root.CFrame = CFrame.new(pos.X, 35, pos.Z)
				end
			end

			if autoCampfireNightEnabled and root and root.Parent then
				local t = Lighting.ClockTime
				local isNight = (t >= 18.2 or t <= 5.8)
				local now = os.clock()
				if isNight and (now - lastCampfireTeleportTick) >= 15 then
					lastCampfireTeleportTick = now
					teleportCharacterToPosition(findCampfirePosition())
				end
			end
		end)
		if not okStep then
			warn("[Enternal-Void PlayerTab] " .. tostring(stepErr))
		end
	end)

	local function cleanup()
		alive = false
		speedEnabled = false
		infJumpEnabled = false
		antiVoidEnabled = false
		autoCampfireNightEnabled = false
		if flyEnabled then
			pcall(stopFly)
		end
		if noclipEnabled then
			pcall(applyNoclipState, false)
		end
		if fovEnabled then
			local cam = workspace.CurrentCamera
			if typeof(cam) == "Instance" and cam:IsA("Camera") then
				pcall(function() cam.FieldOfView = defaultFov end)
			end
		end
		pcall(closePopup)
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
