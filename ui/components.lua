-- ========================================
-- COMPONENTS MODULE (Reusable UI Elements)
-- Theme-aware + Touch Support + Toasts + Dropdown + Keybind
-- ========================================

local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")

local Components = {}

local QUICK_TWEEN = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local SMOOTH_TWEEN = TweenInfo.new(0.26, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

local FALLBACK_THEME = {
	WindowBg = Color3.fromRGB(24, 24, 30),
	HeaderBg = Color3.fromRGB(18, 18, 24),
	SidebarBg = Color3.fromRGB(20, 20, 26),
	CardBg = Color3.fromRGB(32, 32, 40),
	CardHover = Color3.fromRGB(40, 40, 50),
	InputBg = Color3.fromRGB(24, 24, 32),
	Stroke = Color3.fromRGB(54, 54, 68),
	Divider = Color3.fromRGB(44, 44, 56),
	Accent = Color3.fromRGB(138, 43, 226),
	AccentHover = Color3.fromRGB(165, 78, 248),
	AccentDark = Color3.fromRGB(96, 26, 166),
	AccentSoft = Color3.fromRGB(44, 34, 60),
	AccentText = Color3.fromRGB(200, 140, 255),
	TextPrimary = Color3.fromRGB(244, 244, 250),
	TextSecondary = Color3.fromRGB(165, 165, 184),
	ToggleOff = Color3.fromRGB(55, 55, 68),
	TrackBg = Color3.fromRGB(46, 46, 58),
	Success = Color3.fromRGB(46, 204, 113),
	Warning = Color3.fromRGB(245, 166, 35),
	Danger = Color3.fromRGB(215, 58, 74),
}

local function getThemeModule()
	local env = getgenv and getgenv() or _G
	if env and env.TMMW and env.TMMW.Modules and env.TMMW.Modules.Theme then
		return env.TMMW.Modules.Theme
	end
	return nil
end

local function colors()
	local tm = getThemeModule()
	return (tm and tm.Current) or FALLBACK_THEME
end

local function bindTheme(instance, prop, key)
	local tm = getThemeModule()
	if tm and tm.bind then
		tm.bind(instance, prop, key)
	else
		instance[prop] = FALLBACK_THEME[key]
	end
end

local function addCorner(parent, radius)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius)
	corner.Parent = parent
	return corner
end

local function addStroke(parent, colorKey, thickness, transparency)
	local stroke = Instance.new("UIStroke")
	bindTheme(stroke, "Color", colorKey or "Stroke")
	stroke.Thickness = thickness or 1
	stroke.Transparency = transparency or 0.35
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = parent
	return stroke
end

local function attachCardHover(container, stroke)
	container.MouseEnter:Connect(function()
		TweenService:Create(container, QUICK_TWEEN, { BackgroundColor3 = colors().CardHover }):Play()
		if stroke then
			TweenService:Create(stroke, QUICK_TWEEN, { Transparency = 0.08 }):Play()
		end
	end)

	container.MouseLeave:Connect(function()
		TweenService:Create(container, QUICK_TWEEN, { BackgroundColor3 = colors().CardBg }):Play()
		if stroke then
			TweenService:Create(stroke, QUICK_TWEEN, { Transparency = 0.35 }):Play()
		end
	end)
end

local function positionCard(container, yPos, height)
	if yPos ~= nil then
		container.Size = UDim2.new(1, -20, 0, height)
		container.Position = UDim2.new(0, 10, 0, yPos)
	else
		container.Size = UDim2.new(1, 0, 0, height)
	end
end

-- ========================================
-- TOGGLE SWITCH (Modern Pill Switch)
-- ========================================

