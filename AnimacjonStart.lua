local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer or Players.PlayerAdded:Wait()

local BOOT_LOGS = {
	"1 loading a script from the internet",
	"2 downloading files from GitHub",
	"3 pobieranie Gui i jego tlumaczenie",
	"4 downloading functions and how they work",
	"5 script is almost loaded",
	"6 checking if there was any activation of the Enternal-Void script HUB",
	"7 script successfully downloaded\nhave fun playing and thank you for using our script :)",
}

local INFO_BANNER_TEXT = "to open the script, click the right shift on PC and laptops, and on the phone click the rectangle with rounded corners :|) (mobile button coming next)"

local function getGuiParent()
	local ok, parent = pcall(function()
		return CoreGui
	end)
	if ok and parent then
		local testFolder = Instance.new("Folder")
		local canUseCore = pcall(function()
			testFolder.Parent = CoreGui
		end)
		testFolder:Destroy()
		if canUseCore then
			return CoreGui
		end
	end
	return LocalPlayer:WaitForChild("PlayerGui")
end

local function showOpenHintBanner(parentGui)
	local banner = Instance.new("Frame")
	banner.Name = "EV_OpenHintBanner"
	banner.Size = UDim2.new(0, 560, 0, 52)
	banner.Position = UDim2.new(0.5, -280, 0.06, 0)
	banner.BackgroundColor3 = Color3.fromRGB(16, 18, 22)
	banner.BackgroundTransparency = 1
	banner.BorderSizePixel = 0
	banner.Parent = parentGui

	local constraint = Instance.new("UISizeConstraint")
	constraint.MaxSize = Vector2.new(580, 74)
	constraint.MinSize = Vector2.new(260, 44)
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

	TweenService:Create(banner, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingOut), {
		BackgroundTransparency = 0.12,
	}):Play()
	TweenService:Create(stroke, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingOut), {
		Transparency = 0.25,
	}):Play()
	TweenService:Create(label, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingOut), {
		TextTransparency = 0,
	}):Play()

	task.delay(7, function()
		if not banner or not banner.Parent then return end
		TweenService:Create(banner, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingIn), {
			BackgroundTransparency = 1,
		}):Play()
		TweenService:Create(stroke, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingIn), {
			Transparency = 1,
		}):Play()
		local outTween = TweenService:Create(label, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingIn), {
			TextTransparency = 1,
		})
		outTween:Play()
		outTween.Completed:Connect(function()
			if banner and banner.Parent then
				banner:Destroy()
			end
		end)
	end)
end

