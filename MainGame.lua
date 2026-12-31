local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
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

local DEFAULT_NPC_LIST = {
	"Bunny",
	"Wolf",
	"Alpha Wolf",
	"Acorn Wolf",
	"Corrupted Wolf",
	"Mossy Wolf",
	"Bear",
	"Arctic Fox",
	"Polar Bear",
	"Mammoth",
	"Mossy Mammoth",
	"Hellephant",
	"Bee",
	"Boar",
	"Scorpion",
	"Green Frog",
	"Blue Frog",
	"Purple Frog",
	"Frog King",
	"Wild Turkey",
	"Chick",
	"Horse",
	"Kiwi",
	"Alien",
	"Alien Engineer",
	"Alien Trooper",
	"Alien Commander",
	"Alien Scout",
	"Alien Elite",
	"Meteor Crab",
	"Cultist",
	"Crossbow Cultist",
	"Juggernaut Cultist",
	"Jungle Cultist",
	"Shadow Cultist",
	"Darkstring Cultist",
	"Brute Cultist",
	"Brutal Cultist",
	"Cultist King",
	"Mega Cultist",
	"Evil Bunny",
	"Reindeer",
}

local DEFAULT_TREE_LIST = {
	"Snowy Small Tree",
	"TreeBig",
	"Birch Tree",
	"Beehive Birch Tree",
	"Jungle Treehouses",
	"JungleTreeBig",
	"JungleTreeSmall",
	"Seed Pod",
	"PalmTall",
	"Fairy Small Tree",
	"FairyTreeBig",
	"Dead Tree",
}

local TREE_SUB_VARIANTS = {
	["TreeBig"] = { "TreeBig1", "TreeBig2", "TreeBig3", "TreeBig4", "TreeBig5" },
	["JungleTreeBig"] = { "JungleTreeBig1", "JungleTreeBig2", "JungleTreeBig3", "JungleTreeBig4", "JungleTreeBig5" },
	["JungleTreeSmall"] = { "JungleTreeSmall1", "JungleTreeSmall2", "JungleTreeSmall3", "JungleTreeSmall4", "JungleTreeSmall5" },
	["FairyTreeBig"] = { "FairyTreeBig1", "FairyTreeBig2", "FairyTreeBig3", "FairyTreeBig4", "FairyTreeBig5" },
	["Dead Tree"] = {
		"Dead Tree1", "Dead Tree2", "Dead Tree3", "Dead Tree4", "Dead Tree5",
		"Dead Tree6", "Dead Tree7", "Dead Tree8", "Dead Tree9", "Dead Tree10",
	},
}

local DEFAULT_DISABLED_TREES = {
	["Birch Tree"] = true,
	["Beehive Birch Tree"] = true,
}

local DEFAULT_SAPLING_LIST = {
	"Sapling",
	"Snowy Sapling",
	"Birch Sapling",
	"Fairy Sapling",
}

local PLANT_SPOT_OPTIONS = {
	{ Id = "campfire", Label = "Koło ogniska (wyznaczone kordy)" },
	{ Id = "where_tree_was", Label = "Tam gdzie było drzewo" },
}

local CIRCLE_COLOR_OPTIONS = {
	{ Name = "Yellow", Color = Color3.fromRGB(250, 232, 45) },
	{ Name = "Red", Color = Color3.fromRGB(235, 45, 65) },
	{ Name = "Green", Color = Color3.fromRGB(38, 175, 82) },
	{ Name = "Lime", Color = Color3.fromRGB(95, 235, 115) },
	{ Name = "Cyan", Color = Color3.fromRGB(45, 215, 235) },
	{ Name = "Blue", Color = Color3.fromRGB(55, 125, 245) },
	{ Name = "Purple", Color = Color3.fromRGB(165, 75, 245) },
	{ Name = "Pink", Color = Color3.fromRGB(245, 85, 175) },
	{ Name = "Orange", Color = Color3.fromRGB(245, 135, 40) },
	{ Name = "White", Color = Color3.fromRGB(245, 248, 252) },
	{ Name = "Dark Slate", Color = Color3.fromRGB(36, 40, 48) },
}

local KILL_AURA_WEAPONS = {
	"Old Axe",
	"Good Axe",
	"Strong Axe",
	"Ice Axe",
	"Chainsaw",
	"Ice Sword",
	"Infernal Sword",
	"Morningstar",
	"Poison Claws",
	"Poison Spear",
	"Spear",
}

local ICE_AURA_WEAPONS = {
	"Old Axe",
	"Good Axe",
	"Strong Axe",
	"Ice Axe",
	"Chainsaw",
}

local TREE_AURA_WEAPONS = {
	"Chainsaw",
	"Ice Axe",
	"Strong Axe",
	"Good Axe",
	"Old Axe",
}

local TOP_CHOP_WEAPONS = {
	["Chainsaw"] = true,
	["Chain Saw"] = true,
	["Ice Axe"] = true,
	["Strong Axe"] = true,
}

local AXE_ONLY_WEAPONS = {
	"Old Axe",
	"Good Axe",
	"Strong Axe",
}

local I18N = {
	pl = {
		tabTitle = "Główna gra",
		sectionTitle = "Walka i Aury",
		killAuraToggle = "Kill-Aura",
		npcListButton = "Lista NPC",
		searchPlaceholder = "Szukaj...",
		selectAll = "Zaznacz wszystko",
		clearAll = "Odznacz",
		rangeSlider = "Zasięg Kill-Aura / Aura lodu (1 - 100)",
		iceAuraToggle = "Aura lodu",
		visualEffectToggle = "Wizualny efekt Kill-Aura",
		circleColorButton = "Lista kolorów okręgu",
		treeSectionTitle = "Tree-Aura i Sadzonki",
		treeAuraToggle = "Tree-Aura",
		treeListButton = "Lista drzew",
		treeRangeSlider = "Zasięg Tree-Aura (1 - 100)",
		treeVisualRangeToggle = "Wizualny zasięg Tree-Aura",
		treeCircleColorButton = "Lista kolorów okręgu Tree-Aura",
		treeChopEffectToggle = "Wizualny efekt ścinania",
		autoPlantToggle = "Auto-sadzenie sadzonek",
		saplingListButton = "Lista sadzonek",
		plantSpotButton = "Miejsce sadzenia",
		meleeWarningTitle = "Kill-Aura",
		meleeWarningDesc = "Upewnij się, że masz narzędzie do walki wręcz oraz trzymasz je w ręce.",
		noWeaponTitle = "Kill-Aura",
		noWeaponDesc = "Brak dozwolonej broni do walki wręcz w ekwipunku.",
		treeWarningTitle = "Tree-Aura",
		treeWarningDesc = "Upewnij się, czy masz i trzymasz narzędzie o nazwie Old Axe, Good Axe, Strong Axe, Ice Axe lub Chainsaw.",
	},
	en = {
		tabTitle = "Main Game",
		sectionTitle = "Combat & Auras",
		killAuraToggle = "Kill-Aura",
		npcListButton = "NPC List",
		searchPlaceholder = "Search...",
		selectAll = "Select All",
		clearAll = "Clear",
		rangeSlider = "Kill-Aura / Ice Aura Range (1 - 100)",
		iceAuraToggle = "Ice Aura",
		visualEffectToggle = "Visual Effect Kill-Aura",
		circleColorButton = "Circle Color List",
		treeSectionTitle = "Tree-Aura & Saplings",
		treeAuraToggle = "Tree-Aura",
		treeListButton = "Tree List",
		treeRangeSlider = "Tree-Aura Range (1 - 100)",
		treeVisualRangeToggle = "Tree-Aura Visual Range",
		treeCircleColorButton = "Tree-Aura Circle Color List",
		treeChopEffectToggle = "Chopping Visual Effect",
		autoPlantToggle = "Auto-Plant Saplings",
		saplingListButton = "Sapling List",
		plantSpotButton = "Planting Spot",
		meleeWarningTitle = "Kill-Aura",
		meleeWarningDesc = "Make sure you have a melee weapon and are holding it in your hand.",
		noWeaponTitle = "Kill-Aura",
		noWeaponDesc = "No allowed melee weapon found in your inventory.",
		treeWarningTitle = "Tree-Aura",
		treeWarningDesc = "Make sure you have and hold a tool named Old Axe, Good Axe, Strong Axe, Ice Axe or Chainsaw.",
	},
}

