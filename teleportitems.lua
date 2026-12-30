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
		Icon = "hammer",
		ActionTitle = "Teleportuj Craftingu",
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
		Icon = "flame",
		ActionTitle = "Teleportuj Paliwo",
		ExtraButtonTitle = "Teleportuj Drewno (Log)",
		ExtraButtonItems = { "Log" },
		Items = {
			"Log", "Chair", "Coal", "Fuel Canister", "Oil Barrel", "Corpse", "Biofuel",
		},
	},
	{
		Id = "food",
		Title = "3. Jedzenie",
		Icon = "carrot",
		ActionTitle = "Teleportuj Jedzenie",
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
		Icon = "heart-pulse",
		ActionTitle = "Teleportuj Bandaże i apteczki",
		Items = {
			"Bandage", "Medkit",
		},
	},
	{
		Id = "equipment",
		Title = "5. Wyposażenie",
		Icon = "sword",
		ActionTitle = "Teleportuj Wyposażenie",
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
		ActionTitle = "Teleportuj Skóry zwierząt",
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
		ActionTitle = "Teleportuj Kids items",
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
		Icon = "snowflake",
		ActionTitle = "Teleportuj Meteoryty",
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

local function setItemCFrameDirect(item, cf)
	if not item or not item.Parent then return false end
	local okMove = false
	pcall(function()
		if item:IsA("BasePart") then
			item.Anchored = false
			item.CanCollide = true
			item.CFrame = cf
			item.AssemblyLinearVelocity = Vector3.zero
			item.AssemblyAngularVelocity = Vector3.zero
			okMove = true
		elseif item:IsA("Model") then
			for _, d in ipairs(item:GetDescendants()) do
				if d:IsA("BasePart") then
					d.Anchored = false
					d.CanCollide = true
					d.AssemblyLinearVelocity = Vector3.zero
					d.AssemblyAngularVelocity = Vector3.zero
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
		elseif item:IsA("Tool") then
			for _, d in ipairs(item:GetDescendants()) do
				if d:IsA("BasePart") then
					d.Anchored = false
					d.CanCollide = true
					d.AssemblyLinearVelocity = Vector3.zero
					d.AssemblyAngularVelocity = Vector3.zero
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
	local radius = ring * 3.8
	return Vector3.new(math.cos(angle) * radius, 0, math.sin(angle) * radius)
end

local function pushApartPlacedItems(placedItems)
	if type(placedItems) ~= "table" or #placedItems < 2 then return end
	local minDist = 3.6
	for _ = 1, 8 do
		task.wait(0.03)
		for i = 1, #placedItems do
			local a = placedItems[i]
			local posA = getItemPosition(a)
			if a and a.Parent and posA then
				local totalPush = Vector3.zero
				for j = 1, #placedItems do
					if i ~= j then
						local b = placedItems[j]
						local posB = getItemPosition(b)
						if b and b.Parent and posB then
							local diff = Vector3.new(posA.X - posB.X, 0, posA.Z - posB.Z)
							local dist = diff.Magnitude
							if dist < minDist then
								local dir = dist > 0.001 and diff.Unit or Vector3.new(
									math.cos(i * 2.1 + j),
									0,
									math.sin(i * 2.1 + j)
								).Unit
								local overlap = (minDist - dist) * 0.65
								totalPush += dir * overlap
							end
						end
					end
				end
				if totalPush.Magnitude > 0.02 then
					setItemCFrameDirect(a, CFrame.new(posA + totalPush))
				end
			end
		end
	end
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
			local front = root.CFrame * CFrame.new(0, 0, -5)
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
		return false
	end
	boostSimulationRadius()

	if destName == "Volcano" then
		local lava = getVolcanoLava()
		local remote = getLavaBurnRemote()
		local usedRemote = false
		if remote and lava and typeof(remote.InvokeServer) == "function" then
			usedRemote = pcall(function()
				remote:InvokeServer(item, lava)
			end)
		end
		local cf = resolveTargetCFrame("Volcano", heightOffset, spreadIndex)
		local okMove = setItemCFrameDirect(item, cf)
		return (usedRemote or okMove)
	end

	local targetCf = resolveTargetCFrame(destName, heightOffset, spreadIndex)
	return setItemCFrameDirect(item, targetCf)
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

-- Tworzy wbudowaną listę z wyszukiwarką bezpośrednio w UI (bez wyskakujących okienek), z nielimitowanym zaznaczaniem/odznaczaniem
local function attachInlineChecklist(sec, groupDef, markedSet, getQuery, setQuery)
	local searchInput = safeUiCall(sec.Input, sec, {
		Title = "Search...",
		Icon = "search",
		Placeholder = "Search...",
		Value = "",
		Callback = function(txt)
			if type(setQuery) == "function" then
				setQuery(tostring(txt or ""))
			end
		end,
	})

	local createdButtons = {}

	local function refreshInlineList()
		for _, btn in ipairs(createdButtons) do
			pcall(function() btn:Destroy() end)
		end
		table.clear(createdButtons)

		local q = type(getQuery) == "function" and getQuery() or ""
		local filtered = filterGroupItemsByPrefix(groupDef.Items, q)

		local allRow = safeUiCall(sec.Button, sec, {
			Title = "All",
			Icon = "list",
			Callback = function()
				local currentFiltered = filterGroupItemsByPrefix(groupDef.Items, type(getQuery) == "function" and getQuery() or "")
				local allOn = #currentFiltered > 0
				for _, itemName in ipairs(currentFiltered) do
					if not markedSet[itemName] then
						allOn = false
						break
					end
				end
				for _, itemName in ipairs(currentFiltered) do
					markedSet[itemName] = not allOn
				end
				refreshInlineList()
			end,
		})
		if allRow then
			table.insert(createdButtons, allRow)
		end

		for _, itemName in ipairs(filtered) do
			local isMarked = markedSet[itemName] == true
			local itemBtn = safeUiCall(sec.Button, sec, {
				Title = itemName,
				Icon = isMarked and "check-square" or "square",
				Callback = function()
					-- Przełącza zaznaczenie i nie zamyka listy — można zaznaczać i odznaczać w nieskończoność
					markedSet[itemName] = not markedSet[itemName]
					refreshInlineList()
				end,
			})
			if itemBtn then
				table.insert(createdButtons, itemBtn)
			end
		end
	end

	return refreshInlineList, searchInput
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
	local notifGui = nil

	local function notifyCount(count, dest)
		if not alive then return end
		local msg = string.format("Przeteleportowano %d itemów -> %s", tonumber(count) or 0, tostring(dest or ""))
		if type(EV.Notify) == "function" then
			pcall(function() EV.Notify(msg, "Item Teleport") end)
			return
		end
		if WindUI and typeof(WindUI.Notify) == "function" then
			pcall(function()
				WindUI:Notify({
					Title = "Item Teleport",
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
			card.Size = UDim2.fromOffset(350, 72)
			card.Position = UDim2.new(1, -366, 1, -92)
			card.BackgroundColor3 = Color3.fromRGB(26, 8, 14)
			card.BorderSizePixel = 0
			card.Parent = notifGui

			local corner = Instance.new("UICorner")
			corner.CornerRadius = UDim.new(0, 10)
			corner.Parent = card

			local stroke = Instance.new("UIStroke")
			stroke.Color = Color3.fromRGB(145, 24, 42)
			stroke.Thickness = 1.4
			stroke.Parent = card

			local titleLbl = Instance.new("TextLabel")
			titleLbl.Size = UDim2.new(1, -18, 0, 22)
			titleLbl.Position = UDim2.fromOffset(10, 8)
			titleLbl.BackgroundTransparency = 1
			titleLbl.TextXAlignment = Enum.TextXAlignment.Left
			titleLbl.Font = Enum.Font.GothamBold
			titleLbl.TextSize = 13
			titleLbl.TextColor3 = Color3.fromRGB(248, 240, 242)
			titleLbl.Text = "Item Teleport"
			titleLbl.Parent = card

			local bodyLbl = Instance.new("TextLabel")
			bodyLbl.Size = UDim2.new(1, -18, 0, 32)
			bodyLbl.Position = UDim2.fromOffset(10, 32)
			bodyLbl.BackgroundTransparency = 1
			bodyLbl.TextXAlignment = Enum.TextXAlignment.Left
			bodyLbl.TextYAlignment = Enum.TextYAlignment.Top
			bodyLbl.Font = Enum.Font.Gotham
			bodyLbl.TextSize = 12
			bodyLbl.TextColor3 = Color3.fromRGB(220, 205, 210)
			bodyLbl.Text = msg
			bodyLbl.Parent = card

			Debris:AddItem(card, 4)
		end)
	end

	local function cleanup()
		if not alive then return end
		alive = false
		antiVoidToggle = false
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

	local function collectMatched(nameList)
		local char = LocalPlayer and LocalPlayer.Character
		local matched = {}
		local seen = {}

		for _, obj in ipairs(workspace:GetDescendants()) do
			if not seen[obj] and isCandidateItem(obj, char) then
				for _, targetName in ipairs(nameList) do
					if matchesExactItemName(obj.Name, targetName) then
						local chosen = obj
						if obj:IsA("BasePart") and obj.Parent and (obj.Parent:IsA("Model") or obj.Parent:IsA("Tool")) then
							if matchesExactItemName(obj.Parent.Name, targetName) then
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

	local function runTeleport(nameList)
		if not alive or type(nameList) ~= "table" or #nameList == 0 then
			notifyCount(0, selectedDestination)
			return 0
		end

		boostSimulationRadius()
		local matched = collectMatched(nameList)
		local maxCount = removeLimitToggle and #matched or math.min(#matched, bringLimit)
		local speedCfg = getSpeedConfig(selectedSpeed)
		local movedCount = 0
		local placedList = {}

		if maxCount == 0 then
			notifyCount(0, selectedDestination)
			return 0
		end

		if speedCfg.mode == "instant" then
			local doneSignal = Instance.new("BindableEvent")
			local finished = 0
			for i = 1, maxCount do
				if not alive then break end
				local inst = matched[i]
				local idx = i
				task.spawn(function()
					if alive and inst and inst.Parent then
						if teleportItemToDestination(inst, selectedDestination, heightSliderY, idx) then
							movedCount += 1
							table.insert(placedList, inst)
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
			task.spawn(function()
				pushApartPlacedItems(placedList)
			end)
			notifyCount(movedCount, selectedDestination)
			return movedCount
		end

		for i = 1, maxCount do
			if not alive then break end
			local inst = matched[i]
			if inst and teleportItemToDestination(inst, selectedDestination, heightSliderY, i) then
				movedCount += 1
				table.insert(placedList, inst)
			end
			if i < maxCount and speedCfg.delay > 0 then
				task.wait(speedCfg.delay)
			end
		end

		task.spawn(function()
			pushApartPlacedItems(placedList)
		end)
		notifyCount(movedCount, selectedDestination)
		return movedCount
	end

	local Tab = resolveTab(Window, "Bring Stuff")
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
		Title = "Zdejmij limit teleportacji",
		Icon = "unlock",
		Value = false,
		Callback = function(v)
			if not alive then return end
			removeLimitToggle = v == true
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
		local refreshList

		local function getMarkedList()
			local out = {}
			for _, itemName in ipairs(groupDef.Items) do
				if markedSet[itemName] then
					table.insert(out, itemName)
				end
			end
			return out
		end

		refreshList = attachInlineChecklist(
			SecGroup,
			groupDef,
			markedSet,
			function() return currentQuery end,
			function(newQ)
				currentQuery = newQ
				if refreshList then
					refreshList()
				end
			end
		)

		if refreshList then
			refreshList()
		end

		safeUiCall(SecGroup.Button, SecGroup, {
			Title = groupDef.ActionTitle or ("Teleportuj " .. groupDef.Title),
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

		if groupDef.ExtraButtonTitle and type(groupDef.ExtraButtonItems) == "table" then
			safeUiCall(SecGroup.Button, SecGroup, {
				Title = groupDef.ExtraButtonTitle,
				Icon = "sparkles",
				Callback = function()
					if not alive then return end
					runTeleport(groupDef.ExtraButtonItems)
				end,
			})
		end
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
							setItemCFrameDirect(obj, CFrame.new(pos.X, 25, pos.Z))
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
		Unload = cleanup,
	}

	EV.ActiveFeatures.ItemTeleport = featureApi
	return featureApi
end

return {
	Init = Init,
	Build = Init,
}
