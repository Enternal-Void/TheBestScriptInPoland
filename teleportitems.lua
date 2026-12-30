local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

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

local SCAN_RADIUS = 5500
local SCAN_INTERVAL = 1.0

local ITEM_GROUPS = {
	{
		Id = "crafting",
		Title = "1. Craftingu",
		Icon = "hammer",
		DropdownTitle = "Craftingu",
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
		Title = "Przynieś paliwo [BETA]",
		Icon = "flame",
		DropdownTitle = "Paliwo",
		Items = {
			"Log", "Chair", "Coal", "Fuel Canister", "Oil Barrel", "Corpse", "Biofuel",
		},
	},
	{
		Id = "food",
		Title = "Bring Food",
		Icon = "carrot",
		DropdownTitle = "Food",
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
		Title = "Bring Healing",
		Icon = "heart-pulse",
		DropdownTitle = "Healing",
		Items = {
			"Bandage", "Medkit",
		},
	},
	{
		Id = "equipment",
		Title = "5. Wyposażenie",
		Icon = "sword",
		DropdownTitle = "Wyposażenie",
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
		Icon = "feather",
		DropdownTitle = "Skóry zwierząt",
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
		Icon = "sparkles",
		DropdownTitle = "Kids items",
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
		Title = "Bring Meteor Items",
		Icon = "snowflake",
		DropdownTitle = "Meteor Items",
		Items = {
			"Meteor Shard", "Gold Shard", "Raw Obsidiron Ore",
			"Scalding Obsidiron Ingot", "Obsidiron Ingot", "Broken Obsidiron Ore",
		},
	},
}

local ALL_KNOWN_ITEM_NAMES = {}
do
	local seen = {}
	for _, group in ipairs(ITEM_GROUPS) do
		for _, itemName in ipairs(group.Items) do
			if not seen[itemName] then
				seen[itemName] = true
				table.insert(ALL_KNOWN_ITEM_NAMES, itemName)
			end
		end
	end
end

local function trimStr(s)
	return tostring(s or ""):match("^%s*(.-)%s*$") or ""
end

local function matchesExactItemName(objName, targetName)
	local a = trimStr(objName):lower()
	local b = trimStr(targetName):lower()
	return a ~= "" and b ~= "" and a == b
end

