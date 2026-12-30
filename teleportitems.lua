local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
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
EV.ActiveFeatures = EV.ActiveFeatures or {}

local DESTINATIONS = {
	"Player",
	"MainFire",
	"Crafting",
	"Void",
	"Volcano",
}

local SPEED_KEYS = {
	"UltraSlow",
	"Slow",
	"Medium",
	"Fast",
	"UltraFast",
}

local SPEED_LABELS = {
	pl = {
		UltraSlow = "Ultra wolna",
		Slow = "Wolna",
		Medium = "Średnia",
		Fast = "Szybka",
		UltraFast = "Ultra szybka",
	},
	en = {
		UltraSlow = "Ultra Slow",
		Slow = "Slow",
		Medium = "Medium",
		Fast = "Fast",
		UltraFast = "Ultra Fast",
	},
}

local BLOCKED_ANCESTOR_NAMES = {
	"map", "landmarks", "landmark", "structures", "structure", "houses", "house",
	"buildings", "building", "floors", "floor", "walls", "wall",
	"roofs", "roof", "trees", "tree", "foliage", "environment", "terrain",
	"lighting", "roads", "road", "paths", "path", "fences", "fence",
	"rocks", "rock", "cliffs", "cliff", "water", "ocean", "river",
	"spawn", "spawns", "lobby", "zone", "zones", "region", "regions",
	"decor", "decoration", "props", "prop", "interior", "exterior",
}

local BLOCKED_NAME_KEYWORDS = {
	"floor", "floors", "house", "houses", "wall", "walls", "roof", "roofs",
	"ceiling", "cabin", "shack", "building", "buildings", "structure", "structures",
	"platform", "deck", "stair", "stairs", "door", "window", "bridge",
	"terrain", "baseplate", "mainfire", "campfire", "crafting", "workbench",
	"tree", "trees", "bush", "bushes", "grass", "foliage", "rock", "rocks",
	"boulder", "cliff", "fence", "fences", "gate", "gates", "pillar", "pillars",
	"column", "columns", "arch", "tower", "towers", "tent", "tents", "ruin", "ruins",
	"map", "landmark", "chunk", "part", "meshpart", "unionoperation", "folder",
}

local CULTIST_NAMES = {
	"Melee Cultist",
	"Crossbow Cultist",
	"Juggernaut",
	"Mega Cultist (Charging Up)",
	"Mega Cultist (Normal)",
	"Shadow Cultist",
	"Darkstring Cultist",
	"Brute Cultist",
	"Resurrected Cultist",
	"Resurrected Crossbow Cultist",
	"Jungle Cultist",
	"Trick or Treat Cultist",
	"Cultist Statue",
	"Cultist King",
}

local ITEM_GROUPS = {
	{
		Id = "crafting",
		Title = "Craftingu",
		Icon = "hammer",
		ButtonTitle = "Lista: Craftingu",
		Items = {
			"Log", "Chair", "Bolt", "Sheet Metal", "UFO Junk", "UFO Component",
			"Broken Fan", "Old Radio", "Gears", "Broken Microwave", "Tyre",
			"Metal Chair", "Old Car Engine", "Washing Machine", "Cultist Gem",
			"UFO Scrap", "Gem of the Forest Fragment",
			"Gem of the Forest", "Raw Obsidiron Ore", "Scalding Obsidiron Ingot",
			"Obsidiron Ingot", "Broken Obsidiron Ore",
		},
	},
	{
		Id = "fuel",
		Title = "Przynieś paliwo [BETA]",
		Icon = "flame",
		ButtonTitle = "Lista: Paliwo",
		Items = {
			"Log", "Chair", "Coal", "Fuel Canister", "Oil Barrel", "Corpse", "Biofuel",
			"Reindeer Poop",
		},
	},
	{
		Id = "food",
		Title = "Bring Food",
		Icon = "carrot",
		ButtonTitle = "Lista: Food",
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
		ButtonTitle = "Lista: Healing",
		Items = {
			"Bandage", "Medkit",
		},
	},
	{
		Id = "equipment",
		Title = "Wyposażenie",
		Icon = "sword",
		ButtonTitle = "Lista: Wyposażenie",
		Items = {
			"Rifle",
		},
	},
	{
		Id = "cultists",
		Title = "Cultists",
		Icon = "skull",
		ButtonTitle = "Lista: Cultists",
		RequireDeadCultist = true,
		Items = CULTIST_NAMES,
	},
	{
		Id = "pelts",
		Title = "Skóry zwierząt",
		Icon = "paw-print",
		ButtonTitle = "Lista: Skóry zwierząt",
		Items = {
			"Bunny Foot", "Wolf Pelt", "Alpha Wolf Pelt", "Bear Pelt",
			"Arctic Fox Pelt", "Polar Bear Pelt", "Scorpion Shell",
			"Boar Tusks", "Blue Frog Legs", "Arctic Fox Skin", "Polar Bear Skin",
			"Arctic Fox Fur", "Purple Fur Tuft", "Feathers",
		},
	},
	{
		Id = "kids_items",
		Title = "Kids items",
		Icon = "baby",
		ButtonTitle = "Lista: Kids items",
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
		Icon = "flame",
		ButtonTitle = "Lista: Meteor Items",
		Items = {
			"Meteor Shard", "Gold Shard", "Raw Obsidiron Ore",
			"Scalding Obsidiron Ingot", "Obsidiron Ingot", "Broken Obsidiron Ore",
		},
	},
}

