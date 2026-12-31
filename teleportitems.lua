local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local GuiService = game:GetService("GuiService")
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

local DESTINATIONS = {
	"Player",
	"MainFire",
	"Crafting",
	"Void",
	"Volcano",
}

local SPEED_KEYS = {
	"UltraSlow",
	"Slow",
	"Medium",
	"Fast",
	"UltraFast",
}

local SPEED_LABELS = {
	en = { UltraSlow = "Ultra Slow", Slow = "Slow", Medium = "Medium", Fast = "Fast", UltraFast = "Ultra Fast" },
	pl = { UltraSlow = "Ultra wolna", Slow = "Wolna", Medium = "Średnia", Fast = "Szybka", UltraFast = "Ultra szybka" },
	de = { UltraSlow = "Sehr langsam", Slow = "Langsam", Medium = "Mittel", Fast = "Schnell", UltraFast = "Sehr schnell" },
	es = { UltraSlow = "Muy lenta", Slow = "Lenta", Medium = "Media", Fast = "Rápida", UltraFast = "Muy rápida" },
	fr = { UltraSlow = "Très lente", Slow = "Lente", Medium = "Moyenne", Fast = "Rapide", UltraFast = "Très rapide" },
	it = { UltraSlow = "Molto lenta", Slow = "Lenta", Medium = "Media", Fast = "Veloce", UltraFast = "Molto veloce" },
	pt = { UltraSlow = "Muito lenta", Slow = "Lenta", Medium = "Média", Fast = "Rápida", UltraFast = "Muito rápida" },
	uk = { UltraSlow = "Дуже повільно", Slow = "Повільно", Medium = "Середньо", Fast = "Швидко", UltraFast = "Дуже швидко" },
	cs = { UltraSlow = "Velmi pomalu", Slow = "Pomalu", Medium = "Středně", Fast = "Rychle", UltraFast = "Velmi rychle" },
	sk = { UltraSlow = "Veľmi pomaly", Slow = "Pomaly", Medium = "Stredne", Fast = "Rýchlo", UltraFast = "Veľmi rýchlo" },
	ja = { UltraSlow = "超低速", Slow = "低速", Medium = "中速", Fast = "高速", UltraFast = "超高速" },
	ko = { UltraSlow = "매우 느림", Slow = "느림", Medium = "보통", Fast = "빠름", UltraFast = "매우 빠름" },
	nl = { UltraSlow = "Zeer langzaam", Slow = "Langzaam", Medium = "Gemiddeld", Fast = "Snel", UltraFast = "Zeer snel" },
	sv = { UltraSlow = "Mycket långsam", Slow = "Långsam", Medium = "Medel", Fast = "Snabb", UltraFast = "Mycket snabb" },
	no = { UltraSlow = "Svært sakte", Slow = "Sakte", Medium = "Middels", Fast = "Rask", UltraFast = "Svært rask" },
	da = { UltraSlow = "Meget langsom", Slow = "Langsom", Medium = "Mellem", Fast = "Hurtig", UltraFast = "Meget hurtig" },
	fi = { UltraSlow = "Erittäin hidas", Slow = "Hidas", Medium = "Keskitaso", Fast = "Nopea", UltraFast = "Erittäin nopea" },
	ro = { UltraSlow = "Foarte lent", Slow = "Lent", Medium = "Mediu", Fast = "Rapid", UltraFast = "Foarte rapid" },
	hu = { UltraSlow = "Nagyon lassú", Slow = "Lassú", Medium = "Közepes", Fast = "Gyors", UltraFast = "Nagyon gyors" },
	tr = { UltraSlow = "Çok yavaş", Slow = "Yavaş", Medium = "Orta", Fast = "Hızlı", UltraFast = "Çok hızlı" },
	ar = { UltraSlow = "بطيء جداً", Slow = "بطيء", Medium = "متوسط", Fast = "سريع", UltraFast = "سريع جداً" },
	hi = { UltraSlow = "बहुत धीमा", Slow = "धीमा", Medium = "मध्यम", Fast = "तेज़", UltraFast = "बहुत तेज़" },
	zh = { UltraSlow = "极慢", Slow = "慢", Medium = "中", Fast = "快", UltraFast = "极快" },
	id = { UltraSlow = "Sangat lambat", Slow = "Lambat", Medium = "Sedang", Fast = "Cepat", UltraFast = "Sangat cepat" },
	vi = { UltraSlow = "Rất chậm", Slow = "Chậm", Medium = "Vừa", Fast = "Nhanh", UltraFast = "Rất nhanh" },
	th = { UltraSlow = "ช้ามาก", Slow = "ช้า", Medium = "ปานกลาง", Fast = "เร็ว", UltraFast = "เร็วมาก" },
	el = { UltraSlow = "Πολύ αργά", Slow = "Αργά", Medium = "Μέτρια", Fast = "Γρήγορα", UltraFast = "Πολύ γρήγορα" },
	he = { UltraSlow = "איטי מאוד", Slow = "איטי", Medium = "בינוני", Fast = "מהיר", UltraFast = "מהיר מאוד" },
	bg = { UltraSlow = "Много бавно", Slow = "Бавно", Medium = "Средно", Fast = "Бързо", UltraFast = "Много бързо" },
	hr = { UltraSlow = "Vrlo sporo", Slow = "Sporo", Medium = "Srednje", Fast = "Brzo", UltraFast = "Vrlo brzo" },
	lt = { UltraSlow = "Labai lėtai", Slow = "Lėtai", Medium = "Vidutiniškai", Fast = "Greitai", UltraFast = "Labai greitai" },
}

local BLOCKED_ANCESTOR_NAMES = {
	"map", "landmarks", "landmark", "structures", "structure", "houses", "house",
	"buildings", "building", "floors", "floor", "walls", "wall",
	"roofs", "roof", "trees", "tree", "foliage", "environment", "terrain",
	"lighting", "roads", "road", "paths", "path", "fences", "fence",
	"rocks", "rock", "cliffs", "cliff", "water", "ocean", "river",
	"spawn", "spawns", "lobby", "zone", "zones", "region", "regions",
	"decor", "decoration", "props", "prop", "interior", "exterior",
}

local BLOCKED_NAME_KEYWORDS = {
	"floor", "floors", "house", "houses", "wall", "walls", "roof", "roofs",
	"ceiling", "cabin", "shack", "building", "buildings", "structure", "structures",
	"platform", "deck", "stair", "stairs", "door", "window", "bridge",
	"terrain", "baseplate", "mainfire", "campfire", "crafting", "workbench",
	"tree", "trees", "bush", "bushes", "grass", "foliage", "rock", "rocks",
	"boulder", "cliff", "fence", "fences", "gate", "gates", "pillar", "pillars",
	"column", "columns", "arch", "tower", "towers", "tent", "tents", "ruin", "ruins",
	"map", "landmark", "chunk", "part", "meshpart", "unionoperation", "folder",
}

local CULTIST_NAMES = {
	"Cultist",
	"Melee Cultist",
	"Crossbow Cultist",
	"Juggernaut",
	"Mega Cultist (Charging Up)",
	"Mega Cultist (Normal)",
	"Shadow Cultist",
	"Darkstring Cultist",
	"Brute Cultist",
	"Resurrected Cultist",
	"Resurrected Crossbow Cultist",
	"Jungle Cultist",
	"Trick or Treat Cultist",
	"Cultist Statue",
	"Cultist King",
}

local CULTIST_NAME_SET = {}
for _, n in ipairs(CULTIST_NAMES) do
	CULTIST_NAME_SET[n:lower()] = true
end

local ITEM_GROUPS = {
	{
		Id = "crafting",
		Title = "Crafting",
		Icon = "hammer",
		ButtonTitle = "List: Crafting",
		Items = {
			"Log", "Chair", "Bolt", "Sheet Metal", "UFO Junk", "UFO Component",
			"Broken Fan", "Old Radio", "Gears", "Broken Microwave", "Tyre",
			"Metal Chair", "Old Car Engine", "Washing Machine", "Cultist Gem",
			"UFO Scrap", "Gem of the Forest Fragment",
			"Gem of the Forest", "Raw Obsidiron Ore", "Scalding Obsidiron Ingot",
			"Obsidiron Ingot", "Broken Obsidiron Ore",
		},
	},
	{
		Id = "fuel",
		Title = "Bring Fuel [BETA]",
		Icon = "flame",
		ButtonTitle = "List: Fuel",
		Items = {
			"Log", "Chair", "Coal", "Fuel Canister", "Oil Barrel", "Corpse", "Biofuel",
			"Reindeer Poop",
		},
	},
	{
		Id = "food",
		Title = "Bring Food",
		Icon = "carrot",
		ButtonTitle = "List: Food",
		Items = {
			"Apple", "Cake", "Cooked Steak", "Cooked Morsel", "Ribs", "Salmon",
			"Cooked Salmon", "Cooked Ribs", "Mackerel", "Strawberry", "Cooked Mackerel",
			"Steak", "Morsel", "Berry", "Carrot", "Stew", "Hearty Stew", "Corn",
			"Pumpkin", "Meat? Sandwich", "Seafood Chowder", "Steak Dinner",
			"Pumpkin Soup", "BBQ Ribs", "Carrot Cake", "Jar o' Jelly", "Clownfish",
			"Swordfish", "Jellyfish", "Char", "Eel", "Shark", "Cooked Clownfish",
			"Cooked Swordfish", "Cooked Jellyfish", "Cooked Char", "Cooked Eel",
			"Cooked Shark", "Chili", "Candy Apple", "Honeycomb", "Lava Eel",
			"Cooked Lava Eel", "Lionfish", "Cooked Lionfish", "Morsel?",
			"Raw Steak", "Raw Morsel",
		},
	},
	{
		Id = "bandages_medkits",
		Title = "Bring Healing",
		Icon = "heart-pulse",
		ButtonTitle = "List: Healing",
		Items = {
			"Bandage", "Medkit",
		},
	},
	{
		Id = "equipment",
		Title = "Equipment",
		Icon = "sword",
		ButtonTitle = "List: Equipment",
		Items = {
			"Revolver", "Rifle", "Tactical Shotgun", "Laser Sword", "Ray Gun",
			"Chainsaw", "Morningstar", "Spear", "Good Axe", "Strong Axe",
			"Ice Axe", "Infernal Sword", "Ice Sword", "Kunai", "Blowpipe",
			"Riot Shield", "Leather Body", "Iron Body", "Thorn Body",
			"Alien Armour", "Flashlight", "Strong Flashlight", "Old Flashlight",
			"Laser Flashlight", "Sack", "Good Sack", "Giant Sack",
			"Infernal Sack",
		},
	},
	{
		Id = "cultists",
		Title = "Cultists",
		Icon = "skull",
		ButtonTitle = "List: Cultists",
		RequireDeadCultist = true,
		Items = CULTIST_NAMES,
	},
	{
		Id = "pelts",
		Title = "Animal Pelts",
		Icon = "paw-print",
		ButtonTitle = "List: Animal Pelts",
		Items = {
			"Bunny Foot", "Wolf Pelt", "Alpha Wolf Pelt", "Bear Pelt",
			"Arctic Fox Pelt", "Polar Bear Pelt", "Scorpion Shell",
			"Boar Tusks", "Blue Frog Legs", "Arctic Fox Skin", "Polar Bear Skin",
			"Arctic Fox Fur", "Purple Fur Tuft", "Feathers",
		},
	},
	{
		Id = "kids_items",
		Title = "Kids Items",
		Icon = "baby",
		ButtonTitle = "List: Kids Items",
		Items = {
			"Dino Kid's Lunchbox", "Dino Kid's Yoyo", "Dino Kid Polaroid", "Dino Kid's Crayon",
			"Squid Kid's Lunchbox", "Squid Kid's Pocket Watch", "Squid Kid's Squid Toy",
			"Kraken Kid's Lunchbox", "Kraken Kid's Seashell", "Kraken Kid's Kraken Toy",
			"Koala Kid's Lunchbox", "Koala Kid's Koala Toy", "Koala Kid's Dreamcatcher",
			"Dinosaur Egg",
		},
	},
	{
		Id = "meteors",
		Title = "Bring Meteor Items",
		Icon = "flame",
		ButtonTitle = "List: Meteor Items",
		Items = {
			"Meteor Shard", "Gold Shard", "Raw Obsidiron Ore",
			"Scalding Obsidiron Ingot", "Obsidiron Ingot", "Broken Obsidiron Ore",
		},
	},
}

local ALL_31_LANGUAGES = {
	"en", "pl", "de", "es", "fr", "it", "pt", "uk", "cs", "sk",
	"ja", "ko", "nl", "sv", "no", "da", "fi", "ro", "hu", "tr",
	"ar", "hi", "zh", "id", "vi", "th", "el", "he", "bg", "hr", "lt",
}

local NOTIFY_TITLE = "Enternal-Void/powiadomienia"
local NOT_FOUND_TEXT = "nie znaleziono zeczy na mapie :("

