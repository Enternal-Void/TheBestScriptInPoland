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

-- 18 starannie dobranych kolorow GUI
local GUI_COLORS = {
	{ Name = "DarkGreen",      Hex = "#0b3d20" },
	{ Name = "DeepForest",     Hex = "#092e1b" },
	{ Name = "EmeraldVoid",    Hex = "#0d7a42" },
	{ Name = "NeonMint",       Hex = "#10b981" },
	{ Name = "BanCrimson",     Hex = "#7f141d" },
	{ Name = "ScarletAlert",   Hex = "#e11d48" },
	{ Name = "AmberAdmin",     Hex = "#d97706" },
	{ Name = "RoyalGold",      Hex = "#eab308" },
	{ Name = "CyberCyan",      Hex = "#0891b2" },
	{ Name = "ElectricBlue",   Hex = "#2563eb" },
	{ Name = "DeepCobalt",     Hex = "#1d4ed8" },
	{ Name = "VoidViolet",     Hex = "#6d28d9" },
	{ Name = "PlasmaPurple",   Hex = "#9333ea" },
	{ Name = "HyperMagenta",   Hex = "#db2777" },
	{ Name = "SunsetEmber",    Hex = "#ea580c" },
	{ Name = "TealMatrix",     Hex = "#0f766e" },
	{ Name = "ObsidianSlate",  Hex = "#1e293b" },
	{ Name = "MidnightCarbon", Hex = "#18181b" },
}

-- 10 wyrazistych kolorow liter
local TEXT_COLORS = {
	{ Name = "PureWhite",     Hex = "#ffffff" },
	{ Name = "PearlSilver",   Hex = "#f8fafc" },
	{ Name = "MatrixLime",    Hex = "#4ade80" },
	{ Name = "IceCyan",       Hex = "#38bdf8" },
	{ Name = "WarmGold",      Hex = "#fde047" },
	{ Name = "PeachApricot",  Hex = "#fb923c" },
	{ Name = "RoseQuartz",    Hex = "#fb7185" },
	{ Name = "LavenderGlow",  Hex = "#c084fc" },
	{ Name = "SkyBreeze",     Hex = "#93c5fd" },
	{ Name = "VoidInk",       Hex = "#09090b" },
}

-- 6 stylow GUI dopasowanych do nazwy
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
		StrokeHex = nil,
		StrokeThickness = 1.4,
		Transparency = 0.14,
		Angle = 45,
	},
	["Ban600"] = {
		GuiColor = "ScarletAlert",
		TextColor = "PureWhite",
		GradA = Color3.fromHex("#991b1b"),
		GradB = Color3.fromHex("#ff1e42"),
		StrokeHex = "#ff2a4b",
		StrokeThickness = 2.2,
		Transparency = 0.05,
		Angle = 135,
	},
	["administracja"] = {
		GuiColor = "AmberAdmin",
		TextColor = "WarmGold",
		GradA = Color3.fromHex("#78350f"),
		GradB = Color3.fromHex("#f59e0b"),
		StrokeHex = "#fbbf24",
		StrokeThickness = 2.0,
		Transparency = 0.08,
		Angle = 35,
	},
	["Enternal-Void"] = {
		GuiColor = "VoidViolet",
		TextColor = "LavenderGlow",
		GradA = Color3.fromHex("#2e1065"),
		GradB = Color3.fromHex("#7c3aed"),
		StrokeHex = "#a855f7",
		StrokeThickness = 1.8,
		Transparency = 0.16,
		Angle = 120,
	},
	["bladscript"] = {
		GuiColor = "BanCrimson",
		TextColor = "RoseQuartz",
		GradA = Color3.fromHex("#450a0a"),
		GradB = Color3.fromHex("#dc2626"),
		StrokeHex = "#f87171",
		StrokeThickness = 2.0,
		Transparency = 0.06,
		Angle = 90,
	},
	["hackingto"] = {
		GuiColor = "DarkGreen",
		TextColor = "MatrixLime",
		GradA = Color3.fromHex("#052e16"),
		GradB = Color3.fromHex("#16a34a"),
		StrokeHex = "#22c55e",
		StrokeThickness = 1.8,
		Transparency = 0.08,
		Angle = 150,
	},
}

