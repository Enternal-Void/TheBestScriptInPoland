local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CoreGui = game:GetService("CoreGui")
local Debris = game:GetService("Debris")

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
EV.ActiveFeatures = EV.ActiveFeatures or {}

local DESTINATIONS = {
	"MainFire",
	"Crafting",
	"Player",
	"Void",
	"Volcano",
}

local TELEPORT_SPEEDS = {
	"Ultra wolna",
	"Wolna",
	"Średnia",
	"Szybka",
	"Ultra szybka",
}

local ITEM_GROUPS = {
	{
		Id = "crafting",
		Title = "1. Craftingu",
		Items = {
			"Log", "Chair", "Bolt", "Sheet Metal", "UFO Junk", "UFO Component",
			"Broken Fan", "Old Radio", "Gears", "Broken Microwave", "Tyre",
			"Metal Chair", "Old Car Engine", "Washing Machine", "Cultist Experiment",
			"Cultist Prototype", "UFO Scrap", "Cultist Gem", "Gem of the Forest Fragment",
			"Gem of the Forest", "Raw Obsidiron Ore", "Scalding Obsidiron Ingot",
			"Obsidiron Ingot", "Broken Obsidiron Ore",
		},
	},
	{
		Id = "fuel",
		Title = "2. Paliwo",
		Items = {
			"Log", "Chair", "Coal", "Fuel Canister", "Oil Barrel", "Corpse", "Biofuel",
		},
	},
	{
		Id = "food",
		Title = "3. Jedzenie",
		Items = {
			"Apple", "Cake", "Cooked Steak", "Cooked Morsel", "Ribs", "Salmon",
			"Cooked Salmon", "Cooked Ribs", "Mackerel", "Strawberry", "Cooked Mackerel",
			"Steak", "Morsel", "Berry", "Carrot", "Stew", "Hearty Stew", "Corn",
			"Pumpkin", "Meat? Sandwich", "Seafood Chowder", "Steak Dinner",
			"Pumpkin Soup", "BBQ Ribs", "Carrot Cake", "Jar o' Jelly", "Clownfish",
			"Swordfish", "Jellyfish", "Char", "Eel", "Shark", "Cooked Clownfish",
			"Cooked Swordfish", "Cooked Jellyfish", "Cooked Char", "Cooked Eel",
			"Cooked Shark", "Chili", "Candy Apple", "Honeycomb", "Lava Eel",
			"Cooked Lava Eel", "Lionfish", "Cooked Lionfish", "Morsel?",
			"Raw Steak", "Raw Morsel",
		},
	},
	{
		Id = "bandages_medkits",
		Title = "4. Bandaże i apteczki",
		Items = {
			"Bandage", "Medkit",
		},
	},
	{
		Id = "equipment",
		Title = "5. Wyposażenie",
		Items = {
			"Happy’s Scythe", "Infernal Sword", "Infernal Sack", "Infernal Crossbow",
			"Giant Sack", "Woodsman's Axe", "Strong Axe", "Corrupted Axe", "Chainsaw",
			"Spear", "Poison Spear", "Poison Claws", "Morningstar", "Poison Armour",
			"Alien Armour", "Thorn Body", "Iron Body", "Laser Cannon", "Strong Flashlight",
			"Ice Sword", "Tactical Shotgun", "Scythe", "Vampire Cloak", "Kunai",
			"Infernal Helmet", "Polar Bear Hat", "Mammoth Helmet", "Dynamite",
			"Impact Grenade", "Revolver", "Rifle", "Revolver Ammo", "Rifle Ammo",
			"Good Sack", "Good Axe", "Frozen Shuriken", "Snowball", "Leather Body",
			"Riot Shield", "Red Key", "Blue Key", "Yellow Key", "Grey Key", "Frog Key",
			"Chili Seeds", "Flower Seeds", "Berry Seeds", "Firefly Seeds", "Old Rod",
			"Good Rod", "Strong Rod", "Old Taming Flute", "Old Flashlight", "Laser Sword",
			"Ice Axe", "Good Taming Flute", "Strong Taming Flute", "Brightwood Tree Seeds",
			"Dissolve Ray", "Earmuffs", "Hammer", "Honey Spear", "Ice Bow", "Ice Skates",
			"Katana", "Laser Shotgun", "Obsidiron Body", "Obsidiron Hammer", "Ray Gun",
			"Trident", "Vampire Scythe",
		},
	},
	{
		Id = "pelts",
		Title = "6. Skóry zwierząt",
		Items = {
			"Bunny Foot", "Wolf Pelt", "Alpha Wolf Pelt", "Bear Pelt",
			"Arctic Fox Pelt", "Polar Bear Pelt", "Scorpion Shell", "Cultist King Antler",
			"Boar Tusks", "Blue Frog Legs", "Arctic Fox Skin", "Polar Bear Skin",
			"Arctic Fox Fur", "Purple Fur Tuft", "Feathers",
		},
	},
	{
		Id = "kids_items",
		Title = "7. Kids items",
		Items = {
			"Dino Kid's Lunchbox", "Dino Kid's Yoyo", "Dino Kid Polaroid", "Dino Kid's Crayon",
			"Squid Kid's Lunchbox", "Squid Kid's Pocket Watch", "Squid Kid's Squid Toy",
			"Kraken Kid's Lunchbox", "Kraken Kid's Seashell", "Kraken Kid's Kraken Toy",
			"Koala Kid's Lunchbox", "Koala Kid's Koala Toy", "Koala Kid's Dreamcatcher",
			"Dinosaur Egg",
		},
	},
	{
		Id = "meteors",
		Title = "8. Meteoryty",
		Items = {
			"Meteor Shard", "Gold Shard", "Raw Obsidiron Ore",
			"Scalding Obsidiron Ingot", "Obsidiron Ingot", "Broken Obsidiron Ore",
		},
	},
}