local function trimStr(s)
	return tostring(s or ""):match("^%s*(.-)%s*$") or ""
end

local function normalizeLang(raw)
	local s = trimStr(raw):lower()
	if s == "" then return nil end
	if I18N[s] then return s end
	local short = s:sub(1, 2)
	if I18N[short] then return short end
	return nil
end

local function detectLang(Window, WindUI)
	local candidates = {
		type(EV.SettingsState) == "table" and EV.SettingsState.LanguageCode,
		type(EV.SavedSettings) == "table" and EV.SavedSettings.LanguageCode,
		EV.Language,
		EV.CurrentLanguage,
		type(Window) == "table" and Window.Language,
		type(WindUI) == "table" and WindUI.Language,
	}
	for _, c in ipairs(candidates) do
		local code = normalizeLang(c)
		if code then return code end
	end
	return "pl"
end

local function resolveTab(Window, titleText)
	for _, fnName in ipairs({ "Tab", "AddTab", "CreateTab" }) do
		local fn = Window[fnName]
		if typeof(fn) == "function" then
			local ok, tab = pcall(fn, Window, {
				Title = titleText,
				Icon = "gamepad-2",
				Locked = false,
			})
			if ok and tab then
				return tab
			end
		end
	end
	return nil
end

local function safeUiCall(parent, fnName, opts)
	if type(parent) ~= "table" then return nil end
	local fn = parent[fnName]
	if typeof(fn) ~= "function" then return nil end
	local ok, res = pcall(fn, parent, opts)
	return ok and res or nil
end

local function addRangeSliderOnly(sec, opts)
	if type(sec) ~= "table" then return nil end
	local sliderOpts = {
		Title = opts.Title,
		Icon = opts.Icon,
		Min = opts.Min or 1,
		Max = opts.Max or 100,
		Step = 1,
		Default = opts.Default or 35,
		Value = {
			Min = opts.Min or 1,
			Max = opts.Max or 100,
			Default = opts.Default or 35,
		},
		Callback = opts.Callback,
	}

	for _, methodName in ipairs({ "Slider", "AddSlider", "CreateSlider" }) do
		if typeof(sec[methodName]) == "function" then
			local sl = safeUiCall(sec, methodName, sliderOpts)
			if sl then
				return sl
			end
		end
	end

	return nil
end

local function findButtonByTitle(titleText)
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

local function isPointInsideGui(guiObj, pt)
	if not guiObj or not guiObj.Visible then return false end
	local p = guiObj.AbsolutePosition
	local s = guiObj.AbsoluteSize
	return pt.X >= p.X and pt.X <= (p.X + s.X) and pt.Y >= p.Y and pt.Y <= (p.Y + s.Y)
end

local function getCharacterAndRoot()
	local char = LocalPlayer and LocalPlayer.Character
	if not char then return nil, nil end
	local root = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChildWhichIsA("BasePart")
	return char, root
end

local function getModelOrPartPosition(inst)
	if not inst or not inst.Parent then return nil end
	if inst:IsA("BasePart") then
		return inst.Position
	end
	if inst:IsA("Model") then
		local root = inst:FindFirstChild("HumanoidRootPart")
			or inst:FindFirstChild("Torso")
			or inst:FindFirstChild("UpperTorso")
			or inst:FindFirstChild("Head")
			or inst.PrimaryPart
			or inst:FindFirstChildWhichIsA("BasePart", true)
		if root and root:IsA("BasePart") then
			return root.Position
		end
		local okPivot, cf = pcall(function() return inst:GetPivot() end)
		if okPivot and typeof(cf) == "CFrame" then
			return cf.Position
		end
	end
	return nil
end

local function getModelOrPartCFrame(inst)
	if not inst or not inst.Parent then return CFrame.identity end
	if inst:IsA("BasePart") then
		return inst.CFrame
	end
	if inst:IsA("Model") then
		local root = inst:FindFirstChild("HumanoidRootPart")
			or inst:FindFirstChild("Torso")
			or inst:FindFirstChild("UpperTorso")
			or inst:FindFirstChild("Head")
			or inst.PrimaryPart
			or inst:FindFirstChildWhichIsA("BasePart", true)
		if root and root:IsA("BasePart") then
			return root.CFrame
		end
		local okPivot, cf = pcall(function() return inst:GetPivot() end)
		if okPivot and typeof(cf) == "CFrame" then
			return cf
		end
	end
	return CFrame.identity
end

local function getInventoryContainers()
	local list = {}
	local inv = LocalPlayer and LocalPlayer:FindFirstChild("Inventory")
	if inv then table.insert(list, inv) end
	local bp = LocalPlayer and LocalPlayer:FindFirstChildOfClass("Backpack")
	if bp then table.insert(list, bp) end
	local char = LocalPlayer and LocalPlayer.Character
	if char then table.insert(list, char) end
	return list
end

local function findWeaponInstance(weaponName)
	local aliases = { weaponName }
	if weaponName == "Chainsaw" then
		table.insert(aliases, "Chain Saw")
	elseif weaponName == "Chain Saw" then
		table.insert(aliases, "Chainsaw")
	end

	for _, alias in ipairs(aliases) do
		for _, container in ipairs(getInventoryContainers()) do
			local direct = container:FindFirstChild(alias)
			if direct then
				return direct
			end
			for _, desc in ipairs(container:GetDescendants()) do
				if desc.Name == alias then
					return desc
				end
			end
		end
	end
	return nil
end

local function getHeldWeaponName(allowedSet)
	local char = LocalPlayer and LocalPlayer.Character
	if not char then return nil end
	for _, child in ipairs(char:GetChildren()) do
		if (child:IsA("Tool") or child:IsA("Model") or child:IsA("Folder")) then
			if allowedSet[child.Name] then
				return child.Name
			elseif child.Name == "Chain Saw" and allowedSet["Chainsaw"] then
				return "Chainsaw"
			end
		end
	end
	return nil
