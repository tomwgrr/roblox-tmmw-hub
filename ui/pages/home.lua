-- ========================================
-- HOME PAGE (Modern Dashboard)
-- ========================================

local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")

local HomePage = {}

local function getTheme()
	local env = getgenv and getgenv() or _G
	return env and env.TMMW and env.TMMW.Modules and env.TMMW.Modules.Theme
end

local function bindTheme(instance, prop, key, fallback)
	local tm = getTheme()
	if tm and tm.bind then
		tm.bind(instance, prop, key)
	elseif fallback then
		instance[prop] = fallback
	end
end

function HomePage.create(scrollFrame)
	scrollFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scrollFrame.CanvasSize = UDim2.new(0, 0, 0, 0)

	local padding = Instance.new("UIPadding")
	padding.PaddingTop = UDim.new(0, 12)
	padding.PaddingBottom = UDim.new(0, 16)
	padding.PaddingLeft = UDim.new(0, 12)
	padding.PaddingRight = UDim.new(0, 12)
	padding.Parent = scrollFrame

	local layout = Instance.new("UIListLayout")
	layout.Parent = scrollFrame
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, 10)

	local localPlayer = Players.LocalPlayer
	local displayName = (localPlayer and localPlayer.DisplayName) or "Player"

	-- ===== HERO CARD =====
	local heroCard = Instance.new("Frame")
	heroCard.LayoutOrder = 1
	heroCard.Parent = scrollFrame
	heroCard.Size = UDim2.new(1, 0, 0, 96)
	bindTheme(heroCard, "BackgroundColor3", "CardBg", Color3.fromRGB(32, 32, 40))
	heroCard.BorderSizePixel = 0

	local heroCorner = Instance.new("UICorner")
	heroCorner.CornerRadius = UDim.new(0, 10)
	heroCorner.Parent = heroCard

	local heroStroke = Instance.new("UIStroke")
	bindTheme(heroStroke, "Color", "Accent", Color3.fromRGB(138, 43, 226))
	heroStroke.Thickness = 1
	heroStroke.Transparency = 0.4
	heroStroke.Parent = heroCard

	local welcomeTitle = Instance.new("TextLabel")
	welcomeTitle.Parent = heroCard
	welcomeTitle.Size = UDim2.new(1, -28, 0, 30)
	welcomeTitle.Position = UDim2.new(0, 14, 0, 14)
	welcomeTitle.BackgroundTransparency = 1
	welcomeTitle.Text = "Welcome back, " .. displayName
	bindTheme(welcomeTitle, "TextColor3", "AccentText", Color3.fromRGB(200, 140, 255))
	welcomeTitle.Font = Enum.Font.GothamBlack
	welcomeTitle.TextSize = 20
	welcomeTitle.TextXAlignment = Enum.TextXAlignment.Left
	welcomeTitle.TextTruncate = Enum.TextTruncate.AtEnd

	local heroSub = Instance.new("TextLabel")
	heroSub.Parent = heroCard
	heroSub.Size = UDim2.new(1, -28, 0, 36)
	heroSub.Position = UDim2.new(0, 14, 0, 48)
	heroSub.BackgroundTransparency = 1
	heroSub.Text = "Modern UI with live themes, search bar, customizable keybinds, and smooth animations."
	bindTheme(heroSub, "TextColor3", "TextSecondary", Color3.fromRGB(165, 165, 184))
	heroSub.Font = Enum.Font.Gotham
	heroSub.TextSize = 13
	heroSub.TextWrapped = true
	heroSub.TextXAlignment = Enum.TextXAlignment.Left
	heroSub.TextYAlignment = Enum.TextYAlignment.Top

	-- ===== STATUS CARD =====
	local infoCard = Instance.new("Frame")
	infoCard.LayoutOrder = 2
	infoCard.Parent = scrollFrame
	infoCard.Size = UDim2.new(1, 0, 0, 112)
	bindTheme(infoCard, "BackgroundColor3", "CardBg", Color3.fromRGB(32, 32, 40))
	infoCard.BorderSizePixel = 0

	local cardCorner = Instance.new("UICorner")
	cardCorner.CornerRadius = UDim.new(0, 10)
	cardCorner.Parent = infoCard

	local cardStroke = Instance.new("UIStroke")
	bindTheme(cardStroke, "Color", "Stroke", Color3.fromRGB(54, 54, 68))
	cardStroke.Thickness = 1
	cardStroke.Transparency = 0.35
	cardStroke.Parent = infoCard

	local cardTitle = Instance.new("TextLabel")
	cardTitle.Parent = infoCard
	cardTitle.Size = UDim2.new(1, -28, 0, 24)
	cardTitle.Position = UDim2.new(0, 14, 0, 12)
	cardTitle.BackgroundTransparency = 1
	cardTitle.Text = "CURRENT SESSION"
	bindTheme(cardTitle, "TextColor3", "TextPrimary", Color3.fromRGB(244, 244, 250))
	cardTitle.Font = Enum.Font.GothamBold
	cardTitle.TextSize = 13
	cardTitle.TextXAlignment = Enum.TextXAlignment.Left

	local placeName = "Roblox Experience"
	pcall(function()
		local info = MarketplaceService:GetProductInfo(game.PlaceId)
		if info and info.Name then
			placeName = info.Name
		end
	end)

	local cardInfo = Instance.new("TextLabel")
	cardInfo.Parent = infoCard
	cardInfo.Size = UDim2.new(1, -28, 0, 64)
	cardInfo.Position = UDim2.new(0, 14, 0, 40)
	cardInfo.BackgroundTransparency = 1
	cardInfo.Text = "Version: 2.0 UI\nExperience: " .. placeName .. "\nStatus: Ready"
	bindTheme(cardInfo, "TextColor3", "TextSecondary", Color3.fromRGB(165, 165, 184))
	cardInfo.Font = Enum.Font.Gotham
	cardInfo.TextSize = 13
	cardInfo.TextXAlignment = Enum.TextXAlignment.Left
	cardInfo.TextYAlignment = Enum.TextYAlignment.Top
	cardInfo.TextWrapped = true

	-- ===== QUICK TIPS CARD =====
	local tipsCard = Instance.new("Frame")
	tipsCard.LayoutOrder = 3
	tipsCard.Parent = scrollFrame
	tipsCard.Size = UDim2.new(1, 0, 0, 134)
	bindTheme(tipsCard, "BackgroundColor3", "CardBg", Color3.fromRGB(32, 32, 40))
	tipsCard.BorderSizePixel = 0

	local tipsCorner = Instance.new("UICorner")
	tipsCorner.CornerRadius = UDim.new(0, 10)
	tipsCorner.Parent = tipsCard

	local tipsStroke = Instance.new("UIStroke")
	bindTheme(tipsStroke, "Color", "Stroke", Color3.fromRGB(54, 54, 68))
	tipsStroke.Thickness = 1
	tipsStroke.Transparency = 0.35
	tipsStroke.Parent = tipsCard

	local tipsTitle = Instance.new("TextLabel")
	tipsTitle.Parent = tipsCard
	tipsTitle.Size = UDim2.new(1, -28, 0, 24)
	tipsTitle.Position = UDim2.new(0, 14, 0, 12)
	tipsTitle.BackgroundTransparency = 1
	tipsTitle.Text = "QUICK START"
	bindTheme(tipsTitle, "TextColor3", "TextPrimary", Color3.fromRGB(244, 244, 250))
	tipsTitle.Font = Enum.Font.GothamBold
	tipsTitle.TextSize = 13
	tipsTitle.TextXAlignment = Enum.TextXAlignment.Left

	local instructions = Instance.new("TextLabel")
	instructions.Parent = tipsCard
	instructions.Size = UDim2.new(1, -28, 0, 88)
	instructions.Position = UDim2.new(0, 14, 0, 40)
	instructions.BackgroundTransparency = 1
	instructions.Text = "• Press RightShift to hide or show the window\n• Use the search bar at the top to filter options\n• Open Settings to switch themes, scale, and keybind\n• Drag the header (mouse or touch) to move the window"
	bindTheme(instructions, "TextColor3", "TextSecondary", Color3.fromRGB(165, 165, 184))
	instructions.Font = Enum.Font.Gotham
	instructions.TextSize = 12
	instructions.TextXAlignment = Enum.TextXAlignment.Left
	instructions.TextYAlignment = Enum.TextYAlignment.Top
	instructions.TextWrapped = true
end

return HomePage