local function PlayStartupAnimation(onComplete)
	local guiRoot = getGuiParent()

	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "EV_StartupAnimationGui"
	screenGui.ResetOnSpawn = false
	screenGui.IgnoreGuiInset = true
	screenGui.DisplayOrder = 1000000
	screenGui.Parent = guiRoot

	-- Tło ekranu
	local backdrop = Instance.new("Frame")
	backdrop.Name = "Backdrop"
	backdrop.Size = UDim2.fromScale(1, 1)
	backdrop.BackgroundColor3 = Color3.fromRGB(8, 9, 11)
	backdrop.BackgroundTransparency = 0
	backdrop.BorderSizePixel = 0
	backdrop.Parent = screenGui

	-- Czerwone obramowanie całego ekranu (aktywowane gdy E i V spotkają się na środku)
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

	-- Litery E i V wjeżdżające z lewej i prawej na środek
	local letterE = Instance.new("TextLabel")
	letterE.Name = "LetterE"
	letterE.Size = UDim2.fromOffset(70, 84)
	letterE.Position = UDim2.new(-0.15, 0, 0.34, -42)
	letterE.BackgroundTransparency = 1
	letterE.Font = Enum.Font.GothamBlack
	letterE.TextSize = 64
	letterE.TextColor3 = Color3.fromRGB(245, 248, 250)
	letterE.Text = "E"
	letterE.ZIndex = 5
	letterE.Parent = backdrop

	local letterV = Instance.new("TextLabel")
	letterV.Name = "LetterV"
	letterV.Size = UDim2.fromOffset(70, 84)
	letterV.Position = UDim2.new(1.15, 0, 0.34, -42)
	letterV.BackgroundTransparency = 1
	letterV.Font = Enum.Font.GothamBlack
	letterV.TextSize = 64
	letterV.TextColor3 = Color3.fromRGB(245, 248, 250)
	letterV.Text = "V"
	letterV.ZIndex = 5
	letterV.Parent = backdrop

	-- Pełny napis rozwijający się z E i V
	local fullBrandLabel = Instance.new("TextLabel")
	fullBrandLabel.Name = "FullBrandTitle"
	fullBrandLabel.Size = UDim2.new(0, 620, 0, 74)
	fullBrandLabel.Position = UDim2.new(0.5, -310, 0.34, -37)
	fullBrandLabel.BackgroundTransparency = 1
	fullBrandLabel.Font = Enum.Font.GothamBlack
	fullBrandLabel.TextSize = 48
	fullBrandLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	fullBrandLabel.Text = "Enternal-Void"
	fullBrandLabel.TextTransparency = 1
	fullBrandLabel.ZIndex = 6
	fullBrandLabel.Parent = backdrop

	local brandScale = Instance.new("UIScale")
	brandScale.Scale = 0.65
	brandScale.Parent = fullBrandLabel

	-- Zielono-jasno-ciemny pasek ładowania
	local barTrack = Instance.new("Frame")
	barTrack.Name = "GreenProgressTrack"
	barTrack.Size = UDim2.new(0, 440, 0, 22)
	barTrack.Position = UDim2.new(0.5, -220, 0.45, 0)
	barTrack.BackgroundColor3 = Color3.fromRGB(14, 38, 22) -- ciemnozielony
	barTrack.BackgroundTransparency = 1
	barTrack.BorderSizePixel = 0
	barTrack.ZIndex = 6
	barTrack.Parent = backdrop

	local trackCorner = Instance.new("UICorner")
	trackCorner.CornerRadius = UDim.new(1, 0)
	trackCorner.Parent = barTrack

	local trackStroke = Instance.new("UIStroke")
	trackStroke.Color = Color3.fromRGB(68, 224, 112) -- jasnozielony obrys
	trackStroke.Thickness = 1.6
	trackStroke.Transparency = 1
	trackStroke.Parent = barTrack

	local barFill = Instance.new("Frame")
	barFill.Name = "GreenProgressFill"
	barFill.Size = UDim2.new(0, 0, 1, 0)
	barFill.Position = UDim2.fromScale(0, 0)
	barFill.BackgroundColor3 = Color3.fromRGB(56, 214, 102) -- jasnozielony pasek
	barFill.BackgroundTransparency = 1
	barFill.BorderSizePixel = 0
	barFill.ZIndex = 7
	barFill.Parent = barTrack

	local fillCorner = Instance.new("UICorner")
	fillCorner.CornerRadius = UDim.new(1, 0)
	fillCorner.Parent = barFill

	local fillGradient = Instance.new("UIGradient")
	fillGradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(26, 120, 56)),   -- ciemnozielony
		ColorSequenceKeypoint.new(0.55, Color3.fromRGB(64, 226, 110)), -- jasnozielony
		ColorSequenceKeypoint.new(1, Color3.fromRGB(130, 250, 162)), -- bardzo jasny zielony akcent
	})
	fillGradient.Parent = barFill

	local percentLabel = Instance.new("TextLabel")
	percentLabel.Name = "PercentText"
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

	-- Kontener przesuwających się napisów pod paskiem
	local logContainer = Instance.new("Frame")
	logContainer.Name = "BootLogContainer"
	logContainer.Size = UDim2.new(0, 560, 0, 130)
	logContainer.Position = UDim2.new(0.5, -280, 0.51, 0)
	logContainer.BackgroundTransparency = 1
	logContainer.ClipsDescendants = true
	logContainer.ZIndex = 6
	logContainer.Parent = backdrop

	local activeLogRows = {}

	local function pushLogMessage(textStr, indexNum)
		-- Przesuń istniejące wpisy w dół
		for _, rowInfo in ipairs(activeLogRows) do
			local targetPos = rowInfo.label.Position + UDim2.fromOffset(0, 28)
			TweenService:Create(rowInfo.label, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingOut), {
				Position = targetPos,
			}):Play()
		end

		-- Gdy pojawia się 3. napis lub więcej, najstarszy wpis powoli zanika
		if #activeLogRows >= 2 then
			local oldest = table.remove(activeLogRows, 1)
			if oldest and oldest.label and oldest.label.Parent then
				local fadeTween = TweenService:Create(oldest.label, TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingInOut), {
					TextTransparency = 1,
					Position = oldest.label.Position + UDim2.fromOffset(0, 12),
				})
				fadeTween:Play()
				fadeTween.Completed:Connect(function()
					if oldest.label and oldest.label.Parent then
						oldest.label:Destroy()
					end
				end)
			end
		end

		local isLast = (indexNum == #BOOT_LOGS)
		local row = Instance.new("TextLabel")
		row.Name = "LogRow_" .. tostring(indexNum)
		row.Size = UDim2.new(1, -16, 0, isLast and 44 or 24)
		row.Position = UDim2.fromOffset(8, 0)
		row.BackgroundTransparency = 1
		row.Font = isLast and Enum.Font.GothamBold or Enum.Font.GothamMedium
		row.TextSize = isLast and 13 or 13
		row.TextWrapped = true
		row.TextXAlignment = Enum.TextXAlignment.Center
		row.TextColor3 = isLast and Color3.fromRGB(145, 255, 175) or Color3.fromRGB(220, 228, 224)
		row.TextTransparency = 1
		row.Text = textStr
		row.ZIndex = 7
		row.Parent = logContainer

		TweenService:Create(row, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingOut), {
			TextTransparency = 0,
		}):Play()

		table.insert(activeLogRows, { label = row })
	end

	task.spawn(function()
		-- 1. E z lewej i V z prawej wjeżdżają na środek w tym samym momencie
		local tweenE = TweenService:Create(letterE, TweenInfo.new(0.55, Enum.EasingStyle.Quint, Enum.EasingOut), {
			Position = UDim2.new(0.5, -54, 0.34, -42),
		})
		local tweenV = TweenService:Create(letterV, TweenInfo.new(0.55, Enum.EasingStyle.Quint, Enum.EasingOut), {
			Position = UDim2.new(0.5, -16, 0.34, -42),
		})

		tweenE:Play()
		tweenV:Play()
		tweenV.Completed:Wait()

		-- 2. Czerwone obramowanie całego ekranu + rozwinięcie napisu Enternal-Void z E i V
		TweenService:Create(screenStroke, TweenInfo.new(0.32, Enum.EasingStyle.Quad, Enum.EasingOut), {
			Transparency = 0.05,
		}):Play()

		TweenService:Create(letterE, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingOut), {
			TextTransparency = 1,
		}):Play()
		TweenService:Create(letterV, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingOut), {
			TextTransparency = 1,
		}):Play()

		TweenService:Create(fullBrandLabel, TweenInfo.new(0.4, Enum.EasingStyle.Quint, Enum.EasingOut), {
			TextTransparency = 0,
		}):Play()
		TweenService:Create(brandScale, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingOut), {
			Scale = 1,
		}):Play()

		task.wait(0.25)

		-- 3. Pokazanie zielonego paska ładowania
		TweenService:Create(barTrack, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingOut), {
			BackgroundTransparency = 0.15,
		}):Play()
		TweenService:Create(trackStroke, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingOut), {
			Transparency = 0.1,
		}):Play()
		TweenService:Create(barFill, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingOut), {
			BackgroundTransparency = 0,
		}):Play()
		TweenService:Create(percentLabel, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingOut), {
			TextTransparency = 0,
		}):Play()

		-- 4. Kolejne komunikaty + pasek dochodzący do 100%
		for i, msg in ipairs(BOOT_LOGS) do
			pushLogMessage(msg, i)
			local targetPct = math.clamp(math.floor((i / #BOOT_LOGS) * 100), 0, 100)
			if i == #BOOT_LOGS then
				targetPct = 100
			end
			percentLabel.Text = tostring(targetPct) .. "%"
			TweenService:Create(barFill, TweenInfo.new(0.38, Enum.EasingStyle.Quad, Enum.EasingOut), {
				Size = UDim2.new(targetPct / 100, 0, 1, 0),
			}):Play()

			task.wait(i == #BOOT_LOGS and 0.65 or 0.48)
		end

		-- 5. Wszystko z animacji zanika, uruchamia się skrypt/GUI i wyświetla info
		local fadeBackdrop = TweenService:Create(backdrop, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingInOut), {
			BackgroundTransparency = 1,
		})
		local fadeBorder = TweenService:Create(screenStroke, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingInOut), {
			Transparency = 1,
		})
		TweenService:Create(fullBrandLabel, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingInOut), {
			TextTransparency = 1,
		}):Play()
		TweenService:Create(barTrack, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingInOut), {
			BackgroundTransparency = 1,
		}):Play()
		TweenService:Create(trackStroke, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingInOut), {
			Transparency = 1,
		}):Play()
		TweenService:Create(barFill, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingInOut), {
			BackgroundTransparency = 1,
		}):Play()
		TweenService:Create(percentLabel, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingInOut), {
			TextTransparency = 1,
		}):Play()

		for _, rowInfo in ipairs(activeLogRows) do
			if rowInfo.label and rowInfo.label.Parent then
				TweenService:Create(rowInfo.label, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingInOut), {
					TextTransparency = 1,
				}):Play()
			end
		end

		fadeBackdrop:Play()
		fadeBorder:Play()
		fadeBackdrop.Completed:Wait()

		if screenGui and screenGui.Parent then
			screenGui:Destroy()
		end

		if type(onComplete) == "function" then
			pcall(onComplete)
		end

		showOpenHintBanner(guiRoot)
	end)
end

return {
	Play = PlayStartupAnimation,
	Build = PlayStartupAnimation,
}
