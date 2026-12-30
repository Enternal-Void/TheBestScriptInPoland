local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local HttpService = game:GetService("HttpService")

local LocalPlayer = Players.LocalPlayer or Players.PlayerAdded:Wait()

local STATE_FOLDER = "EnternalVoid_WindUI"
local STATE_FILE = STATE_FOLDER .. "/scanner_lifecycle.json"
local START_DELAY_SECONDS = 1.0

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

Env.EV_ScannerCore = Env.EV_ScannerCore or {
	SessionId = 0,
	WatchToken = 0,
	ScriptRunning = false,
	LastEvent = "idle",
	ClosedByX = false,
	Unloaded = false,
	CanRelaunch = true,
	LoaderListeners = {},
	StateListeners = {},
}
local Core = Env.EV_ScannerCore

local function EnsureFolder()
	if typeof(isfolder) == "function" and typeof(makefolder) == "function" then
		pcall(function()
			if not isfolder(STATE_FOLDER) then
				makefolder(STATE_FOLDER)
			end
		end)
	end
end

local function SaveSnapshot(eventName, extra)
	Core.LastEvent = tostring(eventName or "updated")

	local snap = {
		SessionId = Core.SessionId,
		ScriptRunning = Core.ScriptRunning == true,
		ClosedByX = Core.ClosedByX == true,
		Unloaded = Core.Unloaded == true,
		CanRelaunch = true,
		LastEvent = Core.LastEvent,
		UpdatedAt = os.time(),
	}

	if type(extra) == "table" then
		for k, v in pairs(extra) do
			if type(v) ~= "function" and type(v) ~= "userdata" then
				snap[k] = v
			end
		end
	end

	Env.EV_ScannerSnapshot = snap
	_G.EV_ScannerSnapshot = snap
	EV.ScannerSnapshot = snap
	EV.ScriptRunning = snap.ScriptRunning
	EV.ClosedByX = snap.ClosedByX
	EV.Unloaded = snap.Unloaded
	EV.CanRelaunch = true

	EnsureFolder()
	if typeof(writefile) == "function" then
		pcall(function()
			local encoded = HttpService:JSONEncode(snap)
			if type(encoded) == "string" then
				writefile(STATE_FILE, encoded)
			end
		end)
	end

	for _, cb in ipairs(Core.StateListeners) do
		pcall(cb, snap)
	end

	return snap
end

local function NotifyLoader(eventType, reason)
	local payload = SaveSnapshot(eventType, {
		EventType = tostring(eventType),
		Reason = tostring(reason or eventType),
		AllowRelaunch = true,
	})

	for _, cb in ipairs(Core.LoaderListeners) do
		pcall(cb, payload)
	end

	return payload
end

local function HasActiveWindowInstance()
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

local function IsXButton(inst)
	if not inst or not (inst:IsA("TextButton") or inst:IsA("ImageButton")) then
		return false
	end
	local lname = tostring(inst.Name or ""):lower()
	if lname == "close" or lname:find("close") or lname:find("exit") then
		return true
	end
	if inst:IsA("TextButton") then
		local txt = tostring(inst.Text or ""):lower():gsub("%s+", "")
		if txt == "x" or txt == "×" or txt == "✕" then
			return true
		end
	end
	return false
end

local Scanner = {}

function Scanner.OnLoaderSignal(cb)
	if type(cb) == "function" then
		table.insert(Core.LoaderListeners, cb)
	end
end

function Scanner.OnStateChanged(cb)
	if type(cb) == "function" then
		table.insert(Core.StateListeners, cb)
	end
end

function Scanner.IsScriptOpen()
	return Core.ScriptRunning == true and HasActiveWindowInstance()
end

function Scanner.PrepareRelaunchIfRunning()
	-- Skaner wie, że skrypt jest uruchomiony -> wysyła sygnał do loadera o usunięciu starego GUI i starcie nowego
	if Core.ScriptRunning == true or HasActiveWindowInstance() then
		Core.ScriptRunning = false
		Core.CanRelaunch = true
		return NotifyLoader("replace_running_gui", "script_was_running_relaunch_requested")
	end

	Core.ScriptRunning = false
	Core.CanRelaunch = true
	return SaveSnapshot("relaunch_ready", {
		EventType = "relaunch_ready",
		AllowRelaunch = true,
	})
end

function Scanner.MarkXClicked(reason)
	if not Core.ScriptRunning and Core.ClosedByX then
		return
	end
	Core.WatchToken += 1
	Core.ScriptRunning = false
	Core.ClosedByX = true
	Core.Unloaded = false
	Core.CanRelaunch = true
	return NotifyLoader("x_clicked", reason or "window_x_clicked")
