local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local StarterGui = game:GetService("StarterGui")
local Debris = game:GetService("Debris")

local LocalPlayer = Players.LocalPlayer or Players.PlayerAdded:Wait()

local function GetGlobalEnv()
	if typeof(getgenv) == "function" then
		local ok, env = pcall(getgenv)
		if ok and type(env) == "table" then
			return env
		end
	end
	return _G
end

local GlobalEnv = GetGlobalEnv()
local EV = GlobalEnv.EV or _G.EV or {}
EV.Tabs = EV.Tabs or {}
EV.TabRegistry = EV.TabRegistry or {}
EV.Modules = EV.Modules or {}
EV.ActiveFeatures = EV.ActiveFeatures or {}
EV.Player = EV.Player or LocalPlayer

local function PublishEV()
	GlobalEnv.EV = EV
	_G.EV = EV
	if type(shared) == "table" then
		pcall(function()
			shared.EV = EV
		end)
	end
end

PublishEV()

local CONFIG_FOLDER = "EnternalVoid_WindUI"
local CONFIG_FILE = CONFIG_FOLDER .. "/settings_config.json"
local DEFAULT_SOUND = "rbxassetid://4590662766"

local COLORS_MAP = {
	Black     = Color3.fromRGB(5, 5, 7),
	White     = Color3.fromRGB(195, 200, 208),
	Red       = Color3.fromRGB(130, 18, 34),
	Orange    = Color3.fromRGB(135, 54, 10),
	Gold      = Color3.fromRGB(130, 96, 18),
	Yellow    = Color3.fromRGB(145, 132, 16),
	Lime      = Color3.fromRGB(82, 125, 8),
	Green     = Color3.fromRGB(18, 95, 28),
	Mint      = Color3.fromRGB(10, 105, 72),
	Turquoise = Color3.fromRGB(10, 95, 92),
	Cyan      = Color3.fromRGB(10, 86, 110),
	Blue      = Color3.fromRGB(18, 52, 118),
	Navy      = Color3.fromRGB(20, 22, 105),
	Purple    = Color3.fromRGB(56, 18, 115),
	Violet    = Color3.fromRGB(86, 14, 118),
	Pink      = Color3.fromRGB(115, 16, 88),
	Magenta   = Color3.fromRGB(115, 8, 54),
	Coral     = Color3.fromRGB(125, 36, 36),
	Brown     = Color3.fromRGB(78, 40, 20),
	Gray      = Color3.fromRGB(54, 57, 64),

	Crimson   = Color3.fromRGB(112, 14, 28),
	Ruby      = Color3.fromRGB(122, 16, 48),
	Burgundy  = Color3.fromRGB(92, 12, 26),
	Amber     = Color3.fromRGB(138, 76, 12),
	Ochre     = Color3.fromRGB(124, 88, 22),
	Olive     = Color3.fromRGB(72, 92, 20),
	Emerald   = Color3.fromRGB(14, 102, 46),
	Jade      = Color3.fromRGB(16, 98, 66),
	Teal      = Color3.fromRGB(12, 88, 96),
	Cobalt    = Color3.fromRGB(20, 62, 124),
	Sapphire  = Color3.fromRGB(22, 42, 112),
	Indigo    = Color3.fromRGB(44, 24, 114),
	Amethyst  = Color3.fromRGB(76, 28, 118),
	Plum      = Color3.fromRGB(92, 22, 94),
	Rose      = Color3.fromRGB(124, 34, 66),
	Salmon    = Color3.fromRGB(132, 56, 52),
	Bronze    = Color3.fromRGB(96, 56, 24),
	Slate     = Color3.fromRGB(44, 54, 68),
	Charcoal  = Color3.fromRGB(28, 30, 36),
	Silver    = Color3.fromRGB(158, 164, 174),

	Rainbow   = Color3.fromRGB(130, 18, 34),
}

local RAINBOW_PALETTE = {
	Color3.fromRGB(130, 18, 34),
	Color3.fromRGB(135, 54, 10),
	Color3.fromRGB(145, 132, 16),
	Color3.fromRGB(18, 95, 28),
	Color3.fromRGB(10, 86, 110),
	Color3.fromRGB(56, 18, 115),
	Color3.fromRGB(115, 16, 88),
}

local COLOR_ORDER = {
	"Red", "White", "Black", "Orange", "Gold", "Yellow", "Lime", "Green", "Mint", "Turquoise",
	"Cyan", "Blue", "Navy", "Purple", "Violet", "Pink", "Magenta", "Coral", "Brown", "Gray",
	"Crimson", "Ruby", "Burgundy", "Amber", "Ochre", "Olive", "Emerald", "Jade", "Teal", "Cobalt",
	"Sapphire", "Indigo", "Amethyst", "Plum", "Rose", "Salmon", "Bronze", "Slate", "Charcoal", "Silver",
	"Rainbow",
}

local LANGUAGES = {
	{ Label = "🇬🇧 English", Code = "en" },
	{ Label = "🇵🇱 Polski", Code = "pl" },
	{ Label = "🇩🇪 Deutsch", Code = "de" },
	{ Label = "🇪🇸 Español", Code = "es" },
	{ Label = "🇫🇷 Français", Code = "fr" },
	{ Label = "🇮🇹 Italiano", Code = "it" },
	{ Label = "🇵🇹 Português", Code = "pt" },
	{ Label = "🇺🇦 Українська", Code = "uk" },
	{ Label = "🇨🇿 Čeština", Code = "cs" },
	{ Label = "🇸🇰 Slovenčina", Code = "sk" },
	{ Label = "🇯🇵 日本語", Code = "ja" },
	{ Label = "🇰🇷 한국어", Code = "ko" },
	{ Label = "🇳🇱 Nederlands", Code = "nl" },
	{ Label = "🇸🇪 Svenska", Code = "sv" },
	{ Label = "🇳🇴 Norsk", Code = "no" },
	{ Label = "🇩🇰 Dansk", Code = "da" },
	{ Label = "🇫🇮 Suomi", Code = "fi" },
	{ Label = "🇷🇴 Română", Code = "ro" },
	{ Label = "🇭🇺 Magyar", Code = "hu" },
	{ Label = "🇹🇷 Türkçe", Code = "tr" },
}

