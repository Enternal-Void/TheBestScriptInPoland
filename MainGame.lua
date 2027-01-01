-- Zakładka: MainGame (Enternal-Void Hub)
-- Przywrócone oryginalne Tree-Aura + Kill-Aura (bez eksperymentalnego licznika uderzeń)

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LocalPlayer = Players.LocalPlayer

-- === KONFIGURACJA MAINGAME ===
local MainGameConfig = {
	-- Tree-Aura
	TreeAuraEnabled = false,
	TreeAutoEquip = true,
	TreeRange = 35,
	TreeDelay = 0.22,
	SelectedTrees = {},

	-- Kill-Aura
	KillAuraEnabled = false,
	KillAuraAutoEquip = false,
	KillAuraRange = 25,
	KillAuraDelay = 0.16,
	TargetPlayers = false,
}

-- Bazowa lista drzew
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

-- Warianty liczbowe drzew
local TREE_VARIANTS = {
	["TreeBig"] = { "TreeBig1", "TreeBig2", "TreeBig3", "TreeBig4", "TreeBig5" },
	["JungleTreeBig"] = { "JungleTreeBig1", "JungleTreeBig2", "JungleTreeBig3", "JungleTreeBig4", "JungleTreeBig5" },
	["JungleTreeSmall"] = { "JungleTreeSmall1", "JungleTreeSmall2", "JungleTreeSmall3", "JungleTreeSmall4", "JungleTreeSmall5" },
	["FairyTreeBig"] = { "FairyTreeBig1", "FairyTreeBig2", "FairyTreeBig3", "FairyTreeBig4", "FairyTreeBig5" },
	["Dead Tree"] = {
		"Dead Tree1", "Dead Tree2", "Dead Tree3", "Dead Tree4", "Dead Tree5",
		"Dead Tree6", "Dead Tree7", "Dead Tree8", "Dead Tree9", "Dead Tree10",
	},
}

-- Domyślny wybór drzew (wykluczamy TreeBig oraz Beehive Birch Tree)
for _, treeName in ipairs(DEFAULT_TREE_LIST) do
	if treeName:find("Big") or treeName == "Beehive Birch Tree" then
		MainGameConfig.SelectedTrees[treeName] = false
	else
		MainGameConfig.SelectedTrees[treeName] = true
	end
end
-- ===============================

local function getCharacter()
	return LocalPlayer.Character
end

local function getRootPart()
	local char = getCharacter()
	if not char then return nil end
	return char:FindFirstChild("HumanoidRootPart") or char:FindFirstChildWhichIsA("BasePart")
end

local function getEquippedTool()
	local char = getCharacter()
	if not char then return nil end
	for _, item in ipairs(char:GetChildren()) do
		if item:IsA("Tool") then
			return item
		end
	end
	return nil
end

local function equipFromBackpack(keyword)
	local char = getCharacter()
	local humanoid = char and char:FindFirstChildOfClass("Humanoid")
	local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")
	if not humanoid or not backpack then return nil end

	for _, item in ipairs(backpack:GetChildren()) do
		if item:IsA("Tool") and (not keyword or item.Name:lower():find(keyword:lower(), 1, true)) then
			pcall(function()
				humanoid:EquipTool(item)
			end)
			return item
		end
	end
	return nil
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

local function matchesTreeFilter(instanceName)
	if not instanceName then return false end
	local lower = tostring(instanceName):lower()

	for _, baseName in ipairs(DEFAULT_TREE_LIST) do
		if MainGameConfig.SelectedTrees[baseName] then
			if lower == baseName:lower() then
				return true
			end
			local variants = TREE_VARIANTS[baseName]
			if variants then
				for _, vName in ipairs(variants) do
					if lower == vName:lower() then
						return true
					end
				end
			end
		end
	end

	return false
end

local function findTreeRemotes()
	local chopRemote
	for _, desc in ipairs(ReplicatedStorage:GetDescendants()) do
		if desc:IsA("RemoteEvent") or desc:IsA("RemoteFunction") then
			local n = desc.Name:lower()
			if n:find("tree") or n:find("chop") or n:find("wood") or n:find("cut") then
				chopRemote = chopRemote or desc
			end
		end
	end
	return chopRemote
end

local treeRemote = findTreeRemotes()

