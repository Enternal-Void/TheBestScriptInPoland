local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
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

-- Podstawowe + 20 nowych kolorow (ciemne/wywazone dla GUI i dopasowane dla liter) + Rainbow
local COLORS_MAP = {
	-- Oryginalne
	Black         = Color3.fromRGB(5, 5, 7),
	White         = Color3.fromRGB(195, 200, 208),
	Red           = Color3.fromRGB(130, 18, 34),
	Orange        = Color3.fromRGB(135, 54, 10),
	Gold          = Color3.fromRGB(130, 96, 18),
	Yellow        = Color3.fromRGB(145, 132, 16),
	Lime          = Color3.fromRGB(82, 125, 8),
	Green         = Color3.fromRGB(18, 95, 28),
	Mint          = Color3.fromRGB(10, 105, 72),
	Turquoise     = Color3.fromRGB(10, 95, 92),
	Cyan          = Color3.fromRGB(10, 86, 110),
	Blue          = Color3.fromRGB(18, 52, 118),
	Navy          = Color3.fromRGB(20, 22, 105),
	Purple        = Color3.fromRGB(56, 18, 115),
	Violet        = Color3.fromRGB(86, 14, 118),
	Pink          = Color3.fromRGB(115, 16, 88),
	Magenta       = Color3.fromRGB(115, 8, 54),
	Coral         = Color3.fromRGB(125, 36, 36),
	Brown         = Color3.fromRGB(78, 40, 20),
	Gray          = Color3.fromRGB(54, 57, 64),

	-- 20 nowych kolorow
	Crimson       = Color3.fromRGB(112, 14, 28),
	Ruby          = Color3.fromRGB(122, 16, 48),
	Burgundy      = Color3.fromRGB(92, 12, 26),
	Amber         = Color3.fromRGB(138, 76, 12),
	Ochre         = Color3.fromRGB(124, 88, 22),
	Olive         = Color3.fromRGB(72, 92, 20),
	Emerald       = Color3.fromRGB(14, 102, 46),
	Jade          = Color3.fromRGB(16, 98, 66),
	Teal          = Color3.fromRGB(12, 88, 96),
	Cobalt        = Color3.fromRGB(20, 62, 124),
	Sapphire      = Color3.fromRGB(22, 42, 112),
	Indigo        = Color3.fromRGB(44, 24, 114),
	Amethyst      = Color3.fromRGB(76, 28, 118),
	Plum          = Color3.fromRGB(92, 22, 94),
	Rose          = Color3.fromRGB(124, 34, 66),
	Salmon        = Color3.fromRGB(132, 56, 52),
	Bronze        = Color3.fromRGB(96, 56, 24),
	Slate         = Color3.fromRGB(44, 54, 68),
	Charcoal      = Color3.fromRGB(28, 30, 36),
	Silver        = Color3.fromRGB(158, 164, 174),

	Rainbow       = Color3.fromRGB(130, 18, 34),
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

-- 12 jezykow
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
}