end

function Scanner.MarkUnloaded(reason)
	if not Core.ScriptRunning and Core.Unloaded then
		return
	end
	Core.WatchToken += 1
	Core.ScriptRunning = false
	Core.Unloaded = true
	Core.CanRelaunch = true
	return NotifyLoader("unloaded", reason or "script_unloaded")
end

function Scanner.ArmAfterOneSecond(windowObj, sessionId, callbacks)
	callbacks = type(callbacks) == "table" and callbacks or {}
	Core.WatchToken += 1
	local myToken = Core.WatchToken
	local mySession = tonumber(sessionId) or (Core.SessionId + 1)

	Core.SessionId = mySession
	Core.ScriptRunning = true
	Core.ClosedByX = false
	Core.Unloaded = false
	Core.CanRelaunch = true

	-- Dopiero po 1 sekundzie skaner zaczyna działać i sprawdzać stan skryptu
	task.delay(START_DELAY_SECONDS, function()
		if Core.WatchToken ~= myToken or Core.SessionId ~= mySession then
			return
		end
		if not Core.ScriptRunning then
			return
		end

		local isOpenNow = HasActiveWindowInstance()
		SaveSnapshot(isOpenNow and "scanner_active_open" or "scanner_active_closed", {
			IsOpenCheckedAfter1s = isOpenNow,
		})

		-- Jeśli skrypt jest otwarty: wszystko jest w porządku, podpinamy obserwację X oraz rozładowania
		if not isOpenNow then
			return
		end

		local finished = false
		local conns = {}

		local function triggerExit(kind, reason)
			if finished then return end
			if Core.WatchToken ~= myToken or Core.SessionId ~= mySession then return end
			finished = true

			for _, c in ipairs(conns) do
				pcall(function() c:Disconnect() end)
			end
			table.clear(conns)

			local snap
			if kind == "unload" then
				snap = Scanner.MarkUnloaded(reason)
				if type(callbacks.OnUnloaded) == "function" then
					pcall(callbacks.OnUnloaded, snap)
				end
			else
				snap = Scanner.MarkXClicked(reason)
				if type(callbacks.OnXClicked) == "function" then
					pcall(callbacks.OnXClicked, snap)
				end
			end
		end

		if type(windowObj) == "table" then
			pcall(function()
				if typeof(windowObj.OnClose) == "RBXScriptSignal" then
					table.insert(conns, windowObj.OnClose:Connect(function()
						triggerExit("x", "window_on_close")
					end))
				end
			end)
			pcall(function()
				if typeof(windowObj.OnDestroy) == "RBXScriptSignal" then
					table.insert(conns, windowObj.OnDestroy:Connect(function()
						triggerExit("unload", "window_on_destroy")
					end))
				end
			end)
		end

		local pg = LocalPlayer and LocalPlayer:FindFirstChildOfClass("PlayerGui")
		for _, root in ipairs({ CoreGui, pg }) do
			if root then
				local gui = root:FindFirstChild("WindUI")
				if gui and gui:IsA("ScreenGui") then
					table.insert(conns, gui.Destroying:Connect(function()
						triggerExit("unload", "windui_screengui_destroyed")
					end))

					for _, desc in ipairs(gui:GetDescendants()) do
						if IsXButton(desc) then
							table.insert(conns, desc.MouseButton1Click:Connect(function()
								task.delay(0.1, function()
									if Core.WatchToken == myToken and Core.SessionId == mySession then
										triggerExit("x", "x_button_clicked")
									end
								end)
							end))
						end
					end

					table.insert(conns, gui.DescendantAdded:Connect(function(desc)
						if Core.WatchToken ~= myToken or Core.SessionId ~= mySession then return end
						if IsXButton(desc) then
							table.insert(conns, desc.MouseButton1Click:Connect(function()
								task.delay(0.1, function()
									if Core.WatchToken == myToken and Core.SessionId == mySession then
										triggerExit("x", "x_button_clicked")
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

-- Kompatybilność z wywołaniami Init / Start
Scanner.Init = function(_, _, _)
	return Scanner
end
Scanner.Start = function(winObj, _, sigApi)
	local sid = type(sigApi) == "table" and sigApi.SessionId or (Core.SessionId + 1)
	Scanner.ArmAfterOneSecond(winObj, sid)
	return Scanner
end

return Scanner
