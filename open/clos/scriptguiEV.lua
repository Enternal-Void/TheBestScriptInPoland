local SETTINGS_RAW_URL = "https://raw.githubusercontent.com/Enternal-Void/TheBestScriptInPoland/refs/heads/Voidend/Settinggs.lua"
local WINDUI_RAW_URL = "https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"

local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local HttpService = game:GetService("HttpService")

local LocalPlayer = Players.LocalPlayer or Players.PlayerAdded:Wait()

local STATE_FOLDER = "EnternalVoid_WindUI"
local STATE_FILE = STATE_FOLDER .. "/lifecycle_state.json"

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

Env.EV_Lifecycle = Env.EV_Lifecycle or {
	SessionId = 0,
	IsOpen = false,
	IsClosedOrUnloaded = true,
	CanRelaunch = true,
	LastAction = "init",
	TabCallbacks = {},
	LoaderCallbacks = {},
	StateCallbacks = {},
	ActiveUnbind = nil,
}
local Life = Env.EV_Lifecycle

local function EnsureFolder()
	if typeof(isfolder) == "function" and typeof(makefolder) == "function" then
		pcall(function()
			if not isfolder(STATE_FOLDER) then
				makefolder(STATE_FOLDER)
			end
		end)
	end
end

local function SaveLifecycleRecord(action, extra)
	Life.LastAction = tostring(action or "updated")

	local record = {
		SessionId = Life.SessionId,
		IsOpen = Life.IsOpen == true,
		IsClosedOrUnloaded = Life.IsClosedOrUnloaded == true,
		CanRelaunch = true,
		LastAction = Life.LastAction,
		UpdatedAt = os.time(),
	}

	if type(extra) == "table" then
		for k, v in pairs(extra) do
			if type(v) ~= "function" and type(v) ~= "userdata" then
				record[k] = v
			end
		end
	end

	Env.EV_LifecycleState = record
	_G.EV_LifecycleState = record
	EV.LifecycleState = record
	EV.IsOpen = record.IsOpen
	EV.IsClosedOrUnloaded = record.IsClosedOrUnloaded
	EV.CanRelaunch = true
	EV._EV_Enabled = record.IsOpen == true

	EnsureFolder()
	if typeof(writefile) == "function" then
		pcall(function()
			local json = HttpService:JSONEncode(record)
			if type(json) == "string" then
				writefile(STATE_FILE, json)
			end
		end)
	end

	for _, cb in ipairs(Life.StateCallbacks) do
		pcall(cb, record)
	end

	return record
end

local function ClearAllLockFlags()
	local keys = {
		"_EV_Starting",
		"_EV_LoadingLock",
		"_EV_LastClick",
		"_EV_Locked",
		"EV_SettingsLoaded",
		"EV_SettingsInitialized",
		"SettingsLoaded",
		"SettingsInitDone",
	}
	for _, key in ipairs(keys) do
		Env[key] = nil
		_G[key] = nil
		EV[key] = nil
	end
end

local function BroadcastStop(reason)
	for _, cb in ipairs(Life.TabCallbacks) do
		pcall(cb, {
			Enabled = false,
			Disabled = true,
			Reason = tostring(reason or "stopped"),
			SessionId = Life.SessionId,
		})
	end
	for _, cb in ipairs(Life.LoaderCallbacks) do
		pcall(cb, {
			Enabled = false,
			Disabled = true,
			Reason = tostring(reason or "stopped"),
			SessionId = Life.SessionId,
		})
	end
end

local function DestroyWindowAndGuis(windowObj)
	pcall(function()
		if type(EV.ActiveUnload) == "function" then
			EV.ActiveUnload()
		end
	end)

	local function destroyOne(w)
		if not w then return end
		pcall(function()
			if typeof(w) == "Instance" and w.Parent then
				w:Destroy()
			elseif type(w) == "table" then
				for _, field in ipairs({ "Gui", "ScreenGui", "Root", "MainFrame", "Frame", "Instance", "Window" }) do
					local member = w[field]
					if typeof(member) == "Instance" and member.Parent then
						local sg = member:FindFirstAncestorOfClass("ScreenGui")
						if sg and sg.Parent then
							sg:Destroy()
						elseif member.Parent then
							member:Destroy()
						end
					end
				end
				if type(w.Destroy) == "function" then
					w:Destroy()
				elseif type(w.Close) == "function" then
					w:Close()
				end
			end
		end)
	end

	destroyOne(windowObj)
	destroyOne(Env.EV_Window)
	destroyOne(_G.EV_Window)
	destroyOne(EV.Window)

	local pg = LocalPlayer and LocalPlayer:FindFirstChildOfClass("PlayerGui")
	for _, root in ipairs({ CoreGui, pg }) do
		if root then
			for _, name in ipairs({ "WindUI", "EnternalVoid_Notifications" }) do
				local gui = root:FindFirstChild(name)
				if gui and gui:IsA("ScreenGui") then
					pcall(function() gui.Enabled = false end)
					pcall(function() gui:Destroy() end)
				end
			end
		end
	end

	Env.EV_Window = nil
	_G.EV_Window = nil
	EV.Window = nil
	EV.Tabs = {}
	EV.TabRegistry = {}