local TRANSLATIONS = {
	en = {
		ScriptName = "Enternal-Void", TabSettings = "Settings", SecColors = "GUI Colors", SecSound = "Notification Sounds",
		SecKeybind = "Toggle Keybind", SecLanguage = "Language (12) & Language GUI", SecSave = "Save & Auto-Load", SecUnload = "Script Control",
		GuiColor = "GUI Color (40 + Rainbow)", SearchGuiColor = "Search GUI Color", TextColor = "Text Color (40 + Rainbow)",
		SearchTextColor = "Search Text Color", SearchPlaceholder = "Type first letters (e.g. r)...",
		MuteSound = "Mute Notification Sound", CustomSoundUrl = "Custom Sound URL or ID",
		CustomSoundPlaceholder = "Paste asset/audio link or ID...", SaveSound = "Save Sound to Your Sounds",
		YourSounds = "Your Sounds", ToggleYourSound = "Enable Your Selected Sound", KeybindBtn = "Toggle Key: ",
		PressKeyPrompt = "Press any key (LMB/RMB blocked)...", Language = "Language (12)", SearchLanguage = "Search Language",
		LanguageRestartNotice = "Restart the Enternal-Void script to apply the language change. Saved in memory until unload.",
		AutoSave12 = "Save Script Every 12s", AutoSaveOnStart = "Auto-Save on Startup", UnloadBtn = "Unload Script Enternal-Void",
		UnloadDisclaimer = "after unloading the script all features will be turned off automatically, but don't worry if you had auto-save and auto-run enabled your script setting will be remembered and on the next launch of the script through your executor your setting will start :>",
		SeparateInfo = "Language GUI active for this language version.",
	},
	pl = {
		ScriptName = "Enternal-Void", TabSettings = "Ustawienia", SecColors = "Kolory GUI", SecSound = "Dźwięki powiadomień",
		SecKeybind = "Klawisz otwierania i zamykania", SecLanguage = "Język (12) i GUI językowe", SecSave = "Zapisy skryptu", SecUnload = "Zarządzanie skryptem",
		GuiColor = "Kolor GUI (40 + Rainbow)", SearchGuiColor = "Szukaj koloru GUI", TextColor = "Kolor liter (40 + Rainbow)",
		SearchTextColor = "Szukaj koloru liter", SearchPlaceholder = "Wpisz np. r...",
		MuteSound = "Wycisz dźwięk powiadomień", CustomSoundUrl = "Własny link URL lub ID dźwięku",
		CustomSoundPlaceholder = "Wklej link URL / ID dźwięku...", SaveSound = "Zapisz dźwięk do Twoje dźwięki",
		YourSounds = "Twoje dźwięki", ToggleYourSound = "Włącz wybrany dźwięk", KeybindBtn = "Klawisz panelu: ",
		PressKeyPrompt = "Wciśnij klawisz (LPM/PPM zablokowane)...", Language = "Język (12)", SearchLanguage = "Szukaj języka",
		LanguageRestartNotice = "Zrestartuj skrypt Enternal-Void, aby zmienić język. Wybór jest zapamiętany i zastosuje się przy wyłączeniu skryptu.",
		AutoSave12 = "Zapisuj zmiany skryptu co 12s", AutoSaveOnStart = "Automatyczne zapisywanie przy uruchomieniu", UnloadBtn = "Rozładuj skrypt Enternal-Void",
		UnloadDisclaimer = "po rozładowaniu skryptu wszystkie funkcje zostaną wyłączone samodzielnie, ale spokojnie — jeżeli miałeś włączony autozapis i autoodpalanie, twoje ustawienie skryptu się zapamięta i przy następnym uruchomieniu skryptu przez swój executor odpali się twoje ustawienie :>",
		SeparateInfo = "Aktywne GUI dla tej wersji językowej.",
	},
	de = {
		ScriptName = "Enternal-Void", TabSettings = "Einstellungen", SecColors = "GUI-Farben", SecSound = "Benachrichtigungstöne",
		SecKeybind = "Öffnen/Schließen-Taste", SecLanguage = "Sprache (12) & Sprach-GUI", SecSave = "Skript speichern", SecUnload = "Skriptsteuerung",
		GuiColor = "GUI-Farbe (40 + Rainbow)", SearchGuiColor = "GUI-Farbe suchen", TextColor = "Schriftfarbe (40 + Rainbow)",
		SearchTextColor = "Schriftfarbe suchen", SearchPlaceholder = "Anfangsbuchstaben tippen (z. B. r)...",
		MuteSound = "Benachrichtigungston stummschalten", CustomSoundUrl = "Eigene Sound-URL oder ID",
		CustomSoundPlaceholder = "Audio-URL oder ID einfügen...", SaveSound = "Sound zu Deine Sounds speichern",
		YourSounds = "Deine Sounds", ToggleYourSound = "Ausgewählten Sound aktivieren", KeybindBtn = "Toggle-Taste: ",
		PressKeyPrompt = "Taste drücken (Links-/Rechtsklick blockiert)...", Language = "Sprache (12)", SearchLanguage = "Sprache suchen",
		LanguageRestartNotice = "Starte das Skript Enternal-Void neu, um die Sprache zu ändern. Im Speicher bis zum Entladen vorgemerkt.",
		AutoSave12 = "Skriptänderungen alle 12s speichern", AutoSaveOnStart = "Automatisches Speichern beim Start", UnloadBtn = "Skript Enternal-Void entladen",
		UnloadDisclaimer = "nach dem Entladen des Skripts werden alle Funktionen automatisch deaktiviert, aber keine Sorge: Wenn Autosave und Autostart aktiviert waren, bleiben deine Einstellungen gespeichert und starten beim nächsten Ausführen über deinen Executor :>",
		SeparateInfo = "Sprach-GUI für diese Sprachversion aktiv.",
	},
	es = {
		ScriptName = "Enternal-Void", TabSettings = "Ajustes", SecColors = "Colores GUI", SecSound = "Sonidos de notificación",
		SecKeybind = "Tecla abrir/cerrar", SecLanguage = "Idioma (12) y GUI de idioma", SecSave = "Guardado del script", SecUnload = "Control del script",
		GuiColor = "Color GUI (40 + Rainbow)", SearchGuiColor = "Buscar color GUI", TextColor = "Color de letras (40 + Rainbow)",
		SearchTextColor = "Buscar color de letras", SearchPlaceholder = "Escribe letras (ej. r)...",
		MuteSound = "Silenciar sonido de notificaciones", CustomSoundUrl = "URL o ID de sonido personalizado",
		CustomSoundPlaceholder = "Pega enlace URL o ID de sonido...", SaveSound = "Guardar en Tus sonidos",
		YourSounds = "Tus sonidos", ToggleYourSound = "Activar tu sonido elegido", KeybindBtn = "Tecla del panel: ",
		PressKeyPrompt = "Pulsa una tecla (Clic izq./der. bloqueado)...", Language = "Idioma (12)", SearchLanguage = "Buscar idioma",
		LanguageRestartNotice = "Reinicia el script Enternal-Void para cambiar el idioma. Guardado en memoria hasta descargar.",
		AutoSave12 = "Guardar cambios cada 12s", AutoSaveOnStart = "Guardado automático al iniciar", UnloadBtn = "Descargar script Enternal-Void",
		UnloadDisclaimer = "al descargar el script todas las funciones se apagarán automáticamente, pero tranquilo: si tenías autoguardado y autoarranque activos, tu configuración se recordará y se cargará al volver a ejecutarlo en tu executor :>",
		SeparateInfo = "GUI de idioma activa para esta versión.",
	},
	fr = {
		ScriptName = "Enternal-Void", TabSettings = "Paramètres", SecColors = "Couleurs GUI", SecSound = "Sons de notification",
		SecKeybind = "Touche ouvrir/fermer", SecLanguage = "Langue (12) & GUI langue", SecSave = "Sauvegarde du script", SecUnload = "Contrôle du script",
		GuiColor = "Couleur GUI (40 + Rainbow)", SearchGuiColor = "Rechercher couleur GUI", TextColor = "Couleur du texte (40 + Rainbow)",
		SearchTextColor = "Rechercher couleur texte", SearchPlaceholder = "Tapez des lettres (ex. r)...",
		MuteSound = "Couper le son des notifications", CustomSoundUrl = "URL ou ID du son personnalisé",
		CustomSoundPlaceholder = "Coller l'URL ou l'ID du son...", SaveSound = "Enregistrer dans Vos sons",
		YourSounds = "Vos sons", ToggleYourSound = "Activer votre son sélectionné", KeybindBtn = "Touche du panneau : ",
		PressKeyPrompt = "Appuyez sur une touche (Clic gauche/droit bloqué)...", Language = "Langue (12)", SearchLanguage = "Rechercher langue",
		LanguageRestartNotice = "Redémarrez le script Enternal-Void pour changer de langue. Mémorisé jusqu'au déchargement.",
		AutoSave12 = "Enregistrer les changements toutes les 12s", AutoSaveOnStart = "Sauvegarde auto au démarrage", UnloadBtn = "Décharger le script Enternal-Void",
		UnloadDisclaimer = "après le déchargement du script, toutes les fonctions seront désactivées automatiquement, mais pas d'inquiétude : si la sauvegarde auto et le lancement auto étaient activés, vos réglages seront mémorisés au prochain lancement via votre exécuteur :>",
		SeparateInfo = "GUI active pour cette version linguistique.",
	},
	it = {
		ScriptName = "Enternal-Void", TabSettings = "Impostazioni", SecColors = "Colori GUI", SecSound = "Suoni di notifica",
		SecKeybind = "Tasto apri/chiudi", SecLanguage = "Lingua (12) & GUI lingua", SecSave = "Salvataggio script", SecUnload = "Controllo script",
		GuiColor = "Colore GUI (40 + Rainbow)", SearchGuiColor = "Cerca colore GUI", TextColor = "Colore testo (40 + Rainbow)",
		SearchTextColor = "Cerca colore testo", SearchPlaceholder = "Scrivi lettere (es. r)...",
		MuteSound = "Disattiva audio notifiche", CustomSoundUrl = "URL o ID suono personalizzato",
		CustomSoundPlaceholder = "Incolla URL o ID audio...", SaveSound = "Salva in I tuoi suoni",
		YourSounds = "I tuoi suoni", ToggleYourSound = "Attiva il tuo suono selezionato", KeybindBtn = "Tasto pannello: ",
		PressKeyPrompt = "Premi un tasto (Tasto sx/dx mouse bloccato)...", Language = "Lingua (12)", SearchLanguage = "Cerca lingua",
		LanguageRestartNotice = "Riavvia lo script Enternal-Void per cambiare lingua. Salvato in memoria fino allo scaricamento.",
		AutoSave12 = "Salva modifiche ogni 12s", AutoSaveOnStart = "Salvataggio automatico all'avvio", UnloadBtn = "Scarica script Enternal-Void",
		UnloadDisclaimer = "dopo aver scaricato lo script tutte le funzioni verranno disattivate automaticamente, ma niente paura: se avevi attivato salvataggio automatico e avvio automatico, le tue impostazioni resteranno salvate al prossimo avvio tramite executor :>",
		SeparateInfo = "GUI attiva per questa versione linguistica.",
	},
	pt = {
		ScriptName = "Enternal-Void", TabSettings = "Configurações", SecColors = "Cores GUI", SecSound = "Sons de notificação",
		SecKeybind = "Tecla abrir/fechar", SecLanguage = "Idioma (12) e GUI de idioma", SecSave = "Salvar script", SecUnload = "Controle do script",
		GuiColor = "Cor da GUI (40 + Rainbow)", SearchGuiColor = "Buscar cor da GUI", TextColor = "Cor das letras (40 + Rainbow)",
		SearchTextColor = "Buscar cor das letras", SearchPlaceholder = "Digite letras (ex. r)...",
		MuteSound = "Silenciar som das notificações", CustomSoundUrl = "URL ou ID de som personalizado",
		CustomSoundPlaceholder = "Cole a URL ou ID do áudio...", SaveSound = "Salvar em Seus sons",
		YourSounds = "Seus sons", ToggleYourSound = "Ativar seu som escolhido", KeybindBtn = "Tecla do painel: ",
		PressKeyPrompt = "Pressione uma tecla (Botão esq./dir. bloqueado)...", Language = "Idioma (12)", SearchLanguage = "Buscar idioma",
		LanguageRestartNotice = "Reinicie o script Enternal-Void para alterar o idioma. Salvo na memória até descarregar.",
		AutoSave12 = "Salvar alterações a cada 12s", AutoSaveOnStart = "Salvar automaticamente ao iniciar", UnloadBtn = "Descarregar script Enternal-Void",
		UnloadDisclaimer = "após descarregar o script todas as funções serão desligadas automaticamente, mas fique tranquilo: se você ativou salvamento automático e início automático, sua configuração ficará salva para a próxima execução no seu executor :>",
		SeparateInfo = "GUI ativa para esta versão de idioma.",
	},
	uk = {
		ScriptName = "Enternal-Void", TabSettings = "Налаштування", SecColors = "Кольори GUI", SecSound = "Звуки сповіщень",
		SecKeybind = "Клавіша відкриття/закриття", SecLanguage = "Мова (12) та мовне GUI", SecSave = "Збереження скрипту", SecUnload = "Керування скриптом",
		GuiColor = "Колір GUI (40 + Rainbow)", SearchGuiColor = "Пошук кольору GUI", TextColor = "Колір літер (40 + Rainbow)",
		SearchTextColor = "Пошук кольору літер", SearchPlaceholder = "Введіть літери (напр. r)...",
		MuteSound = "Вимкнути звук сповіщень", CustomSoundUrl = "Власне URL-посилання або ID звуку",
		CustomSoundPlaceholder = "Вставте посилання URL або ID звуку...", SaveSound = "Зберегти у Твої звуки",
		YourSounds = "Твої звуки", ToggleYourSound = "Увімкнути обраний звук", KeybindBtn = "Клавіша панелі: ",
		PressKeyPrompt = "Натисніть клавішу (ЛКМ/ПКМ заблоковано)...", Language = "Мова (12)", SearchLanguage = "Пошук мови",
		LanguageRestartNotice = "Перезапустіть скрипт Enternal-Void, щоб змінити мову. Збережено в пам'яті до вивантаження.",
		AutoSave12 = "Зберігати зміни скрипту кожні 12с", AutoSaveOnStart = "Автозбереження під час запуску", UnloadBtn = "Вивантажити скрипт Enternal-Void",
		UnloadDisclaimer = "після вивантаження скрипту всі функції буде вимкнено автоматично, але не хвилюйтеся: якщо було ввімкнено автозбереження та автозапуск, ваші налаштування запам'ятаються і запустяться під час наступного запуску через ваш екзекутор :>",
		SeparateInfo = "Активне GUI для цієї мовної версії.",
	},
	cs = {
		ScriptName = "Enternal-Void", TabSettings = "Nastavení", SecColors = "Barvy GUI", SecSound = "Zvuky oznámení",
		SecKeybind = "Klávesa otevření/zavření", SecLanguage = "Jazyk (12) a jazykové GUI", SecSave = "Ukládání skriptu", SecUnload = "Ovládání skriptu",
		GuiColor = "Barva GUI (40 + Rainbow)", SearchGuiColor = "Hledat barvu GUI", TextColor = "Barva písma (40 + Rainbow)",
		SearchTextColor = "Hledat barvu písma", SearchPlaceholder = "Napište písmena (např. r)...",
		MuteSound = "Ztlumit zvuk oznámení", CustomSoundUrl = "Vlastní URL nebo ID zvuku",
		CustomSoundPlaceholder = "Vložte odkaz URL nebo ID zvuku...", SaveSound = "Uložit do Moje zvuky",
		YourSounds = "Moje zvuky", ToggleYourSound = "Zapnout vybraný zvuk", KeybindBtn = "Klávesa panelu: ",
		PressKeyPrompt = "Stiskněte klávesu (Levý/pravý klik blokován)...", Language = "Jazyk (12)", SearchLanguage = "Hledat jazyk",
		LanguageRestartNotice = "Restartujte skript Enternal-Void pro změnu jazyka. Uloženo v paměti do uvolnění.",
		AutoSave12 = "Ukládat změny každých 12s", AutoSaveOnStart = "Automatické ukládání při spuštění", UnloadBtn = "Uvolnit skript Enternal-Void",
		UnloadDisclaimer = "po uvolnění skriptu se všechny funkce automaticky vypnou, ale nebojte se: pokud jste měli zapnuté automatické ukládání a spouštění, nastavení zůstane zachováno při dalším spuštění :>",
		SeparateInfo = "Jazykové GUI aktivní pro tuto verzi.",
	},
	sk = {
		ScriptName = "Enternal-Void", TabSettings = "Nastavenia", SecColors = "Farby GUI", SecSound = "Zvuky oznámení",
		SecKeybind = "Kláves otvorenia/zatvorenia", SecLanguage = "Jazyk (12) a jazykové GUI", SecSave = "Ukladanie skriptu", SecUnload = "Ovládanie skriptu",
		GuiColor = "Farba GUI (40 + Rainbow)", SearchGuiColor = "Hľadať farbu GUI", TextColor = "Farba písma (40 + Rainbow)",
		SearchTextColor = "Hľadať farbu písma", SearchPlaceholder = "Napíšte písmená (napr. r)...",
		MuteSound = "Stlmiť zvuk oznámení", CustomSoundUrl = "Vlastné URL alebo ID zvuku",
		CustomSoundPlaceholder = "Vložte odkaz URL alebo ID zvuku...", SaveSound = "Uložiť do Moje zvuky",
		YourSounds = "Moje zvuky", ToggleYourSound = "Zapnúť vybraný zvuk", KeybindBtn = "Kláves panela: ",
		PressKeyPrompt = "Stlačte kláves (Ľavý/pravý klik blokovaný)...", Language = "Jazyk (12)", SearchLanguage = "Hľadať jazyk",
		LanguageRestartNotice = "Reštartujte skript Enternal-Void na zmenu jazyka. Uložené v pamäti až do uvoľnenia.",
		AutoSave12 = "Ukladať zmeny každých 12s", AutoSaveOnStart = "Automatické ukladanie pri spustení", UnloadBtn = "Uvoľniť skript Enternal-Void",
		UnloadDisclaimer = "po uvoľnení skriptu sa všetky funkcie automaticky vypnú, ale nebojte sa: ak ste mali zapnuté automatické ukladanie a spúšťanie, nastavenia sa zachovajú pri ďalšom spustení :>",
		SeparateInfo = "Jazykové GUI aktívne pre túto verziu.",
	},
	ja = {
		ScriptName = "Enternal-Void", TabSettings = "設定", SecColors = "GUIカラー", SecSound = "通知サウンド",
		SecKeybind = "開閉キー設定", SecLanguage = "言語 (12) & 言語GUI", SecSave = "スクリプト保存", SecUnload = "スクリプト制御",
		GuiColor = "GUIカラー (40 + Rainbow)", SearchGuiColor = "GUIカラー検索", TextColor = "文字カラー (40 + Rainbow)",
		SearchTextColor = "文字カラー検索", SearchPlaceholder = "文字を入力 (例: r)...",
		MuteSound = "通知音をミュート", CustomSoundUrl = "カスタム音声URLまたはID",
		CustomSoundPlaceholder = "音声リンクまたはIDを貼り付け...", SaveSound = "マイサウンドに保存",
		YourSounds = "マイサウンド", ToggleYourSound = "選択したサウンドを有効化", KeybindBtn = "トグルキー: ",
		PressKeyPrompt = "キーを押してください (左右クリック無効)...", Language = "言語 (12)", SearchLanguage = "言語を検索",
		LanguageRestartNotice = "言語を反映するにはEnternal-Voidスクリプトを再起動してください。アンロードまでメモリに保持されます。",
		AutoSave12 = "12秒ごとにスクリプトを保存", AutoSaveOnStart = "起動時に自動保存", UnloadBtn = "Enternal-Voidスクリプトをアンロード",
		UnloadDisclaimer = "アンロードすると全機能が自動停止しますが、自動保存と自動実行が有効なら次回起動時に設定が引き継がれます :>",
		SeparateInfo = "この言語バージョンの言語GUIが有効です。",
	},
	ko = {
		ScriptName = "Enternal-Void", TabSettings = "설정", SecColors = "GUI 색상", SecSound = "알림 사운드",
		SecKeybind = "열기/닫기 단축키", SecLanguage = "언어 (12) & 언어 GUI", SecSave = "스크립트 저장", SecUnload = "스크립트 제어",
		GuiColor = "GUI 색상 (40 + Rainbow)", SearchGuiColor = "GUI 색상 검색", TextColor = "글자 색상 (40 + Rainbow)",
		SearchTextColor = "글자 색상 검색", SearchPlaceholder = "글자 입력 (예: r)...",
		MuteSound = "알림 소리 음소거", CustomSoundUrl = "사용자 지정 사운드 URL 또는 ID",
		CustomSoundPlaceholder = "오디오 링크 또는 ID 붙여넣기...", SaveSound = "내 사운드에 저장",
		YourSounds = "내 사운드", ToggleYourSound = "선택한 사운드 사용", KeybindBtn = "토글 키: ",
		PressKeyPrompt = "키를 누르세요 (좌/우 클릭 차단됨)...", Language = "언어 (12)", SearchLanguage = "언어 검색",
		LanguageRestartNotice = "언어를 적용하려면 Enternal-Void 스크립트를 다시 시작하세요. 언로드 전까지 메모리에 저장됩니다.",
		AutoSave12 = "12초마다 스크립트 저장", AutoSaveOnStart = "시작 시 자동 저장", UnloadBtn = "Enternal-Void 스크립트 언로드",
		UnloadDisclaimer = "언로드 시 모든 기능이 자동으로 꺼지지만, 자동 저장과 자동 실행이 켜져 있으면 다음 실행 시 설정이 유지됩니다 :>",
		SeparateInfo = "이 언어 버전의 언어 GUI가 활성화되었습니다.",
	},
}

