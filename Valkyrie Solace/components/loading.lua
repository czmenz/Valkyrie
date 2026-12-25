local Loading = {}
Loading.__index = Loading

function Loading.New(utils, theme, opts)
	opts = opts or {}

	local title = opts.Title or "Valkyrie Solace"
	local subtitle = opts.Subtitle or "v1.0"
	local width = opts.Width or 340
	local height = 104

	local guiParent = utils.GetGuiParent()
	local screenGui = utils.Create("ScreenGui", {
		Name = "ValkyrieSolace_Loading_" .. tostring(math.random(1000, 9999)),
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		IgnoreGuiInset = true,
		DisplayOrder = 150,
		Parent = guiParent,
	})

	local cam = utils.Services.Workspace and utils.Services.Workspace.CurrentCamera
	local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
	local pos = UDim2.fromOffset(
		math.max(20, math.floor((vp.X - width) / 2)),
		math.max(20, math.floor((vp.Y - height) / 2))
	)

	local outerFrame = utils.Create("Frame", {
		Name = "LoadingCard",
		Position = pos,
		Size = UDim2.fromOffset(width, 0),
		BorderSizePixel = 0,
		ClipsDescendants = true,
		BackgroundColor3 = theme:Get("CardBg"),
		Parent = screenGui,
	})
	utils.AddCorner(outerFrame, 12)
	utils.AddStroke(outerFrame, theme:Get("WindowBorder"), 1, 0)

	local body = utils.Create("Frame", {
		Size = UDim2.fromOffset(width, height),
		BackgroundTransparency = 1,
		Parent = outerFrame,
	})

	utils.Create("TextLabel", {
		Position = UDim2.fromOffset(16, 12),
		Size = UDim2.new(1, -100, 0, 18),
		BackgroundTransparency = 1,
		Font = theme.BoldFont,
		TextSize = 14,
		Text = tostring(title),
		TextColor3 = theme:Get("TextPrimary"),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		Parent = body,
	})

	utils.Create("TextLabel", {
		Position = UDim2.new(1, -96, 0, 12),
		Size = UDim2.fromOffset(80, 18),
		BackgroundTransparency = 1,
		Font = theme.Font,
		TextSize = 11,
		Text = tostring(subtitle),
		TextColor3 = theme:Get("TextMuted"),
		TextXAlignment = Enum.TextXAlignment.Right,
		TextYAlignment = Enum.TextYAlignment.Center,
		Parent = body,
	})

	local statusLabel = utils.Create("TextLabel", {
		Position = UDim2.fromOffset(16, 40),
		Size = UDim2.new(1, -72, 0, 16),
		BackgroundTransparency = 1,
		Font = theme.Font,
		TextSize = 12,
		Text = tostring(opts.InitialText or "Loading..."),
		TextColor3 = theme:Get("TextSecondary"),
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		Parent = body,
	})

	local pctLabel = utils.Create("TextLabel", {
		Position = UDim2.new(1, -60, 0, 40),
		Size = UDim2.fromOffset(44, 16),
		BackgroundTransparency = 1,
		Font = theme.BoldFont,
		TextSize = 12,
		Text = "0%",
		TextColor3 = theme:Get("Accent"),
		TextXAlignment = Enum.TextXAlignment.Right,
		TextYAlignment = Enum.TextYAlignment.Center,
		Parent = body,
	})

	local barTrack = utils.Create("Frame", {
		Position = UDim2.fromOffset(16, 62),
		Size = UDim2.new(1, -32, 0, 6),
		BorderSizePixel = 0,
		BackgroundColor3 = theme:Get("SwitchOff"),
		ClipsDescendants = true,
		Parent = body,
	})
	utils.AddCorner(barTrack, 999)

	local barFill = utils.Create("Frame", {
		Size = UDim2.new(0, 0, 1, 0),
		BorderSizePixel = 0,
		BackgroundColor3 = theme:Get("Accent"),
		Parent = barTrack,
	})
	utils.AddCorner(barFill, 999)

	local detailLabel = utils.Create("TextLabel", {
		Position = UDim2.fromOffset(16, 76),
		Size = UDim2.new(1, -32, 0, 15),
		BackgroundTransparency = 1,
		Font = theme.Font,
		TextSize = 11,
		Text = tostring(opts.Detail or "Preparing modules"),
		TextColor3 = theme:Get("TextMuted"),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		Parent = body,
	})

	utils.Tween(outerFrame, TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
		Size = UDim2.fromOffset(width, height),
	})

	return setmetatable({
		Utils = utils,
		Theme = theme,
		ScreenGui = screenGui,
		OuterFrame = outerFrame,
		StatusLabel = statusLabel,
		PctLabel = pctLabel,
		BarFill = barFill,
		DetailLabel = detailLabel,
		Width = width,
		Height = height,
		Closed = false,
	}, Loading)
end

function Loading:SetStatus(text, progress, detail, tweenTime)
	if self.Closed then
		return
	end
	if text ~= nil then
		self.StatusLabel.Text = tostring(text)
	end
	if detail ~= nil then
		self.DetailLabel.Text = tostring(detail)
	end
	if progress ~= nil then
		local pct = self.Utils.Clamp(tonumber(progress) or 0, 0, 1)
		self.PctLabel.Text = tostring(math.floor(pct * 100 + 0.5)) .. "%"
		local duration = tonumber(tweenTime) or 0.25
		self.Utils.Tween(
			self.BarFill,
			TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ Size = UDim2.new(pct, 0, 1, 0) }
		)
	end
end

function Loading:RunSteps(steps, totalDuration)
	if type(steps) ~= "table" or #steps == 0 then
		return
	end

	local count = #steps
	local defaultStepTime = (tonumber(totalDuration) or 3.0) / count

	for idx, entry in ipairs(steps) do
		if self.Closed then
			break
		end
		local stepText = type(entry) == "table" and (entry.Text or entry.Label) or tostring(entry)
		local stepDur = type(entry) == "table" and tonumber(entry.Duration) or defaultStepTime
		local stepDetail = type(entry) == "table" and entry.Detail or string.format("Step %d of %d", idx, count)
		local targetPct = idx / count

		self:SetStatus(stepText, targetPct, stepDetail, math.max(0.15, stepDur * 0.85))

		if type(entry) == "table" and type(entry.Task) == "function" then
			self.Utils.SafeCall(entry.Task)
		end

		if stepDur > 0 then
			task.wait(stepDur)
		end
	end
end

function Loading:Finish()
	if self.Closed then
		return
	end
	self.Closed = true
	local tw = self.Utils.Tween(
		self.OuterFrame,
		TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
		{ Size = UDim2.fromOffset(self.Width, 0) }
	)
	if tw then
		tw.Completed:Wait()
	end
	if self.ScreenGui and self.ScreenGui.Parent then
		self.ScreenGui:Destroy()
	end
end

return Loading