local TRANSLATIONS = {
	en = {
		TabTitle = "Bring Stuff",
		SettingsSection = "Item Teleport Settings",
		Destination = "Teleport Destination",
		Speed = "Teleport Speed",
		RemoveLimitPrefix = "Remove Item Limit: ",
		BringLimit = "Bring Limit (1 - 1250)",
		BringHeight = "Bring Height",
		TeleportItems = "Teleport Items",
		TeleportMarked = "Teleport Selected",
		SearchPlaceholder = "Search...",
		AllLabel = "All",
		NotifyTitle = NOTIFY_TITLE,
		NotifyMoved = "Teleported %d items to: %s",
		NotifyNotFound = NOT_FOUND_TEXT,
		Group_crafting = "Crafting",
		Group_fuel = "Bring Fuel [BETA]",
		Group_food = "Bring Food",
		Group_bandages_medkits = "Bring Healing",
		Group_equipment = "Equipment",
		Group_cultists = "Cultists",
		Group_pelts = "Animal Pelts",
		Group_kids_items = "Kids Items",
		Group_meteors = "Bring Meteor Items",
		ListBtn_crafting = "List: Crafting",
		ListBtn_fuel = "List: Fuel",
		ListBtn_food = "List: Food",
		ListBtn_bandages_medkits = "List: Healing",
		ListBtn_equipment = "List: Equipment",
		ListBtn_cultists = "List: Cultists",
		ListBtn_pelts = "List: Animal Pelts",
		ListBtn_kids_items = "List: Kids Items",
		ListBtn_meteors = "List: Meteor Items",
	},
	pl = {
		TabTitle = "Przynieś rzeczy",
		SettingsSection = "Ustawienia teleportacji rzeczy",
		Destination = "Cel teleportacji",
		Speed = "Szybkość teleportacji",
		RemoveLimitPrefix = "Zdjęcie limitu teleportowania rzeczy: ",
		BringLimit = "Limit przynoszenia (1 - 1250)",
		BringHeight = "Wysokość przynoszenia (Bring Height)",
		TeleportItems = "Teleport Items",
		TeleportMarked = "Teleportuj zaznaczone",
		SearchPlaceholder = "Szukaj...",
		AllLabel = "All",
		NotifyTitle = NOTIFY_TITLE,
		NotifyMoved = "Przeniesiono %d przedmiotów do: %s",
		NotifyNotFound = NOT_FOUND_TEXT,
		Group_crafting = "Craftingu",
		Group_fuel = "Przynieś paliwo [BETA]",
		Group_food = "Bring Food",
		Group_bandages_medkits = "Bring Healing",
		Group_equipment = "Wyposażenie",
		Group_cultists = "Cultists",
		Group_pelts = "Skóry zwierząt",
		Group_kids_items = "Kids items",
		Group_meteors = "Bring Meteor Items",
		ListBtn_crafting = "Lista: Craftingu",
		ListBtn_fuel = "Lista: Paliwo",
		ListBtn_food = "Lista: Food",
		ListBtn_bandages_medkits = "Lista: Healing",
		ListBtn_equipment = "Lista: Wyposażenie",
		ListBtn_cultists = "Lista: Cultists",
		ListBtn_pelts = "Lista: Skóry zwierząt",
		ListBtn_kids_items = "Lista: Kids items",
		ListBtn_meteors = "Lista: Meteor Items",
	},
	de = {
		TabTitle = "Sachen bringen",
		SettingsSection = "Gegenstand-Teleport-Einstellungen",
		Destination = "Teleport-Ziel",
		Speed = "Teleport-Geschwindigkeit",
		RemoveLimitPrefix = "Gegenstandslimit entfernen: ",
		BringLimit = "Bring-Limit (1 - 1250)",
		BringHeight = "Bring-Höhe",
		TeleportItems = "Teleport Items",
		TeleportMarked = "Ausgewählte teleportieren",
		SearchPlaceholder = "Suchen...",
		AllLabel = "Alle",
		NotifyTitle = NOTIFY_TITLE,
		NotifyMoved = "%d Gegenstände teleportiert nach: %s",
		NotifyNotFound = NOT_FOUND_TEXT,
		Group_crafting = "Crafting",
		Group_fuel = "Brennstoff bringen [BETA]",
		Group_food = "Essen bringen",
		Group_bandages_medkits = "Heilung bringen",
		Group_equipment = "Ausrüstung",
		Group_cultists = "Kultisten",
		Group_pelts = "Tierfelle",
		Group_kids_items = "Kinder-Items",
		Group_meteors = "Meteor-Items bringen",
		ListBtn_crafting = "Liste: Crafting",
		ListBtn_fuel = "Liste: Brennstoff",
		ListBtn_food = "Liste: Essen",
		ListBtn_bandages_medkits = "Liste: Heilung",
		ListBtn_equipment = "Liste: Ausrüstung",
		ListBtn_cultists = "Liste: Kultisten",
		ListBtn_pelts = "Liste: Tierfelle",
		ListBtn_kids_items = "Liste: Kinder-Items",
		ListBtn_meteors = "Liste: Meteor-Items",
	},
	es = {
		TabTitle = "Traer cosas",
		SettingsSection = "Ajustes de teletransporte de objetos",
		Destination = "Destino de teletransporte",
		Speed = "Velocidad de teletransporte",
		RemoveLimitPrefix = "Quitar límite de objetos: ",
		BringLimit = "Límite de traer (1 - 1250)",
		BringHeight = "Altura de traer",
		TeleportItems = "Teleport Items",
		TeleportMarked = "Teletransportar seleccionados",
		SearchPlaceholder = "Buscar...",
		AllLabel = "Todos",
		NotifyTitle = NOTIFY_TITLE,
		NotifyMoved = "Se teletransportaron %d objetos a: %s",
		NotifyNotFound = NOT_FOUND_TEXT,
		Group_crafting = "Creación",
		Group_fuel = "Traer combustible [BETA]",
		Group_food = "Traer comida",
		Group_bandages_medkits = "Traer curación",
		Group_equipment = "Equipo",
		Group_cultists = "Cultistas",
		Group_pelts = "Pieles de animales",
		Group_kids_items = "Objetos infantiles",
		Group_meteors = "Traer objetos de meteorito",
		ListBtn_crafting = "Lista: Creación",
		ListBtn_fuel = "Lista: Combustible",
		ListBtn_food = "Lista: Comida",
		ListBtn_bandages_medkits = "Lista: Curación",
		ListBtn_equipment = "Lista: Equipo",
		ListBtn_cultists = "Lista: Cultistas",
		ListBtn_pelts = "Lista: Pieles de animales",
		ListBtn_kids_items = "Lista: Objetos infantiles",
		ListBtn_meteors = "Lista: Objetos de meteorito",
	},
	fr = {
		TabTitle = "Apporter des trucs",
		SettingsSection = "Paramètres de téléportation d'objets",
		Destination = "Destination de téléportation",
		Speed = "Vitesse de téléportation",
		RemoveLimitPrefix = "Supprimer la limite d'objets : ",
		BringLimit = "Limite d'apport (1 - 1250)",
		BringHeight = "Hauteur d'apport",
		TeleportItems = "Teleport Items",
		TeleportMarked = "Téléporter la sélection",
		SearchPlaceholder = "Rechercher...",
		AllLabel = "Tout",
		NotifyTitle = NOTIFY_TITLE,
		NotifyMoved = "%d objets téléportés vers : %s",
		NotifyNotFound = NOT_FOUND_TEXT,
		Group_crafting = "Fabrication",
		Group_fuel = "Apporter du carburant [BETA]",
		Group_food = "Apporter de la nourriture",
		Group_bandages_medkits = "Apporter des soins",
		Group_equipment = "Équipement",
		Group_cultists = "Cultistes",
		Group_pelts = "Peaux d'animaux",
		Group_kids_items = "Objets d'enfants",
		Group_meteors = "Apporter objets de météorite",
		ListBtn_crafting = "Liste : Fabrication",
		ListBtn_fuel = "Liste : Carburant",
		ListBtn_food = "Liste : Nourriture",
		ListBtn_bandages_medkits = "Liste : Soins",
		ListBtn_equipment = "Liste : Équipement",
		ListBtn_cultists = "Liste : Cultistes",
		ListBtn_pelts = "Liste : Peaux d'animaux",
		ListBtn_kids_items = "Liste : Objets d'enfants",
		ListBtn_meteors = "Liste : Objets de météorite",
	},
	it = {
		TabTitle = "Porta oggetti",
		SettingsSection = "Impostazioni teletrasporto oggetti",
		Destination = "Destinazione teletrasporto",
		Speed = "Velocità teletrasporto",
		RemoveLimitPrefix = "Rimuovi limite oggetti: ",
		BringLimit = "Limite trasporto (1 - 1250)",
		BringHeight = "Altezza trasporto",
		TeleportItems = "Teleport Items",
		TeleportMarked = "Teletrasporta selezionati",
		SearchPlaceholder = "Cerca...",
		AllLabel = "Tutti",
		NotifyTitle = NOTIFY_TITLE,
		NotifyMoved = "Teletrasportati %d oggetti in: %s",
		NotifyNotFound = NOT_FOUND_TEXT,
		Group_crafting = "Creazione",
		Group_fuel = "Porta carburante [BETA]",
		Group_food = "Porta cibo",
		Group_bandages_medkits = "Porta cure",
		Group_equipment = "Equipaggiamento",
		Group_cultists = "Cultisti",
		Group_pelts = "Pelli di animali",
		Group_kids_items = "Oggetti per bambini",
		Group_meteors = "Porta oggetti meteora",
		ListBtn_crafting = "Lista: Creazione",
		ListBtn_fuel = "Lista: Carburante",
		ListBtn_food = "Lista: Cibo",
		ListBtn_bandages_medkits = "Lista: Cure",
		ListBtn_equipment = "Lista: Equipaggiamento",
		ListBtn_cultists = "Lista: Cultisti",
		ListBtn_pelts = "Lista: Pelli di animali",
		ListBtn_kids_items = "Lista: Oggetti per bambini",
		ListBtn_meteors = "Lista: Oggetti meteora",
	},
	pt = {
		TabTitle = "Trazer itens",
		SettingsSection = "Configurações de teletransporte de itens",
		Destination = "Destino do teletransporte",
		Speed = "Velocidade do teletransporte",
		RemoveLimitPrefix = "Remover limite de itens: ",
		BringLimit = "Limite de trazer (1 - 1250)",
		BringHeight = "Altura de trazer",
		TeleportItems = "Teleport Items",
		TeleportMarked = "Teleportar selecionados",
		SearchPlaceholder = "Pesquisar...",
		AllLabel = "Todos",
		NotifyTitle = NOTIFY_TITLE,
		NotifyMoved = "%d itens teleportados para: %s",
		NotifyNotFound = NOT_FOUND_TEXT,
		Group_crafting = "Criação",
		Group_fuel = "Trazer combustível [BETA]",
		Group_food = "Trazer comida",
		Group_bandages_medkits = "Trazer cura",
		Group_equipment = "Equipamento",
		Group_cultists = "Cultistas",
		Group_pelts = "Peles de animais",
		Group_kids_items = "Itens infantis",
		Group_meteors = "Trazer itens de meteoro",
		ListBtn_crafting = "Lista: Criação",
		ListBtn_fuel = "Lista: Combustível",
		ListBtn_food = "Lista: Comida",
		ListBtn_bandages_medkits = "Lista: Cura",
		ListBtn_equipment = "Lista: Equipamento",
		ListBtn_cultists = "Lista: Cultistas",
		ListBtn_pelts = "Lista: Peles de animais",
		ListBtn_kids_items = "Lista: Itens infantis",
		ListBtn_meteors = "Lista: Itens de meteoro",
	},
	uk = {
		TabTitle = "Принести речі",
		SettingsSection = "Налаштування телепортації предметів",
		Destination = "Ціль телепортації",
		Speed = "Швидкість телепортації",
		RemoveLimitPrefix = "Зняти ліміт предметів: ",
		BringLimit = "Ліміт притягування (1 - 1250)",
		BringHeight = "Висота притягування",
		TeleportItems = "Teleport Items",
		TeleportMarked = "Телепортувати вибрані",
		SearchPlaceholder = "Пошук...",
		AllLabel = "Усі",
		NotifyTitle = NOTIFY_TITLE,
		NotifyMoved = "Переміщено %d предметів до: %s",
		NotifyNotFound = NOT_FOUND_TEXT,
		Group_crafting = "Крафт",
		Group_fuel = "Принести паливо [BETA]",
		Group_food = "Принести їжу",
		Group_bandages_medkits = "Принести лікування",
		Group_equipment = "Спорядження",
		Group_cultists = "Культисти",
		Group_pelts = "Шкури тварин",
		Group_kids_items = "Дитячі речі",
		Group_meteors = "Принести метеоритні речі",
		ListBtn_crafting = "Список: Крафт",
		ListBtn_fuel = "Список: Паливо",
		ListBtn_food = "Список: Їжа",
		ListBtn_bandages_medkits = "Список: Лікування",
		ListBtn_equipment = "Список: Спорядження",
		ListBtn_cultists = "Список: Культисти",
		ListBtn_pelts = "Список: Шкури тварин",
		ListBtn_kids_items = "Список: Дитячі речі",
		ListBtn_meteors = "Список: Метеоритні речі",
	},
	cs = {
		TabTitle = "Přinést věci",
		SettingsSection = "Nastavení teleportace předmětů",
		Destination = "Cíl teleportace",
		Speed = "Rychlost teleportace",
		RemoveLimitPrefix = "Zrušit limit předmětů: ",
		BringLimit = "Limit přenášení (1 - 1250)",
		BringHeight = "Výška přenášení",
		TeleportItems = "Teleport Items",
		TeleportMarked = "Teleportovat označené",
		SearchPlaceholder = "Hledat...",
		AllLabel = "Vše",
		NotifyTitle = NOTIFY_TITLE,
		NotifyMoved = "Přeneseno %d předmětů do: %s",
		NotifyNotFound = NOT_FOUND_TEXT,
		Group_crafting = "Výroba",
		Group_fuel = "Přinést palivo [BETA]",
		Group_food = "Přinést jídlo",
		Group_bandages_medkits = "Přinést léčení",
		Group_equipment = "Vybavení",
		Group_cultists = "Kultisté",
		Group_pelts = "Kůže zvířat",
		Group_kids_items = "Dětské předměty",
		Group_meteors = "Přinést předměty z meteoru",
		ListBtn_crafting = "Seznam: Výroba",
		ListBtn_fuel = "Seznam: Palivo",
		ListBtn_food = "Seznam: Jídlo",
		ListBtn_bandages_medkits = "Seznam: Léčení",
		ListBtn_equipment = "Seznam: Vybavení",
		ListBtn_cultists = "Seznam: Kultisté",
		ListBtn_pelts = "Seznam: Kůže zvířat",
		ListBtn_kids_items = "Seznam: Dětské předměty",
		ListBtn_meteors = "Seznam: Předměty z meteoru",
	},
	sk = {
		TabTitle = "Priniesť veci",
		SettingsSection = "Nastavenia teleportácie predmetov",
		Destination = "Cieľ teleportácie",
		Speed = "Rýchlosť teleportácie",
		RemoveLimitPrefix = "Zrušiť limit predmetov: ",
		BringLimit = "Limit prenášania (1 - 1250)",
		BringHeight = "Výška prenášania",
		TeleportItems = "Teleport Items",
		TeleportMarked = "Teleportovať označené",
		SearchPlaceholder = "Hľadať...",
		AllLabel = "Všetko",
		NotifyTitle = NOTIFY_TITLE,
		NotifyMoved = "Prenesených %d predmetov do: %s",
		NotifyNotFound = NOT_FOUND_TEXT,
		Group_crafting = "Výroba",
		Group_fuel = "Priniesť palivo [BETA]",
		Group_food = "Priniesť jedlo",
		Group_bandages_medkits = "Priniesť liečenie",
		Group_equipment = "Výbava",
		Group_cultists = "Kultisti",
		Group_pelts = "Kože zvierat",
		Group_kids_items = "Detské predmety",
		Group_meteors = "Priniesť predmety z meteoru",
		ListBtn_crafting = "Zoznam: Výroba",
		ListBtn_fuel = "Zoznam: Palivo",
		ListBtn_food = "Zoznam: Jedlo",
		ListBtn_bandages_medkits = "Zoznam: Liečenie",
		ListBtn_equipment = "Zoznam: Výbava",
		ListBtn_cultists = "Zoznam: Kultisti",
		ListBtn_pelts = "Zoznam: Kože zvierat",
		ListBtn_kids_items = "Zoznam: Detské predmety",
		ListBtn_meteors = "Zoznam: Predmety z meteoru",
	},
	ja = {
		TabTitle = "アイテム取得",
		SettingsSection = "アイテムテレポート設定",
		Destination = "テレポート先",
		Speed = "テレポート速度",
		RemoveLimitPrefix = "アイテム制限を解除: ",
		BringLimit = "取得上限 (1 - 1250)",
		BringHeight = "取得高さ",
		TeleportItems = "Teleport Items",
		TeleportMarked = "選択した項目をテレポート",
		SearchPlaceholder = "検索...",
		AllLabel = "すべて",
		NotifyTitle = NOTIFY_TITLE,
		NotifyMoved = "%d 個のアイテムを %s にテレポートしました",
		NotifyNotFound = NOT_FOUND_TEXT,
		Group_crafting = "クラフト",
		Group_fuel = "燃料を持ってくる [BETA]",
		Group_food = "食料を持ってくる",
		Group_bandages_medkits = "回復を持ってくる",
		Group_equipment = "装備",
		Group_cultists = "カルト信者",
		Group_pelts = "動物の毛皮",
		Group_kids_items = "子供アイテム",
		Group_meteors = "メテオアイテムを持ってくる",
		ListBtn_crafting = "リスト: クラフト",
		ListBtn_fuel = "リスト: 燃料",
		ListBtn_food = "リスト: 食料",
		ListBtn_bandages_medkits = "リスト: 回復",
		ListBtn_equipment = "リスト: 装備",
		ListBtn_cultists = "リスト: カルト信者",
		ListBtn_pelts = "リスト: 動物の毛皮",
		ListBtn_kids_items = "リスト: 子供アイテム",
		ListBtn_meteors = "リスト: メテオアイテム",
	},
	ko = {
		TabTitle = "아이템 가져오기",
		SettingsSection = "아이템 텔레포트 설정",
		Destination = "텔레포트 목적지",
		Speed = "텔레포트 속도",
		RemoveLimitPrefix = "아이템 제한 해제: ",
		BringLimit = "가져오기 한도 (1 - 1250)",
		BringHeight = "가져오기 높이",
		TeleportItems = "Teleport Items",
		TeleportMarked = "선택 항목 텔레포트",
		SearchPlaceholder = "검색...",
		AllLabel = "전체",
		NotifyTitle = NOTIFY_TITLE,
		NotifyMoved = "%d개 아이템을 %s(으)로 이동했습니다",
		NotifyNotFound = NOT_FOUND_TEXT,
		Group_crafting = "제작",
		Group_fuel = "연료 가져오기 [BETA]",
		Group_food = "음식 가져오기",
		Group_bandages_medkits = "치유 가져오기",
		Group_equipment = "장비",
		Group_cultists = "컬티스트",
		Group_pelts = "동물 가죽",
		Group_kids_items = "어린이 아이템",
		Group_meteors = "메테오 아이템 가져오기",
		ListBtn_crafting = "목록: 제작",
		ListBtn_fuel = "목록: 연료",
		ListBtn_food = "목록: 음식",
		ListBtn_bandages_medkits = "목록: 치유",
		ListBtn_equipment = "목록: 장비",
		ListBtn_cultists = "목록: 컬티스트",
		ListBtn_pelts = "목록: 동물 가죽",
		ListBtn_kids_items = "목록: 어린이 아이템",
		ListBtn_meteors = "목록: 메테오 아이템",
	},
	nl = {
		TabTitle = "Spullen halen",
		SettingsSection = "Item teleport-instellingen",
		Destination = "Teleportbestemming",
		Speed = "Teleportsnelheid",
		RemoveLimitPrefix = "Itemlimiet verwijderen: ",
		BringLimit = "Brenglimiet (1 - 1250)",
		BringHeight = "Brenghoogte",
		TeleportItems = "Teleport Items",
		TeleportMarked = "Geselecteerde teleporteren",
		SearchPlaceholder = "Zoeken...",
		AllLabel = "Alles",
		NotifyTitle = NOTIFY_TITLE,
		NotifyMoved = "%d items geteleporteerd naar: %s",
		NotifyNotFound = NOT_FOUND_TEXT,
		Group_crafting = "Craften",
		Group_fuel = "Brandstof brengen [BETA]",
		Group_food = "Eten brengen",
		Group_bandages_medkits = "Genezing brengen",
		Group_equipment = "Uitrusting",
		Group_cultists = "Cultisten",
		Group_pelts = "Dierenhuiden",
		Group_kids_items = "Kinderitems",
		Group_meteors = "Meteooritems brengen",
		ListBtn_crafting = "Lijst: Craften",
		ListBtn_fuel = "Lijst: Brandstof",
		ListBtn_food = "Lijst: Eten",
		ListBtn_bandages_medkits = "Lijst: Genezing",
		ListBtn_equipment = "Lijst: Uitrusting",
		ListBtn_cultists = "Lijst: Cultisten",
		ListBtn_pelts = "Lijst: Dierenhuiden",
		ListBtn_kids_items = "Lijst: Kinderitems",
		ListBtn_meteors = "Lijst: Meteooritems",
	},
	sv = {
		TabTitle = "Hämta saker",
		SettingsSection = "Inställningar för föremålsteleport",
		Destination = "Teleportdestination",
		Speed = "Teleporthastighet",
		RemoveLimitPrefix = "Ta bort föremålsgräns: ",
		BringLimit = "Hämtningsgräns (1 - 1250)",
		BringHeight = "Hämtningshöjd",
		TeleportItems = "Teleport Items",
		TeleportMarked = "Teleportera markerade",
		SearchPlaceholder = "Sök...",
		AllLabel = "Alla",
		NotifyTitle = NOTIFY_TITLE,
		NotifyMoved = "Teleporterade %d föremål till: %s",
		NotifyNotFound = NOT_FOUND_TEXT,
		Group_crafting = "Tillverkning",
		Group_fuel = "Hämta bränsle [BETA]",
		Group_food = "Hämta mat",
		Group_bandages_medkits = "Hämta läkning",
		Group_equipment = "Utrustning",
		Group_cultists = "Kultister",
		Group_pelts = "Djurskinn",
		Group_kids_items = "Barnföremål",
		Group_meteors = "Hämta meteorföremål",
		ListBtn_crafting = "Lista: Tillverkning",
		ListBtn_fuel = "Lista: Bränsle",
		ListBtn_food = "Lista: Mat",
		ListBtn_bandages_medkits = "Lista: Läkning",
		ListBtn_equipment = "Lista: Utrustning",
		ListBtn_cultists = "Lista: Kultister",
		ListBtn_pelts = "Lista: Djurskinn",
		ListBtn_kids_items = "Lista: Barnföremål",
		ListBtn_meteors = "Lista: Meteorföremål",
	},
	no = {
		TabTitle = "Hent ting",
		SettingsSection = "Innstillinger for gjenstandsteleport",
		Destination = "Teleportdestinasjon",
		Speed = "Teleporthastighet",
		RemoveLimitPrefix = "Fjern gjenstandsgrense: ",
		BringLimit = "Hentegrense (1 - 1250)",
		BringHeight = "Hentehøyde",
		TeleportItems = "Teleport Items",
		TeleportMarked = "Teleporter valgte",
		SearchPlaceholder = "Søk...",
		AllLabel = "Alle",
		NotifyTitle = NOTIFY_TITLE,
		NotifyMoved = "Teleporterte %d gjenstander til: %s",
		NotifyNotFound = NOT_FOUND_TEXT,
		Group_crafting = "Laging",
		Group_fuel = "Hent drivstoff [BETA]",
		Group_food = "Hent mat",
		Group_bandages_medkits = "Hent legemidler",
		Group_equipment = "Utstyr",
		Group_cultists = "Kultister",
		Group_pelts = "Dyreskinn",
		Group_kids_items = "Barnegjenstander",
		Group_meteors = "Hent meteorgjenstander",
		ListBtn_crafting = "Liste: Laging",
		ListBtn_fuel = "Liste: Drivstoff",
		ListBtn_food = "Liste: Mat",
		ListBtn_bandages_medkits = "Liste: Legemidler",
		ListBtn_equipment = "Liste: Utstyr",
		ListBtn_cultists = "Liste: Kultister",
		ListBtn_pelts = "Liste: Dyreskinn",
		ListBtn_kids_items = "Liste: Barnegjenstander",
		ListBtn_meteors = "Liste: Meteorgjenstander",
	},
	da = {
		TabTitle = "Hent ting",
		SettingsSection = "Indstillinger for genstandsteleport",
		Destination = "Teleportdestination",
		Speed = "Teleporthastighed",
		RemoveLimitPrefix = "Fjern genstandsgrænse: ",
		BringLimit = "Hentegrænse (1 - 1250)",
		BringHeight = "Hentehøjde",
		TeleportItems = "Teleport Items",
		TeleportMarked = "Teleporter valgte",
		SearchPlaceholder = "Søg...",
		AllLabel = "Alle",
		NotifyTitle = NOTIFY_TITLE,
		NotifyMoved = "Teleporterede %d genstande til: %s",
		NotifyNotFound = NOT_FOUND_TEXT,
		Group_crafting = "Håndværk",
		Group_fuel = "Hent brændstof [BETA]",
		Group_food = "Hent mad",
		Group_bandages_medkits = "Hent heling",
		Group_equipment = "Udstyr",
		Group_cultists = "Kultister",
		Group_pelts = "Dyreskind",
		Group_kids_items = "Børneting",
		Group_meteors = "Hent meteorting",
		ListBtn_crafting = "Liste: Håndværk",
		ListBtn_fuel = "Liste: Brændstof",
		ListBtn_food = "Liste: Mad",
		ListBtn_bandages_medkits = "Liste: Heling",
		ListBtn_equipment = "Liste: Udstyr",
		ListBtn_cultists = "Liste: Kultister",
		ListBtn_pelts = "Liste: Dyreskind",
		ListBtn_kids_items = "Liste: Børneting",
		ListBtn_meteors = "Liste: Meteorting",
	},
	fi = {
		TabTitle = "Tuo tavaroita",
		SettingsSection = "Esineiden teleporttausasetukset",
		Destination = "Teleporttauskohde",
		Speed = "Teleporttausnopeus",
		RemoveLimitPrefix = "Poista esineraja: ",
		BringLimit = "Tuontiraja (1 - 1250)",
		BringHeight = "Tuontikorkeus",
		TeleportItems = "Teleport Items",
		TeleportMarked = "Teleporttaa valitut",
		SearchPlaceholder = "Hae...",
		AllLabel = "Kaikki",
		NotifyTitle = NOTIFY_TITLE,
		NotifyMoved = "Teleportattiin %d esinettä kohteeseen: %s",
		NotifyNotFound = NOT_FOUND_TEXT,
		Group_crafting = "Askartelu",
		Group_fuel = "Tuo polttoainetta [BETA]",
		Group_food = "Tuo ruokaa",
		Group_bandages_medkits = "Tuo parannusta",
		Group_equipment = "Varusteet",
		Group_cultists = "Kultistit",
		Group_pelts = "Eläinturkit",
		Group_kids_items = "Lasten esineet",
		Group_meteors = "Tuo meteoriesineet",
		ListBtn_crafting = "Lista: Askartelu",
		ListBtn_fuel = "Lista: Polttoaine",
		ListBtn_food = "Lista: Ruoka",
		ListBtn_bandages_medkits = "Lista: Parannus",
		ListBtn_equipment = "Lista: Varusteet",
		ListBtn_cultists = "Lista: Kultistit",
		ListBtn_pelts = "Lista: Eläinturkit",
		ListBtn_kids_items = "Lista: Lasten esineet",
		ListBtn_meteors = "Lista: Meteoriesineet",
	},
	ro = {
		TabTitle = "Adu obiecte",
		SettingsSection = "Setări teleportare obiecte",
		Destination = "Destinație teleportare",
		Speed = "Viteză teleportare",
		RemoveLimitPrefix = "Elimină limita de obiecte: ",
		BringLimit = "Limită aducere (1 - 1250)",
		BringHeight = "Înălțime aducere",
		TeleportItems = "Teleport Items",
		TeleportMarked = "Teleportă selectatele",
		SearchPlaceholder = "Caută...",
		AllLabel = "Toate",
		NotifyTitle = NOTIFY_TITLE,
		NotifyMoved = "S-au teleportat %d obiecte către: %s",
		NotifyNotFound = NOT_FOUND_TEXT,
		Group_crafting = "Meșteșug",
		Group_fuel = "Adu combustibil [BETA]",
		Group_food = "Adu mâncare",
		Group_bandages_medkits = "Adu vindecare",
		Group_equipment = "Echipament",
		Group_cultists = "Cultiști",
		Group_pelts = "Blănuri animale",
		Group_kids_items = "Obiecte copii",
		Group_meteors = "Adu obiecte meteorit",
		ListBtn_crafting = "Listă: Meșteșug",
		ListBtn_fuel = "Listă: Combustibil",
		ListBtn_food = "Listă: Mâncare",
		ListBtn_bandages_medkits = "Listă: Vindecare",
		ListBtn_equipment = "Listă: Echipament",
		ListBtn_cultists = "Listă: Cultiști",
		ListBtn_pelts = "Listă: Blănuri animale",
		ListBtn_kids_items = "Listă: Obiecte copii",
		ListBtn_meteors = "Listă: Obiecte meteorit",
	},
	hu = {
		TabTitle = "Cuccok hozása",
		SettingsSection = "Tárgyteleportálási beállítások",
		Destination = "Teleportálási cél",
		Speed = "Teleportálási sebesség",
		RemoveLimitPrefix = "Tárgylimit eltávolítása: ",
		BringLimit = "Hozási limit (1 - 1250)",
		BringHeight = "Hozási magasság",
		TeleportItems = "Teleport Items",
		TeleportMarked = "Kijelöltek teleportálása",
		SearchPlaceholder = "Keresés...",
		AllLabel = "Összes",
		NotifyTitle = NOTIFY_TITLE,
		NotifyMoved = "%d tárgy teleportálva ide: %s",
		NotifyNotFound = NOT_FOUND_TEXT,
		Group_crafting = "Kézműves",
		Group_fuel = "Üzemanyag hozása [BETA]",
		Group_food = "Étel hozása",
		Group_bandages_medkits = "Gyógyítás hozása",
		Group_equipment = "Felszerelés",
		Group_cultists = "Kultisták",
		Group_pelts = "Állatbőrök",
		Group_kids_items = "Gyerektárgyak",
		Group_meteors = "Meteortárgyak hozása",
		ListBtn_crafting = "Lista: Kézműves",
		ListBtn_fuel = "Lista: Üzemanyag",
		ListBtn_food = "Lista: Étel",
		ListBtn_bandages_medkits = "Lista: Gyógyítás",
		ListBtn_equipment = "Lista: Felszerelés",
		ListBtn_cultists = "Lista: Kultisták",
		ListBtn_pelts = "Lista: Állatbőrök",
		ListBtn_kids_items = "Lista: Gyerektárgyak",
		ListBtn_meteors = "Lista: Meteortárgyak",
	},
	tr = {
		TabTitle = "Eşya getir",
		SettingsSection = "Eşya ışınlama ayarları",
		Destination = "Işınlanma hedefi",
		Speed = "Işınlanma hızı",
		RemoveLimitPrefix = "Eşya sınırını kaldır: ",
		BringLimit = "Getirme sınırı (1 - 1250)",
		BringHeight = "Getirme yüksekliği",
		TeleportItems = "Teleport Items",
		TeleportMarked = "Seçilenleri ışınla",
		SearchPlaceholder = "Ara...",
		AllLabel = "Tümü",
		NotifyTitle = NOTIFY_TITLE,
		NotifyMoved = "%d eşya şuraya ışınlandı: %s",
		NotifyNotFound = NOT_FOUND_TEXT,
		Group_crafting = "Üretim",
		Group_fuel = "Yakıt getir [BETA]",
		Group_food = "Yiyecek getir",
		Group_bandages_medkits = "İyileştirme getir",
		Group_equipment = "Ekipman",
		Group_cultists = "Tarikatçılar",
		Group_pelts = "Hayvan postları",
		Group_kids_items = "Çocuk eşyaları",
		Group_meteors = "Meteor eşyaları getir",
		ListBtn_crafting = "Liste: Üretim",
		ListBtn_fuel = "Liste: Yakıt",
		ListBtn_food = "Liste: Yiyecek",
		ListBtn_bandages_medkits = "Liste: İyileştirme",
		ListBtn_equipment = "Liste: Ekipman",
		ListBtn_cultists = "Liste: Tarikatçılar",
		ListBtn_pelts = "Liste: Hayvan postları",
		ListBtn_kids_items = "Liste: Çocuk eşyaları",
		ListBtn_meteors = "Liste: Meteor eşyaları",
	},
	ar = {
		TabTitle = "جلب الأغراض",
		SettingsSection = "إعدادات نقل العناصر",
		Destination = "وجهة النقل",
		Speed = "سرعة النقل",
		RemoveLimitPrefix = "إزالة حد العناصر: ",
		BringLimit = "حد الجلب (1 - 1250)",
		BringHeight = "ارتفاع الجلب",
		TeleportItems = "Teleport Items",
		TeleportMarked = "نقل المحدد",
		SearchPlaceholder = "بحث...",
		AllLabel = "الكل",
		NotifyTitle = NOTIFY_TITLE,
		NotifyMoved = "تم نقل %d عناصر إلى: %s",
		NotifyNotFound = NOT_FOUND_TEXT,
		Group_crafting = "الصناعة",
		Group_fuel = "جلب الوقود [BETA]",
		Group_food = "جلب الطعام",
		Group_bandages_medkits = "جلب العلاج",
		Group_equipment = "المعدات",
		Group_cultists = "أتباع الطائفة",
		Group_pelts = "جلود الحيوانات",
		Group_kids_items = "أغراض الأطفال",
		Group_meteors = "جلب عناصر النيزك",
		ListBtn_crafting = "القائمة: الصناعة",
		ListBtn_fuel = "القائمة: الوقود",
		ListBtn_food = "القائمة: الطعام",
		ListBtn_bandages_medkits = "القائمة: العلاج",
		ListBtn_equipment = "القائمة: المعدات",
		ListBtn_cultists = "القائمة: أتباع الطائفة",
		ListBtn_pelts = "القائمة: جلود الحيوانات",
		ListBtn_kids_items = "القائمة: أغراض الأطفال",
		ListBtn_meteors = "القائمة: عناصر النيزك",
	},
	hi = {
		TabTitle = "सामान लाएं",
		SettingsSection = "आइटम टेलीपोर्ट सेटिंग्स",
		Destination = "टेलीपोर्ट गंतव्य",
		Speed = "टेलीपोर्ट गति",
		RemoveLimitPrefix = "आइटम सीमा हटाएं: ",
		BringLimit = "लाने की सीमा (1 - 1250)",
		BringHeight = "लाने की ऊंचाई",
		TeleportItems = "Teleport Items",
		TeleportMarked = "चयनित टेलीपोर्ट करें",
		SearchPlaceholder = "खोजें...",
		AllLabel = "सभी",
		NotifyTitle = NOTIFY_TITLE,
		NotifyMoved = "%d आइटम यहाँ टेलीपोर्ट किए गए: %s",
		NotifyNotFound = NOT_FOUND_TEXT,
		Group_crafting = "क्राफ्टिंग",
		Group_fuel = "ईंधन लाएं [BETA]",
		Group_food = "खाना लाएं",
		Group_bandages_medkits = "हीलिंग लाएं",
		Group_equipment = "उपकरण",
		Group_cultists = "कल्टिस्ट",
		Group_pelts = "जानवरों की खाल",
		Group_kids_items = "बच्चों के आइटम",
		Group_meteors = "उल्का आइटम लाएं",
		ListBtn_crafting = "सूची: क्राफ्टिंग",
		ListBtn_fuel = "सूची: ईंधन",
		ListBtn_food = "सूची: खाना",
		ListBtn_bandages_medkits = "सूची: हीलिंग",
		ListBtn_equipment = "सूची: उपकरण",
		ListBtn_cultists = "सूची: कल्टिस्ट",
		ListBtn_pelts = "सूची: जानवरों की खाल",
		ListBtn_kids_items = "सूची: बच्चों के आइटम",
		ListBtn_meteors = "सूची: उल्का आइटम",
	},
	zh = {
		TabTitle = "拿取物品",
		SettingsSection = "物品传送设置",
		Destination = "传送目标",
		Speed = "传送速度",
		RemoveLimitPrefix = "解除物品限制: ",
		BringLimit = "抓取上限 (1 - 1250)",
		BringHeight = "抓取高度",
		TeleportItems = "Teleport Items",
		TeleportMarked = "传送所选项目",
		SearchPlaceholder = "搜索...",
		AllLabel = "全部",
		NotifyTitle = NOTIFY_TITLE,
		NotifyMoved = "已将 %d 个物品传送至: %s",
		NotifyNotFound = NOT_FOUND_TEXT,
		Group_crafting = "制作",
		Group_fuel = "带来燃料 [BETA]",
		Group_food = "带来食物",
		Group_bandages_medkits = "带来治疗",
		Group_equipment = "装备",
		Group_cultists = "邪教徒",
		Group_pelts = "动物毛皮",
		Group_kids_items = "儿童物品",
		Group_meteors = "带来陨石物品",
		ListBtn_crafting = "列表: 制作",
		ListBtn_fuel = "列表: 燃料",
		ListBtn_food = "列表: 食物",
		ListBtn_bandages_medkits = "列表: 治疗",
		ListBtn_equipment = "列表: 装备",
		ListBtn_cultists = "列表: 邪教徒",
		ListBtn_pelts = "列表: 动物毛皮",
		ListBtn_kids_items = "列表: 儿童物品",
		ListBtn_meteors = "列表: 陨石物品",
	},
	id = {
		TabTitle = "Ambil barang",
		SettingsSection = "Pengaturan teleport item",
		Destination = "Tujuan teleport",
		Speed = "Kecepatan teleport",
		RemoveLimitPrefix = "Hapus batas item: ",
		BringLimit = "Batas bawa (1 - 1250)",
		BringHeight = "Tinggi bawa",
		TeleportItems = "Teleport Items",
		TeleportMarked = "Teleport yang dipilih",
		SearchPlaceholder = "Cari...",
		AllLabel = "Semua",
		NotifyTitle = NOTIFY_TITLE,
		NotifyMoved = "Memindahkan %d item ke: %s",
		NotifyNotFound = NOT_FOUND_TEXT,
		Group_crafting = "Kerajinan",
		Group_fuel = "Bawa bahan bakar [BETA]",
		Group_food = "Bawa makanan",
		Group_bandages_medkits = "Bawa penyembuhan",
		Group_equipment = "Peralatan",
		Group_cultists = "Kultis",
		Group_pelts = "Kulit hewan",
		Group_kids_items = "Item anak",
		Group_meteors = "Bawa item meteor",
		ListBtn_crafting = "Daftar: Kerajinan",
		ListBtn_fuel = "Daftar: Bahan bakar",
		ListBtn_food = "Daftar: Makanan",
		ListBtn_bandages_medkits = "Daftar: Penyembuhan",
		ListBtn_equipment = "Daftar: Peralatan",
		ListBtn_cultists = "Daftar: Kultis",
		ListBtn_pelts = "Daftar: Kulit hewan",
		ListBtn_kids_items = "Daftar: Item anak",
		ListBtn_meteors = "Daftar: Item meteor",
	},
	vi = {
		TabTitle = "Mang đồ lại",
		SettingsSection = "Cài đặt dịch chuyển vật phẩm",
		Destination = "Điểm dịch chuyển",
		Speed = "Tốc độ dịch chuyển",
		RemoveLimitPrefix = "Bỏ giới hạn vật phẩm: ",
		BringLimit = "Giới hạn kéo (1 - 1250)",
		BringHeight = "Độ cao kéo",
		TeleportItems = "Teleport Items",
		TeleportMarked = "Dịch chuyển mục đã chọn",
		SearchPlaceholder = "Tìm kiếm...",
		AllLabel = "Tất cả",
		NotifyTitle = NOTIFY_TITLE,
		NotifyMoved = "Đã dịch chuyển %d vật phẩm tới: %s",
		NotifyNotFound = NOT_FOUND_TEXT,
		Group_crafting = "Chế tạo",
		Group_fuel = "Mang nhiên liệu [BETA]",
		Group_food = "Mang thức ăn",
		Group_bandages_medkits = "Mang hồi máu",
		Group_equipment = "Trang bị",
		Group_cultists = "Tín đồ tà giáo",
		Group_pelts = "Da thú",
		Group_kids_items = "Đồ trẻ em",
		Group_meteors = "Mang vật phẩm thiên thạch",
		ListBtn_crafting = "Danh sách: Chế tạo",
		ListBtn_fuel = "Danh sách: Nhiên liệu",
		ListBtn_food = "Danh sách: Thức ăn",
		ListBtn_bandages_medkits = "Danh sách: Hồi máu",
		ListBtn_equipment = "Danh sách: Trang bị",
		ListBtn_cultists = "Danh sách: Tín đồ tà giáo",
		ListBtn_pelts = "Danh sách: Da thú",
		ListBtn_kids_items = "Danh sách: Đồ trẻ em",
		ListBtn_meteors = "Danh sách: Vật phẩm thiên thạch",
	},
	th = {
		TabTitle = "ดึงของมา",
		SettingsSection = "ตั้งค่าการวาร์ปไอเทม",
		Destination = "ปลายทางการวาร์ป",
		Speed = "ความเร็วในการวาร์ป",
		RemoveLimitPrefix = "ปลดล็อกขีดจำกัดไอเทม: ",
		BringLimit = "ขีดจำกัดการดึง (1 - 1250)",
		BringHeight = "ความสูงในการดึง",
		TeleportItems = "Teleport Items",
		TeleportMarked = "วาร์ปรายการที่เลือก",
		SearchPlaceholder = "ค้นหา...",
		AllLabel = "ทั้งหมด",
		NotifyTitle = NOTIFY_TITLE,
		NotifyMoved = "วาร์ป %d ไอเทมไปยัง: %s",
		NotifyNotFound = NOT_FOUND_TEXT,
		Group_crafting = "คราฟต์",
		Group_fuel = "นำเชื้อเพลิงมา [BETA]",
		Group_food = "นำอาหารมา",
		Group_bandages_medkits = "นำของรักษามา",
		Group_equipment = "อุปกรณ์",
		Group_cultists = "ลัทธิ",
		Group_pelts = "หนังสัตว์",
		Group_kids_items = "ของเด็ก",
		Group_meteors = "นำไอเทมอุกกาบาตมา",
		ListBtn_crafting = "รายการ: คราฟต์",
		ListBtn_fuel = "รายการ: เชื้อเพลิง",
		ListBtn_food = "รายการ: อาหาร",
		ListBtn_bandages_medkits = "รายการ: ของรักษา",
		ListBtn_equipment = "รายการ: อุปกรณ์",
		ListBtn_cultists = "รายการ: ลัทธิ",
		ListBtn_pelts = "รายการ: หนังสัตว์",
		ListBtn_kids_items = "รายการ: ของเด็ก",
		ListBtn_meteors = "รายการ: ไอเทมอุกกาบาต",
	},
	el = {
		TabTitle = "Φέρε πράγματα",
		SettingsSection = "Ρυθμίσεις τηλεμεταφοράς αντικειμένων",
		Destination = "Προορισμός τηλεμεταφοράς",
		Speed = "Ταχύτητα τηλεμεταφοράς",
		RemoveLimitPrefix = "Αφαίρεση ορίου αντικειμένων: ",
		BringLimit = "Όριο μεταφοράς (1 - 1250)",
		BringHeight = "Ύψος μεταφοράς",
		TeleportItems = "Teleport Items",
		TeleportMarked = "Τηλεμεταφορά επιλεγμένων",
		SearchPlaceholder = "Αναζήτηση...",
		AllLabel = "Όλα",
		NotifyTitle = NOTIFY_TITLE,
		NotifyMoved = "Μεταφέρθηκαν %d αντικείμενα στο: %s",
		NotifyNotFound = NOT_FOUND_TEXT,
		Group_crafting = "Κατασκευή",
		Group_fuel = "Φέρε καύσιμα [BETA]",
		Group_food = "Φέρε φαγητό",
		Group_bandages_medkits = "Φέρε θεραπεία",
		Group_equipment = "Εξοπλισμός",
		Group_cultists = "Αιρετικοί",
		Group_pelts = "Δέρματα ζώων",
		Group_kids_items = "Παιδικά αντικείμενα",
		Group_meteors = "Φέρε αντικείμενα μετεωρίτη",
		ListBtn_crafting = "Λίστα: Κατασκευή",
		ListBtn_fuel = "Λίστα: Καύσιμα",
		ListBtn_food = "Λίστα: Φαγητό",
		ListBtn_bandages_medkits = "Λίστα: Θεραπεία",
		ListBtn_equipment = "Λίστα: Εξοπλισμός",
		ListBtn_cultists = "Λίστα: Αιρετικοί",
		ListBtn_pelts = "Λίστα: Δέρματα ζώων",
		ListBtn_kids_items = "Λίστα: Παιδικά αντικείμενα",
		ListBtn_meteors = "Λίστα: Αντικείμενα μετεωρίτη",
	},
	he = {
		TabTitle = "הבא דברים",
		SettingsSection = "הגדרות טלפורטציית פריטים",
		Destination = "יעד טלפורטציה",
		Speed = "מהירות טלפורטציה",
		RemoveLimitPrefix = "הסר מגבלת פריטים: ",
		BringLimit = "מגבלת הבאה (1 - 1250)",
		BringHeight = "גובה הבאה",
		TeleportItems = "Teleport Items",
		TeleportMarked = "שגר נבחרים",
		SearchPlaceholder = "חיפוש...",
		AllLabel = "הכל",
		NotifyTitle = NOTIFY_TITLE,
		NotifyMoved = "הועברו %d פריטים אל: %s",
		NotifyNotFound = NOT_FOUND_TEXT,
		Group_crafting = "יצירה",
		Group_fuel = "הבא דלק [BETA]",
		Group_food = "הבא אוכל",
		Group_bandages_medkits = "הבא ריפוי",
		Group_equipment = "ציוד",
		Group_cultists = "כת",
		Group_pelts = "פרוות בעלי חיים",
		Group_kids_items = "פריטי ילדים",
		Group_meteors = "הבא פריטי מטאור",
		ListBtn_crafting = "רשימה: יצירה",
		ListBtn_fuel = "רשימה: דלק",
		ListBtn_food = "רשימה: אוכל",
		ListBtn_bandages_medkits = "רשימה: ריפוי",
		ListBtn_equipment = "רשימה: ציוד",
		ListBtn_cultists = "רשימה: כת",
		ListBtn_pelts = "רשימה: פרוות בעלי חיים",
		ListBtn_kids_items = "רשימה: פריטי ילדים",
		ListBtn_meteors = "רשימה: פריטי מטאור",
	},
	bg = {
		TabTitle = "Донеси неща",
		SettingsSection = "Настройки за телепорт на предмети",
		Destination = "Цел на телепорта",
		Speed = "Скорост на телепорта",
		RemoveLimitPrefix = "Премахни лимита за предмети: ",
		BringLimit = "Лимит за носене (1 - 1250)",
		BringHeight = "Височина на носене",
		TeleportItems = "Teleport Items",
		TeleportMarked = "Телепортирай избраните",
		SearchPlaceholder = "Търсене...",
		AllLabel = "Всички",
		NotifyTitle = NOTIFY_TITLE,
		NotifyMoved = "Преместени %d предмета към: %s",
		NotifyNotFound = NOT_FOUND_TEXT,
		Group_crafting = "Крафт",
		Group_fuel = "Донеси гориво [BETA]",
		Group_food = "Донеси храна",
		Group_bandages_medkits = "Донеси лечение",
		Group_equipment = "Екипировка",
		Group_cultists = "Култисти",
		Group_pelts = "Животински кожи",
		Group_kids_items = "Детски предмети",
		Group_meteors = "Донеси метеоритни предмети",
		ListBtn_crafting = "Списък: Крафт",
		ListBtn_fuel = "Списък: Гориво",
		ListBtn_food = "Списък: Храна",
		ListBtn_bandages_medkits = "Списък: Лечение",
		ListBtn_equipment = "Списък: Екипировка",
		ListBtn_cultists = "Списък: Култисти",
		ListBtn_pelts = "Списък: Животински кожи",
		ListBtn_kids_items = "Списък: Детски предмети",
		ListBtn_meteors = "Списък: Метеоритни предмети",
	},
	hr = {
		TabTitle = "Donesi stvari",
		SettingsSection = "Postavke teleportacije predmeta",
		Destination = "Odredište teleportacije",
		Speed = "Brzina teleportacije",
		RemoveLimitPrefix = "Ukloni ograničenje predmeta: ",
		BringLimit = "Limit donošenja (1 - 1250)",
		BringHeight = "Visina donošenja",
		TeleportItems = "Teleport Items",
		TeleportMarked = "Teleportiraj označeno",
		SearchPlaceholder = "Pretraži...",
		AllLabel = "Sve",
		NotifyTitle = NOTIFY_TITLE,
		NotifyMoved = "Prebačeno %d predmeta na: %s",
		NotifyNotFound = NOT_FOUND_TEXT,
		Group_crafting = "Izrada",
		Group_fuel = "Donesi gorivo [BETA]",
		Group_food = "Donesi hranu",
		Group_bandages_medkits = "Donesi liječenje",
		Group_equipment = "Oprema",
		Group_cultists = "Kultisti",
		Group_pelts = "Životinjska krzna",
		Group_kids_items = "Dječji predmeti",
		Group_meteors = "Donesi meteor predmete",
		ListBtn_crafting = "Popis: Izrada",
		ListBtn_fuel = "Popis: Gorivo",
		ListBtn_food = "Popis: Hrana",
		ListBtn_bandages_medkits = "Popis: Liječenje",
		ListBtn_equipment = "Popis: Oprema",
		ListBtn_cultists = "Popis: Kultisti",
		ListBtn_pelts = "Popis: Životinjska krzna",
		ListBtn_kids_items = "Popis: Dječji predmeti",
		ListBtn_meteors = "Popis: Meteor predmeti",
	},
	lt = {
		TabTitle = "Atnešti daiktus",
		SettingsSection = "Daiktų teleportavimo nustatymai",
		Destination = "Teleportavimo tikslas",
		Speed = "Teleportavimo greitis",
		RemoveLimitPrefix = "Pašalinti daiktų limitą: ",
		BringLimit = "Atnešimo limitas (1 - 1250)",
		BringHeight = "Atnešimo aukštis",
		TeleportItems = "Teleport Items",
		TeleportMarked = "Teleportuoti pažymėtus",
		SearchPlaceholder = "Ieškoti...",
		AllLabel = "Visi",
		NotifyTitle = NOTIFY_TITLE,
		NotifyMoved = "Perkelta %d daiktų į: %s",
		NotifyNotFound = NOT_FOUND_TEXT,
		Group_crafting = "Kūrimas",
		Group_fuel = "Atnešti kuro [BETA]",
		Group_food = "Atnešti maisto",
		Group_bandages_medkits = "Atnešti gydymo",
		Group_equipment = "Įranga",
		Group_cultists = "Kultistai",
		Group_pelts = "Gyvūnų kailiai",
		Group_kids_items = "Vaikiški daiktai",
		Group_meteors = "Atnešti meteorito daiktus",
		ListBtn_crafting = "Sąrašas: Kūrimas",
		ListBtn_fuel = "Sąrašas: Kurą",
		ListBtn_food = "Sąrašas: Maistas",
		ListBtn_bandages_medkits = "Sąrašas: Gydymas",
		ListBtn_equipment = "Sąrašas: Įranga",
		ListBtn_cultists = "Sąrašas: Kultistai",
		ListBtn_pelts = "Sąrašas: Gyvūnų kailiai",
		ListBtn_kids_items = "Sąrašas: Vaikiški daiktai",
		ListBtn_meteors = "Sąrašas: Meteorito daiktai",
	},
}

