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

local HITBOX_COLOR_OPTIONS = {
	{ Name = "Bez koloru", Color = nil },
	{ Name = "Red", Color = Color3.fromRGB(235, 45, 65) },
	{ Name = "Yellow", Color = Color3.fromRGB(250, 232, 45) },
	{ Name = "Green", Color = Color3.fromRGB(38, 175, 82) },
	{ Name = "Cyan", Color = Color3.fromRGB(45, 215, 235) },
	{ Name = "Blue", Color = Color3.fromRGB(55, 125, 245) },
	{ Name = "Purple", Color = Color3.fromRGB(165, 75, 245) },
	{ Name = "Orange", Color = Color3.fromRGB(245, 135, 40) },
	{ Name = "White", Color = Color3.fromRGB(245, 248, 252) },
}

local CHEST_NAMES_SET = {
	["Item Chest1"] = true,
	["Item Chest2"] = true,
	["Item Chest3"] = true,
	["Item Chest4"] = true,
	["Item Chest5"] = true,
	["Item Chest6"] = true,
	["Item Chest7"] = true,
	["Diamond Chest"] = true,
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

local AXE_ONLY_WEAPONS = {
	"Old Axe",
	"Good Axe",
	"Strong Axe",
}

local KILL_RING_SEGMENTS = 72
local FOOTER_NOTE_TEXT = "planujemy wciaz dodawac nowe funkcje nie wiemy jeszcze jakie ale napewno bedziemy sie starac nad nowymi dziekujemy za korzysranie scritpu :)"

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
		hitboxSectionTitle = "Hitbox NPC i Skrzynie",
		hitboxExpandToggle = "Powiększanie hitboxa NPC",
		hitboxScaleSlider = "Wielkość hitboxa NPC (2x - 25x)",
		hitboxColorButton = "Kolor hitboxa / Bez koloru",
		hitboxNpcListButton = "Lista NPC do hitboxa",
		instantOpenToggle = "Natychmiastowe otwieranie (E)",
		footerNote = FOOTER_NOTE_TEXT,
		meleeWarningTitle = "Kill-Aura",
		meleeWarningDesc = "Upewnij się, że masz narzędzie do walki wręcz oraz trzymasz je w ręce.",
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
		hitboxSectionTitle = "NPC Hitbox & Chests",
		hitboxExpandToggle = "Expand NPC Hitbox",
		hitboxScaleSlider = "NPC Hitbox Size (2x - 25x)",
		hitboxColorButton = "Hitbox Color / No Color",
		hitboxNpcListButton = "Hitbox NPC List",
		instantOpenToggle = "Instant Open (E)",
		footerNote = FOOTER_NOTE_TEXT,
		meleeWarningTitle = "Kill-Aura",
		meleeWarningDesc = "Make sure you have a melee weapon and are holding it in your hand.",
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

local function addRangeSlider(sec, opts)
	if type(sec) ~= "table" then return nil end
	local sliderOpts = {
		Title = opts.Title,
		Icon = opts.Icon,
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
			if sl then
				return sl
			end
		end
	end

	return nil
end

local function addParagraphOrLabel(parent, titleText, descText)
	if type(parent) ~= "table" then return nil end
	for _, methodName in ipairs({ "Paragraph", "AddParagraph", "Label", "AddLabel" }) do
		if typeof(parent[methodName]) == "function" then
			local item = safeUiCall(parent, methodName, {
				Title = titleText,
				Content = descText,
				Desc = descText,
			})
			if item then
				return item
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
		task.spawn(function()
			pcall(function()
				toolDamage:InvokeServer(targetInst, weaponInst, hitId, targetCf, isTopChop == true)
			end)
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
		task.spawn(function()
			pcall(function()
				toolDamage:InvokeServer(iceInst, weaponInst, hitId, iceCf, false)
			end)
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

local function isPlayerCharacterModel(model)
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr.Character == model then
			return true
		end
	end
	return false
end

local function collectAllNpcModels(selectedNpcSet)
	local result = {}
	local seen = {}
	local char = LocalPlayer and LocalPlayer.Character

	for _, desc in ipairs(workspace:GetDescendants()) do
		if desc:IsA("Humanoid") then
			local model = desc.Parent
			if model and model:IsA("Model") and model ~= char and not seen[model] then
				if not isPlayerCharacterModel(model) and selectedNpcSet[model.Name:lower()] then
					local pos = getModelOrPartPosition(model)
					if pos then
						seen[model] = true
						table.insert(result, { model = model, humanoid = desc, pos = pos })
					end
				end
			end
		end
	end

	return result
end

local function findNearestChestInWorkspace(rootPos, maxDist)
	local itemsFolder = workspace:FindFirstChild("Items")
	if not itemsFolder then return nil end

	local bestInst = nil
	local bestDist = maxDist or 35

	for _, child in ipairs(itemsFolder:GetChildren()) do
		if CHEST_NAMES_SET[child.Name] then
			local pos = getModelOrPartPosition(child)
			if pos then
				local d = (pos - rootPos).Magnitude
				if d <= bestDist then
					bestDist = d
					bestInst = child
				end
			end
		end
	end

	return bestInst
end

local function triggerInstantChestOpen()
	local _, root = getCharacterAndRoot()
	if not root then return end

	local chest = findNearestChestInWorkspace(root.Position, 35)
	if not chest then return end

	local remotes = getRemoteEventsFolder()
	local openRemote = remotes and remotes:FindFirstChild("RequestOpenItemChest")
	if openRemote and typeof(openRemote.FireServer) == "function" then
		pcall(function()
			openRemote:FireServer(chest)
		end)
	end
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

	-- Stan uśpienia NPC dla Kill-Aura (wybudza dopiero po wejściu w okrąg)
	local sleepingNpcs = {}
	local awakeNpcs = {}

	-- Powiększanie hitboxa NPC (2x - 25x + kolor lub brak koloru)
	local hitboxExpandEnabled = false
	local hitboxScaleValue = 6
	local selectedHitboxColor = nil
	local selectedHitboxColorName = "Bez koloru"
	local modifiedHitboxParts = {}

	-- Natychmiastowe otwieranie skrzyń (Item Chest1..7 oraz Diamond Chest) na klawisz E
	local instantOpenEnabled = false

	local hitCounter = 1

	local langCode = detectLang(Window, WindUI)
	local txt = I18N[langCode] or I18N.pl

	local npcList = {}
	for _, name in ipairs(DEFAULT_NPC_LIST) do
		table.insert(npcList, name)
	end
	local selectedNpcs = {}
	local selectedHitboxNpcs = {}
	for _, name in ipairs(npcList) do
		selectedNpcs[name] = true
		selectedHitboxNpcs[name] = true
	end

	local activePopupGui = nil
	local outsideClickConn = nil
	local combatConn = nil
	local inputConn = nil

	local killRingConn = nil
	local killRingFolder = nil
	local killRingSegments = {}

	local lastCombatTick = 0
	local lastHitboxTick = 0

	local function getKillEffectiveRange()
		return (math.clamp(killSliderValue, 1, 100) / 100) * 90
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

	local function restoreAllHitboxes()
		for part, orig in pairs(modifiedHitboxParts) do
			pcall(function()
				if part and part.Parent then
					part.Size = orig.Size
					part.Transparency = orig.Transparency
					part.CanCollide = orig.CanCollide
					if orig.HadColor then
						part.Color = orig.Color
					end
					if orig.HadMaterial then
						part.Material = orig.Material
					end
				end
			end)
			modifiedHitboxParts[part] = nil
		end
	end

	local function getHitboxCandidatePart(model)
		if not model then return nil end
		return model:FindFirstChild("HumanoidRootPart")
			or model:FindFirstChild("Torso")
			or model:FindFirstChild("UpperRoot")
			or model.PrimaryPart
			or model:FindFirstChildWhichIsA("BasePart", true)
	end

	local function updateNpcHitboxes()
		if not hitboxExpandEnabled or not alive then
			restoreAllHitboxes()
			return
		end

		local scale = math.clamp(tonumber(hitboxScaleValue) or 6, 2, 25)
		local targetNpcSet = buildMarkedLowerSet(npcList, selectedHitboxNpcs)
		local allNpcs = collectAllNpcModels(targetNpcSet)
		local activeSet = {}

		for _, entry in ipairs(allNpcs) do
			if entry.humanoid and entry.humanoid.Health > 0 then
				local part = getHitboxCandidatePart(entry.model)
				if part and part:IsA("BasePart") then
					activeSet[part] = true
					if not modifiedHitboxParts[part] then
						modifiedHitboxParts[part] = {
							Size = part.Size,
							Transparency = part.Transparency,
							CanCollide = part.CanCollide,
							Color = part.Color,
							HadColor = true,
							Material = part.Material,
							HadMaterial = true,
						}
					end

					local baseSize = modifiedHitboxParts[part].Size
					part.Size = baseSize * scale
					part.CanCollide = false

					if selectedHitboxColor ~= nil then
						part.Color = selectedHitboxColor
						part.Material = Enum.Material.Neon
						part.Transparency = 0.65
					else
						part.Material = modifiedHitboxParts[part].Material
						part.Color = modifiedHitboxParts[part].Color
						part.Transparency = 1
					end
				end
			end
		end

		for part, _ in pairs(modifiedHitboxParts) do
			if not activeSet[part] then
				pcall(function()
					if part and part.Parent then
						local orig = modifiedHitboxParts[part]
						part.Size = orig.Size
						part.Transparency = orig.Transparency
						part.CanCollide = orig.CanCollide
						part.Color = orig.Color
						part.Material = orig.Material
					end
				end)
				modifiedHitboxParts[part] = nil
			end
		end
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

	local function destroyKillRing()
		if killRingConn then
			pcall(function() killRingConn:Disconnect() end)
			killRingConn = nil
		end
		table.clear(killRingSegments)
		if killRingFolder and killRingFolder.Parent then
			pcall(function() killRingFolder:Destroy() end)
		end
		killRingFolder = nil
	end

	local function applyKillRingStyleAndPosition()
		if not killVisualEffectEnabled or not alive or not killRingFolder or #killRingSegments == 0 then return end
		local _, root = getCharacterAndRoot()
		if not root then return end

		local count = #killRingSegments
		local r = math.max(0.5, getKillEffectiveRange())
		local yPos = root.Position.Y - 2.65
		local centerX = root.Position.X
		local centerZ = root.Position.Z

		local arcLen = (2 * math.pi * r) / count
		local segLen = math.clamp(arcLen * 1.12, 0.25, 18)
		local segThick = math.clamp(r * 0.012, 0.14, 0.55)

		for idx, seg in ipairs(killRingSegments) do
			if seg and seg.Parent then
				local theta = ((idx - 1) / count) * (2 * math.pi)
				local px = centerX + math.cos(theta) * r
				local pz = centerZ + math.sin(theta) * r
				seg.Size = Vector3.new(segThick, segThick, segLen)
				seg.Color = selectedKillCircleColor
				seg.CFrame = CFrame.new(px, yPos, pz) * CFrame.Angles(0, -theta, 0)
			end
		end
	end

	local function setKillRingEnabled(enabled)
		killVisualEffectEnabled = enabled == true
		if not killVisualEffectEnabled then
			destroyKillRing()
			return
		end

		destroyKillRing()
		local folder = Instance.new("Folder")
		folder.Name = "EV_KillAuraVisualRing"
		folder.Parent = workspace

		for i = 1, KILL_RING_SEGMENTS do
			local seg = Instance.new("Part")
			seg.Name = "RingSeg_" .. tostring(i)
			seg.Material = Enum.Material.Neon
			seg.Color = selectedKillCircleColor
			seg.Transparency = 0.08
			seg.Anchored = true
			seg.CanCollide = false
			seg.CanTouch = false
			seg.CanQuery = false
			seg.CastShadow = false
			seg.TopSurface = Enum.SurfaceType.Smooth
			seg.BottomSurface = Enum.SurfaceType.Smooth
			seg.Parent = folder
			table.insert(killRingSegments, seg)
		end

		killRingFolder = folder
		applyKillRingStyleAndPosition()
		killRingConn = RunService.RenderStepped:Connect(function()
			if not alive or not killVisualEffectEnabled then return end
			applyKillRingStyleAndPosition()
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

		local isMultiCheck = (mode == "npc" or mode == "hitbox_npc")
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
		scroll.BorderSizePixel = 0
		scroll.ScrollBarThickness = 4
		scroll.CanvasSize = UDim2.fromOffset(0, 0)
		scroll.Parent = box

		local layout = Instance.new("UIListLayout")
		layout.Padding = UDim.new(0, 4)
		layout.SortOrder = Enum.SortOrder.LayoutOrder
		layout.Parent = scroll

		layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
			scroll.CanvasSize = UDim2.fromOffset(0, layout.AbsoluteContentSize.Y + 8)
		end)

		local function rebuildRows()
			for _, child in ipairs(scroll:GetChildren()) do
				if child:IsA("GuiObject") then
					child:Destroy()
				end
			end

			local query = trimStr(searchBox.Text):lower()

			if mode == "npc" or mode == "hitbox_npc" then
				local srcMap = (mode == "npc") and selectedNpcs or selectedHitboxNpcs
				for idx, itemName in ipairs(npcList) do
					if query == "" or tostring(itemName):lower():find(query, 1, true) then
						local row = Instance.new("TextButton")
						row.LayoutOrder = idx
						row.Size = UDim2.new(1, -6, 0, 28)
						row.BackgroundColor3 = srcMap[itemName] and Color3.fromRGB(45, 92, 62) or Color3.fromRGB(30, 33, 40)
						row.BorderSizePixel = 0
						row.Font = Enum.Font.Gotham
						row.TextSize = 12
						row.TextXAlignment = Enum.TextXAlignment.Left
						row.TextColor3 = Color3.fromRGB(245, 245, 248)
						row.Text = (srcMap[itemName] and "  [✓] " or "  [ ] ") .. tostring(itemName)
						row.Parent = scroll
						Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6)

						row.MouseButton1Click:Connect(function()
							srcMap[itemName] = not srcMap[itemName]
							row.BackgroundColor3 = srcMap[itemName] and Color3.fromRGB(45, 92, 62) or Color3.fromRGB(30, 33, 40)
							row.Text = (srcMap[itemName] and "  [✓] " or "  [ ] ") .. tostring(itemName)
							if mode == "hitbox_npc" and hitboxExpandEnabled then
								updateNpcHitboxes()
							end
						end)
					end
				end
			elseif mode == "kill_color" then
				for idx, cOpt in ipairs(CIRCLE_COLOR_OPTIONS) do
					if query == "" or cOpt.Name:lower():find(query, 1, true) then
						local isSelected = selectedKillCircleColorName == cOpt.Name
						local row = Instance.new("TextButton")
						row.LayoutOrder = idx
						row.Size = UDim2.new(1, -6, 0, 30)
						row.BackgroundColor3 = isSelected and Color3.fromRGB(48, 54, 68) or Color3.fromRGB(30, 33, 40)
						row.BorderSizePixel = 0
						row.Font = Enum.Font.GothamMedium
						row.TextSize = 12
						row.TextXAlignment = Enum.TextXAlignment.Left
						row.TextColor3 = Color3.fromRGB(245, 245, 248)
						row.Text = (isSelected and "  ● " or "  ○ ") .. cOpt.Name
						row.Parent = scroll
						Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6)

						local swatch = Instance.new("Frame")
						swatch.Size = UDim2.fromOffset(18, 18)
						swatch.Position = UDim2.new(1, -26, 0.5, -9)
						swatch.BackgroundColor3 = cOpt.Color
						swatch.BorderSizePixel = 0
						swatch.Parent = row
						Instance.new("UICorner", swatch).CornerRadius = UDim.new(1, 0)

						row.MouseButton1Click:Connect(function()
							selectedKillCircleColor = cOpt.Color
							selectedKillCircleColorName = cOpt.Name
							if killVisualEffectEnabled then
								applyKillRingStyleAndPosition()
							end
							closePopupGui()
						end)
					end
				end
			elseif mode == "hitbox_color" then
				for idx, cOpt in ipairs(HITBOX_COLOR_OPTIONS) do
					if query == "" or cOpt.Name:lower():find(query, 1, true) then
						local isSelected = selectedHitboxColorName == cOpt.Name
						local row = Instance.new("TextButton")
						row.LayoutOrder = idx
						row.Size = UDim2.new(1, -6, 0, 30)
						row.BackgroundColor3 = isSelected and Color3.fromRGB(48, 54, 68) or Color3.fromRGB(30, 33, 40)
						row.BorderSizePixel = 0
						row.Font = Enum.Font.GothamMedium
						row.TextSize = 12
						row.TextXAlignment = Enum.TextXAlignment.Left
						row.TextColor3 = Color3.fromRGB(245, 245, 248)
						row.Text = (isSelected and "  ● " or "  ○ ") .. cOpt.Name
						row.Parent = scroll
						Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6)

						if cOpt.Color then
							local swatch = Instance.new("Frame")
							swatch.Size = UDim2.fromOffset(18, 18)
							swatch.Position = UDim2.new(1, -26, 0.5, -9)
							swatch.BackgroundColor3 = cOpt.Color
							swatch.BorderSizePixel = 0
							swatch.Parent = row
							Instance.new("UICorner", swatch).CornerRadius = UDim.new(1, 0)
						end

						row.MouseButton1Click:Connect(function()
							selectedHitboxColor = cOpt.Color
							selectedHitboxColorName = cOpt.Name
							if hitboxExpandEnabled then
								updateNpcHitboxes()
							end
							closePopupGui()
						end)
					end
				end
			end
		end

		if btnAll then
			btnAll.MouseButton1Click:Connect(function()
				local targetMap = (mode == "npc") and selectedNpcs or selectedHitboxNpcs
				for _, n in ipairs(npcList) do
					targetMap[n] = true
				end
				rebuildRows()
				if mode == "hitbox_npc" and hitboxExpandEnabled then
					updateNpcHitboxes()
				end
			end)
		end

		if btnClear then
			btnClear.MouseButton1Click:Connect(function()
				local targetMap = (mode == "npc") and selectedNpcs or selectedHitboxNpcs
				for _, n in ipairs(npcList) do
					targetMap[n] = false
				end
				rebuildRows()
				if mode == "hitbox_npc" and hitboxExpandEnabled then
					updateNpcHitboxes()
				end
			end)
		end

		searchBox:GetPropertyChangedSignal("Text"):Connect(rebuildRows)
		rebuildRows()

		outsideClickConn = UserInputService.InputBegan:Connect(function(input, gp)
			if gp then return end
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				local pos = input.Position
				local insideBox = isPointInsideGui(box, pos)
				local insideAnchor = anchorBtn and anchorBtn:IsA("GuiObject") and isPointInsideGui(anchorBtn, pos)
				if not insideBox and not insideAnchor then
					closePopupGui()
				end
			end
		end)
	end

	local Tab = resolveTab(Window, txt.tabTitle)
	if not Tab then return nil end

	local combatSection = safeUiCall(Tab, "Section", {
		Title = txt.sectionTitle,
		Side = "Left",
		Opened = true,
	}) or Tab

	safeUiCall(combatSection, "Toggle", {
		Title = txt.killAuraToggle,
		Value = false,
		Callback = function(state)
			killAuraEnabled = state == true
			if not killAuraEnabled then
				table.clear(sleepingNpcs)
				table.clear(awakeNpcs)
			elseif not resolveKillAuraWeapon() then
				notifyUser(txt.meleeWarningTitle, txt.meleeWarningDesc)
			end
		end,
	})

	safeUiCall(combatSection, "Button", {
		Title = txt.npcListButton,
		Callback = function()
			local btn = findButtonByTitle(txt.npcListButton)
			openPopupList(btn, "npc")
		end,
	})

	addRangeSlider(combatSection, {
		Title = txt.rangeSlider,
		Min = 1,
		Max = 100,
		Step = 1,
		Default = killSliderValue,
		Callback = function(val)
			killSliderValue = tonumber(val) or killSliderValue
			if killVisualEffectEnabled then
				applyKillRingStyleAndPosition()
			end
		end,
	})

	safeUiCall(combatSection, "Toggle", {
		Title = txt.iceAuraToggle,
		Value = false,
		Callback = function(state)
			iceAuraEnabled = state == true
		end,
	})

	safeUiCall(combatSection, "Toggle", {
		Title = txt.visualEffectToggle,
		Value = false,
		Callback = function(state)
			setKillRingEnabled(state == true)
		end,
	})

	safeUiCall(combatSection, "Button", {
		Title = txt.circleColorButton,
		Callback = function()
			local btn = findButtonByTitle(txt.circleColorButton)
			openPopupList(btn, "kill_color")
		end,
	})

	local hitboxSection = safeUiCall(Tab, "Section", {
		Title = txt.hitboxSectionTitle,
		Side = "Right",
		Opened = true,
	}) or Tab

	safeUiCall(hitboxSection, "Toggle", {
		Title = txt.hitboxExpandToggle,
		Value = false,
		Callback = function(state)
			hitboxExpandEnabled = state == true
			if hitboxExpandEnabled then
				updateNpcHitboxes()
			else
				restoreAllHitboxes()
			end
		end,
	})

	addRangeSlider(hitboxSection, {
		Title = txt.hitboxScaleSlider,
		Min = 2,
		Max = 25,
		Step = 1,
		Default = hitboxScaleValue,
		Callback = function(val)
			hitboxScaleValue = math.clamp(tonumber(val) or hitboxScaleValue, 2, 25)
			if hitboxExpandEnabled then
				updateNpcHitboxes()
			end
		end,
	})

	safeUiCall(hitboxSection, "Button", {
		Title = txt.hitboxColorButton,
		Callback = function()
			local btn = findButtonByTitle(txt.hitboxColorButton)
			openPopupList(btn, "hitbox_color")
		end,
	})

	safeUiCall(hitboxSection, "Button", {
		Title = txt.hitboxNpcListButton,
		Callback = function()
			local btn = findButtonByTitle(txt.hitboxNpcListButton)
			openPopupList(btn, "hitbox_npc")
		end,
	})

	safeUiCall(hitboxSection, "Toggle", {
		Title = txt.instantOpenToggle,
		Value = false,
		Callback = function(state)
			instantOpenEnabled = state == true
		end,
	})

	addParagraphOrLabel(Tab, "Info", txt.footerNote)

	inputConn = UserInputService.InputBegan:Connect(function(input, gp)
		if not alive or gp then return end
		if instantOpenEnabled and input.KeyCode == Enum.KeyCode.E then
			triggerInstantChestOpen()
		end
	end)

	combatConn = RunService.Heartbeat:Connect(function()
		if not alive then return end
		local now = os.clock()
		local _, root = getCharacterAndRoot()
		if not root then return end

		if (now - lastCombatTick) >= 0.16 then
			lastCombatTick = now

			if killAuraEnabled then
				local wName, wInst = resolveKillAuraWeapon()
				if wName and wInst then
					local npcSet = buildMarkedLowerSet(npcList, selectedNpcs)
					local allTrackedNpcs = collectAllNpcModels(npcSet)
					local range = getKillEffectiveRange()
					local activeSeen = {}

					for _, entry in ipairs(allTrackedNpcs) do
						local model = entry.model
						if entry.humanoid and entry.humanoid.Health > 0 then
							activeSeen[model] = true
							local dist = (entry.pos - root.Position).Magnitude
							if dist <= range then
								-- NPC wszedł do okręgu: wybudzamy i zadajemy obrażenia
								sleepingNpcs[model] = nil
								awakeNpcs[model] = true
								hitCounter += 1
								sendDamagePacketsToTarget(model, wInst, hitCounter, nil, false)
							else
								-- NPC poza okręgiem: pozostaje uśpiony (skrypt nie reaguje)
								awakeNpcs[model] = nil
								sleepingNpcs[model] = true
							end
						end
					end

					for model, _ in pairs(awakeNpcs) do
						if not activeSeen[model] then
							awakeNpcs[model] = nil
						end
					end
					for model, _ in pairs(sleepingNpcs) do
						if not activeSeen[model] then
							sleepingNpcs[model] = nil
						end
					end
				end
			end

			if iceAuraEnabled then
				local wName, wInst = resolveIceAuraWeapon()
				if wName and wInst then
					local iceTargets = collectIceTargetsInRange(root.Position, getKillEffectiveRange())
					for _, iceObj in ipairs(iceTargets) do
						hitCounter += 1
						sendIceBreakPackets(iceObj, wInst, hitCounter)
					end
				end
			end
		end

		if hitboxExpandEnabled and (now - lastHitboxTick) >= 0.25 then
			lastHitboxTick = now
			updateNpcHitboxes()
		end
	end)

	local function cleanup()
		alive = false
		killAuraEnabled = false
		iceAuraEnabled = false
		hitboxExpandEnabled = false
		instantOpenEnabled = false
		table.clear(sleepingNpcs)
		table.clear(awakeNpcs)
		closePopupGui()
		destroyKillRing()
		restoreAllHitboxes()
		if inputConn then
			pcall(function() inputConn:Disconnect() end)
			inputConn = nil
		end
		if combatConn then
			pcall(function() combatConn:Disconnect() end)
			combatConn = nil
		end
	end

	EV.Tabs.MainGame = {
		Tab = Tab,
		Cleanup = cleanup,
		GetState = function()
			return {
				killAuraEnabled = killAuraEnabled,
				iceAuraEnabled = iceAuraEnabled,
				killSliderValue = killSliderValue,
				selectedKillCircleColorName = selectedKillCircleColorName,
				hitboxExpandEnabled = hitboxExpandEnabled,
				hitboxScaleValue = hitboxScaleValue,
				selectedHitboxColorName = selectedHitboxColorName,
				instantOpenEnabled = instantOpenEnabled,
			}
		end,
	}

	return Tab
end

return Init