local LANGUAGE_VERSIONS = {
	en = { VersionTag = "v1.0-EN", GuiTitle = "Enternal-Void [EN Edition]", GuiAuthor = "99 Nights • English GUI" },
	pl = { VersionTag = "v1.0-PL", GuiTitle = "Enternal-Void [Edycja PL]", GuiAuthor = "99 Nights • Polskie GUI" },
	de = { VersionTag = "v1.0-DE", GuiTitle = "Enternal-Void [DE Edition]", GuiAuthor = "99 Nights • Deutsches GUI" },
	es = { VersionTag = "v1.0-ES", GuiTitle = "Enternal-Void [Edición ES]", GuiAuthor = "99 Nights • GUI Español" },
	fr = { VersionTag = "v1.0-FR", GuiTitle = "Enternal-Void [Édition FR]", GuiAuthor = "99 Nights • GUI Français" },
	it = { VersionTag = "v1.0-IT", GuiTitle = "Enternal-Void [Edizione IT]", GuiAuthor = "99 Nights • GUI Italiano" },
	pt = { VersionTag = "v1.0-PT", GuiTitle = "Enternal-Void [Edição PT]", GuiAuthor = "99 Nights • GUI Português" },
	uk = { VersionTag = "v1.0-UK", GuiTitle = "Enternal-Void [UK Edition]", GuiAuthor = "99 Nights • Український GUI" },
	cs = { VersionTag = "v1.0-CS", GuiTitle = "Enternal-Void [CS Edition]", GuiAuthor = "99 Nights • České GUI" },
	sk = { VersionTag = "v1.0-SK", GuiTitle = "Enternal-Void [SK Edition]", GuiAuthor = "99 Nights • Slovenské GUI" },
	ja = { VersionTag = "v1.0-JA", GuiTitle = "Enternal-Void [JA Edition]", GuiAuthor = "99 Nights • 日本語 GUI" },
	ko = { VersionTag = "v1.0-KO", GuiTitle = "Enternal-Void [KO Edition]", GuiAuthor = "99 Nights • 한국어 GUI" },
	nl = { VersionTag = "v1.0-NL", GuiTitle = "Enternal-Void [NL Edition]", GuiAuthor = "99 Nights • Nederlands GUI" },
	sv = { VersionTag = "v1.0-SV", GuiTitle = "Enternal-Void [SV Edition]", GuiAuthor = "99 Nights • Svenska GUI" },
	no = { VersionTag = "v1.0-NO", GuiTitle = "Enternal-Void [NO Edition]", GuiAuthor = "99 Nights • Norsk GUI" },
	da = { VersionTag = "v1.0-DA", GuiTitle = "Enternal-Void [DA Edition]", GuiAuthor = "99 Nights • Dansk GUI" },
	fi = { VersionTag = "v1.0-FI", GuiTitle = "Enternal-Void [FI Edition]", GuiAuthor = "99 Nights • Suomi GUI" },
	ro = { VersionTag = "v1.0-RO", GuiTitle = "Enternal-Void [RO Edition]", GuiAuthor = "99 Nights • Română GUI" },
	hu = { VersionTag = "v1.0-HU", GuiTitle = "Enternal-Void [HU Edition]", GuiAuthor = "99 Nights • Magyar GUI" },
	tr = { VersionTag = "v1.0-TR", GuiTitle = "Enternal-Void [TR Edition]", GuiAuthor = "99 Nights • Türkçe GUI" },
}

local BASE_TRANSLATIONS = {
	en = {
		ScriptName = "Enternal-Void", TabSettings = "Settings", SecColors = "GUI Colors", SecSound = "Notification Sounds",
		SecKeybind = "Toggle Keybind", SecLanguage = "Language (20) & Language GUI", SecSave = "Save & Auto-Load", SecUnload = "Script Control",
		GuiColor = "GUI Color (40 + Rainbow)", SearchGuiColor = "Search GUI Color (starts with)", TextColor = "Text Color (40 + Rainbow)",
		SearchTextColor = "Search Text Color (starts with)", SearchPlaceholder = "Type starting letter (e.g. r)...",
		MuteSound = "Mute Notification Sound", CustomSoundUrl = "Custom Sound URL or ID",
		CustomSoundPlaceholder = "Paste asset/audio link or ID...", SaveSound = "Save Sound to Your Sounds",
		YourSounds = "Your Sounds", ToggleYourSound = "Enable Your Selected Sound", KeybindBtn = "Toggle Key: ",
		PressKeyPrompt = "Press any key (LMB/RMB blocked)...", Language = "Language (20)", SearchLanguage = "Search Language (starts with)",
		LanguageRestartNotice = "Restart the Enternal-Void script to apply the language change. Saved in memory until unload.",
		AutoSave12 = "Save Script Every 12s", AutoSaveOnStart = "Auto-Run Saved Settings", DeleteSavesBtn = "Delete All Saves",
		NoSavedSettingsNotice = "Enable 'Save Script Every 12s' and create your own script settings first — it will be saved automatically.",
		SavesDeletedNotice = "All script saves have been deleted. Default settings restored.",
		UnloadBtn = "Unload Script Enternal-Void",
		UnloadDisclaimer = "after unloading the script all features will be turned off automatically, but don't worry if you had auto-save and auto-run enabled your script setting will be remembered and on the next launch of the script through your executor your setting will start :>",
		SeparateInfo = "Language GUI active for this language version.",
	},
	pl = {
		ScriptName = "Enternal-Void", TabSettings = "Ustawienia", SecColors = "Kolory GUI", SecSound = "Dźwięki powiadomień",
		SecKeybind = "Klawisz otwierania i zamykania", SecLanguage = "Język (20) i GUI językowe", SecSave = "Zapisy skryptu", SecUnload = "Zarządzanie skryptem",
		GuiColor = "Kolor GUI (40 + Rainbow)", SearchGuiColor = "Szukaj koloru GUI (zaczyna się na)", TextColor = "Kolor liter (40 + Rainbow)",
		SearchTextColor = "Szukaj koloru liter (zaczyna się na)", SearchPlaceholder = "Wpisz np. r...",
		MuteSound = "Wycisz dźwięk powiadomień", CustomSoundUrl = "Własny link URL lub ID dźwięku",
		CustomSoundPlaceholder = "Wklej link URL / ID dźwięku...", SaveSound = "Zapisz dźwięk do Twoje dźwięki",
		YourSounds = "Twoje dźwięki", ToggleYourSound = "Włącz wybrany dźwięk", KeybindBtn = "Klawisz panelu: ",
		PressKeyPrompt = "Wciśnij klawisz (LPM/PPM zablokowane)...", Language = "Język (20)", SearchLanguage = "Szukaj języka (zaczyna się na)",
		LanguageRestartNotice = "Zrestartuj skrypt Enternal-Void, aby zmienić język. Wybór jest zapamiętany i zastosuje się przy wyłączeniu skryptu.",
		AutoSave12 = "Zapis co 12s", AutoSaveOnStart = "Automatyczne uruchomienie zapisu", DeleteSavesBtn = "Usuwanie zapisów",
		NoSavedSettingsNotice = "Włącz toggle 'Zapis co 12s' i utwórz własne ustawienia skryptu — wtedy się zapamiętają.",
		SavesDeletedNotice = "Wszystkie zapisy skryptu zostały usunięte. Przywrócono ustawienia domyślne.",
		UnloadBtn = "Rozładuj skrypt Enternal-Void",
		UnloadDisclaimer = "po rozładowaniu skryptu wszystkie funkcje zostaną wyłączone samodzielnie, ale spokojnie — jeżeli miałeś włączony autozapis i autoodpalanie, twoje ustawienie skryptu się zapamięta i przy następnym uruchomieniu skryptu przez swój executor odpali się twoje ustawienie :>",
		SeparateInfo = "Aktywne GUI dla tej wersji językowej.",
	},
}

