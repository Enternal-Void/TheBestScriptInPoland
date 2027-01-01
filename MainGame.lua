-- Zakładka: MainGame (Enternal-Void Hub)
-- Zawiera pełną logikę Tree-Aura opartą o tabelę hitów + Finish packet

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer

-- === KONFIGURACJA MAINGAME / TREE-AURA ===
local MainGameConfig = {
	TreeAuraEnabled = false,
	AutoEquipAxe = true,
	MaxDistance = 40,
	HitCooldown = 0.22,
	FinishDelay = 0.05,
	Debug = false,
	SelectedTrees = {},
}

local TREE_NAMES = {
	"Small Tree",
	"Snowy Small Tree",
	"Fairy Small Tree",
	"Corrupted Small Tree",
	"JungleTreeSmall",
	"Dead Tree",
	"Birch Tree",
	"Beehive Birch Tree",
	"Jungle Treehouses",
	"Seed Pod",
	"PalmTall",
	"PalmShort",
	"TreeBig",
	"JungleTreeBig",
	"FairyTreeBig",
	"CorruptedTreeBig",
}

-- Kolejność priorytetowa siekier przy auto-wyposażaniu
local AXE_PRIORITY = {
	"Strong Axe",
	"Good Axe",
	"Old Axe",
	"Ice Axe",
	"Chainsaw",
}

-- Tabela wymaganych uderzeń: [Narzędzie][BazoweDrzewo] = liczba_hitów (false = nie da się / pomijaj)
local HIT_TABLE = {
	["Old Axe"] = {
		["Small Tree"] = 13,
		["Snowy Small Tree"] = 13,
		["Fairy Small Tree"] = 13,
		["JungleTreeSmall"] = 25,
		["Dead Tree"] = 9,
		["Seed Pod"] = 20,
		["PalmTall"] = 20,
		["PalmShort"] = 20,
		["Birch Tree"] = 13,
		["Beehive Birch Tree"] = false,
		["TreeBig"] = false,
		["JungleTreeBig"] = false,
		["FairyTreeBig"] = false,
	},
	["Good Axe"] = {
		["Small Tree"] = 5,
		["Snowy Small Tree"] = 5,
		["Fairy Small Tree"] = 5,
		["Dead Tree"] = 4,
		["PalmTall"] = 20,
		["Birch Tree"] = 5,
		["Beehive Birch Tree"] = false,
		["TreeBig"] = false,
		["JungleTreeBig"] = false,
		["FairyTreeBig"] = false,
	},
	["Strong Axe"] = {
		["Small Tree"] = 1,
		["Snowy Small Tree"] = 1,
		["Fairy Small Tree"] = 1,
		["Corrupted Small Tree"] = 2,
		["JungleTreeSmall"] = 1,
		["Dead Tree"] = 1,
	},
}

-- Domyślnie aktywuj wszystkie drzewa oprócz znanych wykluczeń typu TreeBig
for _, name in ipairs(TREE_NAMES) do
	if name:find("Big") or name == "Beehive Birch Tree" then
		MainGameConfig.SelectedTrees[name] = false
	else
		MainGameConfig.SelectedTrees[name] = true
	end
end
-- ==========================================

local function logDebug(...)
	if MainGameConfig.Debug then
		print("[EV-MainGame]", ...)
	end
end

local function normalizeToolName(rawName)
	if not rawName then return nil end
	local cleaned = tostring(rawName):gsub("^%s+", ""):gsub("%s+$", "")
	if HIT_TABLE[cleaned] then
		return cleaned
	end
	local lower = cleaned:lower():gsub("[%s%-_]+", "")
	for toolKey in pairs(HIT_TABLE) do
		if toolKey:lower():gsub("[%s%-_]+", "") == lower then
			return toolKey
		end
	end
	return cleaned
end