end

local function collectOwnedAllowedWeapons(allowedNames)
	local found = {}
	local seen = {}
	for _, wName in ipairs(allowedNames) do
		if not seen[wName] and findWeaponInstance(wName) ~= nil then
			seen[wName] = true
			table.insert(found, wName)
		end
	end
	return found
end

local function hasOnlyAllowedAxesInInventory()
	local axeSet = {}
	for _, a in ipairs(AXE_ONLY_WEAPONS) do
		axeSet[a] = true
	end
	local allKillSet = {}
	for _, w in ipairs(KILL_AURA_WEAPONS) do
		allKillSet[w] = true
	end
	allKillSet["Chain Saw"] = true

	local foundAxes = {}
	for _, container in ipairs(getInventoryContainers()) do
		for _, item in ipairs(container:GetChildren()) do
			if allKillSet[item.Name] then
				if not axeSet[item.Name] then
					return false, nil
				end
				foundAxes[item.Name] = true
			end
		end
	end

	local count = 0
	local singleAxe = nil
	for axeName, _ in pairs(foundAxes) do
		count += 1
		singleAxe = axeName
	end

	if count == 1 and singleAxe then
		return true, singleAxe
	end
	return false, nil
end

local function resolveKillAuraWeapon()
	local allowedSet = {}
	for _, w in ipairs(KILL_AURA_WEAPONS) do
		allowedSet[w] = true
	end

	local onlyOneAxe, axeName = hasOnlyAllowedAxesInInventory()
	if onlyOneAxe and axeName then
		return axeName, findWeaponInstance(axeName)
	end

	local held = getHeldWeaponName(allowedSet)
	if held then
		return held, findWeaponInstance(held)
	end

	local owned = collectOwnedAllowedWeapons(KILL_AURA_WEAPONS)
	if #owned > 0 then
		local firstName = owned[1]
		return firstName, findWeaponInstance(firstName)
	end

	return nil, nil
end

local function resolveIceAuraWeapon()
	local allowedSet = {}
	for _, w in ipairs(ICE_AURA_WEAPONS) do
		allowedSet[w] = true
	end

	local held = getHeldWeaponName(allowedSet)
	if held then
		return held, findWeaponInstance(held)
	end

	local owned = collectOwnedAllowedWeapons(ICE_AURA_WEAPONS)
	if #owned > 0 then
		local firstName = owned[1]
		return firstName, findWeaponInstance(firstName)
	end

	return nil, nil
end

local function resolveTreeAuraWeapon()
	local allowedSet = {}
	for _, w in ipairs(TREE_AURA_WEAPONS) do
		allowedSet[w] = true
	end

	local held = getHeldWeaponName(allowedSet)
	if held then
		return held, findWeaponInstance(held)
	end

	local owned = collectOwnedAllowedWeapons(TREE_AURA_WEAPONS)
	if #owned > 0 then
		local firstName = owned[1]
		return firstName, findWeaponInstance(firstName)
	end

	return nil, nil
end

local function getRemoteEventsFolder()
	local ok, folder = pcall(function()
		return ReplicatedStorage:WaitForChild("RemoteEvents", 3)
	end)
	return ok and folder or ReplicatedStorage:FindFirstChild("RemoteEvents")
end

local function buildHitId(counter)
	local uid = math.floor((os.clock() % 1000) * 10000000) + counter
	return tostring(counter) .. "_" .. tostring(uid)
end

local function sendDamagePacketsToTarget(targetInst, weaponInst, hitCounter, soundTag, isTopChop)
	local remotes = getRemoteEventsFolder()
	if not remotes or not targetInst or not weaponInst then return end

	local char, root = getCharacterAndRoot()
	local head = char and char:FindFirstChild("Head") or root
	local targetCf = getModelOrPartCFrame(targetInst)
	local targetPos = targetCf.Position
	local hitId = buildHitId(hitCounter)

	local playHitSound = remotes:FindFirstChild("PlayEnemyHitSound")
	if playHitSound and typeof(playHitSound.FireServer) == "function" then
		pcall(function()
			playHitSound:FireServer("FireAllClients", targetInst, weaponInst)
		end)
	end

	local toolDamage = remotes:FindFirstChild("ToolDamageObject")
	if toolDamage and typeof(toolDamage.InvokeServer) == "function" then
		pcall(function()
			toolDamage:InvokeServer(targetInst, weaponInst, hitId, targetCf, isTopChop == true)
		end)
	end

	if soundTag then
		local reqSound = remotes:FindFirstChild("RequestReplicateSound")
		if reqSound and typeof(reqSound.FireServer) == "function" then
			pcall(function()
				reqSound:FireServer("FireAllClients", soundTag, {
					Instance = head,
					Volume = 0.4,
					FallbackPosition = vector.create(targetPos.X, targetPos.Y, targetPos.Z),
				})
			end)
		end
	end
end

local function sendTreeHitPacket(treeInst, weaponInst, hitCounter, isTopChop)
	local remotes = getRemoteEventsFolder()
	if not remotes or not treeInst or not weaponInst then return end

	local char, root = getCharacterAndRoot()
	local head = char and char:FindFirstChild("Head") or root
	local treeCf = getModelOrPartCFrame(treeInst)
	local treePos = treeCf.Position
	local hitId = tostring(hitCounter) .. "_11896119160"

	local playHitSound = remotes:FindFirstChild("PlayEnemyHitSound")
	local toolDamage = remotes:FindFirstChild("ToolDamageObject")
	local reqSound = remotes:FindFirstChild("RequestReplicateSound")

	if playHitSound and typeof(playHitSound.FireServer) == "function" then
		pcall(function()
			playHitSound:FireServer("FireAllClients", treeInst, weaponInst)
		end)
	end

	if toolDamage and typeof(toolDamage.InvokeServer) == "function" then
		pcall(function()
			toolDamage:InvokeServer(treeInst, weaponInst, hitId, treeCf, false)
		end)
	end

	if not isTopChop and reqSound and typeof(reqSound.FireServer) == "function" then
		pcall(function()
			reqSound:FireServer("FireAllClients", "WoodChop", {
				Instance = head,
				Volume = 0.4,
				FallbackPosition = vector.create(treePos.X, treePos.Y + 1.465, treePos.Z),
			})
		end)
	end
end

local function sendTreeFinishPacket(treeName, treeCf, weaponInst, hitCounter)
	local remotes = getRemoteEventsFolder()
	if not remotes or not weaponInst or not treeName then return end

	local hitId = tostring(hitCounter) .. "_11896119160"
	local playHitSound = remotes:FindFirstChild("PlayEnemyHitSound")
	local toolDamage = remotes:FindFirstChild("ToolDamageObject")

	local repTreeRef = ReplicatedStorage:FindFirstChild(treeName)
	if repTreeRef and playHitSound and typeof(playHitSound.FireServer) == "function" then
		pcall(function()
			playHitSound:FireServer("FireAllClients", repTreeRef, weaponInst)
		end)
	end

	if toolDamage and typeof(toolDamage.InvokeServer) == "function" then
		pcall(function()
			local dummyModel = Instance.new("Model", nil)
			toolDamage:InvokeServer(dummyModel, weaponInst, hitId, treeCf or CFrame.identity, true)
			pcall(function() dummyModel:Destroy() end)
		end)
	end
