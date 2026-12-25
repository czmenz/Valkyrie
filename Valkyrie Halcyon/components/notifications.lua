-- Valkyrie Halcyon | components/notifications.lua
-- Stacked sharp-bordered toast notifications matching the Halcyon theme

local Notifications = {}
Notifications.__index = Notifications

function Notifications.New(ctx, window)
	local utils = ctx.Utils
	local holder = utils.Create("Frame", {
		Name = "NotificationHolder",
		Position = UDim2.new(1, -16, 1, -16),
		AnchorPoint = Vector2.new(1, 1),
		Size = UDim2.fromOffset(270, 420),
		BackgroundTransparency = 1,
		ZIndex = 300,
		Parent = window.ScreenGui,
	})

	utils.Create("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Bottom,
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
		Padding = UDim.new(0, 6),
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

	local title = opts.Title or "Valkyrie Halcyon"
	local content = opts.Content or opts.Text or ""
	local duration = opts.Duration or 3.5
	local kind = opts.Type or "Info"

	local stripeColor = theme:Get("Accent")
	if kind == "Success" then
		stripeColor = theme:Get("Success")
	elseif kind == "Warning" then
		stripeColor = theme:Get("Warning")
	elseif kind == "Danger" or kind == "Error" then
		stripeColor = theme:Get("Danger")
	end

	self._counter += 1
	local msgBounds = utils.GetTextSize(content, theme.Font, theme.SmallTextSize, 240)
	local boxH = 26 + math.max(14, math.ceil(msgBounds.Y)) + 8

	local outer = utils.Create("Frame", {
		Name = "Notif_" .. tostring(self._counter),
		Size = UDim2.fromOffset(260, boxH),
		BorderSizePixel = 0,
		LayoutOrder = self._counter,
		ZIndex = 301,
		Parent = self.Holder,
	})
	theme:Bind(outer, "BackgroundColor3", "OuterBorder")

	local border = utils.Create("Frame", {
		Position = UDim2.fromOffset(1, 1),
		Size = UDim2.new(1, -2, 1, -2),
		BorderSizePixel = 0,
		ZIndex = 302,
		Parent = outer,
	})
	theme:Bind(border, "BackgroundColor3", "InnerBorder")

	local body = utils.Create("Frame", {
		Position = UDim2.fromOffset(1, 1),
		Size = UDim2.new(1, -2, 1, -2),
		BorderSizePixel = 0,
		ZIndex = 303,
		Parent = border,
	})
	theme:Bind(body, "BackgroundColor3", "WindowBg")

	local leftStripe = utils.Create("Frame", {
		Size = UDim2.new(0, 2, 1, 0),
		BackgroundColor3 = stripeColor,
		BorderSizePixel = 0,
		ZIndex = 304,
		Parent = body,
	})
	if kind == "Info" then
		theme:Bind(leftStripe, "BackgroundColor3", "Accent")
	end

	local titleLbl = utils.Create("TextLabel", {
		Position = UDim2.fromOffset(8, 4),
		Size = UDim2.new(1, -14, 0, 14),
		BackgroundTransparency = 1,
		Font = theme.Font,
		TextSize = theme.TextSize,
		Text = tostring(title),
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 304,
		Parent = body,
	})
	theme:Bind(titleLbl, "TextColor3", "TextPrimary")

	local bodyLbl = utils.Create("TextLabel", {
		Position = UDim2.fromOffset(8, 20),
		Size = UDim2.new(1, -14, 1, -26),
		BackgroundTransparency = 1,
		Font = theme.Font,
		TextSize = theme.SmallTextSize,
		Text = tostring(content),
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		ZIndex = 304,
		Parent = body,
	})
	theme:Bind(bodyLbl, "TextColor3", "TextSecondary")

	local progress = utils.Create("Frame", {
		Position = UDim2.new(0, 2, 1, -1),
		Size = UDim2.new(1, -2, 0, 1),
		BackgroundColor3 = stripeColor,
		BorderSizePixel = 0,
		ZIndex = 304,
		Parent = body,
	})
	if kind == "Info" then
		theme:Bind(progress, "BackgroundColor3", "Accent")
	end

	utils.Tween(
		progress,
		TweenInfo.new(duration, Enum.EasingStyle.Linear),
		{ Size = UDim2.new(0, 0, 0, 1) }
	)

	task.delay(duration, function()
		if outer and outer.Parent then
			outer:Destroy()
		end
	end)
end

return Notifications

