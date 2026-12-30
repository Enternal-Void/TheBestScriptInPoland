local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")

local SETTINGS_FOLDER = "EnternalVoid_WindUI"
local SETTINGS_FILE = SETTINGS_FOLDER .. "/settings_config.json"

local PRESETS = {
	mojstyl = {
		ThemeName = "Dark",
		AccentColor = "#7A5CFF",
		RainbowMode = false,
		AutoSaveInterval = 12,
		Language = "PL",
		SoundUrl = "",
	},
	Ban600 = {
		ThemeName = "Dark",
		AccentColor = "#E11D48",
		RainbowMode = false,
		AutoSaveInterval = 12,
		Language = "PL",
		SoundUrl = "",
	},
	administracja = {
		ThemeName = "Dark",
		AccentColor = "#0EA5E9",
		RainbowMode = false,
		AutoSaveInterval = 12,
		Language = "PL",
		SoundUrl = "",
	},
	["Enternal-Void"] = {
		ThemeName = "Dark",
		AccentColor = "#8B5CF6",
		RainbowMode = true,
		AutoSaveInterval = 12,
		Language = "PL",
		SoundUrl = "",
	},
	bladscript = {
		ThemeName = "Dark",
		AccentColor = "#F59E0B",
		RainbowMode = false,
		AutoSaveInterval = 12,
		Language = "PL",
		SoundUrl = "",
	},
	hackingto = {
		ThemeName = "Dark",
		AccentColor = "#10B981",
		RainbowMode = false,
		AutoSaveInterval = 12,
		Language = "PL",
		SoundUrl = "",
	},
}

local COLOR_CHOICES = {
	"Violet (#8B5CF6)",
	"Indigo (#6366F1)",
	"Purple (#7A5CFF)",
	"Rose (#E11D48)",
	"Crimson (#DC2626)",
	"Amber (#F59E0B)",
	"Emerald (#10B981)",
	"Teal (#14B8A6)",
	"Sky (#0EA5E9)",
	"Blue (#2563EB)",
	"Slate (#475569)",
	"Zinc (#52525B)",
	"Stone (#57534E)",
	"Magenta (#C026D3)",
	"Fuchsia (#D946EF)",
	"Cyan (#06B6D4)",
	"Lime (#65A30D)",
	"Orange (#EA580C)",
	"Pink (#DB2777)",
	"Dark Neutral (#27272A)",
}

local COLOR_HEX_MAP = {
	["Violet (#8B5CF6)"] = "#8B5CF6",
	["Indigo (#6366F1)"] = "#6366F1",
	["Purple (#7A5CFF)"] = "#7A5CFF",
	["Rose (#E11D48)"] = "#E11D48",
	["Crimson (#DC2626)"] = "#DC2626",
	["Amber (#F59E0B)"] = "#F59E0B",
	["Emerald (#10B981)"] = "#10B981",
	["Teal (#14B8A6)"] = "#14B8A6",
	["Sky (#0EA5E9)"] = "#0EA5E9",
	["Blue (#2563EB)"] = "#2563EB",
	["Slate (#475569)"] = "#475569",
	["Zinc (#52525B)"] = "#52525B",
	["Stone (#57534E)"] = "#57534E",
	["Magenta (#C026D3)"] = "#C026D3",
	["Fuchsia (#D946EF)"] = "#D946EF",
	["Cyan (#06B6D4)"] = "#06B6D4",
	["Lime (#65A30D)"] = "#65A30D",
	["Orange (#EA580C)"] = "#EA580C",
	["Pink (#DB2777)"] = "#DB2777",
	["Dark Neutral (#27272A)"] = "#27272A",
}

local LANGUAGES = { "PL", "EN", "DE", "ES", "FR", "RU", "UK", "JA" }

