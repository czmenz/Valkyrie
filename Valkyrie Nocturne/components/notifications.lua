local Notifications = {}
Notifications.__index = Notifications

local function computeStartupColors(accent, bg)
	local ar = math.round(accent.R * 255) / 255
	local ag = math.round(accent.G * 255) / 255
	local ab = math.round(accent.B * 255) / 255
	local quantized = Color3.new(ar, ag, ab)
	local h, sat, high = quantized:ToHSV()
	local lum = 0.299 * bg.R + 0.587 * bg.G + 0.114 * bg.B
	local v = (lum < 0.5) and (0.094 + 2 * lum * 0.144) or (0.92 + 2 * (lum - 0.5) * 0.06)
	local tintSat = (lum < 0.5) and (0.376 + sat * 0.2) or (0.05 + sat * 0.1)
	local fill = Color3.fromHSV(h, math.clamp(tintSat, 0, 1), math.clamp(v, 0, 1))
	local inner = Color3.fromHSV(h, math.clamp(sat * 0.9, 0, 1), math.clamp(high, 0, 1))
	return fill, inner, quantized
end

local function bindIcon(ctx, img, name)
	if ctx.Icons and ctx.Icons.Bind then
		ctx.Icons.Bind(img, name)
	elseif ctx.Icons and ctx.Icons.Get then
		img.Image = ctx.Icons.Get(name)
	end
end

function Notifications.New(ctx, window)
	local utils = ctx.Utils
	local theme = ctx.Theme

	local holder = utils.Create("Frame", {
		Name = "NotificationHolder",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -14, 0, 90),
		Size = UDim2.new(0, 326, 1, -108),
		BackgroundTransparency = 1,
		ZIndex = 120,
		Parent = window.ScreenGui,
	})

	utils.Create("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
		VerticalAlignment = Enum.VerticalAlignment.Top,
		Padding = UDim.new(0, 10),
		Parent = holder,
	})

	return setmetatable({
		Ctx = ctx,
		Window = window,
		Utils = utils,
		Theme = theme,
		Holder = holder,
		_order = 0,
	}, Notifications)
end