local function filterGroupItemsByPrefix(items, query)
	local q = trimStr(query)
	if q == "" or q:upper() == "ALL" then
		local copy = {}
		for _, v in ipairs(items) do table.insert(copy, v) end
		return copy
	end

	local qLower = q:lower()
	local result = {}
	for _, name in ipairs(items) do
		if tostring(name):lower():sub(1, #qLower) == qLower then
			table.insert(result, name)
		end
	end
	return result
end

local function formatMarkedPreview(markedList)
	if type(markedList) ~= "table" or #markedList == 0 then
		return "All"
	end
	if #markedList == 1 then
		return markedList[1]
	end
	return tostring(markedList[1]) .. ",..."
end

local function boostSimulationRadius()
	pcall(function()
		if typeof(setsimulationradius) == "function" then
			setsimulationradius(math.huge, math.huge)
		end
		if LocalPlayer and typeof(sethiddenproperty) == "function" then
			sethiddenproperty(LocalPlayer, "SimulationRadius", math.max(SCAN_RADIUS, 10000))
			sethiddenproperty(LocalPlayer, "MaxSimulationRadius", math.max(SCAN_RADIUS, 10000))
		end
	end)
end

local function getDragRemotes()
	local startRemote, stopRemote
	pcall(function()
		local remotes = ReplicatedStorage:FindFirstChild("RemoteEvents")
		if remotes then
			startRemote = remotes:FindFirstChild("RequestStartDraggingItem")
			stopRemote = remotes:FindFirstChild("StopDraggingItem")
		end
	end)
	return startRemote, stopRemote
end

local function beginItemDrag(item)
	if not item or not item.Parent then return end
	local startRemote = getDragRemotes()
	if startRemote and typeof(startRemote.FireServer) == "function" then
		pcall(function()
			startRemote:FireServer(item)
		end)
	end
end

local function endItemDrag(item)
	if not item then return end
	local _, stopRemote = getDragRemotes()
	if stopRemote and typeof(stopRemote.FireServer) == "function" then
		pcall(function()
			stopRemote:FireServer(item)
		end)
	end
end

local function getSpeedConfig(speedName)
	if speedName == "Ultra wolna" then
		return { mode = "interval", delay = 1.0 }
	elseif speedName == "Wolna" then
		return { mode = "interval", delay = 0.1 }
	elseif speedName == "Średnia" then
		return { mode = "interval", delay = 1 / 25 }
	elseif speedName == "Szybka" then
		return { mode = "interval", delay = 1 / 56 }
	elseif speedName == "Ultra szybka" then
		return { mode = "instant", delay = 0 }
	end
	return { mode = "interval", delay = 1 / 25 }
end

local function getPlayerRoot()
	local char = LocalPlayer and LocalPlayer.Character
	if not char then return nil end
	return char:FindFirstChild("HumanoidRootPart")
		or char:FindFirstChildWhichIsA("BasePart")
end

local function findMainFireTarget()
	local mainFire = workspace:FindFirstChild("MainFire", true)
	if mainFire then
		if mainFire:IsA("BasePart") then
			return mainFire, mainFire.CFrame
		elseif mainFire:IsA("Model") then
			local part = mainFire.PrimaryPart or mainFire:FindFirstChildWhichIsA("BasePart", true)
			local ok, pivot = pcall(function() return mainFire:GetPivot() end)
			if ok and typeof(pivot) == "CFrame" then
				return part or mainFire, pivot
			end
			if part then
				return part, part.CFrame
			end
		end
	end
	return nil, CFrame.new(0, 5, 0)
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

local function getFireRemote()
	local ok, remote = pcall(function()
		local remotes = ReplicatedStorage:FindFirstChild("RemoteEvents")
		if not remotes then return nil end
		for _, name in ipairs({ "RequestFireBurnItem", "RequestBurnItem", "BurnItem", "FeedFire" }) do
			local r = remotes:FindFirstChild(name)
			if r then return r end
		end
		return nil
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

local function zeroVelocityOnPart(part)
	if not part or not part:IsA("BasePart") then return end
	pcall(function()
		part.Anchored = false
		part.CanCollide = true
		part.AssemblyLinearVelocity = Vector3.zero
		part.AssemblyAngularVelocity = Vector3.zero
		part.Velocity = Vector3.zero
		part.RotVelocity = Vector3.zero
	end)
end

local function setItemCFrameExact(item, cf)
	if not item or not item.Parent then return false end
	local okMove = false
	pcall(function()
		if item:IsA("BasePart") then
			zeroVelocityOnPart(item)
			item.CFrame = cf
			zeroVelocityOnPart(item)
			okMove = true
		elseif item:IsA("Model") then
			for _, d in ipairs(item:GetDescendants()) do
				if d:IsA("BasePart") then
					zeroVelocityOnPart(d)
				end
			end
			if typeof(item.PivotTo) == "function" then
				item:PivotTo(cf)
				okMove = true
			elseif item.PrimaryPart then
				item.PrimaryPart.CFrame = cf
				okMove = true
			else
				local part = item:FindFirstChildWhichIsA("BasePart", true)
				if part then
					part.CFrame = cf
					okMove = true
				end
			end
			for _, d in ipairs(item:GetDescendants()) do
				if d:IsA("BasePart") then
					zeroVelocityOnPart(d)
				end
			end
		elseif item:IsA("Tool") then
			for _, d in ipairs(item:GetDescendants()) do
				if d:IsA("BasePart") then
					zeroVelocityOnPart(d)
				end
			end
			local handle = item:FindFirstChild("Handle") or item:FindFirstChildWhichIsA("BasePart", true)
			if handle and handle:IsA("BasePart") then
				handle.CFrame = cf
				okMove = true
			end
		end
	end)
	return okMove
end

local function resolveTargetCFrame(destName, heightOffset)
	local yBoost = math.clamp(tonumber(heightOffset) or 1, 1, 70)
	local root = getPlayerRoot()
	local baseY = root and root.Position.Y or 5

	if destName == "MainFire" then
		local _, fireCf = findMainFireTarget()
		return CFrame.new(fireCf.X, fireCf.Y + yBoost, fireCf.Z)
	elseif destName == "Crafting" then
		return CFrame.new(20, baseY + yBoost, -6)
	elseif destName == "Player" then
		if root then
			local front = root.CFrame * CFrame.new(0, 0, -4)
			return CFrame.new(front.X, root.Position.Y + yBoost, front.Z)
		end
		return CFrame.new(0, yBoost, 0)
	elseif destName == "Void" then
		return CFrame.new(-1, -67 + yBoost, 0)
	elseif destName == "Volcano" then
		local lava = getVolcanoLava()
		if lava and lava:IsA("BasePart") then
			return CFrame.new(lava.Position.X, lava.Position.Y + yBoost, lava.Position.Z)
		end
		return CFrame.new(0, yBoost, 0)
	end

	return CFrame.new(0, baseY + yBoost, 0)
end

local function teleportItemToDestination(item, destName, heightOffset)
	if not item or not item.Parent then
		return false
	end
	boostSimulationRadius()
	beginItemDrag(item)

	local targetCf = resolveTargetCFrame(destName, heightOffset)
	local okMove = setItemCFrameExact(item, targetCf)

	if destName == "MainFire" then
		local fireTarget = findMainFireTarget()
		local fireRemote = getFireRemote()
		if fireRemote and fireTarget then
			pcall(function()
				if typeof(fireRemote.FireServer) == "function" then
					fireRemote:FireServer(item, fireTarget)
				elseif typeof(fireRemote.InvokeServer) == "function" then
					fireRemote:InvokeServer(item, fireTarget)
				end
			end)
		end
	elseif destName == "Volcano" then
		local lava = getVolcanoLava()
		local remote = getLavaBurnRemote()
		if remote and lava and typeof(remote.InvokeServer) == "function" then
			pcall(function()
				remote:InvokeServer(item, lava)
			end)
		end
	end

	task.delay(0.05, function()
		endItemDrag(item)
	end)

	return okMove
end

local function isCandidateItem(obj, char)
	if not obj or not obj.Parent then return false end
	if char and (obj == char or obj:IsDescendantOf(char)) then return false end
	if obj:IsA("Tool") then
		return true
	elseif obj:IsA("Model") then
		if obj:FindFirstChildOfClass("Humanoid") then return false end
		return obj.PrimaryPart ~= nil or obj:FindFirstChildWhichIsA("BasePart", true) ~= nil
	elseif obj:IsA("BasePart") then
		if obj.Name == "Baseplate" or obj.Name == "Terrain" or obj.Name == "Lava" then return false end
		if obj.Parent and obj.Parent:IsA("Model") and obj.Parent:FindFirstChildOfClass("Humanoid") then
			return false
		end
		return true
	end
	return false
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
	return ok and res or nil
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

-- Stylizuje wiersze w otwartej liście WindUI: szklana obramówka przy zaznaczeniu, bez tworzenia drugiej listy
local function applyGlassHighlightToNativeList(markedSet, getQuery)
	pcall(function()
		local q = trimStr(type(getQuery) == "function" and getQuery() or "")
		local qLower = q:lower()
		local filterActive = q ~= "" and q:upper() ~= "ALL"

		for _, inst in ipairs(game:GetDescendants()) do
			if inst:IsA("TextButton") or inst:IsA("ImageButton") then
				local txt = trimStr(inst.Text)
				if txt ~= "" and txt ~= "Search..." then
					local cleanLabel = txt:gsub("^%s*[✓◯◉•]%s*", "")
					local isAllRow = cleanLabel:upper() == "ALL"
					local isMarked = isAllRow or (markedSet[cleanLabel] == true)
					local matchesFilter = true
					if filterActive and not isAllRow then
						matchesFilter = cleanLabel:lower():sub(1, #qLower) == qLower
					end

					if inst.Parent and inst.Parent:IsA("ScrollingFrame") then
						inst.Visible = matchesFilter
						local stroke = inst:FindFirstChildOfClass("UIStroke")
						if not stroke then
							stroke = Instance.new("UIStroke")
							stroke.Parent = inst
						end
						if isMarked then
							stroke.Color = Color3.fromRGB(255, 215, 225)
							stroke.Transparency = 0.22
							stroke.Thickness = 1.25
							inst.BackgroundTransparency = math.min(inst.BackgroundTransparency, 0.45)
						else
							stroke.Color = Color3.fromRGB(165, 55, 75)
							stroke.Transparency = 0.78
							stroke.Thickness = 1
						end
					end
				end
			end
		end
	end)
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

	-- Niewidoczny skaner mapy w zasięgu 5500 studów odświeżany co 1s
	local scannedByItemName = {}
	for _, n in ipairs(ALL_KNOWN_ITEM_NAMES) do
		scannedByItemName[n:lower()] = {}
	end

	local function getScanOrigin()
		local root = getPlayerRoot()
		if root then return root.Position end
		local _, fireCf = findMainFireTarget()
		return fireCf.Position
	end

	local function scanMapItemsWithin5500()
		local char = LocalPlayer and LocalPlayer.Character
		local origin = getScanOrigin()
		local freshMap = {}
		for _, n in ipairs(ALL_KNOWN_ITEM_NAMES) do
			freshMap[n:lower()] = {}
		end

		local seenObjects = {}
		local roots = {}
		local itemsFolder = workspace:FindFirstChild("Items")
		if itemsFolder then
			table.insert(roots, itemsFolder)
		end
		table.insert(roots, workspace)

		for _, rootObj in ipairs(roots) do
			for _, obj in ipairs(rootObj:GetDescendants()) do
				if not alive then break end
				if not seenObjects[obj] and isCandidateItem(obj, char) then
					local chosen = obj
					if obj:IsA("BasePart") and obj.Parent and (obj.Parent:IsA("Model") or obj.Parent:IsA("Tool")) then
						for _, knownName in ipairs(ALL_KNOWN_ITEM_NAMES) do
							if matchesExactItemName(obj.Parent.Name, knownName) then
								chosen = obj.Parent
								break
							end
						end
					end

					if not seenObjects[chosen] then
						for _, knownName in ipairs(ALL_KNOWN_ITEM_NAMES) do
							if matchesExactItemName(chosen.Name, knownName) then
								local pos = getItemPosition(chosen)
								if pos and origin and (pos - origin).Magnitude <= SCAN_RADIUS then
									seenObjects[chosen] = true
									table.insert(freshMap[knownName:lower()], chosen)
								end
								break
							end
						end
					end
				end
			end
		end

		scannedByItemName = freshMap
	end

	local function cleanup()
		if not alive then return end
		alive = false
		antiVoidToggle = false
		EV.ActiveFeatures.ItemTeleport = nil
	end

	local apiObj = SignalAPI or Env.EV_SignalAPI or EV.SignalAPI
	if type(apiObj) == "table" and type(apiObj.OnScriptDisabled) == "function" then
		apiObj.OnScriptDisabled(cleanup)
	elseif type(EV.OnScriptDisabled) == "function" then
		EV.OnScriptDisabled(cleanup)
	end

	local function collectMatched(nameList)
		local matched = {}
		local seen = {}

		for _, targetName in ipairs(nameList) do
			local key = trimStr(targetName):lower()
			local bucket = scannedByItemName[key]
			if type(bucket) == "table" then
				for _, inst in ipairs(bucket) do
					if inst and inst.Parent and not seen[inst] then
						seen[inst] = true
						table.insert(matched, inst)
					end
				end
			end
		end

		if #matched == 0 then
			scanMapItemsWithin5500()
			for _, targetName in ipairs(nameList) do
				local key = trimStr(targetName):lower()
				local bucket = scannedByItemName[key]
				if type(bucket) == "table" then
					for _, inst in ipairs(bucket) do
						if inst and inst.Parent and not seen[inst] then
							seen[inst] = true
							table.insert(matched, inst)
						end
					end
				end
			end
		end

		return matched
	end

	local function runTeleport(nameList)
		if not alive or type(nameList) ~= "table" or #nameList == 0 then
			return 0
		end

		boostSimulationRadius()
		local matched = collectMatched(nameList)
		local maxCount = removeLimitToggle and #matched or math.min(#matched, bringLimit)
		local speedCfg = getSpeedConfig(selectedSpeed)
		local movedCount = 0

		if maxCount == 0 then
			return 0
		end

		if speedCfg.mode == "instant" then
			local doneSignal = Instance.new("BindableEvent")
			local finished = 0
			for i = 1, maxCount do
				if not alive then break end
				local inst = matched[i]
				task.spawn(function()
					if alive and inst and inst.Parent then
						if teleportItemToDestination(inst, selectedDestination, heightSliderY) then
							movedCount += 1
						end
					end
					finished += 1
					if finished >= maxCount then
						doneSignal:Fire()
					end
				end)
			end
			if finished < maxCount then
				doneSignal.Event:Wait()
			end
			doneSignal:Destroy()
			return movedCount
		end

		for i = 1, maxCount do
			if not alive then break end
			local inst = matched[i]
			if inst and teleportItemToDestination(inst, selectedDestination, heightSliderY) then
				movedCount += 1
			end
			if i < maxCount and speedCfg.delay > 0 then
				task.wait(speedCfg.delay)
			end
		end

		return movedCount
	end

	local Tab = resolveTab(Window, "Bring Stuff")
	if not Tab then return nil end

	local SecSettings = safeUiCall(Tab.Section, Tab, { Title = "Ustawienia teleportacji itemów", Icon = "sliders", Opened = true }) or Tab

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
			end
		end,
	})

	safeUiCall(SecSettings.Toggle, SecSettings, {
		Title = "Brak limitu ilości przenoszenia",
		Icon = "unlock",
		Value = false,
		Callback = function(v)
			if not alive then return end
			removeLimitToggle = v == true
		end,
	})

	addSliderSafe(SecSettings, {
		Title = "Bring Height",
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
		end,
	})

	for _, groupDef in ipairs(ITEM_GROUPS) do
		local SecGroup = safeUiCall(Tab.Section, Tab, {
			Title = groupDef.Title,
			Icon = groupDef.Icon or "package",
			Opened = false,
		}) or Tab

		local markedSet = {}
		local currentQuery = ""
		local initialValues = { "All" }
		for _, n in ipairs(groupDef.Items) do
			table.insert(initialValues, n)
		end

		local GroupDropdown
		local updatingDropdown = false

		local function getMarkedList()
			local out = {}
			for _, n in ipairs(groupDef.Items) do
				if markedSet[n] then
					table.insert(out, n)
				end
			end
			return out
		end

		local function syncDropdown()
			if not GroupDropdown then return end
			updatingDropdown = true
			pcall(function()
				local filtered = filterGroupItemsByPrefix(groupDef.Items, currentQuery)
				local vals = { "All" }
				for _, n in ipairs(filtered) do
					table.insert(vals, n)
				end
				if typeof(GroupDropdown.Refresh) == "function" then
					GroupDropdown:Refresh(vals, true)
				elseif typeof(GroupDropdown.SetValues) == "function" then
					GroupDropdown:SetValues(vals)
				end
				local label = formatMarkedPreview(getMarkedList())
				if typeof(GroupDropdown.Select) == "function" then
					GroupDropdown:Select(label)
				elseif typeof(GroupDropdown.Set) == "function" then
					GroupDropdown:Set(label)
				end
			end)
			updatingDropdown = false
			applyGlassHighlightToNativeList(markedSet, function() return currentQuery end)
		end

		safeUiCall(SecGroup.Input, SecGroup, {
			Title = "Search...",
			Icon = "search",
			Placeholder = "Search...",
			Value = "",
			Callback = function(txt)
				if not alive then return end
				currentQuery = tostring(txt or "")
				syncDropdown()
			end,
		})

		GroupDropdown = safeUiCall(SecGroup.Dropdown, SecGroup, {
			Title = groupDef.DropdownTitle or groupDef.Title,
			Icon = "list",
			Values = initialValues,
			Value = "All",
			Callback = function(val)
				if not alive or updatingDropdown then return end
				if type(val) == "table" then val = val[1] end
				if type(val) ~= "string" or val == "" then return end

				if val == "All" or val:upper() == "ALL" then
					local filtered = filterGroupItemsByPrefix(groupDef.Items, currentQuery)
					local allMarked = #filtered > 0
					for _, n in ipairs(filtered) do
						if not markedSet[n] then
							allMarked = false
							break
						end
					end
					for _, n in ipairs(filtered) do
						markedSet[n] = not allMarked
					end
				else
					local cleanName = val:match("^(.+),%.%.%.$") or val
					for _, realName in ipairs(groupDef.Items) do
						if matchesExactItemName(realName, cleanName) then
							markedSet[realName] = not markedSet[realName]
							break
						end
					end
				end
				syncDropdown()
			end,
		})

		safeUiCall(SecGroup.Button, SecGroup, {
			Title = "Teleport Items",
			Icon = "sparkles",
			Callback = function()
				if not alive then return end
				local marked = getMarkedList()
				if #marked > 0 then
					runTeleport(marked)
				else
					runTeleport(filterGroupItemsByPrefix(groupDef.Items, currentQuery))
				end
			end,
		})
	end

	-- Niewidoczny w GUI skaner całej mapy co 1s w zasięgu 5500 studów
	task.spawn(function()
		scanMapItemsWithin5500()
		while alive do
			task.wait(SCAN_INTERVAL)
			if not alive then break end
			pcall(scanMapItemsWithin5500)
		end
	end)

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
							beginItemDrag(obj)
							setItemCFrameExact(obj, CFrame.new(pos.X, 25, pos.Z))
							task.delay(0.05, function()
								endItemDrag(obj)
							end)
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
				pcall(function()
					if SpeedDropdown and typeof(SpeedDropdown.Select) == "function" then
						SpeedDropdown:Select(spd)
					end
				end)
			end
		end,
		TeleportItems = runTeleport,
		ScanMapNow = scanMapItemsWithin5500,
		Unload = cleanup,
	}

	EV.ActiveFeatures.ItemTeleport = featureApi
	return featureApi
end

return {
	Init = Init,
	Build = Init,
}
