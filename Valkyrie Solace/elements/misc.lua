local Misc = {}

function Misc.NewSeparator(section, text)
	local ctx = section.Ctx
	local utils = ctx.Utils
	local theme = ctx.Theme

	local hasText = type(text) == "string" and text ~= ""
	local row = utils.Create("Frame", {
		Name = "Separator",
		Size = UDim2.new(1, 0, 0, hasText and 24 or 10),
		BackgroundTransparency = 1,
		LayoutOrder = section:_nextOrder(),
		ZIndex = 4,
		Parent = section.Container,
	})

	local divider = utils.Create("Frame", {
		Position = UDim2.fromOffset(14, 0),
		Size = UDim2.new(1, -14, 0, 1),
		BorderSizePixel = 0,
		ZIndex = 5,
		Parent = row,
	})
	theme:Bind(divider, "BackgroundColor3", "Hairline")

	if hasText then
		local lbl = utils.Create("TextLabel", {
			Position = UDim2.fromOffset(14, 2),
			Size = UDim2.new(1, -28, 1, -2),
			BackgroundTransparency = 1,
			Font = theme.Font,
			TextSize = 11,
			Text = string.upper(text),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Center,
			ZIndex = 5,
			Parent = row,
		})
		theme:Bind(lbl, "TextColor3", "TextMuted")
	end

	section:_registerRow(row, tostring(text or ""), divider)
	return { Row = row }
end

function Misc.NewLabel(section, text, color)
	local ctx = section.Ctx
	local utils = ctx.Utils
	local theme = ctx.Theme

	local row = utils.Create("Frame", {
		Name = "LabelRow",
		Size = UDim2.new(1, 0, 0, 34),
		BackgroundTransparency = 1,
		LayoutOrder = section:_nextOrder(),
		ZIndex = 4,
		Parent = section.Container,
	})

	local divider = utils.Create("Frame", {
		Position = UDim2.fromOffset(14, 0),
		Size = UDim2.new(1, -14, 0, 1),
		BorderSizePixel = 0,
		ZIndex = 5,
		Parent = row,
	})
	theme:Bind(divider, "BackgroundColor3", "Hairline")

	local lbl = utils.Create("TextLabel", {
		Position = UDim2.fromOffset(14, 0),
		Size = UDim2.new(1, -28, 1, 0),
		BackgroundTransparency = 1,
		Font = theme.Font,
		TextSize = theme.TextSize,
		Text = tostring(text or ""),
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 5,
		Parent = row,
	})

	if typeof(color) == "Color3" then
		lbl.TextColor3 = color
	else
		theme:Bind(lbl, "TextColor3", "TextSecondary")
	end

	section:_registerRow(row, tostring(text or ""), divider)

	local obj = { Row = row, Label = lbl }
	function obj:SetText(newText)
		lbl.Text = tostring(newText or "")
	end
	function obj:SetColor(newColor)
		if typeof(newColor) == "Color3" then
			lbl.TextColor3 = newColor
		end
	end
	return obj
end

function Misc.NewInfo(section, opts)
	opts = opts or {}
	local ctx = section.Ctx
	local utils = ctx.Utils
	local function bindIcon(img, name)
		if ctx.Icons and ctx.Icons.Bind then
			ctx.Icons.Bind(img, name)
		elseif ctx.Icons and ctx.Icons.Get then
			img.Image = ctx.Icons.Get(name)
		end
	end
	local theme = ctx.Theme
	local maid = ctx.Maid

	local row, titleLbl, subLbl = section:CreateRowShell(opts)

	local rightHolder = utils.Create("Frame", {
		Position = UDim2.new(1, -14, 0.5, 0),
		AnchorPoint = Vector2.new(1, 0.5),
		Size = UDim2.fromOffset(180, 22),
		BackgroundTransparency = 1,
		ZIndex = 6,
		Parent = row,
	})
	utils.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 6),
		Parent = rightHolder,
	})

	local valLbl = utils.Create("TextLabel", {
		Size = UDim2.fromOffset(130, 20),
		BackgroundTransparency = 1,
		Font = theme.Font,
		TextSize = 12,
		Text = tostring(opts.Value or opts.Label or ""),
		TextXAlignment = Enum.TextXAlignment.Right,
		TextYAlignment = Enum.TextYAlignment.Center,
		LayoutOrder = 1,
		ZIndex = 7,
		Parent = rightHolder,
	})
	theme:Bind(valLbl, "TextColor3", "TextSecondary")

	if opts.Info ~= false then
		local infoBtn = utils.Create("TextButton", {
			Size = UDim2.fromOffset(16, 16),
			BackgroundTransparency = 1,
			Text = "",
			AutoButtonColor = false,
			LayoutOrder = 2,
			ZIndex = 7,
			Parent = rightHolder,
		})
		local infoImg = utils.Create("ImageLabel", {
			Position = UDim2.fromOffset(1, 1),
			Size = UDim2.fromOffset(14, 14),
			BackgroundTransparency = 1,
			ZIndex = 8,
			Parent = infoBtn,
		})
		bindIcon(infoImg, "info")
		theme:Bind(infoImg, "ImageColor3", "TextMuted")

		maid:Connect(infoBtn.MouseEnter, function()
			utils.Tween(infoImg, TweenInfo.new(0.12, Enum.EasingStyle.Quad), { ImageColor3 = theme:Get("Accent") })
		end)
		maid:Connect(infoBtn.MouseLeave, function()
			utils.Tween(infoImg, TweenInfo.new(0.12, Enum.EasingStyle.Quad), { ImageColor3 = theme:Get("TextMuted") })
		end)
		maid:Connect(infoBtn.MouseButton1Click, function()
			if ctx.Notifications then
				ctx.Notifications:Notify({
					Title = tostring(opts.Text or "Info"),
					Content = tostring(opts.InfoText or opts.Subtitle or opts.Value or "Information"),
					Type = "Info",
					Duration = 3,
				})
			end
		end)
	end

	local obj = {
		Row = row,
		TitleLabel = titleLbl,
		SubtitleLabel = subLbl,
		ValueLabel = valLbl,
	}
	function obj:SetText(v)
		valLbl.Text = tostring(v or "")
	end
	return obj
