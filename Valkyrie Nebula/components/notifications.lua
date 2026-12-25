local Notifications = {}
Notifications.__index = Notifications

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
		Position = UDim2.new(1, -18, 0, 56),
		Size = UDim2.new(0, 300, 1, -76),
		BackgroundTransparency = 1,
		ZIndex = 120,
		Parent = window.ScreenGui,
	})

	utils.Create("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
		VerticalAlignment = Enum.VerticalAlignment.Top,
		Padding = UDim.new(0, 8),
		Parent = holder,
	})

	return setmetatable({
		Ctx = ctx,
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

	local title = tostring(opts.Title or "Nebula")
	local content = tostring(opts.Content or opts.Text or "")
	local duration = tonumber(opts.Duration) or 3.5
	local kind = string.lower(tostring(opts.Type or "info"))

	local barColor = theme:Get("Accent")
	local iconName = "info"
	if kind == "success" then
		barColor = theme:Get("Success")
		iconName = "check"
	elseif kind == "warning" or kind == "warn" then
		barColor = theme:Get("Warning")
		iconName = "alert-triangle"
	elseif kind == "error" or kind == "danger" then
		barColor = theme:Get("Danger")
		iconName = "x"
	end

	self._order += 1

	local bodyBounds = utils.GetTextBounds(content, 11, theme.Font, 232)
	local cardHeight = math.max(58, (content ~= "" and (34 + math.ceil(bodyBounds.Y) + 12) or 46))

	local wrap = utils.Create("Frame", {
		Size = UDim2.fromOffset(296, cardHeight),
		BackgroundTransparency = 1,
		LayoutOrder = self._order,
		ZIndex = 121,
		Parent = self.Holder,
	})

	local card = utils.Create("Frame", {
		Position = UDim2.fromOffset(48, 0),
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = theme:Get("WindowBg"),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 122,
		Parent = wrap,
	})
	utils.AddCorner(card, 8)
	local stroke = utils.AddStroke(card, theme:Get("WindowBorder"), 1, 1)

	local accentBar = utils.Create("Frame", {
		Position = UDim2.fromOffset(6, 8),
		Size = UDim2.new(0, 3, 1, -16),
		BackgroundColor3 = barColor,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 123,
		Parent = card,
	})
	utils.AddCorner(accentBar, 999)

	local badge = utils.Create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 16, 0.5, -1),
		Size = UDim2.fromOffset(24, 24),
		BackgroundColor3 = barColor,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 123,
		Parent = card,
	})
	utils.AddCorner(badge, 999)

	local badgeIcon = utils.Create("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(13, 13),
		BackgroundTransparency = 1,
		ImageColor3 = barColor,
		ImageTransparency = 1,
		ZIndex = 124,
		Parent = badge,
	})
	bindIcon(self.Ctx, badgeIcon, iconName)

	local titleLbl = utils.Create("TextLabel", {
		Position = UDim2.fromOffset(48, 10),
		Size = UDim2.new(1, -58, 0, 16),
		BackgroundTransparency = 1,
		Font = theme.BoldFont,
		TextSize = 12,
		Text = title,
		TextColor3 = theme:Get("TextPrimary"),
		TextTransparency = 1,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 123,
		Parent = card,
	})

	local bodyLbl = utils.Create("TextLabel", {
		Position = UDim2.fromOffset(48, 27),
		Size = UDim2.new(1, -58, 1, -36),
		BackgroundTransparency = 1,
		Font = theme.Font,
		TextSize = 11,
		Text = content,
		TextColor3 = theme:Get("TextSecondary"),
		TextTransparency = 1,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		ZIndex = 123,
		Parent = card,
	})

	local progTrack = utils.Create("Frame", {
		Position = UDim2.new(0, 10, 1, -4),
		Size = UDim2.new(1, -20, 0, 2),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 124,
		Parent = card,
	})
	utils.AddCorner(progTrack, 999)

	local progFill = utils.Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = barColor,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 125,
		Parent = progTrack,
	})

	local showInfo = TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	utils.Tween(card, showInfo, { Position = UDim2.fromOffset(0, 0), BackgroundTransparency = 0 })
	utils.Tween(stroke, showInfo, { Transparency = 0 })
	utils.Tween(accentBar, showInfo, { BackgroundTransparency = 0 })
	utils.Tween(badge, showInfo, { BackgroundTransparency = 0.85 })
	utils.Tween(badgeIcon, showInfo, { ImageTransparency = 0 })
	utils.Tween(titleLbl, showInfo, { TextTransparency = 0 })
	utils.Tween(bodyLbl, showInfo, { TextTransparency = 0 })
	utils.Tween(progFill, showInfo, { BackgroundTransparency = 0.15 })

	utils.Tween(progFill, TweenInfo.new(duration, Enum.EasingStyle.Linear), { Size = UDim2.new(0, 0, 1, 0) })

	task.delay(duration, function()
		if not wrap.Parent then
			return
		end
		local hideInfo = TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
		utils.Tween(card, hideInfo, { Position = UDim2.fromOffset(48, 0), BackgroundTransparency = 1 })
		utils.Tween(stroke, hideInfo, { Transparency = 1 })
		utils.Tween(accentBar, hideInfo, { BackgroundTransparency = 1 })
		utils.Tween(badge, hideInfo, { BackgroundTransparency = 1 })
		utils.Tween(badgeIcon, hideInfo, { ImageTransparency = 1 })
		utils.Tween(titleLbl, hideInfo, { TextTransparency = 1 })
		utils.Tween(bodyLbl, hideInfo, { TextTransparency = 1 })
		utils.Tween(progFill, hideInfo, { BackgroundTransparency = 1 })
		task.wait(0.22)
		if wrap.Parent then
			wrap:Destroy()
		end
	end)
end

return Notifications