-- Domyslne ustawienia: jezyk angielski, kolor GUI Red, litery biale (White)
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
	if s == "" then return nil end
	if s:find("^rbxassetid://") or s:find("^http://") or s:find("^https://") then return s end
	if tonumber(s) then return "rbxassetid://" .. tostring(tonumber(s)) end
	return nil
end

-- Plynne przejscie miedzy kolorami w trybie Rainbow
local function getSmoothRainbowColor(offset)
	local speed = 0.45
	local tVal = (os.clock() * speed) + (offset or 0)
	local count = #RAINBOW_PALETTE
	local scaled = tVal % count
	local idx1 = math.floor(scaled) + 1
	local idx2 = (idx1 % count) + 1
	local alpha = scaled - math.floor(scaled)
	-- Miekka krzywa ease-in-out
	local smoothAlpha = alpha * alpha * (3 - 2 * alpha)
	return RAINBOW_PALETTE[idx1]:Lerp(RAINBOW_PALETTE[idx2], smoothAlpha)
end

local function getColor3(name, rainbowOffset)
	if name == "Rainbow" then return getSmoothRainbowColor(rainbowOffset or 0) end
	if type(name) == "string" and COLORS_MAP[name] then return COLORS_MAP[name] end
	return COLORS_MAP.White
end

