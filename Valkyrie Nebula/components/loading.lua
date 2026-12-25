local Loading = {}
Loading.__index = Loading

function Loading.New(utils, theme, opts)
	opts = opts or {}
	local maid = utils.NewMaid()
	local guiParent = utils.GetGuiParent()

	local title = tostring(opts.Title or "Nebula")
	local subtitle = tostring(opts.Subtitle or "v1.0")
	local accent = theme:Get("Accent")

	local screenGui = utils.Create("ScreenGui", {
		Name = "ValkyrieNebulaLoading_" .. tostring(math.random(1000, 9999)),
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = 1000,
		Parent = guiParent,
	})
	maid:Add(screenGui)

	local card = utils.Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(360, 146),
		BackgroundColor3 = theme:Get("WindowBg"),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 10,
		Parent = screenGui,
	})
	utils.AddCorner(card, 10)
	local cardStroke = utils.AddStroke(card, theme:Get("WindowBorder"), 1, 1)

	local scale = utils.Create("UIScale", {
		Scale = 0.94,
		Parent = card,
	})

	local topLine = utils.Create("Frame", {
		Size = UDim2.new(1, 0, 0, 2),
		BackgroundColor3 = accent,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 12,
		Parent = card,
	})

	local titleBounds = utils.GetTextBounds(title, 18, theme.BoldFont, 260)
	local titleLbl = utils.Create("TextLabel", {
		Position = UDim2.fromOffset(22, 18),
		Size = UDim2.fromOffset(math.ceil(titleBounds.X) + 8, 22),
		BackgroundTransparency = 1,
		Font = theme.BoldFont,
		TextSize = 18,
		Text = title,
		TextColor3 = theme:Get("TextPrimary"),
		TextTransparency = 1,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 11,
		Parent = card,
	})

	local underlineWidth = math.max(24, math.floor(titleBounds.X * 0.55))
	local brandUnderline = utils.Create("Frame", {
		Position = UDim2.fromOffset(22, 41),
		Size = UDim2.fromOffset(underlineWidth, 2),
		BackgroundColor3 = accent,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 12,
		Parent = card,
	})
	utils.AddCorner(brandUnderline, 1)

	local subLbl = utils.Create("TextLabel", {
		Position = UDim2.new(1, -96, 0, 20),
		Size = UDim2.fromOffset(74, 18),
		BackgroundTransparency = 1,
		Font = theme.Font,
		TextSize = 11,
		Text = subtitle,
		TextColor3 = theme:Get("TextMuted"),
		TextTransparency = 1,
		TextXAlignment = Enum.TextXAlignment.Right,
		ZIndex = 11,
		Parent = card,
	})

	local stepLbl = utils.Create("TextLabel", {
		Position = UDim2.fromOffset(22, 66),
		Size = UDim2.new(1, -92, 0, 18),
		BackgroundTransparency = 1,
		Font = theme.Font,
		TextSize = 12,
		Text = tostring(opts.InitialText or "Preparing environment..."),
		TextColor3 = theme:Get("TextSecondary"),
		TextTransparency = 1,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 11,
		Parent = card,
	})

	local pctLbl = utils.Create("TextLabel", {
		Position = UDim2.new(1, -70, 0, 66),
		Size = UDim2.fromOffset(48, 18),
		BackgroundTransparency = 1,
		Font = theme.MonoFont,
		TextSize = 11,
		Text = "0%",
		TextColor3 = theme:Get("TextMuted"),
		TextTransparency = 1,
		TextXAlignment = Enum.TextXAlignment.Right,
		ZIndex = 11,
		Parent = card,
	})

	local track = utils.Create("Frame", {
		Position = UDim2.fromOffset(22, 96),
		Size = UDim2.new(1, -44, 0, 6),
		BackgroundColor3 = theme:Get("ControlBg"),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 11,
		Parent = card,
	})
	utils.AddCorner(track, 999)

	local fill = utils.Create("Frame", {
		Size = UDim2.new(0, 0, 1, 0),
		BackgroundColor3 = accent,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 12,
		Parent = track,
	})
	utils.AddCorner(fill, 999)

	local footerLbl = utils.Create("TextLabel", {
		Position = UDim2.fromOffset(22, 114),
		Size = UDim2.new(1, -44, 0, 16),
		BackgroundTransparency = 1,
		Font = theme.Font,
		TextSize = 10,
		Text = "Valkyrie Nebula",
		TextColor3 = theme:Get("TextMuted"),
		TextTransparency = 1,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 11,
		Parent = card,
	})

	local showInfo = TweenInfo.new(0.26, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	utils.Tween(card, showInfo, { BackgroundTransparency = 0 })
	utils.Tween(scale, showInfo, { Scale = 1 })
	utils.Tween(cardStroke, showInfo, { Transparency = 0 })
	utils.Tween(topLine, showInfo, { BackgroundTransparency = 0 })
	utils.Tween(brandUnderline, showInfo, { BackgroundTransparency = 0 })
	utils.Tween(titleLbl, showInfo, { TextTransparency = 0 })
	utils.Tween(subLbl, showInfo, { TextTransparency = 0 })
	utils.Tween(stepLbl, showInfo, { TextTransparency = 0 })
	utils.Tween(pctLbl, showInfo, { TextTransparency = 0 })
	utils.Tween(track, showInfo, { BackgroundTransparency = 0 })
	utils.Tween(fill, showInfo, { BackgroundTransparency = 0 })
	utils.Tween(footerLbl, showInfo, { TextTransparency = 0 })

	local self = setmetatable({
		Utils = utils,
		Theme = theme,
		Maid = maid,
		Card = card,
		Scale = scale,
		Stroke = cardStroke,
		TopLine = topLine,
		BrandUnderline = brandUnderline,
		TitleLabel = titleLbl,
		SubLabel = subLbl,
		StepLabel = stepLbl,
		PctLabel = pctLbl,
		Track = track,
		Fill = fill,
		FooterLabel = footerLbl,
		Closed = false,
	}, Loading)

	return self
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
	task.wait(0.14)
	local hideInfo = TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
	self.Utils.Tween(self.Card, hideInfo, { BackgroundTransparency = 1 })
	self.Utils.Tween(self.Scale, hideInfo, { Scale = 0.94 })
	self.Utils.Tween(self.Stroke, hideInfo, { Transparency = 1 })
	self.Utils.Tween(self.TopLine, hideInfo, { BackgroundTransparency = 1 })
	self.Utils.Tween(self.BrandUnderline, hideInfo, { BackgroundTransparency = 1 })
	self.Utils.Tween(self.TitleLabel, hideInfo, { TextTransparency = 1 })
	self.Utils.Tween(self.SubLabel, hideInfo, { TextTransparency = 1 })
	self.Utils.Tween(self.StepLabel, hideInfo, { TextTransparency = 1 })
	self.Utils.Tween(self.PctLabel, hideInfo, { TextTransparency = 1 })
	self.Utils.Tween(self.Track, hideInfo, { BackgroundTransparency = 1 })
	self.Utils.Tween(self.Fill, hideInfo, { BackgroundTransparency = 1 })
	self.Utils.Tween(self.FooterLabel, hideInfo, { TextTransparency = 1 })
	task.wait(0.24)
	self.Maid:Cleanup()
end

return Loading