end

local function sendIceBreakPackets(iceInst, weaponInst, hitCounter)
	local remotes = getRemoteEventsFolder()
	if not remotes or not iceInst or not weaponInst then return end

	local char, root = getCharacterAndRoot()
	local head = char and char:FindFirstChild("Head") or root
	local iceCf = getModelOrPartCFrame(iceInst)
	local icePos = iceCf.Position
	local hitId = buildHitId(hitCounter)

	local playHitSound = remotes:FindFirstChild("PlayEnemyHitSound")
	if playHitSound and typeof(playHitSound.FireServer) == "function" then
		pcall(function()
			playHitSound:FireServer("FireAllClients", iceInst, weaponInst)
		end)
	end

	local toolDamage = remotes:FindFirstChild("ToolDamageObject")
	if toolDamage and typeof(toolDamage.InvokeServer) == "function" then
		pcall(function()
			toolDamage:InvokeServer(iceInst, weaponInst, hitId, iceCf, false)
		end)
	end

	local reqSound = remotes:FindFirstChild("RequestReplicateSound")
	if reqSound and typeof(reqSound.FireServer) == "function" then
		pcall(function()
			reqSound:FireServer("FireAllClients", "IceHit", {
				Instance = head,
				Volume = 0.4,
				FallbackPosition = vector.create(icePos.X, icePos.Y, icePos.Z),
			})
		end)
	end
end

local function collectIceTargetsInRange(rootPos, maxRange)
	local targets = {}
	local seen = {}

	local function tryAdd(obj)
		if not obj or seen[obj] then return end
		local pos = getModelOrPartPosition(obj)
		if not pos then return end
		if (pos - rootPos).Magnitude <= maxRange then
			seen[obj] = true
			table.insert(targets, obj)
		end
	end

	local mapFolder = workspace:FindFirstChild("Map")
	local landmarks = mapFolder and mapFolder:FindFirstChild("Landmarks")
	local iceTemple = landmarks and landmarks:FindFirstChild("Ice Temple")
	if iceTemple then
		local directIce = iceTemple:FindFirstChild("IceBlock")
		if directIce then
			tryAdd(directIce)
		end
		for _, desc in ipairs(iceTemple:GetDescendants()) do
			local nLower = desc.Name:lower()
			if nLower:find("ice", 1, true) and (desc:IsA("BasePart") or desc:IsA("Model")) then
				tryAdd(desc)
			end
		end
	end

	for _, desc in ipairs(workspace:GetDescendants()) do
		if desc.Name == "IceBlock" and (desc:IsA("BasePart") or desc:IsA("Model")) then
			tryAdd(desc)
		end
	end

	return targets
end

local function buildExpandedTreeSet(treeListArr, selectedTreesMap)
	local set = {}
	for _, name in ipairs(treeListArr) do
		if selectedTreesMap[name] then
			set[tostring(name):lower()] = true
			local variants = TREE_SUB_VARIANTS[name]
			if type(variants) == "table" then
				for _, subName in ipairs(variants) do
					set[tostring(subName):lower()] = true
				end
			end
		end
	end
	return set
end

local function collectTreeTargetsInRange(rootPos, maxRange, expandedLowerSet)
	local matches = {}
	local seen = {}

	local function scanContainer(container)
		if not container then return end
		for _, desc in ipairs(container:GetDescendants()) do
			if not seen[desc] and expandedLowerSet[desc.Name:lower()] and (desc:IsA("Model") or desc:IsA("BasePart")) then
				local pos = getModelOrPartPosition(desc)
				if pos and (pos - rootPos).Magnitude <= maxRange then
					seen[desc] = true
					table.insert(matches, { inst = desc, pos = pos, cf = getModelOrPartCFrame(desc) })
				end
			end
		end
	end

	local mapFolder = workspace:FindFirstChild("Map")
	scanContainer(mapFolder and mapFolder:FindFirstChild("Foliage"))
	if #matches == 0 then
		scanContainer(mapFolder)
	end

	return matches
end

