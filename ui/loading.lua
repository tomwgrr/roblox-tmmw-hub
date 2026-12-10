-- ========================================
-- TMMW HUB - LOADING SCREEN CINEMATIC NEON
-- Minimum display 5 seconds
-- ========================================

local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local SoundService = game:GetService("SoundService")

local LoadingScreen = {}

local THEME_COLOR = Color3.fromRGB(168, 78, 255)
local MIN_LOADING_TIME = 5 -- secondes

local function tween(obj, info, props)
	local t = TweenService:Create(obj, info, props)
	t:Play()
	return t
end

function LoadingScreen.show(playerGui)
	local startTime = tick()

	-- =====================
	-- SCREEN GUI
	-- =====================
	local gui = Instance.new("ScreenGui")
	gui.Name = "TMMWHubLoading"
	gui.IgnoreGuiInset = true
	gui.ResetOnSpawn = false
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = playerGui

	-- Subtle dark backdrop for contrast
	local backdrop = Instance.new("Frame")
	backdrop.Size = UDim2.fromScale(1, 1)
	backdrop.BackgroundColor3 = Color3.fromRGB(10, 10, 16)
	backdrop.BackgroundTransparency = 1
	backdrop.BorderSizePixel = 0
	backdrop.Parent = gui
	tween(backdrop, TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = 0.4 })

	-- =====================
	-- SOUNDS (OPTIONAL)
	-- =====================
	local whoosh = nil
	local doneSound = nil

	pcall(function()
		whoosh = Instance.new("Sound")
		whoosh.SoundId = "rbxassetid://9118823101"
		whoosh.Volume = 0.5
		whoosh.Parent = SoundService
	end)

	pcall(function()
		doneSound = Instance.new("Sound")
		doneSound.SoundId = "rbxassetid://9118828562"
		doneSound.Volume = 0.45
		doneSound.Parent = SoundService
	end)

	-- =====================
	-- BLUR
	-- =====================
	local blur = nil
	pcall(function()
		blur = Instance.new("BlurEffect")
		blur.Size = 0
		blur.Parent = Lighting
		tween(blur, TweenInfo.new(0.8), { Size = 18 })
	end)

	-- =====================
	-- NEON PARTICLES
	-- =====================
	local particles = Instance.new("Frame")
	particles.Size = UDim2.fromScale(1, 1)
	particles.BackgroundTransparency = 1
	particles.Parent = gui

	for _ = 1, 28 do
		local size = math.random(4, 8)
		local p = Instance.new("Frame")
		p.Size = UDim2.fromOffset(size, size)
		p.Position = UDim2.fromScale(math.random(), math.random())
		p.BackgroundColor3 = THEME_COLOR
		p.BackgroundTransparency = 0.3
		p.BorderSizePixel = 0
		p.Parent = particles

		Instance.new("UICorner", p).CornerRadius = UDim.new(1, 0)

		local stroke = Instance.new("UIStroke")
		stroke.Color = THEME_COLOR
		stroke.Thickness = 1.5
		stroke.Transparency = 0.4
		stroke.Parent = p

		task.spawn(function()
			while p.Parent do
				tween(
					p,
					TweenInfo.new(math.random(10, 18), Enum.EasingStyle.Sine),
					{ Position = UDim2.fromScale(math.random(), math.random()) }
				).Completed:Wait()
			end
		end)
	end

	-- =====================
	-- CENTER CARD CONTAINER
	-- =====================
	local container = Instance.new("Frame")
	container.Size = UDim2.fromOffset(480, 190)
	container.Position = UDim2.fromScale(0.5, 0.5)
	container.AnchorPoint = Vector2.new(0.5, 0.5)
	container.BackgroundColor3 = Color3.fromRGB(20, 20, 28)
	container.BackgroundTransparency = 1
	container.BorderSizePixel = 0
	container.Parent = gui

	local containerCorner = Instance.new("UICorner")
	containerCorner.CornerRadius = UDim.new(0, 14)
	containerCorner.Parent = container

	local containerStroke = Instance.new("UIStroke")
	containerStroke.Color = THEME_COLOR
	containerStroke.Thickness = 1.5
	containerStroke.Transparency = 1
	containerStroke.Parent = container

	tween(container, TweenInfo.new(0.6, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { BackgroundTransparency = 0.15 })
	tween(containerStroke, TweenInfo.new(0.6, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Transparency = 0.35 })

	-- =====================
	-- TITLE + SHIMMER GRADIENT
	-- =====================
	local mask = Instance.new("Frame")
	mask.Size = UDim2.new(0, 0, 0, 64)
	mask.Position = UDim2.new(0.5, 0, 0, 24)
	mask.AnchorPoint = Vector2.new(0.5, 0)
	mask.ClipsDescendants = true
	mask.BackgroundTransparency = 1
	mask.Parent = container

	local title = Instance.new("TextLabel")
	title.Size = UDim2.fromScale(1, 1)
	title.BackgroundTransparency = 1
	title.Text = "TMMW HUB"
	title.Font = Enum.Font.GothamBlack
	title.TextScaled = true
	title.TextColor3 = Color3.new(1, 1, 1)
	title.TextTransparency = 1
	title.Parent = mask

	local titleGradient = Instance.new("UIGradient")
	titleGradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, THEME_COLOR),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 255, 255)),
		ColorSequenceKeypoint.new(1, THEME_COLOR),
	})
	titleGradient.Parent = title

	task.spawn(function()
		while title.Parent do
			titleGradient.Offset = Vector2.new(-1, 0)
			tween(
				titleGradient,
				TweenInfo.new(2.4, Enum.EasingStyle.Linear),
				{ Offset = Vector2.new(1, 0) }
			).Completed:Wait()
		end
	end)

	pcall(function()
		if whoosh then
			whoosh:Play()
		end
	end)

	tween(mask, TweenInfo.new(1.0, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Size = UDim2.new(0.85, 0, 0, 64) })
	tween(title, TweenInfo.new(0.7), { TextTransparency = 0 })

	-- =====================
	-- SUBTITLE
	-- =====================
	local subtitle = Instance.new("TextLabel")
	subtitle.Size = UDim2.new(0.85, 0, 0, 22)
	subtitle.Position = UDim2.new(0.5, 0, 0, 98)
	subtitle.AnchorPoint = Vector2.new(0.5, 0)
	subtitle.BackgroundTransparency = 1
	subtitle.Text = "Initializing interface..."
	subtitle.Font = Enum.Font.GothamMedium
	subtitle.TextSize = 14
	subtitle.TextColor3 = Color3.fromRGB(190, 190, 212)
	subtitle.Parent = container

	-- =====================
	-- LOADING BAR (Properly centered)
	-- =====================
	local barBg = Instance.new("Frame")
	barBg.Size = UDim2.new(0.75, 0, 0, 6)
	barBg.Position = UDim2.new(0.5, 0, 0, 138)
	barBg.AnchorPoint = Vector2.new(0.5, 0)
	barBg.BackgroundColor3 = Color3.fromRGB(45, 45, 58)
	barBg.BackgroundTransparency = 0.2
	barBg.BorderSizePixel = 0
	barBg.ClipsDescendants = true
	barBg.Parent = container
	Instance.new("UICorner", barBg).CornerRadius = UDim.new(1, 0)

	local bar = Instance.new("Frame")
	bar.Size = UDim2.fromScale(0.3, 1)
	bar.BackgroundColor3 = THEME_COLOR
	bar.BorderSizePixel = 0
	bar.Parent = barBg
	Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)

	task.spawn(function()
		while bar.Parent do
			tween(bar, TweenInfo.new(1.1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { Position = UDim2.fromScale(0.7, 0) }).Completed:Wait()
			if not bar.Parent then break end
			tween(bar, TweenInfo.new(1.1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { Position = UDim2.fromScale(0, 0) }).Completed:Wait()
		end
	end)

	-- =====================
	-- FINISH LOADING
	-- =====================
	local finished = false

	local function finish()
		if finished then return end
		finished = true

		local elapsed = tick() - startTime
		if elapsed < MIN_LOADING_TIME then
			task.wait(MIN_LOADING_TIME - elapsed)
		end

		pcall(function()
			if doneSound then
				doneSound:Play()
			end
		end)

		subtitle.Text = "Ready"

		for _, v in ipairs(gui:GetDescendants()) do
			pcall(function()
				if v:IsA("TextLabel") then
					tween(v, TweenInfo.new(0.55), { TextTransparency = 1 })
				elseif v:IsA("Frame") and v.BackgroundTransparency < 1 then
					tween(v, TweenInfo.new(0.55), { BackgroundTransparency = 1 })
				elseif v:IsA("UIStroke") then
					tween(v, TweenInfo.new(0.55), { Transparency = 1 })
				end
			end)
		end

		if blur then
			tween(blur, TweenInfo.new(0.55), { Size = 0 })
		end

		task.wait(0.65)

		pcall(function() gui:Destroy() end)
		if blur then pcall(function() blur:Destroy() end) end
		if whoosh then pcall(function() whoosh:Destroy() end) end
		if doneSound then pcall(function() doneSound:Destroy() end) end
	end

	return finish
end

return LoadingScreen