local LOCALE = {
	PL = {
		tabTitle = "Ustawienia",
		visualSection = "Wygląd i presety",
		presetLabel = "Preset stylu",
		colorLabel = "Kolor akcentu (20 opcji)",
		customHexLabel = "Własny kolor HEX (#RRGGBB)",
		rainbowLabel = "Tryb tęczy (płynna zmiana koloru)",
		langLabel = "Język (8 języków)",
		audioSection = "Dźwięk powiadomień",
		soundUrlLabel = "URL dźwięku powiadomień",
		playSoundBtn = "Odtwórz test dźwięku",
		actionsSection = "Zapis i cykl życia",
		saveNowBtn = "Zapisz teraz",
		unloadBtn = "Wyłącz skrypt",
		savedNotify = "Zapisano ustawienia.",
		disabledNotify = "Wysłano sygnał wyłączenia skryptu.",
	},
	EN = {
		tabTitle = "Settings",
		visualSection = "Appearance & Presets",
		presetLabel = "Style Preset",
		colorLabel = "Accent Color (20 options)",
		customHexLabel = "Custom HEX Color (#RRGGBB)",
		rainbowLabel = "Rainbow Mode (smooth color cycle)",
		langLabel = "Language (8 languages)",
		audioSection = "Notification Audio",
		soundUrlLabel = "Notification Sound URL",
		playSoundBtn = "Test Sound",
		actionsSection = "Save & Lifecycle",
		saveNowBtn = "Save Now",
		unloadBtn = "Disable Script",
		savedNotify = "Settings saved.",
		disabledNotify = "Script disabled signal sent.",
	},
}

local function GetLocale(lang)
	return LOCALE[lang] or LOCALE.EN
end

local function GetEnv()
	if typeof(getgenv) == "function" then
		local ok, env = pcall(getgenv)
		if ok and type(env) == "table" then
			return env
		end
	end
	return _G
end

local function HexToColor3(hex)
	if type(hex) ~= "string" then
		return Color3.fromRGB(139, 92, 246)
	end
	local clean = hex:gsub("#", "")
	if #clean ~= 6 then
		return Color3.fromRGB(139, 92, 246)
	end
	local r = tonumber(clean:sub(1, 2), 16)
	local g = tonumber(clean:sub(3, 4), 16)
	local b = tonumber(clean:sub(5, 6), 16)
	if not r or not g or not b then
		return Color3.fromRGB(139, 92, 246)
	end
	return Color3.fromRGB(r, g, b)
end

local function EnsureFolder()
	if typeof(isfolder) == "function" and typeof(makefolder) == "function" then
		pcall(function()
			if not isfolder(SETTINGS_FOLDER) then
				makefolder(SETTINGS_FOLDER)
			end
		end)
	end
end

local function LoadSavedSettings()
	local defaults = {
		Preset = "Enternal-Void",
		ThemeName = "Dark",
		AccentColor = "#8B5CF6",
		RainbowMode = false,
		AutoSaveInterval = 12,
		Language = "PL",
		SoundUrl = "",
	}

	if typeof(isfile) == "function" and typeof(readfile) == "function" then
		local okExists, exists = pcall(isfile, SETTINGS_FILE)
		if okExists and exists then
			local okRead, raw = pcall(readfile, SETTINGS_FILE)
			if okRead and type(raw) == "string" and raw ~= "" then
				local okDecode, decoded = pcall(function()
					return HttpService:JSONDecode(raw)
				end)
				if okDecode and type(decoded) == "table" then
					for k, v in pairs(decoded) do
						if defaults[k] ~= nil and type(v) == type(defaults[k]) then
							defaults[k] = v
						end
					end
				end
			end
		end
	end

	return defaults
end

local function SaveSettingsToDisk(state)
	EnsureFolder()
	if typeof(writefile) == "function" then
		pcall(function()
			local payload = {
				Preset = state.Preset,
				ThemeName = state.ThemeName,
				AccentColor = state.AccentColor,
				RainbowMode = state.RainbowMode,
				AutoSaveInterval = state.AutoSaveInterval,
				Language = state.Language,
				SoundUrl = state.SoundUrl,
			}
			local encoded = HttpService:JSONEncode(payload)
			if type(encoded) == "string" then
				writefile(SETTINGS_FILE, encoded)
			end
		end)
	end
end

