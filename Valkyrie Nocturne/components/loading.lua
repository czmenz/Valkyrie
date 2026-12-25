local Loading = {}
Loading.__index = Loading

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

function Loading.New(utils, theme, opts)
	opts = opts or {}
	local maid = utils.NewMaid()
	local guiParent = utils.GetGuiParent()

	local title = tostring(opts.Title or "Nocturne")
	local badgeState = theme:GetBadge()
	local showBadge = badgeState.Visible
	if opts.ShowBadge ~= nil then
		showBadge = opts.ShowBadge == true
	end
	local badgeText = opts.BadgeText ~= nil and tostring(opts.BadgeText) or badgeState.Text

	local screenGui = utils.Create("ScreenGui", {
		Name = "ValkyrieNocturneLoading_" .. tostring(math.random(1000, 9999)),
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = 1000,
		Parent = guiParent,
	})
	maid:Add(screenGui)

	local wrap = utils.Create("Frame", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 330, 0, 50),
		Size = UDim2.fromOffset(310, 66),
		BackgroundTransparency = 1,
		ZIndex = 10,
		Parent = screenGui,
	})
	local wrapScale = utils.Create("UIScale", {
		Scale = theme:GetScale(),
		Parent = wrap,
	})
	theme:OnScaleChanged(function(s)
		if wrapScale.Parent then
			wrapScale.Scale = s
		end
	end)

	local accent = theme:Get("Accent")
	local fillCol, innerCol, outerCol = computeStartupColors(accent, theme:Get("OverlayBg"))
	local haloOuter = utils.Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, 30, 1, 30),
		BackgroundColor3 = outerCol,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 8,
		Parent = wrap,
	})
	utils.AddCorner(haloOuter, 39)

	local haloInner = utils.Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, 12, 1, 12),
		BackgroundColor3 = outerCol,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 9,
		Parent = wrap,
	})
	utils.AddCorner(haloInner, 30)

	local card = utils.Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = fillCol,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 10,
		Parent = wrap,
	})
	utils.AddCorner(card, 24)
	local cardStroke = utils.AddStroke(card, innerCol, 1.35, 1)

	utils.Create("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, fillCol:Lerp(innerCol, 0.35)),
			ColorSequenceKeypoint.new(1, fillCol),
		}),
		Parent = card,
	})

	local tile = utils.Create("Frame", {
		Position = UDim2.fromOffset(14, 12),
		Size = UDim2.fromOffset(42, 42),
		BackgroundColor3 = badgeState.BgColor,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Visible = showBadge,
		ZIndex = 11,
		Parent = card,
	})
	utils.AddCorner(tile, 12)

	local badgeShadow = utils.Create("TextLabel", {
		Position = UDim2.fromOffset(-1, 1),
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Font = theme.BoldFont,
		TextSize = 16,
		Text = badgeText,
		TextColor3 = badgeState.AccentColor,
		TextTransparency = 1,
		ZIndex = 12,
		Parent = tile,
	})

	local badgeFront = utils.Create("TextLabel", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Font = theme.BoldFont,
		TextSize = 16,
		Text = badgeText,
		TextColor3 = badgeState.TextColor,
		TextTransparency = 1,
		ZIndex = 13,
		Parent = tile,
	})

	local textLeft = showBadge and 70 or 18
	local titleLbl = utils.Create("TextLabel", {
		Position = UDim2.fromOffset(textLeft, 12),
		Size = UDim2.new(1, -(textLeft + 68), 0, 18),
		BackgroundTransparency = 1,
		Font = theme.BoldFont,
		TextSize = theme.TitleSize,
		Text = title,
		TextColor3 = theme:Get("TextPrimary"),
		TextTransparency = 1,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 11,
		Parent = card,
	})

	local counterLbl = utils.Create("TextLabel", {
		Position = UDim2.new(1, -72, 0, 12),
		Size = UDim2.fromOffset(56, 18),
		BackgroundTransparency = 1,
		Font = theme.RegularFont,
		TextSize = theme.TextSize,
		Text = "1 of 1",
		TextColor3 = theme:Get("TextSecondary"),
		TextTransparency = 1,
		TextXAlignment = Enum.TextXAlignment.Right,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 11,
		Parent = card,
	})

	local stepLbl = utils.Create("TextLabel", {
		Position = UDim2.fromOffset(textLeft, 33),
		Size = UDim2.new(1, -(textLeft + 14), 0, 18),
		BackgroundTransparency = 1,
		Font = theme.RegularFont,
		TextSize = theme.TextSize,
		Text = tostring(opts.InitialText or "Initialization in progress"),
		TextColor3 = theme:Get("TextSecondary"),
		TextTransparency = 1,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 11,
		Parent = card,
	})

	local showInfo = TweenInfo.new(0.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)
	utils.Tween(wrap, showInfo, { Position = UDim2.new(1, -10, 0, 10) })
	utils.Tween(haloOuter, showInfo, { BackgroundTransparency = 0.92 })
	utils.Tween(haloInner, showInfo, { BackgroundTransparency = 0.84 })
	utils.Tween(card, showInfo, { BackgroundTransparency = 0.40 })
	utils.Tween(cardStroke, showInfo, { Transparency = 0.65 })
	utils.Tween(tile, showInfo, { BackgroundTransparency = 0.25 })
	utils.Tween(badgeShadow, showInfo, { TextTransparency = 0 })
	utils.Tween(badgeFront, showInfo, { TextTransparency = 0 })
	utils.Tween(titleLbl, showInfo, { TextTransparency = 0.20 })
	utils.Tween(counterLbl, showInfo, { TextTransparency = 0.20 })
	utils.Tween(stepLbl, showInfo, { TextTransparency = 0 })

	local startClock = os.clock()
	local runService = utils.Services and utils.Services.RunService
	if runService then
		maid:Connect(runService.RenderStepped, function()
			if not haloOuter.Parent then
				return
			end
			local phase = ((os.clock() - startClock) % 1.5) / 1.5 * 6.283185482
			local ox = math.cos(phase) * 4
			local oy = math.sin(phase) * 4
			haloOuter.Position = UDim2.new(0.5, ox, 0.5, oy)
			haloInner.Position = UDim2.new(0.5, ox * 0.5, 0.5, oy * 0.5)
		end)
	end

	local self = setmetatable({
		Utils = utils,
		Theme = theme,
		Maid = maid,
		Wrap = wrap,
		HaloOuter = haloOuter,
		HaloInner = haloInner,
		Card = card,
		Stroke = cardStroke,
		Tile = tile,
		BadgeShadow = badgeShadow,
		BadgeFront = badgeFront,
		TitleLabel = titleLbl,
		CounterLabel = counterLbl,
		StepLabel = stepLbl,
		Closed = false,
	}, Loading)

	local function syncBadge(bState)
		if self.Closed or not tile.Parent then
			return
		end
		local vis = bState.Visible
		tile.Visible = vis
		tile.BackgroundColor3 = bState.BgColor
		badgeShadow.Text = bState.Text
		badgeShadow.TextColor3 = bState.AccentColor
		badgeFront.Text = bState.Text
		badgeFront.TextColor3 = bState.TextColor
		local left = vis and 70 or 18
		titleLbl.Position = UDim2.fromOffset(left, 12)
		titleLbl.Size = UDim2.new(1, -(left + 68), 0, 18)
		stepLbl.Position = UDim2.fromOffset(left, 33)
		stepLbl.Size = UDim2.new(1, -(left + 14), 0, 18)
	end
	theme:OnBadgeChanged(syncBadge)

	return self