local function resolveBaseTreeName(instanceName)
	if not instanceName then return nil end
	local lower = tostring(instanceName):lower():gsub("^%s+", ""):gsub("%s+$", "")

	for _, baseName in ipairs(TREE_NAMES) do
		local baseLower = baseName:lower()
		if lower == baseLower then
			return baseName
		end
		local pattern = "^" .. baseLower:gsub("([%(%)%.%%%+%-%*%?%[%]%^%$])", "%%%1") .. "%d+$"
		if lower:match(pattern) then
			return baseName
		end
	end

	local compact = lower:gsub("%s+", "")
	for _, baseName in ipairs(TREE_NAMES) do
		if baseName:lower():gsub("%s+", "") == compact then
			return baseName
		end
	end

	return nil
end

local function findBestAxeInBackpack()
	local char = LocalPlayer.Character
	local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")

	for _, priorityName in ipairs(AXE_PRIORITY) do
		if char then
			for _, item in ipairs(char:GetChildren()) do
				if item:IsA("Tool") and normalizeToolName(item.Name) == priorityName then
					return item, priorityName
				end
			end
		end
		if backpack then
			for _, item in ipairs(backpack:GetChildren()) do
				if item:IsA("Tool") and normalizeToolName(item.Name) == priorityName then
					return item, priorityName
				end
			end
		end
	end
	return nil, nil
end

local function ensureAxeEquipped()
	local char = LocalPlayer.Character
	local humanoid = char and char:FindFirstChildOfClass("Humanoid")

	if char then
		for _, item in ipairs(char:GetChildren()) do
			if item:IsA("Tool") then
				local norm = normalizeToolName(item.Name)
				if norm and HIT_TABLE[norm] then
					return item, norm
				end
			end
		end
	end

	if MainGameConfig.AutoEquipAxe and humanoid then
		local bestTool, bestName = findBestAxeInBackpack()
		if bestTool then
			pcall(function()
				humanoid:EquipTool(bestTool)
			end)
			return bestTool, bestName
		end
	end

	return nil, nil
end

local function getRootPart()
	local char = LocalPlayer.Character
	if not char then return nil end
	return char:FindFirstChild("HumanoidRootPart") or char:FindFirstChildWhichIsA("BasePart")
end

local function getObjectPosition(obj)
	if not obj or not obj.Parent then return nil end
	if obj:IsA("BasePart") then
		return obj.Position
	end
	if obj:IsA("Model") then
		local primary = obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart", true)
		if primary then
			return primary.Position
		end
		local ok, cf = pcall(function() return obj:GetPivot() end)
		if ok and typeof(cf) == "CFrame" then
			return cf.Position
		end
	end
	return nil
end

local function findTreeRemotes()
	local hitRemote, finishRemote

	for _, desc in ipairs(ReplicatedStorage:GetDescendants()) do
		if desc:IsA("RemoteEvent") or desc:IsA("RemoteFunction") then
			local n = desc.Name:lower()
			if (n:find("tree") or n:find("chop") or n:find("wood") or n:find("cut")) and n:find("finish") then
				finishRemote = finishRemote or desc
			elseif (n:find("tree") or n:find("chop") or n:find("wood") or n:find("cut")) and (n:find("hit") or n:find("swing") or n:find("damage")) then
				hitRemote = hitRemote or desc
			elseif n == "finish" or n:match("finish$") then
				finishRemote = finishRemote or desc
			end
		end
	end

	return hitRemote, finishRemote
end

local hitRemote, finishRemote = findTreeRemotes()

local function fireRemote(remote, ...)
	if not remote then return false end
	return pcall(function(...)
		if remote:IsA("RemoteEvent") then
			remote:FireServer(...)
		elseif remote:IsA("RemoteFunction") then
			remote:InvokeServer(...)
		end
	end, ...)
end

local function sendHitPacket(treeInst, tool)
	local fired = false
	if hitRemote then
		fired = fireRemote(hitRemote, treeInst, tool) or fireRemote(hitRemote, treeInst)
	end
	if not fired and tool and typeof(tool.Activate) == "function" then
		pcall(function() tool:Activate() end)
	end
end

