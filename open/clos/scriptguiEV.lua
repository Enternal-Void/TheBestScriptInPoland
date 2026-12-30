local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local HttpService = game:GetService("HttpService")

local LocalPlayer = Players.LocalPlayer or Players.PlayerAdded:Wait()

local STATE_FOLDER = "EnternalVoid_WindUI"
local STATE_FILE = STATE_FOLDER .. "/scanner_state.json"
local STARTUP_GRACE_SECONDS = 0.8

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

Env.EV_HiddenScanner = Env.EV_HiddenScanner or {
	SessionId = 0,
	IsOpen = false,
	IsClosed = true,
	CanRelaunch = true,
	LastEvent = "idle",
	OpenedAt = 0,
	WatchToken = 0,
	CloseCallbacks = {},
	StateCallbacks = {},
}
local ScanState = Env.EV_HiddenScanner

local function EnsureFolder()
	if typeof(isfolder) == "function" and typeof(makefolder) == "function" then
		pcall(function()
			if not isfolder(STATE_FOLDER) then
				makefolder(STATE_FOLDER)
			end
		end)
	end
end

local function SaveStateData(eventName, extra)
	ScanState.LastEvent = tostring(eventName or "updated")

	local data = {
		SessionId = ScanState.SessionId,
		IsOpen = ScanState.IsOpen == true,
		IsClosed = ScanState.IsClosed == true,
		CanRelaunch = true,
		LastEvent = ScanState.LastEvent,
		UpdatedAt = os.time(),
	}

	if type(extra) == "table" then
		for k, v in pairs(extra) do
			if type(v) ~= "function" and type(v) ~= "userdata" then
				data[k] = v
			end
		end
	end

	Env.EV_ScannerData = data
	_G.EV_ScannerData = data
	EV.ScannerData = data
	EV.IsOpen = data.IsOpen
	EV.IsClosed = data.IsClosed
	EV.CanRelaunch = true

	EnsureFolder()
	if typeof(writefile) == "function" then
		pcall(function()
			local encoded = HttpService:JSONEncode(data)
			if type(encoded) == "string" then
				writefile(STATE_FILE, encoded)
			end
		end)
	end

	for _, cb in ipairs(ScanState.StateCallbacks) do
		pcall(cb, data)
	end

	return data
end

local function IsInStartupGrace()
	return ScanState.OpenedAt > 0 and (os.clock() - ScanState.OpenedAt) < STARTUP_GRACE_SECONDS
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

function Scanner.IsOpen()
	if ScanState.IsOpen == true and ScanState.IsClosed ~= true then
		return true
	end
	if Env.EV_Window ~= nil or _G.EV_Window ~= nil or EV.Window ~= nil then
		return true
	end
	return false
end

function Scanner.MarkOpened(sessionId)
	ScanState.WatchToken += 1
	ScanState.SessionId = tonumber(sessionId) or (ScanState.SessionId + 1)
	ScanState.IsOpen = true
	ScanState.IsClosed = false
	ScanState.CanRelaunch = true
	ScanState.OpenedAt = os.clock()

	return SaveStateData("script_opened", {
		SessionId = ScanState.SessionId,
		IsOpen = true,
		IsClosed = false,
		CanRelaunch = true,
	})
end

function Scanner.MarkClosedOrUnloaded(reason)
	ScanState.WatchToken += 1
	ScanState.IsOpen = false
	ScanState.IsClosed = true
	ScanState.CanRelaunch = true
	ScanState.OpenedAt = 0

	local snap = SaveStateData(reason or "closed_or_unloaded", {
		IsOpen = false,
		IsClosed = true,
		CanRelaunch = true,
		Reason = tostring(reason or "closed_or_unloaded"),
	})

	for _, cb in ipairs(ScanState.CloseCallbacks) do
		pcall(cb, snap)
	end

	return snap
end

function Scanner.OnClosed(cb)
	if type(cb) == "function" then
		table.insert(ScanState.CloseCallbacks, cb)
	end
end

function Scanner.OnStateChanged(cb)
	if type(cb) == "function" then
		table.insert(ScanState.StateCallbacks, cb)
	end
end

function Scanner.WatchWindow(windowObj, sessionId, onUserClose)
	local myToken = ScanState.WatchToken
	local mySession = sessionId or ScanState.SessionId
	local fired = false
	local conns = {}

	local function handleClose(reason)
		if fired then return end
		if ScanState.WatchToken ~= myToken then return end
		if ScanState.SessionId ~= mySession then return end
		-- Ignoruj przypadkowe zdarzenia w trakcie budowania okna na starcie
		if IsInStartupGrace() then return end

		fired = true
		for _, c in ipairs(conns) do
			pcall(function() c:Disconnect() end)
		end
		table.clear(conns)

		Scanner.MarkClosedOrUnloaded(reason or "closed_x")
		if type(onUserClose) == "function" then
			pcall(onUserClose, reason or "closed_x")
		end
	end

	if type(windowObj) == "table" then
		pcall(function()
			if typeof(windowObj.OnDestroy) == "RBXScriptSignal" then
				table.insert(conns, windowObj.OnDestroy:Connect(function()
					handleClose("window_destroyed")
				end))
			end
		end)
		pcall(function()
			if typeof(windowObj.OnClose) == "RBXScriptSignal" then
				table.insert(conns, windowObj.OnClose:Connect(function()
					handleClose("window_closed_x")
				end))
			end
		end)
		pcall(function()
			if type(windowObj.Close) == "function" then
				local oldClose = windowObj.Close
				windowObj.Close = function(self, ...)
					local res = oldClose(self, ...)
					task.delay(0.1, function()
						handleClose("window_close_method")
					end)
					return res
				end
			end
		end)
	end

	task.delay(STARTUP_GRACE_SECONDS, function()
		if ScanState.WatchToken ~= myToken or ScanState.SessionId ~= mySession then return end

		local pg = LocalPlayer and LocalPlayer:FindFirstChildOfClass("PlayerGui")
		for _, root in ipairs({ CoreGui, pg }) do
			if root then
				local gui = root:FindFirstChild("WindUI")
				if gui and gui:IsA("ScreenGui") then
					table.insert(conns, gui.Destroying:Connect(function()
						handleClose("windui_gui_destroyed")
					end))

					for _, desc in ipairs(gui:GetDescendants()) do
						if IsXButton(desc) then
							table.insert(conns, desc.MouseButton1Click:Connect(function()
								task.delay(0.15, function()
									handleClose("x_button_clicked")
								end)
							end))
						end
					end

					table.insert(conns, gui.DescendantAdded:Connect(function(desc)
						if ScanState.WatchToken ~= myToken or ScanState.SessionId ~= mySession then return end
						if IsXButton(desc) then
							table.insert(conns, desc.MouseButton1Click:Connect(function()
								task.delay(0.15, function()
									handleClose("x_button_clicked")
								end)
							end))
						end
					end))
				end
			end
		end
	end)
end

-- Kompatybilność, gdyby loader wywołał Init / Start / Hook
Scanner.Init = function(_, _, _)
	return Scanner
end
Scanner.Start = function(winObj, _, sigApi)
	local sid = type(sigApi) == "table" and sigApi.SessionId or ScanState.SessionId
	Scanner.MarkOpened(sid)
	Scanner.WatchWindow(winObj, sid)
	return Scanner
end

return Scanner
