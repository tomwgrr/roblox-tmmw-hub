-- ========================================
-- COMPONENTS MODULE (Reusable UI Elements)
-- Modern Dark Neon Theme
-- ========================================

local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local Components = {}

local THEME = {
	CardBg = Color3.fromRGB(32, 32, 38),
	CardHover = Color3.fromRGB(38, 38, 46),
	Stroke = Color3.fromRGB(52, 52, 64),
	Accent = Color3.fromRGB(138, 43, 226),
	AccentHover = Color3.fromRGB(160, 72, 245),
	AccentDark = Color3.fromRGB(98, 28, 168),
	TextPrimary = Color3.fromRGB(242, 242, 248),
	TextSecondary = Color3.fromRGB(165, 165, 180),
	ToggleOffBg = Color3.fromRGB(55, 55, 66),
	ToggleOnBg = Color3.fromRGB(138, 43, 226),
	KnobColor = Color3.fromRGB(255, 255, 255),
	TrackBg = Color3.fromRGB(48, 48, 58),
}

local QUICK_TWEEN = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local function addCorner(parent, radius)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius)
	corner.Parent = parent
	return corner
end

local function addStroke(parent, color, thickness, transparency)
	local stroke = Instance.new("UIStroke")
	stroke.Color = color or THEME.Stroke
	stroke.Thickness = thickness or 1
	stroke.Transparency = transparency or 0.35
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = parent
	return stroke
end

local function attachCardHover(container, stroke)
	container.MouseEnter:Connect(function()
		TweenService:Create(container, QUICK_TWEEN, { BackgroundColor3 = THEME.CardHover }):Play()
		if stroke then
			TweenService:Create(stroke, QUICK_TWEEN, { Transparency = 0.1 }):Play()
		end
	end)

	container.MouseLeave:Connect(function()
		TweenService:Create(container, QUICK_TWEEN, { BackgroundColor3 = THEME.CardBg }):Play()
		if stroke then
			TweenService:Create(stroke, QUICK_TWEEN, { Transparency = 0.35 }):Play()
		end
	end)
end

-- ========================================
-- TOGGLE SWITCH (Modern Pill Switch)
-- ========================================

function Components.createToggle(parent, yPos, labelText, callback, defaultState)
	local container = Instance.new("Frame")
	container.Parent = parent
	container.Size = UDim2.new(1, -20, 0, 42)
	container.Position = UDim2.new(0, 10, 0, yPos)
	container.BackgroundColor3 = THEME.CardBg
	container.BorderSizePixel = 0

	addCorner(container, 8)
	local stroke = addStroke(container)
	attachCardHover(container, stroke)

	local label = Instance.new("TextLabel")
	label.Parent = container
	label.Size = UDim2.new(1, -84, 1, 0)
	label.Position = UDim2.new(0, 14, 0, 0)
	label.BackgroundTransparency = 1
	label.Text = labelText
	label.TextColor3 = THEME.TextPrimary
	label.Font = Enum.Font.GothamMedium
	label.TextSize = 13
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.TextTruncate = Enum.TextTruncate.AtEnd

	local isEnabled = defaultState == true

	local toggle = Instance.new("TextButton")
	toggle.Parent = container
	toggle.Size = UDim2.new(0, 46, 0, 24)
	toggle.Position = UDim2.new(1, -58, 0.5, -12)
	toggle.BackgroundColor3 = isEnabled and THEME.ToggleOnBg or THEME.ToggleOffBg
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
	knob.BackgroundColor3 = THEME.KnobColor
	knob.BorderSizePixel = 0

	local knobCorner = Instance.new("UICorner")
	knobCorner.CornerRadius = UDim.new(1, 0)
	knobCorner.Parent = knob

	local function updateVisual()
		TweenService:Create(toggle, QUICK_TWEEN, {
			BackgroundColor3 = isEnabled and THEME.ToggleOnBg or THEME.ToggleOffBg,
		}):Play()
		TweenService:Create(knob, QUICK_TWEEN, {
			Position = isEnabled and UDim2.new(1, -21, 0.5, -9) or UDim2.new(0, 3, 0.5, -9),
		}):Play()
	end

	toggle.MouseButton1Click:Connect(function()
		isEnabled = not isEnabled
		updateVisual()
		if callback then
			callback(isEnabled)
		end
	end)

	return { container = container, toggle = toggle, label = label }