local function findNearestTree(rootPos)
	local closestTree, closestDist = nil, MainGameConfig.TreeRange

	local mapFolder = workspace:FindFirstChild("Map")
	local roots = {}
	if mapFolder and mapFolder:FindFirstChild("Foliage") then
		table.insert(roots, mapFolder.Foliage)
	end
	if mapFolder then
		table.insert(roots, mapFolder)
	end
	if #roots == 0 then
		table.insert(roots, workspace)
	end

	local visited = {}
	for _, container in ipairs(roots) do
		for _, desc in ipairs(container:GetDescendants()) do
			if not visited[desc] and (desc:IsA("Model") or desc:IsA("BasePart")) then
				visited[desc] = true
				if matchesTreeFilter(desc.Name) then
					local pos = getObjectPosition(desc)
					if pos then
						local dist = (pos - rootPos).Magnitude
						if dist <= closestDist then
							closestDist = dist
							closestTree = desc
						end
					end
				end
			end
		end
	end

	return closestTree, closestDist
end

local function performTreeAction(treeInst, tool)
	local fired = false
	if treeRemote then
		fired = pcall(function()
			if treeRemote:IsA("RemoteEvent") then
				treeRemote:FireServer(treeInst, tool)
			elseif treeRemote:IsA("RemoteFunction") then
				treeRemote:InvokeServer(treeInst, tool)
			end
		end)
	end

	if not fired and tool and typeof(tool.Activate) == "function" then
		pcall(function()
			tool:Activate()
		end)
	end
end

-- === KILL-AURA HELPERS ===
local function isPlayerCharacter(model)
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr.Character == model then
			return true
		end
	end
	return false
end

local function findNearestEnemy(rootPos)
	local myChar = getCharacter()
	local closestModel, closestHumanoid, closestDist = nil, nil, MainGameConfig.KillAuraRange

	for _, desc in ipairs(workspace:GetDescendants()) do
		if desc:IsA("Humanoid") and desc.Health > 0 then
			local model = desc.Parent
			if model and model:IsA("Model") and model ~= myChar then
				local isPlr = isPlayerCharacter(model)
				if not isPlr or MainGameConfig.TargetPlayers then
					local hrp = model:FindFirstChild("HumanoidRootPart") or model:FindFirstChildWhichIsA("BasePart")
					if hrp then
						local dist = (hrp.Position - rootPos).Magnitude
						if dist <= closestDist then
							closestDist = dist
							closestModel = model
							closestHumanoid = desc
						end
					end
				end
			end
		end
	end

	return closestModel, closestHumanoid, closestDist
end

local function findAttackRemote()
	for _, desc in ipairs(ReplicatedStorage:GetDescendants()) do
		if desc:IsA("RemoteEvent") or desc:IsA("RemoteFunction") then
			local n = desc.Name:lower()
			if n:find("attack") or n:find("hit") or n:find("damage") or n:find("combat") then
				return desc
			end
		end
	end
	return nil
end

local attackRemote = findAttackRemote()

local function performKillAuraHit(targetModel, targetHumanoid, tool)
	local fired = false
	if attackRemote then
		fired = pcall(function()
			if attackRemote:IsA("RemoteEvent") then
				attackRemote:FireServer(targetModel, targetHumanoid, tool)
			elseif attackRemote:IsA("RemoteFunction") then
				attackRemote:InvokeServer(targetModel, targetHumanoid, tool)
			end
		end)
	end

	if tool and typeof(tool.Activate) == "function" then
		pcall(function()
			tool:Activate()
		end)
	elseif not fired and targetHumanoid then
		pcall(function()
			targetHumanoid:TakeDamage(0)
		end)
	end
end

-- === PĘTLE GŁÓWNE ===
local lastTreeTick = 0
local lastKillTick = 0

RunService.Heartbeat:Connect(function()
	local now = os.clock()
	local root = getRootPart()
	if not root then return end

	-- 1. Oryginalne Tree-Aura
	if MainGameConfig.TreeAuraEnabled and (now - lastTreeTick) >= MainGameConfig.TreeDelay then
		local tool = getEquippedTool()
		if not tool and MainGameConfig.TreeAutoEquip then
			tool = equipFromBackpack("axe") or equipFromBackpack()
		end

		local tree = findNearestTree(root.Position)
		if tree then
			lastTreeTick = now
			performTreeAction(tree, tool)
		end
	end

	-- 2. Kill-Aura
	if MainGameConfig.KillAuraEnabled and (now - lastKillTick) >= MainGameConfig.KillAuraDelay then
		local tool = getEquippedTool()
		if not tool and MainGameConfig.KillAuraAutoEquip then
			tool = equipFromBackpack()
		end

		local enemyModel, enemyHum = findNearestEnemy(root.Position)
		if enemyModel and enemyHum then
			lastKillTick = now
			performKillAuraHit(enemyModel, enemyHum, tool)
		end
	end
end)