end

local function RecordClosedOrUnloaded(reason, windowObj)
	if type(Life.ActiveUnbind) == "function" then
		pcall(Life.ActiveUnbind)
		Life.ActiveUnbind = nil
	end

	Life.IsOpen = false
	Life.IsClosedOrUnloaded = true
	Life.CanRelaunch = true

	BroadcastStop(reason or "closed_or_unloaded")
	DestroyWindowAndGuis(windowObj)
	ClearAllLockFlags()

	return SaveLifecycleRecord(reason or "closed_or_unloaded", {
		IsOpen = false,
		IsClosedOrUnloaded = true,
		CanRelaunch = true,
		Reason = tostring(reason or "closed_or_unloaded"),
	})
end

local function IsWindowCurrentlyOpen()
	if Life.IsOpen == true and Life.IsClosedOrUnloaded ~= true then
		return true
	end
	if Env.EV_Window ~= nil or _G.EV_Window ~= nil or EV.Window ~= nil then
		return true
	end
	local pg = LocalPlayer and LocalPlayer:FindFirstChildOfClass("PlayerGui")
	for _, root in ipairs({ CoreGui, pg }) do
		if root then
			local gui = root:FindFirstChild("WindUI")
			if gui and gui:IsA("ScreenGui") and gui.Parent and gui.Enabled ~= false then
				return true
			end
		end
	end
	return false
end

local function IsXOrUnloadControl(inst)
	if not inst or not (inst:IsA("TextButton") or inst:IsA("ImageButton")) then
		return false
	end
	local lname = tostring(inst.Name or ""):lower()
	if lname == "close" or lname:find("close") or lname:find("exit") or lname:find("unload") then
		return true
	end
	if inst:IsA("TextButton") then
		local txt = tostring(inst.Text or ""):lower():gsub("%s+", "")
		if txt == "x" or txt == "×" or txt == "✕" or txt:find("rozlad") or txt:find("unload") then
			return true
		end
	end
	return false
end

local function BindWindowCloseAndUnload(windowObj, sessionId)
	local done = false
	local watcherConns = {}

	local function unbindAll()
		for _, c in ipairs(watcherConns) do
			pcall(function() c:Disconnect() end)
		end
		table.clear(watcherConns)
	end

	Life.ActiveUnbind = unbindAll

	local function onClosedOrUnloaded(reason)
		if done then return end
		if Life.SessionId ~= sessionId then return end
		done = true
		RecordClosedOrUnloaded(reason or "closed_x_or_unload", windowObj)
	end

	if type(windowObj) == "table" then
		pcall(function()
			if typeof(windowObj.OnDestroy) == "RBXScriptSignal" then
				table.insert(watcherConns, windowObj.OnDestroy:Connect(function()
					onClosedOrUnloaded("window_destroyed")
				end))
			end
		end)
		pcall(function()
			if typeof(windowObj.OnClose) == "RBXScriptSignal" then
				table.insert(watcherConns, windowObj.OnClose:Connect(function()
					onClosedOrUnloaded("window_closed_x")
				end))
			end
		end)
		pcall(function()
			if type(windowObj.Close) == "function" then
				local origClose = windowObj.Close
				windowObj.Close = function(self, ...)
					local res = origClose(self, ...)
					onClosedOrUnloaded("closed_x")
					return res
				end
			end
		end)
		pcall(function()
			if type(windowObj.Destroy) == "function" then
				local origDestroy = windowObj.Destroy
				windowObj.Destroy = function(self, ...)
					local res = origDestroy(self, ...)
					onClosedOrUnloaded("unloaded_or_destroyed")
					return res
				end
			end
		end)
	end

	task.spawn(function()
		local pg = LocalPlayer and LocalPlayer:FindFirstChildOfClass("PlayerGui")
		for _, root in ipairs({ CoreGui, pg }) do
			if root then
				local gui = root:FindFirstChild("WindUI")
				if gui and gui:IsA("ScreenGui") then
					gui.Destroying:Once(function()
						onClosedOrUnloaded("screengui_destroyed_x_or_unload")
					end)

					for _, desc in ipairs(gui:GetDescendants()) do
						if IsXOrUnloadControl(desc) then
							table.insert(watcherConns, desc.MouseButton1Click:Connect(function()
								task.delay(0.15, function()
									if Life.SessionId == sessionId then
										onClosedOrUnloaded("clicked_x_or_unload")
									end
								end)
							end))
						end
					end

					table.insert(watcherConns, gui.DescendantAdded:Connect(function(desc)
						if Life.SessionId ~= sessionId then return end
						if IsXOrUnloadControl(desc) then
							table.insert(watcherConns, desc.MouseButton1Click:Connect(function()
								task.delay(0.15, function()
									if Life.SessionId == sessionId then
										onClosedOrUnloaded("clicked_x_or_unload")
									end
								end)
							end))
						end
					end))
				end
			end
		end
	end)