function Components.createToggle(parent, yPos, labelText, callback, defaultState)
	local container = Instance.new("Frame")
	container.Parent = parent
	positionCard(container, yPos, 42)
	bindTheme(container, "BackgroundColor3", "CardBg")
	container.BorderSizePixel = 0
	container:SetAttribute("SearchText", string.lower(labelText or ""))

	addCorner(container, 8)
	local stroke = addStroke(container)
	attachCardHover(container, stroke)

	local label = Instance.new("TextLabel")
	label.Parent = container
	label.Size = UDim2.new(1, -84, 1, 0)
	label.Position = UDim2.new(0, 14, 0, 0)
	label.BackgroundTransparency = 1
	label.Text = labelText
	bindTheme(label, "TextColor3", "TextPrimary")
	label.Font = Enum.Font.GothamMedium
	label.TextSize = 13
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.TextTruncate = Enum.TextTruncate.AtEnd

	local isEnabled = defaultState == true

	local toggle = Instance.new("TextButton")
	toggle.Parent = container
	toggle.Size = UDim2.new(0, 46, 0, 24)
	toggle.Position = UDim2.new(1, -58, 0.5, -12)
	toggle.BackgroundColor3 = isEnabled and colors().Accent or colors().ToggleOff
	toggle.BorderSizePixel = 0
	toggle.Text = ""
	toggle.AutoButtonColor = false

	local toggleCorner = Instance.new("UICorner")
	toggleCorner.CornerRadius = UDim.new(1, 0)
	toggleCorner.Parent = toggle

	local knob = Instance.new("Frame")
	knob.Parent = toggle
	knob.Size = UDim2.new(0, 18, 0, 18)
	knob.Position = isEnabled and UDim2.new(1, -21, 0.5, -9) or UDim2.new(0, 3, 0.5, -9)
	knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	knob.BorderSizePixel = 0

	local knobCorner = Instance.new("UICorner")
	knobCorner.CornerRadius = UDim.new(1, 0)
	knobCorner.Parent = knob

	local function updateVisual()
		local c = colors()
		TweenService:Create(toggle, QUICK_TWEEN, {
			BackgroundColor3 = isEnabled and c.Accent or c.ToggleOff,
		}):Play()
		TweenService:Create(knob, QUICK_TWEEN, {
			Position = isEnabled and UDim2.new(1, -21, 0.5, -9) or UDim2.new(0, 3, 0.5, -9),
		}):Play()
	end

	local tm = getThemeModule()
	if tm then
		tm.onChange(function()
			if toggle and toggle.Parent then
				updateVisual()
			end
		end)
	end

	toggle.MouseButton1Click:Connect(function()
		isEnabled = not isEnabled
		updateVisual()
		if callback then
			callback(isEnabled)
		end
	end)

	return {
		container = container,
		toggle = toggle,
		label = label,
		setState = function(state)
			isEnabled = state == true
			updateVisual()
		end,
	}
end

-- ========================================
-- SLIDER (Mouse + Touch + Decimal Support)
-- ========================================