local function getColorNames(query)
	local q = tostring(query or ""):lower():match("^%s*(.-)%s*$") or ""
	local list = {}
	for _, n in ipairs(COLOR_ORDER) do
		if q == "" or n:lower():find(q, 1, true) then
			table.insert(list, n)
		end
	end
	if #list == 0 then
		for _, n in ipairs(COLOR_ORDER) do table.insert(list, n) end
	end
	return list
end

local function getLanguageLabels(query)
	local q = tostring(query or ""):lower():match("^%s*(.-)%s*$") or ""
	local list = {}
	for _, l in ipairs(LANGUAGES) do
		if q == "" or l.Label:lower():find(q, 1, true) or l.Code:lower():find(q, 1, true) then
			table.insert(list, l.Label)
		end
	end
	if #list == 0 then
		for _, l in ipairs(LANGUAGES) do table.insert(list, l.Label) end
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
	pcall(function()
		if typeof(dd.Refresh) == "function" then dd:Refresh(values, true)
		elseif typeof(dd.SetValues) == "function" then dd:SetValues(values) end
		if selected ~= nil and table.find(values, selected) then
			if typeof(dd.Select) == "function" then dd:Select(selected)
			elseif typeof(dd.Set) == "function" then dd:Set(selected) end
		end
	end)