local function buildTranslations()
	local out = {}
	for _, lang in ipairs(LANGUAGES) do
		local code = lang.Code
		local entry = {}
		local src = BASE_TRANSLATIONS[code] or BASE_TRANSLATIONS.en
		for k, v in pairs(BASE_TRANSLATIONS.en) do
			entry[k] = src[k] or v
		end
		out[code] = entry
	end
	return out
end

local TRANSLATIONS = buildTranslations()

-- Domyslne ustawienia: jezyk angielski, kolor GUI Red, litery biale (White), oba toggle dzwieku wylaczone
local function makeDefaultState()
	return {
		GuiColorName = "Red",
		TextColorName = "White",
		LanguageCode = "en",
		LanguageLabel = "🇬🇧 English",
		PendingLanguageCode = nil,
		PendingLanguageLabel = nil,
		MuteSound = false,
		CustomSoundInput = "",
		YourSounds = { { Label = "Default Chime", Url = DEFAULT_SOUND } },
		SelectedSoundLabel = "Default Chime",
		YourSoundEnabled = false,
		ToggleKeyName = "RightShift",
		AutoSave12s = false,
		AutoSaveOnStart = false,
		HasCustomSave = false,
	}
end

local function ensureFolder()
	if typeof(isfolder) == "function" and typeof(makefolder) == "function" then
		pcall(function()
			if not isfolder(CONFIG_FOLDER) then
				makefolder(CONFIG_FOLDER)
			end
		end)
	end
end

local function readConfigFile()
	if typeof(isfile) == "function" and typeof(readfile) == "function" then
		local okE, exists = pcall(isfile, CONFIG_FILE)
		if okE and exists then
			local okR, raw = pcall(readfile, CONFIG_FILE)
			if okR and type(raw) == "string" and raw ~= "" then
				local okJ, decoded = pcall(function()
					return HttpService:JSONDecode(raw)
				end)
				if okJ and type(decoded) == "table" then
					return decoded
				end
			end
		end
	end
	return nil
end

local function writeConfigFile(tbl)
	ensureFolder()
	if typeof(writefile) == "function" then
		local okJ, encoded = pcall(function()
			return HttpService:JSONEncode(tbl)
		end)
		if okJ and type(encoded) == "string" then
			pcall(writefile, CONFIG_FILE, encoded)
		end
	end
end

local function deleteConfigFile()
	if typeof(isfile) == "function" and typeof(delfile) == "function" then
		pcall(function()
			if isfile(CONFIG_FILE) then
				delfile(CONFIG_FILE)
			end
		end)
	end
end

local function normalizeSoundUrl(raw)
	local s = tostring(raw or ""):match("^%s*(.-)%s*$") or ""
	if s == "" then return nil end
	if s:find("^rbxassetid://") or s:find("^http://") or s:find("^https://") then return s end
	if tonumber(s) then return "rbxassetid://" .. tostring(tonumber(s)) end
	return nil
end

local function getSmoothRainbowColor(offset)
	local speed = 0.45
	local tVal = (os.clock() * speed) + (offset or 0)
	local count = #RAINBOW_PALETTE
	local scaled = tVal % count
	local idx1 = math.floor(scaled) + 1
	local idx2 = (idx1 % count) + 1
	local alpha = scaled - math.floor(scaled)
	local smoothAlpha = alpha * alpha * (3 - 2 * alpha)
	return RAINBOW_PALETTE[idx1]:Lerp(RAINBOW_PALETTE[idx2], smoothAlpha)
end

local function getColor3(name, rainbowOffset)
	if name == "Rainbow" then return getSmoothRainbowColor(rainbowOffset or 0) end
	if type(name) == "string" and COLORS_MAP[name] then return COLORS_MAP[name] end
	return COLORS_MAP.White
end