function Components.createSlider(parent, yPos, labelText, minValue, maxValue, defaultValue, callback)
	local container = Instance.new("Frame")
	container.Parent = parent
	positionCard(container, yPos, 62)
	bindTheme(container, "BackgroundColor3", "CardBg")
	container.BorderSizePixel = 0
	container:SetAttribute("SearchText", string.lower(labelText or ""))

	addCorner(container, 8)
	local stroke = addStroke(container)
	attachCardHover(container, stroke)

	local range = maxValue - minValue
	if range == 0 then range = 1 end

	local useDecimals = (math.floor(minValue) ~= minValue)
		or (math.floor(maxValue) ~= maxValue)
		or (math.floor(defaultValue) ~= defaultValue)
		or (math.abs(range) <= 2)

	local function formatValue(val)
		if useDecimals then
			return string.format("%.2f", val)
		end
		return tostring(val)
	end

	local clampedDefault = math.clamp(defaultValue, minValue, maxValue)
	local initialRatio = math.clamp((clampedDefault - minValue) / range, 0, 1)

	local label = Instance.new("TextLabel")
	label.Parent = container
	label.Size = UDim2.new(0.65, -14, 0, 22)
	label.Position = UDim2.new(0, 14, 0, 8)
	label.BackgroundTransparency = 1
	label.Text = labelText
	bindTheme(label, "TextColor3", "TextPrimary")
	label.Font = Enum.Font.GothamMedium
	label.TextSize = 13
	label.TextXAlignment = Enum.TextXAlignment.Left

	local valueBadge = Instance.new("Frame")
	valueBadge.Parent = container
	valueBadge.Size = UDim2.new(0, 56, 0, 20)
	valueBadge.Position = UDim2.new(1, -70, 0, 9)
	bindTheme(valueBadge, "BackgroundColor3", "AccentSoft")
	valueBadge.BorderSizePixel = 0
	addCorner(valueBadge, 5)

	local valueLabel = Instance.new("TextLabel")
	valueLabel.Parent = valueBadge
	valueLabel.Size = UDim2.new(1, 0, 1, 0)
	valueLabel.BackgroundTransparency = 1
	valueLabel.Text = formatValue(clampedDefault)
	bindTheme(valueLabel, "TextColor3", "AccentText")
	valueLabel.Font = Enum.Font.GothamBold
	valueLabel.TextSize = 12

	local sliderBar = Instance.new("TextButton")
	sliderBar.Parent = container
	sliderBar.Size = UDim2.new(1, -28, 0, 6)
	sliderBar.Position = UDim2.new(0, 14, 0, 42)
	bindTheme(sliderBar, "BackgroundColor3", "TrackBg")
	sliderBar.BorderSizePixel = 0
	sliderBar.Text = ""
	sliderBar.AutoButtonColor = false

	local sliderBarCorner = Instance.new("UICorner")
	sliderBarCorner.CornerRadius = UDim.new(1, 0)
	sliderBarCorner.Parent = sliderBar

	local sliderFill = Instance.new("Frame")
	sliderFill.Parent = sliderBar
	sliderFill.Size = UDim2.new(initialRatio, 0, 1, 0)
	sliderFill.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	sliderFill.BorderSizePixel = 0

	local sliderFillCorner = Instance.new("UICorner")
	sliderFillCorner.CornerRadius = UDim.new(1, 0)
	sliderFillCorner.Parent = sliderFill

	local fillGradient = Instance.new("UIGradient")
	fillGradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, colors().AccentDark),
		ColorSequenceKeypoint.new(1, colors().AccentHover),
	})
	fillGradient.Parent = sliderFill

	local tm = getThemeModule()
	if tm then
		tm.onChange(function(preset)
			if fillGradient and fillGradient.Parent then
				fillGradient.Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, preset.AccentDark),
					ColorSequenceKeypoint.new(1, preset.AccentHover),
				})
			end
		end)
	end

	local sliderButton = Instance.new("TextButton")
	sliderButton.Parent = sliderBar
	sliderButton.Size = UDim2.new(0, 14, 0, 14)
	sliderButton.Position = UDim2.new(initialRatio, -7, 0.5, -7)
	sliderButton.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	sliderButton.BorderSizePixel = 0
	sliderButton.Text = ""
	sliderButton.AutoButtonColor = false

	local buttonCorner = Instance.new("UICorner")
	buttonCorner.CornerRadius = UDim.new(1, 0)
	buttonCorner.Parent = sliderButton
	addStroke(sliderButton, "Accent", 2, 0.1)

	local dragging = false

	local function updateFromX(inputX)
		local sliderPos = sliderBar.AbsolutePosition.X
		local sliderSize = sliderBar.AbsoluteSize.X
		if sliderSize <= 0 then return end

		local relativePos = math.clamp((inputX - sliderPos) / sliderSize, 0, 1)
		local rawValue = minValue + range * relativePos
		local value = useDecimals and (math.floor(rawValue * 100 + 0.5) / 100) or math.floor(rawValue + 0.5)

		sliderFill.Size = UDim2.new(relativePos, 0, 1, 0)
		sliderButton.Position = UDim2.new(relativePos, -7, 0.5, -7)
		valueLabel.Text = formatValue(value)

		if callback then
			callback(value)
		end
	end

	local function startDrag(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			updateFromX(input.Position.X)
		end
	end

	sliderButton.InputBegan:Connect(startDrag)
	sliderBar.InputBegan:Connect(startDrag)

	local endedConn = UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)

	local changedConn = UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			updateFromX(input.Position.X)
		end
	end)

	container.Destroying:Connect(function()
		if endedConn then endedConn:Disconnect() end
		if changedConn then changedConn:Disconnect() end
	end)

	return { container = container, sliderBar = sliderBar, valueLabel = valueLabel }
end

-- ========================================
-- BUTTON
-- ========================================