local function sendFinishPacket(treeInst, tool)
	if finishRemote then
		local ok = fireRemote(finishRemote, treeInst, tool) or fireRemote(finishRemote, treeInst)
		logDebug("Finish wysłany dla:", treeInst.Name, "| OK:", ok)
		return ok
	else
		logDebug("Brak Finish Remote — uzupełnij własny remote w findTreeRemotes().")
		return false
	end
end

local function getRequiredHits(toolName, baseTreeName)
	if not toolName or not baseTreeName then return nil end
	if MainGameConfig.SelectedTrees[baseTreeName] == false then return nil end
	local toolMap = HIT_TABLE[toolName]
	if not toolMap then return nil end
	local val = toolMap[baseTreeName]
	if type(val) == "number" and val > 0 then
		return val
	end
	return nil
end

local function findNearestTree(rootPos, toolName)
	local bestTree, bestDist, bestBase, bestHits = nil, MainGameConfig.MaxDistance, nil, nil

	local mapFolder = workspace:FindFirstChild("Map")
	local searchRoots = {}
	if mapFolder and mapFolder:FindFirstChild("Foliage") then
		table.insert(searchRoots, mapFolder.Foliage)
	end
	if mapFolder then
		table.insert(searchRoots, mapFolder)
	end
	if #searchRoots == 0 then
		table.insert(searchRoots, workspace)
	end

	local visited = {}
	for _, rootContainer in ipairs(searchRoots) do
		for _, desc in ipairs(rootContainer:GetDescendants()) do
			if not visited[desc] and (desc:IsA("Model") or desc:IsA("BasePart")) then
				visited[desc] = true
				local baseName = resolveBaseTreeName(desc.Name)
				if baseName then
					local reqHits = getRequiredHits(toolName, baseName)
					if reqHits then
						local pos = getObjectPosition(desc)
						if pos then
							local dist = (pos - rootPos).Magnitude
							if dist <= bestDist then
								bestDist = dist
								bestTree = desc
								bestBase = baseName
								bestHits = reqHits
							end
						end
					end
				end
			end
		end
	end

	return bestTree, bestDist, bestBase, bestHits
end

-- === PĘTLA TREE-AURA ===
local treeProgress = {} -- [Instance] = { hits = number, finished = boolean }
local lastHitTime = 0
local statusText = "Status: Gotowe (Tree-Aura wyłączone)"
local updateStatusUI = function() end

RunService.Heartbeat:Connect(function()
	if not MainGameConfig.TreeAuraEnabled then return end

	local now = os.clock()
	if (now - lastHitTime) < MainGameConfig.HitCooldown then return end

	local root = getRootPart()
	if not root then return end

	local tool, toolName = ensureAxeEquipped()
	if not toolName or not HIT_TABLE[toolName] then
		statusText = "Status: Brak obsługiwanej siekiery w ręku/plecaku"
		updateStatusUI()
		return
	end

	local targetTree, dist, baseName, requiredHits = findNearestTree(root.Position, toolName)
	if not targetTree or not requiredHits then
		statusText = string.format("Status: Szukam drzewa (%s) w zasięgu %.0f", toolName, MainGameConfig.MaxDistance)
		updateStatusUI()
		return
	end

	local state = treeProgress[targetTree]
	if not state then
		state = { hits = 0, finished = false }
		treeProgress[targetTree] = state
	end
	if state.finished then return end

	lastHitTime = now
	state.hits += 1

	statusText = string.format(
		"Cel: %s (%s)\nNarzędzie: %s | Hit: %d/%d | Dystans: %.1f",
		targetTree.Name,
		baseName,
		toolName,
		state.hits,
		requiredHits,
		dist
	)
	updateStatusUI()

	if state.hits >= requiredHits then
		state.finished = true
		sendHitPacket(targetTree, tool)
		task.delay(MainGameConfig.FinishDelay, function()
			if targetTree and targetTree.Parent then
				sendFinishPacket(targetTree, tool)
			end
		end)
	else
		sendHitPacket(targetTree, tool)
	end
end)

