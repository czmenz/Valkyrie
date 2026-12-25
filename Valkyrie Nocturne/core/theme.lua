local Theme = {}
Theme.__index = Theme

Theme.Palettes = {
	Dark = {
		Accent = Color3.fromRGB(79, 125, 255),
		AccentHover = Color3.fromRGB(102, 144, 255),
		BadgeBg = Color3.fromRGB(7, 17, 31),
		BadgeShadow = Color3.fromRGB(79, 125, 255),
		SidebarBg = Color3.fromRGB(5, 8, 15),
		SidebarActive = Color3.fromRGB(77, 77, 87),
		SidebarHover = Color3.fromRGB(48, 48, 56),
		ContentBg = Color3.fromRGB(15, 15, 20),
		GroupBg = Color3.fromRGB(21, 21, 29),
		WindowBorder = Color3.fromRGB(60, 60, 60),
		Divider = Color3.fromRGB(36, 38, 46),
		ControlBg = Color3.fromRGB(33, 33, 50),
		ControlHover = Color3.fromRGB(55, 55, 70),
		ControlBorder = Color3.fromRGB(60, 60, 60),
		SwitchOff = Color3.fromRGB(5, 8, 15),
		SwitchKnobOff = Color3.fromRGB(125, 135, 145),
		SwitchKnobOn = Color3.fromRGB(255, 255, 255),
		SliderTrack = Color3.fromRGB(51, 56, 69),
		PopupBg = Color3.fromRGB(18, 18, 26),
		OverlayBg = Color3.fromRGB(10, 14, 24),
		CapsuleBg = Color3.fromRGB(13, 19, 34),
		TextPrimary = Color3.fromRGB(242, 242, 242),
		TextRow = Color3.fromRGB(214, 214, 219),
		TextSecondary = Color3.fromRGB(163, 163, 168),
		TextMuted = Color3.fromRGB(115, 115, 125),
		CategoryText = Color3.fromRGB(92, 94, 102),
		Success = Color3.fromRGB(56, 211, 126),
		Warning = Color3.fromRGB(246, 180, 68),
		Danger = Color3.fromRGB(239, 83, 80),
	},
	Light = {
		Accent = Color3.fromRGB(3, 168, 245),
		AccentHover = Color3.fromRGB(32, 184, 255),
		BadgeBg = Color3.fromRGB(25, 35, 50),
		BadgeShadow = Color3.fromRGB(3, 168, 245),
		SidebarBg = Color3.fromRGB(245, 245, 245),
		SidebarActive = Color3.fromRGB(173, 173, 173),
		SidebarHover = Color3.fromRGB(215, 215, 220),
		ContentBg = Color3.fromRGB(242, 242, 242),
		GroupBg = Color3.fromRGB(227, 227, 227),
		WindowBorder = Color3.fromRGB(217, 217, 217),
		Divider = Color3.fromRGB(208, 208, 214),
		ControlBg = Color3.fromRGB(212, 212, 212),
		ControlHover = Color3.fromRGB(199, 199, 199),
		ControlBorder = Color3.fromRGB(190, 190, 196),
		SwitchOff = Color3.fromRGB(217, 217, 217),
		SwitchKnobOff = Color3.fromRGB(130, 135, 145),
		SwitchKnobOn = Color3.fromRGB(255, 255, 255),
		SliderTrack = Color3.fromRGB(195, 195, 200),
		PopupBg = Color3.fromRGB(242, 242, 242),
		OverlayBg = Color3.fromRGB(240, 240, 244),
		CapsuleBg = Color3.fromRGB(235, 240, 248),
		TextPrimary = Color3.fromRGB(24, 26, 34),
		TextRow = Color3.fromRGB(51, 51, 51),
		TextSecondary = Color3.fromRGB(92, 96, 106),
		TextMuted = Color3.fromRGB(122, 122, 128),
		CategoryText = Color3.fromRGB(132, 136, 146),
		Success = Color3.fromRGB(40, 185, 104),
		Warning = Color3.fromRGB(225, 152, 32),
		Danger = Color3.fromRGB(220, 65, 65),
	},
}

Theme.Defaults = Theme.Palettes.Dark
local okBuilder = pcall(function()
	return Enum.Font.BuilderSansMedium
end)
Theme.Font = okBuilder and Enum.Font.BuilderSansMedium or Enum.Font.SourceSansSemibold
Theme.BoldFont = okBuilder and Enum.Font.BuilderSansBold or Enum.Font.SourceSansBold
Theme.MonoFont = Enum.Font.Code
Theme.TextSize = 13
Theme.HeadingSize = 10
Theme.SmallTextSize = 12

function Theme.New(overrides, mode)
	local modeName = (tostring(mode or "Dark"):lower() == "light") and "Light" or "Dark"
	local base = Theme.Palettes[modeName]
	local colors = {}
	for k, v in pairs(base) do
		colors[k] = v
	end
	if type(overrides) == "table" then
		for k, v in pairs(overrides) do
			if typeof(v) == "Color3" then
				colors[k] = v
			end
		end
	end

	return setmetatable({
		Mode = modeName,
		Colors = colors,
		_customOverrides = overrides or {},
		_bindings = {},
		_callbacks = {},
	}, Theme)
end

function Theme:Get(key)
	return self.Colors[key] or Theme.Defaults.TextPrimary
end

function Theme:Bind(instance, prop, key)
	instance[prop] = self:Get(key)
	table.insert(self._bindings, {
		Instance = instance,
		Property = prop,
		Key = key,
	})
end

function Theme:OnChanged(fn)
	table.insert(self._callbacks, fn)
end

function Theme:SetMode(mode)
	local modeName = (tostring(mode or "Dark"):lower() == "light") and "Light" or "Dark"
	if self.Mode == modeName then
		return
	end
	self.Mode = modeName
	local base = Theme.Palettes[modeName]
	for k, v in pairs(base) do
		if self._customOverrides[k] == nil then
			self.Colors[k] = v
		end
	end
	for i = #self._bindings, 1, -1 do
		local entry = self._bindings[i]
		if entry.Instance and entry.Instance.Parent then
			local nextCol = self.Colors[entry.Key]
			if nextCol then
				entry.Instance[entry.Property] = nextCol
			end
		else
			table.remove(self._bindings, i)
		end
	end
	for _, fn in ipairs(self._callbacks) do
		pcall(fn, "Mode", modeName)
	end
end

function Theme:Set(key, color)
	if typeof(color) ~= "Color3" then
		return
	end
	self.Colors[key] = color
	self._customOverrides[key] = color
	for i = #self._bindings, 1, -1 do
		local entry = self._bindings[i]
		if entry.Instance and entry.Instance.Parent then
			if entry.Key == key then
				entry.Instance[entry.Property] = color
			end
		else
			table.remove(self._bindings, i)
		end
	end
	for _, fn in ipairs(self._callbacks) do
		pcall(fn, key, color)
	end
end

return Theme