function Components.createButton(parent, yPos, labelText, buttonText, callback)
	local container = Instance.new("Frame")
	container.Parent = parent
	positionCard(container, yPos, 42)
	bindTheme(container, "BackgroundColor3", "CardBg")
	container.BorderSizePixel = 0
	container:SetAttribute("SearchText", string.lower(labelText or ""))

	addCorner(container, 8)
	local stroke = addStroke(container)
	attachCardHover(container, stroke)

	local label = Instance.new("TextLabel")
	label.Parent = container
	label.Size = UDim2.new(1, -112, 1, 0)
	label.Position = UDim2.new(0, 14, 0, 0)
	label.BackgroundTransparency = 1
	label.Text = labelText
	bindTheme(label, "TextColor3", "TextPrimary")
	label.Font = Enum.Font.GothamMedium
	label.TextSize = 13
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.TextTruncate = Enum.TextTruncate.AtEnd

	local button = Instance.new("TextButton")
	button.Parent = container
	button.Size = UDim2.new(0, 88, 0, 26)
	button.Position = UDim2.new(1, -100, 0.5, -13)
	bindTheme(button, "BackgroundColor3", "Accent")
	button.BorderSizePixel = 0
	button.Text = buttonText
	bindTheme(button, "TextColor3", "TextPrimary")
	button.Font = Enum.Font.GothamBold
	button.TextSize = 11
	button.AutoButtonColor = false

	addCorner(button, 6)

	button.MouseButton1Click:Connect(function()
		-- Quick press pulse
		TweenService:Create(button, TweenInfo.new(0.08), { BackgroundColor3 = colors().AccentDark }):Play()
		task.delay(0.1, function()
			if button and button.Parent then
				TweenService:Create(button, QUICK_TWEEN, { BackgroundColor3 = colors().Accent }):Play()
			end
		end)
		if callback then
			callback(button)
		end
	end)

	button.MouseEnter:Connect(function()
		TweenService:Create(button, QUICK_TWEEN, { BackgroundColor3 = colors().AccentHover }):Play()
	end)

	button.MouseLeave:Connect(function()
		TweenService:Create(button, QUICK_TWEEN, { BackgroundColor3 = colors().Accent }):Play()
	end)

	return { container = container, button = button, label = label }
end

-- ========================================
-- DROPDOWN (Expandable Option Selector)
-- ========================================