function Notifications:Notify(opts)
	opts = opts or {}
	local utils = self.Utils
	local theme = self.Theme

	local wmVisible = self.Window and self.Window.Library and self.Window.Library.Overlays
		and self.Window.Library.Overlays.Watermark
		and self.Window.Library.Overlays.Watermark.Visible
	self.Holder.Position = UDim2.new(1, -14, 0, wmVisible and 90 or 50)

	local title = tostring(opts.Title or "Nocturne")
	local content = tostring(opts.Content or opts.Text or "")
	local duration = tonumber(opts.Duration) or 3.5
	local kind = string.lower(tostring(opts.Type or "info"))

	local accentCol = theme:Get("Accent")
	local iconName = "bell"
	if kind == "success" then
		accentCol = theme:Get("Success")
		iconName = "check"
	elseif kind == "warning" or kind == "warn" then
		accentCol = theme:Get("Warning")
		iconName = "alert-triangle"
	elseif kind == "error" or kind == "danger" then
		accentCol = theme:Get("Danger")
		iconName = "x"
	end

	self._order += 1

	local bodyBounds = utils.GetTextBounds(content, 13, theme.Font, 224)
	local textH = content ~= "" and math.ceil(bodyBounds.Y) or 0
	local cardHeight = content ~= "" and math.max(66, textH + 40) or 66
	local radius = math.min(24, math.floor(cardHeight * 0.5))

	local wrap = utils.Create("Frame", {
		Size = UDim2.fromOffset(310, cardHeight),
		BackgroundTransparency = 1,
		LayoutOrder = self._order,
		ZIndex = 121,
		Parent = self.Holder,
	})

	local slide = utils.Create("Frame", {
		Position = UDim2.fromOffset(340, 0),
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 121,
		Parent = wrap,
	})

	local fillCol, innerCol, outerCol = computeStartupColors(accentCol, theme:Get("OverlayBg"))
	local haloOuter = utils.Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, 30, 1, 30),
		BackgroundColor3 = outerCol,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 121,
		Parent = slide,
	})
	utils.AddCorner(haloOuter, radius + 15)

	local haloInner = utils.Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, 12, 1, 12),
		BackgroundColor3 = outerCol,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 122,
		Parent = slide,
	})
	utils.AddCorner(haloInner, radius + 6)

	local card = utils.Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = fillCol,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 123,
		Parent = slide,
	})
	utils.AddCorner(card, radius)
	local stroke = utils.AddStroke(card, innerCol, 1.25, 1)

	utils.Create("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, fillCol:Lerp(innerCol, 0.35)),
			ColorSequenceKeypoint.new(1, fillCol),
		}),
		Parent = card,
	})

	local tile = utils.Create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 14, 0.5, 0),
		Size = UDim2.fromOffset(42, 42),
		BackgroundColor3 = theme:Get("BadgeBg"),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 124,
		Parent = card,
	})
	utils.AddCorner(tile, 12)

	local badgeIcon = utils.Create("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(18, 18),
		BackgroundTransparency = 1,
		ImageColor3 = accentCol,
		ImageTransparency = 1,
		ZIndex = 125,
		Parent = tile,
	})
	bindIcon(self.Ctx, badgeIcon, iconName)

	local titleLbl = utils.Create("TextLabel", {
		Position = UDim2.fromOffset(70, content ~= "" and 12 or 0),
		Size = content ~= "" and UDim2.new(1, -124, 0, 18) or UDim2.new(1, -86, 1, 0),
		BackgroundTransparency = 1,
		Font = theme.BoldFont,
		TextSize = theme.TitleSize,
		Text = title,
		TextColor3 = theme:Get("TextPrimary"),
		TextTransparency = 1,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 124,
		Parent = card,
	})

	local durLbl = utils.Create("TextLabel", {
		Position = UDim2.new(1, -54, 0, 12),
		Size = UDim2.fromOffset(38, 18),
		BackgroundTransparency = 1,
		Font = theme.RegularFont,
		TextSize = theme.SmallTextSize,
		Text = tostring(math.round(duration * 10) / 10) .. "s",
		TextColor3 = theme:Get("TextSecondary"),
		TextTransparency = 1,
		Visible = content ~= "",
		TextXAlignment = Enum.TextXAlignment.Right,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 124,
		Parent = card,
	})

	local bodyLbl = utils.Create("TextLabel", {
		Position = UDim2.fromOffset(70, 33),
		Size = UDim2.new(1, -86, 1, -43),
		BackgroundTransparency = 1,
		Font = theme.RegularFont,
		TextSize = theme.TextSize,
		Text = content,
		TextColor3 = theme:Get("TextSecondary"),
		TextTransparency = 1,
		TextWrapped = true,
		Visible = content ~= "",
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		ZIndex = 124,
		Parent = card,
	})

	local showInfo = TweenInfo.new(0.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)
	utils.Tween(slide, showInfo, { Position = UDim2.fromOffset(0, 0) })
	utils.Tween(haloOuter, showInfo, { BackgroundTransparency = 0.92 })
	utils.Tween(haloInner, showInfo, { BackgroundTransparency = 0.84 })
	utils.Tween(card, showInfo, { BackgroundTransparency = 0.40 })
	utils.Tween(stroke, showInfo, { Transparency = 0.65 })
	utils.Tween(tile, showInfo, { BackgroundTransparency = 0.25 })
	utils.Tween(badgeIcon, showInfo, { ImageTransparency = 0 })
	utils.Tween(titleLbl, showInfo, { TextTransparency = 0.20 })
	if content ~= "" then
		utils.Tween(durLbl, showInfo, { TextTransparency = 0.20 })
		utils.Tween(bodyLbl, showInfo, { TextTransparency = 0 })
	end

	task.delay(duration, function()
		if not wrap.Parent then
			return
		end
		local hideInfo = TweenInfo.new(0.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)
		utils.Tween(slide, hideInfo, { Position = UDim2.fromOffset(340, 0) })
		utils.Tween(haloOuter, hideInfo, { BackgroundTransparency = 1 })
		utils.Tween(haloInner, hideInfo, { BackgroundTransparency = 1 })
		utils.Tween(card, hideInfo, { BackgroundTransparency = 1 })
		utils.Tween(stroke, hideInfo, { Transparency = 1 })
		utils.Tween(tile, hideInfo, { BackgroundTransparency = 1 })
		utils.Tween(badgeIcon, hideInfo, { ImageTransparency = 1 })
		utils.Tween(titleLbl, hideInfo, { TextTransparency = 1 })
		utils.Tween(durLbl, hideInfo, { TextTransparency = 1 })
		utils.Tween(bodyLbl, hideInfo, { TextTransparency = 1 })

		task.delay(0.24, function()
			if wrap.Parent then
				wrap:Destroy()
			end
		end)
	end)
end

return Notifications