local TRANSLATIONS = {
	pl = {
		TabTitle = "Bring Stuff",
		SettingsSection = "Ustawienia teleportacji rzeczy",
		Destination = "Cel teleportacji",
		Speed = "Szybkość teleportacji",
		RemoveLimitPrefix = "Zdjęcie limitu teleportowania rzeczy: ",
		BringLimit = "Limit przynoszenia (1 - 1250)",
		BringHeight = "Wysokość przynoszenia (Bring Height)",
		AntiVoidPrefix = "Anti-Void-Items (Y <= -100 lub >= 140 -> Y25): ",
		TeleportItems = "Teleport Items",
		TeleportMarked = "Teleportuj zaznaczone",
		SearchPlaceholder = "Szukaj...",
		AllLabel = "All",
		NotifyTitle = "Teleportacja przedmiotów",
		NotifyMoved = "Przeniesiono %d przedmiotów do: %s",
		Group_crafting = "Craftingu",
		Group_fuel = "Przynieś paliwo [BETA]",
		Group_food = "Bring Food",
		Group_bandages_medkits = "Bring Healing",
		Group_equipment = "Wyposażenie",
		Group_cultists = "Cultists",
		Group_pelts = "Skóry zwierząt",
		Group_kids_items = "Kids items",
		Group_meteors = "Bring Meteor Items",
		ListBtn_crafting = "Lista: Craftingu",
		ListBtn_fuel = "Lista: Paliwo",
		ListBtn_food = "Lista: Food",
		ListBtn_bandages_medkits = "Lista: Healing",
		ListBtn_equipment = "Lista: Wyposażenie",
		ListBtn_cultists = "Lista: Cultists",
		ListBtn_pelts = "Lista: Skóry zwierząt",
		ListBtn_kids_items = "Lista: Kids items",
		ListBtn_meteors = "Lista: Meteor Items",
	},
	en = {
		TabTitle = "Bring Stuff",
		SettingsSection = "Item Teleport Settings",
		Destination = "Teleport Destination",
		Speed = "Teleport Speed",
		RemoveLimitPrefix = "Remove Item Limit: ",
		BringLimit = "Bring Limit (1 - 1250)",
		BringHeight = "Bring Height",
		AntiVoidPrefix = "Anti-Void-Items (Y <= -100 or >= 140 -> Y25): ",
		TeleportItems = "Teleport Items",
		TeleportMarked = "Teleport Selected",
		SearchPlaceholder = "Search...",
		AllLabel = "All",
		NotifyTitle = "Item Teleport",
		NotifyMoved = "Teleported %d items to: %s",
		Group_crafting = "Crafting",
		Group_fuel = "Bring Fuel [BETA]",
		Group_food = "Bring Food",
		Group_bandages_medkits = "Bring Healing",
		Group_equipment = "Equipment",
		Group_cultists = "Cultists",
		Group_pelts = "Animal Pelts",
		Group_kids_items = "Kids Items",
		Group_meteors = "Bring Meteor Items",
		ListBtn_crafting = "List: Crafting",
		ListBtn_fuel = "List: Fuel",
		ListBtn_food = "List: Food",
		ListBtn_bandages_medkits = "List: Healing",
		ListBtn_equipment = "List: Equipment",
		ListBtn_cultists = "List: Cultists",
		ListBtn_pelts = "List: Animal Pelts",
		ListBtn_kids_items = "List: Kids Items",
		ListBtn_meteors = "List: Meteor Items",
	},
}

local function trimStr(s)
	return tostring(s or ""):match("^%s*(.-)%s*$") or ""
end

local function normalizeLangCode(raw)
	local s = trimStr(raw):lower()
	if s == "" then return nil end
	if s == "pl" or s == "polish" or s == "polski" or s:sub(1, 2) == "pl" then
		return "pl"
	end
	if s == "en" or s == "english" or s == "angielski" or s:sub(1, 2) == "en" then
		return "en"
	end
	return nil
end

local function detectCurrentLanguage(Window, WindUI)
	local candidates = {
		EV.Language,
		EV.CurrentLanguage,
		EV.Locale,
		EV.Lang,
		Env.EV_Language,
		Env.EV_Locale,
	}
	if type(Window) == "table" then
		table.insert(candidates, Window.Language)
		table.insert(candidates, Window.Locale)
		if type(Window.Config) == "table" then
			table.insert(candidates, Window.Config.Language)
			table.insert(candidates, Window.Config.Locale)
		end
	end
	if type(WindUI) == "table" then
		table.insert(candidates, WindUI.Language)
		table.insert(candidates, WindUI.Locale)
	end

	for _, c in ipairs(candidates) do
		local code = normalizeLangCode(c)
		if code then
			return code
		end
	end

	return "pl"
end

local function getDict(Window, WindUI)
	local lang = detectCurrentLanguage(Window, WindUI)
	return TRANSLATIONS[lang] or TRANSLATIONS.pl, lang
end

local function getSpeedValuesForLang(langCode)
	local map = SPEED_LABELS[langCode] or SPEED_LABELS.pl
	local out = {}
	for _, key in ipairs(SPEED_KEYS) do
		table.insert(out, map[key])
	end
	return out
end

local function resolveSpeedKey(rawSpeed)
	local s = trimStr(rawSpeed):lower()
	if s == "" then return "Medium" end

	local aliases = {
		ultraslow = "UltraSlow",
		["ultra slow"] = "UltraSlow",
		["ultra wolna"] = "UltraSlow",
		slow = "Slow",
		wolna = "Slow",
		medium = "Medium",
		["średnia"] = "Medium",
		srednia = "Medium",
		fast = "Fast",
		szybka = "Fast",
		ultrafast = "UltraFast",
		["ultra fast"] = "UltraFast",
		["ultra szybka"] = "UltraFast",
	}

	if aliases[s] then
		return aliases[s]
	end

	for _, langMap in pairs(SPEED_LABELS) do
		for key, label in pairs(langMap) do
			if tostring(label):lower() == s then
				return key
			end
		end
	end

	return "Medium"