local function boostSimulationRadius()
	pcall(function()
		if typeof(setsimulationradius) == "function" then
			setsimulationradius(math.huge, math.huge)
		end
		if LocalPlayer and typeof(sethiddenproperty) == "function" then
			sethiddenproperty(LocalPlayer, "SimulationRadius", 10000)
			sethiddenproperty(LocalPlayer, "MaxSimulationRadius", 10000)
		end
	end)
end

local function getSpeedConfig(speedName)
	if speedName == "Ultra wolna" then
		return { mode = "interval", perSec = 1, delay = 1.0 }
	elseif speedName == "Wolna" then
		return { mode = "interval", perSec = 10, delay = 0.1 }
	elseif speedName == "Średnia" then
		return { mode = "interval", perSec = 25, delay = 1 / 25 }
	elseif speedName == "Szybka" then
		return { mode = "interval", perSec = 56, delay = 1 / 56 }
	elseif speedName == "Ultra szybka" then
		return { mode = "instant", perSec = math.huge, delay = 0 }
	end
	return { mode = "interval", perSec = 25, delay = 1 / 25 }
end

local function getPlayerRoot()
	local char = LocalPlayer and LocalPlayer.Character
	if not char then return nil end
	return char:FindFirstChild("HumanoidRootPart")
		or char:FindFirstChildWhichIsA("BasePart")
end

local function findMainFireCFrame()
	local mainFire = workspace:FindFirstChild("MainFire", true)
	if mainFire then
		if mainFire:IsA("BasePart") then
			return mainFire.CFrame
		elseif mainFire:IsA("Model") then
			local ok, pivot = pcall(function() return mainFire:GetPivot() end)
			if ok and typeof(pivot) == "CFrame" then
				return pivot
			end
			local part = mainFire.PrimaryPart or mainFire:FindFirstChildWhichIsA("BasePart", true)
			if part then
				return part.CFrame
			end
		end
	end
	return CFrame.new(0, 5, 0)
end

local function getVolcanoLava()
	local ok, lava = pcall(function()
		local map = workspace:FindFirstChild("Map")
		if not map then return nil end
		local landmarks = map:FindFirstChild("Landmarks")
		if not landmarks then return nil end
		local volcano = landmarks:FindFirstChild("Volcano")
		if not volcano then return nil end
		local functional = volcano:FindFirstChild("Functional")
		if not functional then return nil end
		return functional:FindFirstChild("Lava")
	end)
	return ok and lava or nil
end

local function getLavaBurnRemote()
	local ok, remote = pcall(function()
		local remotes = ReplicatedStorage:FindFirstChild("RemoteEvents")
		return remotes and remotes:FindFirstChild("RequestLavaBurnItem") or nil
	end)
	return ok and remote or nil
end

local function getItemPosition(item)
	if not item or not item.Parent then return nil end
	if item:IsA("BasePart") then
		return item.Position
	elseif item:IsA("Model") then
		local ok, pivot = pcall(function() return item:GetPivot() end)
		if ok and typeof(pivot) == "CFrame" then
			return pivot.Position
		end
		local part = item.PrimaryPart or item:FindFirstChildWhichIsA("BasePart", true)
		if part then return part.Position end
	elseif item:IsA("Tool") then
		local handle = item:FindFirstChild("Handle")
		if handle and handle:IsA("BasePart") then
			return handle.Position
		end
		local part = item:FindFirstChildWhichIsA("BasePart", true)
		if part then return part.Position end
	end
	return nil
end

local function preparePartForSpread(part, enableCollide)
	if not part or not part:IsA("BasePart") then return end
	pcall(function()
		part.Anchored = false
		if enableCollide ~= nil then
			part.CanCollide = enableCollide
		end
		part.AssemblyLinearVelocity = Vector3.zero
		part.AssemblyAngularVelocity = Vector3.zero
		part.Velocity = Vector3.zero
		part.RotVelocity = Vector3.zero
	end)
end

local function computeSpreadOffset(index)
	local i = math.max(1, tonumber(index) or 1)
	if i == 1 then
		return Vector3.zero
	end
	local ring = math.ceil((math.sqrt(4 * i - 3) - 1) / 2)
	local ringStart = 1 + 4 * (ring - 1) * ring / 2
	local posInRing = i - ringStart
	local slotsInRing = math.max(1, ring * 8)
	local angle = (posInRing / slotsInRing) * (math.pi * 2)
	local radius = ring * 2.4
	return Vector3.new(math.cos(angle) * radius, 0, math.sin(angle) * radius)
end

