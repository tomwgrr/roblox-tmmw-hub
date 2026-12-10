-- ========================================
-- TMMW HUB - MAIN HTTP ENTRY POINT
-- ========================================

-- Services
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- ========================================
-- CONFIG GITHUB
-- ========================================

local BASE_URL = "https://raw.githubusercontent.com/tomwgrr/roblox-tmmw-hub/main/"

-- ========================================
-- CLEANUP PREVIOUS INSTANCE (RE-EXECUTION)
-- ========================================

if getgenv().TMMW and type(getgenv().TMMW.cleanup) == "function" then
	pcall(getgenv().TMMW.cleanup)
end

-- ========================================
-- GLOBAL ENV
-- ========================================

local TMMW = {
	Modules = {},
	Services = {
		TweenService = TweenService,
		UserInputService = UserInputService,
		Players = Players,
	},
	Connections = {},
}

function TMMW.cleanup()
	-- Disconnect tracked global connections
	for i = #TMMW.Connections, 1, -1 do
		local conn = TMMW.Connections[i]
		if conn and typeof(conn) == "RBXScriptConnection" then
			pcall(function() conn:Disconnect() end)
		end
		TMMW.Connections[i] = nil
	end

	-- Cleanup every loaded module that exposes a cleanup() function
	for _, mod in pairs(TMMW.Modules) do
		if type(mod) == "table" and type(mod.cleanup) == "function" then
			pcall(mod.cleanup)
		end
	end

	-- Destroy GUIs if still present
	pcall(function()
		local loadingGui = playerGui:FindFirstChild("TMMWHubLoading")
		if loadingGui then loadingGui:Destroy() end

		local mainGui = playerGui:FindFirstChild("TMMWHubUI")
		if mainGui then mainGui:Destroy() end

		local toastGui = playerGui:FindFirstChild("TMMWHubToasts")
		if toastGui then toastGui:Destroy() end
	end)
end

getgenv().TMMW = TMMW
local Modules = TMMW.Modules

-- ========================================
-- SAFE GUI CLEANUP
-- ========================================

pcall(function()
	local loadingGui = playerGui:FindFirstChild("TMMWHubLoading")
	if loadingGui then loadingGui:Destroy() end

	local mainGui = playerGui:FindFirstChild("TMMWHubUI")
	if mainGui then mainGui:Destroy() end
end)

task.wait(0.1)

-- ========================================
-- MODULE LOADER
-- ========================================

local function loadModule(path, name)
	local success, result = pcall(function()
		local src = game:HttpGet(BASE_URL .. path)
		local fn, compileErr = loadstring(src)
		if not fn then
			error("Syntax error: " .. tostring(compileErr))
		end
		local module = fn()
		Modules[name] = module
		return module
	end)

	if not success then
		warn("[TMMW] Failed to load:", path)
		warn(result)
		return nil
	end

	return result
end

-- ========================================
-- LOAD TECH MODULES
-- ========================================

local GameDetection     = loadModule("tech/GameDetection.lua", "GameDetection")
local ESPSystem         = loadModule("tech/ESPSystem.lua", "ESPSystem")
local GunGrabber        = loadModule("tech/GunGrabber.lua", "GunGrabber")
local CoinFarmer        = loadModule("tech/CoinFarmer.lua", "CoinFarmer")
local UniversalFeatures = loadModule("tech/UniversalFeatures.lua", "UniversalFeatures")

-- ========================================
-- LOAD UI MODULES
-- ========================================

local Theme          = loadModule("ui/theme.lua", "Theme")
local LoadingScreen  = loadModule("ui/loading.lua", "LoadingScreen")
local Header         = loadModule("ui/header.lua", "Header")
local Sidebar        = loadModule("ui/sidebar.lua", "Sidebar")
local Components     = loadModule("ui/components.lua", "Components")
local ContentManager = loadModule("ui/content.lua", "ContentManager")

-- Pages
local HomePage       = loadModule("ui/pages/home.lua", "HomePage")
local MM2Page        = loadModule("ui/pages/mm2.lua", "MM2Page")
local UniversalPage  = loadModule("ui/pages/universal.lua", "UniversalPage")
local SettingsPage   = loadModule("ui/pages/settings.lua", "SettingsPage")

-- ========================================
-- BASIC VALIDATION
-- ========================================

if not LoadingScreen or not ContentManager then
	warn("[TMMW] Critical modules missing, abort.")
	return
end

-- ========================================
-- LOADING SCREEN
-- ========================================

local finishLoading = LoadingScreen.show(playerGui)

-- ========================================
-- INIT TECH SYSTEMS (ISOLATED & NON-BLOCKING)
-- ========================================

local function safeInit(mod, name)
	if mod and type(mod.initialize) == "function" then
		task.spawn(function()
			local ok, err = pcall(mod.initialize)
			if not ok then
				warn("[TMMW] Failed to initialize " .. name .. ":", err)
			end
		end)
	end
end

safeInit(GameDetection, "GameDetection")
safeInit(ESPSystem, "ESPSystem")
safeInit(GunGrabber, "GunGrabber")
safeInit(CoinFarmer, "CoinFarmer")
safeInit(UniversalFeatures, "UniversalFeatures")

-- ========================================
-- ATTENDRE LA FIN DU LOADING AVANT DE SPAWN LE GUI
-- ========================================

task.spawn(function()
	finishLoading() -- minimum 5s + Main ready

	-- ======= MAIN GUI =======
	local gui = Instance.new("ScreenGui")
	gui.Name = "TMMWHubUI"
	gui.ResetOnSpawn = false
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = playerGui

	local mainFrame = Instance.new("Frame")
	mainFrame.Parent = gui
	mainFrame.Size = UDim2.new(0, 600, 0, 400)
	mainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
	mainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
	mainFrame.BackgroundColor3 = Color3.fromRGB(26, 26, 32)
	mainFrame.BorderSizePixel = 0
	mainFrame.ClipsDescendants = true

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = mainFrame

	-- ========================================
	-- UI SETUP
	-- ========================================

	if Header then
		Header.create(mainFrame, gui)
	end

	if Sidebar and ContentManager then
		local sidebar = Sidebar.create(mainFrame)
		local contentManager = ContentManager.new(mainFrame)

		if HomePage then contentManager:registerPage("Home", HomePage) end
		if MM2Page then contentManager:registerPage("MM2", MM2Page) end
		if UniversalPage then contentManager:registerPage("Universal", UniversalPage) end
		if SettingsPage then contentManager:registerPage("Settings", SettingsPage) end

		Sidebar.setupNavigation(sidebar, contentManager)
	end

	if Components and Components.notify then
		Components.notify("TMMW Hub", "Interface ready! Press RightShift to toggle.", "success", 3.5)
	end

	print("[TMMW] Hub chargé avec succès")
	if GameDetection then
		print("[TMMW] Mode détecté:", GameDetection.getCurrentGameMode())
	end
end)