end

local function getSpeedLabel(speedKey, langCode)
	local map = SPEED_LABELS[langCode] or SPEED_LABELS.pl
	return map[speedKey] or map.Medium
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

local function getSpeedConfig(speedKey)
	local key = resolveSpeedKey(speedKey)
	if key == "UltraSlow" then
		return { mode = "interval", delay = 1.0 }
	elseif key == "Slow" then
		return { mode = "interval", delay = 0.1 }
	elseif key == "Medium" then
		return { mode = "interval", delay = 1 / 25 }
	elseif key == "Fast" then
		return { mode = "interval", delay = 1 / 56 }
	elseif key == "UltraFast" then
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
	local yBoost = math.clamp(tonumber(heightOffset) or 21, 1, 70)
	local root = getPlayerRoot()
	local baseY = root and root.Position.Y or 5

	if destName == "Player" then
		if root then
			local front = root.CFrame * CFrame.new(0, 0, -4)
			return CFrame.new(front.X, root.Position.Y + yBoost, front.Z)
		end
		return CFrame.new(0, yBoost, 0)
	elseif destName == "MainFire" then
		local _, fireCf = findMainFireTarget()
		return CFrame.new(fireCf.X, fireCf.Y + yBoost, fireCf.Z)
	elseif destName == "Crafting" then
		return CFrame.new(20, baseY + yBoost, -6)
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

local function hasBlockedAncestor(obj)
	local cur = obj and obj.Parent
	while cur and cur ~= workspace do
		local lname = tostring(cur.Name):lower()
		for _, blocked in ipairs(BLOCKED_ANCESTOR_NAMES) do
			if lname == blocked or lname:find(blocked, 1, true) then
				return true
			end
		end
		cur = cur.Parent
	end
	return false
end

local function hasBlockedName(obj)
	local lname = tostring(obj and obj.Name or ""):lower()
	for _, kw in ipairs(BLOCKED_NAME_KEYWORDS) do
		if lname:find(kw, 1, true) then
			return true
		end
	end
	return false
end

local function isOversizedStructure(obj)
	if obj:IsA("BasePart") then
		local sz = obj.Size
		if sz.Magnitude > 24 or math.max(sz.X, sz.Y, sz.Z) > 12 then
			return true
		end
	elseif obj:IsA("Model") then
		local ok, _, sz = pcall(function() return obj:GetBoundingBox() end)
		if ok and typeof(sz) == "Vector3" then
			if sz.Magnitude > 28 or math.max(sz.X, sz.Y, sz.Z) > 14 then
				return true
			end
		end
		local partCount = 0
		for _, d in ipairs(obj:GetDescendants()) do
			if d:IsA("BasePart") then
				partCount += 1
				if partCount > 65 then
					return true
				end
			end
		end
	end
	return false
end

local function isCultistDead(obj)
	if not obj or not obj.Parent then
		return false
	end

	local targetModel = obj:IsA("Model") and obj or (obj.Parent and obj.Parent:IsA("Model") and obj.Parent or nil)
	local checkObj = targetModel or obj

	local deadAttr = checkObj:GetAttribute("Dead") or checkObj:GetAttribute("IsDead") or checkObj:GetAttribute("Died")
	if deadAttr == true then
		return true
	end

	if targetModel then
		local hum = targetModel:FindFirstChildOfClass("Humanoid")
		if not hum then
			return true
		end
		if hum.Health <= 0 or hum.MaxHealth <= 0 then
			return true
		end
		local okState, state = pcall(function() return hum:GetState() end)
		if okState and state == Enum.HumanoidStateType.Dead then
			return true
		end
		local hrp = targetModel:FindFirstChild("HumanoidRootPart") or targetModel.PrimaryPart or targetModel:FindFirstChildWhichIsA("BasePart", true)
		if not hrp or not hrp:IsA("BasePart") then
			return true
		end
		return false
	end

	return false
end

local function isCandidateItem(obj, char, requireDeadCultist)
	if not obj or not obj.Parent then return false end
	if char and (obj == char or obj:IsDescendantOf(char)) then return false end
	if hasBlockedAncestor(obj) or hasBlockedName(obj) or isOversizedStructure(obj) then
		return false
	end

	if requireDeadCultist then
		if obj:IsA("Model") then
			return isCultistDead(obj)
		elseif obj:IsA("BasePart") and obj.Parent and obj.Parent:IsA("Model") then
			return isCultistDead(obj.Parent)
		end
		return false
	end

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

local function getGuiAccentColor(Window, WindUI)
	local chosenColor = nil
	pcall(function()
		if type(EV.ThemeColor) == "Color3" then
			chosenColor = EV.ThemeColor
		elseif type(EV.AccentColor) == "Color3" then
			chosenColor = EV.AccentColor
		elseif type(Env.EV_ThemeColor) == "Color3" then
			chosenColor = Env.EV_ThemeColor
		elseif type(Window) == "table" then
			if typeof(Window.AccentColor) == "Color3" then
				chosenColor = Window.AccentColor
			elseif type(Window.Theme) == "table" and typeof(Window.Theme.Accent) == "Color3" then
				chosenColor = Window.Theme.Accent
			end
		end
		if not chosenColor and type(WindUI) == "table" then
			if typeof(WindUI.AccentColor) == "Color3" then
				chosenColor = WindUI.AccentColor
			elseif type(WindUI.Theme) == "table" and typeof(WindUI.Theme.Accent) == "Color3" then
				chosenColor = WindUI.Theme.Accent
			end
		end
	end)
	if typeof(chosenColor) == "Color3" then
		return chosenColor
	end
	return Color3.fromRGB(165, 45, 70)