local function applyGentleRepulsionFromNearby(item, spreadPos)
	task.delay(0.04, function()
		if not item or not item.Parent then return end
		pcall(function()
			local center = getItemPosition(item) or spreadPos
			local pushVec = Vector3.zero
			for _, other in ipairs(workspace:GetDescendants()) do
				if other ~= item and (other:IsA("BasePart") or other:IsA("Model") or other:IsA("Tool")) then
					local char = LocalPlayer and LocalPlayer.Character
					if not (char and (other == char or other:IsDescendantOf(char))) then
						local otherPos = getItemPosition(other)
						if otherPos then
							local delta = center - otherPos
							local horiz = Vector3.new(delta.X, 0, delta.Z)
							local dist = horiz.Magnitude
							if dist > 0.01 and dist < 2.2 then
								pushVec += horiz.Unit * ((2.2 - dist) * 2.5)
							end
						end
					end
				end
			end
			if pushVec.Magnitude > 0.05 then
				local clampedPush = Vector3.new(
					math.clamp(pushVec.X, -8, 8),
					0,
					math.clamp(pushVec.Z, -8, 8)
				)
				if item:IsA("BasePart") then
					item.AssemblyLinearVelocity = clampedPush
				elseif item:IsA("Model") or item:IsA("Tool") then
					for _, d in ipairs(item:GetDescendants()) do
						if d:IsA("BasePart") then
							d.AssemblyLinearVelocity = clampedPush
						end
					end
				end
			end
		end)
	end)
end

local function moveItemToCFrame(item, targetCf)
	if not item or not item.Parent then return false end
	boostSimulationRadius()
	local moved = false
	pcall(function()
		if item:IsA("BasePart") then
			preparePartForSpread(item, true)
			item.CFrame = targetCf
			preparePartForSpread(item, true)
			moved = true
		elseif item:IsA("Model") then
			for _, d in ipairs(item:GetDescendants()) do
				if d:IsA("BasePart") then
					preparePartForSpread(d, true)
				end
			end
			if typeof(item.PivotTo) == "function" then
				item:PivotTo(targetCf)
				moved = true
			elseif item.PrimaryPart then
				item.PrimaryPart.CFrame = targetCf
				moved = true
			else
				local part = item:FindFirstChildWhichIsA("BasePart", true)
				if part then
					part.CFrame = targetCf
					moved = true
				end
			end
			for _, d in ipairs(item:GetDescendants()) do
				if d:IsA("BasePart") then
					preparePartForSpread(d, true)
				end
			end
		elseif item:IsA("Tool") then
			for _, d in ipairs(item:GetDescendants()) do
				if d:IsA("BasePart") then
					preparePartForSpread(d, true)
				end
			end
			local handle = item:FindFirstChild("Handle") or item:FindFirstChildWhichIsA("BasePart", true)
			if handle and handle:IsA("BasePart") then
				handle.CFrame = targetCf
				moved = true
			end
		end
	end)
	if moved then
		applyGentleRepulsionFromNearby(item, targetCf.Position)
	end
	return moved
end

local function resolveTargetCFrame(destName, heightOffset, spreadIndex)
	local yBoost = math.clamp(tonumber(heightOffset) or 1, 1, 70)
	local spread = computeSpreadOffset(spreadIndex)
	local root = getPlayerRoot()
	local baseY = root and root.Position.Y or 5

	local basePos
	if destName == "MainFire" then
		local fireCf = findMainFireCFrame()
		basePos = Vector3.new(fireCf.X, fireCf.Y + yBoost, fireCf.Z)
	elseif destName == "Crafting" then
		basePos = Vector3.new(20, baseY + yBoost, -6)
	elseif destName == "Player" then
		if root then
			local front = root.CFrame * CFrame.new(0, 0, -4)
			basePos = Vector3.new(front.X, root.Position.Y + yBoost, front.Z)
		else
			basePos = Vector3.new(0, yBoost, 0)
		end
	elseif destName == "Void" then
		basePos = Vector3.new(-1, -67 + yBoost, 0)
	elseif destName == "Volcano" then
		local lava = getVolcanoLava()
		if lava and lava:IsA("BasePart") then
			basePos = Vector3.new(lava.Position.X, lava.Position.Y + yBoost, lava.Position.Z)
		else
			basePos = Vector3.new(0, yBoost, 0)
		end
	else
		basePos = Vector3.new(0, baseY + yBoost, 0)
	end

	return CFrame.new(basePos + spread)
end

local function teleportItemToDestination(item, destName, heightOffset, spreadIndex)
	if not item or not item.Parent then
		return false, "missing_item"
	end

	if destName == "Volcano" then
		local lava = getVolcanoLava()
		local remote = getLavaBurnRemote()
		local usedRemote = false
		if remote and lava and typeof(remote.InvokeServer) == "function" then
			local okInvoke = pcall(function()
				remote:InvokeServer(item, lava)
			end)
			usedRemote = okInvoke
		end
		local cf = resolveTargetCFrame("Volcano", heightOffset, spreadIndex)
		local okMove = moveItemToCFrame(item, cf)
		return (usedRemote or okMove), "Volcano"
	end

	local targetCf = resolveTargetCFrame(destName, heightOffset, spreadIndex)
	local okMove = moveItemToCFrame(item, targetCf)
	return okMove, destName
