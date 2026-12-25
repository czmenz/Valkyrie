local Theme = {}
Theme.__index = Theme

Theme.Palettes = {
	Dark = {
		Accent = Color3.fromRGB(79, 125, 255),
		AccentHover = Color3.fromRGB(79, 125, 255),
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
		SwitchOn = Color3.fromRGB(79, 125, 255),
		SwitchKnobOff = Color3.fromRGB(125, 135, 145),
		SwitchKnobOn = Color3.fromRGB(255, 255, 255),
		SliderTrack = Color3.fromRGB(51, 56, 69),
		SliderFill = Color3.fromRGB(79, 125, 255),
		PrimaryBtn = Color3.fromRGB(77, 77, 87),
		PrimaryBtnHover = Color3.fromRGB(77, 77, 87),
		ScrollTrack = Color3.fromRGB(20, 20, 26),
		ScrollThumb = Color3.fromRGB(56, 56, 66),
		ScrollThumbHover = Color3.fromRGB(102, 102, 112),
		SelectionBg = Color3.fromRGB(79, 125, 255),
		ShadowColor = Color3.fromRGB(0, 0, 0),
		PopupBg = Color3.fromRGB(18, 18, 26),
		OverlayBg = Color3.fromRGB(0, 0, 0),
		TextPrimary = Color3.fromRGB(242, 242, 242),
		TextRow = Color3.fromRGB(214, 214, 219),
		TextInactive = Color3.fromRGB(189, 189, 194),
		TextSecondary = Color3.fromRGB(163, 163, 168),
		TextMuted = Color3.fromRGB(115, 115, 125),
		CategoryText = Color3.fromRGB(92, 94, 102),
		Success = Color3.fromRGB(56, 211, 126),
		Warning = Color3.fromRGB(246, 180, 68),
		Danger = Color3.fromRGB(219, 99, 97),
	},
	Light = {
		Accent = Color3.fromRGB(3, 168, 245),
		AccentHover = Color3.fromRGB(102, 217, 255),
		BadgeBg = Color3.fromRGB(25, 35, 50),
		BadgeShadow = Color3.fromRGB(3, 168, 245),
		SidebarBg = Color3.fromRGB(245, 245, 245),
		SidebarActive = Color3.fromRGB(173, 173, 173),
		SidebarHover = Color3.fromRGB(215, 215, 220),
		ContentBg = Color3.fromRGB(242, 242, 242),
		GroupBg = Color3.fromRGB(227, 227, 227),
		WindowBorder = Color3.fromRGB(217, 217, 217),
		Divider = Color3.fromRGB(130, 125, 125),
		ControlBg = Color3.fromRGB(212, 212, 212),
		ControlHover = Color3.fromRGB(199, 199, 199),
		ControlBorder = Color3.fromRGB(217, 217, 217),
		SwitchOff = Color3.fromRGB(217, 217, 217),
		SwitchOn = Color3.fromRGB(168, 168, 168),
		SwitchKnobOff = Color3.fromRGB(255, 255, 255),
		SwitchKnobOn = Color3.fromRGB(255, 255, 255),
		SliderTrack = Color3.fromRGB(242, 242, 242),
		SliderFill = Color3.fromRGB(3, 168, 245),
		PrimaryBtn = Color3.fromRGB(173, 173, 173),
		PrimaryBtnHover = Color3.fromRGB(173, 173, 173),
		ScrollTrack = Color3.fromRGB(229, 229, 229),
		ScrollThumb = Color3.fromRGB(192, 192, 192),
		ScrollThumbHover = Color3.fromRGB(141, 141, 141),
		SelectionBg = Color3.fromRGB(66, 150, 250),
		ShadowColor = Color3.fromRGB(0, 0, 0),
		PopupBg = Color3.fromRGB(242, 242, 242),
		OverlayBg = Color3.fromRGB(224, 235, 255),
		TextPrimary = Color3.fromRGB(0, 0, 0),
		TextRow = Color3.fromRGB(51, 51, 51),
		TextInactive = Color3.fromRGB(51, 51, 51),
		TextSecondary = Color3.fromRGB(51, 51, 51),
		TextMuted = Color3.fromRGB(38, 38, 38),
		CategoryText = Color3.fromRGB(122, 122, 122),
		Success = Color3.fromRGB(40, 185, 104),
		Warning = Color3.fromRGB(225, 152, 32),
		Danger = Color3.fromRGB(219, 99, 97),
	},
}

