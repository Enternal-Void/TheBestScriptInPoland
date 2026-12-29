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

-- Ciemniejsze 20 kolorow + Rainbow (zmienia sie co kilka sekund)
local COLORS_MAP = {
	Black     = Color3.fromRGB(5, 5, 7),
	White     = Color3.fromRGB(195, 200, 208),
	Red       = Color3.fromRGB(130, 18, 34),
	Orange    = Color3.fromRGB(135, 54, 10),
	Gold      = Color3.fromRGB(130, 96, 18),
	Yellow    = Color3.fromRGB(125, 118, 8),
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
	Rainbow   = Color3.fromRGB(18, 95, 28),
}

local RAINBOW_PALETTE = {
	Color3.fromRGB(130, 18, 34),
	Color3.fromRGB(135, 54, 10),
	Color3.fromRGB(130, 96, 18),
	Color3.fromRGB(18, 95, 28),
	Color3.fromRGB(10, 86, 110),
	Color3.fromRGB(56, 18, 115),
	Color3.fromRGB(115, 16, 88),
}

local COLOR_ORDER = {
	"Black",
	"White",
	"Red",
	"Orange",
	"Gold",
	"Yellow",
	"Lime",
	"Green",
	"Mint",
	"Turquoise",
	"Cyan",
	"Blue",
	"Navy",
	"Purple",
	"Violet",
	"Pink",
	"Magenta",
	"Coral",
	"Brown",
	"Gray",
	"Rainbow",
}

local GUI_STYLES = {
	"mojstyl",
	"Ban600",
	"administracja",
	"Enternal-Void",
	"bladscript",
	"hackingto",
}

local STYLE_PRESETS = {
	["mojstyl"] = {
		GuiColor = nil,
		TextColor = nil,
		GradA = nil,
		GradB = nil,
		StrokeColor = nil,
		StrokeThickness = 1.5,
		Transparency = 0.14,
		Angle = 45,
	},
	["Ban600"] = {
		GuiColor = "Red",
		TextColor = "White",
		GradA = Color3.fromRGB(55, 6, 12),
		GradB = Color3.fromRGB(130, 18, 34),
		StrokeColor = Color3.fromRGB(145, 20, 38),
		StrokeThickness = 2.2,
		Transparency = 0.06,
		Angle = 135,
	},
	["administracja"] = {
		GuiColor = "Gold",
		TextColor = "Yellow",
		GradA = Color3.fromRGB(55, 32, 6),
		GradB = Color3.fromRGB(130, 96, 18),
		StrokeColor = Color3.fromRGB(140, 102, 20),
		StrokeThickness = 2.0,
		Transparency = 0.08,
		Angle = 35,
	},
	["Enternal-Void"] = {
		GuiColor = "Purple",
		TextColor = "Violet",
		GradA = Color3.fromRGB(18, 6, 42),
		GradB = Color3.fromRGB(56, 18, 115),
		StrokeColor = Color3.fromRGB(86, 14, 118),
		StrokeThickness = 1.9,
		Transparency = 0.15,
		Angle = 120,
	},
	["bladscript"] = {
		GuiColor = "Coral",
		TextColor = "Pink",
		GradA = Color3.fromRGB(45, 8, 14),
		GradB = Color3.fromRGB(125, 36, 36),
		StrokeColor = Color3.fromRGB(130, 18, 34),
		StrokeThickness = 2.1,
		Transparency = 0.08,
		Angle = 90,
	},
	["hackingto"] = {
		GuiColor = "Green",
		TextColor = "Mint",
		GradA = Color3.fromRGB(4, 26, 10),
		GradB = Color3.fromRGB(18, 95, 28),
		StrokeColor = Color3.fromRGB(10, 105, 72),
		StrokeThickness = 1.9,
		Transparency = 0.08,
		Angle = 150,
	},
}

local LANGUAGES = {
	{ Label = "🇬🇧 English",    Code = "en" },
	{ Label = "🇵🇱 Polski",     Code = "pl" },
	{ Label = "🇩🇪 Deutsch",    Code = "de" },
	{ Label = "🇪🇸 Español",    Code = "es" },
	{ Label = "🇫🇷 Français",   Code = "fr" },
	{ Label = "🇮🇹 Italiano",   Code = "it" },
	{ Label = "🇵🇹 Português",  Code = "pt" },
	{ Label = "🇺🇦 Українська", Code = "uk" },
}

