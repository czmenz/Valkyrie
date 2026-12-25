local Loading = {}
Loading.__index = Loading

function Loading.New(utils, theme, opts)
	opts = opts or {}
	local maid = utils.NewMaid()
	local guiParent = utils.GetGuiParent()

	local title = tostring(opts.Title or "Nocturne")
	local badgeText = tostring(opts.BadgeText or "NC")

	local screenGui = utils.Create("ScreenGui", {
		Name = "ValkyrieNocturneLoading_" .. tostring(math.random(1000, 9999)),
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = 1000,
		Parent = guiParent,
	})
	maid:Add(screenGui)

	local card = utils.Create("Frame", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 18, 0, 50),
		Size = UDim2.fromOffset(324, 72),
		BackgroundColor3 = theme:Get("OverlayBg"),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 10,
		Parent = screenGui,
	})
	utils.AddCorner(card, 10)
	local cardStroke = utils.AddStroke(card, theme:Get("WindowBorder"), 1, 1)

	local badge = utils.Create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 12, 0.5, -2),
		Size = UDim2.fromOffset(34, 34),
		BackgroundColor3 = theme:Get("BadgeBg"),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 11,
		Parent = card,
	})
	utils.AddCorner(badge, 7)

	local badgeShadow = utils.Create("TextLabel", {
		Position = UDim2.fromOffset(-1, 1),
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Font = theme.BoldFont,
		TextSize = 14,
		Text = badgeText,
		TextColor3 = theme:Get("BadgeShadow"),
		TextTransparency = 1,
		ZIndex = 12,
		Parent = badge,
	})

	local badgeFront = utils.Create("TextLabel", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Font = theme.BoldFont,
		TextSize = 14,
		Text = badgeText,
		TextColor3 = theme:Get("TextPrimary"),
		TextTransparency = 1,
		ZIndex = 13,
		Parent = badge,
	})

	local titleLbl = utils.Create("TextLabel", {
		Position = UDim2.fromOffset(56, 12),
		Size = UDim2.new(1, -118, 0, 18),
		BackgroundTransparency = 1,
		Font = theme.BoldFont,
		TextSize = 14,
		Text = title,
		TextColor3 = theme:Get("TextPrimary"),
		TextTransparency = 1,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 11,
		Parent = card,
	})

	local pctLbl = utils.Create("TextLabel", {
		Position = UDim2.new(1, -62, 0, 12),
		Size = UDim2.fromOffset(48, 18),
		BackgroundTransparency = 1,
		Font = theme.MonoFont,
		TextSize = 12,
		Text = "0%",
		TextColor3 = theme:Get("Accent"),
		TextTransparency = 1,
		TextXAlignment = Enum.TextXAlignment.Right,
		ZIndex = 11,
		Parent = card,
	})

	local stepLbl = utils.Create("TextLabel", {
		Position = UDim2.fromOffset(56, 31),
		Size = UDim2.new(1, -70, 0, 16),
		BackgroundTransparency = 1,
		Font = theme.Font,
		TextSize = 12,
		Text = tostring(opts.InitialText or "Preparing modules..."),
		TextColor3 = theme:Get("TextSecondary"),
		TextTransparency = 1,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 11,
		Parent = card,
	})

	local track = utils.Create("Frame", {
		Position = UDim2.new(0, 12, 1, -7),
		Size = UDim2.new(1, -24, 0, 3),
		BackgroundColor3 = theme:Get("SliderTrack"),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 11,
		Parent = card,
	})
	utils.AddCorner(track, 999)

	local fill = utils.Create("Frame", {
		Size = UDim2.new(0, 0, 1, 0),
		BackgroundColor3 = theme:Get("Accent"),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 12,
		Parent = track,
	})
	utils.AddCorner(fill, 999)

	local showInfo = TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	utils.Tween(card, showInfo, { Position = UDim2.new(1, -18, 0, 50), BackgroundTransparency = 0.12 })
	utils.Tween(cardStroke, showInfo, { Transparency = 0.7 })
	utils.Tween(badge, showInfo, { BackgroundTransparency = 0 })
	utils.Tween(badgeShadow, showInfo, { TextTransparency = 0 })
	utils.Tween(badgeFront, showInfo, { TextTransparency = 0 })
	utils.Tween(titleLbl, showInfo, { TextTransparency = 0 })
	utils.Tween(pctLbl, showInfo, { TextTransparency = 0 })
	utils.Tween(stepLbl, showInfo, { TextTransparency = 0 })
	utils.Tween(track, showInfo, { BackgroundTransparency = 0.6 })
	utils.Tween(fill, showInfo, { BackgroundTransparency = 0 })

	return setmetatable({
		Utils = utils,
		Theme = theme,
		Maid = maid,
		Card = card,
		Stroke = cardStroke,
		Badge = badge,
		BadgeShadow = badgeShadow,
		BadgeFront = badgeFront,
		TitleLabel = titleLbl,
		PctLabel = pctLbl,
		StepLabel = stepLbl,
		Track = track,
		Fill = fill,
		Closed = false,
	}, Loading)
end

function Loading:SetProgress(alpha, text)
	if self.Closed then
		return
	end
	local clamped = math.clamp(alpha or 0, 0, 1)
	if text ~= nil then
		self.StepLabel.Text = tostring(text)
	end
	self.PctLabel.Text = tostring(math.round(clamped * 100)) .. "%"
	self.Utils.Tween(
		self.Fill,
		TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ Size = UDim2.new(clamped, 0, 1, 0) }
	)
end

function Loading:RunSteps(steps, totalDuration)
	if type(steps) ~= "table" or #steps == 0 then
		return
	end
	local total = #steps
	local defaultWait = math.max(0.15, (totalDuration or 3.0) / total)

	for idx, entry in ipairs(steps) do
		local label = type(entry) == "table" and (entry.Text or entry.Label) or tostring(entry)
		local dur = type(entry) == "table" and tonumber(entry.Duration) or defaultWait
		local taskFn = type(entry) == "table" and entry.Task or nil

		self:SetProgress((idx - 0.35) / total, label)
		if type(taskFn) == "function" then
			pcall(taskFn)
		end
		task.wait(dur * 0.65)
		self:SetProgress(idx / total, label)
		task.wait(dur * 0.35)
	end
end

function Loading:Finish()
	if self.Closed then
		return
	end
	self.Closed = true
	task.wait(0.12)
	local hideInfo = TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
	self.Utils.Tween(self.Card, hideInfo, { Position = UDim2.new(1, 24, 0, 50), BackgroundTransparency = 1 })
	self.Utils.Tween(self.Stroke, hideInfo, { Transparency = 1 })
	self.Utils.Tween(self.Badge, hideInfo, { BackgroundTransparency = 1 })
	self.Utils.Tween(self.BadgeShadow, hideInfo, { TextTransparency = 1 })
	self.Utils.Tween(self.BadgeFront, hideInfo, { TextTransparency = 1 })
	self.Utils.Tween(self.TitleLabel, hideInfo, { TextTransparency = 1 })
	self.Utils.Tween(self.PctLabel, hideInfo, { TextTransparency = 1 })
	self.Utils.Tween(self.StepLabel, hideInfo, { TextTransparency = 1 })
	self.Utils.Tween(self.Track, hideInfo, { BackgroundTransparency = 1 })
	self.Utils.Tween(self.Fill, hideInfo, { BackgroundTransparency = 1 })
	task.wait(0.22)
	self.Maid:Cleanup()
end

return Loading