end

-- ========================================
-- SLIDER (Smooth Track + Decimal Support)
-- ========================================

function Components.createSlider(parent, yPos, labelText, minValue, maxValue, defaultValue, callback)
	local container = Instance.new("Frame")
	container.Parent = parent
	container.Size = UDim2.new(1, -20, 0, 62)
	container.Position = UDim2.new(0, 10, 0, yPos)
	container.BackgroundColor3 = THEME.CardBg
	container.BorderSizePixel = 0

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
	label.TextColor3 = THEME.TextPrimary
	label.Font = Enum.Font.GothamMedium
	label.TextSize = 13
	label.TextXAlignment = Enum.TextXAlignment.Left

	local valueBadge = Instance.new("Frame")
	valueBadge.Parent = container
	valueBadge.Size = UDim2.new(0, 56, 0, 20)
	valueBadge.Position = UDim2.new(1, -70, 0, 9)
	valueBadge.BackgroundColor3 = Color3.fromRGB(44, 34, 58)
	valueBadge.BorderSizePixel = 0
	addCorner(valueBadge, 5)

	local valueLabel = Instance.new("TextLabel")
	valueLabel.Parent = valueBadge
	valueLabel.Size = UDim2.new(1, 0, 1, 0)
	valueLabel.BackgroundTransparency = 1
	valueLabel.Text = formatValue(clampedDefault)
	valueLabel.TextColor3 = Color3.fromRGB(195, 130, 255)
	valueLabel.Font = Enum.Font.GothamBold
	valueLabel.TextSize = 12

	local sliderBar = Instance.new("TextButton")
	sliderBar.Parent = container
	sliderBar.Size = UDim2.new(1, -28, 0, 6)
	sliderBar.Position = UDim2.new(0, 14, 0, 42)
	sliderBar.BackgroundColor3 = THEME.TrackBg
	sliderBar.BorderSizePixel = 0
	sliderBar.Text = ""
	sliderBar.AutoButtonColor = false

	local sliderBarCorner = Instance.new("UICorner")
	sliderBarCorner.CornerRadius = UDim.new(1, 0)
	sliderBarCorner.Parent = sliderBar

	local sliderFill = Instance.new("Frame")
	sliderFill.Parent = sliderBar
	sliderFill.Size = UDim2.new(initialRatio, 0, 1, 0)
	sliderFill.BackgroundColor3 = THEME.Accent
	sliderFill.BorderSizePixel = 0

	local sliderFillCorner = Instance.new("UICorner")
	sliderFillCorner.CornerRadius = UDim.new(1, 0)
	sliderFillCorner.Parent = sliderFill

	local fillGradient = Instance.new("UIGradient")
	fillGradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, THEME.AccentDark),
		ColorSequenceKeypoint.new(1, THEME.AccentHover),
	})
	fillGradient.Parent = sliderFill

	local sliderButton = Instance.new("TextButton")
	sliderButton.Parent = sliderBar
	sliderButton.Size = UDim2.new(0, 14, 0, 14)
	sliderButton.Position = UDim2.new(initialRatio, -7, 0.5, -7)
	sliderButton.BackgroundColor3 = THEME.KnobColor
	sliderButton.BorderSizePixel = 0
	sliderButton.Text = ""
	sliderButton.AutoButtonColor = false

	local buttonCorner = Instance.new("UICorner")
	buttonCorner.CornerRadius = UDim.new(1, 0)
	buttonCorner.Parent = sliderButton
	addStroke(sliderButton, THEME.Accent, 2, 0.1)

	local dragging = false

	local function updateFromInput(mouseX)
		local sliderPos = sliderBar.AbsolutePosition.X
		local sliderSize = sliderBar.AbsoluteSize.X
		if sliderSize <= 0 then return end

		local relativePos = math.clamp((mouseX - sliderPos) / sliderSize, 0, 1)
		local rawValue = minValue + range * relativePos
		local value
		if useDecimals then
			value = math.floor(rawValue * 100 + 0.5) / 100
		else
			value = math.floor(rawValue + 0.5)
		end

		sliderFill.Size = UDim2.new(relativePos, 0, 1, 0)
		sliderButton.Position = UDim2.new(relativePos, -7, 0.5, -7)
		valueLabel.Text = formatValue(value)

		if callback then
			callback(value)
		end
	end

	sliderButton.MouseButton1Down:Connect(function()
		dragging = true
	end)

	sliderBar.MouseButton1Down:Connect(function()
		dragging = true
		updateFromInput(UserInputService:GetMouseLocation().X)
	end)

	local endedConn = UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = false
		end
	end)

	local changedConn = UserInputService.InputChanged:Connect(function(input)
		if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
			updateFromInput(UserInputService:GetMouseLocation().X)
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
	container.Size = UDim2.new(1, -20, 0, 42)
	container.Position = UDim2.new(0, 10, 0, yPos)
	container.BackgroundColor3 = THEME.CardBg
	container.BorderSizePixel = 0

	addCorner(container, 8)
	local stroke = addStroke(container)
	attachCardHover(container, stroke)

	local label = Instance.new("TextLabel")
	label.Parent = container
	label.Size = UDim2.new(1, -112, 1, 0)
	label.Position = UDim2.new(0, 14, 0, 0)
	label.BackgroundTransparency = 1
	label.Text = labelText
	label.TextColor3 = THEME.TextPrimary
	label.Font = Enum.Font.GothamMedium
	label.TextSize = 13
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.TextTruncate = Enum.TextTruncate.AtEnd

	local button = Instance.new("TextButton")
	button.Parent = container
	button.Size = UDim2.new(0, 88, 0, 26)
	button.Position = UDim2.new(1, -100, 0.5, -13)
	button.BackgroundColor3 = THEME.Accent
	button.BorderSizePixel = 0
	button.Text = buttonText
	button.TextColor3 = THEME.TextPrimary
	button.Font = Enum.Font.GothamBold
	button.TextSize = 11
	button.AutoButtonColor = false

	addCorner(button, 6)

	button.MouseButton1Click:Connect(function()
		if callback then
			callback(button)
		end
	end)

	button.MouseEnter:Connect(function()
		TweenService:Create(button, QUICK_TWEEN, { BackgroundColor3 = THEME.AccentHover }):Play()
	end)

	button.MouseLeave:Connect(function()
		TweenService:Create(button, QUICK_TWEEN, { BackgroundColor3 = THEME.Accent }):Play()
	end)

	return { container = container, button = button, label = label }
end

-- ========================================
-- SECTION TITLE & SEPARATOR
-- ========================================

function Components.createSectionTitle(parent, yPos, titleText)
	local wrapper = Instance.new("Frame")
	wrapper.Parent = parent
	wrapper.Size = UDim2.new(1, -20, 0, 28)
	wrapper.Position = UDim2.new(0, 10, 0, yPos)
	wrapper.BackgroundTransparency = 1

	local accentBar = Instance.new("Frame")
	accentBar.Parent = wrapper
	accentBar.Size = UDim2.new(0, 3, 0, 16)
	accentBar.Position = UDim2.new(0, 0, 0.5, -8)
	accentBar.BackgroundColor3 = THEME.Accent
	accentBar.BorderSizePixel = 0
	addCorner(accentBar, 2)

	local title = Instance.new("TextLabel")
	title.Parent = wrapper
	title.Size = UDim2.new(1, -12, 1, 0)
	title.Position = UDim2.new(0, 10, 0, 0)
	title.BackgroundTransparency = 1
	title.Text = string.upper(titleText)
	title.TextColor3 = THEME.TextPrimary
	title.Font = Enum.Font.GothamBold
	title.TextSize = 13
	title.TextXAlignment = Enum.TextXAlignment.Left

	return title
end

function Components.createSeparator(parent, yPos)
	local separator = Instance.new("Frame")
	separator.Parent = parent
	separator.Size = UDim2.new(1, -20, 0, 1)
	separator.Position = UDim2.new(0, 10, 0, yPos)
	separator.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	separator.BorderSizePixel = 0

	local gradient = Instance.new("UIGradient")
	gradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, THEME.Accent),
		ColorSequenceKeypoint.new(0.6, THEME.Stroke),
		ColorSequenceKeypoint.new(1, THEME.CardBg),
	})
	gradient.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.1),
		NumberSequenceKeypoint.new(0.7, 0.5),
		NumberSequenceKeypoint.new(1, 1),
	})
	gradient.Parent = separator

	return separator
end

return Components