end

function Loading:SetStep(current, total, text)
	if self.Closed then
		return
	end
	if text ~= nil then
		self.StepLabel.Text = tostring(text)
	end
	local c = math.max(1, tonumber(current) or 1)
	local t = math.max(c, tonumber(total) or 1)
	self.CounterLabel.Text = tostring(c) .. " of " .. tostring(t)
end

function Loading:SetProgress(alpha, text)
	if self.Closed then
		return
	end
	if text ~= nil then
		self.StepLabel.Text = tostring(text)
	end
	local pct = math.clamp(math.round((alpha or 0) * 10), 0, 10)
	self.CounterLabel.Text = tostring(pct) .. " of 10"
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

		self:SetStep(idx, total, label)
		if type(taskFn) == "function" then
			pcall(taskFn)
		end
		task.wait(dur)
	end
end

function Loading:Finish()
	if self.Closed then
		return
	end
	self.Closed = true
	local hideInfo = TweenInfo.new(0.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)
	self.Utils.Tween(self.Wrap, hideInfo, { Position = UDim2.new(1, 330, 0, 10) })
	self.Utils.Tween(self.HaloOuter, hideInfo, { BackgroundTransparency = 1 })
	self.Utils.Tween(self.HaloInner, hideInfo, { BackgroundTransparency = 1 })
	self.Utils.Tween(self.Card, hideInfo, { BackgroundTransparency = 1 })
	self.Utils.Tween(self.Stroke, hideInfo, { Transparency = 1 })
	self.Utils.Tween(self.Tile, hideInfo, { BackgroundTransparency = 1 })
	self.Utils.Tween(self.BadgeShadow, hideInfo, { TextTransparency = 1 })
	self.Utils.Tween(self.BadgeFront, hideInfo, { TextTransparency = 1 })
	self.Utils.Tween(self.TitleLabel, hideInfo, { TextTransparency = 1 })
	self.Utils.Tween(self.CounterLabel, hideInfo, { TextTransparency = 1 })
	self.Utils.Tween(self.StepLabel, hideInfo, { TextTransparency = 1 })
	task.delay(0.28, function()
		self.Maid:Cleanup()
	end)
end

return Loading