function Components.createDropdown(parent, yPos, labelText, options, defaultOption, callback)
	local container = Instance.new("Frame")
	container.Parent = parent
	positionCard(container, yPos, 42)
	bindTheme(container, "BackgroundColor3", "CardBg")
	container.BorderSizePixel = 0
	container.ClipsDescendants = true
	container:SetAttribute("SearchText", string.lower(labelText or ""))

	addCorner(container, 8)
	local stroke = addStroke(container)
	attachCardHover(container, stroke)

	local selected = defaultOption or (options and options[1]) or ""
	local isOpen = false

	local headerBtn = Instance.new("TextButton")
	headerBtn.Parent = container
	headerBtn.Size = UDim2.new(1, 0, 0, 42)
	headerBtn.BackgroundTransparency = 1
	headerBtn.Text = ""
	headerBtn.AutoButtonColor = false

	local label = Instance.new("TextLabel")
	label.Parent = headerBtn
	label.Size = UDim2.new(0.5, -14, 1, 0)
	label.Position = UDim2.new(0, 14, 0, 0)
	label.BackgroundTransparency = 1
	label.Text = labelText
	bindTheme(label, "TextColor3", "TextPrimary")
	label.Font = Enum.Font.GothamMedium
	label.TextSize = 13
	label.TextXAlignment = Enum.TextXAlignment.Left

	local selectedBadge = Instance.new("Frame")
	selectedBadge.Parent = headerBtn
	selectedBadge.Size = UDim2.new(0, 140, 0, 24)
	selectedBadge.Position = UDim2.new(1, -152, 0.5, -12)
	bindTheme(selectedBadge, "BackgroundColor3", "AccentSoft")
	selectedBadge.BorderSizePixel = 0
	addCorner(selectedBadge, 6)

	local selectedLabel = Instance.new("TextLabel")
	selectedLabel.Parent = selectedBadge
	selectedLabel.Size = UDim2.new(1, -24, 1, 0)
	selectedLabel.Position = UDim2.new(0, 8, 0, 0)
	selectedLabel.BackgroundTransparency = 1
	selectedLabel.Text = tostring(selected)
	bindTheme(selectedLabel, "TextColor3", "AccentText")
	selectedLabel.Font = Enum.Font.GothamBold
	selectedLabel.TextSize = 11
	selectedLabel.TextXAlignment = Enum.TextXAlignment.Left
	selectedLabel.TextTruncate = Enum.TextTruncate.AtEnd

	local arrow = Instance.new("TextLabel")
	arrow.Parent = selectedBadge
	arrow.Size = UDim2.new(0, 16, 1, 0)
	arrow.Position = UDim2.new(1, -18, 0, 0)
	arrow.BackgroundTransparency = 1
	arrow.Text = "v"
	bindTheme(arrow, "TextColor3", "AccentText")
	arrow.Font = Enum.Font.GothamBold
	arrow.TextSize = 11

	local listFrame = Instance.new("Frame")
	listFrame.Parent = container
	listFrame.Size = UDim2.new(1, -20, 0, (#options * 30) + 6)
	listFrame.Position = UDim2.new(0, 10, 0, 44)
	listFrame.BackgroundTransparency = 1

	local listLayout = Instance.new("UIListLayout")
	listLayout.Parent = listFrame
	listLayout.SortOrder = Enum.SortOrder.LayoutOrder
	listLayout.Padding = UDim.new(0, 4)

	local function setOpen(open)
		isOpen = open
		local targetHeight = open and (48 + (#options * 30) + 6) or 42
		local widthUDim = (yPos ~= nil) and UDim.new(1, -20) or UDim.new(1, 0)
		TweenService:Create(container, SMOOTH_TWEEN, {
			Size = UDim2.new(widthUDim.Scale, widthUDim.Offset, 0, targetHeight),
		}):Play()
		arrow.Text = open and "^" or "v"
	end

	for i, opt in ipairs(options or {}) do
		local optBtn = Instance.new("TextButton")
		optBtn.Parent = listFrame
		optBtn.LayoutOrder = i
		optBtn.Size = UDim2.new(1, 0, 0, 26)
		bindTheme(optBtn, "BackgroundColor3", "InputBg")
		optBtn.BorderSizePixel = 0
		optBtn.Text = tostring(opt)
		bindTheme(optBtn, "TextColor3", "TextPrimary")
		optBtn.Font = Enum.Font.Gotham
		optBtn.TextSize = 12
		optBtn.AutoButtonColor = false
		addCorner(optBtn, 5)

		optBtn.MouseEnter:Connect(function()
			TweenService:Create(optBtn, QUICK_TWEEN, { BackgroundColor3 = colors().Accent }):Play()
		end)

		optBtn.MouseLeave:Connect(function()
			TweenService:Create(optBtn, QUICK_TWEEN, { BackgroundColor3 = colors().InputBg }):Play()
		end)

		optBtn.MouseButton1Click:Connect(function()
			selected = opt
			selectedLabel.Text = tostring(opt)
			setOpen(false)
			if callback then
				callback(opt)
			end
		end)
	end

	headerBtn.MouseButton1Click:Connect(function()
		setOpen(not isOpen)
	end)

	return { container = container, selectedLabel = selectedLabel }
end

-- ========================================
-- KEYBIND PICKER
-- ========================================

function Components.createKeybind(parent, yPos, labelText, defaultKey, callback)
	local container = Instance.new("Frame")
	container.Parent = parent
	positionCard(container, yPos, 42)
	bindTheme(container, "BackgroundColor3", "CardBg")
	container.BorderSizePixel = 0
	container:SetAttribute("SearchText", string.lower(labelText or ""))

	addCorner(container, 8)
	local stroke = addStroke(container)
	attachCardHover(container, stroke)

	local currentKey = defaultKey or Enum.KeyCode.RightShift
	local listening = false

	local label = Instance.new("TextLabel")
	label.Parent = container
	label.Size = UDim2.new(1, -130, 1, 0)
	label.Position = UDim2.new(0, 14, 0, 0)
	label.BackgroundTransparency = 1
	label.Text = labelText
	bindTheme(label, "TextColor3", "TextPrimary")
	label.Font = Enum.Font.GothamMedium
	label.TextSize = 13
	label.TextXAlignment = Enum.TextXAlignment.Left

	local keyButton = Instance.new("TextButton")
	keyButton.Parent = container
	keyButton.Size = UDim2.new(0, 104, 0, 26)
	keyButton.Position = UDim2.new(1, -116, 0.5, -13)
	bindTheme(keyButton, "BackgroundColor3", "AccentSoft")
	keyButton.BorderSizePixel = 0
	keyButton.Text = currentKey.Name
	bindTheme(keyButton, "TextColor3", "AccentText")
	keyButton.Font = Enum.Font.GothamBold
	keyButton.TextSize = 11
	keyButton.AutoButtonColor = false
	addCorner(keyButton, 6)
	addStroke(keyButton, "Accent", 1, 0.4)

	keyButton.MouseButton1Click:Connect(function()
		listening = true
		keyButton.Text = "Press a key..."
	end)

	local inputConn = UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if not listening then return end
		if input.UserInputType == Enum.UserInputType.Keyboard then
			if input.KeyCode == Enum.KeyCode.Escape then
				listening = false
				keyButton.Text = currentKey.Name
				return
			end
			listening = false
			currentKey = input.KeyCode
			keyButton.Text = currentKey.Name
			if callback then
				callback(currentKey)
			end
		end
	end)

	container.Destroying:Connect(function()
		if inputConn then inputConn:Disconnect() end
	end)

	return { container = container, keyButton = keyButton }
end

-- ========================================
-- SECTION TITLE & SEPARATOR
-- ========================================

function Components.createSectionTitle(parent, yPos, titleText)
	local wrapper = Instance.new("Frame")
	wrapper.Parent = parent
	positionCard(wrapper, yPos, 28)
	wrapper.BackgroundTransparency = 1
	wrapper:SetAttribute("IsSection", true)

	local accentBar = Instance.new("Frame")
	accentBar.Parent = wrapper
	accentBar.Size = UDim2.new(0, 3, 0, 16)
	accentBar.Position = UDim2.new(0, 0, 0.5, -8)
	bindTheme(accentBar, "BackgroundColor3", "Accent")
	accentBar.BorderSizePixel = 0
	addCorner(accentBar, 2)

	local title = Instance.new("TextLabel")
	title.Parent = wrapper
	title.Size = UDim2.new(1, -12, 1, 0)
	title.Position = UDim2.new(0, 10, 0, 0)
	title.BackgroundTransparency = 1
	title.Text = string.upper(titleText)
	bindTheme(title, "TextColor3", "TextPrimary")
	title.Font = Enum.Font.GothamBold
	title.TextSize = 13
	title.TextXAlignment = Enum.TextXAlignment.Left

	return title
end

function Components.createSeparator(parent, yPos)
	local separator = Instance.new("Frame")
	separator.Parent = parent
	positionCard(separator, yPos, 1)
	separator.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	separator.BorderSizePixel = 0
	separator:SetAttribute("IsSection", true)

	local gradient = Instance.new("UIGradient")
	gradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, colors().Accent),
		ColorSequenceKeypoint.new(0.6, colors().Stroke),
		ColorSequenceKeypoint.new(1, colors().CardBg),
	})
	gradient.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.1),
		NumberSequenceKeypoint.new(0.7, 0.5),
		NumberSequenceKeypoint.new(1, 1),
	})
	gradient.Parent = separator

	local tm = getThemeModule()
	if tm then
		tm.onChange(function(preset)
			if gradient and gradient.Parent then
				gradient.Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, preset.Accent),
					ColorSequenceKeypoint.new(0.6, preset.Stroke),
					ColorSequenceKeypoint.new(1, preset.CardBg),
				})
			end
		end)
	end

	return separator
