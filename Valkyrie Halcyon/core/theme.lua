-- Valkyrie Halcyon | core/theme.lua
-- Informant.wtf inspired dark & crimson theme registry with live property binding

local Theme = {}
Theme.__index = Theme

Theme.Defaults = {
	Accent = Color3.fromRGB(220, 42, 42),
	AccentDark = Color3.fromRGB(140, 26, 26),

	OuterBorder = Color3.fromRGB(6, 6, 6),
	InnerBorder = Color3.fromRGB(44, 44, 44),
	SectionBorder = Color3.fromRGB(40, 40, 40),
	ElementBorder = Color3.fromRGB(44, 44, 44),
	ElementBorderHover = Color3.fromRGB(68, 68, 68),

	WindowBg = Color3.fromRGB(16, 16, 16),
	WindowBgBottom = Color3.fromRGB(11, 11, 11),
	ContentBg = Color3.fromRGB(19, 19, 19),
	SectionBg = Color3.fromRGB(18, 18, 18),

	TabActiveBg = Color3.fromRGB(19, 19, 19),
	TabInactiveBg = Color3.fromRGB(13, 13, 13),

	ElementBg = Color3.fromRGB(22, 22, 22),
	ElementBgDark = Color3.fromRGB(14, 14, 14),
	ElementHover = Color3.fromRGB(29, 29, 29),
	PopupBg = Color3.fromRGB(16, 16, 16),

	TextPrimary = Color3.fromRGB(235, 235, 235),
	TextSecondary = Color3.fromRGB(160, 160, 160),
	TextMuted = Color3.fromRGB(102, 102, 102),

	Success = Color3.fromRGB(70, 200, 110),
	Warning = Color3.fromRGB(230, 175, 55),
	Danger = Color3.fromRGB(225, 60, 60),
}

Theme.Font = Enum.Font.Code
Theme.TextSize = 13
Theme.SmallTextSize = 12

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
		_bindings = {}, -- { { Instance, Property, KeyOrFn } }
		_listeners = {},
	}, Theme)
end

function Theme:Get(key)
	return self.Colors[key] or Theme.Defaults[key] or Color3.new(1, 1, 1)
end

function Theme:Bind(inst, prop, keyOrResolver)
	if not inst then
		return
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

function Theme:Set(key, color)
	if typeof(color) ~= "Color3" then
		return
	end
	self.Colors[key] = color
	if key == "Accent" then
		local h, s, v = color:ToHSV()
		self.Colors.AccentDark = Color3.fromHSV(h, s, math.clamp(v * 0.62, 0, 1))
	end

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

	for _, fn in ipairs(self._listeners) do
		pcall(fn, key, color)
	end
end

return Theme