end

function Misc.NewRadio(section, opts)
	opts = opts or {}
	local ctx = section.Ctx
	local utils = ctx.Utils
	local theme = ctx.Theme
	local maid = ctx.Maid

	local text = opts.Text or opts.Name or "Options"
	local flag = opts.Flag or text
	local values = opts.Values or opts.Options or { "Option 1", "Option 2" }
	local default = opts.Default or values[1]
	local callback = opts.Callback

	local row = section:CreateRowShell(opts)

	local rightHolder = utils.Create("Frame", {
		Position = UDim2.new(1, -14, 0.5, 0),
		AnchorPoint = Vector2.new(1, 0.5),
		Size = UDim2.fromOffset(260, 24),
		BackgroundTransparency = 1,
		ZIndex = 6,
		Parent = row,
	})
	utils.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 12),
		Parent = rightHolder,
	})

	local self = setmetatable({
		Section = section,
		Ctx = ctx,
		Row = row,
		Value = default,
		Flag = flag,
		Callback = callback,
		_callbacks = {},
		_items = {},
	}, { __index = {} })

	local function refreshVisuals(animate)
		for val, entry in pairs(self._items) do
			local active = (tostring(self.Value) == tostring(val))
			local targetTransp = active and 0 or 1
			local targetRingBg = active and theme:Get("Accent") or theme:Get("CardBg")
			local targetStroke = active and theme:Get("Accent") or theme:Get("ControlBorder")
			local targetLabel = active and theme:Get("TextPrimary") or theme:Get("TextSecondary")
			local targetDotSize = active and UDim2.fromOffset(6, 6) or UDim2.fromOffset(0, 0)

			if animate then
				local info = TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
				utils.Tween(entry.Ring, info, { BackgroundTransparency = targetTransp, BackgroundColor3 = targetRingBg })
				utils.Tween(entry.Stroke, info, { Color = targetStroke })
				utils.Tween(entry.Label, info, { TextColor3 = targetLabel })
				utils.Tween(entry.Dot, info, { Size = targetDotSize })
			else
				entry.Ring.BackgroundTransparency = targetTransp
				entry.Ring.BackgroundColor3 = targetRingBg
				entry.Stroke.Color = targetStroke
				entry.Label.TextColor3 = targetLabel
				entry.Dot.Size = targetDotSize
			end
		end
	end

	for idx, val in ipairs(values) do
		local optText = tostring(val)
		local tw = math.ceil(utils.GetTextSize(optText, theme.Font, 12).X)
		local itemBtn = utils.Create("TextButton", {
			Size = UDim2.fromOffset(20 + tw, 22),
			BackgroundTransparency = 1,
			Text = "",
			AutoButtonColor = false,
			LayoutOrder = idx,
			ZIndex = 7,
			Parent = rightHolder,
		})

		local ring = utils.Create("Frame", {
			Position = UDim2.fromOffset(0, 4),
			Size = UDim2.fromOffset(14, 14),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 8,
			Parent = itemBtn,
		})
		utils.AddCorner(ring, 999)
		local ringStroke = utils.AddStroke(ring, theme:Get("ControlBorder"), 1.2, 0)

		local dot = utils.Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(0, 0),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BorderSizePixel = 0,
			ZIndex = 9,
			Parent = ring,
		})
		utils.AddCorner(dot, 999)

		local lbl = utils.Create("TextLabel", {
			Position = UDim2.fromOffset(19, 0),
			Size = UDim2.fromOffset(tw, 22),
			BackgroundTransparency = 1,
			Font = theme.Font,
			TextSize = 12,
			Text = optText,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Center,
			ZIndex = 8,
			Parent = itemBtn,
		})

		self._items[optText] = {
			Ring = ring,
			Stroke = ringStroke,
			Dot = dot,
			Label = lbl,
		}

		maid:Connect(itemBtn.MouseButton1Click, function()
			self:Set(val)
		end)
	end

	function self:Set(val, silent)
		self.Value = val
		refreshVisuals(true)
		if not silent then
			utils.SafeCall(self.Callback, val)
			for _, fn in ipairs(self._callbacks) do
				utils.SafeCall(fn, val)
			end
		end
	end

	function self:Get()
		return self.Value
	end

	function self:OnChanged(fn)
		if type(fn) == "function" then
			table.insert(self._callbacks, fn)
		end
		return self
	end

	theme:OnChanged(function()
		refreshVisuals(false)
	end)
	refreshVisuals(false)

	ctx.Config:Register(flag, {
		Type = "Radio",
		IgnoreConfig = opts.IgnoreConfig,
		Get = function()
			return self.Value
		end,
		Set = function(v)
			self:Set(v)
		end,
	})

	if ctx.Library and ctx.Library.Options then
		ctx.Library.Options[flag] = self
	end

	return self
end

return Misc