local function Init(Window, WindUI, SignalAPI)
	if type(Window) ~= "table" then return nil end

	local alive = true
	local killAuraEnabled = false
	local iceAuraEnabled = false
	local killVisualEffectEnabled = false
	local killSliderValue = 35
	local selectedKillCircleColor = CIRCLE_COLOR_OPTIONS[1].Color
	local selectedKillCircleColorName = CIRCLE_COLOR_OPTIONS[1].Name

	local treeAuraEnabled = false
	local treeSliderValue = 35
	local treeVisualRangeEnabled = false
	local selectedTreeCircleColor = CIRCLE_COLOR_OPTIONS[3].Color
	local selectedTreeCircleColorName = CIRCLE_COLOR_OPTIONS[3].Name
	local treeChopEffectEnabled = false

	local autoPlantEnabled = false
	local campfireCoords = nil
	local choppedTreePositions = {}
	local treeHitTracker = {}

	local hitCounter = 1

	local langCode = detectLang(Window, WindUI)
	local txt = I18N[langCode] or I18N.pl

	local npcList = {}
	for _, name in ipairs(DEFAULT_NPC_LIST) do
		table.insert(npcList, name)
	end
	local selectedNpcs = {}
	for _, name in ipairs(npcList) do
		selectedNpcs[name] = true
	end

	local treeList = {}
	for _, name in ipairs(DEFAULT_TREE_LIST) do
		table.insert(treeList, name)
	end
	local selectedTrees = {}
	for _, name in ipairs(treeList) do
		if not DEFAULT_DISABLED_TREES[name] then
			selectedTrees[name] = true
		end
	end

	local saplingList = {}
	for _, name in ipairs(DEFAULT_SAPLING_LIST) do
		table.insert(saplingList, name)
	end
	local selectedSaplings = {}
	for _, name in ipairs(saplingList) do
		selectedSaplings[name] = true
	end

	local selectedPlantSpots = {
		campfire = false,
		where_tree_was = false,
	}

	local activePopupGui = nil
	local outsideClickConn = nil
	local combatConn = nil
	local killRingConn = nil
	local killRingFolder = nil
	local killRingSegments = {}

	local treeRingConn = nil
	local treeRingFolder = nil
	local treeRingSegments = {}

	local lastCombatTick = 0

	local function getKillEffectiveRange()
		return (math.clamp(killSliderValue, 1, 100) / 100) * 90
	end

	local function getTreeEffectiveRange()
		return (math.clamp(treeSliderValue, 1, 100) / 100) * 90
	end

	local function notifyUser(titleText, descText)
		if type(WindUI) == "table" and typeof(WindUI.Notify) == "function" then
			pcall(function()
				WindUI:Notify({
					Title = tostring(titleText),
					Content = tostring(descText),
					Duration = 5,
				})
			end)
		end
	end

	local function buildMarkedLowerSet(listArr, mapArr)
		local set = {}
		for _, name in ipairs(listArr) do
			if mapArr[name] then
				set[tostring(name):lower()] = true
			end
		end
		return set
	end

	local function closePopupGui()
		if outsideClickConn then
			pcall(function() outsideClickConn:Disconnect() end)
			outsideClickConn = nil
		end
		if activePopupGui and activePopupGui.Parent then
			pcall(function() activePopupGui:Destroy() end)
		end
		activePopupGui = nil
	end

	local function destroyRingGroup(mode)
		if mode == "kill" then
			if killRingConn then
				pcall(function() killRingConn:Disconnect() end)
				killRingConn = nil
			end
			table.clear(killRingSegments)
			if killRingFolder and killRingFolder.Parent then
				pcall(function() killRingFolder:Destroy() end)
			end
			killRingFolder = nil
		else
			if treeRingConn then
				pcall(function() treeRingConn:Disconnect() end)
				treeRingConn = nil
			end
			table.clear(treeRingSegments)
			if treeRingFolder and treeRingFolder.Parent then
				pcall(function() treeRingFolder:Destroy() end)
			end
			treeRingFolder = nil
		end
	end

	local function applyRingGroupStyleAndPosition(mode)
		local isKill = (mode == "kill")
		local enabled = isKill and killVisualEffectEnabled or treeVisualRangeEnabled
		local folder = isKill and killRingFolder or treeRingFolder
		local segments = isKill and killRingSegments or treeRingSegments
		local colorVal = isKill and selectedKillCircleColor or selectedTreeCircleColor
		local radius = isKill and getKillEffectiveRange() or getTreeEffectiveRange()

		if not enabled or not alive or not folder or #segments == 0 then return end
		local _, root = getCharacterAndRoot()
		if not root then return end

		local count = #segments
		local r = math.max(0.5, radius)
		local yPos = isKill and (root.Position.Y - 2.65) or (root.Position.Y - 2.15)
		local centerX = root.Position.X
		local centerZ = root.Position.Z

		local arcLen = (2 * math.pi * r) / count
		local segLen = math.clamp(arcLen * 1.12, 0.25, 18)
		local segThick = math.clamp(r * 0.012, 0.14, 0.55)

		for idx, seg in ipairs(segments) do
			if seg and seg.Parent then
				local theta = ((idx - 1) / count) * (2 * math.pi)
				local px = centerX + math.cos(theta) * r
				local pz = centerZ + math.sin(theta) * r
				seg.Size = Vector3.new(segThick, segThick, segLen)
				seg.Color = colorVal
				seg.CFrame = CFrame.new(px, yPos, pz) * CFrame.Angles(0, -theta, 0)
			end
		end
	end

	local function setRingGroupEnabled(mode, enabled)
		local isKill = (mode == "kill")
		if isKill then
			killVisualEffectEnabled = enabled == true
		else
			treeVisualRangeEnabled = enabled == true
		end

		local activeNow = isKill and killVisualEffectEnabled or treeVisualRangeEnabled
		if not activeNow then
			destroyRingGroup(mode)
			return
		end

		destroyRingGroup(mode)
		local folder = Instance.new("Folder")
		folder.Name = isKill and "EV_KillAuraVisualRing" or "EV_TreeAuraVisualRing"
		folder.Parent = workspace

		local targetList = isKill and killRingSegments or treeRingSegments
		local colorVal = isKill and selectedKillCircleColor or selectedTreeCircleColor

		for i = 1, 72 do
			local seg = Instance.new("Part")
			seg.Name = "RingSeg_" .. tostring(i)
			seg.Material = Enum.Material.Neon
			seg.Color = colorVal
			seg.Transparency = 0.08
			seg.Anchored = true
			seg.CanCollide = false
			seg.CanTouch = false
			seg.CanQuery = false
			seg.CastShadow = false
			seg.TopSurface = Enum.SurfaceType.Smooth
			seg.BottomSurface = Enum.SurfaceType.Smooth
			seg.Parent = folder
			table.insert(targetList, seg)
		end

		if isKill then
			killRingFolder = folder
			applyRingGroupStyleAndPosition("kill")
			killRingConn = RunService.RenderStepped:Connect(function()
				if not alive or not killVisualEffectEnabled then return end
				applyRingGroupStyleAndPosition("kill")
			end)
		else
			treeRingFolder = folder
			applyRingGroupStyleAndPosition("tree")
			treeRingConn = RunService.RenderStepped:Connect(function()
				if not alive or not treeVisualRangeEnabled then return end
				applyRingGroupStyleAndPosition("tree")
			end)
		end
	end

	local function playTreeChopVisualEffect(pos)
		if not treeChopEffectEnabled or not pos then return end
		pcall(function()
			local p = Instance.new("Part")
			p.Name = "EV_ChopEffectPart"
			p.Size = Vector3.new(0.45, 0.45, 0.45)
			p.Shape = Enum.PartType.Ball
			p.Material = Enum.Material.Neon
			p.Color = selectedTreeCircleColor
			p.Anchored = true
			p.CanCollide = false
			p.CanTouch = false
			p.CanQuery = false
			p.Position = pos + Vector3.new(0, 1.5, 0)
			p.Parent = workspace
			task.delay(0.16, function()
				if p and p.Parent then
					p:Destroy()
				end
			end)
		end)
	end

	local function openPopupList(anchorBtn, mode)
		if activePopupGui and activePopupGui.Parent then
			local sameMode = activePopupGui:GetAttribute("PopupMode") == mode
			closePopupGui()
			if sameMode then
				return
			end
		end

		closePopupGui()
		local parentGui = nil
		local okCore = pcall(function()
			local f = Instance.new("Folder")
			f.Parent = CoreGui
			f:Destroy()
		end)
		parentGui = okCore and CoreGui or (LocalPlayer and LocalPlayer:FindFirstChildOfClass("PlayerGui"))
		if not parentGui then return end

		local sg = Instance.new("ScreenGui")
		sg.Name = "EV_MainGamePopupList"
		sg.ResetOnSpawn = false
		sg.IgnoreGuiInset = true
		sg.DisplayOrder = 999992
		sg:SetAttribute("PopupMode", mode)
		sg.Parent = parentGui
		activePopupGui = sg

		local boxW, boxH = 260, 350
		local cam = workspace.CurrentCamera
		local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
		local posX = math.clamp(vp.X * 0.5 - boxW * 0.5, 8, math.max(8, vp.X - boxW - 8))
		local posY = math.clamp(vp.Y * 0.5 - boxH * 0.5, 8, math.max(8, vp.Y - boxH - 8))
		if anchorBtn and anchorBtn:IsA("GuiObject") then
			local ap = anchorBtn.AbsolutePosition
			local asz = anchorBtn.AbsoluteSize
			posX = math.clamp(ap.X + asz.X + 12, 8, math.max(8, vp.X - boxW - 8))
			posY = math.clamp(ap.Y, 8, math.max(8, vp.Y - boxH - 8))
		end

		local box = Instance.new("Frame")
		box.Size = UDim2.fromOffset(boxW, boxH)
		box.Position = UDim2.fromOffset(posX, posY)
		box.BackgroundColor3 = Color3.fromRGB(22, 24, 30)
		box.BackgroundTransparency = 0.06
		box.BorderSizePixel = 0
		box.Parent = sg
		Instance.new("UICorner", box).CornerRadius = UDim.new(0, 10)

		local stroke = Instance.new("UIStroke")
		stroke.Color = Color3.fromRGB(220, 50, 70)
		stroke.Thickness = 1.2
		stroke.Transparency = 0.35
		stroke.Parent = box

		local searchBox = Instance.new("TextBox")
		searchBox.Size = UDim2.new(1, -16, 0, 30)
		searchBox.Position = UDim2.fromOffset(8, 8)
		searchBox.BackgroundColor3 = Color3.fromRGB(14, 16, 20)
		searchBox.BorderSizePixel = 0
		searchBox.Font = Enum.Font.Gotham
		searchBox.TextSize = 13
		searchBox.TextColor3 = Color3.fromRGB(245, 245, 248)
		searchBox.PlaceholderText = txt.searchPlaceholder
		searchBox.Text = ""
		searchBox.ClearTextOnFocus = false
		searchBox.Parent = box
		Instance.new("UICorner", searchBox).CornerRadius = UDim.new(0, 7)

		local isMultiCheck = (mode == "npc" or mode == "tree" or mode == "sapling" or mode == "plant_spot")
		local scrollTop = isMultiCheck and 72 or 44
		local scrollH = isMultiCheck and -78 or -52

		local btnAll, btnClear
		if isMultiCheck then
			btnAll = Instance.new("TextButton")
			btnAll.Size = UDim2.new(0.5, -10, 0, 24)
			btnAll.Position = UDim2.fromOffset(8, 43)
			btnAll.BackgroundColor3 = Color3.fromRGB(36, 40, 48)
			btnAll.BorderSizePixel = 0
			btnAll.Font = Enum.Font.GothamMedium
			btnAll.TextSize = 11
			btnAll.TextColor3 = Color3.fromRGB(235, 240, 238)
			btnAll.Text = txt.selectAll
			btnAll.Parent = box
			Instance.new("UICorner", btnAll).CornerRadius = UDim.new(0, 6)

			btnClear = Instance.new("TextButton")
			btnClear.Size = UDim2.new(0.5, -10, 0, 24)
			btnClear.Position = UDim2.new(0.5, 2, 0, 43)
			btnClear.BackgroundColor3 = Color3.fromRGB(36, 40, 48)
			btnClear.BorderSizePixel = 0
			btnClear.Font = Enum.Font.GothamMedium
			btnClear.TextSize = 11
			btnClear.TextColor3 = Color3.fromRGB(235, 240, 238)
			btnClear.Text = txt.clearAll
			btnClear.Parent = box
			Instance.new("UICorner", btnClear).CornerRadius = UDim.new(0, 6)
		end

		local scroll = Instance.new("ScrollingFrame")
		scroll.Size = UDim2.new(1, -16, 1, scrollH)
		scroll.Position = UDim2.fromOffset(8, scrollTop)
		scroll.BackgroundTransparency = 1
		scroll.ScrollBarThickness = 3
		scroll.CanvasSize = UDim2.fromOffset(0, 0)
		scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
		scroll.Parent = box

		local layout = Instance.new("UIListLayout")
		layout.Padding = UDim.new(0, 4)
		layout.Parent = scroll

		local function rebuild()
			for _, child in ipairs(scroll:GetChildren()) do
				if child:IsA("TextButton") then
					child:Destroy()
				end
			end
			local q = trimStr(searchBox.Text):lower()

			if mode == "npc" or mode == "tree" or mode == "sapling" then
				local srcList = (mode == "npc") and npcList or ((mode == "tree") and treeList or saplingList)
				local srcMap = (mode == "npc") and selectedNpcs or ((mode == "tree") and selectedTrees or selectedSaplings)
				for _, itemName in ipairs(srcList) do
					if q == "" or tostring(itemName):lower():find(q, 1, true) then
						local isChecked = srcMap[itemName] == true
						local row = Instance.new("TextButton")
						row.Size = UDim2.new(1, 0, 0, 28)
						row.BackgroundColor3 = isChecked and Color3.fromRGB(140, 32, 46) or Color3.fromRGB(32, 35, 42)
						row.BackgroundTransparency = isChecked and 0.15 or 0.35
						row.BorderSizePixel = 0
						row.Font = isChecked and Enum.Font.GothamBold or Enum.Font.Gotham
						row.TextSize = 13
						row.TextXAlignment = Enum.TextXAlignment.Left
						row.TextColor3 = Color3.fromRGB(248, 248, 250)
						row.Text = (isChecked and "  ✓  " or "     ") .. tostring(itemName)
						row.Parent = scroll
						Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6)

						row.MouseButton1Click:Connect(function()
							srcMap[itemName] = not srcMap[itemName]
							rebuild()
						end)
					end
				end
			elseif mode == "plant_spot" then
				for _, spotOpt in ipairs(PLANT_SPOT_OPTIONS) do
					if q == "" or spotOpt.Label:lower():find(q, 1, true) then
						local isChecked = selectedPlantSpots[spotOpt.Id] == true
						local row = Instance.new("TextButton")
						row.Size = UDim2.new(1, 0, 0, 28)
						row.BackgroundColor3 = isChecked and Color3.fromRGB(140, 32, 46) or Color3.fromRGB(32, 35, 42)
						row.BackgroundTransparency = isChecked and 0.15 or 0.35
						row.BorderSizePixel = 0
						row.Font = isChecked and Enum.Font.GothamBold or Enum.Font.Gotham
						row.TextSize = 12
						row.TextXAlignment = Enum.TextXAlignment.Left
						row.TextColor3 = Color3.fromRGB(248, 248, 250)
						row.Text = (isChecked and "  ✓  " or "     ") .. spotOpt.Label
						row.Parent = scroll
						Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6)

						row.MouseButton1Click:Connect(function()
							selectedPlantSpots[spotOpt.Id] = not selectedPlantSpots[spotOpt.Id]
							rebuild()
						end)
					end
				end
			else
				for _, opt in ipairs(CIRCLE_COLOR_OPTIONS) do
					if q == "" or opt.Name:lower():find(q, 1, true) then
						local isCurrent = (mode == "kill_color" and selectedKillCircleColorName == opt.Name)
							or (mode == "tree_color" and selectedTreeCircleColorName == opt.Name)
						local row = Instance.new("TextButton")
						row.Size = UDim2.new(1, 0, 0, 28)
						row.BackgroundColor3 = isCurrent and Color3.fromRGB(48, 54, 66) or Color3.fromRGB(32, 35, 42)
						row.BackgroundTransparency = isCurrent and 0.12 or 0.35
						row.BorderSizePixel = 0
						row.Font = isCurrent and Enum.Font.GothamBold or Enum.Font.Gotham
						row.TextSize = 13
						row.TextXAlignment = Enum.TextXAlignment.Left
						row.TextColor3 = Color3.fromRGB(248, 248, 250)
						row.Text = (isCurrent and "  ●  " or "     ") .. opt.Name
						row.Parent = scroll
						Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6)

						local swatch = Instance.new("Frame")
						swatch.Size = UDim2.fromOffset(14, 14)
						swatch.Position = UDim2.new(1, -22, 0.5, -7)
						swatch.BackgroundColor3 = opt.Color
						swatch.BorderSizePixel = 0
						swatch.Parent = row
						Instance.new("UICorner", swatch).CornerRadius = UDim.new(1, 0)

						row.MouseButton1Click:Connect(function()
							if mode == "kill_color" then
								selectedKillCircleColor = opt.Color
								selectedKillCircleColorName = opt.Name
								applyRingGroupStyleAndPosition("kill")
							else
								selectedTreeCircleColor = opt.Color
								selectedTreeCircleColorName = opt.Name
								applyRingGroupStyleAndPosition("tree")
							end
							rebuild()
						end)
					end
				end
			end
		end

		if btnAll then
			btnAll.MouseButton1Click:Connect(function()
				if mode == "npc" then
					for _, n in ipairs(npcList) do selectedNpcs[n] = true end
				elseif mode == "tree" then
					for _, n in ipairs(treeList) do selectedTrees[n] = true end
				elseif mode == "sapling" then
					for _, n in ipairs(saplingList) do selectedSaplings[n] = true end
				elseif mode == "plant_spot" then
					for _, s in ipairs(PLANT_SPOT_OPTIONS) do selectedPlantSpots[s.Id] = true end
				end
				rebuild()
			end)
		end

		if btnClear then
			btnClear.MouseButton1Click:Connect(function()
				if mode == "npc" then
					table.clear(selectedNpcs)
				elseif mode == "tree" then
					table.clear(selectedTrees)
				elseif mode == "sapling" then
					table.clear(selectedSaplings)
				elseif mode == "plant_spot" then
					table.clear(selectedPlantSpots)
				end
				rebuild()
			end)
		end

		searchBox:GetPropertyChangedSignal("Text"):Connect(rebuild)
		outsideClickConn = UserInputService.InputBegan:Connect(function(input, gp)
			if not alive or not activePopupGui then return end
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				local p2 = Vector2.new(input.Position.X, input.Position.Y)
				if not isPointInsideGui(box, p2) and not (anchorBtn and isPointInsideGui(anchorBtn, p2)) then
					closePopupGui()
				end
			end
		end)

		rebuild()
	end

	local function collectSelectedNpcsInRange(rootPos, maxRange, markedLowerSet)
		local matches = {}
		local charsFolder = workspace:FindFirstChild("Characters")
		if not charsFolder then return matches end

		for _, child in ipairs(charsFolder:GetChildren()) do
			if markedLowerSet[child.Name:lower()] then
				local hum = child:FindFirstChildOfClass("Humanoid")
				if not hum or hum.Health > 0 then
					local pos = getModelOrPartPosition(child)
					if pos and (pos - rootPos).Magnitude <= maxRange then
						table.insert(matches, child)
					end
				end
			end
		end
		return matches
	end

	local function runKillAuraStep()
		local _, root = getCharacterAndRoot()
		if not root then return end

		local markedLowerSet = buildMarkedLowerSet(npcList, selectedNpcs)
		if next(markedLowerSet) == nil then return end

		local targets = collectSelectedNpcsInRange(root.Position, getKillEffectiveRange(), markedLowerSet)
		if #targets == 0 then return end

		local weaponName, weaponInst = resolveKillAuraWeapon()
		if not weaponName or not weaponInst then return end

		for _, targetNpc in ipairs(targets) do
			if not alive or not killAuraEnabled then break end
			hitCounter += 1
			sendDamagePacketsToTarget(targetNpc, weaponInst, hitCounter, "WeaponHit", false)
		end
	end

	local function runIceAuraStep()
		local _, root = getCharacterAndRoot()
		if not root then return end

		local weaponName, weaponInst = resolveIceAuraWeapon()
		if not weaponName or not weaponInst then return end

		local iceTargets = collectIceTargetsInRange(root.Position, getKillEffectiveRange())
		if #iceTargets == 0 then return end

		for _, iceObj in ipairs(iceTargets) do
			if not alive or not iceAuraEnabled then break end
			hitCounter += 1
			sendIceBreakPackets(iceObj, weaponInst, hitCounter)
		end
	end

	local function flushVanishedTrees(activeSet, weaponInst)
		for inst, info in pairs(treeHitTracker) do
			if not activeSet[inst] or not inst.Parent then
				hitCounter += 1
				sendTreeFinishPacket(info.name, info.cf, weaponInst, hitCounter)
				if info.pos then
					table.insert(choppedTreePositions, info.pos)
				end
				treeHitTracker[inst] = nil
			end
		end
	end

	local function runTreeAuraStep()
		local _, root = getCharacterAndRoot()
		if not root then return end

		local weaponName, weaponInst = resolveTreeAuraWeapon()
		if not weaponName or not weaponInst then return end

		local expandedLowerSet = buildExpandedTreeSet(treeList, selectedTrees)
		if next(expandedLowerSet) == nil then return end

		local treeTargets = collectTreeTargetsInRange(root.Position, getTreeEffectiveRange(), expandedLowerSet)
		local activeSet = {}
		for _, entry in ipairs(treeTargets) do
			activeSet[entry.inst] = true
		end
		flushVanishedTrees(activeSet, weaponInst)

		if #treeTargets == 0 then return end

		local isTopChop = TOP_CHOP_WEAPONS[weaponName] == true

		for _, entry in ipairs(treeTargets) do
			if not alive or not treeAuraEnabled then break end
			local treeInst = entry.inst
			if treeInst and treeInst.Parent then
				treeHitTracker[treeInst] = {
					name = treeInst.Name,
					pos = entry.pos,
					cf = entry.cf,
				}
				hitCounter += 1
				sendTreeHitPacket(treeInst, weaponInst, hitCounter, isTopChop)
				playTreeChopVisualEffect(entry.pos)
				if not treeInst.Parent then
					hitCounter += 1
					sendTreeFinishPacket(treeInst.Name, entry.cf, weaponInst, hitCounter)
					table.insert(choppedTreePositions, entry.pos)
					treeHitTracker[treeInst] = nil
				end
			end
		end
	end

	local function runAutoPlantStep()
		if not autoPlantEnabled then return end
		local _ = campfireCoords
		local _ = choppedTreePositions
		local _ = selectedSaplings
		local _ = selectedPlantSpots
	end

	local function ensureCombatLoop()
		local anyLoopActive = killAuraEnabled or iceAuraEnabled or treeAuraEnabled or autoPlantEnabled
		if not anyLoopActive then
			if combatConn then
				pcall(function() combatConn:Disconnect() end)
				combatConn = nil
			end
			return
		end

		if combatConn then return end
		combatConn = RunService.Heartbeat:Connect(function(dt)
			if not alive then return end
			lastCombatTick += dt
			if lastCombatTick >= 0.07 then
				lastCombatTick = 0
				if killAuraEnabled then
					runKillAuraStep()
				end
				if iceAuraEnabled then
					runIceAuraStep()
				end
				if treeAuraEnabled then
					runTreeAuraStep()
				end
				if autoPlantEnabled then
					runAutoPlantStep()
				end
			end
		end)
	end

	local Tab = resolveTab(Window, txt.tabTitle)
	if not Tab then return nil end

	EV.Tabs.MainGame = Tab

	local secCombat = safeUiCall(Tab, "Section", {
		Title = txt.sectionTitle,
		Icon = "swords",
		Opened = true,
	}) or Tab

	safeUiCall(secCombat, "Toggle", {
		Title = txt.killAuraToggle,
		Icon = "crosshair",
		Value = false,
		Callback = function(state)
			if not alive then return end
			killAuraEnabled = state == true
			if killAuraEnabled then
				notifyUser(txt.meleeWarningTitle, txt.meleeWarningDesc)
				local wName = resolveKillAuraWeapon()
				if not wName then
					notifyUser(txt.noWeaponTitle, txt.noWeaponDesc)
				end
			end
			ensureCombatLoop()
		end,
	})

	safeUiCall(secCombat, "Button", {
		Title = txt.npcListButton,
		Icon = "list",
		Callback = function()
			if not alive then return end
			local anchor = findButtonByTitle(txt.npcListButton)
			openPopupList(anchor, "npc")
		end,
	})

	addRangeSliderOnly(secCombat, {
		Title = txt.rangeSlider,
		Icon = "ruler",
		Min = 1,
		Max = 100,
		Default = killSliderValue,
		Callback = function(val)
			if not alive then return end
			local num = type(val) == "table" and tonumber(val[1]) or tonumber(val)
			if num then
				killSliderValue = math.clamp(math.floor(num + 0.5), 1, 100)
				applyRingGroupStyleAndPosition("kill")
			end
		end,
	})

	safeUiCall(secCombat, "Toggle", {
		Title = txt.iceAuraToggle,
		Icon = "snowflake",
		Value = false,
		Callback = function(state)
			if not alive then return end
			iceAuraEnabled = state == true
			ensureCombatLoop()
		end,
	})

	safeUiCall(secCombat, "Toggle", {
		Title = txt.visualEffectToggle,
		Icon = "circle-dot",
		Value = false,
		Callback = function(state)
			if not alive then return end
			setRingGroupEnabled("kill", state == true)
		end,
	})

	safeUiCall(secCombat, "Button", {
		Title = txt.circleColorButton,
		Icon = "palette",
		Callback = function()
			if not alive then return end
			local anchor = findButtonByTitle(txt.circleColorButton)
			openPopupList(anchor, "kill_color")
		end,
	})

	local secTree = safeUiCall(Tab, "Section", {
		Title = txt.treeSectionTitle,
		Icon = "trees",
		Opened = true,
	}) or Tab

	safeUiCall(secTree, "Toggle", {
		Title = txt.treeAuraToggle,
		Icon = "axe",
		Value = false,
		Callback = function(state)
			if not alive then return end
			treeAuraEnabled = state == true
			if treeAuraEnabled then
				notifyUser(txt.treeWarningTitle, txt.treeWarningDesc)
			end
			ensureCombatLoop()
		end,
	})

	safeUiCall(secTree, "Button", {
		Title = txt.treeListButton,
		Icon = "list",
		Callback = function()
			if not alive then return end
			local anchor = findButtonByTitle(txt.treeListButton)
			openPopupList(anchor, "tree")
		end,
	})

	addRangeSliderOnly(secTree, {
		Title = txt.treeRangeSlider,
		Icon = "ruler",
		Min = 1,
		Max = 100,
		Default = treeSliderValue,
		Callback = function(val)
			if not alive then return end
			local num = type(val) == "table" and tonumber(val[1]) or tonumber(val)
			if num then
				treeSliderValue = math.clamp(math.floor(num + 0.5), 1, 100)
				applyRingGroupStyleAndPosition("tree")
			end
		end,
	})

	safeUiCall(secTree, "Toggle", {
		Title = txt.treeVisualRangeToggle,
		Icon = "circle-dot",
		Value = false,
		Callback = function(state)
			if not alive then return end
			setRingGroupEnabled("tree", state == true)
		end,
	})

	safeUiCall(secTree, "Button", {
		Title = txt.treeCircleColorButton,
		Icon = "palette",
		Callback = function()
			if not alive then return end
			local anchor = findButtonByTitle(txt.treeCircleColorButton)
			openPopupList(anchor, "tree_color")
		end,
	})

	safeUiCall(secTree, "Toggle", {
		Title = txt.treeChopEffectToggle,
		Icon = "sparkles",
		Value = false,
		Callback = function(state)
			if not alive then return end
			treeChopEffectEnabled = state == true
		end,
	})

	safeUiCall(secTree, "Toggle", {
		Title = txt.autoPlantToggle,
		Icon = "sprout",
		Value = false,
		Callback = function(state)
			if not alive then return end
			autoPlantEnabled = state == true
			ensureCombatLoop()
		end,
	})

	safeUiCall(secTree, "Button", {
		Title = txt.saplingListButton,
		Icon = "list",
		Callback = function()
			if not alive then return end
			local anchor = findButtonByTitle(txt.saplingListButton)
			openPopupList(anchor, "sapling")
		end,
	})

	safeUiCall(secTree, "Button", {
		Title = txt.plantSpotButton,
		Icon = "map-pin",
		Callback = function()
			if not alive then return end
			local anchor = findButtonByTitle(txt.plantSpotButton)
			openPopupList(anchor, "plant_spot")
		end,
	})

	local function cleanup()
		if not alive then return end
		alive = false
		killAuraEnabled = false
		iceAuraEnabled = false
		treeAuraEnabled = false
		autoPlantEnabled = false
		closePopupGui()
		destroyRingGroup("kill")
		destroyRingGroup("tree")
		if combatConn then
			pcall(function() combatConn:Disconnect() end)
			combatConn = nil
		end
		EV.Tabs.MainGame = nil
		EV.ActiveFeatures.MainGame = nil
	end

	local apiObj = SignalAPI or Env.EV_SignalAPI or EV.SignalAPI
	if type(apiObj) == "table" and type(apiObj.OnScriptDisabled) == "function" then
		apiObj.OnScriptDisabled(cleanup)
	elseif type(EV.OnScriptDisabled) == "function" then
		EV.OnScriptDisabled(cleanup)
	end

	local featureApi = {
		Tab = Tab,
		SetTreeList = function(newTrees)
			if type(newTrees) == "table" then
				treeList = {}
				for _, v in ipairs(newTrees) do
					table.insert(treeList, tostring(v))
				end
			end
		end,
		SetSaplingList = function(newSaplings)
			if type(newSaplings) == "table" then
				saplingList = {}
				for _, v in ipairs(newSaplings) do
					table.insert(saplingList, tostring(v))
				end
			end
		end,
		SetCampfireCoords = function(x, y, z)
			if tonumber(x) and tonumber(y) and tonumber(z) then
				campfireCoords = { X = tonumber(x), Y = tonumber(y), Z = tonumber(z) }
			end
		end,
		Unload = cleanup,
	}

	EV.ActiveFeatures.MainGame = featureApi
	return featureApi
end

return {
	Init = Init,
	Build = Init,
}
