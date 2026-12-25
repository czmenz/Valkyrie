local Theme = {}
Theme.__index = Theme

Theme.Defaults = {
	Accent = Color3.fromRGB(124, 92, 255),
	AccentHover = Color3.fromRGB(142, 114, 255),
	AccentSoft = Color3.fromRGB(40, 33, 72),
	WindowBg = Color3.fromRGB(15, 15, 18),
	SidebarBg = Color3.fromRGB(18, 18, 22),
	SidebarHover = Color3.fromRGB(26, 26, 33),
	SidebarActive = Color3.fromRGB(30, 30, 38),
	TopBarBg = Color3.fromRGB(15, 15, 18),
	FooterBg = Color3.fromRGB(13, 13, 16),
	GroupBg = Color3.fromRGB(20, 20, 25),
	GroupHeaderBg = Color3.fromRGB(24, 24, 30),
	SubTabActiveBg = Color3.fromRGB(28, 28, 36),
	WindowBorder = Color3.fromRGB(38, 38, 46),
	Hairline = Color3.fromRGB(30, 30, 38),
	ControlBg = Color3.fromRGB(26, 26, 33),
	ControlHover = Color3.fromRGB(35, 35, 44),
	ControlBorder = Color3.fromRGB(48, 48, 58),
	CheckboxBg = Color3.fromRGB(24, 24, 31),
	SwitchOff = Color3.fromRGB(44, 44, 54),
	SwitchKnob = Color3.fromRGB(245, 245, 250),
	PopupBg = Color3.fromRGB(19, 19, 25),
	TextPrimary = Color3.fromRGB(240, 240, 246),
	TextSecondary = Color3.fromRGB(164, 164, 176),
	TextMuted = Color3.fromRGB(112, 112, 126),
	TextOnAccent = Color3.fromRGB(255, 255, 255),
	Success = Color3.fromRGB(56, 211, 126),
	Warning = Color3.fromRGB(246, 180, 68),
	Danger = Color3.fromRGB(239, 83, 80),
}

Theme.Font = Enum.Font.GothamMedium
Theme.BoldFont = Enum.Font.GothamBold
Theme.MonoFont = Enum.Font.Code
Theme.TextSize = 12
Theme.SmallTextSize = 11

function Theme.New(overrides)
	local colors = {}
	for k, v in pairs(Theme.Defaults) do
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
		Colors = colors,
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

function Theme:Set(key, color)
	if typeof(color) ~= "Color3" then
		return
	end
	self.Colors[key] = color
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