local function PlayTestSound(url, activeCheck)
	if not activeCheck() then return end
	if type(url) ~= "string" or url == "" then return end

	local sound = Instance.new("Sound")
	sound.Name = "EV_TestSound"
	sound.SoundId = url
	sound.Volume = 0.7
	sound.Parent = SoundService

	pcall(function()
		sound:Play()
	end)

	task.delay(5, function()
		pcall(function()
			sound:Stop()
			sound:Destroy()
		end)
	end)
end

local SettingsModule = {}

function SettingsModule.Init(Window, WindUI, SignalAPI)
	local Env = GetEnv()
	local sessionActive = true
	local connections = {}

	local function isActive()
		if not sessionActive then
			return false
		end
		if type(SignalAPI) == "table" and type(SignalAPI.IsEnabled) == "function" then
			return SignalAPI.IsEnabled() == true
		end
		if Env._EV_Enabled == false then
			return false
		end
		return true
	end

	local function cleanupSession()
		if not sessionActive then return end
		sessionActive = false

		for _, conn in ipairs(connections) do
			pcall(function()
				if typeof(conn) == "RBXScriptConnection" then
					conn:Disconnect()
				elseif type(conn) == "function" then
					conn()
				end
			end)
		end
		table.clear(connections)

		for _, obj in ipairs(SoundService:GetChildren()) do
			if obj:IsA("Sound") and obj.Name == "EV_TestSound" then
				pcall(function()
					obj:Stop()
					obj:Destroy()
				end)
			end
		end
	end

	-- Reakcja na sygnał wyłączenia z loadera lub innego miejsca
	if type(SignalAPI) == "table" and type(SignalAPI.OnScriptDisabled) == "function" then
		SignalAPI.OnScriptDisabled(function()
			cleanupSession()
		end)
	elseif type(Env.EV) == "table" and type(Env.EV.OnScriptDisabled) == "function" then
		Env.EV.OnScriptDisabled(function()
			cleanupSession()
		end)
	end

	-- Czyszczenie przy wyjściu gracza
	local lp = Players.LocalPlayer
	if lp and typeof(lp.AncestryChanged) == "RBXScriptSignal" then
		table.insert(connections, lp.AncestryChanged:Connect(function()
			if not lp:IsDescendantOf(game) then
				cleanupSession()
			end
		end))
	end

	local state = LoadSavedSettings()
	Env.EV = Env.EV or {}
	Env.EV.SettingsState = state

	local function applyColor(color3)
		if not isActive() then return end
		pcall(function()
			if WindUI and type(WindUI.SetTheme) == "function" then
				WindUI:SetTheme(state.ThemeName or "Dark")
			end
			if Window and type(Window.SetAccentColor) == "function" then
				Window:SetAccentColor(color3)
			end
		end)
	end

	local function notify(title, content)
		if not isActive() then return end
		pcall(function()
			if WindUI and type(WindUI.Notify) == "function" then
				WindUI:Notify({
					Title = title,
					Content = content,
					Duration = 3,
				})
			end
		end)
	end

	local loc = GetLocale(state.Language)
	local tab = nil
	pcall(function()
		if Window and type(Window.Tab) == "function" then
			tab = Window:Tab({
				Title = loc.tabTitle,
				Icon = "settings",
				Locked = false,
			})
		end
	end)

	if tab then
		pcall(function()
			if type(tab.Section) == "function" then
				tab:Section({ Title = loc.visualSection })
			end

			if type(tab.Dropdown) == "function" then
				tab:Dropdown({
					Title = loc.presetLabel,
					Values = { "mojstyl", "Ban600", "administracja", "Enternal-Void", "bladscript", "hackingto" },
					Value = state.Preset,
					Callback = function(selected)
						if not isActive() then return end
						state.Preset = tostring(selected)
						local presetData = PRESETS[state.Preset]
						if type(presetData) == "table" then
							state.ThemeName = presetData.ThemeName
							state.AccentColor = presetData.AccentColor
							state.RainbowMode = presetData.RainbowMode
							state.AutoSaveInterval = presetData.AutoSaveInterval
							state.Language = presetData.Language
							applyColor(HexToColor3(state.AccentColor))
							SaveSettingsToDisk(state)
						end
					end,
				})

				tab:Dropdown({
					Title = loc.colorLabel,
					Values = COLOR_CHOICES,
					Value = COLOR_CHOICES[1],
					Callback = function(selected)
						if not isActive() then return end
						local hex = COLOR_HEX_MAP[tostring(selected)]
						if hex then
							state.AccentColor = hex
							state.RainbowMode = false
							applyColor(HexToColor3(hex))
							SaveSettingsToDisk(state)
						end
					end,
				})

				tab:Dropdown({
					Title = loc.langLabel,
					Values = LANGUAGES,
					Value = state.Language,
					Callback = function(selected)
						if not isActive() then return end
						state.Language = tostring(selected)
						SaveSettingsToDisk(state)
					end,
				})
			end

			if type(tab.Input) == "function" then
				tab:Input({
					Title = loc.customHexLabel,
					Default = state.AccentColor,
					Placeholder = "#8B5CF6",
					Callback = function(text)
						if not isActive() then return end
						if type(text) == "string" and text:match("^#%x%x%x%x%x%x$") then
							state.AccentColor = text:upper()
							state.RainbowMode = false
							applyColor(HexToColor3(state.AccentColor))
							SaveSettingsToDisk(state)
						end
					end,
				})

				tab:Input({
					Title = loc.soundUrlLabel,
					Default = state.SoundUrl,
					Placeholder = "rbxassetid://...",
					Callback = function(text)
						if not isActive() then return end
						state.SoundUrl = tostring(text or "")
						SaveSettingsToDisk(state)
					end,
				})
			end

			if type(tab.Toggle) == "function" then
				tab:Toggle({
					Title = loc.rainbowLabel,
					Default = state.RainbowMode,
					Callback = function(enabled)
						if not isActive() then return end
						state.RainbowMode = enabled == true
						SaveSettingsToDisk(state)
					end,
				})
			end

			if type(tab.Section) == "function" then
				tab:Section({ Title = loc.audioSection })
			end

			if type(tab.Button) == "function" then
				tab:Button({
					Title = loc.playSoundBtn,
					Callback = function()
						PlayTestSound(state.SoundUrl, isActive)
					end,
				})

				tab:Section({ Title = loc.actionsSection })

				tab:Button({
					Title = loc.saveNowBtn,
					Callback = function()
						if not isActive() then return end
						SaveSettingsToDisk(state)
						notify(loc.tabTitle, loc.savedNotify)
					end,
				})

				tab:Button({
					Title = loc.unloadBtn,
					Callback = function()
						if type(SignalAPI) == "table" and type(SignalAPI.NotifyDisabled) == "function" then
							SignalAPI.NotifyDisabled("user_disabled_in_settings")
						elseif type(Env.EV) == "table" and type(Env.EV.NotifyDisabled) == "function" then
							Env.EV.NotifyDisabled("user_disabled_in_settings")
						end
						cleanupSession()
						notify(loc.tabTitle, loc.disabledNotify)
					end,
				})
			end
		end)
	end

	-- Zastosuj kolor startowy
	applyColor(HexToColor3(state.AccentColor))

	-- Pętla trybu tęczy (zatrzymuje się natychmiast po sygnale wyłączenia)
	task.spawn(function()
		local hue = 0
		while isActive() do
			if state.RainbowMode then
				hue = (hue + 0.005) % 1
				applyColor(Color3.fromHSV(hue, 0.72, 0.92))
				task.wait(0.05)
			else
				task.wait(0.25)
			end
		end
	end)

	-- Pętla auto-zapisu (zatrzymuje się natychmiast po sygnale wyłączenia)
	task.spawn(function()
		while isActive() do
			local interval = tonumber(state.AutoSaveInterval) or 12
			if interval < 3 then interval = 3 end
			local elapsed = 0
			while isActive() and elapsed < interval do
				local step = math.min(0.5, interval - elapsed)
				task.wait(step)
				elapsed += step
			end
			if isActive() then
				SaveSettingsToDisk(state)
			end
		end
	end)

	return {
		State = state,
		Stop = cleanupSession,
		IsActive = isActive,
	}
end

return SettingsModule