local TRANSLATIONS = {
	en = {
		ScriptName = "Enternal-Void",
		TabSettings = "Settings",
		SecStyles = "GUI Styles & Colors",
		SecSound = "Notification Sounds",
		SecKeybind = "Toggle Keybind",
		SecLanguage = "Language (8) & Separate GUI",
		SecSave = "Save & Auto-Load",
		SecUnload = "Script Control",
		GuiStyle = "GUI Style",
		GuiColor = "GUI Color (20 + Rainbow)",
		TextColor = "Text Color (20 + Rainbow)",
		MuteSound = "Mute Notification Sound",
		CustomSoundUrl = "Custom Sound URL or ID",
		CustomSoundPlaceholder = "Paste asset/audio link or ID...",
		SaveSound = "Save Sound to Your Sounds",
		YourSounds = "Your Sounds",
		ToggleYourSound = "Enable Your Selected Sound",
		KeybindBtn = "Toggle Key: ",
		PressKeyPrompt = "Press any key (LMB/RMB blocked)...",
		MouseBlocked = "Left and right mouse buttons are blocked! Press a keyboard key.",
		Language = "Language (Separate GUI)",
		AutoSave12 = "Save Script Every 12s",
		AutoSaveOnStart = "Auto-Save on Startup",
		UnloadBtn = "Unload Script Enternal-Void",
		UnloadDisclaimer = "after unloading the script all features will be turned off automatically, but don't worry if you had auto-save and auto-run enabled your script setting will be remembered and on the next launch of the script through your executor your setting will start :>",
		SeparateInfo = "Separate language window active.",
	},
	pl = {
		ScriptName = "Enternal-Void",
		TabSettings = "Ustawienia",
		SecStyles = "Style GUI i kolory",
		SecSound = "Dźwięki powiadomień",
		SecKeybind = "Klawisz otwierania i zamykania",
		SecLanguage = "Język (8) i osobne GUI",
		SecSave = "Zapisy skryptu",
		SecUnload = "Zarządzanie skryptem",
		GuiStyle = "Styl GUI",
		GuiColor = "Kolor GUI (20 + Rainbow)",
		TextColor = "Kolor liter (20 + Rainbow)",
		MuteSound = "Wycisz dźwięk powiadomień",
		CustomSoundUrl = "Własny link URL lub ID dźwięku",
		CustomSoundPlaceholder = "Wklej link URL / ID dźwięku...",
		SaveSound = "Zapisz dźwięk do Twoje dźwięki",
		YourSounds = "Twoje dźwięki",
		ToggleYourSound = "Włącz wybrany dźwięk",
		KeybindBtn = "Klawisz panelu: ",
		PressKeyPrompt = "Wciśnij klawisz (LPM/PPM zablokowane)...",
		MouseBlocked = "Lewy i prawy przycisk myszy są zablokowane! Wybierz klawisz klawiatury.",
		Language = "Język (osobne GUI)",
		AutoSave12 = "Zapisuj zmiany skryptu co 12s",
		AutoSaveOnStart = "Automatyczne zapisywanie przy uruchomieniu",
		UnloadBtn = "Rozładuj skrypt Enternal-Void",
		UnloadDisclaimer = "po rozładowaniu skryptu wszystkie funkcje zostaną wyłączone samodzielnie, ale spokojnie — jeżeli miałeś włączony autozapis i autoodpalanie, twoje ustawienie skryptu się zapamięta i przy następnym uruchomieniu skryptu przez swój executor odpali się twoje ustawienie :>",
		SeparateInfo = "Aktywne osobne okno w wybranym języku.",
	},
	de = {
		ScriptName = "Enternal-Void",
		TabSettings = "Einstellungen",
		SecStyles = "GUI-Stile & Farben",
		SecSound = "Benachrichtigungstöne",
		SecKeybind = "Öffnen/Schließen-Taste",
		SecLanguage = "Sprache (8) & Extra-GUI",
		SecSave = "Skript speichern",
		SecUnload = "Skriptsteuerung",
		GuiStyle = "GUI-Stil",
		GuiColor = "GUI-Farbe (20 + Rainbow)",
		TextColor = "Schriftfarbe (20 + Rainbow)",
		MuteSound = "Benachrichtigungston stummschalten",
		CustomSoundUrl = "Eigene Sound-URL oder ID",
		CustomSoundPlaceholder = "Audio-URL oder ID einfügen...",
		SaveSound = "Sound zu Deine Sounds speichern",
		YourSounds = "Deine Sounds",
		ToggleYourSound = "Ausgewählten Sound aktivieren",
		KeybindBtn = "Toggle-Taste: ",
		PressKeyPrompt = "Taste drücken (Links-/Rechtsklick blockiert)...",
		MouseBlocked = "Linke und rechte Maustaste sind blockiert! Wähle eine Tastaturtaste.",
		Language = "Sprache (Extra-GUI)",
		AutoSave12 = "Skriptänderungen alle 12s speichern",
		AutoSaveOnStart = "Automatisches Speichern beim Start",
		UnloadBtn = "Skript Enternal-Void entladen",
		UnloadDisclaimer = "nach dem Entladen des Skripts werden alle Funktionen automatisch deaktiviert, aber keine Sorge: Wenn Autosave und Autostart aktiviert waren, bleiben deine Einstellungen gespeichert und starten beim nächsten Ausführen über deinen Executor :>",
		SeparateInfo = "Separates Sprachfenster aktiv.",
	},
	es = {
		ScriptName = "Enternal-Void",
		TabSettings = "Ajustes",
		SecStyles = "Estilos GUI y colores",
		SecSound = "Sonidos de notificación",
		SecKeybind = "Tecla abrir/cerrar",
		SecLanguage = "Idioma (8) y GUI aparte",
		SecSave = "Guardado del script",
		SecUnload = "Control del script",
		GuiStyle = "Estilo GUI",
		GuiColor = "Color GUI (20 + Rainbow)",
		TextColor = "Color de letras (20 + Rainbow)",
		MuteSound = "Silenciar sonido de notificaciones",
		CustomSoundUrl = "URL o ID de sonido personalizado",
		CustomSoundPlaceholder = "Pega enlace URL o ID de sonido...",
		SaveSound = "Guardar en Tus sonidos",
		YourSounds = "Tus sonidos",
		ToggleYourSound = "Activar tu sonido elegido",
		KeybindBtn = "Tecla del panel: ",
		PressKeyPrompt = "Pulsa una tecla (Clic izq./der. bloqueado)...",
		MouseBlocked = "¡Los botones izquierdo y derecho del ratón están bloqueados! Usa una tecla.",
		Language = "Idioma (GUI aparte)",
		AutoSave12 = "Guardar cambios cada 12s",
		AutoSaveOnStart = "Guardado automático al iniciar",
		UnloadBtn = "Descargar script Enternal-Void",
		UnloadDisclaimer = "al descargar el script todas las funciones se apagarán automáticamente, pero tranquilo: si tenías autoguardado y autoarranque activos, tu configuración se recordará y se cargará al volver a ejecutarlo en tu executor :>",
		SeparateInfo = "Ventana separada en el idioma elegido activa.",
	},
	fr = {
		ScriptName = "Enternal-Void",
		TabSettings = "Paramètres",
		SecStyles = "Styles GUI et couleurs",
		SecSound = "Sons de notification",
		SecKeybind = "Touche ouvrir/fermer",
		SecLanguage = "Langue (8) & GUI séparée",
		SecSave = "Sauvegarde du script",
		SecUnload = "Contrôle du script",
		GuiStyle = "Style GUI",
		GuiColor = "Couleur GUI (20 + Rainbow)",
		TextColor = "Couleur du texte (20 + Rainbow)",
		MuteSound = "Couper le son des notifications",
		CustomSoundUrl = "URL ou ID du son personnalisé",
		CustomSoundPlaceholder = "Coller l'URL ou l'ID du son...",
		SaveSound = "Enregistrer dans Vos sons",
		YourSounds = "Vos sons",
		ToggleYourSound = "Activer votre son sélectionné",
		KeybindBtn = "Touche du panneau : ",
		PressKeyPrompt = "Appuyez sur une touche (Clic gauche/droit bloqué)...",
		MouseBlocked = "Les clics gauche et droit de la souris sont bloqués ! Choisissez une touche.",
		Language = "Langue (GUI séparée)",
		AutoSave12 = "Enregistrer les changements toutes les 12s",
		AutoSaveOnStart = "Sauvegarde auto au démarrage",
		UnloadBtn = "Décharger le script Enternal-Void",
		UnloadDisclaimer = "après le déchargement du script, toutes les fonctions seront désactivées automatiquement, mais pas d'inquiétude : si la sauvegarde auto et le lancement auto étaient activés, vos réglages seront mémorisés au prochain lancement via votre exécuteur :>",
		SeparateInfo = "Fenêtre séparée dans la langue choisie active.",
	},
	it = {
		ScriptName = "Enternal-Void",
		TabSettings = "Impostazioni",
		SecStyles = "Stili GUI e colori",
		SecSound = "Suoni di notifica",
		SecKeybind = "Tasto apri/chiudi",
		SecLanguage = "Lingua (8) & GUI separata",
		SecSave = "Salvataggio script",
		SecUnload = "Controllo script",
		GuiStyle = "Stile GUI",
		GuiColor = "Colore GUI (20 + Rainbow)",
		TextColor = "Colore testo (20 + Rainbow)",
		MuteSound = "Disattiva audio notifiche",
		CustomSoundUrl = "URL o ID suono personalizzato",
		CustomSoundPlaceholder = "Incolla URL o ID audio...",
		SaveSound = "Salva in I tuoi suoni",
		YourSounds = "I tuoi suoni",
		ToggleYourSound = "Attiva il tuo suono selezionato",
		KeybindBtn = "Tasto pannello: ",
		PressKeyPrompt = "Premi un tasto (Tasto sx/dx mouse bloccato)...",
		MouseBlocked = "I pulsanti sinistro e destro del mouse sono bloccati! Premi un tasto.",
		Language = "Lingua (GUI separata)",
		AutoSave12 = "Salva modifiche ogni 12s",
		AutoSaveOnStart = "Salvataggio automatico all'avvio",
		UnloadBtn = "Scarica script Enternal-Void",
		UnloadDisclaimer = "dopo aver scaricato lo script tutte le funzioni verranno disattivate automaticamente, ma niente paura: se avevi attivato salvataggio automatico e avvio automatico, le tue impostazioni resteranno salvate al prossimo avvio tramite executor :>",
		SeparateInfo = "Finestra separata nella lingua scelta attiva.",
	},
	pt = {
		ScriptName = "Enternal-Void",
		TabSettings = "Configurações",
		SecStyles = "Estilos GUI e cores",
		SecSound = "Sons de notificação",
		SecKeybind = "Tecla abrir/fechar",
		SecLanguage = "Idioma (8) e GUI separada",
		SecSave = "Salvar script",
		SecUnload = "Controle do script",
		GuiStyle = "Estilo GUI",
		GuiColor = "Cor da GUI (20 + Rainbow)",
		TextColor = "Cor das letras (20 + Rainbow)",
		MuteSound = "Silenciar som das notificações",
		CustomSoundUrl = "URL ou ID de som personalizado",
		CustomSoundPlaceholder = "Cole a URL ou ID do áudio...",
		SaveSound = "Salvar em Seus sons",
		YourSounds = "Seus sons",
		ToggleYourSound = "Ativar seu som escolhido",
		KeybindBtn = "Tecla do painel: ",
		PressKeyPrompt = "Pressione uma tecla (Botão esq./dir. bloqueado)...",
		MouseBlocked = "Botões esquerdo e direito do mouse bloqueados! Escolha uma tecla.",
		Language = "Idioma (GUI separada)",
		AutoSave12 = "Salvar alterações a cada 12s",
		AutoSaveOnStart = "Salvar automaticamente ao iniciar",
		UnloadBtn = "Descarregar script Enternal-Void",
		UnloadDisclaimer = "após descarregar o script todas as funções serão desligadas automaticamente, mas fique tranquilo: se você ativou salvamento automático e início automático, sua configuração ficará salva para a próxima execução no seu executor :>",
		SeparateInfo = "Janela separada no idioma escolhido ativa.",
	},
	uk = {
		ScriptName = "Enternal-Void",
		TabSettings = "Налаштування",
		SecStyles = "Стилі GUI та кольори",
		SecSound = "Звуки сповіщень",
		SecKeybind = "Клавіша відкриття/закриття",
		SecLanguage = "Мова (8) та окреме GUI",
		SecSave = "Збереження скрипту",
		SecUnload = "Керування скриптом",
		GuiStyle = "Стиль GUI",
		GuiColor = "Колір GUI (20 + Rainbow)",
		TextColor = "Колір літер (20 + Rainbow)",
		MuteSound = "Вимкнути звук сповіщень",
		CustomSoundUrl = "Власне URL-посилання або ID звуку",
		CustomSoundPlaceholder = "Вставте посилання URL або ID звуку...",
		SaveSound = "Зберегти у Твої звуки",
		YourSounds = "Твої звуки",
		ToggleYourSound = "Увімкнути обраний звук",
		KeybindBtn = "Клавіша панелі: ",
		PressKeyPrompt = "Натисніть клавішу (ЛКМ/ПКМ заблоковано)...",
		MouseBlocked = "Ліва та права кнопки миші заблоковані! Оберіть клавішу.",
		Language = "Мова (окреме GUI)",
		AutoSave12 = "Зберігати зміни скрипту кожні 12с",
		AutoSaveOnStart = "Автозбереження під час запуску",
		UnloadBtn = "Вивантажити скрипт Enternal-Void",
		UnloadDisclaimer = "після вивантаження скрипту всі функції буде вимкнено автоматично, але не хвилюйтеся: якщо було ввімкнено автозбереження та автозапуск, ваші налаштування запам'ятаються і запустяться під час наступного запуску через ваш екзекутор :>",
		SeparateInfo = "Окреме вікно вибраною мовою активне.",
	},
}

