-- ========================================
-- HEADER MODULE (Drag Mouse/Touch, Minimize, Hide Keybind, Close)
-- Live Theme-Aware
-- ========================================

local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Header = {}

local QUICK_TWEEN = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local SCALE_TWEEN = TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

local function getTheme()
	local env = getgenv and getgenv() or _G
	return env and env.TMMW and env.TMMW.Modules and env.TMMW.Modules.Theme
end

local function getComponents()
	local env = getgenv and getgenv() or _G
	return env and env.TMMW and env.TMMW.Modules and env.TMMW.Modules.Components
end

local function bindTheme(instance, prop, key, fallback)
	local tm = getTheme()
	if tm and tm.bind then
		tm.bind(instance, prop, key)
	elseif fallback then
		instance[prop] = fallback
	end
end

function Header.create(mainFrame, gui)
	local tm = getTheme()
	local c = tm and tm.Current

	-- UIScale for smooth show/hide & user scale setting
	local uiScale = mainFrame:FindFirstChildOfClass("UIScale")
	if not uiScale then
		uiScale = Instance.new("UIScale")
		uiScale.Scale = 1
		uiScale.Parent = mainFrame
	end

	-- Outer stroke on mainFrame
	local mainStroke = mainFrame:FindFirstChildOfClass("UIStroke")
	if not mainStroke then
		mainStroke = Instance.new("UIStroke")
		mainStroke.Thickness = 1
		mainStroke.Transparency = 0.25
		mainStroke.Parent = mainFrame
	end
	bindTheme(mainStroke, "Color", "Stroke", Color3.fromRGB(60, 56, 78))
	bindTheme(mainFrame, "BackgroundColor3", "WindowBg", Color3.fromRGB(24, 24, 30))

	-- HEADER
	local header = Instance.new("Frame")
	header.Name = "Header"
	header.Parent = mainFrame
	header.Size = UDim2.new(1, 0, 0, 34)
	bindTheme(header, "BackgroundColor3", "HeaderBg", Color3.fromRGB(18, 18, 24))
	header.BorderSizePixel = 0
	header.ClipsDescendants = false

	local headerCorner = Instance.new("UICorner")
	headerCorner.CornerRadius = UDim.new(0, 8)
	headerCorner.Parent = header

	-- Accent dot
	local accentDot = Instance.new("Frame")
	accentDot.Parent = header
	accentDot.Size = UDim2.new(0, 8, 0, 8)
	accentDot.Position = UDim2.new(0, 12, 0.5, -4)
	bindTheme(accentDot, "BackgroundColor3", "AccentHover", Color3.fromRGB(165, 78, 248))
	accentDot.BorderSizePixel = 0

	local dotCorner = Instance.new("UICorner")
	dotCorner.CornerRadius = UDim.new(1, 0)
	dotCorner.Parent = accentDot

	local headerText = Instance.new("TextLabel")
	headerText.Parent = header
	headerText.Size = UDim2.new(1, -110, 1, 0)
	headerText.Position = UDim2.new(0, 28, 0, 0)
	headerText.BackgroundTransparency = 1
	headerText.Text = "TMMW Hub"
	bindTheme(headerText, "TextColor3", "TextPrimary", Color3.fromRGB(244, 244, 250))
	headerText.TextSize = 14
	headerText.Font = Enum.Font.GothamBold
	headerText.TextXAlignment = Enum.TextXAlignment.Left

	-- BOUTON RÉDUIRE
	local minimizeButton = Instance.new("TextButton")
	minimizeButton.Parent = header
	minimizeButton.Size = UDim2.new(0, 24, 0, 24)
	minimizeButton.Position = UDim2.new(1, -56, 0.5, -12)
	bindTheme(minimizeButton, "BackgroundColor3", "CardBg", Color3.fromRGB(32, 32, 40))
	minimizeButton.BorderSizePixel = 0
	minimizeButton.Text = "-"
	bindTheme(minimizeButton, "TextColor3", "TextPrimary", Color3.fromRGB(244, 244, 250))
	minimizeButton.Font = Enum.Font.GothamBold
	minimizeButton.TextSize = 16
	minimizeButton.AutoButtonColor = false

	local minCorner = Instance.new("UICorner")
	minCorner.CornerRadius = UDim.new(0, 6)
	minCorner.Parent = minimizeButton

	-- BOUTON FERMER
	local closeButton = Instance.new("TextButton")
	closeButton.Parent = header
	closeButton.Size = UDim2.new(0, 24, 0, 24)
	closeButton.Position = UDim2.new(1, -28, 0.5, -12)
	closeButton.BackgroundColor3 = (c and c.Danger) or Color3.fromRGB(215, 58, 74)
	closeButton.BorderSizePixel = 0
	closeButton.Text = "X"
	closeButton.TextColor3 = Color3.fromRGB(255, 255, 255)
	closeButton.Font = Enum.Font.GothamBold
	closeButton.TextSize = 12
	closeButton.AutoButtonColor = false

	local closeCorner = Instance.new("UICorner")
	closeCorner.CornerRadius = UDim.new(0, 6)
	closeCorner.Parent = closeButton

	-- BORDURE DÉGRADÉE
	local headerBorder = Instance.new("Frame")
	headerBorder.Parent = mainFrame
	headerBorder.Size = UDim2.new(1, 0, 0, 2)
	headerBorder.Position = UDim2.new(0, 0, 0, 34)
	headerBorder.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	headerBorder.BorderSizePixel = 0
	headerBorder.ZIndex = 10

	local borderGradient = Instance.new("UIGradient")
	local function updateBorderGradient(preset)
		borderGradient.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, preset.Accent),
			ColorSequenceKeypoint.new(0.5, preset.AccentHover),
			ColorSequenceKeypoint.new(1, preset.AccentDark),
		})
	end
	if c then
		updateBorderGradient(c)
	else
		borderGradient.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(138, 43, 226)),
			ColorSequenceKeypoint.new(0.5, Color3.fromRGB(185, 105, 255)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(98, 28, 168)),
		})
	end
	borderGradient.Parent = headerBorder

	if tm then
		tm.onChange(function(preset)
			if borderGradient and borderGradient.Parent then
				updateBorderGradient(preset)
			end
		end)
	end

	-- LOGIQUE MINIMISATION
	local isMinimized = false
	local originalSize = mainFrame.Size

	minimizeButton.MouseButton1Click:Connect(function()
		local tweenInfo = TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		if not isMinimized then
			isMinimized = true
			TweenService:Create(mainFrame, tweenInfo, {
				Size = UDim2.new(originalSize.X.Scale, originalSize.X.Offset, 0, 36),
			}):Play()
			minimizeButton.Text = "+"
		else
			isMinimized = false
			TweenService:Create(mainFrame, tweenInfo, {
				Size = originalSize,
			}):Play()
			minimizeButton.Text = "-"
		end
	end)

	-- LOGIQUE SHOW / HIDE PAR RACCOURCI CLAVIER
	local targetScale = 1
	local isVisible = true
	local toggleKey = Enum.KeyCode.RightShift
	local keybindListeners = {}

	local function setWindowVisible(visible)
		isVisible = visible
		if visible then
			mainFrame.Visible = true
			uiScale.Scale = targetScale * 0.92
			TweenService:Create(uiScale, SCALE_TWEEN, { Scale = targetScale }):Play()
		else
			local t = TweenService:Create(uiScale, QUICK_TWEEN, { Scale = targetScale * 0.92 })
			t:Play()
			t.Completed:Connect(function()
				if not isVisible and mainFrame and mainFrame.Parent then
					mainFrame.Visible = false
				end
			end)
		end
	end

	local toggleConn = UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if gameProcessed then return end
		if input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == toggleKey then
			setWindowVisible(not isVisible)
			if not isVisible then
				local comp = getComponents()
				if comp and comp.notify then
					comp.notify("Menu masqué", "Appuyez sur [" .. toggleKey.Name .. "] pour le réafficher.", "info", 2.5)
				end
			end
		end
	end)

	-- Expose UI controls on TMMW.UIController for Settings page
	local env = getgenv and getgenv() or _G
	if env and env.TMMW then
		env.TMMW.UIController = {
			setScale = function(scale)
				targetScale = math.clamp(scale, 0.7, 1.3)
				if isVisible then
					TweenService:Create(uiScale, QUICK_TWEEN, { Scale = targetScale }):Play()
				end
			end,
			setOpacity = function(opacity)
				local transparency = math.clamp(1 - opacity, 0, 0.6)
				TweenService:Create(mainFrame, QUICK_TWEEN, { BackgroundTransparency = transparency }):Play()
			end,
			setToggleKey = function(newKey)
				toggleKey = newKey
				for _, cb in ipairs(keybindListeners) do
					pcall(cb, newKey)
				end
			end,
			getToggleKey = function()
				return toggleKey
			end,
			onToggleKeyChange = function(cb)
				table.insert(keybindListeners, cb)
			end,
			resetPosition = function()
				TweenService:Create(mainFrame, SCALE_TWEEN, {
					Position = UDim2.new(0.5, 0, 0.5, 0),
				}):Play()
			end,
		}
	end

	-- LOGIQUE FERMETURE
	local isClosing = false
	closeButton.MouseButton1Click:Connect(function()
		if isClosing then return end
		isClosing = true

		local fadeInfo = TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		local fadeTween = TweenService:Create(mainFrame, fadeInfo, { BackgroundTransparency = 1 })
		TweenService:Create(uiScale, fadeInfo, { Scale = targetScale * 0.92 }):Play()

		for _, child in pairs(mainFrame:GetDescendants()) do
			if child:IsA("TextLabel") or child:IsA("TextButton") or child:IsA("TextBox") then
				TweenService:Create(child, fadeInfo, {
					TextTransparency = 1,
					BackgroundTransparency = 1,
				}):Play()
			elseif child:IsA("Frame") and child ~= mainFrame then
				TweenService:Create(child, fadeInfo, { BackgroundTransparency = 1 }):Play()
			elseif child:IsA("UIStroke") then
				TweenService:Create(child, fadeInfo, { Transparency = 1 }):Play()
			end
		end

		fadeTween:Play()
		fadeTween.Completed:Wait()
		if gui and gui.Parent then
			gui:Destroy()
		end
	end)

	-- EFFETS HOVER
	minimizeButton.MouseEnter:Connect(function()
		local cur = getTheme() and getTheme().Current
		TweenService:Create(minimizeButton, QUICK_TWEEN, {
			BackgroundColor3 = (cur and cur.CardHover) or Color3.fromRGB(54, 54, 68),
		}):Play()
	end)

	minimizeButton.MouseLeave:Connect(function()
		local cur = getTheme() and getTheme().Current
		TweenService:Create(minimizeButton, QUICK_TWEEN, {
			BackgroundColor3 = (cur and cur.CardBg) or Color3.fromRGB(32, 32, 40),
		}):Play()
	end)

	closeButton.MouseEnter:Connect(function()
		TweenService:Create(closeButton, QUICK_TWEEN, { BackgroundColor3 = Color3.fromRGB(238, 72, 88) }):Play()
	end)

	closeButton.MouseLeave:Connect(function()
		local cur = getTheme() and getTheme().Current
		TweenService:Create(closeButton, QUICK_TWEEN, {
			BackgroundColor3 = (cur and cur.Danger) or Color3.fromRGB(215, 58, 74),
		}):Play()
	end)

	mainFrame.Destroying:Connect(function()
		if toggleConn then toggleConn:Disconnect() end
	end)

	-- DRAG GUI (Mouse + Touch + Viewport Clamp)
	Header.setupDrag(header, mainFrame)

	return header
end

function Header.setupDrag(header, mainFrame)
	local dragging = false
	local dragInput, startPos, framePos

	local function update(input)
		local delta = input.Position - startPos
		local newX = framePos.X.Offset + delta.X
		local newY = framePos.Y.Offset + delta.Y

		-- Keep header reachable inside viewport
		local cam = workspace.CurrentCamera
		if cam then
			local vp = cam.ViewportSize
			local halfW = vp.X * 0.5
			local halfH = vp.Y * 0.5
			newX = math.clamp(newX, -halfW + 60, halfW - 60)
			newY = math.clamp(newY, -halfH + 40, halfH - 40)
		end

		mainFrame.Position = UDim2.new(framePos.X.Scale, newX, framePos.Y.Scale, newY)
	end

	header.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			startPos = input.Position
			framePos = mainFrame.Position

			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)

	header.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end)

	local dragConn = UserInputService.InputChanged:Connect(function(input)
		if input == dragInput and dragging then
			update(input)
		end
	end)

	mainFrame.Destroying:Connect(function()
		if dragConn then
			dragConn:Disconnect()
		end
	end)
end

return Header
