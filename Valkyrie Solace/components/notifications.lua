local Notifications = {}
Notifications.__index = Notifications

function Notifications.New(ctx, window)
	local utils = ctx.Utils
	local holder = utils.Create("Frame", {
		Name = "NotificationHolder",
		Position = UDim2.new(1, -18, 1, -18),
		AnchorPoint = Vector2.new(1, 1),
		Size = UDim2.fromOffset(290, 420),
		BackgroundTransparency = 1,
		ZIndex = 300,
		Parent = window.ScreenGui,
	})

	utils.Create("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Bottom,
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
		Padding = UDim.new(0, 8),
		Parent = holder,
	})

	return setmetatable({
		Ctx = ctx,
		Holder = holder,
		_counter = 0,
	}, Notifications)
end

function Notifications:Notify(opts)
	if type(opts) == "string" then
		opts = { Content = opts }
	end
	opts = opts or {}

	local utils = self.Ctx.Utils
	local theme = self.Ctx.Theme

	local title = opts.Title or "Valkyrie Solace"
	local content = opts.Content or opts.Text or ""
	local duration = opts.Duration or 3.5
	local kind = opts.Type or "Info"

	local badgeColor = theme:Get("Accent")
	if kind == "Success" then
		badgeColor = theme:Get("Success")
	elseif kind == "Warning" then
		badgeColor = theme:Get("Warning")
	elseif kind == "Danger" or kind == "Error" then
		badgeColor = theme:Get("Danger")
	end

	self._counter += 1
	local msgBounds = utils.GetTextSize(content, theme.Font, theme.SmallTextSize, 240)
	local boxH = 30 + math.max(14, math.ceil(msgBounds.Y)) + 12

	local card = utils.Create("Frame", {
		Name = "Notif_" .. tostring(self._counter),
		Size = UDim2.fromOffset(280, boxH),
		BorderSizePixel = 0,
		LayoutOrder = self._counter,
		ZIndex = 301,
		Parent = self.Holder,
	})
	utils.AddCorner(card, 12)
	local stroke = utils.AddStroke(card, theme:Get("CardBorder"), 1, 0)
	theme:Bind(stroke, "Color", "CardBorder")
	theme:Bind(card, "BackgroundColor3", "CardBg")

	local pillDot = utils.Create("Frame", {
		Position = UDim2.fromOffset(12, 12),
		Size = UDim2.fromOffset(8, 8),
		BackgroundColor3 = badgeColor,
		BorderSizePixel = 0,
		ZIndex = 302,
		Parent = card,
	})
	utils.AddCorner(pillDot, 999)
	if kind == "Info" then
		theme:Bind(pillDot, "BackgroundColor3", "Accent")
	end

	local titleLbl = utils.Create("TextLabel", {
		Position = UDim2.fromOffset(26, 8),
		Size = UDim2.new(1, -38, 0, 16),
		BackgroundTransparency = 1,
		Font = theme.BoldFont,
		TextSize = 13,
		Text = tostring(title),
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 302,
		Parent = card,
	})
	theme:Bind(titleLbl, "TextColor3", "TextPrimary")

	local bodyLbl = utils.Create("TextLabel", {
		Position = UDim2.fromOffset(26, 26),
		Size = UDim2.new(1, -38, 1, -36),
		BackgroundTransparency = 1,
		Font = theme.Font,
		TextSize = 12,
		Text = tostring(content),
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		ZIndex = 302,
		Parent = card,
	})
	theme:Bind(bodyLbl, "TextColor3", "TextSecondary")

	local track = utils.Create("Frame", {
		Position = UDim2.new(0, 12, 1, -6),
		Size = UDim2.new(1, -24, 0, 2),
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 302,
		Parent = card,
	})
	utils.AddCorner(track, 999)
	theme:Bind(track, "BackgroundColor3", "ControlBg")

	local progress = utils.Create("Frame", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundColor3 = badgeColor,
		BorderSizePixel = 0,
		ZIndex = 303,
		Parent = track,
	})
	utils.AddCorner(progress, 999)
	if kind == "Info" then
		theme:Bind(progress, "BackgroundColor3", "Accent")
	end

	utils.Tween(
		progress,
		TweenInfo.new(duration, Enum.EasingStyle.Linear),
		{ Size = UDim2.new(0, 0, 1, 0) }
	)

	task.delay(duration, function()
		if card and card.Parent then
			card:Destroy()
		end
	end)
end

return Notifications