local function makeDefaultState()
	return {
		GuiStyle = "mojstyl",
		GuiColorName = "Green",
		TextColorName = "White",
		LanguageCode = "en",
		LanguageLabel = "🇬🇧 English",
		MuteSound = false,
		CustomSoundInput = "",
		YourSounds = {
			{ Label = "Default Chime", Url = DEFAULT_SOUND },
		},
		SelectedSoundLabel = "Default Chime",
		YourSoundEnabled = false,
		ToggleKeyName = "RightShift",
		AutoSave12s = false,
		AutoSaveOnStart = false,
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

local function normalizeSoundUrl(raw)
	local s = tostring(raw or ""):match("^%s*(.-)%s*$") or ""
	if s == "" then
		return nil
	end
	if s:find("^rbxassetid://") or s:find("^http://") or s:find("^https://") then
		return s
	end
	if tonumber(s) then
		return "rbxassetid://" .. tostring(tonumber(s))
	end
	return nil
end

local function getRainbowColor(offset)
	local step = math.floor(os.clock() / 2.5) + (offset or 0)
	local idx = (step % #RAINBOW_PALETTE) + 1
	return RAINBOW_PALETTE[idx]
end

local function getColor3(name, rainbowOffset)
	if name == "Rainbow" then
		return getRainbowColor(rainbowOffset or 0)
	end
	if type(name) == "string" and COLORS_MAP[name] then
		return COLORS_MAP[name]
	end
	return COLORS_MAP.White
end

local function getColorNames()
	local copy = {}
	for _, n in ipairs(COLOR_ORDER) do
		table.insert(copy, n)
	end
	return copy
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
		if l.Label == label then
			return l.Code
		end
	end
	return "en"
end

local function setTitleSafe(obj, text)
	if not obj or type(text) ~= "string" then return end
	pcall(function()
		if type(obj) == "table" then
			if typeof(obj.SetTitle) == "function" then
				obj:SetTitle(text)
			end
			if typeof(obj.Set) == "function" then
				obj:Set({ Title = text })
			end
			if type(obj.Title) == "string" then
				obj.Title = text
			end
			for _, field in ipairs({ "TitleLabel", "Label", "TextLabel", "Button", "Instance", "Frame", "TabButton" }) do
				local sub = obj[field]
				if typeof(sub) == "Instance" then
					if sub:IsA("TextLabel") or sub:IsA("TextButton") then
						sub.Text = text
					else
						for _, d in ipairs(sub:GetDescendants()) do
							if d:IsA("TextLabel") or d:IsA("TextButton") then
								d.Text = text
							end
						end
					end
				end
			end
		elseif typeof(obj) == "Instance" then
			if obj:IsA("TextLabel") or obj:IsA("TextButton") then
				obj.Text = text
			end
		end
	end)
end

local function setDescSafe(obj, text)
	if not obj or type(text) ~= "string" then return end
	pcall(function()
		if typeof(obj.SetDesc) == "function" then
			obj:SetDesc(text)
		elseif typeof(obj.Set) == "function" then
			obj:Set({ Desc = text })
		end
	end)
end

local function setPlaceholderSafe(obj, text)
	if not obj or type(text) ~= "string" then return end
	pcall(function()
		if typeof(obj.SetPlaceholder) == "function" then
			obj:SetPlaceholder(text)
		elseif typeof(obj.Set) == "function" then
			obj:Set({ Placeholder = text })
		end
	end)
end

local function setDropdownValuesSafe(dd, values, selected)
	if not dd then return end
	pcall(function()
		if typeof(dd.Refresh) == "function" then
			dd:Refresh(values, true)
		elseif typeof(dd.SetValues) == "function" then
			dd:SetValues(values)
		end
		if selected ~= nil and typeof(dd.Select) == "function" then
			dd:Select(selected)
		elseif selected ~= nil and typeof(dd.Set) == "function" then
			dd:Set(selected)
		end
	end)
end

local function destroySafe(item)
	if not item then return end
	pcall(function()
		if type(item) == "table" and typeof(item.Destroy) == "function" then
			item:Destroy()
		elseif typeof(item) == "Instance" then
			item:Destroy()
		end
	end)
end

local function loadInitialState()
	local base = makeDefaultState()
	local saved = readConfigFile() or EV.SavedSettings

	if type(saved) == "table" and (saved.AutoSaveOnStart == true or saved.ForceApplyNextLaunch == true) then
		for k, v in pairs(saved) do
			if base[k] ~= nil then
				base[k] = v
			end
		end
		if type(saved.YourSounds) ~= "table" or #saved.YourSounds == 0 then
			base.YourSounds = { { Label = "Default Chime", Url = DEFAULT_SOUND } }
		end
		base.AutoSaveOnStart = saved.AutoSaveOnStart == true
		base.AutoSave12s = saved.AutoSave12s == true
	else
		base.LanguageCode = "en"
		base.LanguageLabel = "🇬🇧 English"
		base.GuiColorName = "Green"
		base.TextColorName = "White"
		base.AutoSaveOnStart = false
		base.AutoSave12s = false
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
	local waitingForKey = false
	local connections = {}
	local uiElements = {}
	local styleDecorations = {}

	local function registerEl(key, el)
		uiElements[key] = el
		return el
	end

	local function track(conn)
		if conn then
			table.insert(connections, conn)
		end
		return conn
	end

	local function t(key)
		local dict = TRANSLATIONS[State.LanguageCode] or TRANSLATIONS.en
		return dict[key] or TRANSLATIONS.en[key] or key
	end

	EV.Translate = function(key)
		return t(key)
	end

	local function getSelectedSoundUrl()
		if type(State.YourSounds) == "table" then
			for _, item in ipairs(State.YourSounds) do
				if item.Label == State.SelectedSoundLabel and type(item.Url) == "string" then
					return item.Url
				end
			end
			if State.YourSounds[1] and type(State.YourSounds[1].Url) == "string" then
				return State.YourSounds[1].Url
			end
		end
		return DEFAULT_SOUND
	end

	local function playNotificationSound()
		if not alive or State.MuteSound == true then
			return
		end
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

	local function notify(msg, customTitle)
		if not alive or type(msg) ~= "string" or msg == "" then return end
		if State.MuteSound == true then return end
		playNotificationSound()
		if WindUI and typeof(WindUI.Notify) == "function" then
			pcall(function()
				WindUI:Notify({
					Title = customTitle or t("ScriptName"),
					Content = msg,
					Icon = "bell",
					Duration = 2,
					Sound = false,
				})
			end)
		end
	end

	EV.Notify = function(content, title)
		notify(content, title)
	end
	EV.PlaySound = playNotificationSound

	local function persistNow(forceNextLaunch)
		if not alive then return end
		local payload = {}
		for k, v in pairs(State) do
			payload[k] = v
		end
		if forceNextLaunch then
			payload.ForceApplyNextLaunch = true
		end
		EV.SavedSettings = payload
		EV.SettingsState = State
		writeConfigFile(payload)
		PublishEV()
	end

	local function findTargetGuis()
		local targets = {}
		local pg = LocalPlayer and LocalPlayer:FindFirstChildOfClass("PlayerGui")
		for _, container in ipairs({ CoreGui, pg }) do
			if container then
				for _, gui in ipairs(container:GetChildren()) do
					if gui:IsA("ScreenGui") then
						local n = tostring(gui.Name):lower()
						if n:find("wind") or n:find("void") or n:find("enternal") then
							table.insert(targets, gui)
						end
					end
				end
			end
		end
		return targets
	end

	local function clearStyleDecorations()
		for _, obj in ipairs(styleDecorations) do
			destroySafe(obj)
		end
		table.clear(styleDecorations)
	end

	local function applyVisualStyleAndColors()
		if not alive then return end
		clearStyleDecorations()

		local guiColor = getColor3(State.GuiColorName, 0)
		local textColor = getColor3(State.TextColorName, 2)
		local preset = STYLE_PRESETS[State.GuiStyle] or STYLE_PRESETS["mojstyl"]
		local strokeColor = preset.StrokeColor or guiColor
		local gradA = preset.GradA or guiColor:Lerp(COLORS_MAP.Black, 0.45)
		local gradB = preset.GradB or guiColor:Lerp(COLORS_MAP.White, 0.12)

		pcall(function()
			for _, root in ipairs(findTargetGuis()) do
				for _, desc in ipairs(root:GetDescendants()) do
					if desc:IsA("TextLabel") or desc:IsA("TextButton") or desc:IsA("TextBox") then
						desc.TextColor3 = textColor
					elseif desc:IsA("UIStroke") then
						desc.Color = strokeColor
						desc.Thickness = preset.StrokeThickness or 1.6
					elseif desc:IsA("Frame") or desc:IsA("ScrollingFrame") then
						if desc.BackgroundTransparency < 0.98 and desc.Size ~= UDim2.fromScale(1, 1) then
							desc.BackgroundColor3 = guiColor
							if State.GuiStyle ~= "mojstyl" and desc.AbsoluteSize.X > 120 and desc.AbsoluteSize.Y > 32 then
								local grad = desc:FindFirstChildOfClass("UIGradient")
								if not grad then
									grad = Instance.new("UIGradient")
									grad.Parent = desc
									table.insert(styleDecorations, grad)
								end
								grad.Rotation = preset.Angle or 45
								grad.Color = ColorSequence.new({
									ColorSequenceKeypoint.new(0, gradA),
									ColorSequenceKeypoint.new(1, gradB),
								})
							end
						end
					end
				end
			end
		end)
	end

	local function createSeparateLanguageGui(langCode, langLabel)
		if type(WindUI) ~= "table" or typeof(WindUI.CreateWindow) ~= "function" then
			return
		end

		if EV.LangWindow then
			destroySafe(EV.LangWindow)
			EV.LangWindow = nil
		end

		local dict = TRANSLATIONS[langCode] or TRANSLATIONS.en
		local okW, langWin = pcall(function()
			return WindUI:CreateWindow({
				Title = "Enternal-Void [" .. string.upper(langCode) .. "]",
				Icon = "globe",
				Author = langLabel,
				Folder = "EnternalVoid_Lang_" .. tostring(langCode),
				Size = UDim2.fromOffset(520, 320),
			})
		end)

		if okW and type(langWin) == "table" and typeof(langWin.Tab) == "function" then
			EV.LangWindow = langWin
			PublishEV()
			pcall(function()
				local lTab = langWin:Tab({
					Title = dict.TabSettings,
					Icon = "languages",
					Locked = false,
				})
				local lSec = lTab:Section({
					Title = dict.SecLanguage,
					Icon = "globe",
					Opened = true,
				})
				lSec:Button({
					Title = langLabel .. " • " .. dict.ScriptName,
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
		setTitleSafe(uiElements.SecStyles, t("SecStyles"))
		setTitleSafe(uiElements.GuiStyle, t("GuiStyle"))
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
		setTitleSafe(uiElements.AutoSaveOnStart, t("AutoSaveOnStart"))

		setTitleSafe(uiElements.SecUnload, t("SecUnload"))
		setTitleSafe(uiElements.UnloadBtn, t("UnloadBtn"))
		setDescSafe(uiElements.UnloadBtn, t("UnloadDisclaimer"))

		if type(EV.OnLanguageChanged) == "function" then
			pcall(EV.OnLanguageChanged, State.LanguageCode)
		end
	end

	local function getYourSoundLabels()
		local out = {}
		for _, item in ipairs(State.YourSounds or {}) do
			table.insert(out, item.Label)
		end
		return out
	end

	local function fullUnload()
		if not alive then return end
		alive = false
		clearStyleDecorations()

		for _, conn in ipairs(connections) do
			pcall(function()
				if conn and typeof(conn.Disconnect) == "function" then
					conn:Disconnect()
				end
			end)
		end
		table.clear(connections)

		if type(EV.ActiveFeatures) == "table" then
			for key, feat in pairs(EV.ActiveFeatures) do
				destroySafe(feat)
				EV.ActiveFeatures[key] = nil
			end
		end

		if EV.LangWindow then
			destroySafe(EV.LangWindow)
			EV.LangWindow = nil
		end

		destroySafe(Window)
		if EV.Window == Window then
			EV.Window = nil
		end
		EV.Tabs.settings = nil
		EV.TabRegistry.TabSettings = nil
		EV.Modules.settings = nil
		EV.ActiveUnload = nil
		PublishEV()
	end

	EV.ActiveUnload = fullUnload

	local function saveAndUnloadForLanguageChange()
		persistNow(true)
		fullUnload()
	end

	local Tab = registerEl("Tab", Window:Tab({
		Title = t("TabSettings"),
		Icon = "settings",
		Locked = false,
	}))
	EV.Tabs.settings = Tab
	EV.TabRegistry.TabSettings = Tab

	-- 1. Style GUI i kolory (20 ciemnych kolorow + Rainbow na zywo, bez rozladowywania przy zmianie koloru)
	local SecStyles = registerEl("SecStyles", Tab:Section({
		Title = t("SecStyles"),
		Icon = "palette",
		Opened = true,
	}))

	local GuiColorDropdown = nil
	local TextColorDropdown = nil

	registerEl("GuiStyle", SecStyles:Dropdown({
		Title = t("GuiStyle"),
		Icon = "sparkles",
		Values = GUI_STYLES,
		Value = State.GuiStyle,
		Callback = function(val)
			if not alive then return end
			if type(val) == "table" then val = val[1] end
			if type(val) == "string" and val ~= "" then
				State.GuiStyle = val
				local preset = STYLE_PRESETS[val]
				if preset and val ~= "mojstyl" then
					if preset.GuiColor then
						State.GuiColorName = preset.GuiColor
						setDropdownValuesSafe(GuiColorDropdown, getColorNames(), State.GuiColorName)
					end
					if preset.TextColor then
						State.TextColorName = preset.TextColor
						setDropdownValuesSafe(TextColorDropdown, getColorNames(), State.TextColorName)
					end
				end
				applyVisualStyleAndColors()
				if State.AutoSave12s or State.AutoSaveOnStart then
					persistNow(false)
				end
			end
		end,
	}))

	GuiColorDropdown = registerEl("GuiColor", SecStyles:Dropdown({
		Title = t("GuiColor"),
		Icon = "droplet",
		Values = getColorNames(),
		Value = State.GuiColorName,
		Callback = function(val)
			if not alive then return end
			if type(val) == "table" then val = val[1] end
			if type(val) == "string" and val ~= "" then
				State.GuiColorName = val
				applyVisualStyleAndColors()
				if State.AutoSave12s or State.AutoSaveOnStart then
					persistNow(false)
				end
			end
		end,
	}))

	TextColorDropdown = registerEl("TextColor", SecStyles:Dropdown({
		Title = t("TextColor"),
		Icon = "type",
		Values = getColorNames(),
		Value = State.TextColorName,
		Callback = function(val)
			if not alive then return end
			if type(val) == "table" then val = val[1] end
			if type(val) == "string" and val ~= "" then
				State.TextColorName = val
				applyVisualStyleAndColors()
				if State.AutoSave12s or State.AutoSaveOnStart then
					persistNow(false)
				end
			end
		end,
	}))

	-- 2. Jezyki (8 jezykow + zapis i rozladowanie przy zmianie jezyka + oddzielne GUI)
	local SecLanguage = registerEl("SecLanguage", Tab:Section({
		Title = t("SecLanguage"),
		Icon = "languages",
		Opened = true,
	}))

	registerEl("Language", SecLanguage:Dropdown({
		Title = t("Language"),
		Icon = "globe",
		Values = getLanguageLabels(),
		Value = State.LanguageLabel,
		Callback = function(val)
			if not alive then return end
			if type(val) == "table" then val = val[1] end
			if type(val) == "string" and val ~= "" then
				State.LanguageLabel = val
				State.LanguageCode = findLanguageCode(val)
				refreshAllTexts()
				createSeparateLanguageGui(State.LanguageCode, State.LanguageLabel)
				saveAndUnloadForLanguageChange()
			end
		end,
	}))

	-- 3. Dzwieki powiadomien + lista "Twoje dzwieki" + toggle
	local SecSound = registerEl("SecSound", Tab:Section({
		Title = t("SecSound"),
		Icon = "volume-2",
		Opened = true,
	}))

	registerEl("MuteSound", SecSound:Toggle({
		Title = t("MuteSound"),
		Icon = "volume-x",
		Value = State.MuteSound == true,
		Callback = function(v)
			if not alive then return end
			State.MuteSound = v == true
			if State.AutoSave12s or State.AutoSaveOnStart then
				persistNow(false)
			end
		end,
	}))

	registerEl("CustomSoundInput", SecSound:Input({
		Title = t("CustomSoundUrl"),
		Icon = "link",
		Placeholder = t("CustomSoundPlaceholder"),
		Value = tostring(State.CustomSoundInput or ""),
		Callback = function(txt)
			if not alive then return end
			State.CustomSoundInput = tostring(txt or "")
		end,
	}))

	local YourSoundsDropdown = nil

	registerEl("SaveSound", SecSound:Button({
		Title = t("SaveSound"),
		Icon = "plus-circle",
		Callback = function()
			if not alive then return end
			local norm = normalizeSoundUrl(State.CustomSoundInput)
			if not norm then return end
			local idx = #State.YourSounds + 1
			local label = "Sound #" .. tostring(idx) .. " (" .. norm .. ")"
			table.insert(State.YourSounds, { Label = label, Url = norm })
			State.SelectedSoundLabel = label
			setDropdownValuesSafe(YourSoundsDropdown, getYourSoundLabels(), label)
			if State.AutoSave12s or State.AutoSaveOnStart then
				persistNow(false)
			end
			playNotificationSound()
		end,
	}))

	YourSoundsDropdown = registerEl("YourSounds", SecSound:Dropdown({
		Title = t("YourSounds"),
		Icon = "list-music",
		Values = getYourSoundLabels(),
		Value = State.SelectedSoundLabel,
		Callback = function(val)
			if not alive then return end
			if type(val) == "table" then val = val[1] end
			if type(val) == "string" and val ~= "" then
				State.SelectedSoundLabel = val
				if State.AutoSave12s or State.AutoSaveOnStart then
					persistNow(false)
				end
				playNotificationSound()
			end
		end,
	}))

	registerEl("ToggleYourSound", SecSound:Toggle({
		Title = t("ToggleYourSound"),
		Icon = "music",
		Value = State.YourSoundEnabled == true,
		Callback = function(v)
			if not alive then return end
			State.YourSoundEnabled = v == true
			if State.AutoSave12s or State.AutoSaveOnStart then
				persistNow(false)
			end
			playNotificationSound()
		end,
	}))

	-- 4. Klawisz otwierania i zamykania z blokada LPM i PPM
	local SecKeybind = registerEl("SecKeybind", Tab:Section({
		Title = t("SecKeybind"),
		Icon = "keyboard",
		Opened = true,
	}))

	registerEl("KeybindBtn", SecKeybind:Button({
		Title = t("KeybindBtn") .. tostring(State.ToggleKeyName),
		Icon = "command",
		Callback = function()
			if not alive then return end
			waitingForKey = true
			setTitleSafe(uiElements.KeybindBtn, t("PressKeyPrompt"))
		end,
	}))

	track(UserInputService.InputBegan:Connect(function(input, processed)
		if not alive then return end

		if waitingForKey then
			if input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.MouseButton2 then
				return
			end

			if input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode ~= Enum.KeyCode.Unknown then
				waitingForKey = false
				State.ToggleKeyName = input.KeyCode.Name
				setTitleSafe(uiElements.KeybindBtn, t("KeybindBtn") .. tostring(State.ToggleKeyName))
				if State.AutoSave12s or State.AutoSaveOnStart then
					persistNow(false)
				end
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

	-- 5. Zapisy skryptu (co 12s oraz automatyczne zapisywanie przy uruchomieniu)
	local SecSave = registerEl("SecSave", Tab:Section({
		Title = t("SecSave"),
		Icon = "save",
		Opened = true,
	}))

	registerEl("AutoSave12", SecSave:Toggle({
		Title = t("AutoSave12"),
		Icon = "timer",
		Value = State.AutoSave12s == true,
		Callback = function(v)
			if not alive then return end
			State.AutoSave12s = v == true
			if State.AutoSave12s then
				persistNow(false)
			end
		end,
	}))

	registerEl("AutoSaveOnStart", SecSave:Toggle({
		Title = t("AutoSaveOnStart"),
		Icon = "refresh-cw",
		Value = State.AutoSaveOnStart == true,
		Callback = function(v)
			if not alive then return end
			if v == true then
				State.AutoSaveOnStart = true
				persistNow(false)
			else
				local fresh = makeDefaultState()
				for k, val in pairs(fresh) do
					State[k] = val
				end
				State.AutoSaveOnStart = false
				State.AutoSave12s = false
				State.ForceApplyNextLaunch = false
				writeConfigFile(State)
				refreshAllTexts()
				applyVisualStyleAndColors()
			end
		end,
	}))

	-- 6. Rozladuj skrypt Enternal-Void + maly druczek
	local SecUnload = registerEl("SecUnload", Tab:Section({
		Title = t("SecUnload"),
		Icon = "power",
		Opened = true,
	}))

	registerEl("UnloadBtn", SecUnload:Button({
		Title = t("UnloadBtn"),
		Desc = t("UnloadDisclaimer"),
		Icon = "trash-2",
		Callback = function()
			if State.AutoSaveOnStart or State.AutoSave12s then
				persistNow(false)
			end
			fullUnload()
		end,
	}))

	-- Petla zapisu co 12s + odswiezanie Rainbow co kilka sekund
	task.spawn(function()
		local lastRainbowStep = math.floor(os.clock() / 2.5)
		while alive do
			task.wait(0.5)
			if not alive then break end

			if State.GuiColorName == "Rainbow" or State.TextColorName == "Rainbow" then
				local curStep = math.floor(os.clock() / 2.5)
				if curStep ~= lastRainbowStep then
					lastRainbowStep = curStep
					applyVisualStyleAndColors()
				end
			end
		end
	end)

	task.spawn(function()
		while alive do
			task.wait(12)
			if not alive then break end
			if State.AutoSave12s then
				persistNow(false)
			end
		end
	end)

	refreshAllTexts()
	applyVisualStyleAndColors()

	local api = {
		Tab = Tab,
		State = State,
		Colors = COLORS_MAP,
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