Theme.Alphas = {
	Dark = {
		Accent = 1.000,
		AccentHover = 1.000,
		BadgeBg = 1.000,
		BadgeShadow = 1.000,
		SidebarBg = 0.860,
		SidebarActive = 0.900,
		SidebarHover = 0.900,
		ContentBg = 0.630,
		GroupBg = 0.706,
		WindowBorder = 0.235,
		Divider = 0.470,
		ControlBg = 0.471,
		ControlHover = 0.471,
		ControlBorder = 0.235,
		SwitchOff = 1.000,
		SwitchOn = 1.000,
		SwitchKnobOff = 1.000,
		SwitchKnobOn = 1.000,
		SliderTrack = 0.290,
		SliderFill = 1.000,
		PrimaryBtn = 0.198,
		PrimaryBtnHover = 0.360,
		ScrollTrack = 0.650,
		ScrollThumb = 0.800,
		ScrollThumbHover = 1.000,
		SelectionBg = 1.000,
		ShadowColor = 0.800,
		PopupBg = 0.820,
		OverlayBg = 0.500,
		TextPrimary = 1.000,
		TextRow = 1.000,
		TextInactive = 1.000,
		TextSecondary = 1.000,
		TextMuted = 0.785,
		CategoryText = 1.000,
		Success = 1.000,
		Warning = 1.000,
		Danger = 1.000,
	},
	Light = {
		Accent = 1.000,
		AccentHover = 1.000,
		BadgeBg = 1.000,
		BadgeShadow = 1.000,
		SidebarBg = 0.700,
		SidebarActive = 1.000,
		SidebarHover = 1.000,
		ContentBg = 0.950,
		GroupBg = 1.000,
		WindowBorder = 1.000,
		Divider = 0.240,
		ControlBg = 1.000,
		ControlHover = 1.000,
		ControlBorder = 1.000,
		SwitchOff = 1.000,
		SwitchOn = 1.000,
		SwitchKnobOff = 1.000,
		SwitchKnobOn = 1.000,
		SliderTrack = 1.000,
		SliderFill = 1.000,
		PrimaryBtn = 0.220,
		PrimaryBtnHover = 0.400,
		ScrollTrack = 1.000,
		ScrollThumb = 1.000,
		ScrollThumbHover = 1.000,
		SelectionBg = 0.350,
		ShadowColor = 0.300,
		PopupBg = 0.785,
		OverlayBg = 0.500,
		TextPrimary = 1.000,
		TextRow = 1.000,
		TextInactive = 1.000,
		TextSecondary = 1.000,
		TextMuted = 1.000,
		CategoryText = 0.900,
		Success = 1.000,
		Warning = 1.000,
		Danger = 1.000,
	},
}

Theme.Defaults = Theme.Palettes.Dark
Theme.MenuScalePresets = {
	{ Label = "Auto", Value = 1.0 },
	{ Label = "75%", Value = 0.75 },
	{ Label = "100%", Value = 1.0 },
	{ Label = "125%", Value = 1.25 },
	{ Label = "150%", Value = 1.5 },
	{ Label = "175%", Value = 1.75 },
	{ Label = "200%", Value = 2.0 },
}
Theme.WindowsScalePresets = {
	{ Label = "Auto", Value = 1.0 },
	{ Label = "100%", Value = 1.0 },
	{ Label = "125%", Value = 1.25 },
	{ Label = "150%", Value = 1.5 },
	{ Label = "175%", Value = 1.75 },
	{ Label = "200%", Value = 2.0 },
}
local okBuilder = pcall(function()
	return Enum.Font.BuilderSansMedium
end)
Theme.RegularFont = okBuilder and Enum.Font.BuilderSans or Enum.Font.SourceSans
Theme.Font = okBuilder and Enum.Font.BuilderSansMedium or Enum.Font.SourceSansSemibold
Theme.BoldFont = okBuilder and Enum.Font.BuilderSansBold or Enum.Font.SourceSansBold
Theme.MonoFont = Enum.Font.Code
Theme.TitleSize = 14
Theme.TextSize = 13
Theme.SmallTextSize = 12
Theme.PickerTextSize = 12
Theme.SubTextSize = 11
Theme.HeadingSize = 10
Theme.BrandSubSize = 8

