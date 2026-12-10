-- ========================================
-- HEADER MODULE (Drag, Minimize, Close)
-- Modern Dark Neon Theme
-- ========================================

local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Header = {}

local QUICK_TWEEN = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

function Header.create(mainFrame, gui)
	-- Subtle outer border on mainFrame
	if not mainFrame:FindFirstChildOfClass("UIStroke") then
		local mainStroke = Instance.new("UIStroke")
		mainStroke.Color = Color3.fromRGB(60, 56, 78)
		mainStroke.Thickness = 1
		mainStroke.Transparency = 0.25
		mainStroke.Parent = mainFrame
	end

	-- HEADER
	local header = Instance.new("Frame")
	header.Name = "Header"
	header.Parent = mainFrame
	header.Size = UDim2.new(1, 0, 0, 34)
	header.BackgroundColor3 = Color3.fromRGB(20, 20, 26)
	header.BorderSizePixel = 0
	header.ClipsDescendants = false

	local headerCorner = Instance.new("UICorner")
	headerCorner.CornerRadius = UDim.new(0, 8)
	headerCorner.Parent = header

	-- Accent dot next to title
	local accentDot = Instance.new("Frame")
	accentDot.Parent = header
	accentDot.Size = UDim2.new(0, 8, 0, 8)
	accentDot.Position = UDim2.new(0, 12, 0.5, -4)
	accentDot.BackgroundColor3 = Color3.fromRGB(160, 72, 245)
	accentDot.BorderSizePixel = 0

	local dotCorner = Instance.new("UICorner")
	dotCorner.CornerRadius = UDim.new(1, 0)
	dotCorner.Parent = accentDot

	local headerText = Instance.new("TextLabel")
	headerText.Parent = header
	headerText.Size = UDim2.new(1, -96, 1, 0)
	headerText.Position = UDim2.new(0, 28, 0, 0)
	headerText.BackgroundTransparency = 1
	headerText.Text = "TMMW Hub"
	headerText.TextColor3 = Color3.fromRGB(242, 242, 248)
	headerText.TextSize = 14
	headerText.Font = Enum.Font.GothamBold
	headerText.TextXAlignment = Enum.TextXAlignment.Left

	-- BOUTON RÉDUIRE
	local minimizeButton = Instance.new("TextButton")
	minimizeButton.Parent = header
	minimizeButton.Size = UDim2.new(0, 24, 0, 24)
	minimizeButton.Position = UDim2.new(1, -56, 0.5, -12)
	minimizeButton.BackgroundColor3 = Color3.fromRGB(36, 36, 46)
	minimizeButton.BorderSizePixel = 0
	minimizeButton.Text = "-"
	minimizeButton.TextColor3 = Color3.fromRGB(220, 220, 232)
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
	closeButton.BackgroundColor3 = Color3.fromRGB(190, 48, 62)
	closeButton.BorderSizePixel = 0
	closeButton.Text = "X"
	closeButton.TextColor3 = Color3.fromRGB(255, 255, 255)
	closeButton.Font = Enum.Font.GothamBold
	closeButton.TextSize = 12
	closeButton.AutoButtonColor = false

	local closeCorner = Instance.new("UICorner")
	closeCorner.CornerRadius = UDim.new(0, 6)
	closeCorner.Parent = closeButton

	-- BORDURE VIOLETTE DÉGRADÉE
	local headerBorder = Instance.new("Frame")
	headerBorder.Parent = mainFrame
	headerBorder.Size = UDim2.new(1, 0, 0, 2)
	headerBorder.Position = UDim2.new(0, 0, 0, 34)
	headerBorder.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	headerBorder.BorderSizePixel = 0
	headerBorder.ZIndex = 10

	local borderGradient = Instance.new("UIGradient")
	borderGradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(138, 43, 226)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(185, 105, 255)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(98, 28, 168)),
	})
	borderGradient.Parent = headerBorder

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

	-- LOGIQUE FERMETURE
	local isClosing = false
	closeButton.MouseButton1Click:Connect(function()
		if isClosing then return end
		isClosing = true

		local fadeInfo = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		local fadeTween = TweenService:Create(mainFrame, fadeInfo, { BackgroundTransparency = 1 })

		for _, child in pairs(mainFrame:GetDescendants()) do
			if child:IsA("TextLabel") or child:IsA("TextButton") then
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
		TweenService:Create(minimizeButton, QUICK_TWEEN, { BackgroundColor3 = Color3.fromRGB(54, 54, 68) }):Play()
	end)

	minimizeButton.MouseLeave:Connect(function()
		TweenService:Create(minimizeButton, QUICK_TWEEN, { BackgroundColor3 = Color3.fromRGB(36, 36, 46) }):Play()
	end)

	closeButton.MouseEnter:Connect(function()
		TweenService:Create(closeButton, QUICK_TWEEN, { BackgroundColor3 = Color3.fromRGB(224, 62, 78) }):Play()
	end)

	closeButton.MouseLeave:Connect(function()
		TweenService:Create(closeButton, QUICK_TWEEN, { BackgroundColor3 = Color3.fromRGB(190, 48, 62) }):Play()
	end)

	-- DRAG GUI
	Header.setupDrag(header, mainFrame)

	return header
end

function Header.setupDrag(header, mainFrame)
	local dragging = false
	local dragInput, mousePos, framePos

	local function update(input)
		local delta = input.Position - mousePos
		mainFrame.Position = UDim2.new(
			framePos.X.Scale,
			framePos.X.Offset + delta.X,
			framePos.Y.Scale,
			framePos.Y.Offset + delta.Y
		)
	end

	header.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = true
			mousePos = input.Position
			framePos = mainFrame.Position

			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)

	header.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement then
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