local SUPPORTED_LANG_SET = {}
for _, code in ipairs(ALL_31_LANGUAGES) do
	SUPPORTED_LANG_SET[code] = true
end

local function trimStr(s)
	return tostring(s or ""):match("^%s*(.-)%s*$") or ""
end

local function normalizeLangCode(raw)
	local s = trimStr(raw):lower()
	if s == "" then return nil end
	if SUPPORTED_LANG_SET[s] then
		return s
	end
	local shortCode = s:sub(1, 2)
	if SUPPORTED_LANG_SET[shortCode] then
		return shortCode
	end
	return nil
end

local function detectCurrentLanguage(Window, WindUI)
	local settingsState = type(EV.SettingsState) == "table" and EV.SettingsState or nil
	local savedSettings = type(EV.SavedSettings) == "table" and EV.SavedSettings or nil

	local candidates = {
		settingsState and settingsState.LanguageCode,
		savedSettings and savedSettings.LanguageCode,
		EV.Language,
		EV.CurrentLanguage,
		EV.Locale,
		EV.Lang,
		Env.EV_Language,
		Env.EV_Locale,
	}
	if type(Window) == "table" then
		table.insert(candidates, Window.Language)
		table.insert(candidates, Window.Locale)
		if type(Window.Config) == "table" then
			table.insert(candidates, Window.Config.Language)
			table.insert(candidates, Window.Config.Locale)
		end
	end
	if type(WindUI) == "table" then
		table.insert(candidates, WindUI.Language)
		table.insert(candidates, WindUI.Locale)
	end

	for _, c in ipairs(candidates) do
		local code = normalizeLangCode(c)
		if code then
			return code
		end
	end

	return "en"