end

-- ========================================
-- TOAST NOTIFICATION SYSTEM
-- ========================================

local function getToastContainer()
	local localPlayer = Players.LocalPlayer
	if not localPlayer then return nil end
	local playerGui = localPlayer:FindFirstChild("PlayerGui")
	if not playerGui then return nil end

	local toastGui = playerGui:FindFirstChild("TMMWHubToasts")
	if not toastGui then
		toastGui = Instance.new("ScreenGui")
		toastGui.Name = "TMMWHubToasts"
		toastGui.ResetOnSpawn = false
		toastGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		toastGui.DisplayOrder = 100
		toastGui.Parent = playerGui

		local holder = Instance.new("Frame")
		holder.Name = "Holder"
		holder.Parent = toastGui
		holder.Size = UDim2.new(0, 290, 1, -30)
		holder.Position = UDim2.new(1, -306, 0, 15)
		holder.BackgroundTransparency = 1

		local layout = Instance.new("UIListLayout")
		layout.Parent = holder
		layout.VerticalAlignment = Enum.VerticalAlignment.Bottom
		layout.HorizontalAlignment = Enum.HorizontalAlignment.Right
		layout.SortOrder = Enum.SortOrder.LayoutOrder
		layout.Padding = UDim.new(0, 8)
	end

	return toastGui:FindFirstChild("Holder")