end

local function FetchModule(url, cacheBust)
	local target = url
	if cacheBust then
		local sep = target:find("?", 1, true) and "&" or "?"
		target = target .. sep .. "cb=" .. tostring(math.floor(os.clock() * 1000)) .. "_" .. tostring(math.random(1000, 9999))
	end

	local okHttp, src = pcall(function()
		return game:HttpGet(target)
	end)
	if not okHttp or type(src) ~= "string" or src == "" then
		return nil
	end

	local fn = loadstring(src)
	if type(fn) ~= "function" then
		return nil
	end

	local okRun, mod = pcall(fn)
	if not okRun then
		return nil
	end

	return mod
end

local function StartOrRestartScript()
	-- Jeśli okno jest już otwarte: zamknij stare okno, wyślij sygnał wyłączenia i uruchom od nowa
	if IsWindowCurrentlyOpen() then
		RecordClosedOrUnloaded("closed_open_window_for_relaunch")
	else
		-- Jeśli było zamknięte lub rozładowane: upewnij się, że stan i flagi pozwalają na ponowny start
		if type(Life.ActiveUnbind) == "function" then
			pcall(Life.ActiveUnbind)
			Life.ActiveUnbind = nil
		end
		BroadcastStop("relaunching_after_close_or_unload")
		DestroyWindowAndGuis()
		ClearAllLockFlags()
		SaveLifecycleRecord("relaunching_after_close_or_unload", {
			IsOpen = false,
			IsClosedOrUnloaded = true,
			CanRelaunch = true,
		})
	end

	table.clear(Life.TabCallbacks)
	table.clear(Life.LoaderCallbacks)

	Life.SessionId += 1
	local currentSession = Life.SessionId
	Life.IsOpen = true
	Life.IsClosedOrUnloaded = false
	Life.CanRelaunch = true

	SaveLifecycleRecord("opened", {
		SessionId = currentSession,
		IsOpen = true,
		IsClosedOrUnloaded = false,
		CanRelaunch = true,
		Reason = "opened",
	})

	local SignalAPI = {
		SessionId = currentSession,
		IsOpen = function()
			return Life.IsOpen == true and Life.IsClosedOrUnloaded ~= true
		end,
		IsEnabled = function()
			return Life.IsOpen == true and Life.IsClosedOrUnloaded ~= true
		end,
		OnScriptDisabled = function(cb)
			if type(cb) == "function" then
				table.insert(Life.TabCallbacks, cb)
			end
		end,
		OnTabDisabled = function(cb)
			if type(cb) == "function" then
				table.insert(Life.TabCallbacks, cb)
			end
		end,
		OnLoaderDisabled = function(cb)
			if type(cb) == "function" then
				table.insert(Life.LoaderCallbacks, cb)
			end
		end,
		OnStateChanged = function(cb)
			if type(cb) == "function" then
				table.insert(Life.StateCallbacks, cb)
			end
		end,
		NotifyDisabled = function(reason)
			RecordClosedOrUnloaded(reason or "unloaded_button")
		end,
		SaveState = function(extra)
			return SaveLifecycleRecord(Life.LastAction, extra)
		end,
	}

	Env.EV_SignalAPI = SignalAPI
	EV.SignalAPI = SignalAPI
	EV.OnScriptDisabled = SignalAPI.OnScriptDisabled
	EV.NotifyDisabled = SignalAPI.NotifyDisabled

	local WindUI = Env.WindUI
	if type(WindUI) ~= "table" or typeof(WindUI.CreateWindow) ~= "function" then
		WindUI = FetchModule(WINDUI_RAW_URL, false)
		if type(WindUI) == "table" and typeof(WindUI.CreateWindow) == "function" then
			Env.WindUI = WindUI
		end
	end

	if type(WindUI) ~= "table" or typeof(WindUI.CreateWindow) ~= "function" then
		RecordClosedOrUnloaded("windui_unavailable")
		return
	end

	local okWin, Window = pcall(function()
		return WindUI:CreateWindow({
			Title = "Enternal-Void",
			Icon = "sparkles",
			Author = "Enternal-Void",
			Folder = "EnternalVoid_WindUI",
		})
	end)

	if not okWin or type(Window) ~= "table" then
		RecordClosedOrUnloaded("window_create_failed")
		return
	end

	Env.EV_Window = Window
	_G.EV_Window = Window
	EV.Window = Window

	BindWindowCloseAndUnload(Window, currentSession)

	local mod = FetchModule(SETTINGS_RAW_URL, true)
	if type(mod) == "table" then
		if type(mod.Init) == "function" then
			pcall(mod.Init, Window, WindUI, SignalAPI)
		elseif type(mod.Build) == "function" then
			pcall(mod.Build, Window, WindUI, SignalAPI)
		end
	elseif type(mod) == "function" then
		pcall(mod, Window, WindUI, SignalAPI)
	end
end

StartOrRestartScript()
