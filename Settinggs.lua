local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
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
	Black      = Color3.fromRGB(5, 5, 7),
	White      = Color3.fromRGB(195, 200, 208),
	Red        = Color3.fromRGB(130, 18, 34),
	Orange     = Color3.fromRGB(135, 54, 10),
	Gold       = Color3.fromRGB(130, 96, 18),
	Yellow     = Color3.fromRGB(145, 132, 16),
	Lime       = Color3.fromRGB(82, 125, 8),
	Green      = Color3.fromRGB(18, 95, 28),
	Mint       = Color3.fromRGB(10, 105, 72),
	Turquoise  = Color3.fromRGB(10, 95, 92),
	Cyan       = Color3.fromRGB(10, 86, 110),
	Blue       = Color3.fromRGB(18, 52, 118),
	Navy       = Color3.fromRGB(20, 22, 105),
	Purple     = Color3.fromRGB(56, 18, 115),
	Violet     = Color3.fromRGB(86, 14, 118),
	Pink       = Color3.fromRGB(115, 16, 88),
	Magenta    = Color3.fromRGB(115, 8, 54),
	Coral      = Color3.fromRGB(125, 36, 36),
	Brown      = Color3.fromRGB(78, 40, 20),
	Gray       = Color3.fromRGB(54, 57, 64),

	Crimson    = Color3.fromRGB(112, 14, 28),
	Ruby       = Color3.fromRGB(122, 16, 48),
	Burgundy   = Color3.fromRGB(92, 12, 26),
	Amber      = Color3.fromRGB(138, 76, 12),
	Ochre      = Color3.fromRGB(124, 88, 22),
	Olive      = Color3.fromRGB(72, 92, 20),
	Emerald    = Color3.fromRGB(14, 102, 46),
	Jade       = Color3.fromRGB(16, 98, 66),
	Teal       = Color3.fromRGB(12, 88, 96),
	Cobalt     = Color3.fromRGB(20, 62, 124),
	Sapphire   = Color3.fromRGB(22, 42, 112),
	Indigo     = Color3.fromRGB(44, 24, 114),
	Amethyst   = Color3.fromRGB(76, 28, 118),
	Plum       = Color3.fromRGB(92, 22, 94),
	Rose       = Color3.fromRGB(124, 34, 66),
	Salmon     = Color3.fromRGB(132, 56, 52),
	Bronze     = Color3.fromRGB(96, 56, 24),
	Slate      = Color3.fromRGB(44, 54, 68),
	Charcoal   = Color3.fromRGB(28, 30, 36),
	Silver     = Color3.fromRGB(158, 164, 174),

	Mahogany   = Color3.fromRGB(84, 24, 22),
	Copper     = Color3.fromRGB(132, 68, 28),
	Chartreuse = Color3.fromRGB(106, 126, 16),
	Cerulean   = Color3.fromRGB(16, 78, 116),
	Mauve      = Color3.fromRGB(102, 52, 94),

	Rainbow    = Color3.fromRGB(130, 18, 34),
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
	"Mahogany", "Copper", "Chartreuse", "Cerulean", "Mauve",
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
	{ Label = "🇸🇦 العربية", Code = "ar" },
	{ Label = "🇮🇳 हिन्दी", Code = "hi" },
	{ Label = "🇨🇳 中文", Code = "zh" },
	{ Label = "🇮🇩 Bahasa Indonesia", Code = "id" },
	{ Label = "🇻🇳 Tiếng Việt", Code = "vi" },
	{ Label = "🇹🇭 ไทย", Code = "th" },
	{ Label = "🇬🇷 Ελληνικά", Code = "el" },
	{ Label = "🇮🇱 עברית", Code = "he" },
	{ Label = "🇧🇬 Български", Code = "bg" },
	{ Label = "🇭🇷 Hrvatski", Code = "hr" },
	{ Label = "🇱🇹 Lietuvių", Code = "lt" },
}

local LANGUAGE_VERSIONS = {}
for _, lang in ipairs(LANGUAGES) do
	local upperCode = string.upper(lang.Code)
	LANGUAGE_VERSIONS[lang.Code] = {
		VersionTag = "v1.0-" .. upperCode,
		GuiTitle = "Enternal-Void [" .. upperCode .. " Edition]",
		GuiAuthor = "99 Nights • " .. lang.Label .. " GUI",
	}