end

local function getDict(Window, WindUI)
	local lang = detectCurrentLanguage(Window, WindUI)
	return TRANSLATIONS[lang] or TRANSLATIONS.en, lang
end

local function getSpeedValuesForLang(langCode)
	local map = SPEED_LABELS[langCode] or SPEED_LABELS.en
	local out = {}
	for _, key in ipairs(SPEED_KEYS) do
		table.insert(out, map[key])
	end
	return out
end

local function resolveSpeedKey(rawSpeed)
	local s = trimStr(rawSpeed):lower()
	if s == "" then return "Medium" end

	local aliases = {
		ultraslow = "UltraSlow",
		["ultra slow"] = "UltraSlow",
		["ultra wolna"] = "UltraSlow",
		slow = "Slow",
		wolna = "Slow",
		medium = "Medium",
		["średnia"] = "Medium",
		srednia = "Medium",
		fast = "Fast",
		szybka = "Fast",
		ultrafast = "UltraFast",
		["ultra fast"] = "UltraFast",
		["ultra szybka"] = "UltraFast",
	}

	if aliases[s] then
		return aliases[s]
	end

	for _, langMap in pairs(SPEED_LABELS) do
		for key, label in pairs(langMap) do
			if tostring(label):lower() == s then
				return key
			end
		end
	end

	return "Medium"