-- === ZAKŁADKA MAINGAME (WINDUI) ===
local function buildMainGameTab(Window)
	local Tab = Window:Tab({
		Title = "MainGame",
		Icon = "swords",
	})

	-- Sekcja Tree-Aura
	local TreeSection = Tab:Section({
		Title = "Tree-Aura",
		Side = "Left",
	})

	TreeSection:Toggle({
		Title = "Tree-Aura",
		Desc = "Automatycznie ścina wybrane drzewa w zasięgu",
		Default = MainGameConfig.TreeAuraEnabled,
		Callback = function(state)
			MainGameConfig.TreeAuraEnabled = state
		end,
	})

	TreeSection:Toggle({
		Title = "Auto-Equip Axe",
		Desc = "Automatycznie wyciąga siekierę z plecaka",
		Default = MainGameConfig.TreeAutoEquip,
		Callback = function(state)
			MainGameConfig.TreeAutoEquip = state
		end,
	})

	TreeSection:Slider({
		Title = "Zasięg Tree-Aura",
		Min = 10,
		Max = 100,
		Default = MainGameConfig.TreeRange,
		Callback = function(val)
			MainGameConfig.TreeRange = val
		end,
	})

	TreeSection:Slider({
		Title = "Opóźnienie Tree-Aura (s)",
		Min = 0.05,
		Max = 1.0,
		Rounding = 2,
		Default = MainGameConfig.TreeDelay,
		Callback = function(val)
			MainGameConfig.TreeDelay = val
		end,
	})

	local activeDefaults = {}
	for _, treeName in ipairs(DEFAULT_TREE_LIST) do
		if MainGameConfig.SelectedTrees[treeName] then
			table.insert(activeDefaults, treeName)
		end
	end

	TreeSection:Dropdown({
		Title = "Wybór drzew",
		Values = DEFAULT_TREE_LIST,
		Default = activeDefaults,
		Multi = true,
		Callback = function(selectedList)
			for _, treeName in ipairs(DEFAULT_TREE_LIST) do
				MainGameConfig.SelectedTrees[treeName] = false
			end
			if type(selectedList) == "table" then
				for _, treeName in ipairs(selectedList) do
					MainGameConfig.SelectedTrees[treeName] = true
				end
			end
		end,
	})

	-- Sekcja Kill-Aura
	local KillSection = Tab:Section({
		Title = "Kill-Aura",
		Side = "Right",
	})

	KillSection:Toggle({
		Title = "Kill-Aura",
		Desc = "Automatycznie atakuje przeciwników w zasięgu",
		Default = MainGameConfig.KillAuraEnabled,
		Callback = function(state)
			MainGameConfig.KillAuraEnabled = state
		end,
	})

	KillSection:Toggle({
		Title = "Auto-Equip Weapon",
		Desc = "Automatycznie wyposaża broń z plecaka",
		Default = MainGameConfig.KillAuraAutoEquip,
		Callback = function(state)
			MainGameConfig.KillAuraAutoEquip = state
		end,
	})

	KillSection:Toggle({
		Title = "Target Players",
		Desc = "Uwzględnia również innych graczy jako cele",
		Default = MainGameConfig.TargetPlayers,
		Callback = function(state)
			MainGameConfig.TargetPlayers = state
		end,
	})

	KillSection:Slider({
		Title = "Zasięg Kill-Aura",
		Min = 5,
		Max = 80,
		Default = MainGameConfig.KillAuraRange,
		Callback = function(val)
			MainGameConfig.KillAuraRange = val
		end,
	})

	KillSection:Slider({
		Title = "Opóźnienie Kill-Aura (s)",
		Min = 0.05,
		Max = 1.0,
		Rounding = 2,
		Default = MainGameConfig.KillAuraDelay,
		Callback = function(val)
			MainGameConfig.KillAuraDelay = val
		end,
	})

	return Tab
end

return buildMainGameTab