end

local BASE_TRANSLATIONS = {
	en = {
		ScriptName = "Enternal-Void", TabSettings = "Settings", SecColors = "GUI Colors", SecSound = "Notification Sounds",
		SecKeybind = "Toggle Keybind", SecLanguage = "Language (31) & Language GUI", SecSave = "Save & Load", SecUnload = "Script Control",
		GuiColor = "GUI Color (45 + Rainbow)", TextColor = "Text Color (45 + Rainbow)",
		MuteSound = "Mute Notification Sound", CustomSoundUrl = "Custom Sound URL or ID",
		CustomSoundPlaceholder = "Paste asset/audio link or ID...", SaveSound = "Save Sound to Your Sounds",
		YourSounds = "Your Sounds", ToggleYourSound = "Enable Your Selected Sound", KeybindBtn = "Toggle Key: ",
		PressKeyPrompt = "Press any key (LMB/RMB blocked)...", Language = "Language (31)",
		LanguageRestartNotice = "Restart the Enternal-Void script to apply the language change. Saved in memory until unload.",
		AutoSave12 = "Save Script Every 12s", RunSaveBtn = "Run Saved Settings", SaveLoadedNotice = "Saved settings loaded.",
		DeleteSavesBtn = "Delete All Saves",
		NoSavedSettingsNotice = "Enable 'Save Script Every 12s' and create your own script settings first — it will be saved automatically.",
		SavesDeletedNotice = "All script saves have been deleted. Default settings restored.",
		UnloadBtn = "Unload Script Enternal-Void",
		UnloadDisclaimer = "after unloading the script all features will be turned off automatically, but don't worry if you had auto-save enabled your script setting will be remembered and on the next launch of the script through your executor you can load it with the button :>",
		SeparateInfo = "Language GUI active for this language version.",
	},
	pl = {
		ScriptName = "Enternal-Void", TabSettings = "Ustawienia", SecColors = "Kolory GUI", SecSound = "Dźwięki powiadomień",
		SecKeybind = "Klawisz otwierania i zamykania", SecLanguage = "Język (31) i GUI językowe", SecSave = "Zapisy skryptu", SecUnload = "Zarządzanie skryptem",
		GuiColor = "Kolor GUI (45 + Rainbow)", TextColor = "Kolor liter (45 + Rainbow)",
		MuteSound = "Wycisz dźwięk powiadomień", CustomSoundUrl = "Własny link URL lub ID dźwięku",
		CustomSoundPlaceholder = "Wklej link URL / ID dźwięku...", SaveSound = "Zapisz dźwięk do Twoje dźwięki",
		YourSounds = "Twoje dźwięki", ToggleYourSound = "Włącz wybrany dźwięk", KeybindBtn = "Klawisz panelu: ",
		PressKeyPrompt = "Wciśnij klawisz (LPM/PPM zablokowane)...", Language = "Język (31)",
		LanguageRestartNotice = "Zrestartuj skrypt Enternal-Void, aby zmienić język. Wybór jest zapamiętany i zastosuje się przy ponownym uruchomieniu skryptu.",
		AutoSave12 = "Zapis co 12s", RunSaveBtn = "Uruchom zapis", SaveLoadedNotice = "Wczytano zapisane ustawienia.",
		DeleteSavesBtn = "Usuwanie zapisów",
		NoSavedSettingsNotice = "Włącz toggle 'Zapis co 12s' i utwórz własne ustawienia skryptu — wtedy się zapamiętają.",
		SavesDeletedNotice = "Wszystkie zapisy skryptu zostały usunięte. Przywrócono ustawienia domyślne.",
		UnloadBtn = "Rozładuj skrypt Enternal-Void",
		UnloadDisclaimer = "po rozładowaniu skryptu wszystkie funkcje zostaną wyłączone samodzielnie, ale spokojnie — jeżeli miałeś włączony autozapis, twoje ustawienie skryptu się zapamięta i przy następnym uruchomieniu skryptu przez swój executor możesz je uruchomić przyciskiem :>",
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

local function getColorNames()
	local list = {}
	for _, n in ipairs(COLOR_ORDER) do
		table.insert(list, n)
	end
	return list
end

local function getLanguageLabels()
	local list = {}
	for _, l in ipairs(LANGUAGES) do
		table.insert(list, l.Label)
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

local function resolvePendingOrSavedLanguage(base, saved)
	local lastClicked = type(EV.LastClickedLanguage) == "table" and EV.LastClickedLanguage or nil
	local mem = type(EV.LanguageMemory) == "table" and EV.LanguageMemory or nil

	local nextCode = (type(saved) == "table" and saved.PendingLanguageCode)
		or (lastClicked and lastClicked.Code)
		or (mem and mem.PendingCode)
		or nil

	local nextLabel = (type(saved) == "table" and saved.PendingLanguageLabel)
		or (lastClicked and lastClicked.Label)
		or (mem and mem.PendingLabel)
		or nil

	if type(nextCode) == "string" and nextCode ~= "" then
		base.LanguageCode = nextCode
		base.LanguageLabel = nextLabel or findLanguageLabel(nextCode)
		base.PendingLanguageCode = nil
		base.PendingLanguageLabel = nil
		EV.LastClickedLanguage = nil
		EV.LanguageMemory = {
			Code = base.LanguageCode,
			Label = base.LanguageLabel,
		}
		return true
	end

	if type(saved) == "table" and type(saved.LanguageCode) == "string" and saved.LanguageCode ~= "" then
		base.LanguageCode = saved.LanguageCode
		base.LanguageLabel = saved.LanguageLabel or findLanguageLabel(saved.LanguageCode)
		return false
	end

	if mem and type(mem.Code) == "string" and mem.Code ~= "" then
		base.LanguageCode = mem.Code
		base.LanguageLabel = mem.Label or findLanguageLabel(mem.Code)
	end

	return false
end

local function loadInitialState()
	local base = makeDefaultState()
	local saved = readConfigFile()
	local appliedPending = false

	if type(saved) == "table" then
		base.HasCustomSave = saved.HasCustomSave == true
		if type(saved.GuiColorName) == "string" and COLORS_MAP[saved.GuiColorName] then
			base.GuiColorName = saved.GuiColorName
		end
		if type(saved.TextColorName) == "string" and COLORS_MAP[saved.TextColorName] then
			base.TextColorName = saved.TextColorName
		end
		if type(saved.YourSounds) == "table" and #saved.YourSounds > 0 then
			base.YourSounds = saved.YourSounds
		end
		if type(saved.SelectedSoundLabel) == "string" and saved.SelectedSoundLabel ~= "" then
			base.SelectedSoundLabel = saved.SelectedSoundLabel
		end
		if type(saved.ToggleKeyName) == "string" and saved.ToggleKeyName ~= "" then
			base.ToggleKeyName = saved.ToggleKeyName
		end
		appliedPending = resolvePendingOrSavedLanguage(base, saved)
	else
		appliedPending = resolvePendingOrSavedLanguage(base, nil)
	end

	base.AutoSave12s = false
	base.MuteSound = false
	base.YourSoundEnabled = false

	return base, appliedPending
end

local function createFallbackTab(Window, titleText)
	local tabObj = {}
	function tabObj:Section(opts)
		local secObj = {}
		function secObj:Dropdown(dOpts)
			local dd = { Value = dOpts and dOpts.Value }
			function dd:Refresh() end
			function dd:SetValues() end
			function dd:Select(v) self.Value = v end
			function dd:Set(v) self.Value = v end
			return dd
		end
		function secObj:Toggle(tOpts)
			local tgl = { Value = false }
			function tgl:Set(v) self.Value = v == true end
			function tgl:SetValue(v) self.Value = v == true end
			return tgl
		end
		function secObj:Input(iOpts)
			return { Value = iOpts and iOpts.Value or "" }
		end
		function secObj:Button(bOpts)
			return { Title = bOpts and bOpts.Title or "" }
		end
		return secObj
	end
	return tabObj
end

local function resolveSettingsTab(Window, titleText)
	for _, methodName in ipairs({ "Tab", "AddTab", "CreateTab" }) do
		local fn = Window[methodName]
		if typeof(fn) == "function" then
			local ok, res = pcall(fn, Window, { Title = titleText, Icon = "settings", Locked = false })
			if ok and res then
				return res
			end
		end
	end
	return createFallbackTab(Window, titleText)
end

local function Init(Window, WindUI, SignalAPI)
	if type(Window) ~= "table" then
		return nil
	end

	local State, appliedPendingLanguage = loadInitialState()
	EV.SettingsState = State
	EV.SavedSettings = State
	EV.Window = Window
	local alive = true
	local initDone = false
	local waitingForKey = false
	local closePromptArmed = false
	local connections = {}
	local uiElements = {}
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
		payload.AutoSave12s = false
		payload.MuteSound = false
		payload.YourSoundEnabled = false
		EV.SavedSettings = payload
		EV.SettingsState = State
		writeConfigFile(payload)
		PublishEV()
	end

	local function applyWindUITheme(guiColor, textColor)
		if type(WindUI) ~= "table" then return end
		local bgSurface = guiColor:Lerp(COLORS_MAP.Black, 0.35)
		local themeName = "EV_DynamicTheme"

		pcall(function()
			if typeof(WindUI.AddTheme) == "function" then
				WindUI:AddTheme({
					Name = themeName,
					Accent = guiColor,
					Background = bgSurface,
					Outline = guiColor,
					Text = textColor,
					Placeholder = textColor:Lerp(COLORS_MAP.Black, 0.35),
				})
			end
			if typeof(WindUI.SetTheme) == "function" then
				WindUI:SetTheme(themeName)
			end
		end)
	end

	local function getWindowGuiRoot()
		if type(Window) == "table" then
			for _, fieldName in ipairs({ "Gui", "ScreenGui", "Root", "MainFrame", "Frame", "Instance", "Window" }) do
				local candidate = Window[fieldName]
				if typeof(candidate) == "Instance" then
					local sg = candidate:FindFirstAncestorOfClass("ScreenGui")
					return sg or candidate
				end
			end
		elseif typeof(Window) == "Instance" then
			local sg = Window:FindFirstAncestorOfClass("ScreenGui")
			return sg or Window
		end

		local pg = LocalPlayer and LocalPlayer:FindFirstChildOfClass("PlayerGui")
		for _, container in ipairs({ CoreGui, pg }) do
			if container then
				for _, child in ipairs(container:GetChildren()) do
					if child:IsA("ScreenGui") and child ~= notifGui and child.Name ~= "RobloxGui" then
						for _, desc in ipairs(child:GetDescendants()) do
							if desc:IsA("TextLabel") and (desc.Text == t("TabSettings") or desc.Text == "Enternal-Void") then
								return child
							end
						end
					end
				end
			end
		end

		return nil
	end

	local function applyColorToGuiRoot(root, guiColor, textColor, bgSurface, bgElement)
		if not root or root == notifGui then return end
		pcall(function()
			for _, desc in ipairs(root:GetDescendants()) do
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
		end)
	end

	local function applyVisualStyleAndColors(fullDescScan)
		if not alive or not initDone then return end
		local guiColor = getColor3(State.GuiColorName, 0)
		local textColor = getColor3(State.TextColorName, 2)
		local bgSurface = guiColor:Lerp(COLORS_MAP.Black, 0.35)
		local bgElement = guiColor:Lerp(COLORS_MAP.Black, 0.18)

		applyWindUITheme(guiColor, textColor)

		if fullDescScan then
			local root = getWindowGuiRoot()
			if root then
				applyColorToGuiRoot(root, guiColor, textColor, bgSurface, bgElement)
			end
		end
	end

	local function centerDialogGui(inst)
		if not alive or not inst or not inst.Parent then return end
		pcall(function()
			local targetFrame = nil
			if inst:IsA("Frame") or inst:IsA("CanvasGroup") or inst:IsA("ImageLabel") then
				targetFrame = inst
			else
				targetFrame = inst:FindFirstAncestorWhichIsA("Frame")
					or inst:FindFirstAncestorWhichIsA("CanvasGroup")
					or inst:FindFirstChildOfClass("Frame")
			end
			if targetFrame and targetFrame.Parent and targetFrame.Size ~= UDim2.fromScale(1, 1) then
				targetFrame.AnchorPoint = Vector2.new(0.5, 0.5)
				targetFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
				task.defer(function()
					if alive and targetFrame and targetFrame.Parent and targetFrame.Size ~= UDim2.fromScale(1, 1) then
						targetFrame.AnchorPoint = Vector2.new(0.5, 0.5)
						targetFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
					end
				end)
			end
		end)
	end

	local function refreshAllTexts()
		if not alive then return end
		setTitleSafe(uiElements.Tab, t("TabSettings"))
		setTitleSafe(uiElements.SecColors, t("SecColors"))
		setTitleSafe(uiElements.GuiColor, t("GuiColor"))
		setTitleSafe(uiElements.TextColor, t("TextColor"))
		setTitleSafe(uiElements.SecLanguage, t("SecLanguage"))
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
		setTitleSafe(uiElements.RunSaveBtn, t("RunSaveBtn"))
		setTitleSafe(uiElements.DeleteSavesBtn, t("DeleteSavesBtn"))
		setTitleSafe(uiElements.SecUnload, t("SecUnload"))
		setTitleSafe(uiElements.UnloadBtn, t("UnloadBtn"))
		setDescSafe(uiElements.UnloadBtn, t("UnloadDisclaimer"))
		if type(EV.OnLanguageChanged) == "function" then pcall(EV.OnLanguageChanged, State.LanguageCode) end
	end

	local function forceAllTogglesOff()
		State.MuteSound = false
		State.YourSoundEnabled = false
		State.AutoSave12s = false
		setToggleSafe(uiElements.MuteSound, false)
		setToggleSafe(uiElements.ToggleYourSound, false)
		setToggleSafe(uiElements.AutoSave12, false)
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
			EV.LastClickedLanguage = nil
			EV.LanguageMemory = {
				Code = State.LanguageCode,
				Label = State.LanguageLabel,
			}
			refreshAllTexts()
			persistNow(true)
		end
	end

	local function fullUnload()
		if not alive then return end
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
		local root = getWindowGuiRoot()
		if root then destroySafe(root) end
		destroySafe(Window)
		if EV.Window == Window then EV.Window = nil end
		GlobalEnv.EV_Window = nil
		_G.EV_Window = nil
		EV.Tabs.settings = nil
		EV.TabRegistry.TabSettings = nil
		EV.Modules.settings = nil
		EV.ActiveUnload = nil
		PublishEV()
	end

	local activeApi = SignalAPI or GlobalEnv.EV_SignalAPI or EV.SignalAPI
	if type(activeApi) == "table" and type(activeApi.OnScriptDisabled) == "function" then
		activeApi.OnScriptDisabled(function()
			fullUnload()
		end)
	elseif type(EV.OnScriptDisabled) == "function" then
		EV.OnScriptDisabled(function()
			fullUnload()
		end)
	end

	EV.ActiveUnload = fullUnload

	local function isCloseTrigger(btn)
		if not btn or not (btn:IsA("TextButton") or btn:IsA("ImageButton")) then return false end
		local nameLower = tostring(btn.Name or ""):lower()
		if nameLower == "close" or nameLower:find("close") or nameLower:find("exit") then
			return true
		end
		if btn:IsA("TextButton") then
			local txt = tostring(btn.Text or ""):lower():gsub("%s+", "")
			if txt == "x" or txt == "×" or txt == "✕" then
				return true
			end
		end
		return false
	end

	local function hookClosePromptWatcher(root)
		if not root then return end
		track(root.DescendantAdded:Connect(function(desc)
			if not alive then return end
			if desc:IsA("TextButton") or desc:IsA("ImageButton") then
				track(desc.MouseButton1Click:Connect(function()
					if isCloseTrigger(desc) then
						closePromptArmed = true
						task.delay(0.2, function()
							if alive then
								fullUnload()
							end
						end)
					end
				end))
			end

			task.defer(function()
				if not alive or not desc or not desc.Parent then return end
				if desc:IsA("TextLabel") or desc:IsA("TextButton") then
					local txt = tostring(desc.Text or ""):lower()
					local isCloseQuestion = txt:find("close") or txt:find("exit") or txt:find("unload")
						or txt:find("zamkn") or txt:find("wyj") or txt:find("pewn") or txt:find("sure") or txt:find("confirm")
					if closePromptArmed or isCloseQuestion then
						local modal = desc:FindFirstAncestorWhichIsA("CanvasGroup")
							or desc:FindFirstAncestorWhichIsA("Frame")
						if modal and modal.Size ~= UDim2.fromScale(1, 1) then
							centerDialogGui(modal)
							if isCloseQuestion then
								closePromptArmed = false
							end
						end
					end
				elseif closePromptArmed and (desc:IsA("Frame") or desc:IsA("CanvasGroup")) then
					if desc.Size ~= UDim2.fromScale(1, 1) then
						centerDialogGui(desc)
					end
				end
			end)
		end))
	end

	local Tab = registerEl("Tab", resolveSettingsTab(Window, t("TabSettings")))
	EV.Tabs.settings = Tab
	EV.TabRegistry.TabSettings = Tab

	local SecColors = registerEl("SecColors", Tab:Section({ Title = t("SecColors"), Icon = "palette", Opened = true }))
	local GuiColorDropdown, TextColorDropdown

	GuiColorDropdown = registerEl("GuiColor", SecColors:Dropdown({
		Title = t("GuiColor"), Icon = "droplet", Values = getColorNames(), Value = State.GuiColorName,
		Callback = function(val)
			if not alive or not initDone then return end
			if type(val) == "table" then val = val[1] end
			if type(val) == "string" and val ~= "" then
				State.GuiColorName = val
				applyVisualStyleAndColors(true)
				if State.AutoSave12s then persistNow(true) end
			end
		end,
	}))

	TextColorDropdown = registerEl("TextColor", SecColors:Dropdown({
		Title = t("TextColor"), Icon = "type", Values = getColorNames(), Value = State.TextColorName,
		Callback = function(val)
			if not alive or not initDone then return end
			if type(val) == "table" then val = val[1] end
			if type(val) == "string" and val ~= "" then
				State.TextColorName = val
				applyVisualStyleAndColors(true)
				if State.AutoSave12s then persistNow(true) end
			end
		end,
	}))

	local SecLanguage = registerEl("SecLanguage", Tab:Section({ Title = t("SecLanguage"), Icon = "languages", Opened = true }))
	local LanguageDropdown

	LanguageDropdown = registerEl("Language", SecLanguage:Dropdown({
		Title = t("Language"), Icon = "globe", Values = getLanguageLabels(), Value = State.LanguageLabel,
		Callback = function(val)
			if not alive or not initDone then return end
			if type(val) == "table" then val = val[1] end
			if type(val) == "string" and val ~= "" then
				local clickedCode = findLanguageCode(val)
				State.PendingLanguageCode = clickedCode
				State.PendingLanguageLabel = val

				EV.LastClickedLanguage = {
					Code = clickedCode,
					Label = val,
					ClickedAt = os.time(),
				}
				EV.LanguageMemory = {
					Code = State.LanguageCode,
					Label = State.LanguageLabel,
					PendingCode = clickedCode,
					PendingLabel = val,
				}

				persistNow(true)
				notifyMessage(t("LanguageRestartNotice"), val)
			end
		end,
	}))

	local SecSound = registerEl("SecSound", Tab:Section({ Title = t("SecSound"), Icon = "volume-2", Opened = true }))

	registerEl("MuteSound", SecSound:Toggle({
		Title = t("MuteSound"), Icon = "volume-x", Value = false,
		Callback = function(v)
			if not alive or not initDone then return end
			State.MuteSound = v == true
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
			persistNow(true)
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
		Title = t("ToggleYourSound"), Icon = "music", Value = false,
		Callback = function(v)
			if not alive or not initDone then return end
			State.YourSoundEnabled = v == true
			if v == true then
				playNotificationSound()
			end
		end,
	}))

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

	local SecSave = registerEl("SecSave", Tab:Section({ Title = t("SecSave"), Icon = "save", Opened = true }))

	registerEl("AutoSave12", SecSave:Toggle({
		Title = t("AutoSave12"), Icon = "timer", Value = false,
		Callback = function(v)
			if not alive or not initDone then return end
			State.AutoSave12s = v == true
			if v == true then
				persistNow(true)
			end
		end,
	}))

	registerEl("RunSaveBtn", SecSave:Button({
		Title = t("RunSaveBtn"), Icon = "play",
		Callback = function()
			if not alive then return end
			local saved = readConfigFile()
			local hasSave = (type(saved) == "table" and saved.HasCustomSave == true) or (State.HasCustomSave == true)
			if not hasSave then
				notifyMessage(t("NoSavedSettingsNotice"), t("SecSave"))
				return
			end

			if type(saved) == "table" then
				for k, val in pairs(saved) do
					if State[k] ~= nil or k == "PendingLanguageCode" or k == "PendingLanguageLabel" then
						State[k] = val
					end
				end
			end

			resolvePendingOrSavedLanguage(State, saved)
			forceAllTogglesOff()
			setDropdownValuesSafe(GuiColorDropdown, getColorNames(), State.GuiColorName)
			setDropdownValuesSafe(TextColorDropdown, getColorNames(), State.TextColorName)
			setDropdownValuesSafe(LanguageDropdown, getLanguageLabels(), State.LanguageLabel)
			setDropdownValuesSafe(YourSoundsDropdown, getYourSoundLabels(), State.SelectedSoundLabel)
			refreshAllTexts()
			applyVisualStyleAndColors(true)
			EV.SavedSettings = State
			EV.SettingsState = State
			PublishEV()
			notifyMessage(t("SaveLoadedNotice"), t("SecSave"))
		end,
	}))

	registerEl("DeleteSavesBtn", SecSave:Button({
		Title = t("DeleteSavesBtn"), Icon = "trash",
		Callback = function()
			if not alive then return end
			deleteConfigFile()
			EV.SavedSettings = nil
			EV.LanguageMemory = nil
			EV.LastClickedLanguage = nil
			local fresh = makeDefaultState()
			for k, val in pairs(fresh) do
				State[k] = val
			end
			forceAllTogglesOff()
			refreshAllTexts()
			setDropdownValuesSafe(GuiColorDropdown, getColorNames(), State.GuiColorName)
			setDropdownValuesSafe(TextColorDropdown, getColorNames(), State.TextColorName)
			setDropdownValuesSafe(LanguageDropdown, getLanguageLabels(), State.LanguageLabel)
			setDropdownValuesSafe(YourSoundsDropdown, getYourSoundLabels(), State.SelectedSoundLabel)
			applyVisualStyleAndColors(true)
			PublishEV()
			notifyMessage(t("SavesDeletedNotice"), t("SecSave"))
		end,
	}))

	local SecUnload = registerEl("SecUnload", Tab:Section({ Title = t("SecUnload"), Icon = "power", Opened = true }))

	registerEl("UnloadBtn", SecUnload:Button({
		Title = t("UnloadBtn"), Desc = t("UnloadDisclaimer"), Icon = "trash-2",
		Callback = function()
			fullUnload()
		end,
	}))

	local pg = LocalPlayer and LocalPlayer:FindFirstChildOfClass("PlayerGui")
	for _, container in ipairs({ CoreGui, pg }) do
		if container then
			hookClosePromptWatcher(container)
		end
	end

	task.spawn(function()
		while alive do
			task.wait(0.35)
			if not alive then break end
			if initDone and (State.GuiColorName == "Rainbow" or State.TextColorName == "Rainbow") then
				applyVisualStyleAndColors(true)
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
	forceAllTogglesOff()
	setDropdownValuesSafe(LanguageDropdown, getLanguageLabels(), State.LanguageLabel)
	initDone = true

	if appliedPendingLanguage then
		persistNow(true)
	end

	task.defer(function()
		if alive and initDone then
			forceAllTogglesOff()
			applyVisualStyleAndColors(true)
		end
	end)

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