local function startsWith(str, prefix)
	if prefix == "" then return true end
	return str:sub(1, #prefix) == prefix
end

local function getColorNames(query)
	local q = tostring(query or ""):lower():match("^%s*(.-)%s*$") or ""
	local list = {}
	for _, n in ipairs(COLOR_ORDER) do
		if startsWith(n:lower(), q) then
			table.insert(list, n)
		end
	end
	return list
end

local function stripLeadingEmoji(label)
	local cleaned = tostring(label or ""):gsub("^[^%a%z0-9\128-\255]*%s*", "")
	return cleaned ~= "" and cleaned or tostring(label or "")
end

local function getLanguageLabels(query)
	local q = tostring(query or ""):lower():match("^%s*(.-)%s*$") or ""
	local list = {}
	for _, l in ipairs(LANGUAGES) do
		local cleanName = stripLeadingEmoji(l.Label):lower()
		if q == "" or startsWith(cleanName, q) or startsWith(l.Label:lower(), q) or startsWith(l.Code:lower(), q) then
			table.insert(list, l.Label)
		end
	end
	return list
end

local function findLanguageCode(label)
	for _, l in ipairs(LANGUAGES) do
		if l.Label == label then return l.Code end
	end
	return "en"
end

local function findLanguageLabel(code)
	for _, l in ipairs(LANGUAGES) do
		if l.Code == code then return l.Label end
	end
	return "🇬🇧 English"
end

local function setTitleSafe(obj, text)
	if not obj or type(text) ~= "string" then return end
	pcall(function()
		if type(obj) == "table" then
			if typeof(obj.SetTitle) == "function" then obj:SetTitle(text) end
			if typeof(obj.Set) == "function" then obj:Set({ Title = text }) end
			if type(obj.Title) == "string" then obj.Title = text end
			for _, field in ipairs({ "TitleLabel", "Label", "TextLabel", "Button", "Instance", "Frame", "TabButton" }) do
				local sub = obj[field]
				if typeof(sub) == "Instance" then
					if sub:IsA("TextLabel") or sub:IsA("TextButton") then
						sub.Text = text
					else
						for _, d in ipairs(sub:GetDescendants()) do
							if d:IsA("TextLabel") or d:IsA("TextButton") then d.Text = text end
						end
					end
				end
			end
		elseif typeof(obj) == "Instance" and (obj:IsA("TextLabel") or obj:IsA("TextButton")) then
			obj.Text = text
		end
	end)
end

local function setDescSafe(obj, text)
	if not obj or type(text) ~= "string" then return end
	pcall(function()
		if typeof(obj.SetDesc) == "function" then obj:SetDesc(text)
		elseif typeof(obj.Set) == "function" then obj:Set({ Desc = text }) end
	end)
end

local function setPlaceholderSafe(obj, text)
	if not obj or type(text) ~= "string" then return end
	pcall(function()
		if typeof(obj.SetPlaceholder) == "function" then obj:SetPlaceholder(text)
		elseif typeof(obj.Set) == "function" then obj:Set({ Placeholder = text }) end
	end)
end

local function setDropdownValuesSafe(dd, values, selected)
	if not dd then return end
	local safeValues = type(values) == "table" and values or {}
	pcall(function()
		if typeof(dd.Refresh) == "function" then dd:Refresh(safeValues, true)
		elseif typeof(dd.SetValues) == "function" then dd:SetValues(safeValues) end
		if selected ~= nil and table.find(safeValues, selected) then
			if typeof(dd.Select) == "function" then dd:Select(selected)
			elseif typeof(dd.Set) == "function" then dd:Set(selected) end
		end
	end)
end

local function setToggleSafe(tgl, val)
	if not tgl then return end
	pcall(function()
		if typeof(tgl.Set) == "function" then tgl:Set(val == true)
		elseif typeof(tgl.SetValue) == "function" then tgl:SetValue(val == true) end
	end)
end

local function destroySafe(item)
	if not item then return end
	pcall(function()
		if type(item) == "table" and typeof(item.Destroy) == "function" then item:Destroy()
		elseif typeof(item) == "Instance" then item:Destroy() end
	end)
end

local function applyDefaultSettingsOnly(tbl)
	local def = makeDefaultState()
	tbl.GuiColorName = def.GuiColorName
	tbl.TextColorName = def.TextColorName
	tbl.LanguageCode = def.LanguageCode
	tbl.LanguageLabel = def.LanguageLabel
	tbl.PendingLanguageCode = nil
	tbl.PendingLanguageLabel = nil
	tbl.MuteSound = false
	tbl.YourSoundEnabled = false
end

local function loadInitialState()
	local base = makeDefaultState()
	local saved = readConfigFile()
	if type(saved) == "table" then
		local autoStart = saved.AutoSaveOnStart == true
		local autoSave12 = saved.AutoSave12s == true
		local hasCustom = saved.HasCustomSave == true

		-- Gdy AutoSaveOnStart jest wylaczone, aktywny jest tryb domyslnych ustawien skryptu
		if autoStart then
			for k, v in pairs(saved) do
				if base[k] ~= nil or k == "PendingLanguageCode" or k == "PendingLanguageLabel" then
					base[k] = v
				end
			end
			base.AutoSaveOnStart = true
			base.AutoSave12s = autoSave12
			base.HasCustomSave = hasCustom
		else
			applyDefaultSettingsOnly(base)
			base.AutoSaveOnStart = false
			base.AutoSave12s = false
			base.HasCustomSave = hasCustom
			if type(saved.YourSounds) == "table" and #saved.YourSounds > 0 then
				base.YourSounds = saved.YourSounds
			end
		end

		if type(base.YourSounds) ~= "table" or #base.YourSounds == 0 then
			base.YourSounds = { { Label = "Default Chime", Url = DEFAULT_SOUND } }
		end
	end
	return base
end

local function Init(Window, WindUI)
	if type(Window) ~= "table" or typeof(Window.Tab) ~= "function" then
		return nil
	end

	local State = loadInitialState()
	EV.SettingsState = State
	EV.SavedSettings = State
	local alive = true
	local initDone = false
	local waitingForKey = false
	local connections = {}
	local uiElements = {}
	local hookedRoots = {}
	local notifGui = nil

	local function registerEl(key, el)
		uiElements[key] = el
		return el
	end

	local function track(conn)
		if conn then table.insert(connections, conn) end
		return conn
	end

	local function t(key)
		local dict = TRANSLATIONS[State.LanguageCode] or TRANSLATIONS.en
		return dict[key] or TRANSLATIONS.en[key] or key
	end

	EV.Translate = function(key) return t(key) end

	local function getSelectedSoundUrl()
		if type(State.YourSounds) == "table" then
			for _, item in ipairs(State.YourSounds) do
				if item.Label == State.SelectedSoundLabel and type(item.Url) == "string" then return item.Url end
			end
			if State.YourSounds[1] and type(State.YourSounds[1].Url) == "string" then return State.YourSounds[1].Url end
		end
		return DEFAULT_SOUND
	end

	local function playNotificationSound()
		if not alive or State.MuteSound == true then return end
		local url = State.YourSoundEnabled and getSelectedSoundUrl() or DEFAULT_SOUND
		pcall(function()
			local sound = Instance.new("Sound")
			sound.Name = "EV_NotifSound"
			sound.SoundId = url
			sound.Volume = 0.85
			sound.Parent = CoreGui
			sound:Play()
			Debris:AddItem(sound, 6)
		end)
	end

	local function showVisualPopup(titleText, bodyText)
		pcall(function()
			if not notifGui or not notifGui.Parent then
				local sg = Instance.new("ScreenGui")
				sg.Name = "EnternalVoid_Notifications"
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
			card.Name = "EV_NotifCard"
			card.Size = UDim2.fromOffset(360, 88)
			card.Position = UDim2.new(1, -376, 1, -108)
			card.BackgroundColor3 = Color3.fromRGB(22, 24, 30)
			card.BorderSizePixel = 0
			card.Parent = notifGui

			local corner = Instance.new("UICorner")
			corner.CornerRadius = UDim.new(0, 10)
			corner.Parent = card

			local stroke = Instance.new("UIStroke")
			stroke.Color = getColor3(State.GuiColorName, 0)
			stroke.Thickness = 1.6
			stroke.Parent = card

			local titleLbl = Instance.new("TextLabel")
			titleLbl.Size = UDim2.new(1, -20, 0, 24)
			titleLbl.Position = UDim2.fromOffset(12, 8)
			titleLbl.BackgroundTransparency = 1
			titleLbl.TextXAlignment = Enum.TextXAlignment.Left
			titleLbl.Font = Enum.Font.GothamBold
			titleLbl.TextSize = 14
			titleLbl.TextColor3 = getColor3(State.TextColorName, 2)
			titleLbl.Text = titleText
			titleLbl.Parent = card

			local bodyLbl = Instance.new("TextLabel")
			bodyLbl.Size = UDim2.new(1, -20, 0, 48)
			bodyLbl.Position = UDim2.fromOffset(12, 32)
			bodyLbl.BackgroundTransparency = 1
			bodyLbl.TextXAlignment = Enum.TextXAlignment.Left
			bodyLbl.TextYAlignment = Enum.TextYAlignment.Top
			bodyLbl.TextWrapped = true
			bodyLbl.Font = Enum.Font.Gotham
			bodyLbl.TextSize = 12
			bodyLbl.TextColor3 = getColor3(State.TextColorName, 2)
			bodyLbl.Text = bodyText
			bodyLbl.Parent = card

			task.delay(4.5, function()
				if card and card.Parent then
					card:Destroy()
				end
			end)
		end)
	end

	local function notifyMessage(content, customTitle)
		if not alive or type(content) ~= "string" or content == "" then return end
		if State.MuteSound ~= true then
			playNotificationSound()
		end
		local titleText = customTitle or t("ScriptName")

		if WindUI and typeof(WindUI.Notify) == "function" then
			pcall(function()
				WindUI:Notify({
					Title = titleText,
					Content = content,
					Icon = "bell",
					Duration = 4.5,
				})
			end)
		end

		showVisualPopup(titleText, content)
	end

	EV.Notify = function(content, title)
		notifyMessage(content, title)
	end
	EV.PlaySound = playNotificationSound

	local function persistNow(markCustomSave)
		if not alive then return end
		if markCustomSave then
			State.HasCustomSave = true
		end
		local payload = {}
		for k, v in pairs(State) do payload[k] = v end
		EV.SavedSettings = payload
		EV.SettingsState = State
		writeConfigFile(payload)
		PublishEV()
	end

	local function pushColorToWindUI(guiColor, textColor)
		local bgSurface = guiColor:Lerp(COLORS_MAP.Black, 0.35)

		if type(WindUI) == "table" then
			if type(WindUI.Themes) == "table" then
				for _, themeData in pairs(WindUI.Themes) do
					if type(themeData) == "table" then
						pcall(function()
							for k, v in pairs(themeData) do
								if typeof(v) == "Color3" then
									local lk = tostring(k):lower()
									if lk:find("accent") or lk:find("primary") or lk:find("theme") or lk:find("stroke") or lk:find("outline") then
										themeData[k] = guiColor
									elseif lk:find("back") or lk:find("surface") or lk:find("panel") or lk:find("sec") or lk:find("card") then
										themeData[k] = bgSurface
									elseif lk:find("text") or lk:find("title") or lk:find("label") then
										themeData[k] = textColor
									end
								end
							end
						end)
					end
				end
			end
			if typeof(WindUI.SetTheme) == "function" then
				pcall(function()
					WindUI:SetTheme("Dark")
				end)
			end
		end

		if type(Window) == "table" and type(Window.Theme) == "table" then
			pcall(function()
				for k, v in pairs(Window.Theme) do
					if typeof(v) == "Color3" then
						local lk = tostring(k):lower()
						if lk:find("accent") or lk:find("primary") or lk:find("theme") or lk:find("stroke") or lk:find("outline") then
							Window.Theme[k] = guiColor
						elseif lk:find("back") or lk:find("surface") or lk:find("panel") or lk:find("sec") or lk:find("card") then
							Window.Theme[k] = bgSurface
						elseif lk:find("text") or lk:find("title") or lk:find("label") then
							Window.Theme[k] = textColor
						end
					end
				end
			end)
		end
	end

	local function isOurGuiRoot(lc)
		if typeof(lc) ~= "Instance" or not lc:IsA("LayerCollector") then return false end
		if lc == notifGui then return false end
		local name = tostring(lc.Name)
		local blocked = {
			RobloxGui = true, TopBar = true, TopBarApp = true, Chat = true, BubbleChat = true,
			Backpack = true, PlayerList = true, EmotesMenu = true, PurchasePrompt = true,
			DevConsoleMaster = true, ThemeProvider = true,
		}
		if blocked[name] then return false end
		if name == "WindUI" or name == "EnternalVoid_WindUI" or name:find("WindUI") or name:find("Enternal") then
			return true
		end
		local matched = false
		pcall(function()
			for _, d in ipairs(lc:GetDescendants()) do
				if d:IsA("TextLabel") or d:IsA("TextButton") then
					local txt = tostring(d.Text)
					if txt:find("Enternal%-Void") or txt:find("Kolor GUI") or txt:find("GUI Color") then
						matched = true
						break
					end
				end
			end
		end)
		return matched
	end

	local function findOurWindUIRoots()
		local roots = {}
		local seen = {}

		local function tryAdd(inst)
			if typeof(inst) == "Instance" then
				local lc = inst:IsA("LayerCollector") and inst or inst:FindFirstAncestorWhichIsA("LayerCollector")
				if lc and not seen[lc] and isOurGuiRoot(lc) then
					seen[lc] = true
					table.insert(roots, lc)
				end
			end
		end

		local pg = LocalPlayer and LocalPlayer:FindFirstChildOfClass("PlayerGui")
		for _, container in ipairs({ CoreGui, pg }) do
			if container then
				pcall(function()
					for _, child in ipairs(container:GetChildren()) do
						if child:IsA("LayerCollector") then
							tryAdd(child)
						end
					end
				end)
			end
		end

		return roots
	end

	local function applyColorToSingleDesc(desc, guiColor, textColor)
		local bgSurface = guiColor:Lerp(COLORS_MAP.Black, 0.35)
		local bgElement = guiColor:Lerp(COLORS_MAP.Black, 0.18)

		if desc:IsA("TextLabel") or desc:IsA("TextButton") or desc:IsA("TextBox") then
			desc.TextColor3 = textColor
			if desc:IsA("TextButton") and desc.BackgroundTransparency < 1 then
				desc.BackgroundColor3 = bgElement
			end
		elseif desc:IsA("UIStroke") then
			desc.Color = guiColor
		elseif desc:IsA("Frame") or desc:IsA("ScrollingFrame") or desc:IsA("CanvasGroup") then
			if desc.BackgroundTransparency < 1 and desc.Size ~= UDim2.fromScale(1, 1) then
				desc.BackgroundColor3 = bgSurface
			end
		end
	end

	local function ensureRootHook(root)
		if not root or hookedRoots[root] then return end
		hookedRoots[root] = true
		track(root.DescendantAdded:Connect(function(desc)
			if not alive or not initDone then return end
			local guiColor = getColor3(State.GuiColorName, 0)
			local textColor = getColor3(State.TextColorName, 2)
			task.defer(function()
				if alive and desc and desc.Parent then
					pcall(applyColorToSingleDesc, desc, guiColor, textColor)
				end
			end)
		end))
	end

	local function applyVisualStyleAndColors()
		if not alive then return end
		local guiColor = getColor3(State.GuiColorName, 0)
		local textColor = getColor3(State.TextColorName, 2)

		pushColorToWindUI(guiColor, textColor)

		for _, root in ipairs(findOurWindUIRoots()) do
			ensureRootHook(root)
			pcall(function()
				for _, desc in ipairs(root:GetDescendants()) do
					applyColorToSingleDesc(desc, guiColor, textColor)
				end
			end)
		end
	end

	local function buildLanguageVersionGui(langCode, langLabel)
		if type(WindUI) ~= "table" or typeof(WindUI.CreateWindow) ~= "function" then return end
		if EV.LangWindow then
			destroySafe(EV.LangWindow)
			EV.LangWindow = nil
		end
		local dict = TRANSLATIONS[langCode] or TRANSLATIONS.en
		local verInfo = LANGUAGE_VERSIONS[langCode] or LANGUAGE_VERSIONS.en
		EV.ActiveLanguageVersion = verInfo.VersionTag
		PublishEV()

		local okW, langWin = pcall(function()
			return WindUI:CreateWindow({
				Title = verInfo.GuiTitle .. " [" .. verInfo.VersionTag .. "]",
				Icon = "globe",
				Author = verInfo.GuiAuthor,
				Folder = "EnternalVoid_Lang_" .. tostring(langCode),
				Size = UDim2.fromOffset(520, 320),
			})
		end)
		if okW and type(langWin) == "table" and typeof(langWin.Tab) == "function" then
			EV.LangWindow = langWin
			PublishEV()
			pcall(function()
				local lTab = langWin:Tab({ Title = dict.TabSettings, Icon = "languages", Locked = false })
				local lSec = lTab:Section({ Title = dict.SecLanguage .. " (" .. verInfo.VersionTag .. ")", Icon = "globe", Opened = true })
				lSec:Button({
					Title = langLabel .. " • " .. verInfo.VersionTag,
					Desc = dict.SeparateInfo,
					Icon = "check-circle",
					Callback = function() end,
				})
			end)
		end
	end

	local function refreshAllTexts()
		if not alive then return end
		setTitleSafe(uiElements.Tab, t("TabSettings"))
		setTitleSafe(uiElements.SecColors, t("SecColors"))
		setTitleSafe(uiElements.SearchGuiColor, t("SearchGuiColor"))
		setPlaceholderSafe(uiElements.SearchGuiColor, t("SearchPlaceholder"))
		setTitleSafe(uiElements.GuiColor, t("GuiColor"))
		setTitleSafe(uiElements.SearchTextColor, t("SearchTextColor"))
		setPlaceholderSafe(uiElements.SearchTextColor, t("SearchPlaceholder"))
		setTitleSafe(uiElements.TextColor, t("TextColor"))
		setTitleSafe(uiElements.SecLanguage, t("SecLanguage"))
		setTitleSafe(uiElements.SearchLanguage, t("SearchLanguage"))
		setPlaceholderSafe(uiElements.SearchLanguage, t("SearchPlaceholder"))
		setTitleSafe(uiElements.Language, t("Language"))
		setTitleSafe(uiElements.SecSound, t("SecSound"))
		setTitleSafe(uiElements.MuteSound, t("MuteSound"))
		setTitleSafe(uiElements.CustomSoundInput, t("CustomSoundUrl"))
		setPlaceholderSafe(uiElements.CustomSoundInput, t("CustomSoundPlaceholder"))
		setTitleSafe(uiElements.SaveSound, t("SaveSound"))
		setTitleSafe(uiElements.YourSounds, t("YourSounds"))
		setTitleSafe(uiElements.ToggleYourSound, t("ToggleYourSound"))
		setTitleSafe(uiElements.SecKeybind, t("SecKeybind"))
		if waitingForKey then
			setTitleSafe(uiElements.KeybindBtn, t("PressKeyPrompt"))
		else
			setTitleSafe(uiElements.KeybindBtn, t("KeybindBtn") .. tostring(State.ToggleKeyName))
		end
		setTitleSafe(uiElements.SecSave, t("SecSave"))
		setTitleSafe(uiElements.AutoSave12, t("AutoSave12"))
		setTitleSafe(uiElements.AutoSaveOnStart, t("AutoSaveOnStart"))
		setTitleSafe(uiElements.DeleteSavesBtn, t("DeleteSavesBtn"))
		setTitleSafe(uiElements.SecUnload, t("SecUnload"))
		setTitleSafe(uiElements.UnloadBtn, t("UnloadBtn"))
		setDescSafe(uiElements.UnloadBtn, t("UnloadDisclaimer"))
		if type(EV.OnLanguageChanged) == "function" then pcall(EV.OnLanguageChanged, State.LanguageCode) end
	end

	local function getYourSoundLabels()
		local out = {}
		for _, item in ipairs(State.YourSounds or {}) do table.insert(out, item.Label) end
		return out
	end

	local function applyMemorizedLanguageOnShutdown()
		if type(State.PendingLanguageCode) == "string" and State.PendingLanguageCode ~= "" then
			State.LanguageCode = State.PendingLanguageCode
			State.LanguageLabel = State.PendingLanguageLabel or findLanguageLabel(State.LanguageCode)
			State.PendingLanguageCode = nil
			State.PendingLanguageLabel = nil
			EV.LanguageMemory = {
				Code = State.LanguageCode,
				Label = State.LanguageLabel,
			}
			refreshAllTexts()
			buildLanguageVersionGui(State.LanguageCode, State.LanguageLabel)
			if State.AutoSave12s then
				persistNow(true)
			end
		end
	end

	local function fullUnload()
		if not alive then return end
		-- Przy zamknieciu skryptu, gdy wlaczony jest zapis co 12s, zapisuje ostatni stan
		if State.AutoSave12s then
			persistNow(true)
		end
		applyMemorizedLanguageOnShutdown()
		alive = false
		for _, conn in ipairs(connections) do
			pcall(function() if conn and typeof(conn.Disconnect) == "function" then conn:Disconnect() end end)
		end
		table.clear(connections)
		if notifGui then destroySafe(notifGui); notifGui = nil end
		if type(EV.ActiveFeatures) == "table" then
			for key, feat in pairs(EV.ActiveFeatures) do destroySafe(feat); EV.ActiveFeatures[key] = nil end
		end
		if EV.LangWindow then destroySafe(EV.LangWindow); EV.LangWindow = nil end
		destroySafe(Window)
		if EV.Window == Window then EV.Window = nil end
		EV.Tabs.settings = nil
		EV.TabRegistry.TabSettings = nil
		EV.Modules.settings = nil
		EV.ActiveUnload = nil
		PublishEV()
	end

	EV.ActiveUnload = fullUnload

	local Tab = registerEl("Tab", Window:Tab({ Title = t("TabSettings"), Icon = "settings", Locked = false }))
	EV.Tabs.settings = Tab
	EV.TabRegistry.TabSettings = Tab

	-- 1. Kolory GUI i liter (40 kolorow + Rainbow) + wyszukiwarka (zaczyna sie na wpisywana litere)
	local SecColors = registerEl("SecColors", Tab:Section({ Title = t("SecColors"), Icon = "palette", Opened = true }))
	local GuiColorDropdown, TextColorDropdown

	registerEl("SearchGuiColor", SecColors:Input({
		Title = t("SearchGuiColor"), Icon = "search", Placeholder = t("SearchPlaceholder"), Value = "",
		Callback = function(txt)
			if not alive then return end
			setDropdownValuesSafe(GuiColorDropdown, getColorNames(txt), State.GuiColorName)
		end,
	}))

	GuiColorDropdown = registerEl("GuiColor", SecColors:Dropdown({
		Title = t("GuiColor"), Icon = "droplet", Values = getColorNames(""), Value = State.GuiColorName,
		Callback = function(val)
			if not alive or not initDone then return end
			if type(val) == "table" then val = val[1] end
			if type(val) == "string" and val ~= "" then
				State.GuiColorName = val
				applyVisualStyleAndColors()
				if State.AutoSave12s then persistNow(true) end
			end
		end,
	}))

	registerEl("SearchTextColor", SecColors:Input({
		Title = t("SearchTextColor"), Icon = "search", Placeholder = t("SearchPlaceholder"), Value = "",
		Callback = function(txt)
			if not alive then return end
			setDropdownValuesSafe(TextColorDropdown, getColorNames(txt), State.TextColorName)
		end,
	}))

	TextColorDropdown = registerEl("TextColor", SecColors:Dropdown({
		Title = t("TextColor"), Icon = "type", Values = getColorNames(""), Value = State.TextColorName,
		Callback = function(val)
			if not alive or not initDone then return end
			if type(val) == "table" then val = val[1] end
			if type(val) == "string" and val ~= "" then
				State.TextColorName = val
				applyVisualStyleAndColors()
				if State.AutoSave12s then persistNow(true) end
			end
		end,
	}))

	-- 2. Jezyki (20 jezykow) + wyszukiwarka (zaczyna sie na wpisywana litere)
	local SecLanguage = registerEl("SecLanguage", Tab:Section({ Title = t("SecLanguage"), Icon = "languages", Opened = true }))
	local LanguageDropdown

	registerEl("SearchLanguage", SecLanguage:Input({
		Title = t("SearchLanguage"), Icon = "search", Placeholder = t("SearchPlaceholder"), Value = "",
		Callback = function(txt)
			if not alive then return end
			setDropdownValuesSafe(LanguageDropdown, getLanguageLabels(txt), State.LanguageLabel)
		end,
	}))

	LanguageDropdown = registerEl("Language", SecLanguage:Dropdown({
		Title = t("Language"), Icon = "globe", Values = getLanguageLabels(""), Value = State.LanguageLabel,
		Callback = function(val)
			if not alive or not initDone then return end
			if type(val) == "table" then val = val[1] end
			if type(val) == "string" and val ~= "" then
				local clickedCode = findLanguageCode(val)
				State.PendingLanguageCode = clickedCode
				State.PendingLanguageLabel = val
				EV.LanguageMemory = {
					Code = clickedCode,
					Label = val,
				}
				if State.AutoSave12s then
					persistNow(true)
				end
				notifyMessage(t("LanguageRestartNotice"), val)
			end
		end,
	}))

	-- 3. Dzwieki powiadomien + wyciszanie dzwieku + wlasne dzwieki
	local SecSound = registerEl("SecSound", Tab:Section({ Title = t("SecSound"), Icon = "volume-2", Opened = true }))

	registerEl("MuteSound", SecSound:Toggle({
		Title = t("MuteSound"), Icon = "volume-x", Value = State.MuteSound == true,
		Callback = function(v)
			if not alive or not initDone then return end
			State.MuteSound = v == true
			if State.AutoSave12s then persistNow(true) end
		end,
	}))

	registerEl("CustomSoundInput", SecSound:Input({
		Title = t("CustomSoundUrl"), Icon = "link", Placeholder = t("CustomSoundPlaceholder"), Value = tostring(State.CustomSoundInput or ""),
		Callback = function(txt)
			if not alive then return end
			State.CustomSoundInput = tostring(txt or "")
		end,
	}))

	local YourSoundsDropdown

	registerEl("SaveSound", SecSound:Button({
		Title = t("SaveSound"), Icon = "plus-circle",
		Callback = function()
			if not alive then return end
			local norm = normalizeSoundUrl(State.CustomSoundInput)
			if not norm then return end
			local idx = #State.YourSounds + 1
			local label = "Sound #" .. tostring(idx) .. " (" .. norm .. ")"
			table.insert(State.YourSounds, { Label = label, Url = norm })
			State.SelectedSoundLabel = label
			setDropdownValuesSafe(YourSoundsDropdown, getYourSoundLabels(), label)
			if State.AutoSave12s then persistNow(true) end
			playNotificationSound()
		end,
	}))

	YourSoundsDropdown = registerEl("YourSounds", SecSound:Dropdown({
		Title = t("YourSounds"), Icon = "list-music", Values = getYourSoundLabels(), Value = State.SelectedSoundLabel,
		Callback = function(val)
			if not alive or not initDone then return end
			if type(val) == "table" then val = val[1] end
			if type(val) == "string" and val ~= "" then
				State.SelectedSoundLabel = val
				if State.AutoSave12s then persistNow(true) end
				playNotificationSound()
			end
		end,
	}))

	registerEl("ToggleYourSound", SecSound:Toggle({
		Title = t("ToggleYourSound"), Icon = "music", Value = State.YourSoundEnabled == true,
		Callback = function(v)
			if not alive or not initDone then return end
			State.YourSoundEnabled = v == true
			if State.AutoSave12s then persistNow(true) end
			playNotificationSound()
		end,
	}))

	-- 4. Klawisz otwierania i zamykania panelu
	local SecKeybind = registerEl("SecKeybind", Tab:Section({ Title = t("SecKeybind"), Icon = "keyboard", Opened = true }))

	registerEl("KeybindBtn", SecKeybind:Button({
		Title = t("KeybindBtn") .. tostring(State.ToggleKeyName), Icon = "command",
		Callback = function()
			if not alive then return end
			waitingForKey = true
			setTitleSafe(uiElements.KeybindBtn, t("PressKeyPrompt"))
		end,
	}))

	track(UserInputService.InputBegan:Connect(function(input, processed)
		if not alive or not initDone then return end

		if waitingForKey then
			if input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.MouseButton2 then
				return
			end
			if input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode ~= Enum.KeyCode.Unknown then
				waitingForKey = false
				State.ToggleKeyName = input.KeyCode.Name
				setTitleSafe(uiElements.KeybindBtn, t("KeybindBtn") .. tostring(State.ToggleKeyName))
				if State.AutoSave12s then persistNow(true) end
			end
			return
		end

		if processed then return end
		local kc = Enum.KeyCode[tostring(State.ToggleKeyName or "RightShift")]
		if kc and input.KeyCode == kc then
			pcall(function()
				if type(Window) == "table" and typeof(Window.Toggle) == "function" then
					Window:Toggle()
				end
			end)
		end
	end))

	-- 5. Zapisy skryptu
	local SecSave = registerEl("SecSave", Tab:Section({ Title = t("SecSave"), Icon = "save", Opened = true }))

	registerEl("AutoSave12", SecSave:Toggle({
		Title = t("AutoSave12"), Icon = "timer", Value = State.AutoSave12s == true,
		Callback = function(v)
			if not alive or not initDone then return end
			State.AutoSave12s = v == true
			if State.AutoSave12s then
				persistNow(true)
			else
				persistNow(false)
			end
		end,
	}))

	registerEl("AutoSaveOnStart", SecSave:Toggle({
		Title = t("AutoSaveOnStart"), Icon = "refresh-cw", Value = State.AutoSaveOnStart == true,
		Callback = function(v)
			if not alive or not initDone then return end
			if v == true then
				local saved = readConfigFile()
				local hasSave = (type(saved) == "table" and saved.HasCustomSave == true) or (State.HasCustomSave == true)
				if not hasSave then
					notifyMessage(t("NoSavedSettingsNotice"), t("SecSave"))
					State.AutoSaveOnStart = false
					setToggleSafe(uiElements.AutoSaveOnStart, false)
					persistNow(false)
					return
				end

				State.AutoSaveOnStart = true
				if type(saved) == "table" then
					for k, val in pairs(saved) do
						if k ~= "AutoSaveOnStart" and (State[k] ~= nil or k == "PendingLanguageCode" or k == "PendingLanguageLabel") then
							State[k] = val
						end
					end
					State.AutoSaveOnStart = true
				end
				refreshAllTexts()
				setDropdownValuesSafe(GuiColorDropdown, getColorNames(""), State.GuiColorName)
				setDropdownValuesSafe(TextColorDropdown, getColorNames(""), State.TextColorName)
				setDropdownValuesSafe(LanguageDropdown, getLanguageLabels(""), State.LanguageLabel)
				setToggleSafe(uiElements.MuteSound, State.MuteSound == true)
				setToggleSafe(uiElements.ToggleYourSound, State.YourSoundEnabled == true)
				applyVisualStyleAndColors()
				persistNow(false)
			else
				-- Wylaczenie auto-uruchomienia zapisu przywraca tryb domyslnych ustawien skryptu
				State.AutoSaveOnStart = false
				applyDefaultSettingsOnly(State)
				refreshAllTexts()
				setDropdownValuesSafe(GuiColorDropdown, getColorNames(""), State.GuiColorName)
				setDropdownValuesSafe(TextColorDropdown, getColorNames(""), State.TextColorName)
				setDropdownValuesSafe(LanguageDropdown, getLanguageLabels(""), State.LanguageLabel)
				setToggleSafe(uiElements.MuteSound, false)
				setToggleSafe(uiElements.ToggleYourSound, false)
				applyVisualStyleAndColors()
				persistNow(false)
			end
		end,
	}))

	registerEl("DeleteSavesBtn", SecSave:Button({
		Title = t("DeleteSavesBtn"), Icon = "trash",
		Callback = function()
			if not alive then return end
			deleteConfigFile()
			EV.SavedSettings = nil
			EV.LanguageMemory = nil
			local fresh = makeDefaultState()
			for k, val in pairs(fresh) do
				State[k] = val
			end
			setToggleSafe(uiElements.AutoSave12, false)
			setToggleSafe(uiElements.AutoSaveOnStart, false)
			setToggleSafe(uiElements.MuteSound, false)
			setToggleSafe(uiElements.ToggleYourSound, false)
			refreshAllTexts()
			setDropdownValuesSafe(GuiColorDropdown, getColorNames(""), State.GuiColorName)
			setDropdownValuesSafe(TextColorDropdown, getColorNames(""), State.TextColorName)
			setDropdownValuesSafe(LanguageDropdown, getLanguageLabels(""), State.LanguageLabel)
			applyVisualStyleAndColors()
			PublishEV()
			notifyMessage(t("SavesDeletedNotice"), t("SecSave"))
		end,
	}))

	-- 6. Rozladuj skrypt Enternal-Void
	local SecUnload = registerEl("SecUnload", Tab:Section({ Title = t("SecUnload"), Icon = "power", Opened = true }))

	registerEl("UnloadBtn", SecUnload:Button({
		Title = t("UnloadBtn"), Desc = t("UnloadDisclaimer"), Icon = "trash-2",
		Callback = function()
			fullUnload()
		end,
	}))

	task.spawn(function()
		while alive do
			task.wait(0.08)
			if not alive then break end
			if State.GuiColorName == "Rainbow" or State.TextColorName == "Rainbow" then
				applyVisualStyleAndColors()
			end
		end
	end)

	task.spawn(function()
		while alive do
			task.wait(12)
			if not alive then break end
			if State.AutoSave12s then persistNow(true) end
		end
	end)

	refreshAllTexts()
	applyVisualStyleAndColors()
	initDone = true

	local api = {
		Tab = Tab,
		State = State,
		Colors = COLORS_MAP,
		LanguageVersions = LANGUAGE_VERSIONS,
		Unload = fullUnload,
		RefreshLanguage = refreshAllTexts,
		ApplyStyle = applyVisualStyleAndColors,
	}
	EV.Modules.settings = api
	PublishEV()
	return api
end

return {
	Init = Init,
	Build = Init,
}