end

local function sendTeleportNotification(WindUI, count, destName, dict)
	local d = dict or TRANSLATIONS.pl
	local msg = (d.NotifyMoved or TRANSLATIONS.pl.NotifyMoved):format(tonumber(count) or 0, tostring(destName or "Player"))
	local title = d.NotifyTitle or TRANSLATIONS.pl.NotifyTitle
	local notified = false
	pcall(function()
		if type(WindUI) == "table" and typeof(WindUI.Notify) == "function" then
			WindUI:Notify({
				Title = title,
				Content = msg,
				Duration = 4,
			})
			notified = true
		end
	end)
	if not notified then
		pcall(function()
			local sg = Instance.new("ScreenGui")
			sg.Name = "EV_TeleportNotify"
			sg.DisplayOrder = 999999
			sg.IgnoreGuiInset = true
			local okP = pcall(function() sg.Parent = CoreGui end)
			if not okP then
				local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
				if pg then sg.Parent = pg end
			end
			local frame = Instance.new("Frame")
			frame.Size = UDim2.fromOffset(310, 44)
			frame.Position = UDim2.new(0.5, -155, 0.12, 0)
			frame.BackgroundColor3 = Color3.fromRGB(32, 8, 16)
			frame.BackgroundTransparency = 0.1
			frame.BorderSizePixel = 0
			frame.Parent = sg
			local corner = Instance.new("UICorner")
			corner.CornerRadius = UDim.new(0, 10)
			corner.Parent = frame
			local lbl = Instance.new("TextLabel")
			lbl.Size = UDim2.new(1, -16, 1, 0)
			lbl.Position = UDim2.fromOffset(8, 0)
			lbl.BackgroundTransparency = 1
			lbl.Font = Enum.Font.GothamBold
			lbl.TextSize = 13
			lbl.TextColor3 = Color3.fromRGB(250, 242, 245)
			lbl.Text = msg
			lbl.Parent = frame
			task.delay(3.5, function()
				pcall(function() sg:Destroy() end)
			end)
		end)
	end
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

local function findButtonInstanceByTitle(titleText)
	local target = trimStr(titleText):lower()
	if target == "" then return nil end
	local roots = {}
	pcall(function() table.insert(roots, CoreGui) end)
	local pg = LocalPlayer and LocalPlayer:FindFirstChildOfClass("PlayerGui")
	if pg then table.insert(roots, pg) end

	for _, root in ipairs(roots) do
		for _, desc in ipairs(root:GetDescendants()) do
			if desc:IsA("GuiButton") then
				if trimStr(desc.Name):lower() == target then
					return desc
				end
				for _, child in ipairs(desc:GetDescendants()) do
					if (child:IsA("TextLabel") or child:IsA("TextButton")) and trimStr(child.Text):lower() == target then
						return desc
					end
				end
			end
		end
	end
	return nil
end

local function computeListPositionNearAnchor(anchorBtn, boxW, boxH)
	local cam = workspace.CurrentCamera
	local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
	local margin = 8

	if anchorBtn and anchorBtn:IsA("GuiObject") then
		local pos = anchorBtn.AbsolutePosition
		local size = anchorBtn.AbsoluteSize
		local x = pos.X + size.X + 8
		if x + boxW + margin > vp.X then
			x = pos.X - boxW - 8
		end
		x = math.clamp(x, margin, math.max(margin, vp.X - boxW - margin))

		local y = pos.Y
		y = math.clamp(y, margin, math.max(margin, vp.Y - boxH - margin))
		return UDim2.fromOffset(x, y)
	end

	return UDim2.new(0.5, -math.floor(boxW / 2), 0.5, -math.floor(boxH / 2))
end

local function isPointInsideGui(guiObj, pt)
	if not guiObj or not guiObj.Visible then return false end
	local absPos = guiObj.AbsolutePosition
	local absSize = guiObj.AbsoluteSize
	return pt.X >= absPos.X and pt.X <= (absPos.X + absSize.X)
		and pt.Y >= absPos.Y and pt.Y <= (absPos.Y + absSize.Y)
end

local function setElementTitleSafe(uiObj, newTitle)
	if not uiObj then return end
	pcall(function()
		if typeof(uiObj.SetTitle) == "function" then
			uiObj:SetTitle(newTitle)
			return
		end
		if typeof(uiObj.Set) == "function" then
			uiObj:Set(newTitle)
			return
		end
		if uiObj.Title ~= nil then
			uiObj.Title = newTitle
		end
		if uiObj:IsA("TextButton") or uiObj:IsA("TextLabel") then
			uiObj.Text = newTitle
		end
	end)
end

local function syncDropdownOptionsSafe(dropdownObj, valuesList, currentValue)
	if not dropdownObj then return end
	pcall(function()
		if typeof(dropdownObj.Refresh) == "function" then
			dropdownObj:Refresh(valuesList)
		elseif typeof(dropdownObj.SetValues) == "function" then
			dropdownObj:SetValues(valuesList)
		end
		if currentValue ~= nil and typeof(dropdownObj.Select) == "function" then
			dropdownObj:Select(currentValue)
		end
	end)
end