end

function Components.notify(titleText, messageText, kind, duration)
	local holder = getToastContainer()
	if not holder then return end

	local c = colors()
	local accentColor = c.Accent
	if kind == "success" then
		accentColor = c.Success
	elseif kind == "warning" then
		accentColor = c.Warning
	elseif kind == "error" then
		accentColor = c.Danger
	end

	local lifeTime = duration or 3.2

	local wrapper = Instance.new("Frame")
	wrapper.Parent = holder
	wrapper.Size = UDim2.new(1, 0, 0, 66)
	wrapper.BackgroundTransparency = 1
	wrapper.ClipsDescendants = true

	local toast = Instance.new("Frame")
	toast.Parent = wrapper
	toast.Size = UDim2.new(1, 0, 1, 0)
	toast.Position = UDim2.new(1, 20, 0, 0)
	toast.BackgroundColor3 = c.HeaderBg
	toast.BorderSizePixel = 0
	addCorner(toast, 8)

	local stroke = Instance.new("UIStroke")
	stroke.Color = accentColor
	stroke.Thickness = 1
	stroke.Transparency = 0.35
	stroke.Parent = toast

	local sideBar = Instance.new("Frame")
	sideBar.Parent = toast
	sideBar.Size = UDim2.new(0, 4, 1, -14)
	sideBar.Position = UDim2.new(0, 6, 0, 7)
	sideBar.BackgroundColor3 = accentColor
	sideBar.BorderSizePixel = 0
	addCorner(sideBar, 2)

	local title = Instance.new("TextLabel")
	title.Parent = toast
	title.Size = UDim2.new(1, -26, 0, 20)
	title.Position = UDim2.new(0, 18, 0, 8)
	title.BackgroundTransparency = 1
	title.Text = tostring(titleText or "Notification")
	title.TextColor3 = c.TextPrimary
	title.Font = Enum.Font.GothamBold
	title.TextSize = 13
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.TextTruncate = Enum.TextTruncate.AtEnd

	local msg = Instance.new("TextLabel")
	msg.Parent = toast
	msg.Size = UDim2.new(1, -26, 0, 28)
	msg.Position = UDim2.new(0, 18, 0, 28)
	msg.BackgroundTransparency = 1
	msg.Text = tostring(messageText or "")
	msg.TextColor3 = c.TextSecondary
	msg.Font = Enum.Font.Gotham
	msg.TextSize = 12
	msg.TextWrapped = true
	msg.TextXAlignment = Enum.TextXAlignment.Left
	msg.TextYAlignment = Enum.TextYAlignment.Top

	local progress = Instance.new("Frame")
	progress.Parent = toast
	progress.Size = UDim2.new(1, 0, 0, 2)
	progress.Position = UDim2.new(0, 0, 1, -2)
	progress.BackgroundColor3 = accentColor
	progress.BorderSizePixel = 0

	-- Slide in
	TweenService:Create(toast, SMOOTH_TWEEN, { Position = UDim2.new(0, 0, 0, 0) }):Play()
	-- Progress countdown
	TweenService:Create(progress, TweenInfo.new(lifeTime, Enum.EasingStyle.Linear), { Size = UDim2.new(0, 0, 0, 2) }):Play()

	task.delay(lifeTime, function()
		if not toast or not toast.Parent then return end
		local out = TweenService:Create(toast, QUICK_TWEEN, { Position = UDim2.new(1, 20, 0, 0) })
		out:Play()
		out.Completed:Wait()
		if wrapper and wrapper.Parent then
			wrapper:Destroy()
		end
	end)
end

return Components
