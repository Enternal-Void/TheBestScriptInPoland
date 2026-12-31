local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer or Players.PlayerAdded:Wait()

local ANIMATION_RAW_URL = "https://raw.githubusercontent.com/Enternal-Void/TheBestScriptInPoland/refs/heads/Voidend/AnimacjonStart.lua"

local BOOT_LOGS = {
	"1 loading a script from the internet",
	"2 downloading files from GitHub",
	"3 pobieranie Gui i jego tlumaczenie",
	"4 downloading functions and how they work",
	"5 script is almost loaded",
	"6 checking if there was any activation of the Enternal-Void script HUB",
	"7 script successfully downloaded\nhave fun playing and thank you for using our script :)",
}

local INFO_BANNER_TEXT = "to open the script, click the right shift on PC and laptops, and on the phone click the rectangle with rounded corners :|)"

local function getGuiParent()
	local ok = pcall(function()
		local probe = Instance.new("Folder")
		probe.Parent = CoreGui
		probe:Destroy()
	end)
	if ok then
		return CoreGui
	end
	return LocalPlayer:WaitForChild("PlayerGui")
end

local function showOpenHintBanner(parentGui)
	if not parentGui then return end

	local banner = Instance.new("Frame")
	banner.Name = "EV_OpenHintBanner"
	banner.Size = UDim2.new(0, 560, 0, 50)
	banner.Position = UDim2.new(0.5, -280, 0.06, 0)
	banner.BackgroundColor3 = Color3.fromRGB(16, 18, 22)
	banner.BackgroundTransparency = 1
	banner.BorderSizePixel = 0
	banner.Parent = parentGui

	local constraint = Instance.new("UISizeConstraint")
	constraint.MaxSize = Vector2.new(580, 72)
	constraint.MinSize = Vector2.new(260, 42)
	constraint.Parent = banner

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 10)
	corner.Parent = banner

	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(68, 214, 110)
	stroke.Thickness = 1.4
	stroke.Transparency = 1
	stroke.Parent = banner

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, -24, 1, -10)
	label.Position = UDim2.fromOffset(12, 5)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamMedium
	label.TextSize = 13
	label.TextWrapped = true
	label.TextTransparency = 1
	label.TextColor3 = Color3.fromRGB(238, 244, 240)
	label.Text = INFO_BANNER_TEXT
	label.Parent = banner

	TweenService:Create(banner, TweenInfo.new(0.35), { BackgroundTransparency = 0.15 }):Play()
	TweenService:Create(stroke, TweenInfo.new(0.35), { Transparency = 0.25 }):Play()
	TweenService:Create(label, TweenInfo.new(0.35), { TextTransparency = 0 }):Play()

	task.delay(7, function()
		if not banner or not banner.Parent then return end
		TweenService:Create(banner, TweenInfo.new(0.45), { BackgroundTransparency = 1 }):Play()
		TweenService:Create(stroke, TweenInfo.new(0.45), { Transparency = 1 }):Play()
		local outTween = TweenService:Create(label, TweenInfo.new(0.45), { TextTransparency = 1 })
		outTween:Play()
		outTween.Completed:Connect(function()
			if banner and banner.Parent then
				banner:Destroy()
			end
		end)
	end)
end