local function Init(Window, WindUI, SignalAPI)
	if type(Window) ~= "table" then return nil end

	local alive = true
	local selectedDestination = "Player"
	local selectedSpeedKey = "Medium"
	local bringLimit = 1250
	local removeLimitEnabled = false
	local heightSliderY = 21
	local antiVoidEnabled = false
	local listGui = nil
	local activeGroupId = nil
	local outsideClickConn = nil
	local syncConn = nil
	local activeLangCode = detectCurrentLanguage(Window, WindUI)

	local uiRefs = {
		Tab = nil,
		SecSettings = nil,
		DestinationDropdown = nil,
		SpeedDropdown = nil,
		RemoveLimitButton = nil,
		BringLimitControl = nil,
		BringHeightControl = nil,
		AntiVoidButton = nil,
		Groups = {},
	}

	local function closeSecondList()
		activeGroupId = nil
		if outsideClickConn then
			pcall(function() outsideClickConn:Disconnect() end)
			outsideClickConn = nil
		end
		if listGui and listGui.Parent then
			pcall(function() listGui:Destroy() end)
		end
		listGui = nil
	end

	local function cleanup()
		if not alive then return end
		alive = false
		antiVoidEnabled = false
		closeSecondList()
		if syncConn then
			pcall(function() syncConn:Disconnect() end)
			syncConn = nil
		end
		EV.ActiveFeatures.ItemTeleport = nil
	end

	local apiObj = SignalAPI or Env.EV_SignalAPI or EV.SignalAPI
	if type(apiObj) == "table" and type(apiObj.OnScriptDisabled) == "function" then
		apiObj.OnScriptDisabled(cleanup)
	elseif type(EV.OnScriptDisabled) == "function" then
		EV.OnScriptDisabled(cleanup)
	end

	local function applyLanguageToUi()
		local dict, langCode = getDict(Window, WindUI)
		activeLangCode = langCode

		setElementTitleSafe(uiRefs.Tab, dict.TabTitle)
		setElementTitleSafe(uiRefs.SecSettings, dict.SettingsSection)
		setElementTitleSafe(uiRefs.DestinationDropdown, dict.Destination)
		setElementTitleSafe(uiRefs.SpeedDropdown, dict.Speed)
		setElementTitleSafe(uiRefs.RemoveLimitButton, dict.RemoveLimitPrefix .. (removeLimitEnabled and "ON" or "OFF"))
		setElementTitleSafe(uiRefs.BringLimitControl, dict.BringLimit)
		setElementTitleSafe(uiRefs.BringHeightControl, dict.BringHeight)
		setElementTitleSafe(uiRefs.AntiVoidButton, dict.AntiVoidPrefix .. (antiVoidEnabled and "ON" or "OFF"))

		syncDropdownOptionsSafe(uiRefs.SpeedDropdown, getSpeedValuesForLang(langCode), getSpeedLabel(selectedSpeedKey, langCode))

		for _, gRef in ipairs(uiRefs.Groups) do
			local gid = gRef.Id
			setElementTitleSafe(gRef.Section, dict["Group_" .. gid] or gRef.DefaultTitle)
			setElementTitleSafe(gRef.ListButton, dict["ListBtn_" .. gid] or gRef.DefaultButtonTitle)
			setElementTitleSafe(gRef.TeleportButton, dict.TeleportItems)
		end
	end

	local function collectMatched(nameList, requireDeadCultist)
		local char = LocalPlayer and LocalPlayer.Character
		local matched = {}
		local seen = {}

		for _, obj in ipairs(workspace:GetDescendants()) do
			if not seen[obj] and isCandidateItem(obj, char, requireDeadCultist == true) then
				for _, targetName in ipairs(nameList) do
					if matchesExactItemName(obj.Name, targetName) then
						local chosen = obj
						if obj:IsA("BasePart") and obj.Parent and (obj.Parent:IsA("Model") or obj.Parent:IsA("Tool")) then
							if matchesExactItemName(obj.Parent.Name, targetName)
								and not isOversizedStructure(obj.Parent)
								and not hasBlockedName(obj.Parent)
								and not hasBlockedAncestor(obj.Parent) then
								chosen = obj.Parent
							end
						end
						if requireDeadCultist then
							if not isCultistDead(chosen) then
								break
							end
							if not chosen:IsA("Model") and chosen.Parent and chosen.Parent:IsA("Model") and isCultistDead(chosen.Parent) then
								chosen = chosen.Parent
							end
						end
						if not seen[chosen]
							and not isOversizedStructure(chosen)
							and not hasBlockedName(chosen)
							and not hasBlockedAncestor(chosen) then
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

	local function runTeleport(nameList, requireDeadCultist)
		closeSecondList()
		local dict = getDict(Window, WindUI)
		if not alive or type(nameList) ~= "table" or #nameList == 0 then
			sendTeleportNotification(WindUI, 0, selectedDestination, dict)
			return 0
		end

		boostSimulationRadius()
		local matched = collectMatched(nameList, requireDeadCultist)
		local maxCount = removeLimitEnabled and #matched or math.min(#matched, bringLimit)
		local speedCfg = getSpeedConfig(selectedSpeedKey)
		local movedCount = 0

		if maxCount == 0 then
			sendTeleportNotification(WindUI, 0, selectedDestination, dict)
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
			sendTeleportNotification(WindUI, movedCount, selectedDestination, dict)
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

		sendTeleportNotification(WindUI, movedCount, selectedDestination, dict)
		return movedCount
	end

	local function openSecondList(groupDef, markedSet, getQuery, setQuery, anchorBtn)
		if activeGroupId == groupDef.Id and listGui then
			closeSecondList()
			return
		end

		closeSecondList()
		activeGroupId = groupDef.Id
		local dict = getDict(Window, WindUI)

		local sg = Instance.new("ScreenGui")
		sg.Name = "EV_SecondItemList"
		sg.ResetOnSpawn = false
		sg.DisplayOrder = 999990
		sg.IgnoreGuiInset = true
		local okParent = pcall(function() sg.Parent = CoreGui end)
		if not okParent then
			local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
			if pg then sg.Parent = pg end
		end
		listGui = sg

		local boxW, boxH = 236, 352
		local box = Instance.new("Frame")
		box.Size = UDim2.fromOffset(boxW, boxH)
		box.Position = computeListPositionNearAnchor(anchorBtn, boxW, boxH)
		box.BackgroundTransparency = 0.05
		box.BorderSizePixel = 0
		box.Parent = sg

		local boxCorner = Instance.new("UICorner")
		boxCorner.CornerRadius = UDim.new(0, 12)
		boxCorner.Parent = box

		local boxStroke = Instance.new("UIStroke")
		boxStroke.Transparency = 0.45
		boxStroke.Thickness = 1.2
		boxStroke.Parent = box

		local searchInput = Instance.new("TextBox")
		searchInput.Size = UDim2.new(1, -18, 0, 32)
		searchInput.Position = UDim2.fromOffset(9, 9)
		searchInput.BackgroundTransparency = 0.15
		searchInput.BorderSizePixel = 0
		searchInput.Font = Enum.Font.Gotham
		searchInput.TextSize = 13
		searchInput.PlaceholderText = dict.SearchPlaceholder or "Search..."
		searchInput.Text = type(getQuery) == "function" and getQuery() or ""
		searchInput.ClearTextOnFocus = false
		searchInput.Parent = box

		local searchCorner = Instance.new("UICorner")
		searchCorner.CornerRadius = UDim.new(0, 8)
		searchCorner.Parent = searchInput

		local searchStroke = Instance.new("UIStroke")
		searchStroke.Transparency = 0.75
		searchStroke.Thickness = 1
		searchStroke.Parent = searchInput

		local allRow = Instance.new("TextButton")
		allRow.Size = UDim2.new(1, -18, 0, 30)
		allRow.Position = UDim2.fromOffset(9, 47)
		allRow.BackgroundTransparency = 0.55
		allRow.BorderSizePixel = 0
		allRow.TextXAlignment = Enum.TextXAlignment.Left
		allRow.Font = Enum.Font.GothamMedium
		allRow.TextSize = 13
		allRow.Text = "  ◯  " .. (dict.AllLabel or "All")
		allRow.Parent = box

		local allCorner = Instance.new("UICorner")
		allCorner.CornerRadius = UDim.new(0, 7)
		allCorner.Parent = allRow

		local allGlassStroke = Instance.new("UIStroke")
		allGlassStroke.Transparency = 0.65
		allGlassStroke.Thickness = 1
		allGlassStroke.Parent = allRow

		local listScroll = Instance.new("ScrollingFrame")
		listScroll.Size = UDim2.new(1, -18, 1, -126)
		listScroll.Position = UDim2.fromOffset(9, 82)
		listScroll.BackgroundTransparency = 1
		listScroll.ScrollBarThickness = 3
		listScroll.CanvasSize = UDim2.fromOffset(0, 0)
		listScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
		listScroll.Parent = box

		local listLayout = Instance.new("UIListLayout")
		listLayout.Padding = UDim.new(0, 3)
		listLayout.Parent = listScroll

		local tpBtn = Instance.new("TextButton")
		tpBtn.Size = UDim2.new(1, -18, 0, 32)
		tpBtn.Position = UDim2.new(0, 9, 1, -40)
		tpBtn.BackgroundTransparency = 0.1
		tpBtn.BorderSizePixel = 0
		tpBtn.Font = Enum.Font.GothamBold
		tpBtn.TextSize = 13
		tpBtn.Text = dict.TeleportMarked or "Teleportuj zaznaczone"
		tpBtn.Parent = box

		local tpCorner = Instance.new("UICorner")
		tpCorner.CornerRadius = UDim.new(0, 8)
		tpCorner.Parent = tpBtn

		local tpStroke = Instance.new("UIStroke")
		tpStroke.Transparency = 0.45
		tpStroke.Thickness = 1.1
		tpStroke.Parent = tpBtn

		local function syncPaletteAndTexts()
			local curDict = getDict(Window, WindUI)
			searchInput.PlaceholderText = curDict.SearchPlaceholder or "Search..."
			tpBtn.Text = curDict.TeleportMarked or "Teleportuj zaznaczone"

			local acc = getGuiAccentColor(Window, WindUI)
			local darkPanel = Color3.new(acc.R * 0.28, acc.G * 0.28, acc.B * 0.28)
			local darkInput = Color3.new(acc.R * 0.18, acc.G * 0.18, acc.B * 0.18)
			local brightText = Color3.fromRGB(248, 242, 245)
			local placeholderText = Color3.new(
				math.clamp(acc.R * 0.8 + 0.35, 0, 1),
				math.clamp(acc.G * 0.8 + 0.35, 0, 1),
				math.clamp(acc.B * 0.8 + 0.35, 0, 1)
			)

			box.BackgroundColor3 = darkPanel
			boxStroke.Color = acc
			searchInput.BackgroundColor3 = darkInput
			searchInput.TextColor3 = brightText
			searchInput.PlaceholderColor3 = placeholderText
			searchStroke.Color = acc
			allRow.BackgroundColor3 = Color3.new(acc.R * 0.45, acc.G * 0.45, acc.B * 0.45)
			allRow.TextColor3 = brightText
			allGlassStroke.Color = acc
			tpBtn.BackgroundColor3 = Color3.new(acc.R * 0.65, acc.G * 0.65, acc.B * 0.65)
			tpBtn.TextColor3 = brightText
			tpStroke.Color = acc

			for _, child in ipairs(listScroll:GetChildren()) do
				if child:IsA("TextButton") then
					child.TextColor3 = brightText
					local st = child:FindFirstChildOfClass("UIStroke")
					if st then
						st.Color = acc
					end
				end
			end
		end

		local function applyRowGlassStyle(btn, stroke, isSelected)
			local acc = getGuiAccentColor(Window, WindUI)
			btn.BackgroundColor3 = isSelected
				and Color3.new(math.clamp(acc.R * 0.72, 0, 1), math.clamp(acc.G * 0.72, 0, 1), math.clamp(acc.B * 0.72, 0, 1))
				or Color3.new(acc.R * 0.28, acc.G * 0.28, acc.B * 0.28)
			btn.BackgroundTransparency = isSelected and 0.35 or 0.85
			btn.Font = isSelected and Enum.Font.GothamMedium or Enum.Font.Gotham
			btn.TextColor3 = Color3.fromRGB(248, 242, 245)
			stroke.Color = acc
			stroke.Transparency = isSelected and 0.25 or 0.75
			stroke.Thickness = isSelected and 1.3 or 1
		end

		local function getMarkedList()
			local out = {}
			for _, n in ipairs(groupDef.Items) do
				if markedSet[n] then
					table.insert(out, n)
				end
			end
			return out
		end

		local function rebuildRows()
			for _, child in ipairs(listScroll:GetChildren()) do
				if child:IsA("TextButton") then
					child:Destroy()
				end
			end

			local curDict = getDict(Window, WindUI)
			local allTxt = curDict.AllLabel or "All"
			local q = type(getQuery) == "function" and getQuery() or ""
			local filtered = filterGroupItemsByPrefix(groupDef.Items, q)
			local allChecked = #filtered > 0
			for _, itemName in ipairs(filtered) do
				if not markedSet[itemName] then
					allChecked = false
					break
				end
			end
			allRow.Text = (allChecked and "  ◉  " or "  ◯  ") .. allTxt
			applyRowGlassStyle(allRow, allGlassStroke, allChecked)

			for _, itemName in ipairs(filtered) do
				local isSel = markedSet[itemName] == true
				local itemBtn = Instance.new("TextButton")
				itemBtn.Size = UDim2.new(1, 0, 0, 30)
				itemBtn.BorderSizePixel = 0
				itemBtn.TextXAlignment = Enum.TextXAlignment.Left
				itemBtn.TextSize = 13
				itemBtn.Text = (isSel and "  ✓  " or "     ") .. itemName
				itemBtn.Parent = listScroll

				local itemCorner = Instance.new("UICorner")
				itemCorner.CornerRadius = UDim.new(0, 7)
				itemCorner.Parent = itemBtn

				local itemGlassStroke = Instance.new("UIStroke")
				itemGlassStroke.Parent = itemBtn

				applyRowGlassStyle(itemBtn, itemGlassStroke, isSel)

				itemBtn.MouseButton1Click:Connect(function()
					markedSet[itemName] = not markedSet[itemName]
					rebuildRows()
				end)
			end
			syncPaletteAndTexts()
		end

		allRow.MouseButton1Click:Connect(function()
			local q = type(getQuery) == "function" and getQuery() or ""
			local filtered = filterGroupItemsByPrefix(groupDef.Items, q)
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
			rebuildRows()
		end)

		local function onSearchTextChanged()
			if type(setQuery) == "function" then
				setQuery(searchInput.Text)
			end
			rebuildRows()
		end

		searchInput:GetPropertyChangedSignal("Text"):Connect(onSearchTextChanged)
		searchInput.Changed:Connect(function(prop)
			if prop == "Text" then
				onSearchTextChanged()
			end
		end)

		tpBtn.MouseButton1Click:Connect(function()
			if not alive then return end
			local marked = getMarkedList()
			local q = type(getQuery) == "function" and getQuery() or ""
			local reqDead = groupDef.RequireDeadCultist == true
			closeSecondList()
			if #marked > 0 then
				runTeleport(marked, reqDead)
			else
				runTeleport(filterGroupItemsByPrefix(groupDef.Items, q), reqDead)
			end
		end)

		outsideClickConn = UserInputService.InputBegan:Connect(function(input, gameProcessed)
			if not alive or not listGui then return end
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				local pos = input.Position
				local vec2 = Vector2.new(pos.X, pos.Y)
				local insideBox = isPointInsideGui(box, vec2)
				local insideAnchor = anchorBtn and isPointInsideGui(anchorBtn, vec2)
				if not insideBox and not insideAnchor then
					closeSecondList()
				end
			end
		end)

		rebuildRows()
		syncPaletteAndTexts()
	end

	local startDict, startLang = getDict(Window, WindUI)
	activeLangCode = startLang

	local Tab = resolveTab(Window, startDict.TabTitle)
	if not Tab then return nil end
	uiRefs.Tab = Tab

	local SecSettings = safeUiCall(Tab.Section, Tab, { Title = startDict.SettingsSection, Icon = "sliders", Opened = true }) or Tab
	uiRefs.SecSettings = SecSettings

	local DestinationDropdown = safeUiCall(SecSettings.Dropdown, SecSettings, {
		Title = startDict.Destination,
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
	uiRefs.DestinationDropdown = DestinationDropdown

	local SpeedDropdown = safeUiCall(SecSettings.Dropdown, SecSettings, {
		Title = startDict.Speed,
		Icon = "gauge",
		Values = getSpeedValuesForLang(startLang),
		Value = getSpeedLabel(selectedSpeedKey, startLang),
		Callback = function(val)
			if not alive then return end
			if type(val) == "table" then val = val[1] end
			if type(val) == "string" and val ~= "" then
				selectedSpeedKey = resolveSpeedKey(val)
			end
		end,
	})
	uiRefs.SpeedDropdown = SpeedDropdown

	local RemoveLimitButton
	local function getRemoveLimitLabel()
		local curDict = getDict(Window, WindUI)
		return (curDict.RemoveLimitPrefix or TRANSLATIONS.pl.RemoveLimitPrefix) .. (removeLimitEnabled and "ON" or "OFF")
	end

	RemoveLimitButton = safeUiCall(SecSettings.Button, SecSettings, {
		Title = getRemoveLimitLabel(),
		Icon = "unlock",
		Callback = function()
			if not alive then return end
			removeLimitEnabled = not removeLimitEnabled
			applyLanguageToUi()
		end,
	})
	uiRefs.RemoveLimitButton = RemoveLimitButton

	uiRefs.BringLimitControl = addSliderSafe(SecSettings, {
		Title = startDict.BringLimit,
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

	uiRefs.BringHeightControl = addSliderSafe(SecSettings, {
		Title = startDict.BringHeight,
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

	local AntiVoidButton
	AntiVoidButton = safeUiCall(SecSettings.Button, SecSettings, {
		Title = startDict.AntiVoidPrefix .. (antiVoidEnabled and "ON" or "OFF"),
		Icon = "shield-alert",
		Callback = function()
			if not alive then return end
			antiVoidEnabled = not antiVoidEnabled
			applyLanguageToUi()
		end,
	})
	uiRefs.AntiVoidButton = AntiVoidButton

	for _, groupDef in ipairs(ITEM_GROUPS) do
		local gTitle = startDict["Group_" .. groupDef.Id] or groupDef.Title
		local gBtnTitle = startDict["ListBtn_" .. groupDef.Id] or groupDef.ButtonTitle or groupDef.Title

		local SecGroup = safeUiCall(Tab.Section, Tab, {
			Title = gTitle,
			Icon = groupDef.Icon or "package",
			Opened = false,
		}) or Tab

		local markedSet = {}
		local currentQuery = ""

		local ListBtn = safeUiCall(SecGroup.Button, SecGroup, {
			Title = gBtnTitle,
			Icon = "list",
			Callback = function()
				if not alive then return end
				local curD = getDict(Window, WindUI)
				local currentBtnTitle = curD["ListBtn_" .. groupDef.Id] or gBtnTitle
				local anchor = findButtonInstanceByTitle(currentBtnTitle) or findButtonInstanceByTitle(gBtnTitle)
				openSecondList(
					groupDef,
					markedSet,
					function() return currentQuery end,
					function(newQ) currentQuery = tostring(newQ or "") end,
					anchor
				)
			end,
		})

		local TpBtn = safeUiCall(SecGroup.Button, SecGroup, {
			Title = startDict.TeleportItems,
			Icon = "sparkles",
			Callback = function()
				if not alive then return end
				closeSecondList()
				local marked = {}
				for _, n in ipairs(groupDef.Items) do
					if markedSet[n] then
						table.insert(marked, n)
					end
				end
				local reqDead = groupDef.RequireDeadCultist == true
				if #marked > 0 then
					runTeleport(marked, reqDead)
				else
					runTeleport(filterGroupItemsByPrefix(groupDef.Items, currentQuery), reqDead)
				end
			end,
		})

		table.insert(uiRefs.Groups, {
			Id = groupDef.Id,
			DefaultTitle = groupDef.Title,
			DefaultButtonTitle = groupDef.ButtonTitle or groupDef.Title,
			Section = SecGroup,
			ListButton = ListBtn,
			TeleportButton = TpBtn,
		})
	end

	applyLanguageToUi()

	local elapsedSync = 0
	syncConn = RunService.RenderStepped:Connect(function(dt)
		if not alive then return end
		elapsedSync += dt
		if elapsedSync >= 0.12 then
			elapsedSync = 0
			local _, detectedCode = getDict(Window, WindUI)
			if detectedCode ~= activeLangCode then
				applyLanguageToUi()
			end
			if listGui and listGui.Parent then
				local acc = getGuiAccentColor(Window, WindUI)
				local darkPanel = Color3.new(acc.R * 0.28, acc.G * 0.28, acc.B * 0.28)
				local box = listGui:FindFirstChildOfClass("Frame")
				if box then
					box.BackgroundColor3 = darkPanel
					local st = box:FindFirstChildOfClass("UIStroke")
					if st then st.Color = acc end
				end
			end
		end
	end)

	task.spawn(function()
		while alive do
			task.wait(0.25)
			if not alive then break end
			if antiVoidEnabled then
				local char = LocalPlayer and LocalPlayer.Character
				for _, obj in ipairs(workspace:GetDescendants()) do
					if not alive or not antiVoidEnabled then break end
					if isCandidateItem(obj, char, false) then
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
		SetLanguage = function(lang)
			if normalizeLangCode(lang) then
				EV.Language = lang
				applyLanguageToUi()
			end
		end,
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
			local key = resolveSpeedKey(spd)
			selectedSpeedKey = key
			local _, langCode = getDict(Window, WindUI)
			pcall(function()
				if SpeedDropdown and typeof(SpeedDropdown.Select) == "function" then
					SpeedDropdown:Select(getSpeedLabel(key, langCode))
				end
			end)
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
