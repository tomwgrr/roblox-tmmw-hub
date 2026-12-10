-- ========================================
-- SIDEBAR MODULE (Navigation)
-- Live Theme-Aware + Keybind Footer
-- ========================================

local TweenService = game:GetService("TweenService")

local Sidebar = {}

local QUICK_TWEEN = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local FALLBACK = {
	SidebarBg = Color3.fromRGB(20, 20, 26),
	Divider = Color3.fromRGB(44, 44, 56),
	CardHover = Color3.fromRGB(40, 40, 50),
	AccentSoft = Color3.fromRGB(44, 34, 60),
	TextSecondary = Color3.fromRGB(165, 165, 184),
	TextPrimary = Color3.fromRGB(244, 244, 250),
	Accent = Color3.fromRGB(138, 43, 226),
	AccentText = Color3.fromRGB(200, 140, 255),
}

local function getTheme()
	local env = getgenv and getgenv() or _G
	return env and env.TMMW and env.TMMW.Modules and env.TMMW.Modules.Theme
end

local function colors()
	local tm = getTheme()
	return (tm and tm.Current) or FALLBACK
end

local function bindTheme(instance, prop, key)
	local tm = getTheme()
	if tm and tm.bind then
		tm.bind(instance, prop, key)
	else
		instance[prop] = FALLBACK[key]
	end
end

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
	categoryFrame.Size = UDim2.new(0, 118, 1, -36)
	categoryFrame.Position = UDim2.new(0, 0, 0, 36)
	bindTheme(categoryFrame, "BackgroundColor3", "SidebarBg")
	categoryFrame.BorderSizePixel = 0

	-- Subtle right border
	local divider = Instance.new("Frame")
	divider.Parent = categoryFrame
	divider.Size = UDim2.new(0, 1, 1, 0)
	divider.Position = UDim2.new(1, -1, 0, 0)
	bindTheme(divider, "BackgroundColor3", "Divider")
	divider.BorderSizePixel = 0

	local listContainer = Instance.new("Frame")
	listContainer.Parent = categoryFrame
	listContainer.Size = UDim2.new(1, -12, 1, -56)
	listContainer.Position = UDim2.new(0, 6, 0, 10)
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

	-- Footer hint badge (shows keybind to toggle UI)
	local footer = Instance.new("Frame")
	footer.Parent = categoryFrame
	footer.Size = UDim2.new(1, -14, 0, 32)
	footer.Position = UDim2.new(0, 7, 1, -40)
	bindTheme(footer, "BackgroundColor3", "AccentSoft")
	footer.BorderSizePixel = 0

	local footerCorner = Instance.new("UICorner")
	footerCorner.CornerRadius = UDim.new(0, 6)
	footerCorner.Parent = footer

	local footerText = Instance.new("TextLabel")
	footerText.Parent = footer
	footerText.Size = UDim2.new(1, -8, 1, 0)
	footerText.Position = UDim2.new(0, 4, 0, 0)
	footerText.BackgroundTransparency = 1
	footerText.Text = "Hide: RightShift"
	bindTheme(footerText, "TextColor3", "AccentText")
	footerText.Font = Enum.Font.GothamMedium
	footerText.TextSize = 10
	footerText.TextTruncate = Enum.TextTruncate.AtEnd

	local env = getgenv and getgenv() or _G
	if env and env.TMMW and env.TMMW.UIController and env.TMMW.UIController.onToggleKeyChange then
		env.TMMW.UIController.onToggleKeyChange(function(newKey)
			if footerText and footerText.Parent then
				footerText.Text = "Hide: " .. newKey.Name
			end
		end)
	end

	local sidebarObj = {
		frame = categoryFrame,
		buttons = buttons,
		selectedCategory = nil,
	}

	local tm = getTheme()
	if tm then
		tm.onChange(function()
			for name, btn in pairs(buttons) do
				if btn and btn.Parent then
					local c = colors()
					local isSel = btn:GetAttribute("Selected") == true
					TweenService:Create(btn, QUICK_TWEEN, {
						BackgroundColor3 = isSel and c.AccentSoft or c.SidebarBg,
						TextColor3 = isSel and c.TextPrimary or c.TextSecondary,
					}):Play()
				end
			end
		end)
	end

	return sidebarObj
end

function Sidebar.createCategoryButton(parent, categoryData, index)
	local button = Instance.new("TextButton")
	button.Name = categoryData.name .. "Tab"
	button.Parent = parent
	button.LayoutOrder = index
	button.Size = UDim2.new(1, 0, 0, 34)
	bindTheme(button, "BackgroundColor3", "SidebarBg")
	button.BorderSizePixel = 0
	button.Text = (categoryData.icon ~= "" and (categoryData.icon .. " ") or "") .. categoryData.name
	bindTheme(button, "TextColor3", "TextSecondary")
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
	bindTheme(indicator, "BackgroundColor3", "Accent")
	indicator.BorderSizePixel = 0

	local indicatorCorner = Instance.new("UICorner")
	indicatorCorner.CornerRadius = UDim.new(1, 0)
	indicatorCorner.Parent = indicator

	button.MouseEnter:Connect(function()
		if not button:GetAttribute("Selected") then
			local c = colors()
			TweenService:Create(button, QUICK_TWEEN, {
				BackgroundColor3 = c.CardHover,
				TextColor3 = c.TextPrimary,
			}):Play()
		end
	end)

	button.MouseLeave:Connect(function()
		if not button:GetAttribute("Selected") then
			local c = colors()
			TweenService:Create(button, QUICK_TWEEN, {
				BackgroundColor3 = c.SidebarBg,
				TextColor3 = c.TextSecondary,
			}):Play()
		end
	end)

	return button
end

function Sidebar.setupNavigation(sidebar, contentManager)
	for categoryName, button in pairs(sidebar.buttons) do
		if contentManager and contentManager.pageExists and not contentManager:pageExists(categoryName) then
			button.Visible = false
		else
			button.MouseButton1Click:Connect(function()
				Sidebar.selectCategory(sidebar, categoryName, contentManager)
			end)
		end
	end

	Sidebar.selectCategory(sidebar, "Home", contentManager)
end

function Sidebar.selectCategory(sidebar, categoryName, contentManager)
	if contentManager and contentManager.pageExists and not contentManager:pageExists(categoryName) then
		return
	end

	local c = colors()

	for _, btn in pairs(sidebar.buttons) do
		btn:SetAttribute("Selected", false)
		TweenService:Create(btn, QUICK_TWEEN, {
			BackgroundColor3 = c.SidebarBg,
			TextColor3 = c.TextSecondary,
		}):Play()
		local indicator = btn:FindFirstChild("Indicator")
		if indicator then
			TweenService:Create(indicator, QUICK_TWEEN, { Size = UDim2.new(0, 3, 0, 0) }):Play()
		end
	end

	local selectedButton = sidebar.buttons[categoryName]
	if selectedButton then
		selectedButton:SetAttribute("Selected", true)
		TweenService:Create(selectedButton, QUICK_TWEEN, {
			BackgroundColor3 = c.AccentSoft,
			TextColor3 = c.TextPrimary,
		}):Play()
		local indicator = selectedButton:FindFirstChild("Indicator")
		if indicator then
			TweenService:Create(indicator, QUICK_TWEEN, { Size = UDim2.new(0, 3, 0, 18) }):Play()
		end
	end

	sidebar.selectedCategory = categoryName

	if contentManager then
		contentManager:showPage(categoryName)
	end
end

return Sidebar