end

local function getSpeedLabel(speedKey, langCode)
	local map = SPEED_LABELS[langCode] or SPEED_LABELS.en
	return map[speedKey] or map.Medium
end

local function matchesExactItemName(objName, targetName)
	local a = trimStr(objName):lower()
	local b = trimStr(targetName):lower()
	return a ~= "" and b ~= "" and a == b
end

local function filterGroupItemsByPrefix(items, query)
	local q = trimStr(query)
	if q == "" or q:upper() == "ALL" then
		local copy = {}
		for _, v in ipairs(items) do table.insert(copy, v) end
		return copy
	end

	local qLower = q:lower()
	local result = {}
	for _, name in ipairs(items) do
		if tostring(name):lower():sub(1, #qLower) == qLower then
			table.insert(result, name)
		end
	end
	return result
end

local function boostSimulationRadius()
	pcall(function()
		if typeof(setsimulationradius) == "function" then
			setsimulationradius(math.huge, math.huge)
		end
		if LocalPlayer and typeof(sethiddenproperty) == "function" then
			sethiddenproperty(LocalPlayer, "SimulationRadius", 10000)
			sethiddenproperty(LocalPlayer, "MaxSimulationRadius", 10000)
		end
	end)
end

local function getDragRemotes()
	local startRemote, stopRemote
	pcall(function()
		local remotes = ReplicatedStorage:FindFirstChild("RemoteEvents")
		if remotes then
			startRemote = remotes:FindFirstChild("RequestStartDraggingItem")
			stopRemote = remotes:FindFirstChild("StopDraggingItem")
		end
	end)
	return startRemote, stopRemote
end

local function beginItemDrag(item)
	if not item or not item.Parent then return end
	local startRemote = getDragRemotes()
	if startRemote and typeof(startRemote.FireServer) == "function" then
		pcall(function()
			startRemote:FireServer(item)
		end)
	end
end

local function endItemDrag(item)
	if not item then return end
	local _, stopRemote = getDragRemotes()
	if stopRemote and typeof(stopRemote.FireServer) == "function" then
		pcall(function()
			stopRemote:FireServer(item)
		end)
	end
end

local function getSpeedConfig(speedKey)
	local key = resolveSpeedKey(speedKey)
	if key == "UltraSlow" then
		return { mode = "interval", delay = 1.0 }
	elseif key == "Slow" then
		return { mode = "interval", delay = 0.1 }
	elseif key == "Medium" then
		return { mode = "interval", delay = 1 / 25 }
	elseif key == "Fast" then
		return { mode = "interval", delay = 1 / 56 }
	elseif key == "UltraFast" then
		return { mode = "instant", delay = 0 }
	end
	return { mode = "interval", delay = 1 / 25 }
end

local function getPlayerRoot()
	local char = LocalPlayer and LocalPlayer.Character
	if not char then return nil end
	return char:FindFirstChild("HumanoidRootPart")
		or char:FindFirstChildWhichIsA("BasePart")
end

local function findMainFireTarget()
	local mainFire = workspace:FindFirstChild("MainFire", true)
	if mainFire then
		if mainFire:IsA("BasePart") then
			return mainFire, mainFire.CFrame
		elseif mainFire:IsA("Model") then
			local part = mainFire.PrimaryPart or mainFire:FindFirstChildWhichIsA("BasePart", true)
			local ok, pivot = pcall(function() return mainFire:GetPivot() end)
			if ok and typeof(pivot) == "CFrame" then
				return part or mainFire, pivot
			end
			if part then
				return part, part.CFrame
			end
		end
	end
	return nil, CFrame.new(0, 5, 0)
end

local function getVolcanoLava()
	local ok, lava = pcall(function()
		local map = workspace:FindFirstChild("Map")
		if not map then return nil end
		local landmarks = map:FindFirstChild("Landmarks")
		if not landmarks then return nil end
		local volcano = landmarks:FindFirstChild("Volcano")
		if not volcano then return nil end
		local functional = volcano:FindFirstChild("Functional")
		if not functional then return nil end
		return functional:FindFirstChild("Lava")
	end)
	return ok and lava or nil
end

local function getLavaBurnRemote()
	local ok, remote = pcall(function()
		local remotes = ReplicatedStorage:FindFirstChild("RemoteEvents")
		return remotes and remotes:FindFirstChild("RequestLavaBurnItem") or nil
	end)
	return ok and remote or nil
end

local function getFireRemote()
	local ok, remote = pcall(function()
		local remotes = ReplicatedStorage:FindFirstChild("RemoteEvents")
		if not remotes then return nil end
		for _, name in ipairs({ "RequestFireBurnItem", "RequestBurnItem", "BurnItem", "FeedFire" }) do
			local r = remotes:FindFirstChild(name)
			if r then return r end
		end
		return nil
	end)
	return ok and remote or nil
end

local function zeroVelocityOnPart(part)
	if not part or not part:IsA("BasePart") then return end
	pcall(function()
		part.Anchored = false
		part.CanCollide = true
		part.AssemblyLinearVelocity = Vector3.zero
		part.AssemblyAngularVelocity = Vector3.zero
		part.Velocity = Vector3.zero
		part.RotVelocity = Vector3.zero
	end)
end

local function setItemCFrameExact(item, cf)
	if not item or not item.Parent then return false end
	local okMove = false
	pcall(function()
		if item:IsA("BasePart") then
			zeroVelocityOnPart(item)
			item.CFrame = cf
			zeroVelocityOnPart(item)
			okMove = true
		elseif item:IsA("Model") then
			for _, d in ipairs(item:GetDescendants()) do
				if d:IsA("BasePart") then
					zeroVelocityOnPart(d)
				end
			end
			if typeof(item.PivotTo) == "function" then
				item:PivotTo(cf)
				okMove = true
			elseif item.PrimaryPart then
				item.PrimaryPart.CFrame = cf
				okMove = true
			else
				local part = item:FindFirstChildWhichIsA("BasePart", true)
				if part then
					part.CFrame = cf
					okMove = true
				end
			end
			for _, d in ipairs(item:GetDescendants()) do
				if d:IsA("BasePart") then
					zeroVelocityOnPart(d)
				end
			end
		elseif item:IsA("Tool") then
			for _, d in ipairs(item:GetDescendants()) do
				if d:IsA("BasePart") then
					zeroVelocityOnPart(d)
				end
			end
			local handle = item:FindFirstChild("Handle") or item:FindFirstChildWhichIsA("BasePart", true)
			if handle and handle:IsA("BasePart") then
				handle.CFrame = cf
				okMove = true
			end
		end
	end)
	return okMove
end

local function resolveTargetCFrame(destName, heightOffset)
	local yBoost = math.clamp(tonumber(heightOffset) or 31, 1, 70)
	local root = getPlayerRoot()
	local baseY = root and root.Position.Y or 5

	if destName == "Player" then
		if root then
			local front = root.CFrame * CFrame.new(0, 0, -4)
			return CFrame.new(front.X, root.Position.Y + yBoost, front.Z)
		end
		return CFrame.new(0, yBoost, 0)
	elseif destName == "MainFire" then
		local _, fireCf = findMainFireTarget()
		return CFrame.new(fireCf.X, fireCf.Y + yBoost, fireCf.Z)
	elseif destName == "Crafting" then
		return CFrame.new(20, baseY + yBoost, -6)
	elseif destName == "Void" then
		return CFrame.new(-1, -67 + yBoost, 0)
	elseif destName == "Volcano" then
		local lava = getVolcanoLava()
		if lava and lava:IsA("BasePart") then
			return CFrame.new(lava.Position.X, lava.Position.Y + yBoost, lava.Position.Z)
		end
		return CFrame.new(0, yBoost, 0)
	end

	return CFrame.new(0, baseY + yBoost, 0)
end

local function teleportItemToDestination(item, destName, heightOffset)
	if not item or not item.Parent then
		return false
	end
	boostSimulationRadius()
	beginItemDrag(item)

	local targetCf = resolveTargetCFrame(destName, heightOffset)
	local okMove = setItemCFrameExact(item, targetCf)

	if destName == "MainFire" then
		local fireTarget = findMainFireTarget()
		local fireRemote = getFireRemote()
		if fireRemote and fireTarget then
			pcall(function()
				if typeof(fireRemote.FireServer) == "function" then
					fireRemote:FireServer(item, fireTarget)
				elseif typeof(fireRemote.InvokeServer) == "function" then
					fireRemote:InvokeServer(item, fireTarget)
				end
			end)
		end
	elseif destName == "Volcano" then
		local lava = getVolcanoLava()
		local remote = getLavaBurnRemote()
		if remote and lava and typeof(remote.InvokeServer) == "function" then
			pcall(function()
				remote:InvokeServer(item, lava)
			end)
		end
	end

	task.delay(0.05, function()
		endItemDrag(item)
	end)

	return okMove
end

local function hasBlockedAncestor(obj)
	local cur = obj and obj.Parent
	while cur and cur ~= workspace do
		local lname = tostring(cur.Name):lower()
		for _, blocked in ipairs(BLOCKED_ANCESTOR_NAMES) do
			if lname == blocked or lname:find(blocked, 1, true) then
				return true
			end
		end
		cur = cur.Parent
	end
	return false
end

local function hasBlockedName(obj)
	local lname = tostring(obj and obj.Name or ""):lower()
	for _, kw in ipairs(BLOCKED_NAME_KEYWORDS) do
		if lname:find(kw, 1, true) then
			return true
		end
	end
	return false
end

local function isOversizedStructure(obj)
	if obj:IsA("BasePart") then
		local sz = obj.Size
		if sz.Magnitude > 24 or math.max(sz.X, sz.Y, sz.Z) > 12 then
			return true
		end
	elseif obj:IsA("Model") then
		local partCount = 0
		for _, d in ipairs(obj:GetDescendants()) do
			if d:IsA("BasePart") then
				partCount += 1
				if partCount > 65 then
					return true
				end
				local sz = d.Size
				if math.max(sz.X, sz.Y, sz.Z) > 14 then
					return true
				end
			end
		end
	end
	return false
end

local function isCultistName(name)
	return CULTIST_NAME_SET[trimStr(name):lower()] == true
end

local function hasCultistAncestorOrSelf(obj)
	local cur = obj
	while cur and cur ~= workspace do
		if isCultistName(cur.Name) then
			return true
		end
		cur = cur.Parent
	end
	return false
end

local function isCultistDead(obj)
	if not obj or not obj.Parent then
		return false
	end

	local targetModel = obj:IsA("Model") and obj or (obj.Parent and obj.Parent:IsA("Model") and obj.Parent or nil)
	local checkObj = targetModel or obj

	local deadAttr = checkObj:GetAttribute("Dead") or checkObj:GetAttribute("IsDead") or checkObj:GetAttribute("Died")
	if deadAttr == true then
		return true
	end

	if targetModel then
		local hum = targetModel:FindFirstChildOfClass("Humanoid")
		if not hum then
			return true
		end
		if hum.Health <= 0 or hum.MaxHealth <= 0 then
			return true
		end
		local okState, state = pcall(function() return hum:GetState() end)
		if okState and state == Enum.HumanoidStateType.Dead then
			return true
		end
		local hrp = targetModel:FindFirstChild("HumanoidRootPart") or targetModel.PrimaryPart or targetModel:FindFirstChildWhichIsA("BasePart", true)
		if not hrp or not hrp:IsA("BasePart") then
			return true
		end
		return false
	end

	return false
end

local function isCandidateItem(obj, char, requireDeadCultist)
	if not obj or not obj.Parent then return false end
	if char and (obj == char or obj:IsDescendantOf(char)) then return false end
	if hasBlockedAncestor(obj) or hasBlockedName(obj) or isOversizedStructure(obj) then
		return false
	end

	if requireDeadCultist then
		if obj:IsA("Model") then
			return isCultistDead(obj)
		elseif obj:IsA("BasePart") and obj.Parent and obj.Parent:IsA("Model") then
			return isCultistDead(obj.Parent)
		end
		return false
	end

	if hasCultistAncestorOrSelf(obj) then
		return false
	end

	if obj:IsA("Tool") then
		return true
	elseif obj:IsA("Model") then
		if obj:FindFirstChildOfClass("Humanoid") then return false end
		return obj.PrimaryPart ~= nil or obj:FindFirstChildWhichIsA("BasePart", true) ~= nil
	elseif obj:IsA("BasePart") then
		if obj.Name == "Baseplate" or obj.Name == "Terrain" or obj.Name == "Lava" then return false end
		if obj.Parent and obj.Parent:IsA("Model") and obj.Parent:FindFirstChildOfClass("Humanoid") then
			return false
		end
		return true
	end
	return false
end

local function getGuiAccentColor(Window, WindUI)
	local chosenColor = nil
	pcall(function()
		if type(EV.ThemeColor) == "Color3" then
			chosenColor = EV.ThemeColor
		elseif type(EV.AccentColor) == "Color3" then
			chosenColor = EV.AccentColor
		elseif type(Env.EV_ThemeColor) == "Color3" then
			chosenColor = Env.EV_ThemeColor
		elseif type(Window) == "table" then
			if typeof(Window.AccentColor) == "Color3" then
				chosenColor = Window.AccentColor
			elseif type(Window.Theme) == "table" and typeof(Window.Theme.Accent) == "Color3" then
				chosenColor = Window.Theme.Accent
			end
		end
		if not chosenColor and type(WindUI) == "table" then
			if typeof(WindUI.AccentColor) == "Color3" then
				chosenColor = WindUI.AccentColor
			elseif type(WindUI.Theme) == "table" and typeof(WindUI.Theme.Accent) == "Color3" then
				chosenColor = WindUI.Theme.Accent
			end
		end
	end)
	if typeof(chosenColor) == "Color3" then
		return chosenColor
	end
	return Color3.fromRGB(165, 45, 70)
end

local function sendTeleportNotification(WindUI, count, destName, dict, notFound)
	local d = dict or TRANSLATIONS.en
	local msg
	if notFound or (tonumber(count) or 0) <= 0 then
		msg = d.NotifyNotFound or NOT_FOUND_TEXT
	else
		msg = (d.NotifyMoved or TRANSLATIONS.en.NotifyMoved):format(tonumber(count) or 0, tostring(destName or "Player"))
	end
	local title = NOTIFY_TITLE
	local notified = false
	pcall(function()
		if type(WindUI) == "table" and typeof(WindUI.Notify) == "function" then
			WindUI:Notify({
				Title = title,
				Content = msg,
				Duration = 4,
			})
			notified = true
		end
	end)
	if not notified then
		pcall(function()
			local sg = Instance.new("ScreenGui")
			sg.Name = "EV_TeleportNotify"
			sg.DisplayOrder = 999999
			sg.IgnoreGuiInset = true
			local okP = pcall(function() sg.Parent = CoreGui end)
			if not okP then
				local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
				if pg then sg.Parent = pg end
			end
			local frame = Instance.new("Frame")
			frame.Size = UDim2.fromOffset(330, 52)
			frame.Position = UDim2.new(0.5, -165, 0.12, 0)
			frame.BackgroundColor3 = Color3.fromRGB(32, 8, 16)
			frame.BackgroundTransparency = 0.1
			frame.BorderSizePixel = 0
			frame.Parent = sg
			local corner = Instance.new("UICorner")
			corner.CornerRadius = UDim.new(0, 10)
			corner.Parent = frame
			local lbl = Instance.new("TextLabel")
			lbl.Size = UDim2.new(1, -16, 1, 0)
			lbl.Position = UDim2.fromOffset(8, 0)
			lbl.BackgroundTransparency = 1
			lbl.Font = Enum.Font.GothamBold
			lbl.TextSize = 13
			lbl.TextColor3 = Color3.fromRGB(250, 242, 245)
			lbl.Text = title .. "\n" .. msg
			lbl.Parent = frame
			task.delay(3.5, function()
				pcall(function() sg:Destroy() end)
			end)
		end)
	end
end

local function resolveTab(Window, titleText)
	for _, fnName in ipairs({ "Tab", "AddTab", "CreateTab" }) do
		local fn = Window[fnName]
		if typeof(fn) == "function" then
			local ok, tab = pcall(fn, Window, { Title = titleText, Icon = "package", Locked = false })
			if ok and tab then
				return tab
			end
		end
	end
	return nil
end

local function safeUiCall(fn, ...)
	if typeof(fn) ~= "function" then return nil end
	local ok, res = pcall(fn, ...)
	return ok and res or nil
end

local function addSliderSafe(sec, opts)
	if typeof(sec.Slider) == "function" then
		local sl = safeUiCall(sec.Slider, sec, opts)
		if sl then return sl end
	end
	return safeUiCall(sec.Input, sec, {
		Title = opts.Title,
		Icon = opts.Icon,
		Placeholder = tostring(opts.Default or opts.Min or 1),
		Value = tostring(opts.Default or opts.Min or 1),
		Callback = function(txt)
			local num = tonumber(tostring(txt or ""):match("%-?%d+"))
			if num and type(opts.Callback) == "function" then
				opts.Callback(math.clamp(num, opts.Min or 1, opts.Max or 100))
			end
		end,
	})
end

local function findButtonInstanceByTitle(titleText)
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

local function computeListPositionNearAnchor(anchorBtn, boxW, boxH)
	local cam = workspace.CurrentCamera
	local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
	local margin = 8

	if anchorBtn and anchorBtn:IsA("GuiObject") then
		local pos = anchorBtn.AbsolutePosition
		local size = anchorBtn.AbsoluteSize
		local x = pos.X + size.X + 12
		if x + boxW + margin > vp.X then
			x = math.max(margin, vp.X - boxW - margin)
		end
		x = math.clamp(x, margin, math.max(margin, vp.X - boxW - margin))
		local y = math.clamp(pos.Y, margin, math.max(margin, vp.Y - boxH - margin))
		return UDim2.fromOffset(x, y)
	end

	return UDim2.new(0.5, -math.floor(boxW / 2), 0.5, -math.floor(boxH / 2))
end

local function isPointInsideGui(guiObj, pt)
	if not guiObj or not guiObj.Visible then return false end
	local absPos = guiObj.AbsolutePosition
	local absSize = guiObj.AbsoluteSize
	return pt.X >= absPos.X and pt.X <= (absPos.X + absSize.X)
		and pt.Y >= absPos.Y and pt.Y <= (absPos.Y + absSize.Y)
end

local function setElementTitleSafe(uiObj, newTitle)
	if not uiObj then return end
	pcall(function()
		if typeof(uiObj.SetTitle) == "function" then
			uiObj:SetTitle(newTitle)
			return
		end
		if typeof(uiObj.Set) == "function" then
			uiObj:Set(newTitle)
			return
		end
		if uiObj.Title ~= nil then
			uiObj.Title = newTitle
		end
		if uiObj:IsA("TextButton") or uiObj:IsA("TextLabel") then
			uiObj.Text = newTitle
		end
	end)
end

local knownTabTitles = {
	["bring stuff"] = true,
}
for _, dict in pairs(TRANSLATIONS) do
	if type(dict.TabTitle) == "string" and dict.TabTitle ~= "" then
		knownTabTitles[dict.TabTitle:lower()] = true
	end
end

local function setTabTitleSafe(tabObj, Window, newTitle)
	if not tabObj or type(newTitle) ~= "string" or newTitle == "" then return end

	setElementTitleSafe(tabObj, newTitle)

	pcall(function()
		for _, key in ipairs({ "TabButton", "Button", "TitleLabel", "Label", "Header", "TextLabel", "Instance" }) do
			if tabObj[key] then
				setElementTitleSafe(tabObj[key], newTitle)
			end
		end
	end)

	pcall(function()
		if type(tabObj.Elements) == "table" then
			for _, el in pairs(tabObj.Elements) do
				if type(el) == "table" then
					setElementTitleSafe(el, newTitle)
				end
			end
		end
	end)

	pcall(function()
		local roots = {}
		if CoreGui then table.insert(roots, CoreGui) end
		local pg = LocalPlayer and LocalPlayer:FindFirstChildOfClass("PlayerGui")
		if pg then table.insert(roots, pg) end

		for _, root in ipairs(roots) do
			for _, desc in ipairs(root:GetDescendants()) do
				if (desc:IsA("TextLabel") or desc:IsA("TextButton")) and desc.Name ~= "EV_SecondItemList" then
					local txtLower = trimStr(desc.Text):lower()
					if knownTabTitles[txtLower] then
						desc.Text = newTitle
					end
				end
			end
		end
	end)
end

local function syncDropdownOptionsSafe(dropdownObj, valuesList, currentValue)
	if not dropdownObj then return end
	pcall(function()
		if typeof(dropdownObj.Refresh) == "function" then
			dropdownObj:Refresh(valuesList)
		elseif typeof(dropdownObj.SetValues) == "function" then
			dropdownObj:SetValues(valuesList)
		end
		if currentValue ~= nil and typeof(dropdownObj.Select) == "function" then
			dropdownObj:Select(currentValue)
		end
	end)
end

local function Init(Window, WindUI, SignalAPI)
	if type(Window) ~= "table" then return nil end

	local alive = true
	local selectedDestination = "Player"
	local selectedSpeedKey = "Medium"
	local bringLimit = 1250
	local removeLimitEnabled = false
	local heightSliderY = 31
	local listGui = nil
	local activeGroupId = nil
	local outsideClickConn = nil
	local syncConn = nil
	local langCallbackConn = nil
	local stopKeyConn = nil
	local stopGui = nil
	local stopRequested = false
	local isTeleportRunning = false
	local activeLangCode = detectCurrentLanguage(Window, WindUI)

	local uiRefs = {
		Tab = nil,
		SecSettings = nil,
		DestinationDropdown = nil,
		SpeedDropdown = nil,
		RemoveLimitButton = nil,
		BringLimitControl = nil,
		BringHeightControl = nil,
		Groups = {},
	}

	local function destroyStopGui()
		if stopGui and stopGui.Parent then
			pcall(function() stopGui:Destroy() end)
		end
		stopGui = nil
	end

	local function triggerStopTeleport()
		if isTeleportRunning then
			stopRequested = true
		end
		destroyStopGui()
	end

	local function isMobileDevice()
		local ok, isTouchOnly = pcall(function()
			return UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled and not UserInputService.MouseEnabled
		end)
		if ok and isTouchOnly then
			return true
		end
		local cam = workspace.CurrentCamera
		local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
		if UserInputService.TouchEnabled and math.min(vp.X, vp.Y) <= 650 then
			return true
		end
		return false
	end

	local function showStopGui()
		destroyStopGui()
		stopRequested = false

		local sg = Instance.new("ScreenGui")
		sg.Name = "EV_TeleportStopOverlay"
		sg.ResetOnSpawn = false
		sg.DisplayOrder = 999998
		sg.IgnoreGuiInset = true
		local okP = pcall(function() sg.Parent = CoreGui end)
		if not okP then
			local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
			if pg then sg.Parent = pg end
		end
		stopGui = sg

		local btn = Instance.new("TextButton")
		btn.Name = "StopButton"
		btn.Size = UDim2.fromOffset(96, 38)
		btn.Position = UDim2.new(1, -108, 0, 12)
		btn.BackgroundColor3 = Color3.fromRGB(205, 32, 48)
		btn.BackgroundTransparency = 0.05
		btn.BorderSizePixel = 0
		btn.AutoButtonColor = true
		btn.Font = Enum.Font.GothamBold
		btn.TextSize = 14
		btn.TextColor3 = Color3.fromRGB(255, 255, 255)
		btn.Text = "Stop"
		btn.Parent = sg

		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, 8)
		corner.Parent = btn

		local stroke = Instance.new("UIStroke")
		stroke.Color = Color3.fromRGB(255, 120, 130)
		stroke.Thickness = 1.2
		stroke.Transparency = 0.25
		stroke.Parent = btn

		if not isMobileDevice() then
			local dot = Instance.new("Frame")
			dot.Name = "PcStopCircle"
			dot.Size = UDim2.fromOffset(18, 18)
			dot.Position = UDim2.new(1, -132, 0, 22)
			dot.BackgroundColor3 = Color3.fromRGB(10, 10, 12)
			dot.BackgroundTransparency = 0.05
			dot.BorderSizePixel = 0
			dot.Parent = sg

			local dotCorner = Instance.new("UICorner")
			dotCorner.CornerRadius = UDim.new(1, 0)
			dotCorner.Parent = dot

			local dotStroke = Instance.new("UIStroke")
			dotStroke.Color = Color3.fromRGB(45, 45, 52)
			dotStroke.Thickness = 1
			dotStroke.Transparency = 0.15
			dotStroke.Parent = dot

			local dotLabel = Instance.new("TextLabel")
			dotLabel.Name = "KeybindLabel"
			dotLabel.Size = UDim2.fromScale(1, 1)
			dotLabel.BackgroundTransparency = 1
			dotLabel.Font = Enum.Font.GothamBold
			dotLabel.TextSize = 10
			dotLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
			dotLabel.Text = "T"
			dotLabel.Parent = dot
		end

		btn.MouseButton1Click:Connect(triggerStopTeleport)
		btn.Activated:Connect(triggerStopTeleport)
	end

	stopKeyConn = UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if not alive or gameProcessed then return end
		if input.KeyCode == Enum.KeyCode.T and isTeleportRunning then
			triggerStopTeleport()
		end
	end)

	local function closeSecondList()
		activeGroupId = nil
		if outsideClickConn then
			pcall(function() outsideClickConn:Disconnect() end)
			outsideClickConn = nil
		end
		if listGui and listGui.Parent then
			pcall(function() listGui:Destroy() end)
		end
		listGui = nil
	end

	local function cleanup()
		if not alive then return end
		alive = false
		stopRequested = true
		isTeleportRunning = false
		destroyStopGui()
		closeSecondList()
		if stopKeyConn then
			pcall(function() stopKeyConn:Disconnect() end)
			stopKeyConn = nil
		end
		if syncConn then
			pcall(function() syncConn:Disconnect() end)
			syncConn = nil
		end
		EV.ActiveFeatures.ItemTeleport = nil
	end

	local apiObj = SignalAPI or Env.EV_SignalAPI or EV.SignalAPI
	if type(apiObj) == "table" and type(apiObj.OnScriptDisabled) == "function" then
		apiObj.OnScriptDisabled(cleanup)
	elseif type(EV.OnScriptDisabled) == "function" then
		EV.OnScriptDisabled(cleanup)
	end

	local function applyLanguageToUi()
		local dict, langCode = getDict(Window, WindUI)
		activeLangCode = langCode

		setTabTitleSafe(uiRefs.Tab, Window, dict.TabTitle)
		setElementTitleSafe(uiRefs.SecSettings, dict.SettingsSection)
		setElementTitleSafe(uiRefs.DestinationDropdown, dict.Destination)
		setElementTitleSafe(uiRefs.SpeedDropdown, dict.Speed)
		setElementTitleSafe(uiRefs.RemoveLimitButton, dict.RemoveLimitPrefix .. (removeLimitEnabled and "ON" or "OFF"))
		setElementTitleSafe(uiRefs.BringLimitControl, dict.BringLimit)
		setElementTitleSafe(uiRefs.BringHeightControl, dict.BringHeight)

		syncDropdownOptionsSafe(uiRefs.SpeedDropdown, getSpeedValuesForLang(langCode), getSpeedLabel(selectedSpeedKey, langCode))

		for _, gRef in ipairs(uiRefs.Groups) do
			local gid = gRef.Id
			setElementTitleSafe(gRef.Section, dict["Group_" .. gid] or gRef.DefaultTitle)
			setElementTitleSafe(gRef.ListButton, dict["ListBtn_" .. gid] or gRef.DefaultButtonTitle)
			setElementTitleSafe(gRef.TeleportButton, dict.TeleportItems)
		end
	end

	local prevLangCallback = EV.OnLanguageChanged
	langCallbackConn = function(newLangCode)
		if type(prevLangCallback) == "function" then
			pcall(prevLangCallback, newLangCode)
		end
		if alive then
			if type(newLangCode) == "string" and normalizeLangCode(newLangCode) then
				EV.Language = normalizeLangCode(newLangCode)
			end
			applyLanguageToUi()
		end
	end
	EV.OnLanguageChanged = langCallbackConn

	local function collectMatched(nameList, requireDeadCultist)
		local char = LocalPlayer and LocalPlayer.Character
		local matched = {}
		local seen = {}

		for _, obj in ipairs(workspace:GetDescendants()) do
			if not alive or stopRequested then
				break
			end

			if not seen[obj] and isCandidateItem(obj, char, requireDeadCultist == true) then
				for _, targetName in ipairs(nameList) do
					if matchesExactItemName(obj.Name, targetName) then
						local chosen = obj
						if obj:IsA("BasePart") and obj.Parent and (obj.Parent:IsA("Model") or obj.Parent:IsA("Tool")) then
							if matchesExactItemName(obj.Parent.Name, targetName)
								and not isOversizedStructure(obj.Parent)
								and not hasBlockedName(obj.Parent)
								and not hasBlockedAncestor(obj.Parent) then
								chosen = obj.Parent
							end
						end
						if requireDeadCultist then
							if not isCultistDead(chosen) then
								break
							end
							if not chosen:IsA("Model") and chosen.Parent and chosen.Parent:IsA("Model") and isCultistDead(chosen.Parent) then
								chosen = chosen.Parent
							end
						elseif hasCultistAncestorOrSelf(chosen) then
							break
						end
						if not seen[chosen]
							and not isOversizedStructure(chosen)
							and not hasBlockedName(chosen)
							and not hasBlockedAncestor(chosen) then
							seen[chosen] = true
							table.insert(matched, chosen)
						end
						break
					end
				end
			end
		end

		return matched
	end

	local function runTeleport(nameList, requireDeadCultist)
		closeSecondList()
		local dict = getDict(Window, WindUI)
		if not alive or type(nameList) ~= "table" or #nameList == 0 then
			return 0
		end

		if isTeleportRunning then
			stopRequested = true
		end

		isTeleportRunning = true
		stopRequested = false
		showStopGui()

		boostSimulationRadius()
		local matched = collectMatched(nameList, requireDeadCultist)

		if not alive or stopRequested then
			isTeleportRunning = false
			stopRequested = false
			destroyStopGui()
			return 0
		end

		local maxCount = removeLimitEnabled and #matched or math.min(#matched, bringLimit)

		if maxCount == 0 then
			isTeleportRunning = false
			stopRequested = false
			destroyStopGui()
			if alive then
				sendTeleportNotification(WindUI, 0, selectedDestination, dict, true)
			end
			return 0
		end

		local speedCfg = getSpeedConfig(selectedSpeedKey)
		local movedCount = 0

		if speedCfg.mode == "instant" then
			local maxConcurrent = 48
			local activeTasks = 0
			for i = 1, maxCount do
				if not alive or stopRequested then break end
				local inst = matched[i]
				if inst and inst.Parent then
					activeTasks += 1
					task.spawn(function()
						if alive and not stopRequested and inst and inst.Parent then
							if teleportItemToDestination(inst, selectedDestination, heightSliderY) then
								movedCount += 1
							end
						end
						activeTasks -= 1
					end)
					while activeTasks >= maxConcurrent and alive and not stopRequested do
						RunService.Heartbeat:Wait()
					end
				end
			end
			while activeTasks > 0 and alive do
				RunService.Heartbeat:Wait()
			end
		else
			for i = 1, maxCount do
				if not alive or stopRequested then break end
				local inst = matched[i]
				if inst and teleportItemToDestination(inst, selectedDestination, heightSliderY) then
					movedCount += 1
				end
				if i < maxCount and speedCfg.delay > 0 then
					local elapsed = 0
					while elapsed < speedCfg.delay and alive and not stopRequested do
						elapsed += RunService.Heartbeat:Wait()
					end
				end
			end
		end

		isTeleportRunning = false
		stopRequested = false
		destroyStopGui()

		if alive then
			sendTeleportNotification(WindUI, movedCount, selectedDestination, dict, movedCount == 0)
		end
		return movedCount
	end

	local function openSecondList(groupDef, markedSet, getQuery, setQuery, anchorBtn)
		if activeGroupId == groupDef.Id and listGui then
			closeSecondList()
			return
		end

		closeSecondList()
		activeGroupId = groupDef.Id
		local dict = getDict(Window, WindUI)

		local sg = Instance.new("ScreenGui")
		sg.Name = "EV_SecondItemList"
		sg.ResetOnSpawn = false
		sg.DisplayOrder = 999990
		sg.IgnoreGuiInset = true
		local okParent = pcall(function() sg.Parent = CoreGui end)
		if not okParent then
			local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
			if pg then sg.Parent = pg end
		end
		listGui = sg

		local boxW, boxH = 236, 352
		local box = Instance.new("Frame")
		box.Size = UDim2.fromOffset(boxW, boxH)
		box.Position = computeListPositionNearAnchor(anchorBtn, boxW, boxH)
		box.BackgroundTransparency = 0.05
		box.BorderSizePixel = 0
		box.Parent = sg

		local boxCorner = Instance.new("UICorner")
		boxCorner.CornerRadius = UDim.new(0, 12)
		boxCorner.Parent = box

		local boxStroke = Instance.new("UIStroke")
		boxStroke.Transparency = 0.45
		boxStroke.Thickness = 1.2
		boxStroke.Parent = box

		local searchInput = Instance.new("TextBox")
		searchInput.Size = UDim2.new(1, -18, 0, 32)
		searchInput.Position = UDim2.fromOffset(9, 9)
		searchInput.BackgroundTransparency = 0.15
		searchInput.BorderSizePixel = 0
		searchInput.Font = Enum.Font.Gotham
		searchInput.TextSize = 13
		searchInput.PlaceholderText = dict.SearchPlaceholder or "Search..."
		searchInput.Text = type(getQuery) == "function" and getQuery() or ""
		searchInput.ClearTextOnFocus = false
		searchInput.Parent = box

		local searchCorner = Instance.new("UICorner")
		searchCorner.CornerRadius = UDim.new(0, 8)
		searchCorner.Parent = searchInput

		local searchStroke = Instance.new("UIStroke")
		searchStroke.Transparency = 0.75
		searchStroke.Thickness = 1
		searchStroke.Parent = searchInput

		local allRow = Instance.new("TextButton")
		allRow.Size = UDim2.new(1, -18, 0, 30)
		allRow.Position = UDim2.fromOffset(9, 47)
		allRow.BackgroundTransparency = 0.55
		allRow.BorderSizePixel = 0
		allRow.TextXAlignment = Enum.TextXAlignment.Left
		allRow.Font = Enum.Font.GothamMedium
		allRow.TextSize = 13
		allRow.Text = "  ◯  " .. (dict.AllLabel or "All")
		allRow.Parent = box

		local allCorner = Instance.new("UICorner")
		allCorner.CornerRadius = UDim.new(0, 7)
		allCorner.Parent = allRow

		local allGlassStroke = Instance.new("UIStroke")
		allGlassStroke.Transparency = 0.65
		allGlassStroke.Thickness = 1
		allGlassStroke.Parent = allRow

		local listScroll = Instance.new("ScrollingFrame")
		listScroll.Size = UDim2.new(1, -18, 1, -126)
		listScroll.Position = UDim2.fromOffset(9, 82)
		listScroll.BackgroundTransparency = 1
		listScroll.ScrollBarThickness = 3
		listScroll.CanvasSize = UDim2.fromOffset(0, 0)
		listScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
		listScroll.Parent = box

		local listLayout = Instance.new("UIListLayout")
		listLayout.Padding = UDim.new(0, 3)
		listLayout.Parent = listScroll

		local tpBtn = Instance.new("TextButton")
		tpBtn.Size = UDim2.new(1, -18, 0, 32)
		tpBtn.Position = UDim2.new(0, 9, 1, -40)
		tpBtn.BackgroundTransparency = 0.1
		tpBtn.BorderSizePixel = 0
		tpBtn.Font = Enum.Font.GothamBold
		tpBtn.TextSize = 13
		tpBtn.Text = dict.TeleportMarked or "Teleport Selected"
		tpBtn.Parent = box

		local tpCorner = Instance.new("UICorner")
		tpCorner.CornerRadius = UDim.new(0, 8)
		tpCorner.Parent = tpBtn

		local tpStroke = Instance.new("UIStroke")
		tpStroke.Transparency = 0.45
		tpStroke.Thickness = 1.1
		tpStroke.Parent = tpBtn

		local function syncPaletteAndTexts()
			local curDict = getDict(Window, WindUI)
			searchInput.PlaceholderText = curDict.SearchPlaceholder or "Search..."
			tpBtn.Text = curDict.TeleportMarked or "Teleport Selected"

			local acc = getGuiAccentColor(Window, WindUI)
			local darkPanel = Color3.new(acc.R * 0.28, acc.G * 0.28, acc.B * 0.28)
			local darkInput = Color3.new(acc.R * 0.18, acc.G * 0.18, acc.B * 0.18)
			local brightText = Color3.fromRGB(248, 242, 245)
			local placeholderText = Color3.new(
				math.clamp(acc.R * 0.8 + 0.35, 0, 1),
				math.clamp(acc.G * 0.8 + 0.35, 0, 1),
				math.clamp(acc.B * 0.8 + 0.35, 0, 1)
			)

			box.BackgroundColor3 = darkPanel
			boxStroke.Color = acc
			searchInput.BackgroundColor3 = darkInput
			searchInput.TextColor3 = brightText
			searchInput.PlaceholderColor3 = placeholderText
			searchStroke.Color = acc
			allRow.BackgroundColor3 = Color3.new(acc.R * 0.45, acc.G * 0.45, acc.B * 0.45)
			allRow.TextColor3 = brightText
			allGlassStroke.Color = acc
			tpBtn.BackgroundColor3 = Color3.new(acc.R * 0.65, acc.G * 0.65, acc.B * 0.65)
			tpBtn.TextColor3 = brightText
			tpStroke.Color = acc

			for _, child in ipairs(listScroll:GetChildren()) do
				if child:IsA("TextButton") then
					child.TextColor3 = brightText
					local st = child:FindFirstChildOfClass("UIStroke")
					if st then
						st.Color = acc
					end
				end
			end
		end

		local function applyRowGlassStyle(btn, stroke, isSelected)
			local acc = getGuiAccentColor(Window, WindUI)
			btn.BackgroundColor3 = isSelected
				and Color3.new(math.clamp(acc.R * 0.72, 0, 1), math.clamp(acc.G * 0.72, 0, 1), math.clamp(acc.B * 0.72, 0, 1))
				or Color3.new(acc.R * 0.28, acc.G * 0.28, acc.B * 0.28)
			btn.BackgroundTransparency = isSelected and 0.35 or 0.85
			btn.Font = isSelected and Enum.Font.GothamMedium or Enum.Font.Gotham
			btn.TextColor3 = Color3.fromRGB(248, 242, 245)
			stroke.Color = acc
			stroke.Transparency = isSelected and 0.25 or 0.75
			stroke.Thickness = isSelected and 1.3 or 1
		end

		local function getMarkedList()
			local out = {}
			for _, n in ipairs(groupDef.Items) do
				if markedSet[n] then
					table.insert(out, n)
				end
			end
			return out
		end

		local function rebuildRows()
			for _, child in ipairs(listScroll:GetChildren()) do
				if child:IsA("TextButton") then
					child:Destroy()
				end
			end

			local curDict = getDict(Window, WindUI)
			local allTxt = curDict.AllLabel or "All"
			local q = type(getQuery) == "function" and getQuery() or ""
			local filtered = filterGroupItemsByPrefix(groupDef.Items, q)
			local allChecked = #filtered > 0
			for _, itemName in ipairs(filtered) do
				if not markedSet[itemName] then
					allChecked = false
					break
				end
			end
			allRow.Text = (allChecked and "  ◉  " or "  ◯  ") .. allTxt
			applyRowGlassStyle(allRow, allGlassStroke, allChecked)

			for _, itemName in ipairs(filtered) do
				local isSel = markedSet[itemName] == true
				local itemBtn = Instance.new("TextButton")
				itemBtn.Size = UDim2.new(1, 0, 0, 30)
				itemBtn.BorderSizePixel = 0
				itemBtn.TextXAlignment = Enum.TextXAlignment.Left
				itemBtn.TextSize = 13
				itemBtn.Text = (isSel and "  ✓  " or "     ") .. itemName
				itemBtn.Parent = listScroll

				local itemCorner = Instance.new("UICorner")
				itemCorner.CornerRadius = UDim.new(0, 7)
				itemCorner.Parent = itemBtn

				local itemGlassStroke = Instance.new("UIStroke")
				itemGlassStroke.Parent = itemBtn

				applyRowGlassStyle(itemBtn, itemGlassStroke, isSel)

				itemBtn.MouseButton1Click:Connect(function()
					markedSet[itemName] = not markedSet[itemName]
					rebuildRows()
				end)
			end
			syncPaletteAndTexts()
		end

		allRow.MouseButton1Click:Connect(function()
			local q = type(getQuery) == "function" and getQuery() or ""
			local filtered = filterGroupItemsByPrefix(groupDef.Items, q)
			local allMarked = #filtered > 0
			for _, n in ipairs(filtered) do
				if not markedSet[n] then
					allMarked = false
					break
				end
			end
			for _, n in ipairs(filtered) do
				markedSet[n] = not allMarked
			end
			rebuildRows()
		end)

		local function onSearchTextChanged()
			if type(setQuery) == "function" then
				setQuery(searchInput.Text)
			end
			rebuildRows()
		end

		searchInput:GetPropertyChangedSignal("Text"):Connect(onSearchTextChanged)
		searchInput.Changed:Connect(function(prop)
			if prop == "Text" then
				onSearchTextChanged()
			end
		end)

		tpBtn.MouseButton1Click:Connect(function()
			if not alive then return end
			local marked = getMarkedList()
			local reqDead = groupDef.RequireDeadCultist == true
			closeSecondList()
			if #marked > 0 then
				runTeleport(marked, reqDead)
			end
		end)

		outsideClickConn = UserInputService.InputBegan:Connect(function(input, gameProcessed)
			if not alive or not listGui then return end
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				local pos = input.Position
				local vec2 = Vector2.new(pos.X, pos.Y)
				local insideBox = isPointInsideGui(box, vec2)
				local insideAnchor = anchorBtn and isPointInsideGui(anchorBtn, vec2)
				if not insideBox and not insideAnchor then
					closeSecondList()
				end
			end
		end)

		rebuildRows()
		syncPaletteAndTexts()
	end

	local startDict, startLang = getDict(Window, WindUI)
	activeLangCode = startLang

	local Tab = resolveTab(Window, startDict.TabTitle)
	if not Tab then return nil end
	uiRefs.Tab = Tab

	local SecSettings = safeUiCall(Tab.Section, Tab, { Title = startDict.SettingsSection, Icon = "sliders", Opened = true }) or Tab
	uiRefs.SecSettings = SecSettings

	local DestinationDropdown = safeUiCall(SecSettings.Dropdown, SecSettings, {
		Title = startDict.Destination,
		Icon = "map-pin",
		Values = DESTINATIONS,
		Value = selectedDestination,
		Callback = function(val)
			if not alive then return end
			if type(val) == "table" then val = val[1] end
			if type(val) == "string" and val ~= "" then
				selectedDestination = val
			end
		end,
	})
	uiRefs.DestinationDropdown = DestinationDropdown

	local SpeedDropdown = safeUiCall(SecSettings.Dropdown, SecSettings, {
		Title = startDict.Speed,
		Icon = "gauge",
		Values = getSpeedValuesForLang(startLang),
		Value = getSpeedLabel(selectedSpeedKey, startLang),
		Callback = function(val)
			if not alive then return end
			if type(val) == "table" then val = val[1] end
			if type(val) == "string" and val ~= "" then
				selectedSpeedKey = resolveSpeedKey(val)
			end
		end,
	})
	uiRefs.SpeedDropdown = SpeedDropdown

	local RemoveLimitButton
	local function getRemoveLimitLabel()
		local curDict = getDict(Window, WindUI)
		return (curDict.RemoveLimitPrefix or TRANSLATIONS.en.RemoveLimitPrefix) .. (removeLimitEnabled and "ON" or "OFF")
	end

	RemoveLimitButton = safeUiCall(SecSettings.Button, SecSettings, {
		Title = getRemoveLimitLabel(),
		Icon = "unlock",
		Callback = function()
			if not alive then return end
			removeLimitEnabled = not removeLimitEnabled
			applyLanguageToUi()
		end,
	})
	uiRefs.RemoveLimitButton = RemoveLimitButton

	uiRefs.BringLimitControl = addSliderSafe(SecSettings, {
		Title = startDict.BringLimit,
		Icon = "hash",
		Min = 1,
		Max = 1250,
		Default = bringLimit,
		Value = bringLimit,
		Callback = function(val)
			if not alive then return end
			local num = type(val) == "table" and tonumber(val[1]) or tonumber(val)
			if num then
				bringLimit = math.clamp(math.floor(num), 1, 1250)
			end
		end,
	})

	uiRefs.BringHeightControl = addSliderSafe(SecSettings, {
		Title = startDict.BringHeight,
		Icon = "arrow-up",
		Min = 1,
		Max = 70,
		Default = heightSliderY,
		Value = heightSliderY,
		Callback = function(val)
			if not alive then return end
			local num = type(val) == "table" and tonumber(val[1]) or tonumber(val)
			if num then
				heightSliderY = math.clamp(math.floor(num), 1, 70)
			end
		end,
	})

	for _, groupDef in ipairs(ITEM_GROUPS) do
		local gTitle = startDict["Group_" .. groupDef.Id] or groupDef.Title
		local gBtnTitle = startDict["ListBtn_" .. groupDef.Id] or groupDef.ButtonTitle or groupDef.Title

		local SecGroup = safeUiCall(Tab.Section, Tab, {
			Title = gTitle,
			Icon = groupDef.Icon or "package",
			Opened = false,
		}) or Tab

		local markedSet = {}
		local currentQuery = ""

		local ListBtn = safeUiCall(SecGroup.Button, SecGroup, {
			Title = gBtnTitle,
			Icon = "list",
			Callback = function()
				if not alive then return end
				local curD = getDict(Window, WindUI)
				local currentBtnTitle = curD["ListBtn_" .. groupDef.Id] or gBtnTitle
				local anchor = findButtonInstanceByTitle(currentBtnTitle) or findButtonInstanceByTitle(gBtnTitle)
				openSecondList(
					groupDef,
					markedSet,
					function() return currentQuery end,
					function(newQ) currentQuery = tostring(newQ or "") end,
					anchor
				)
			end,
		})

		local TpBtn = safeUiCall(SecGroup.Button, SecGroup, {
			Title = startDict.TeleportItems,
			Icon = "sparkles",
			Callback = function()
				if not alive then return end
				closeSecondList()
				local marked = {}
				for _, n in ipairs(groupDef.Items) do
					if markedSet[n] then
						table.insert(marked, n)
					end
				end
				local reqDead = groupDef.RequireDeadCultist == true
				if #marked > 0 then
					runTeleport(marked, reqDead)
				end
			end,
		})

		table.insert(uiRefs.Groups, {
			Id = groupDef.Id,
			DefaultTitle = groupDef.Title,
			DefaultButtonTitle = groupDef.ButtonTitle or groupDef.Title,
			Section = SecGroup,
			ListButton = ListBtn,
			TeleportButton = TpBtn,
		})
	end

	applyLanguageToUi()

	local elapsedSync = 0
	syncConn = RunService.RenderStepped:Connect(function(dt)
		if not alive then return end
		elapsedSync += dt
		if elapsedSync >= 0.12 then
			elapsedSync = 0
			local _, detectedCode = getDict(Window, WindUI)
			if detectedCode ~= activeLangCode then
				applyLanguageToUi()
			end
			if listGui and listGui.Parent then
				local acc = getGuiAccentColor(Window, WindUI)
				local darkPanel = Color3.new(acc.R * 0.28, acc.G * 0.28, acc.B * 0.28)
				local box = listGui:FindFirstChildOfClass("Frame")
				if box then
					box.BackgroundColor3 = darkPanel
					local st = box:FindFirstChildOfClass("UIStroke")
					if st then st.Color = acc end
				end
			end
		end
	end)

	local featureApi = {
		Groups = ITEM_GROUPS,
		SetLanguage = function(lang)
			if normalizeLangCode(lang) then
				EV.Language = lang
				applyLanguageToUi()
			end
		end,
		SetDestination = function(dest)
			if table.find(DESTINATIONS, dest) then
				selectedDestination = dest
				pcall(function()
					if DestinationDropdown and typeof(DestinationDropdown.Select) == "function" then
						DestinationDropdown:Select(dest)
					end
				end)
			end
		end,
		SetSpeed = function(spd)
			local key = resolveSpeedKey(spd)
			selectedSpeedKey = key
			local _, langCode = getDict(Window, WindUI)
			pcall(function()
				if SpeedDropdown and typeof(SpeedDropdown.Select) == "function" then
					SpeedDropdown:Select(getSpeedLabel(key, langCode))
				end
			end)
		end,
		TeleportItems = runTeleport,
		StopTeleport = triggerStopTeleport,
		Unload = cleanup,
	}

	EV.ActiveFeatures.ItemTeleport = featureApi
	return featureApi
end

return {
	Init = Init,
	Build = Init,
}
