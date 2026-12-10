-- ========================================
-- SIDEBAR MODULE (Navigation)
-- Modern Dark Neon Theme
-- ========================================

local TweenService = game:GetService("TweenService")

local Sidebar = {}

local QUICK_TWEEN = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local COLORS = {
	Bg = Color3.fromRGB(22, 22, 28),
	Divider = Color3.fromRGB(45, 45, 56),
	ButtonIdle = Color3.fromRGB(22, 22, 28),
	ButtonHover = Color3.fromRGB(34, 34, 44),
	ButtonSelected = Color3.fromRGB(42, 34, 58),
	TextIdle = Color3.fromRGB(165, 165, 182),
	TextSelected = Color3.fromRGB(245, 245, 255),
	Accent = Color3.fromRGB(160, 72, 245),
}

local categories = {
	{ name = "Home", icon = "" },
	{ name = "MM2", icon = "" },
	{ name = "Universal", icon = "" },
	{ name = "Scripts", icon = "" },
	{ name = "Premium", icon = "" },
	{ name = "Settings", icon = "" },
}

function Sidebar.create(mainFrame)
	local categoryFrame = Instance.new("Frame")
	categoryFrame.Name = "Sidebar"
	categoryFrame.Parent = mainFrame
	categoryFrame.Size = UDim2.new(0, 114, 1, -36)
	categoryFrame.Position = UDim2.new(0, 0, 0, 36)
	categoryFrame.BackgroundColor3 = COLORS.Bg
	categoryFrame.BorderSizePixel = 0

	-- Subtle right border
	local divider = Instance.new("Frame")
	divider.Parent = categoryFrame
	divider.Size = UDim2.new(0, 1, 1, 0)
	divider.Position = UDim2.new(1, -1, 0, 0)
	divider.BackgroundColor3 = COLORS.Divider
	divider.BorderSizePixel = 0

	local listContainer = Instance.new("Frame")
	listContainer.Parent = categoryFrame
	listContainer.Size = UDim2.new(1, -12, 1, -16)
	listContainer.Position = UDim2.new(0, 6, 0, 8)
	listContainer.BackgroundTransparency = 1

	local listLayout = Instance.new("UIListLayout")
	listLayout.Parent = listContainer
	listLayout.SortOrder = Enum.SortOrder.LayoutOrder
	listLayout.Padding = UDim.new(0, 4)

	local buttons = {}

	for index, categoryData in ipairs(categories) do
		local button = Sidebar.createCategoryButton(listContainer, categoryData, index)
		buttons[categoryData.name] = button
	end

	return {
		frame = categoryFrame,
		buttons = buttons,
		selectedCategory = nil,
	}
end

function Sidebar.createCategoryButton(parent, categoryData, index)
	local button = Instance.new("TextButton")
	button.Name = categoryData.name .. "Tab"
	button.Parent = parent
	button.LayoutOrder = index
	button.Size = UDim2.new(1, 0, 0, 34)
	button.BackgroundColor3 = COLORS.ButtonIdle
	button.BorderSizePixel = 0
	button.Text = (categoryData.icon ~= "" and (categoryData.icon .. " ") or "") .. categoryData.name
	button.TextColor3 = COLORS.TextIdle
	button.Font = Enum.Font.GothamMedium
	button.TextSize = 13
	button.TextXAlignment = Enum.TextXAlignment.Left
	button.AutoButtonColor = false

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 6)
	corner.Parent = button

	local padding = Instance.new("UIPadding")
	padding.PaddingLeft = UDim.new(0, 14)
	padding.Parent = button

	-- Left active indicator bar
	local indicator = Instance.new("Frame")
	indicator.Name = "Indicator"
	indicator.Parent = button
	indicator.Size = UDim2.new(0, 3, 0, 0)
	indicator.Position = UDim2.new(0, -14, 0.5, 0)
	indicator.AnchorPoint = Vector2.new(0, 0.5)
	indicator.BackgroundColor3 = COLORS.Accent
	indicator.BorderSizePixel = 0

	local indicatorCorner = Instance.new("UICorner")
	indicatorCorner.CornerRadius = UDim.new(1, 0)
	indicatorCorner.Parent = indicator

	button.MouseEnter:Connect(function()
		if not button:GetAttribute("Selected") then
			TweenService:Create(button, QUICK_TWEEN, {
				BackgroundColor3 = COLORS.ButtonHover,
				TextColor3 = COLORS.TextSelected,
			}):Play()
		end
	end)

	button.MouseLeave:Connect(function()
		if not button:GetAttribute("Selected") then
			TweenService:Create(button, QUICK_TWEEN, {
				BackgroundColor3 = COLORS.ButtonIdle,
				TextColor3 = COLORS.TextIdle,
			}):Play()
		end
	end)

	return button
end

function Sidebar.setupNavigation(sidebar, contentManager)
	for categoryName, button in pairs(sidebar.buttons) do
		-- Hide tabs that don't have a registered page
		if contentManager and contentManager.pageExists and not contentManager:pageExists(categoryName) then
			button.Visible = false
		else
			button.MouseButton1Click:Connect(function()
				Sidebar.selectCategory(sidebar, categoryName, contentManager)
			end)
		end
	end

	-- Sélectionner Home par défaut
	Sidebar.selectCategory(sidebar, "Home", contentManager)
end

function Sidebar.selectCategory(sidebar, categoryName, contentManager)
	if contentManager and contentManager.pageExists and not contentManager:pageExists(categoryName) then
		return
	end

	-- Désélectionner tous les boutons
	for _, btn in pairs(sidebar.buttons) do
		btn:SetAttribute("Selected", false)
		TweenService:Create(btn, QUICK_TWEEN, {
			BackgroundColor3 = COLORS.ButtonIdle,
			TextColor3 = COLORS.TextIdle,
		}):Play()
		local indicator = btn:FindFirstChild("Indicator")
		if indicator then
			TweenService:Create(indicator, QUICK_TWEEN, { Size = UDim2.new(0, 3, 0, 0) }):Play()
		end
	end

	-- Sélectionner le bouton cliqué
	local selectedButton = sidebar.buttons[categoryName]
	if selectedButton then
		selectedButton:SetAttribute("Selected", true)
		TweenService:Create(selectedButton, QUICK_TWEEN, {
			BackgroundColor3 = COLORS.ButtonSelected,
			TextColor3 = COLORS.TextSelected,
		}):Play()
		local indicator = selectedButton:FindFirstChild("Indicator")
		if indicator then
			TweenService:Create(indicator, QUICK_TWEEN, { Size = UDim2.new(0, 3, 0, 18) }):Play()
		end
	end

	sidebar.selectedCategory = categoryName

	-- Changer la page
	if contentManager then
		contentManager:showPage(categoryName)
	end
end

return Sidebar