end

local function destroySafe(item)
	if not item then return end
	pcall(function()
		if type(item) == "table" and typeof(item.Destroy) == "function" then item:Destroy()
		elseif typeof(item) == "Instance" then item:Destroy() end
	end)
end

local function loadInitialState()
	local base = makeDefaultState()
	local saved = readConfigFile() or EV.SavedSettings or EV.LanguageMemory
	if type(saved) == "table" then
		for k, v in pairs(saved) do
			if base[k] ~= nil then base[k] = v end
		end
		if type(saved.YourSounds) ~= "table" or #saved.YourSounds == 0 then
			base.YourSounds = { { Label = "Default Chime", Url = DEFAULT_SOUND } }
		end
	end
	if type(EV.LanguageMemory) == "table" and type(EV.LanguageMemory.Code) == "string" then
		base.LanguageCode = EV.LanguageMemory.Code
		base.LanguageLabel = EV.LanguageMemory.Label or findLanguageLabel(base.LanguageCode)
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

	-- Wizualny baner powiadomienia zawsze widoczny na ekranie (gdy WindUI:Notify nie renderuje sie)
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
			card.Size = UDim2.fromOffset(340, 82)
			card.Position = UDim2.new(1, -356, 1, -102)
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
			bodyLbl.Size = UDim2.new(1, -20, 0, 42)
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

			task.delay(4, function()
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
					Duration = 4,
				})
			end)
		end

		-- Zawsze pokazujemy tez widoczny baner powiadomienia na ekranie
		showVisualPopup(titleText, content)
	end

	EV.Notify = function(content, title)
		notifyMessage(content, title)
	end
	EV.PlaySound = playNotificationSound

	local function persistNow()
		if not alive then return end
		local payload = {}
		for k, v in pairs(State) do payload[k] = v end
		EV.SavedSettings = payload
		EV.SettingsState = State
		writeConfigFile(payload)
		PublishEV()
	end

	local function pushColorToWindUI(guiColor, textColor)
		local bgSurface = guiColor:Lerp(COLORS_MAP.Black, 0.35)
		local bgElement = guiColor:Lerp(COLORS_MAP.Black, 0.18)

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
			persistNow()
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

	-- 1. Kolory GUI i liter (40 kolorow + Rainbow) + wyszukiwarka na pierwszej pozycji
	local SecColors = registerEl("SecColors", Tab:Section({ Title = t("SecColors"), Icon = "palette", Opened = true }))
	local GuiColorDropdown, TextColorDropdown
	local guiColorSearchQuery = ""
	local textColorSearchQuery = ""

	registerEl("SearchGuiColor", SecColors:Input({
		Title = t("SearchGuiColor"), Icon = "search", Placeholder = t("SearchPlaceholder"), Value = "",
		Callback = function(txt)
			if not alive then return end
			guiColorSearchQuery = tostring(txt or "")
			setDropdownValuesSafe(GuiColorDropdown, getColorNames(guiColorSearchQuery), State.GuiColorName)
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
				if State.AutoSave12s or State.AutoSaveOnStart then persistNow() end
			end
		end,
	}))

	registerEl("SearchTextColor", SecColors:Input({
		Title = t("SearchTextColor"), Icon = "search", Placeholder = t("SearchPlaceholder"), Value = "",
		Callback = function(txt)
			if not alive then return end
			textColorSearchQuery = tostring(txt or "")
			setDropdownValuesSafe(TextColorDropdown, getColorNames(textColorSearchQuery), State.TextColorName)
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
				if State.AutoSave12s or State.AutoSaveOnStart then persistNow() end
			end
		end,
	}))

	-- 2. Jezyki (12 jezykow) + wyszukiwarka na pierwszej pozycji
	local SecLanguage = registerEl("SecLanguage", Tab:Section({ Title = t("SecLanguage"), Icon = "languages", Opened = true }))
	local LanguageDropdown
	local langSearchQuery = ""

	registerEl("SearchLanguage", SecLanguage:Input({
		Title = t("SearchLanguage"), Icon = "search", Placeholder = t("SearchPlaceholder"), Value = "",
		Callback = function(txt)
			if not alive then return end
			langSearchQuery = tostring(txt or "")
			setDropdownValuesSafe(LanguageDropdown, getLanguageLabels(langSearchQuery), State.LanguageLabel)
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
				persistNow()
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
			if State.AutoSave12s or State.AutoSaveOnStart then persistNow() end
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
			if State.AutoSave12s or State.AutoSaveOnStart then persistNow() end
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
				if State.AutoSave12s or State.AutoSaveOnStart then persistNow() end
				playNotificationSound()
			end
		end,
	}))

	registerEl("ToggleYourSound", SecSound:Toggle({
		Title = t("ToggleYourSound"), Icon = "music", Value = State.YourSoundEnabled == true,
		Callback = function(v)
			if not alive or not initDone then return end
			State.YourSoundEnabled = v == true
			if State.AutoSave12s or State.AutoSaveOnStart then persistNow() end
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
				if State.AutoSave12s or State.AutoSaveOnStart then persistNow() end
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
			if State.AutoSave12s then persistNow() end
		end,
	}))

	registerEl("AutoSaveOnStart", SecSave:Toggle({
		Title = t("AutoSaveOnStart"), Icon = "refresh-cw", Value = State.AutoSaveOnStart == true,
		Callback = function(v)
			if not alive or not initDone then return end
			local enabled = v == true
			State.AutoSaveOnStart = enabled
			persistNow()
		end,
	}))

	-- 6. Rozladuj skrypt Enternal-Void
	local SecUnload = registerEl("SecUnload", Tab:Section({ Title = t("SecUnload"), Icon = "power", Opened = true }))

	registerEl("UnloadBtn", SecUnload:Button({
		Title = t("UnloadBtn"), Desc = t("UnloadDisclaimer"), Icon = "trash-2",
		Callback = function()
			if State.AutoSaveOnStart or State.AutoSave12s then persistNow() end
			fullUnload()
		end,
	}))

	-- Plynne przejscia kolorow w trybie Rainbow (bez zacinania watku)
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
			if State.AutoSave12s then persistNow() end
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
