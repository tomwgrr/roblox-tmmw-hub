-- ========================================
-- SETTINGS PAGE (Pure UI Customization)
-- ========================================

local SettingsPage = {}

function SettingsPage.create(scrollFrame)
	local env = getgenv and getgenv() or _G
	local modules = env and env.TMMW and env.TMMW.Modules
	local Components = modules and modules.Components
	local Theme = modules and modules.Theme

	if not Components then
		warn("[SettingsPage] Components module not loaded")
		return
	end

	-- Automatic layout + canvas sizing
	scrollFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scrollFrame.CanvasSize = UDim2.new(0, 0, 0, 0)

	local padding = Instance.new("UIPadding")
	padding.PaddingTop = UDim.new(0, 10)
	padding.PaddingBottom = UDim.new(0, 16)
	padding.PaddingLeft = UDim.new(0, 10)
	padding.PaddingRight = UDim.new(0, 10)
	padding.Parent = scrollFrame

	local layout = Instance.new("UIListLayout")
	layout.Parent = scrollFrame
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, 8)

	local order = 0
	local function nextOrder(inst)
		order = order + 1
		if inst and inst:IsA("GuiObject") then
			inst.LayoutOrder = order
		end
	end

	-- ===== APPEARANCE =====
	local sec1 = Components.createSectionTitle(scrollFrame, nil, "Appearance")
	nextOrder(sec1.Parent)
	nextOrder(Components.createSeparator(scrollFrame, nil))

	if Theme then
		local themeDropdown = Components.createDropdown(
			scrollFrame,
			nil,
			"Theme Preset",
			Theme.getPresetNames(),
			Theme.CurrentName,
			function(selectedPreset)
				Theme.setPreset(selectedPreset)
				Components.notify("Theme Updated", "Switched to " .. selectedPreset, "success", 2.5)
			end
		)
		nextOrder(themeDropdown.container)
	end

	local scaleSlider = Components.createSlider(scrollFrame, nil, "UI Scale", 0.75, 1.25, 1.0, function(val)
		local ctrl = env and env.TMMW and env.TMMW.UIController
		if ctrl and ctrl.setScale then
			ctrl.setScale(val)
		end
	end)
	nextOrder(scaleSlider.container)

	local opacitySlider = Components.createSlider(scrollFrame, nil, "Window Opacity", 0.5, 1.0, 1.0, function(val)
		local ctrl = env and env.TMMW and env.TMMW.UIController
		if ctrl and ctrl.setOpacity then
			ctrl.setOpacity(val)
		end
	end)
	nextOrder(opacitySlider.container)

	-- ===== CONTROLS =====
	local sec2 = Components.createSectionTitle(scrollFrame, nil, "Controls & Layout")
	nextOrder(sec2.Parent)
	nextOrder(Components.createSeparator(scrollFrame, nil))

	local defaultKey = Enum.KeyCode.RightShift
	local ctrlInit = env and env.TMMW and env.TMMW.UIController
	if ctrlInit and ctrlInit.getToggleKey then
		defaultKey = ctrlInit.getToggleKey()
	end

	local keybind = Components.createKeybind(scrollFrame, nil, "Toggle Menu Key", defaultKey, function(newKey)
		local ctrl = env and env.TMMW and env.TMMW.UIController
		if ctrl and ctrl.setToggleKey then
			ctrl.setToggleKey(newKey)
		end
		Components.notify("Keybind Updated", "Menu toggle key set to [" .. newKey.Name .. "]", "info", 2.5)
	end)
	nextOrder(keybind.container)

	local resetBtn = Components.createButton(scrollFrame, nil, "Reset Window Position", "CENTER", function()
		local ctrl = env and env.TMMW and env.TMMW.UIController
		if ctrl and ctrl.resetPosition then
			ctrl.resetPosition()
		end
		Components.notify("Position Reset", "Window centered on screen.", "info", 2)
	end)
	nextOrder(resetBtn.container)

	local toastBtn = Components.createButton(scrollFrame, nil, "Preview Toast Notification", "TEST", function()
		Components.notify("TMMW Hub", "Notifications are working smoothly!", "success", 3)
	end)
	nextOrder(toastBtn.container)
end

return SettingsPage
