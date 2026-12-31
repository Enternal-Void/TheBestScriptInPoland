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

local KILL_AURA_WEAPONS = {
	"Old Axe",
	"Good Axe",
	"Strong Axe",
	"Chain Saw",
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
	"Chain Saw",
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
		meleeWarningTitle = "Kill-Aura",
		meleeWarningDesc = "Upewnij się, że masz narzędzie do walki wręcz oraz trzymasz je w ręce.",
		noWeaponTitle = "Kill-Aura",
		noWeaponDesc = "Brak dozwolonej broni do walki wręcz w ekwipunku.",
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
		meleeWarningTitle = "Kill-Aura",
		meleeWarningDesc = "Make sure you have a melee weapon and are holding it in your hand.",
		noWeaponTitle = "Kill-Aura",
		noWeaponDesc = "No allowed melee weapon found in your inventory.",
	},
	es = {
		tabTitle = "Juego principal",
		sectionTitle = "Combate y Auras",
		killAuraToggle = "Kill-Aura",
		npcListButton = "Lista de NPC",
		searchPlaceholder = "Buscar...",
		selectAll = "Seleccionar todo",
		clearAll = "Limpiar",
		rangeSlider = "Rango de Kill-Aura / Aura de hielo (1 - 100)",
		iceAuraToggle = "Aura de hielo",
		visualEffectToggle = "Efecto visual Kill-Aura",
		circleColorButton = "Lista de colores del círculo",
		meleeWarningTitle = "Kill-Aura",
		meleeWarningDesc = "Asegúrate de tener un arma cuerpo a cuerpo y sostenerla en la mano.",
		noWeaponTitle = "Kill-Aura",
		noWeaponDesc = "No hay ningún arma cuerpo a cuerpo permitida en el inventario.",
	},
	de = {
		tabTitle = "Hauptspiel",
		sectionTitle = "Kampf & Auren",
		killAuraToggle = "Kill-Aura",
		npcListButton = "NPC-Liste",
		searchPlaceholder = "Suchen...",
		selectAll = "Alle wählen",
		clearAll = "Leeren",
		rangeSlider = "Kill-Aura / Eis-Aura Reichweite (1 - 100)",
		iceAuraToggle = "Eis-Aura",
		visualEffectToggle = "Visueller Effekt Kill-Aura",
		circleColorButton = "Kreisfarben-Liste",
		meleeWarningTitle = "Kill-Aura",
		meleeWarningDesc = "Stelle sicher, dass du eine Nahkampfwaffe hast und sie in der Hand hältst.",
		noWeaponTitle = "Kill-Aura",
		noWeaponDesc = "Keine erlaubte Nahkampfwaffe im Inventar gefunden.",
	},
	fr = {
		tabTitle = "Jeu principal",
		sectionTitle = "Combat et Auras",
		killAuraToggle = "Kill-Aura",
		npcListButton = "Liste des PNJ",
		searchPlaceholder = "Rechercher...",
		selectAll = "Tout cocher",
		clearAll = "Effacer",
		rangeSlider = "Portée Kill-Aura / Aura de glace (1 - 100)",
		iceAuraToggle = "Aura de glace",
		visualEffectToggle = "Effet visuel Kill-Aura",
		circleColorButton = "Liste des couleurs du cercle",
		meleeWarningTitle = "Kill-Aura",
		meleeWarningDesc = "Assurez-vous d'avoir une arme de mêlée et de la tenir en main.",
		noWeaponTitle = "Kill-Aura",
		noWeaponDesc = "Aucune arme de mêlée autorisée trouvée dans l'inventaire.",
	},
	pt = {
		tabTitle = "Jogo principal",
		sectionTitle = "Combate e Auras",
		killAuraToggle = "Kill-Aura",
		npcListButton = "Lista de NPCs",
		searchPlaceholder = "Buscar...",
		selectAll = "Marcar tudo",
		clearAll = "Limpar",
		rangeSlider = "Alcance Kill-Aura / Aura de gelo (1 - 100)",
		iceAuraToggle = "Aura de gelo",
		visualEffectToggle = "Efeito visual Kill-Aura",
		circleColorButton = "Lista de cores do círculo",
		meleeWarningTitle = "Kill-Aura",
		meleeWarningDesc = "Certifique-se de ter uma arma corpo a corpo e segurá-la na mão.",
		noWeaponTitle = "Kill-Aura",
		noWeaponDesc = "Nenhuma arma corpo a corpo permitida encontrada no inventário.",
	},
	ru = {
		tabTitle = "Основная игра",
		sectionTitle = "Бой и Ауры",
		killAuraToggle = "Kill-Aura",
		npcListButton = "Список NPC",
		searchPlaceholder = "Поиск...",
		selectAll = "Выбрать все",
		clearAll = "Сбросить",
		rangeSlider = "Дистанция Kill-Aura / Аура льда (1 - 100)",
		iceAuraToggle = "Аура льда",
		visualEffectToggle = "Визуальный эффект Kill-Aura",
		circleColorButton = "Список цветов круга",
		meleeWarningTitle = "Kill-Aura",
		meleeWarningDesc = "Убедитесь, что у вас есть оружие ближнего боя и вы держите его в руке.",
		noWeaponTitle = "Kill-Aura",
		noWeaponDesc = "В инвентаре нет разрешённого оружия ближнего боя.",
	},
	it = {
		tabTitle = "Gioco principale",
		sectionTitle = "Combattimento e Aure",
		killAuraToggle = "Kill-Aura",
		npcListButton = "Lista NPC",
		searchPlaceholder = "Cerca...",
		selectAll = "Seleziona tutto",
		clearAll = "Pulisci",
		rangeSlider = "Raggio Kill-Aura / Aura ghiaccio (1 - 100)",
		iceAuraToggle = "Aura ghiaccio",
		visualEffectToggle = "Effetto visivo Kill-Aura",
		circleColorButton = "Lista colori cerchio",
		meleeWarningTitle = "Kill-Aura",
		meleeWarningDesc = "Assicurati di avere un'arma da mischia e di tenerla in mano.",
		noWeaponTitle = "Kill-Aura",
		noWeaponDesc = "Nessuna arma da mischia consentita trovata nell'inventario.",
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
	for _, container in ipairs(getInventoryContainers()) do
		local direct = container:FindFirstChild(weaponName)
		if direct then
			return direct
		end
		for _, desc in ipairs(container:GetDescendants()) do
			if desc.Name == weaponName then
				return desc
			end
		end
	end
	return nil
end

local function getHeldWeaponName(allowedSet)
	local char = LocalPlayer and LocalPlayer.Character
	if not char then return nil end
	for _, child in ipairs(char:GetChildren()) do
		if (child:IsA("Tool") or child:IsA("Model") or child:IsA("Folder")) and allowedSet[child.Name] then
			return child.Name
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

local function sendNpcDamagePackets(targetInst, weaponInst, weaponName, hitCounter)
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

	local reqSound = remotes:FindFirstChild("RequestReplicateSound")
	if reqSound and typeof(reqSound.FireServer) == "function" then
		pcall(function()
			reqSound:FireServer("FireAllClients", "WeaponHit", {
				Instance = head,
				Volume = 0.4,
				FallbackPosition = vector.create(targetPos.X, targetPos.Y, targetPos.Z),
			})
		end)
	end

	local toolDamage = remotes:FindFirstChild("ToolDamageObject")
	if toolDamage and typeof(toolDamage.InvokeServer) == "function" then
		pcall(function()
			toolDamage:InvokeServer(targetInst, weaponInst, hitId, targetCf, false)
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

local function Init(Window, WindUI, SignalAPI)
	if type(Window) ~= "table" then return nil end

	local alive = true
	local killAuraEnabled = false
	local iceAuraEnabled = false
	local visualEffectEnabled = false
	local sliderValue = 35
	local selectedCircleColor = CIRCLE_COLOR_OPTIONS[1].Color
	local selectedCircleColorName = CIRCLE_COLOR_OPTIONS[1].Name
	local hitCounter = 1

	local langCode = detectLang(Window, WindUI)
	local txt = I18N[langCode] or I18N.pl

	local npcList = {}
	for _, name in ipairs(DEFAULT_NPC_LIST) do
		table.insert(npcList, name)
	end
	local selectedNpcs = {}

	local activePopupGui = nil
	local outsideClickConn = nil
	local combatConn = nil
	local ringConn = nil
	local ringFolder = nil
	local ringSegments = {}
	local lastCombatTick = 0

	local function getEffectiveRange()
		return (math.clamp(sliderValue, 1, 100) / 100) * 90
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

	local function getMarkedNpcSet()
		local set = {}
		for _, name in ipairs(npcList) do
			if selectedNpcs[name] then
				set[name:lower()] = true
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

	local function destroyVisualRing()
		if ringConn then
			pcall(function() ringConn:Disconnect() end)
			ringConn = nil
		end
		table.clear(ringSegments)
		if ringFolder and ringFolder.Parent then
			pcall(function() ringFolder:Destroy() end)
		end
		ringFolder = nil
	end

	local function applyRingStyleAndPosition()
		if not visualEffectEnabled or not alive then return end
		if not ringFolder or #ringSegments == 0 then return end
		local _, root = getCharacterAndRoot()
		if not root then return end

		local count = #ringSegments
		local r = math.max(0.5, getEffectiveRange())
		local yPos = root.Position.Y - 2.65
		local centerX = root.Position.X
		local centerZ = root.Position.Z

		local arcLen = (2 * math.pi * r) / count
		local segLen = math.clamp(arcLen * 1.12, 0.25, 18)
		local segThick = math.clamp(r * 0.012, 0.14, 0.55)

		for idx, seg in ipairs(ringSegments) do
			if seg and seg.Parent then
				local theta = ((idx - 1) / count) * (2 * math.pi)
				local px = centerX + math.cos(theta) * r
				local pz = centerZ + math.sin(theta) * r
				local tangentAngle = -theta
				seg.Size = Vector3.new(segThick, segThick, segLen)
				seg.Color = selectedCircleColor
				seg.CFrame = CFrame.new(px, yPos, pz) * CFrame.Angles(0, tangentAngle, 0)
			end
		end
	end

	local function setVisualEffectEnabled(enabled)
		visualEffectEnabled = enabled == true
		if not visualEffectEnabled then
			destroyVisualRing()
			return
		end

		destroyVisualRing()
		local folder = Instance.new("Folder")
		folder.Name = "EV_KillAuraVisualRing"
		folder.Parent = workspace
		ringFolder = folder

		local segmentCount = 72
		for i = 1, segmentCount do
			local seg = Instance.new("Part")
			seg.Name = "RingSeg_" .. tostring(i)
			seg.Material = Enum.Material.Neon
			seg.Color = selectedCircleColor
			seg.Transparency = 0.08
			seg.Anchored = true
			seg.CanCollide = false
			seg.CanTouch = false
			seg.CanQuery = false
			seg.CastShadow = false
			seg.TopSurface = Enum.SurfaceType.Smooth
			seg.BottomSurface = Enum.SurfaceType.Smooth
			seg.Parent = folder
			table.insert(ringSegments, seg)
		end

		applyRingStyleAndPosition()

		ringConn = RunService.RenderStepped:Connect(function()
			if not alive or not visualEffectEnabled then return end
			applyRingStyleAndPosition()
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

		local boxW, boxH = 250, 350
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

		local isNpcMode = (mode == "npc")
		local scrollTop = isNpcMode and 72 or 44
		local scrollH = isNpcMode and -78 or -52

		local btnAll, btnClear
		if isNpcMode then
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

			if isNpcMode then
				for _, npcName in ipairs(npcList) do
					if q == "" or tostring(npcName):lower():find(q, 1, true) then
						local isChecked = selectedNpcs[npcName] == true
						local row = Instance.new("TextButton")
						row.Size = UDim2.new(1, 0, 0, 28)
						row.BackgroundColor3 = isChecked and Color3.fromRGB(140, 32, 46) or Color3.fromRGB(32, 35, 42)
						row.BackgroundTransparency = isChecked and 0.15 or 0.35
						row.BorderSizePixel = 0
						row.Font = isChecked and Enum.Font.GothamBold or Enum.Font.Gotham
						row.TextSize = 13
						row.TextXAlignment = Enum.TextXAlignment.Left
						row.TextColor3 = Color3.fromRGB(248, 248, 250)
						row.Text = (isChecked and "  ✓  " or "     ") .. tostring(npcName)
						row.Parent = scroll
						Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6)

						row.MouseButton1Click:Connect(function()
							selectedNpcs[npcName] = not selectedNpcs[npcName]
							rebuild()
						end)
					end
				end
			else
				for _, opt in ipairs(CIRCLE_COLOR_OPTIONS) do
					if q == "" or opt.Name:lower():find(q, 1, true) then
						local isCurrent = (selectedCircleColorName == opt.Name)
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
							selectedCircleColor = opt.Color
							selectedCircleColorName = opt.Name
							applyRingStyleAndPosition()
							rebuild()
						end)
					end
				end
			end
		end

		if btnAll then
			btnAll.MouseButton1Click:Connect(function()
				for _, npcName in ipairs(npcList) do
					selectedNpcs[npcName] = true
				end
				rebuild()
			end)
		end

		if btnClear then
			btnClear.MouseButton1Click:Connect(function()
				table.clear(selectedNpcs)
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

		local markedLowerSet = getMarkedNpcSet()
		local hasAnyMarked = false
		for _, isSel in pairs(selectedNpcs) do
			if isSel then
				hasAnyMarked = true
				break
			end
		end
		if not hasAnyMarked then return end

		local maxRange = getEffectiveRange()
		local targets = collectSelectedNpcsInRange(root.Position, maxRange, markedLowerSet)
		if #targets == 0 then return end

		local weaponName, weaponInst = resolveKillAuraWeapon()
		if not weaponName or not weaponInst then return end

		for _, targetNpc in ipairs(targets) do
			if not alive or not killAuraEnabled then break end
			hitCounter += 1
			sendNpcDamagePackets(targetNpc, weaponInst, weaponName, hitCounter)
		end
	end

	local function runIceAuraStep()
		local _, root = getCharacterAndRoot()
		if not root then return end

		local weaponName, weaponInst = resolveIceAuraWeapon()
		if not weaponName or not weaponInst then return end

		local maxRange = getEffectiveRange()
		local iceTargets = collectIceTargetsInRange(root.Position, maxRange)
		if #iceTargets == 0 then return end

		for _, iceObj in ipairs(iceTargets) do
			if not alive or not iceAuraEnabled then break end
			hitCounter += 1
			sendIceBreakPackets(iceObj, weaponInst, hitCounter)
		end
	end

	local function ensureCombatLoop()
		if not killAuraEnabled and not iceAuraEnabled then
			if combatConn then
				pcall(function() combatConn:Disconnect() end)
				combatConn = nil
			end
			return
		end

		if combatConn then return end
		combatConn = RunService.Heartbeat:Connect(function(dt)
			if not alive then return end
			if not killAuraEnabled and not iceAuraEnabled then return end

			lastCombatTick += dt
			if lastCombatTick >= 0.09 then
				lastCombatTick = 0
				if killAuraEnabled then
					runKillAuraStep()
				end
				if iceAuraEnabled then
					runIceAuraStep()
				end
			end
		end)
	end

	local Tab = resolveTab(Window, txt.tabTitle)
	if not Tab then return nil end

	EV.Tabs.MainGame = Tab

	local secMain = safeUiCall(Tab, "Section", {
		Title = txt.sectionTitle,
		Icon = "swords",
		Opened = true,
	}) or Tab

	-- 1. Toggle Kill-Aura
	safeUiCall(secMain, "Toggle", {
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

	-- Rozwijana lista NPC pod Kill-Aura
	safeUiCall(secMain, "Button", {
		Title = txt.npcListButton,
		Icon = "list",
		Callback = function()
			if not alive then return end
			local anchor = findButtonByTitle(txt.npcListButton)
			openPopupList(anchor, "npc")
		end,
	})

	-- Suwak zasięgu Kill-Aura / Aura lodu (wyłącznie suwak 1 - 100; 100 = 90)
	addRangeSliderOnly(secMain, {
		Title = txt.rangeSlider,
		Icon = "ruler",
		Min = 1,
		Max = 100,
		Default = sliderValue,
		Callback = function(val)
			if not alive then return end
			local num = type(val) == "table" and tonumber(val[1]) or tonumber(val)
			if num then
				sliderValue = math.clamp(math.floor(num + 0.5), 1, 100)
				applyRingStyleAndPosition()
			end
		end,
	})

	-- 2. Toggle Aura lodu
	safeUiCall(secMain, "Toggle", {
		Title = txt.iceAuraToggle,
		Icon = "snowflake",
		Value = false,
		Callback = function(state)
			if not alive then return end
			iceAuraEnabled = state == true
			ensureCombatLoop()
		end,
	})

	-- 3. Toggle Wizualny efekt Kill-Aura
	safeUiCall(secMain, "Toggle", {
		Title = txt.visualEffectToggle,
		Icon = "circle-dot",
		Value = false,
		Callback = function(state)
			if not alive then return end
			setVisualEffectEnabled(state == true)
		end,
	})

	-- Lista zmiany kolorów okręgu Kill-Aura
	safeUiCall(secMain, "Button", {
		Title = txt.circleColorButton,
		Icon = "palette",
		Callback = function()
			if not alive then return end
			local anchor = findButtonByTitle(txt.circleColorButton)
			openPopupList(anchor, "color")
		end,
	})

	local function cleanup()
		if not alive then return end
		alive = false
		killAuraEnabled = false
		iceAuraEnabled = false
		closePopupGui()
		destroyVisualRing()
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
		SetRange = function(newSliderVal)
			local n = tonumber(newSliderVal)
			if n then
				sliderValue = math.clamp(math.floor(n + 0.5), 1, 100)
				applyRingStyleAndPosition()
			end
		end,
		SetCircleColor = function(color3, colorName)
			if typeof(color3) == "Color3" then
				selectedCircleColor = color3
				selectedCircleColorName = tostring(colorName or "Custom")
				applyRingStyleAndPosition()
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
