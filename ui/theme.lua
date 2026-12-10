-- ========================================
-- THEME ENGINE (Live Switchable Presets)
-- ========================================

local TweenService = game:GetService("TweenService")

local Theme = {}

Theme.Presets = {
	["Neon Purple"] = {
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
	},
	["Cyber Cyan"] = {
		WindowBg = Color3.fromRGB(18, 24, 30),
		HeaderBg = Color3.fromRGB(13, 18, 24),
		SidebarBg = Color3.fromRGB(15, 20, 26),
		CardBg = Color3.fromRGB(24, 33, 42),
		CardHover = Color3.fromRGB(31, 42, 54),
		InputBg = Color3.fromRGB(18, 25, 32),
		Stroke = Color3.fromRGB(42, 62, 78),
		Divider = Color3.fromRGB(34, 50, 64),
		Accent = Color3.fromRGB(0, 188, 212),
		AccentHover = Color3.fromRGB(38, 214, 236),
		AccentDark = Color3.fromRGB(0, 130, 152),
		AccentSoft = Color3.fromRGB(20, 48, 58),
		AccentText = Color3.fromRGB(115, 236, 250),
		TextPrimary = Color3.fromRGB(240, 248, 252),
		TextSecondary = Color3.fromRGB(154, 178, 192),
		ToggleOff = Color3.fromRGB(48, 62, 74),
		TrackBg = Color3.fromRGB(38, 52, 64),
		Success = Color3.fromRGB(46, 204, 113),
		Warning = Color3.fromRGB(245, 166, 35),
		Danger = Color3.fromRGB(224, 68, 82),
	},
	["Crimson Red"] = {
		WindowBg = Color3.fromRGB(26, 20, 22),
		HeaderBg = Color3.fromRGB(20, 15, 17),
		SidebarBg = Color3.fromRGB(22, 17, 19),
		CardBg = Color3.fromRGB(36, 28, 31),
		CardHover = Color3.fromRGB(46, 35, 39),
		InputBg = Color3.fromRGB(26, 20, 22),
		Stroke = Color3.fromRGB(70, 48, 54),
		Divider = Color3.fromRGB(56, 38, 44),
		Accent = Color3.fromRGB(220, 48, 72),
		AccentHover = Color3.fromRGB(242, 76, 98),
		AccentDark = Color3.fromRGB(158, 28, 48),
		AccentSoft = Color3.fromRGB(58, 26, 34),
		AccentText = Color3.fromRGB(255, 138, 152),
		TextPrimary = Color3.fromRGB(250, 242, 244),
		TextSecondary = Color3.fromRGB(186, 160, 166),
		ToggleOff = Color3.fromRGB(66, 52, 56),
		TrackBg = Color3.fromRGB(54, 42, 46),
		Success = Color3.fromRGB(46, 204, 113),
		Warning = Color3.fromRGB(245, 166, 35),
		Danger = Color3.fromRGB(235, 64, 80),
	},
	["Emerald Matrix"] = {
		WindowBg = Color3.fromRGB(18, 26, 22),
		HeaderBg = Color3.fromRGB(13, 20, 17),
		SidebarBg = Color3.fromRGB(15, 22, 19),
		CardBg = Color3.fromRGB(24, 36, 30),
		CardHover = Color3.fromRGB(32, 46, 39),
		InputBg = Color3.fromRGB(18, 27, 23),
		Stroke = Color3.fromRGB(44, 70, 56),
		Divider = Color3.fromRGB(34, 56, 45),
		Accent = Color3.fromRGB(34, 197, 94),
		AccentHover = Color3.fromRGB(64, 220, 120),
		AccentDark = Color3.fromRGB(20, 138, 64),
		AccentSoft = Color3.fromRGB(22, 54, 36),
		AccentText = Color3.fromRGB(124, 245, 168),
		TextPrimary = Color3.fromRGB(240, 250, 244),
		TextSecondary = Color3.fromRGB(154, 184, 166),
		ToggleOff = Color3.fromRGB(46, 64, 54),
		TrackBg = Color3.fromRGB(36, 54, 44),
		Success = Color3.fromRGB(46, 204, 113),
		Warning = Color3.fromRGB(245, 166, 35),
		Danger = Color3.fromRGB(224, 68, 82),
	},
	["Midnight Gold"] = {
		WindowBg = Color3.fromRGB(22, 22, 26),
		HeaderBg = Color3.fromRGB(16, 16, 20),
		SidebarBg = Color3.fromRGB(18, 18, 22),
		CardBg = Color3.fromRGB(32, 31, 36),
		CardHover = Color3.fromRGB(42, 40, 46),
		InputBg = Color3.fromRGB(24, 23, 28),
		Stroke = Color3.fromRGB(68, 62, 50),
		Divider = Color3.fromRGB(54, 50, 42),
		Accent = Color3.fromRGB(234, 179, 8),
		AccentHover = Color3.fromRGB(250, 204, 21),
		AccentDark = Color3.fromRGB(168, 124, 6),
		AccentSoft = Color3.fromRGB(56, 48, 24),
		AccentText = Color3.fromRGB(253, 224, 110),
		TextPrimary = Color3.fromRGB(250, 248, 242),
		TextSecondary = Color3.fromRGB(184, 178, 164),
		ToggleOff = Color3.fromRGB(60, 58, 64),
		TrackBg = Color3.fromRGB(48, 46, 52),
		Success = Color3.fromRGB(46, 204, 113),
		Warning = Color3.fromRGB(245, 166, 35),
		Danger = Color3.fromRGB(224, 68, 82),
	},
}

Theme.PresetOrder = {
	"Neon Purple",
	"Cyber Cyan",
	"Crimson Red",
	"Emerald Matrix",
	"Midnight Gold",
}

Theme.CurrentName = "Neon Purple"
Theme.Current = Theme.Presets[Theme.CurrentName]

local listeners = {}
local bindings = {}
local THEME_TWEEN = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

-- Bind an Instance property to a theme color key so it auto-updates on theme switch
function Theme.bind(instance, property, colorKey)
	if not instance then return end
	local color = Theme.Current[colorKey]
	if color then
		pcall(function()
			instance[property] = color
		end)
	end
	table.insert(bindings, {
		instance = instance,
		property = property,
		colorKey = colorKey,
	})
end

function Theme.onChange(callback)
	if type(callback) == "function" then
		table.insert(listeners, callback)
	end
end

function Theme.getPresetNames()
	return Theme.PresetOrder
end

function Theme.setPreset(name)
	local preset = Theme.Presets[name]
	if not preset then return false end

	Theme.CurrentName = name
	Theme.Current = preset

	-- Update all bound instances with smooth color tween
	for i = #bindings, 1, -1 do
		local entry = bindings[i]
		if not entry.instance or not entry.instance.Parent then
			table.remove(bindings, i)
		else
			local targetColor = preset[entry.colorKey]
			if targetColor then
				pcall(function()
					TweenService:Create(entry.instance, THEME_TWEEN, {
						[entry.property] = targetColor,
					}):Play()
				end)
			end
		end
	end

	-- Notify custom listeners (e.g. gradients)
	for _, cb in ipairs(listeners) do
		task.spawn(pcall, cb, preset, name)
	end

	return true
end

function Theme.cleanup()
	table.clear(listeners)
	table.clear(bindings)
end

return Theme
