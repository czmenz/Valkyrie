local Theme = {}
Theme.__index = Theme

Theme.Palettes = {
	Light = {
		Accent = Color3.fromRGB(0, 122, 255),
		AccentHover = Color3.fromRGB(0, 106, 224),
		WindowBorder = Color3.fromRGB(205, 205, 210),
		SidebarBg = Color3.fromRGB(234, 234, 237),
		SidebarHover = Color3.fromRGB(222, 222, 227),
		ContentBg = Color3.fromRGB(245, 245, 247),
		ToolbarBg = Color3.fromRGB(248, 248, 250),
		CardBg = Color3.fromRGB(255, 255, 255),
		CardBorder = Color3.fromRGB(227, 227, 232),
		Hairline = Color3.fromRGB(230, 230, 235),
		ControlBg = Color3.fromRGB(240, 240, 244),
		ControlHover = Color3.fromRGB(230, 230, 236),
		ControlBorder = Color3.fromRGB(210, 210, 216),
		SwitchOff = Color3.fromRGB(209, 209, 214),
		SwitchKnob = Color3.fromRGB(255, 255, 255),
		PopupBg = Color3.fromRGB(255, 255, 255),
		TextPrimary = Color3.fromRGB(29, 29, 31),
		TextSecondary = Color3.fromRGB(110, 110, 115),
		TextMuted = Color3.fromRGB(142, 142, 147),
		TextOnAccent = Color3.fromRGB(255, 255, 255),
		Success = Color3.fromRGB(52, 199, 89),
		Warning = Color3.fromRGB(255, 159, 10),
		Danger = Color3.fromRGB(255, 59, 48),
	},
	Dark = {
		Accent = Color3.fromRGB(10, 132, 255),
		AccentHover = Color3.fromRGB(40, 150, 255),
		WindowBorder = Color3.fromRGB(54, 54, 58),
		SidebarBg = Color3.fromRGB(30, 30, 34),
		SidebarHover = Color3.fromRGB(44, 44, 48),
		ContentBg = Color3.fromRGB(22, 22, 24),
		ToolbarBg = Color3.fromRGB(28, 28, 31),
		CardBg = Color3.fromRGB(34, 34, 38),
		CardBorder = Color3.fromRGB(50, 50, 55),
		Hairline = Color3.fromRGB(52, 52, 56),
		ControlBg = Color3.fromRGB(44, 44, 48),
		ControlHover = Color3.fromRGB(56, 56, 62),
		ControlBorder = Color3.fromRGB(68, 68, 74),
		SwitchOff = Color3.fromRGB(66, 66, 70),
		SwitchKnob = Color3.fromRGB(255, 255, 255),
		PopupBg = Color3.fromRGB(38, 38, 42),
		TextPrimary = Color3.fromRGB(245, 245, 247),
		TextSecondary = Color3.fromRGB(161, 161, 166),
		TextMuted = Color3.fromRGB(110, 110, 115),
		TextOnAccent = Color3.fromRGB(255, 255, 255),
		Success = Color3.fromRGB(48, 209, 88),
		Warning = Color3.fromRGB(255, 159, 10),
		Danger = Color3.fromRGB(255, 69, 58),
	},
}

Theme.Defaults = Theme.Palettes.Light
Theme.Font = Enum.Font.GothamMedium
Theme.BoldFont = Enum.Font.GothamBold
Theme.MonoFont = Enum.Font.Code
Theme.TextSize = 13
Theme.SmallTextSize = 11

function Theme.New(overrides, mode)
	local modeName = (tostring(mode or "Light"):lower() == "dark") and "Dark" or "Light"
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
		_bindings = {},
		_listeners = {},
	}, Theme)
end

function Theme:Get(key)
	return self.Colors[key] or Theme.Palettes[self.Mode][key] or Color3.new(1, 1, 1)
end

function Theme:Bind(inst, prop, keyOrResolver)
	if not inst then
		return inst
	end
	local val = type(keyOrResolver) == "function" and keyOrResolver(self) or self:Get(keyOrResolver)
	inst[prop] = val
	table.insert(self._bindings, {
		Inst = inst,
		Prop = prop,
		Resolver = keyOrResolver,
	})
	return inst
end

function Theme:OnChanged(fn)
	if type(fn) == "function" then
		table.insert(self._listeners, fn)
	end
end

function Theme:_refreshAll()
	for i = #self._bindings, 1, -1 do
		local entry = self._bindings[i]
		local inst = entry.Inst
		if inst and inst.Parent then
			local ok, val = pcall(function()
				if type(entry.Resolver) == "function" then
					return entry.Resolver(self)
				end
				return self:Get(entry.Resolver)
			end)
			if ok and val ~= nil then
				pcall(function()
					inst[entry.Prop] = val
				end)
			end
		else
			table.remove(self._bindings, i)
		end
	end
end

function Theme:SetMode(modeName)
	local target = (tostring(modeName or "Light"):lower() == "dark") and "Dark" or "Light"
	self.Mode = target
	local currentAccent = self.Colors.Accent
	local base = Theme.Palettes[target]
	for k, v in pairs(base) do
		self.Colors[k] = v
	end
	if typeof(currentAccent) == "Color3" then
		self.Colors.Accent = currentAccent
	end
	self:_refreshAll()
	for _, fn in ipairs(self._listeners) do
		pcall(fn, "Mode", target)
	end
end

function Theme:Set(key, color)
	if typeof(color) ~= "Color3" then
		return
	end
	self.Colors[key] = color
	if key == "Accent" then
		local h, s, v = color:ToHSV()
		self.Colors.AccentHover = Color3.fromHSV(h, s, math.clamp(v * 0.88, 0, 1))
	end
	self:_refreshAll()
	for _, fn in ipairs(self._listeners) do
		pcall(fn, key, color)
	end
end

return Theme