-- 8 jezykow z flagami i nazwa w natywnym jezyku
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
		SecLanguage = "Language (8)",
		SecSave = "Save & Auto-Load",
		SecUnload = "Script Control",
		GuiStyle = "GUI Style",
		GuiColor = "GUI Color (18)",
		TextColor = "Text Color (10)",
		MuteSound = "Mute Notification Sound",
		CustomSoundUrl = "Custom Sound URL or ID",
		CustomSoundPlaceholder = "Paste asset/audio link or ID...",
		SaveSound = "Save Sound to Your Sounds",
		YourSounds = "Your Sounds",
		ToggleYourSound = "Enable Your Selected Sound",
		KeybindBtn = "Toggle Key: ",
		PressKeyPrompt = "Press any key (LMB/RMB blocked)...",
		MouseBlocked = "Left and right mouse buttons are blocked! Press a keyboard key.",
		KeyUpdated = "Toggle key set to: ",
		Language = "Language",
		AutoSave12 = "Save Script Every 12s",
		AutoSaveOnStart = "Auto-Save on Startup",
		UnloadBtn = "Unload Script Enternal-Void",
		UnloadDisclaimer = "after unloading the script all features will be turned off automatically, but don't worry if you had auto-save and auto-run enabled your script setting will be remembered and on the next launch of the script through your executor your setting will start :>",
		SoundSaved = "Added to Your Sounds: ",
		InvalidSound = "Enter a valid sound ID or URL.",
		DefaultRestored = "Default mode restored (English, Dark Green, White text).",
		AutoStartEnabled = "Auto-Save on Startup enabled.",
		StyleApplied = "Applied GUI style: ",
	},
	pl = {
		ScriptName = "Enternal-Void (PL)",
		TabSettings = "Ustawienia",
		SecStyles = "Style GUI i kolory",
		SecSound = "Dźwięki powiadomień",
		SecKeybind = "Klawisz otwierania i zamykania",
		SecLanguage = "Język (8)",
		SecSave = "Zapisy skryptu",
		SecUnload = "Zarządzanie skryptem",
		GuiStyle = "Styl GUI",
		GuiColor = "Kolor GUI (18)",
		TextColor = "Kolor liter (10)",
		MuteSound = "Wycisz dźwięk powiadomień",
		CustomSoundUrl = "Własny link URL lub ID dźwięku",
		CustomSoundPlaceholder = "Wklej link URL / ID dźwięku...",
		SaveSound = "Zapisz dźwięk do Twoje dźwięki",
		YourSounds = "Twoje dźwięki",
		ToggleYourSound = "Włącz wybrany dźwięk",
		KeybindBtn = "Klawisz panelu: ",
		PressKeyPrompt = "Wciśnij klawisz (LPM/PPM zablokowane)...",
		MouseBlocked = "Lewy i prawy przycisk myszy są zablokowane! Wybierz klawisz klawiatury.",
		KeyUpdated = "Ustawiono klawisz: ",
		Language = "Język",
		AutoSave12 = "Zapisuj zmiany skryptu co 12s",
		AutoSaveOnStart = "Automatyczne zapisywanie przy uruchomieniu",
		UnloadBtn = "Rozładuj skrypt Enternal-Void",
		UnloadDisclaimer = "po rozładowaniu skryptu wszystkie funkcje zostaną wyłączone samodzielnie, ale spokojnie — jeżeli miałeś włączony autozapis i autoodpalanie, twoje ustawienie skryptu się zapamięta i przy następnym uruchomieniu skryptu przez swój executor odpali się twoje ustawienie :>",
		SoundSaved = "Dodano do Twoje dźwięki: ",
		InvalidSound = "Wpisz poprawny link URL lub ID dźwięku.",
		DefaultRestored = "Przywrócono tryb domyślny (angielski, ciemnozielony, białe napisy).",
		AutoStartEnabled = "Włączono automatyczne zapisywanie przy uruchomieniu.",
		StyleApplied = "Ustawiono styl GUI: ",
	},
	de = {
		ScriptName = "Enternal-Void (DE)",
		TabSettings = "Einstellungen",
		SecStyles = "GUI-Stile & Farben",
		SecSound = "Benachrichtigungstöne",
		SecKeybind = "Öffnen/Schließen-Taste",
		SecLanguage = "Sprache (8)",
		SecSave = "Skript speichern",
		SecUnload = "Skriptsteuerung",
		GuiStyle = "GUI-Stil",
		GuiColor = "GUI-Farbe (18)",
		TextColor = "Schriftfarbe (10)",
		MuteSound = "Benachrichtigungston stummschalten",
		CustomSoundUrl = "Eigene Sound-URL oder ID",
		CustomSoundPlaceholder = "Audio-URL oder ID einfügen...",
		SaveSound = "Sound zu Deine Sounds speichern",
		YourSounds = "Deine Sounds",
		ToggleYourSound = "Ausgewählten Sound aktivieren",
		KeybindBtn = "Toggle-Taste: ",
		PressKeyPrompt = "Taste drücken (Links-/Rechtsklick blockiert)...",
		MouseBlocked = "Linke und rechte Maustaste sind blockiert! Wähle eine Tastaturtaste.",
		KeyUpdated = "Taste gesetzt auf: ",
		Language = "Sprache",
		AutoSave12 = "Skriptänderungen alle 12s speichern",
		AutoSaveOnStart = "Automatisches Speichern beim Start",
		UnloadBtn = "Skript Enternal-Void entladen",
		UnloadDisclaimer = "nach dem Entladen des Skripts werden alle Funktionen automatisch deaktiviert, aber keine Sorge: Wenn Autosave und Autostart aktiviert waren, bleiben deine Einstellungen gespeichert und starten beim nächsten Ausführen über deinen Executor :>",
		SoundSaved = "Zu Deine Sounds hinzugefügt: ",
		InvalidSound = "Gib eine gültige Sound-URL oder ID ein.",
		DefaultRestored = "Standardmodus wiederhergestellt (Englisch, Dunkelgrün, Weiß).",
		AutoStartEnabled = "Automatisches Speichern beim Start aktiviert.",
		StyleApplied = "GUI-Stil gesetzt: ",
	},
	es = {
		ScriptName = "Enternal-Void (ES)",
		TabSettings = "Ajustes",
		SecStyles = "Estilos GUI y colores",
		SecSound = "Sonidos de notificación",
		SecKeybind = "Tecla abrir/cerrar",
		SecLanguage = "Idioma (8)",
		SecSave = "Guardado del script",
		SecUnload = "Control del script",
		GuiStyle = "Estilo GUI",
		GuiColor = "Color GUI (18)",
		TextColor = "Color de letras (10)",
		MuteSound = "Silenciar sonido de notificaciones",
		CustomSoundUrl = "URL o ID de sonido personalizado",
		CustomSoundPlaceholder = "Pega enlace URL o ID de sonido...",
		SaveSound = "Guardar en Tus sonidos",
		YourSounds = "Tus sonidos",
		ToggleYourSound = "Activar tu sonido elegido",
		KeybindBtn = "Tecla del panel: ",
		PressKeyPrompt = "Pulsa una tecla (Clic izq./der. bloqueado)...",
		MouseBlocked = "¡Los botones izquierdo y derecho del ratón están bloqueados! Usa una tecla.",
		KeyUpdated = "Tecla asignada: ",
		Language = "Idioma",
		AutoSave12 = "Guardar cambios cada 12s",
		AutoSaveOnStart = "Guardado automático al iniciar",
		UnloadBtn = "Descargar script Enternal-Void",
		UnloadDisclaimer = "al descargar el script todas las funciones se apagarán automáticamente, pero tranquilo: si tenías autoguardado y autoarranque activos, tu configuración se recordará y se cargará al volver a ejecutarlo en tu executor :>",
		SoundSaved = "Añadido a Tus sonidos: ",
		InvalidSound = "Introduce un enlace URL o ID válido.",
		DefaultRestored = "Modo por defecto restaurado (Inglés, Verde oscuro, Blanco).",
		AutoStartEnabled = "Guardado automático al iniciar activado.",
		StyleApplied = "Estilo GUI aplicado: ",
	},
	fr = {
		ScriptName = "Enternal-Void (FR)",
		TabSettings = "Paramètres",
		SecStyles = "Styles GUI et couleurs",
		SecSound = "Sons de notification",
		SecKeybind = "Touche ouvrir/fermer",
		SecLanguage = "Langue (8)",
		SecSave = "Sauvegarde du script",
		SecUnload = "Contrôle du script",
		GuiStyle = "Style GUI",
		GuiColor = "Couleur GUI (18)",
		TextColor = "Couleur du texte (10)",
		MuteSound = "Couper le son des notifications",
		CustomSoundUrl = "URL ou ID du son personnalisé",
		CustomSoundPlaceholder = "Coller l'URL ou l'ID du son...",
		SaveSound = "Enregistrer dans Vos sons",
		YourSounds = "Vos sons",
		ToggleYourSound = "Activer votre son sélectionné",
		KeybindBtn = "Touche du panneau : ",
		PressKeyPrompt = "Appuyez sur une touche (Clic gauche/droit bloqué)...",
		MouseBlocked = "Les clics gauche et droit de la souris sont bloqués ! Choisissez une touche.",
		KeyUpdated = "Touche définie : ",
		Language = "Langue",
		AutoSave12 = "Enregistrer les changements toutes les 12s",
		AutoSaveOnStart = "Sauvegarde auto au démarrage",
		UnloadBtn = "Décharger le script Enternal-Void",
		UnloadDisclaimer = "après le déchargement du script, toutes les fonctions seront désactivées automatiquement, mais pas d'inquiétude : si la sauvegarde auto et le lancement auto étaient activés, vos réglages seront mémorisés au prochain lancement via votre exécuteur :>",
		SoundSaved = "Ajouté à Vos sons : ",
		InvalidSound = "Entrez un lien URL ou un ID audio valide.",
		DefaultRestored = "Mode par défaut restauré (Anglais, Vert foncé, Texte blanc).",
		AutoStartEnabled = "Sauvegarde auto au démarrage activée.",
		StyleApplied = "Style GUI appliqué : ",
	},
	it = {
		ScriptName = "Enternal-Void (IT)",
		TabSettings = "Impostazioni",
		SecStyles = "Stili GUI e colori",
		SecSound = "Suoni di notifica",
		SecKeybind = "Tasto apri/chiudi",
		SecLanguage = "Lingua (8)",
		SecSave = "Salvataggio script",
		SecUnload = "Controllo script",
		GuiStyle = "Stile GUI",
		GuiColor = "Colore GUI (18)",
		TextColor = "Colore testo (10)",
		MuteSound = "Disattiva audio notifiche",
		CustomSoundUrl = "URL o ID suono personalizzato",
		CustomSoundPlaceholder = "Incolla URL o ID audio...",
		SaveSound = "Salva in I tuoi suoni",
		YourSounds = "I tuoi suoni",
		ToggleYourSound = "Attiva il tuo suono selezionato",
		KeybindBtn = "Tasto pannello: ",
		PressKeyPrompt = "Premi un tasto (Tasto sx/dx mouse bloccato)...",
		MouseBlocked = "I pulsanti sinistro e destro del mouse sono bloccati! Premi un tasto.",
		KeyUpdated = "Tasto impostato su: ",
		Language = "Lingua",
		AutoSave12 = "Salva modifiche ogni 12s",
		AutoSaveOnStart = "Salvataggio automatico all'avvio",
		UnloadBtn = "Scarica script Enternal-Void",
		UnloadDisclaimer = "dopo aver scaricato lo script tutte le funzioni verranno disattivate automaticamente, ma niente paura: se avevi attivato salvataggio automatico e avvio automatico, le tue impostazioni resteranno salvate al prossimo avvio tramite executor :>",
		SoundSaved = "Aggiunto a I tuoi suoni: ",
		InvalidSound = "Inserisci un link URL o ID audio valido.",
		DefaultRestored = "Modalità predefinita ripristinata (Inglese, Verde scuro, Bianco).",
		AutoStartEnabled = "Salvataggio automatico all'avvio attivato.",
		StyleApplied = "Stile GUI applicato: ",
	},
	pt = {
		ScriptName = "Enternal-Void (PT)",
		TabSettings = "Configurações",
		SecStyles = "Estilos GUI e cores",
		SecSound = "Sons de notificação",
		SecKeybind = "Tecla abrir/fechar",
		SecLanguage = "Idioma (8)",
		SecSave = "Salvar script",
		SecUnload = "Controle do script",
		GuiStyle = "Estilo GUI",
		GuiColor = "Cor da GUI (18)",
		TextColor = "Cor das letras (10)",
		MuteSound = "Silenciar som das notificações",
		CustomSoundUrl = "URL ou ID de som personalizado",
		CustomSoundPlaceholder = "Cole a URL ou ID do áudio...",
		SaveSound = "Salvar em Seus sons",
		YourSounds = "Seus sons",
		ToggleYourSound = "Ativar seu som escolhido",
		KeybindBtn = "Tecla do painel: ",
		PressKeyPrompt = "Pressione uma tecla (Botão esq./dir. bloqueado)...",
		MouseBlocked = "Botões esquerdo e direito do mouse bloqueados! Escolha uma tecla.",
		KeyUpdated = "Tecla definida para: ",
		Language = "Idioma",
		AutoSave12 = "Salvar alterações a cada 12s",
		AutoSaveOnStart = "Salvar automaticamente ao iniciar",
		UnloadBtn = "Descarregar script Enternal-Void",
		UnloadDisclaimer = "após descarregar o script todas as funções serão desligadas automaticamente, mas fique tranquilo: se você ativou salvamento automático e início automático, sua configuração ficará salva para a próxima execução no seu executor :>",
		SoundSaved = "Adicionado a Seus sons: ",
		InvalidSound = "Insira um link URL ou ID de áudio válido.",
		DefaultRestored = "Modo padrão restaurado (Inglês, Verde-escuro, Texto branco).",
		AutoStartEnabled = "Salvar automaticamente ao iniciar ativado.",
		StyleApplied = "Estilo GUI aplicado: ",
	},
	uk = {
		ScriptName = "Enternal-Void (UA)",
		TabSettings = "Налаштування",
		SecStyles = "Стилі GUI та кольори",
		SecSound = "Звуки сповіщень",
		SecKeybind = "Клавіша відкриття/закриття",
		SecLanguage = "Мова (8)",
		SecSave = "Збереження скрипту",
		SecUnload = "Керування скриптом",
		GuiStyle = "Стиль GUI",
		GuiColor = "Колір GUI (18)",
		TextColor = "Колір літер (10)",
		MuteSound = "Вимкнути звук сповіщень",
		CustomSoundUrl = "Власне URL-посилання або ID звуку",
		CustomSoundPlaceholder = "Вставте посилання URL або ID звуку...",
		SaveSound = "Зберегти у Твої звуки",
		YourSounds = "Твої звуки",
		ToggleYourSound = "Увімкнути обраний звук",
		KeybindBtn = "Клавіша панелі: ",
		PressKeyPrompt = "Натисніть клавішу (ЛКМ/ПКМ заблоковано)...",
		MouseBlocked = "Ліва та права кнопки миші заблоковані! Оберіть клавішу.",
		KeyUpdated = "Призначено клавішу: ",
		Language = "Мова",
		AutoSave12 = "Зберігати зміни скрипту кожні 12с",
		AutoSaveOnStart = "Автозбереження під час запуску",
		UnloadBtn = "Вивантажити скрипт Enternal-Void",
		UnloadDisclaimer = "після вивантаження скрипту всі функції буде вимкнено автоматично, але не хвилюйтеся: якщо було ввімкнено автозбереження та автозапуск, ваші налаштування запам'ятаються і запустяться під час наступного запуску через ваш екзекутор :>",
		SoundSaved = "Додано до Твої звуки: ",
		InvalidSound = "Введіть коректне посилання URL або ID звуку.",
		DefaultRestored = "Відновлено стандартний режим (Англійська, Темно-зелений, Білий).",
		AutoStartEnabled = "Автозбереження під час запуску ввімкнено.",
		StyleApplied = "Застосовано стиль GUI: ",
	},
}