task.spawn(function()
	while true do
		task.wait(1.2)
		for inst in pairs(treeProgress) do
			if not inst or not inst.Parent or not inst:IsDescendantOf(workspace) then
				treeProgress[inst] = nil
			end
		end
	end
end)

-- === BUDOWA ZAKŁADKI MAINGAME (WINDUI) ===
local function buildMainGameTab(Window)
	local Tab = Window:Tab({
		Title = "MainGame",
		Icon = "axe",
	})

	local AuraSection = Tab:Section({
		Title = "Tree-Aura & Harvesting",
		Side = "Left",
	})

	local statusParagraph = AuraSection:Paragraph({
		Title = "Podgląd na żywo",
		Desc = statusText,
	})

	updateStatusUI = function()
		pcall(function()
			statusParagraph:SetDesc(statusText)
		end)
	end

	AuraSection:Toggle({
		Title = "Tree-Aura",
		Desc = "Automatycznie uderza najbliższe drzewo i wysyła Finish na ostatnim hicie",
		Default = MainGameConfig.TreeAuraEnabled,
		Callback = function(state)
			MainGameConfig.TreeAuraEnabled = state
			statusText = state and "Status: Tree-Aura WŁĄCZONA" or "Status: Tree-Aura WYŁĄCZONA"
			updateStatusUI()
		end,
	})

	AuraSection:Toggle({
		Title = "Auto-Equip Axe",
		Desc = "Automatycznie dobiera najlepszą siekierę z plecaka",
		Default = MainGameConfig.AutoEquipAxe,
		Callback = function(state)
			MainGameConfig.AutoEquipAxe = state
		end,
	})

	AuraSection:Slider({
		Title = "Zasięg Tree-Aura (studs)",
		Min = 10,
		Max = 120,
		Default = MainGameConfig.MaxDistance,
		Callback = function(val)
			MainGameConfig.MaxDistance = val
		end,
	})

	AuraSection:Slider({
		Title = "Odstęp między uderzeniami (s)",
		Min = 0.08,
		Max = 1.0,
		Rounding = 2,
		Default = MainGameConfig.HitCooldown,
		Callback = function(val)
			MainGameConfig.HitCooldown = val
		end,
	})

	AuraSection:Button({
		Title = "Resetuj licznik drzew",
		Desc = "Czyści zapisane uderzenia dla aktualnych drzew",
		Callback = function()
			table.clear(treeProgress)
			statusText = "Status: Zresetowano licznik uderzeń"
			updateStatusUI()
		end,
	})

	local FilterSection = Tab:Section({
		Title = "Wybór drzew (Target Filter)",
		Side = "Right",
	})

	local defaultSelected = {}
	for _, treeName in ipairs(TREE_NAMES) do
		if MainGameConfig.SelectedTrees[treeName] then
			table.insert(defaultSelected, treeName)
		end
	end

	FilterSection:Dropdown({
		Title = "Aktywne drzewa",
		Values = TREE_NAMES,
		Default = defaultSelected,
		Multi = true,
		Callback = function(selectedList)
			for _, name in ipairs(TREE_NAMES) do
				MainGameConfig.SelectedTrees[name] = false
			end
			if type(selectedList) == "table" then
				for _, name in ipairs(selectedList) do
					MainGameConfig.SelectedTrees[name] = true
				end
			end
		end,
	})

	FilterSection:Button({
		Title = "Zaznacz tylko Small + Dead + PalmShort",
		Callback = function()
			local quickSet = {
				["Small Tree"] = true,
				["Snowy Small Tree"] = true,
				["Fairy Small Tree"] = true,
				["Corrupted Small Tree"] = true,
				["JungleTreeSmall"] = true,
				["Dead Tree"] = true,
				["PalmShort"] = true,
			}
			for _, name in ipairs(TREE_NAMES) do
				MainGameConfig.SelectedTrees[name] = quickSet[name] == true
			end
			statusText = "Status: Ustawiono szybki filtr (Small + Dead + PalmShort)"
			updateStatusUI()
		end,
	})

	return Tab
end

-- Wywołanie w hubie: buildMainGameTab(Window)
return buildMainGameTab