function Theme.New(overrides, mode, badgeOpts, scale, windowsScale)
	local modeName = (tostring(mode or "Dark"):lower() == "light") and "Light" or "Dark"
	local base = Theme.Palettes[modeName]
	local baseAlphas = Theme.Alphas[modeName]
	local colors = {}
	local alphas = {}
	for k, v in pairs(base) do
		colors[k] = v
		alphas[k] = baseAlphas[k] ~= nil and baseAlphas[k] or 1
	end
	local custom = {}
	if type(overrides) == "table" then
		for k, v in pairs(overrides) do
			if typeof(v) == "Color3" then
				colors[k] = v
				custom[k] = v
			end
		end
		if typeof(overrides.Accent) == "Color3" then
			if typeof(overrides.AccentHover) ~= "Color3" then
				colors.AccentHover = overrides.Accent
				custom.AccentHover = overrides.Accent
			end
			if typeof(overrides.SwitchOn) ~= "Color3" then
				colors.SwitchOn = overrides.Accent
				custom.SwitchOn = overrides.Accent
			end
			if typeof(overrides.SliderFill) ~= "Color3" then
				colors.SliderFill = overrides.Accent
				custom.SliderFill = overrides.Accent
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

	local resolvedScale = math.clamp(tonumber(scale) or 1, 0.5, 2.0)
	local menuScaleIndex = 0
	if scale ~= nil then
		for i = 2, #Theme.MenuScalePresets do
			if math.abs(resolvedScale - Theme.MenuScalePresets[i].Value) < 0.01 then
				menuScaleIndex = i - 1
				break
			end
		end
	end

	local resolvedWinScale = math.clamp(tonumber(windowsScale) or 1, 0.75, 2.0)
	local windowsScaleIndex = 0
	if windowsScale ~= nil then
		for i = 2, #Theme.WindowsScalePresets do
			if math.abs(resolvedWinScale - Theme.WindowsScalePresets[i].Value) < 0.01 then
				windowsScaleIndex = i - 1
				break
			end
		end
	end

	return setmetatable({
		Mode = modeName,
		Scale = resolvedScale,
		MenuScaleIndex = menuScaleIndex,
		WindowsScale = resolvedWinScale,
		WindowsScaleIndex = windowsScaleIndex,
		Colors = colors,
		Alphas = alphas,
		Badge = badge,
		_customOverrides = custom,
		_bindings = {},
		_alphaBindings = {},
		_callbacks = {},
		_badgeCallbacks = {},
		_scaleCallbacks = {},
		_windowsScaleCallbacks = {},
		_transitionId = 0,
	}, Theme)
end

function Theme:Get(key)
	return self.Colors[key] or Theme.Defaults.TextPrimary
end

function Theme:GetAlpha(key)
	local a = self.Alphas and self.Alphas[key]
	if a ~= nil then
		return a
	end
	local modeAlphas = Theme.Alphas[self.Mode] or Theme.Alphas.Dark
	return modeAlphas[key] or 1
end

function Theme:GetTransparency(key, mult)
	local m = tonumber(mult) or 1
	return math.clamp(1 - self:GetAlpha(key) * m, 0, 1)
end

function Theme:BindTransparency(instance, prop, key, mult)
	local m = tonumber(mult) or 1
	instance[prop] = self:GetTransparency(key, m)
	for _, entry in ipairs(self._alphaBindings) do
		if entry.Instance == instance and entry.Property == prop then
			entry.Key = key
			entry.Mult = m
			return
		end
	end
	table.insert(self._alphaBindings, {
		Instance = instance,
		Property = prop,
		Key = key,
		Mult = m,
	})
end

function Theme:GetBadge()
	return {
		Visible = self.Badge.Visible,
		Text = self.Badge.Text,
		AboutText = self.Badge.AboutText,
		BgColor = self.Badge.BgColor or self:Get("BadgeBg"),
		TextColor = self.Badge.TextColor or self:Get("TextPrimary"),
		AccentColor = self.Badge.AccentColor or self:Get("BadgeShadow"),
		HasCustomBg = self.Badge.BgColor ~= nil,
		HasCustomText = self.Badge.TextColor ~= nil,
		HasCustomAccent = self.Badge.AccentColor ~= nil,
	}
end

function Theme:ResetBadge()
	self.Badge.Visible = true
	self.Badge.Text = "NC"
	self.Badge.AboutText = "Valkyrie Nocturne"
	self.Badge.BgColor = nil
	self.Badge.TextColor = nil
	self.Badge.AccentColor = nil
	local snapshot = self:GetBadge()
	for _, fn in ipairs(self._badgeCallbacks) do
		pcall(fn, snapshot)
	end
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

function Theme:GetMenuScaleIndex()
	return self.MenuScaleIndex or 0
end