local function makeDefaultState()
	return {
		GuiStyle = "mojstyl",
		GuiColorName = "DarkGreen",
		GuiColorHex = "#0b3d20",
		TextColorName = "PureWhite",
		TextColorHex = "#ffffff",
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

local function findGuiColorHex(name)
	for _, c in ipairs(GUI_COLORS) do
		if c.Name == name then
			return c.Hex
		end
	end
	return "#0b3d20"
end

local function findTextColorHex(name)
	for _, c in ipairs(TEXT_COLORS) do
		if c.Name == name then
			return c.Hex
		end
	end
	return "#ffffff"
end

local function getGuiColorNames()
	local list = {}
	for _, c in ipairs(GUI_COLORS) do
		table.insert(list, c.Name)
	end
	return list
end

local function getTextColorNames()
	local list = {}
	for _, c in ipairs(TEXT_COLORS) do
		table.insert(list, c.Name)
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
		if l.Label == label then
			return l.Code
		end
	end
	return "en"
end

local function setTitleSafe(obj, text)
	if not obj or type(text) ~= "string" then return end
	pcall(function()
		if typeof(obj.SetTitle) == "function" then
			obj:SetTitle(text)
		elseif typeof(obj.Set) == "function" then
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
					local lbl = sub:FindFirstChildWhichIsA("TextLabel", true)
					if lbl then
						lbl.Text = text
					end
				end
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

	if type(saved) == "table" and saved.AutoSaveOnStart == true then
		for k, v in pairs(saved) do
			if base[k] ~= nil then
				base[k] = v
			end
		end
		if type(saved.YourSounds) ~= "table" or #saved.YourSounds == 0 then
			base.YourSounds = { { Label = "Default Chime", Url = DEFAULT_SOUND } }
		end
		base.AutoSaveOnStart = true
		base.AutoSave12s = saved.AutoSave12s == true
	else
		base.LanguageCode = "en"
		base.LanguageLabel = "🇬🇧 English"
		base.GuiColorName = "DarkGreen"
		base.GuiColorHex = "#0b3d20"
		base.TextColorName = "PureWhite"
		base.TextColorHex = "#ffffff"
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

	EV.RegisterTab = function(tabObj, langKey)
		if tabObj and type(langKey) == "string" then
			EV.TabRegistry[langKey] = tabObj
			setTitleSafe(tabObj, t(langKey))
		end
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
		playNotificationSound()
		if WindUI and typeof(WindUI.Notify) == "function" then
			pcall(function()
				WindUI:Notify({
					Title = customTitle or t("ScriptName"),
					Content = msg,
					Icon = "bell",
					Duration = 3,
					Sound = not State.MuteSound,
				})
			end)
		end
	end

	EV.Notify = function(content, title)
		notify(content, title)
	end
	EV.PlaySound = playNotificationSound

	local function persistNow()
		if not alive then return end
		State.GuiColorHex = findGuiColorHex(State.GuiColorName)
		State.TextColorHex = findTextColorHex(State.TextColorName)
		EV.SavedSettings = State
		EV.SettingsState = State
		writeConfigFile(State)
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

		local guiColor = Color3.fromHex(findGuiColorHex(State.GuiColorName))
		local textColor = Color3.fromHex(findTextColorHex(State.TextColorName))
		local preset = STYLE_PRESETS[State.GuiStyle] or STYLE_PRESETS["mojstyl"]
		local strokeColor = preset.StrokeHex and Color3.fromHex(preset.StrokeHex) or guiColor
		local gradA = preset.GradA or guiColor:Lerp(Color3.new(0, 0, 0), 0.35)
		local gradB = preset.GradB or guiColor:Lerp(Color3.new(1, 1, 1), 0.25)

		pcall(function()
			if Window and typeof(Window.SetTitle) == "function" then
				Window:SetTitle(t("ScriptName"))
			end
		end)

		pcall(function()
			local themeName = "EVStyle_" .. tostring(State.GuiStyle) .. "_" .. tostring(State.GuiColorName) .. "_" .. tostring(State.TextColorName)
			if WindUI and typeof(WindUI.AddTheme) == "function" then
				WindUI:AddTheme({
					Name = themeName,
					Accent = guiColor,
					Text = textColor,
					Primary = gradB,
					Secondary = strokeColor,
					Outline = strokeColor,
				})
			end
			if Window and typeof(Window.SetTheme) == "function" then
				Window:SetTheme(themeName)
			elseif WindUI and typeof(WindUI.SetTheme) == "function" then
				WindUI:SetTheme(themeName)
			end
		end)

		pcall(function()
			for _, root in ipairs(findTargetGuis()) do
				for _, desc in ipairs(root:GetDescendants()) do
					if desc:IsA("TextLabel") or desc:IsA("TextButton") or desc:IsA("TextBox") then
						desc.TextColor3 = textColor
						if desc.Text == "Enternal-Void" or desc.Text:find("^Enternal%-Void") then
							desc.Text = t("ScriptName")
						end
					elseif desc:IsA("UIStroke") then
						desc.Color = strokeColor
						desc.Thickness = preset.StrokeThickness or 1.5
					elseif desc:IsA("Frame") or desc:IsA("ScrollingFrame") then
						if desc.BackgroundTransparency < 0.98 and desc.Size ~= UDim2.fromScale(1, 1) then
							desc.BackgroundColor3 = guiColor
							if State.GuiStyle ~= "mojstyl" and desc.AbsoluteSize.X > 140 and desc.AbsoluteSize.Y > 40 then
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

		if State.AutoSave12s then
			persistNow()
		end
	end

	local allTabTranslations = {}
	for _, langDict in pairs(TRANSLATIONS) do
		if langDict.TabSettings then
			allTabTranslations[langDict.TabSettings] = true
		end
	end

	local function updateTabLabelsInGuis(newTabText)
		pcall(function()
			for _, root in ipairs(findTargetGuis()) do
				for _, lbl in ipairs(root:GetDescendants()) do
					if (lbl:IsA("TextLabel") or lbl:IsA("TextButton")) and allTabTranslations[lbl.Text] then
						lbl.Text = newTabText
					end
				end
			end
		end)
	end

	local function refreshAllTexts()
		if not alive then return end
		local tabText = t("TabSettings")
		setTitleSafe(uiElements.Tab, tabText)
		updateTabLabelsInGuis(tabText)

		for langKey, tabObj in pairs(EV.TabRegistry) do
			setTitleSafe(tabObj, t(langKey))
		end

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

		pcall(function()
			if Window and typeof(Window.SetTitle) == "function" then
				Window:SetTitle(t("ScriptName"))
			end
		end)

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

	local Tab = registerEl("Tab", Window:Tab({
		Title = t("TabSettings"),
		Icon = "settings",
		Locked = false,
	}))
	EV.Tabs.settings = Tab
	EV.TabRegistry.TabSettings = Tab

	-- 1. Style GUI i kolory (18 GUI + 10 liter + 6 stylow)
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
						State.GuiColorHex = findGuiColorHex(preset.GuiColor)
						setDropdownValuesSafe(GuiColorDropdown, getGuiColorNames(), State.GuiColorName)
					end
					if preset.TextColor then
						State.TextColorName = preset.TextColor
						State.TextColorHex = findTextColorHex(preset.TextColor)
						setDropdownValuesSafe(TextColorDropdown, getTextColorNames(), State.TextColorName)
					end
				end
				applyVisualStyleAndColors()
				notify(t("StyleApplied") .. val)
			end
		end,
	}))

	GuiColorDropdown = registerEl("GuiColor", SecStyles:Dropdown({
		Title = t("GuiColor"),
		Icon = "droplet",
		Values = getGuiColorNames(),
		Value = State.GuiColorName,
		Callback = function(val)
			if not alive then return end
			if type(val) == "table" then val = val[1] end
			if type(val) == "string" and val ~= "" then
				State.GuiColorName = val
				State.GuiColorHex = findGuiColorHex(val)
				applyVisualStyleAndColors()
			end
		end,
	}))

	TextColorDropdown = registerEl("TextColor", SecStyles:Dropdown({
		Title = t("TextColor"),
		Icon = "type",
		Values = getTextColorNames(),
		Value = State.TextColorName,
		Callback = function(val)
			if not alive then return end
			if type(val) == "table" then val = val[1] end
			if type(val) == "string" and val ~= "" then
				State.TextColorName = val
				State.TextColorHex = findTextColorHex(val)
				applyVisualStyleAndColors()
			end
		end,
	}))

	-- 2. Jezyki (8 jezykow z flagami i nazwami w swoim jezyku)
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
				applyVisualStyleAndColors()
				if State.AutoSave12s or State.AutoSaveOnStart then
					persistNow()
				end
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
				persistNow()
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
			if not norm then
				notify(t("InvalidSound"))
				return
			end
			local idx = #State.YourSounds + 1
			local label = "Sound #" .. tostring(idx) .. " (" .. norm .. ")"
			table.insert(State.YourSounds, { Label = label, Url = norm })
			State.SelectedSoundLabel = label
			setDropdownValuesSafe(YourSoundsDropdown, getYourSoundLabels(), label)
			if State.AutoSave12s or State.AutoSaveOnStart then
				persistNow()
			end
			notify(t("SoundSaved") .. label)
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
					persistNow()
				end
				if State.YourSoundEnabled and not State.MuteSound then
					playNotificationSound()
				end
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
				persistNow()
			end
			if State.YourSoundEnabled and not State.MuteSound then
				playNotificationSound()
			end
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
				notify(t("MouseBlocked"))
				return
			end

			if input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode ~= Enum.KeyCode.Unknown then
				waitingForKey = false
				State.ToggleKeyName = input.KeyCode.Name
				setTitleSafe(uiElements.KeybindBtn, t("KeybindBtn") .. tostring(State.ToggleKeyName))
				if State.AutoSave12s or State.AutoSaveOnStart then
					persistNow()
				end
				notify(t("KeyUpdated") .. tostring(State.ToggleKeyName))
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
				persistNow()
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
				persistNow()
				notify(t("AutoStartEnabled"))
			else
				local fresh = makeDefaultState()
				for k, val in pairs(fresh) do
					State[k] = val
				end
				State.AutoSaveOnStart = false
				State.AutoSave12s = false
				writeConfigFile(State)
				refreshAllTexts()
				applyVisualStyleAndColors()
				notify(t("DefaultRestored"))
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
				persistNow()
			end
			fullUnload()
		end,
	}))

	-- Petla zapisu co 12 sekund
	task.spawn(function()
		while alive do
			task.wait(12)
			if not alive then break end
			if State.AutoSave12s then
				persistNow()
			end
		end
	end)

	refreshAllTexts()
	applyVisualStyleAndColors()

	local api = {
		Tab = Tab,
		State = State,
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
