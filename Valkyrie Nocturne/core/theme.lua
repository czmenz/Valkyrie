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
Theme.RegularFont = okBuilder and Enum.Font.BuilderSans or Enum.Font.SourceSans
Theme.Font = okBuilder and Enum.Font.BuilderSansMedium or Enum.Font.SourceSansSemibold
Theme.BoldFont = okBuilder and Enum.Font.BuilderSansBold or Enum.Font.SourceSansBold
Theme.MonoFont = Enum.Font.Code
Theme.TextSize = 13
Theme.HeadingSize = 10
Theme.SmallTextSize = 12

function Theme.New(overrides, mode, badgeOpts, scale)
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

	local bOpts = type(badgeOpts) == "table" and badgeOpts or {}
	local badge = {
		Visible = bOpts.Visible ~= false,
		Text = tostring(bOpts.Text or "NC"),
		AboutText = tostring(bOpts.AboutText or "Valkyrie Nocturne"),
		BgColor = typeof(bOpts.BgColor) == "Color3" and bOpts.BgColor or nil,
		TextColor = typeof(bOpts.TextColor) == "Color3" and bOpts.TextColor or nil,
		AccentColor = typeof(bOpts.AccentColor) == "Color3" and bOpts.AccentColor or nil,
	}

	return setmetatable({
		Mode = modeName,
		Scale = math.clamp(tonumber(scale) or 1, 0.75, 1.5),
		Colors = colors,
		Badge = badge,
		_customOverrides = overrides or {},
		_bindings = {},
		_callbacks = {},
		_badgeCallbacks = {},
		_scaleCallbacks = {},
		_transitionId = 0,
	}, Theme)
end

function Theme:Get(key)
	return self.Colors[key] or Theme.Defaults.TextPrimary
end

function Theme:GetBadge()
	return {
		Visible = self.Badge.Visible,
		Text = self.Badge.Text,
		AboutText = self.Badge.AboutText,
		BgColor = self.Badge.BgColor or self:Get("BadgeBg"),
		TextColor = self.Badge.TextColor or self:Get("TextPrimary"),
		AccentColor = self.Badge.AccentColor or self:Get("BadgeShadow"),
	}
end

function Theme:SetBadge(opts)
	if type(opts) == "string" then
		opts = { Text = opts }
	end
	if type(opts) ~= "table" then
		return
	end
	if opts.Visible ~= nil then
		self.Badge.Visible = opts.Visible == true
	end
	if opts.Text ~= nil then
		local t = tostring(opts.Text):sub(1, 12)
		self.Badge.Text = t ~= "" and t or "NC"
	end
	if opts.AboutText ~= nil then
		self.Badge.AboutText = tostring(opts.AboutText)
	end
	if opts.BgColor == false then
		self.Badge.BgColor = nil
	elseif typeof(opts.BgColor) == "Color3" then
		self.Badge.BgColor = opts.BgColor
	end
	if opts.TextColor == false then
		self.Badge.TextColor = nil
	elseif typeof(opts.TextColor) == "Color3" then
		self.Badge.TextColor = opts.TextColor
	end
	if opts.AccentColor == false then
		self.Badge.AccentColor = nil
	elseif typeof(opts.AccentColor) == "Color3" then
		self.Badge.AccentColor = opts.AccentColor
	end
	local snapshot = self:GetBadge()
	for _, fn in ipairs(self._badgeCallbacks) do
		pcall(fn, snapshot)
	end
end

function Theme:OnBadgeChanged(fn)
	table.insert(self._badgeCallbacks, fn)
end

function Theme:GetScale()
	return self.Scale
end

function Theme:SetScale(scale)
	local nextScale = math.clamp(tonumber(scale) or 1, 0.75, 1.5)
	if math.abs(nextScale - self.Scale) < 0.001 then
		return
	end
	self.Scale = nextScale
	for _, fn in ipairs(self._scaleCallbacks) do
		pcall(fn, nextScale)
	end
end

function Theme:OnScaleChanged(fn)
	table.insert(self._scaleCallbacks, fn)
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

function Theme:_applyBindingsNow()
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
end

function Theme:SetMode(mode, instant)
	local modeName = (tostring(mode or "Dark"):lower() == "light") and "Light" or "Dark"
	if self.Mode == modeName then
		return
	end
	self.Mode = modeName
	self._transitionId += 1
	local tid = self._transitionId

	local base = Theme.Palettes[modeName]
	local fromColors = {}
	local toColors = {}
	for k, v in pairs(base) do
		fromColors[k] = self.Colors[k] or v
		toColors[k] = (self._customOverrides[k] ~= nil) and self._customOverrides[k] or v
	end

	if instant then
		for k, v in pairs(toColors) do
			self.Colors[k] = v
		end
		self:_applyBindingsNow()
		for _, fn in ipairs(self._callbacks) do
			pcall(fn, "Mode", modeName)
		end
		for _, fn in ipairs(self._badgeCallbacks) do
			pcall(fn, self:GetBadge())
		end
		return
	end

	local okRs, rs = pcall(function()
		return game:GetService("RunService")
	end)
	if not okRs or not rs then
		for k, v in pairs(toColors) do
			self.Colors[k] = v
		end
		self:_applyBindingsNow()
		for _, fn in ipairs(self._callbacks) do
			pcall(fn, "Mode", modeName)
		end
		return
	end

	local elapsed = 0
	local duration = 0.2
	local conn
	conn = rs.RenderStepped:Connect(function(dt)
		if self._transitionId ~= tid then
			conn:Disconnect()
			return
		end
		elapsed = math.min(duration, elapsed + math.max(0, dt or 0))
		local t = math.clamp(elapsed / duration, 0, 1)
		local u = 1 - t
		local ease = 1 - u * u * u
		for k, dst in pairs(toColors) do
			local src = fromColors[k] or dst
			self.Colors[k] = src:Lerp(dst, ease)
		end
		self:_applyBindingsNow()
		if t >= 1 then
			conn:Disconnect()
			for _, fn in ipairs(self._callbacks) do
				pcall(fn, "Mode", modeName)
			end
			for _, fn in ipairs(self._badgeCallbacks) do
				pcall(fn, self:GetBadge())
			end
		end
	end)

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
	self:_applyBindingsNow()
	for _, fn in ipairs(self._callbacks) do
		pcall(fn, key, color)
	end
	if key == "Accent" or key == "BadgeBg" or key == "BadgeShadow" then
		local snap = self:GetBadge()
		for _, fn in ipairs(self._badgeCallbacks) do
			pcall(fn, snap)
		end
	end
end

return Theme
