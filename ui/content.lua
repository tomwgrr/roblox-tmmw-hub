-- ========================================
-- CONTENT MANAGER (Page System + Live Search + Transitions)
-- Live Theme-Aware
-- ========================================

local TweenService = game:GetService("TweenService")

local ContentManager = {}
ContentManager.__index = ContentManager

local PAGE_TWEEN = TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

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

function ContentManager.new(mainFrame)
	local self = setmetatable({}, ContentManager)

	-- Zone de contenu principale (alignée avec Header 36px et Sidebar 118px)
	self.mainContentFrame = Instance.new("Frame")
	self.mainContentFrame.Name = "ContentArea"
	self.mainContentFrame.Parent = mainFrame
	self.mainContentFrame.Size = UDim2.new(1, -118, 1, -36)
	self.mainContentFrame.Position = UDim2.new(0, 118, 0, 36)
	bindTheme(self.mainContentFrame, "BackgroundColor3", "WindowBg", Color3.fromRGB(24, 24, 30))
	self.mainContentFrame.BorderSizePixel = 0
	self.mainContentFrame.ClipsDescendants = true

	-- Barre de recherche en haut
	local searchHolder = Instance.new("Frame")
	searchHolder.Name = "SearchBar"
	searchHolder.Parent = self.mainContentFrame
	searchHolder.Size = UDim2.new(1, -20, 0, 30)
	searchHolder.Position = UDim2.new(0, 10, 0, 8)
	bindTheme(searchHolder, "BackgroundColor3", "InputBg", Color3.fromRGB(20, 20, 26))
	searchHolder.BorderSizePixel = 0

	local searchCorner = Instance.new("UICorner")
	searchCorner.CornerRadius = UDim.new(0, 7)
	searchCorner.Parent = searchHolder

	local searchStroke = Instance.new("UIStroke")
	bindTheme(searchStroke, "Color", "Stroke", Color3.fromRGB(54, 54, 68))
	searchStroke.Thickness = 1
	searchStroke.Transparency = 0.35
	searchStroke.Parent = searchHolder

	local searchBox = Instance.new("TextBox")
	searchBox.Parent = searchHolder
	searchBox.Size = UDim2.new(1, -20, 1, 0)
	searchBox.Position = UDim2.new(0, 10, 0, 0)
	searchBox.BackgroundTransparency = 1
	searchBox.PlaceholderText = "Search options..."
	bindTheme(searchBox, "PlaceholderColor3", "TextSecondary", Color3.fromRGB(165, 165, 184))
	bindTheme(searchBox, "TextColor3", "TextPrimary", Color3.fromRGB(244, 244, 250))
	searchBox.Text = ""
	searchBox.Font = Enum.Font.Gotham
	searchBox.TextSize = 12
	searchBox.TextXAlignment = Enum.TextXAlignment.Left
	searchBox.ClearTextOnFocus = false

	self.searchBox = searchBox

	-- Conteneur des pages sous la barre de recherche
	self.pagesContainer = Instance.new("Frame")
	self.pagesContainer.Name = "PagesContainer"
	self.pagesContainer.Parent = self.mainContentFrame
	self.pagesContainer.Size = UDim2.new(1, 0, 1, -44)
	self.pagesContainer.Position = UDim2.new(0, 0, 0, 44)
	self.pagesContainer.BackgroundTransparency = 1
	self.pagesContainer.ClipsDescendants = true

	self.pages = {}
	self.currentPage = nil

	-- Filtrage en temps réel sur la page active
	searchBox:GetPropertyChangedSignal("Text"):Connect(function()
		self:applySearchFilter(searchBox.Text)
	end)

	return self
end

function ContentManager:applySearchFilter(query)
	if not self.currentPage or not self.pages[self.currentPage] then return end
	local scrollFrame = self.pages[self.currentPage].frame
	if not scrollFrame then return end

	local needle = string.lower(query or "")
	local filtering = needle ~= ""

	for _, child in ipairs(scrollFrame:GetChildren()) do
		if child:IsA("GuiObject") then
			local searchText = child:GetAttribute("SearchText")
			if searchText ~= nil then
				if not filtering then
					child.Visible = true
				else
					child.Visible = string.find(searchText, needle, 1, true) ~= nil
				end
			end
		end
	end
end

function ContentManager:registerPage(pageName, pageModule)
	if not pageModule or type(pageModule) ~= "table" or type(pageModule.create) ~= "function" then
		warn("[ContentManager] Module invalide pour la page:", pageName)
		return false
	end

	local scrollFrame = Instance.new("ScrollingFrame")
	scrollFrame.Name = pageName .. "Content"
	scrollFrame.Parent = self.pagesContainer
	scrollFrame.Size = UDim2.new(1, 0, 1, 0)
	scrollFrame.Position = UDim2.new(0, 0, 0, 0)
	scrollFrame.BackgroundTransparency = 1
	scrollFrame.BorderSizePixel = 0
	scrollFrame.CanvasSize = UDim2.new(0, 0, 3, 0)
	scrollFrame.ScrollBarThickness = 4
	bindTheme(scrollFrame, "ScrollBarImageColor3", "Accent", Color3.fromRGB(138, 43, 226))
	scrollFrame.ScrollBarImageTransparency = 0.25
	scrollFrame.TopImage = ""
	scrollFrame.BottomImage = ""
	scrollFrame.Visible = false

	local success, err = pcall(function()
		pageModule.create(scrollFrame)
	end)

	if not success then
		warn("[ContentManager] Erreur lors de la création de la page:", pageName)
		warn("[ContentManager] Erreur détaillée:", tostring(err))
		scrollFrame:Destroy()
		return false
	end

	self.pages[pageName] = {
		frame = scrollFrame,
		module = pageModule,
	}

	return true
end

function ContentManager:showPage(pageName)
	if not self.pages[pageName] then
		warn("[ContentManager] Page introuvable:", pageName)
		return false
	end

	for _, pageData in pairs(self.pages) do
		if pageData and pageData.frame then
			pageData.frame.Visible = false
		end
	end

	local targetFrame = self.pages[pageName].frame
	if targetFrame then
		targetFrame.Visible = true
		targetFrame.CanvasPosition = Vector2.new(0, 0)
		-- Subtle slide-in transition
		targetFrame.Position = UDim2.new(0, 0, 0, 12)
		TweenService:Create(targetFrame, PAGE_TWEEN, { Position = UDim2.new(0, 0, 0, 0) }):Play()

		self.currentPage = pageName
		if self.searchBox then
			self.searchBox.Text = ""
		end
		return true
	end

	return false
end

function ContentManager:getCurrentPage()
	return self.currentPage
end

function ContentManager:getAvailablePages()
	local pageList = {}
	for name, _ in pairs(self.pages) do
		table.insert(pageList, name)
	end
	table.sort(pageList)
	return pageList
end

function ContentManager:pageExists(pageName)
	return self.pages[pageName] ~= nil
end

function ContentManager:getPageCount()
	local count = 0
	for _ in pairs(self.pages) do
		count = count + 1
	end
	return count
end

function ContentManager:removePage(pageName)
	if not self.pages[pageName] then
		return false
	end

	if self.pages[pageName].frame then
		self.pages[pageName].frame:Destroy()
	end

	self.pages[pageName] = nil
	if self.currentPage == pageName then
		self.currentPage = nil
	end

	return true
end

return ContentManager