end

local function isCandidateItem(obj, char)
	if not obj or not obj.Parent then return false end
	if char and (obj == char or obj:IsDescendantOf(char)) then return false end
	if obj:IsA("Tool") then
		return true
	elseif obj:IsA("Model") then
		if obj:FindFirstChildOfClass("Humanoid") then return false end
		if obj.PrimaryPart ~= nil or obj:FindFirstChildWhichIsA("BasePart", true) ~= nil then
			return true
		end
	elseif obj:IsA("BasePart") then
		if obj.Name == "Baseplate" or obj.Name == "Terrain" or obj.Name == "Lava" then return false end
		if obj.Parent and obj.Parent:IsA("Model") and obj.Parent:FindFirstChildOfClass("Humanoid") then
			return false
		end
		return true
	end
	return false
end

local function trimStr(s)
	return tostring(s or ""):match("^%s*(.-)%s*$") or ""
end

local function matchesExactOrCaseName(objName, selectedName)
	local a = trimStr(objName)
	local b = trimStr(selectedName)
	if a == "" or b == "" then return false end
	return a:lower() == b:lower()
end

-- Łapie WYŁĄCZNIE nazwy zaczynające się od wpisanych liter (od 1 litery wzwyż); ALL / puste -> wszystkie z listy
local function filterGroupItems(items, query)
	local q = trimStr(query)
	if q == "" or q:upper() == "ALL" then
		local copy = {}
		for _, v in ipairs(items) do table.insert(copy, v) end
		return copy, true
	end

	local qLower = q:lower()
	local prefixMatches = {}
	for _, name in ipairs(items) do
		local nLower = tostring(name):lower()
		if nLower:sub(1, #qLower) == qLower then
			table.insert(prefixMatches, name)
		end
	end
	return prefixMatches, false
end

local function resolveTab(Window, titleText)
	for _, fnName in ipairs({ "Tab", "AddTab", "CreateTab" }) do
		local fn = Window[fnName]
		if typeof(fn) == "function" then
			local ok, tab = pcall(fn, Window, { Title = titleText, Icon = "package", Locked = false })
			if ok and tab then
				return tab
			end
		end
	end
	return nil
end

local function safeUiCall(fn, ...)
	if typeof(fn) ~= "function" then return nil end
	local ok, res = pcall(fn, ...)
	if ok then return res end
	return nil
end

local function addSliderSafe(sec, opts)
	if typeof(sec.Slider) == "function" then
		local sl = safeUiCall(sec.Slider, sec, opts)
		if sl then return sl end
	end
	return safeUiCall(sec.Input, sec, {
		Title = opts.Title,
		Icon = opts.Icon,
		Placeholder = tostring(opts.Default or opts.Min or 1),
		Value = tostring(opts.Default or opts.Min or 1),
		Callback = function(txt)
			local num = tonumber(tostring(txt or ""):match("%-?%d+"))
			if num and type(opts.Callback) == "function" then
				opts.Callback(math.clamp(num, opts.Min or 1, opts.Max or 100))
			end
		end,
	})
end

local function Init(Window, WindUI, SignalAPI)
	if type(Window) ~= "table" then return nil end

	local alive = true
	local selectedDestination = "MainFire"
	local selectedSpeed = "Średnia"
	local bringLimit = 25
	local removeLimitToggle = false
	local heightSliderY = 5
	local antiVoidToggle = false
	local pickerGui = nil
	local notifGui = nil

	local function sendTeleportCountNotification(teleportedCount, destName)
		if not alive then return end
		local msg = string.format("Przeteleportowano %d itemów -> %s", tonumber(teleportedCount) or 0, tostring(destName or ""))
		local title = "Item Teleport"

		if type(EV.Notify) == "function" then
			pcall(function()
				EV.Notify(msg, title)
			end)
			return
		end

		if WindUI and typeof(WindUI.Notify) == "function" then
			pcall(function()
				WindUI:Notify({
					Title = title,
					Content = msg,
					Icon = "package-check",
					Duration = 4,
				})
			end)
		end

		pcall(function()
			if not notifGui or not notifGui.Parent then
				local sg = Instance.new("ScreenGui")
				sg.Name = "EV_TeleportCountNotifications"
				sg.ResetOnSpawn = false
				sg.DisplayOrder = 999999
				sg.IgnoreGuiInset = true
				local okParent = pcall(function() sg.Parent = CoreGui end)
				if not okParent then
					local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
					if pg then sg.Parent = pg end
				end
				notifGui = sg
			end
			if not notifGui then return end

			local card = Instance.new("Frame")
			card.Name = "EV_TeleportCountCard"
			card.Size = UDim2.fromOffset(350, 72)
			card.Position = UDim2.new(1, -366, 1, -92)
			card.BackgroundColor3 = Color3.fromRGB(20, 24, 34)
			card.BorderSizePixel = 0
			card.Parent = notifGui

			local corner = Instance.new("UICorner")
			corner.CornerRadius = UDim.new(0, 10)
			corner.Parent = card

			local stroke = Instance.new("UIStroke")
			stroke.Color = Color3.fromRGB(130, 18, 34)
			stroke.Thickness = 1.5
			stroke.Parent = card

			local titleLbl = Instance.new("TextLabel")
			titleLbl.Size = UDim2.new(1, -18, 0, 22)
			titleLbl.Position = UDim2.fromOffset(10, 8)
			titleLbl.BackgroundTransparency = 1
			titleLbl.TextXAlignment = Enum.TextXAlignment.Left
			titleLbl.Font = Enum.Font.GothamBold
			titleLbl.TextSize = 13
			titleLbl.TextColor3 = Color3.fromRGB(240, 244, 252)
			titleLbl.Text = title
			titleLbl.Parent = card

			local bodyLbl = Instance.new("TextLabel")
			bodyLbl.Size = UDim2.new(1, -18, 0, 32)
			bodyLbl.Position = UDim2.fromOffset(10, 32)
			bodyLbl.BackgroundTransparency = 1
			bodyLbl.TextXAlignment = Enum.TextXAlignment.Left
			bodyLbl.TextYAlignment = Enum.TextYAlignment.Top
			bodyLbl.Font = Enum.Font.Gotham
			bodyLbl.TextSize = 12
			bodyLbl.TextColor3 = Color3.fromRGB(210, 218, 232)
			bodyLbl.Text = msg
			bodyLbl.Parent = card

			Debris:AddItem(card, 4)
		end)
	end

	local function closePickerPanel()
		if pickerGui and pickerGui.Parent then
			pcall(function() pickerGui:Destroy() end)
		end
		pickerGui = nil
	end

	local function cleanup()
		if not alive then return end
		alive = false
		antiVoidToggle = false
		closePickerPanel()
		if notifGui and notifGui.Parent then
			pcall(function() notifGui:Destroy() end)
		end
		notifGui = nil
		EV.ActiveFeatures.ItemTeleport = nil
	end

	local apiObj = SignalAPI or Env.EV_SignalAPI or EV.SignalAPI
	if type(apiObj) == "table" and type(apiObj.OnScriptDisabled) == "function" then
		apiObj.OnScriptDisabled(cleanup)
	elseif type(EV.OnScriptDisabled) == "function" then
		EV.OnScriptDisabled(cleanup)
	end

	local function collectMatchedObjects(nameList)
		local char = LocalPlayer and LocalPlayer.Character
		local matched = {}
		local seen = {}

		for _, obj in ipairs(workspace:GetDescendants()) do
			if not seen[obj] and isCandidateItem(obj, char) then
				for _, targetName in ipairs(nameList) do
					if matchesExactOrCaseName(obj.Name, targetName) then
						local chosen = obj
						if obj:IsA("BasePart") and obj.Parent and (obj.Parent:IsA("Model") or obj.Parent:IsA("Tool")) then
							if matchesExactOrCaseName(obj.Parent.Name, targetName) then
								chosen = obj.Parent
							end
						end
						if not seen[chosen] then
							seen[chosen] = true
							table.insert(matched, chosen)
						end
						break
					end
				end
			end
		end

		return matched
	end

	local function runTeleportForNames(nameList)
		if not alive or type(nameList) ~= "table" or #nameList == 0 then
			sendTeleportCountNotification(0, selectedDestination)
			return 0
		end

		boostSimulationRadius()
		local matchedObjects = collectMatchedObjects(nameList)
		local maxCount = removeLimitToggle and #matchedObjects or math.min(#matchedObjects, bringLimit)
		local speedCfg = getSpeedConfig(selectedSpeed)
		local movedCount = 0

		if speedCfg.mode == "instant" then
			local doneSignal = Instance.new("BindableEvent")
			local completedTasks = 0
			if maxCount == 0 then
				doneSignal:Destroy()
				sendTeleportCountNotification(0, selectedDestination)
				return 0
			end
			for i = 1, maxCount do
				if not alive then break end
				local inst = matchedObjects[i]
				local idx = i
				task.spawn(function()
					if alive and inst and inst.Parent then
						local okMove = teleportItemToDestination(inst, selectedDestination, heightSliderY, idx)
						if okMove then
							movedCount += 1
						end
					end
					completedTasks += 1
					if completedTasks >= maxCount then
						doneSignal:Fire()
					end
				end)
			end
			if completedTasks < maxCount then
				doneSignal.Event:Wait()
			end
			doneSignal:Destroy()
			sendTeleportCountNotification(movedCount, selectedDestination)
			return movedCount
		end

		for i = 1, maxCount do
			if not alive then break end
			local inst = matchedObjects[i]
			if inst then
				local okMove = teleportItemToDestination(inst, selectedDestination, heightSliderY, i)
				if okMove then
					movedCount += 1
				end
				if i < maxCount and speedCfg.delay > 0 then
					task.wait(speedCfg.delay)
				end
			end
		end

		sendTeleportCountNotification(movedCount, selectedDestination)
		return movedCount
	end

	local function openExpandableGroupPicker(groupDef, initialSelected, onChangeMarks, onConfirmSelection)
		closePickerPanel()

		local sg = Instance.new("ScreenGui")
		sg.Name = "EV_ExpandableItemPicker"
		sg.ResetOnSpawn = false
		sg.DisplayOrder = 999998
		sg.IgnoreGuiInset = true
		local okParent = pcall(function() sg.Parent = CoreGui end)
		if not okParent then
			local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
			if pg then sg.Parent = pg end
		end
		pickerGui = sg

		local selectedSet = {}
		if type(initialSelected) == "table" then
			for _, name in ipairs(initialSelected) do
				selectedSet[name] = true
			end
		end
		local currentSearch = ""

		local function syncMarks()
			if type(onChangeMarks) == "function" then
				local markedList = {}
				for _, name in ipairs(groupDef.Items) do
					if selectedSet[name] then
						table.insert(markedList, name)
					end
				end
				onChangeMarks(markedList)
			end
		end

		local panel = Instance.new("Frame")
		panel.Name = "PickerPanel"
		panel.Size = UDim2.fromOffset(300, 460)
		panel.Position = UDim2.new(0.5, -150, 0.5, -230)
		panel.BackgroundColor3 = Color3.fromRGB(54, 10, 20)
		panel.BackgroundTransparency = 0.05
		panel.BorderSizePixel = 0
		panel.Parent = sg

		local panelCorner = Instance.new("UICorner")
		panelCorner.CornerRadius = UDim.new(0, 12)
		panelCorner.Parent = panel

		local searchBox = Instance.new("TextBox")
		searchBox.Size = UDim2.new(1, -24, 0, 36)
		searchBox.Position = UDim2.fromOffset(12, 12)
		searchBox.BackgroundColor3 = Color3.fromRGB(36, 6, 13)
		searchBox.BorderSizePixel = 0
		searchBox.Font = Enum.Font.Gotham
		searchBox.TextSize = 15
		searchBox.TextColor3 = Color3.fromRGB(246, 240, 242)
		searchBox.PlaceholderText = "Search..."
		searchBox.PlaceholderColor3 = Color3.fromRGB(165, 130, 138)
		searchBox.Text = ""
		searchBox.ClearTextOnFocus = false
		searchBox.Parent = panel

		local searchCorner = Instance.new("UICorner")
		searchCorner.CornerRadius = UDim.new(0, 8)
		searchCorner.Parent = searchBox

		local closeBtn = Instance.new("TextButton")
		closeBtn.Size = UDim2.fromOffset(24, 24)
		closeBtn.Position = UDim2.new(1, -28, 0, 4)
		closeBtn.BackgroundTransparency = 1
		closeBtn.Font = Enum.Font.GothamBold
		closeBtn.TextSize = 14
		closeBtn.TextColor3 = Color3.fromRGB(215, 190, 196)
		closeBtn.Text = "✕"
		closeBtn.Parent = panel
		closeBtn.MouseButton1Click:Connect(closePickerPanel)

		local allRowBtn = Instance.new("TextButton")
		allRowBtn.Size = UDim2.new(1, -24, 0, 32)
		allRowBtn.Position = UDim2.fromOffset(12, 54)
		allRowBtn.BackgroundColor3 = Color3.fromRGB(78, 14, 28)
		allRowBtn.BackgroundTransparency = 0.25
		allRowBtn.BorderSizePixel = 0
		allRowBtn.TextXAlignment = Enum.TextXAlignment.Left
		allRowBtn.Font = Enum.Font.GothamMedium
		allRowBtn.TextSize = 14
		allRowBtn.TextColor3 = Color3.fromRGB(246, 240, 242)
		allRowBtn.Text = "  All"
		allRowBtn.Parent = panel

		local allRowCorner = Instance.new("UICorner")
		allRowCorner.CornerRadius = UDim.new(0, 6)
		allRowCorner.Parent = allRowBtn

		local listScroll = Instance.new("ScrollingFrame")
		listScroll.Size = UDim2.new(1, -24, 1, -138)
		listScroll.Position = UDim2.fromOffset(12, 92)
		listScroll.BackgroundTransparency = 1
		listScroll.ScrollBarThickness = 4
		listScroll.CanvasSize = UDim2.fromOffset(0, 0)
		listScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
		listScroll.Parent = panel

		local listLayout = Instance.new("UIListLayout")
		listLayout.Padding = UDim.new(0, 3)
		listLayout.Parent = listScroll

		local confirmBtn = Instance.new("TextButton")
		confirmBtn.Size = UDim2.new(1, -24, 0, 34)
		confirmBtn.Position = UDim2.new(0, 12, 1, -42)
		confirmBtn.BackgroundColor3 = Color3.fromRGB(130, 18, 34)
		confirmBtn.BorderSizePixel = 0
		confirmBtn.Font = Enum.Font.GothamBold
		confirmBtn.TextSize = 13
		confirmBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
		confirmBtn.Text = "Teleportuj zaznaczone"
		confirmBtn.Parent = panel

		local confirmCorner = Instance.new("UICorner")
		confirmCorner.CornerRadius = UDim.new(0, 8)
		confirmCorner.Parent = confirmBtn

		local function rebuildRows()
			for _, child in ipairs(listScroll:GetChildren()) do
				if child:IsA("TextButton") then
					child:Destroy()
				end
			end

			local filtered = filterGroupItems(groupDef.Items, currentSearch)
			for _, itemName in ipairs(filtered) do
				local isSel = selectedSet[itemName] == true
				local rowBtn = Instance.new("TextButton")
				rowBtn.Size = UDim2.new(1, 0, 0, 32)
				rowBtn.BackgroundColor3 = isSel and Color3.fromRGB(98, 18, 36) or Color3.fromRGB(64, 12, 24)
				rowBtn.BackgroundTransparency = isSel and 0.15 or 0.72
				rowBtn.BorderSizePixel = 0
				rowBtn.TextXAlignment = Enum.TextXAlignment.Left
				rowBtn.Font = isSel and Enum.Font.GothamMedium or Enum.Font.Gotham
				rowBtn.TextSize = 14
				rowBtn.TextColor3 = Color3.fromRGB(244, 236, 238)
				rowBtn.Text = "  " .. itemName
				rowBtn.Parent = listScroll

				local rowCorner = Instance.new("UICorner")
				rowCorner.CornerRadius = UDim.new(0, 6)
				rowCorner.Parent = rowBtn

				rowBtn.MouseButton1Click:Connect(function()
					selectedSet[itemName] = not selectedSet[itemName]
					local active = selectedSet[itemName] == true
					rowBtn.BackgroundColor3 = active and Color3.fromRGB(98, 18, 36) or Color3.fromRGB(64, 12, 24)
					rowBtn.BackgroundTransparency = active and 0.15 or 0.72
					rowBtn.Font = active and Enum.Font.GothamMedium or Enum.Font.Gotham
					syncMarks()
				end)
			end
		end

		allRowBtn.MouseButton1Click:Connect(function()
			local filtered = filterGroupItems(groupDef.Items, currentSearch)
			local allSelected = #filtered > 0
			for _, name in ipairs(filtered) do
				if not selectedSet[name] then
					allSelected = false
					break
				end
			end
			for _, name in ipairs(filtered) do
				selectedSet[name] = not allSelected
			end
			syncMarks()
			rebuildRows()
		end)

		searchBox:GetPropertyChangedSignal("Text"):Connect(function()
			currentSearch = searchBox.Text
			rebuildRows()
		end)

		confirmBtn.MouseButton1Click:Connect(function()
			local chosen = {}
			for _, name in ipairs(groupDef.Items) do
				if selectedSet[name] then
					table.insert(chosen, name)
				end
			end
			syncMarks()
			closePickerPanel()
			if #chosen > 0 and type(onConfirmSelection) == "function" then
				onConfirmSelection(chosen)
			end
		end)

		rebuildRows()
	end

	local Tab = resolveTab(Window, "Item Teleport")
	if not Tab then return nil end

	local SecSettings = safeUiCall(Tab.Section, Tab, { Title = "Ustawienia teleportacji", Icon = "sliders", Opened = true }) or Tab

	local DestinationDropdown = safeUiCall(SecSettings.Dropdown, SecSettings, {
		Title = "Cel teleportacji",
		Icon = "map-pin",
		Values = DESTINATIONS,
		Value = selectedDestination,
		Callback = function(val)
			if not alive then return end
			if type(val) == "table" then val = val[1] end
			if type(val) == "string" and val ~= "" then
				selectedDestination = val
				EV.ItemTeleportDestination = val
			end
		end,
	})

	local SpeedDropdown = safeUiCall(SecSettings.Dropdown, SecSettings, {
		Title = "Szybkość teleportacji",
		Icon = "gauge",
		Values = TELEPORT_SPEEDS,
		Value = selectedSpeed,
		Callback = function(val)
			if not alive then return end
			if type(val) == "table" then val = val[1] end
			if type(val) == "string" and val ~= "" then
				selectedSpeed = val
				EV.ItemTeleportSpeed = val
			end
		end,
	})

	addSliderSafe(SecSettings, {
		Title = "Limit przynoszenia (1 - 1250)",
		Icon = "hash",
		Min = 1,
		Max = 1250,
		Default = bringLimit,
		Value = bringLimit,
		Callback = function(val)
			if not alive then return end
			local num = type(val) == "table" and tonumber(val[1]) or tonumber(val)
			if num then
				bringLimit = math.clamp(math.floor(num), 1, 1250)
				EV.ItemBringLimit = bringLimit
			end
		end,
	})

	safeUiCall(SecSettings.Toggle, SecSettings, {
		Title = "Zdejmij limit teleportacji",
		Icon = "unlock",
		Value = false,
		Callback = function(v)
			if not alive then return end
			removeLimitToggle = v == true
			EV.RemoveItemBringLimit = removeLimitToggle
		end,
	})

	addSliderSafe(SecSettings, {
		Title = "Wysokość Y (+1 do +70)",
		Icon = "arrow-up",
		Min = 1,
		Max = 70,
		Default = heightSliderY,
		Value = heightSliderY,
		Callback = function(val)
			if not alive then return end
			local num = type(val) == "table" and tonumber(val[1]) or tonumber(val)
			if num then
				heightSliderY = math.clamp(math.floor(num), 1, 70)
				EV.ItemTeleportHeightY = heightSliderY
			end
		end,
	})

	safeUiCall(SecSettings.Toggle, SecSettings, {
		Title = "Anti-Void-Items (Y <= -100 lub >= 140 -> Y25)",
		Icon = "shield-alert",
		Value = false,
		Callback = function(v)
			if not alive then return end
			antiVoidToggle = v == true
			EV.AntiVoidItemsEnabled = antiVoidToggle
		end,
	})

	for _, groupDef in ipairs(ITEM_GROUPS) do
		local SecGroup = safeUiCall(Tab.Section, Tab, { Title = groupDef.Title, Icon = "package", Opened = true }) or Tab
		local groupSearch = ""
		local checkedItems = {}

		local visibleOptions = { "All" }
		for _, n in ipairs(groupDef.Items) do
			table.insert(visibleOptions, n)
		end
		local chosenItem = visibleOptions[1]

		local GroupDropdown

		safeUiCall(SecGroup.Input, SecGroup, {
			Title = "Szukaj",
			Icon = "search",
			Placeholder = "Search...",
			Value = "",
			Callback = function(txt)
				if not alive then return end
				groupSearch = tostring(txt or "")
				local filtered = filterGroupItems(groupDef.Items, groupSearch)
				local updated = { "All" }
				for _, n in ipairs(filtered) do
					table.insert(updated, n)
				end
				chosenItem = updated[1] or "All"
				if GroupDropdown then
					pcall(function()
						if typeof(GroupDropdown.Refresh) == "function" then
							GroupDropdown:Refresh(updated, true)
						elseif typeof(GroupDropdown.SetValues) == "function" then
							GroupDropdown:SetValues(updated)
						end
						if typeof(GroupDropdown.Select) == "function" then
							GroupDropdown:Select(chosenItem)
						elseif typeof(GroupDropdown.Set) == "function" then
							GroupDropdown:Set(chosenItem)
						end
					end)
				end
			end,
		})

		GroupDropdown = safeUiCall(SecGroup.Dropdown, SecGroup, {
			Title = "Lista rzeczy",
			Icon = "list",
			Values = visibleOptions,
			Value = chosenItem,
			Callback = function(val)
				if not alive then return end
				if type(val) == "table" then val = val[1] end
				if type(val) == "string" and val ~= "" then
					chosenItem = val
					if val ~= "All" then
						checkedItems[val] = not checkedItems[val]
					end
				end
			end,
		})

		safeUiCall(SecGroup.Button, SecGroup, {
			Title = "Rozwiń listę (" .. groupDef.Title .. ")",
			Icon = "check-square",
			Callback = function()
				if not alive then return end
				local preselected = {}
				for _, name in ipairs(groupDef.Items) do
					if checkedItems[name] then
						table.insert(preselected, name)
					end
				end
				openExpandableGroupPicker(
					groupDef,
					preselected,
					function(liveMarkedNames)
						table.clear(checkedItems)
						for _, name in ipairs(liveMarkedNames) do
							checkedItems[name] = true
						end
					end,
					function(selectedNames)
						table.clear(checkedItems)
						for _, name in ipairs(selectedNames) do
							checkedItems[name] = true
						end
						runTeleportForNames(selectedNames)
					end
				)
			end,
		})

		safeUiCall(SecGroup.Button, SecGroup, {
			Title = "Teleportuj itemy",
			Icon = "arrow-up-right",
			Callback = function()
				if not alive then return end
				local marked = {}
				for _, name in ipairs(groupDef.Items) do
					if checkedItems[name] then
						table.insert(marked, name)
					end
				end

				if #marked > 0 then
					runTeleportForNames(marked)
				elseif chosenItem == "All" or tostring(chosenItem):upper() == "ALL" then
					local filtered = filterGroupItems(groupDef.Items, groupSearch)
					runTeleportForNames(filtered)
				else
					runTeleportForNames({ chosenItem })
				end
			end,
		})
	end

	task.spawn(function()
		while alive do
			task.wait(0.25)
			if not alive then break end
			if antiVoidToggle then
				local char = LocalPlayer and LocalPlayer.Character
				for _, obj in ipairs(workspace:GetDescendants()) do
					if not alive or not antiVoidToggle then break end
					if isCandidateItem(obj, char) then
						local pos = getItemPosition(obj)
						if pos and (pos.Y <= -100 or pos.Y >= 140) then
							moveItemToCFrame(obj, CFrame.new(pos.X, 25, pos.Z))
						end
					end
				end
			end
		end
	end)

	local featureApi = {
		Groups = ITEM_GROUPS,
		SetDestination = function(dest)
			if table.find(DESTINATIONS, dest) then
				selectedDestination = dest
				EV.ItemTeleportDestination = dest
				pcall(function()
					if DestinationDropdown and typeof(DestinationDropdown.Select) == "function" then
						DestinationDropdown:Select(dest)
					end
				end)
			end
		end,
		SetSpeed = function(spd)
			if table.find(TELEPORT_SPEEDS, spd) then
				selectedSpeed = spd
				EV.ItemTeleportSpeed = spd
				pcall(function()
					if SpeedDropdown and typeof(SpeedDropdown.Select) == "function" then
						SpeedDropdown:Select(spd)
					end
				end)
			end
		end,
		TeleportItems = runTeleportForNames,
		Unload = cleanup,
	}

	EV.ActiveFeatures.ItemTeleport = featureApi
	return featureApi
end

return {
	Init = Init,
	Build = Init,
}