local function playBuiltInStartupAnimation(onComplete)
	local guiRoot = getGuiParent()

	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "EV_StartupAnimationGui"
	screenGui.ResetOnSpawn = false
	screenGui.IgnoreGuiInset = true
	screenGui.DisplayOrder = 1000000
	screenGui.Parent = guiRoot

	local stage = Instance.new("Frame")
	stage.Name = "TransparentStage"
	stage.Size = UDim2.fromScale(1, 1)
	stage.BackgroundTransparency = 1
	stage.BorderSizePixel = 0
	stage.Parent = screenGui

	local borderFrame = Instance.new("Frame")
	borderFrame.Name = "RedScreenBorder"
	borderFrame.Size = UDim2.fromScale(1, 1)
	borderFrame.BackgroundTransparency = 1
	borderFrame.BorderSizePixel = 0
	borderFrame.ZIndex = 3
	borderFrame.Parent = screenGui

	local screenStroke = Instance.new("UIStroke")
	screenStroke.Color = Color3.fromRGB(235, 32, 48)
	screenStroke.Thickness = 5
	screenStroke.Transparency = 1
	screenStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	screenStroke.Parent = borderFrame

	local letterE = Instance.new("TextLabel")
	letterE.Size = UDim2.fromOffset(70, 84)
	letterE.Position = UDim2.new(-0.15, 0, 0.34, -42)
	letterE.BackgroundTransparency = 1
	letterE.Font = Enum.Font.GothamBlack
	letterE.TextSize = 64
	letterE.TextColor3 = Color3.fromRGB(245, 248, 250)
	letterE.Text = "E"
	letterE.ZIndex = 5
	letterE.Parent = stage

	local letterV = Instance.new("TextLabel")
	letterV.Size = UDim2.fromOffset(70, 84)
	letterV.Position = UDim2.new(1.15, 0, 0.34, -42)
	letterV.BackgroundTransparency = 1
	letterV.Font = Enum.Font.GothamBlack
	letterV.TextSize = 64
	letterV.TextColor3 = Color3.fromRGB(245, 248, 250)
	letterV.Text = "V"
	letterV.ZIndex = 5
	letterV.Parent = stage

	local fullBrandLabel = Instance.new("TextLabel")
	fullBrandLabel.Size = UDim2.new(0, 620, 0, 74)
	fullBrandLabel.Position = UDim2.new(0.5, -310, 0.34, -37)
	fullBrandLabel.BackgroundTransparency = 1
	fullBrandLabel.Font = Enum.Font.GothamBlack
	fullBrandLabel.TextSize = 48
	fullBrandLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	fullBrandLabel.Text = "Enternal-Void"
	fullBrandLabel.TextTransparency = 1
	fullBrandLabel.ZIndex = 6
	fullBrandLabel.Parent = stage

	local brandScale = Instance.new("UIScale")
	brandScale.Scale = 0.65
	brandScale.Parent = fullBrandLabel

	local barTrack = Instance.new("Frame")
	barTrack.Size = UDim2.new(0, 440, 0, 22)
	barTrack.Position = UDim2.new(0.5, -220, 0.45, 0)
	barTrack.BackgroundColor3 = Color3.fromRGB(14, 38, 22)
	barTrack.BackgroundTransparency = 1
	barTrack.BorderSizePixel = 0
	barTrack.ZIndex = 6
	barTrack.Parent = stage

	Instance.new("UICorner", barTrack).CornerRadius = UDim.new(1, 0)

	local trackStroke = Instance.new("UIStroke")
	trackStroke.Color = Color3.fromRGB(68, 224, 112)
	trackStroke.Thickness = 1.6
	trackStroke.Transparency = 1
	trackStroke.Parent = barTrack

	local barFill = Instance.new("Frame")
	barFill.Size = UDim2.new(0, 0, 1, 0)
	barFill.BackgroundColor3 = Color3.fromRGB(56, 214, 102)
	barFill.BackgroundTransparency = 1
	barFill.BorderSizePixel = 0
	barFill.ZIndex = 7
	barFill.Parent = barTrack

	Instance.new("UICorner", barFill).CornerRadius = UDim.new(1, 0)

	local grad = Instance.new("UIGradient")
	grad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(26, 120, 56)),
		ColorSequenceKeypoint.new(0.55, Color3.fromRGB(64, 226, 110)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(130, 250, 162)),
	})
	grad.Parent = barFill

	local percentLabel = Instance.new("TextLabel")
	percentLabel.Size = UDim2.new(0, 80, 0, 22)
	percentLabel.Position = UDim2.new(1, 8, 0, 0)
	percentLabel.BackgroundTransparency = 1
	percentLabel.Font = Enum.Font.GothamBold
	percentLabel.TextSize = 13
	percentLabel.TextXAlignment = Enum.TextXAlignment.Left
	percentLabel.TextColor3 = Color3.fromRGB(132, 248, 164)
	percentLabel.TextTransparency = 1
	percentLabel.Text = "0%"
	percentLabel.ZIndex = 7
	percentLabel.Parent = barTrack

	local logContainer = Instance.new("Frame")
	logContainer.Size = UDim2.new(0, 560, 0, 130)
	logContainer.Position = UDim2.new(0.5, -280, 0.51, 0)
	logContainer.BackgroundTransparency = 1
	logContainer.ClipsDescendants = true
	logContainer.ZIndex = 6
	logContainer.Parent = stage

	local activeRows = {}

	local function pushLog(msg, idx)
		for _, item in ipairs(activeRows) do
			TweenService:Create(item.label, TweenInfo.new(0.28), {
				Position = item.label.Position + UDim2.fromOffset(0, 28),
			}):Play()
		end

		if #activeRows >= 2 then
			local oldest = table.remove(activeRows, 1)
			if oldest and oldest.label and oldest.label.Parent then
				local fade = TweenService:Create(oldest.label, TweenInfo.new(0.55), {
					TextTransparency = 1,
					Position = oldest.label.Position + UDim2.fromOffset(0, 12),
				})
				fade:Play()
				fade.Completed:Connect(function()
					if oldest.label and oldest.label.Parent then
						oldest.label:Destroy()
					end
				end)
			end
		end

		local isLast = (idx == #BOOT_LOGS)
		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -16, 0, isLast and 44 or 24)
		lbl.Position = UDim2.fromOffset(8, 0)
		lbl.BackgroundTransparency = 1
		lbl.Font = isLast and Enum.Font.GothamBold or Enum.Font.GothamMedium
		lbl.TextSize = 13
		lbl.TextWrapped = true
		lbl.TextXAlignment = Enum.TextXAlignment.Center
		lbl.TextColor3 = isLast and Color3.fromRGB(145, 255, 175) or Color3.fromRGB(235, 240, 238)
		lbl.TextTransparency = 1
		lbl.Text = msg
		lbl.ZIndex = 7
		lbl.Parent = logContainer

		TweenService:Create(lbl, TweenInfo.new(0.28), { TextTransparency = 0 }):Play()
		table.insert(activeRows, { label = lbl })
	end

	task.spawn(function()
		local tE = TweenService:Create(letterE, TweenInfo.new(0.55, Enum.EasingStyle.Quint, Enum.EasingOut), {
			Position = UDim2.new(0.5, -54, 0.34, -42),
		})
		local tV = TweenService:Create(letterV, TweenInfo.new(0.55, Enum.EasingStyle.Quint, Enum.EasingOut), {
			Position = UDim2.new(0.5, -16, 0.34, -42),
		})
		tE:Play()
		tV:Play()
		tV.Completed:Wait()

		TweenService:Create(screenStroke, TweenInfo.new(0.32), { Transparency = 0.05 }):Play()
		TweenService:Create(letterE, TweenInfo.new(0.22), { TextTransparency = 1 }):Play()
		TweenService:Create(letterV, TweenInfo.new(0.22), { TextTransparency = 1 }):Play()
		TweenService:Create(fullBrandLabel, TweenInfo.new(0.4, Enum.EasingStyle.Quint, Enum.EasingOut), { TextTransparency = 0 }):Play()
		TweenService:Create(brandScale, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingOut), { Scale = 1 }):Play()

		task.wait(0.25)

		TweenService:Create(barTrack, TweenInfo.new(0.3), { BackgroundTransparency = 0.15 }):Play()
		TweenService:Create(trackStroke, TweenInfo.new(0.3), { Transparency = 0.1 }):Play()
		TweenService:Create(barFill, TweenInfo.new(0.3), { BackgroundTransparency = 0 }):Play()
		TweenService:Create(percentLabel, TweenInfo.new(0.3), { TextTransparency = 0 }):Play()

		for i, msg in ipairs(BOOT_LOGS) do
			pushLog(msg, i)
			local pct = (i == #BOOT_LOGS) and 100 or math.clamp(math.floor((i / #BOOT_LOGS) * 100), 0, 100)
			percentLabel.Text = tostring(pct) .. "%"
			TweenService:Create(barFill, TweenInfo.new(0.38), { Size = UDim2.new(pct / 100, 0, 1, 0) }):Play()
			task.wait(i == #BOOT_LOGS and 0.65 or 0.48)
		end

		local fadeOut = TweenService:Create(screenStroke, TweenInfo.new(0.4), { Transparency = 1 })
		TweenService:Create(fullBrandLabel, TweenInfo.new(0.35), { TextTransparency = 1 }):Play()
		TweenService:Create(barTrack, TweenInfo.new(0.35), { BackgroundTransparency = 1 }):Play()
		TweenService:Create(trackStroke, TweenInfo.new(0.35), { Transparency = 1 }):Play()
		TweenService:Create(barFill, TweenInfo.new(0.35), { BackgroundTransparency = 1 }):Play()
		TweenService:Create(percentLabel, TweenInfo.new(0.35), { TextTransparency = 1 }):Play()
		for _, item in ipairs(activeRows) do
			if item.label and item.label.Parent then
				TweenService:Create(item.label, TweenInfo.new(0.35), { TextTransparency = 1 }):Play()
			end
		end
		fadeOut:Play()
		fadeOut.Completed:Wait()

		if screenGui and screenGui.Parent then
			screenGui:Destroy()
		end

		if type(onComplete) == "function" then
			pcall(onComplete)
		end

		showOpenHintBanner(guiRoot)
	end)
end

local function fetchRemoteRunner(url)
	local fetchedMod = nil
	local doneFetch = false

	task.spawn(function()
		local okHttp, src = pcall(function()
			return game:HttpGet(url)
		end)
		if okHttp and type(src) == "string" and src ~= "" then
			local fn = loadstring(src)
			if type(fn) == "function" then
				local okRun, res = pcall(fn)
				if okRun then
					fetchedMod = res
				end
			end
		end
		doneFetch = true
	end)

	local startClock = os.clock()
	while not doneFetch and (os.clock() - startClock) < 2.5 do
		task.wait(0.05)
	end

	if type(fetchedMod) == "function" then
		return fetchedMod
	elseif type(fetchedMod) == "table" then
		for _, key in ipairs({ "Play", "Start", "Run", "Init", "Build", "Animate" }) do
			if type(fetchedMod[key]) == "function" then
				return fetchedMod[key]
			end
		end
	end

	return nil
end

local function startScriptWithAnimation(onReady)
	local finished = false
	local function finishOnce()
		if finished then return end
		finished = true
		if type(onReady) == "function" then
			task.defer(onReady)
		end
	end

	local remoteRunner = fetchRemoteRunner(ANIMATION_RAW_URL)
	if type(remoteRunner) == "function" then
		task.spawn(function()
			local ok = pcall(function()
				remoteRunner(finishOnce)
			end)
			if not ok then
				playBuiltInStartupAnimation(finishOnce)
				return
			end
			local t0 = os.clock()
			while not finished and (os.clock() - t0) < 8 do
				task.wait(0.05)
			end
			if not finished then
				playBuiltInStartupAnimation(finishOnce)
			end
		end)
	else
		playBuiltInStartupAnimation(finishOnce)
	end
end

-- Uruchomienie: najpierw animacja bez czarnego tła, po niej GUI i funkcje
startScriptWithAnimation(function()
	-- Tutaj wpinasz swój kod ładujący WindUI / funkcje / teleportitems.lua
end)