function Theme:SetMenuScaleIndex(idx)
	local clamped = math.clamp(math.floor(tonumber(idx) or 0), 0, #Theme.MenuScalePresets - 1)
	self.MenuScaleIndex = clamped
	local nextScale = Theme.MenuScalePresets[clamped + 1].Value
	if math.abs(nextScale - self.Scale) >= 0.001 then
		self.Scale = nextScale
	end
	for _, fn in ipairs(self._scaleCallbacks) do
		pcall(fn, self.Scale, clamped)
	end
end

function Theme:SetScale(scale)
	local nextScale = math.clamp(tonumber(scale) or 1, 0.5, 2.0)
	self.MenuScaleIndex = 0
	for i = 2, #Theme.MenuScalePresets do
		if math.abs(nextScale - Theme.MenuScalePresets[i].Value) < 0.01 then
			self.MenuScaleIndex = i - 1
			break
		end
	end
	if math.abs(nextScale - self.Scale) < 0.001 then
		return
	end
	self.Scale = nextScale
	for _, fn in ipairs(self._scaleCallbacks) do
		pcall(fn, nextScale, self.MenuScaleIndex)
	end
end

function Theme:OnScaleChanged(fn)
	table.insert(self._scaleCallbacks, fn)
end

function Theme:GetWindowsScale()
	return self.WindowsScale
end

function Theme:GetWindowsScaleIndex()
	return self.WindowsScaleIndex or 0
end

function Theme:SetWindowsScaleIndex(idx)
	local clamped = math.clamp(math.floor(tonumber(idx) or 0), 0, #Theme.WindowsScalePresets - 1)
	self.WindowsScaleIndex = clamped
	local nextScale = Theme.WindowsScalePresets[clamped + 1].Value
	if math.abs(nextScale - self.WindowsScale) >= 0.001 then
		self.WindowsScale = nextScale
	end
	for _, fn in ipairs(self._windowsScaleCallbacks) do
		pcall(fn, self.WindowsScale, clamped)
	end
end

function Theme:SetWindowsScale(scale)
	local nextScale = math.clamp(tonumber(scale) or 1, 0.75, 2.0)
	self.WindowsScaleIndex = 0
	for i = 2, #Theme.WindowsScalePresets do
		if math.abs(nextScale - Theme.WindowsScalePresets[i].Value) < 0.01 then
			self.WindowsScaleIndex = i - 1
			break
		end
	end
	if math.abs(nextScale - self.WindowsScale) < 0.001 then
		return
	end
	self.WindowsScale = nextScale
	for _, fn in ipairs(self._windowsScaleCallbacks) do
		pcall(fn, nextScale, self.WindowsScaleIndex)
	end
end

function Theme:OnWindowsScaleChanged(fn)
	table.insert(self._windowsScaleCallbacks, fn)
end

function Theme:Bind(instance, prop, key)
	instance[prop] = self:Get(key)
	for _, entry in ipairs(self._bindings) do
		if entry.Instance == instance and entry.Property == prop then
			entry.Key = key
			return
		end
	end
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
	for i = #self._alphaBindings, 1, -1 do
		local entry = self._alphaBindings[i]
		if entry.Instance and entry.Instance.Parent then
			local nextAlpha = self.Alphas[entry.Key]
			if nextAlpha ~= nil then
				entry.Instance[entry.Property] = math.clamp(1 - nextAlpha * entry.Mult, 0, 1)
			end
		else
			table.remove(self._alphaBindings, i)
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
	local baseAlphas = Theme.Alphas[modeName]
	local fromColors = {}
	local toColors = {}
	local fromAlphas = {}
	local toAlphas = {}
	for k, v in pairs(base) do
		fromColors[k] = self.Colors[k] or v
		toColors[k] = (self._customOverrides[k] ~= nil) and self._customOverrides[k] or v
		fromAlphas[k] = self.Alphas[k] ~= nil and self.Alphas[k] or (baseAlphas[k] or 1)
		toAlphas[k] = baseAlphas[k] ~= nil and baseAlphas[k] or 1
	end

	if instant then
		for k, v in pairs(toColors) do
			self.Colors[k] = v
			self.Alphas[k] = toAlphas[k]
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
			self.Alphas[k] = toAlphas[k]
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
			local srcA = fromAlphas[k] or 1
			local dstA = toAlphas[k] or 1
			self.Alphas[k] = srcA + (dstA - srcA) * ease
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
	if key == "Accent" then
		self.Colors.AccentHover = color
		self._customOverrides.AccentHover = color
		self.Colors.SwitchOn = color
		self._customOverrides.SwitchOn = color
		self.Colors.SliderFill = color
		self._customOverrides.SliderFill = color
	end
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
