local Slider = {}
Slider.__index = Slider

function Slider.New(section, opts)
	opts = opts or {}
	local ctx = section.Ctx
	local utils = ctx.Utils
	local theme = ctx.Theme
	local maid = ctx.Maid
	local config = ctx.Config

	local text = opts.Text or opts.Name or "Slider"
	local flag = opts.Flag or text
	local minVal = tonumber(opts.Min) or 0
	local maxVal = tonumber(opts.Max) or 100
	local rounding = tonumber(opts.Rounding) or 0
	local suffix = tostring(opts.Suffix or opts.Unit or "")
	local currentVal = math.clamp(tonumber(opts.Default) or minVal, minVal, maxVal)
	local callback = opts.Callback

	local row, titleLbl = section:CreateRowShell(opts, 37)
	titleLbl.Size = UDim2.new(1, -162, 0, 18)

	local rightGroup = utils.Create("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -14, 0.5, 0),
		Size = UDim2.fromOffset(142, 24),
		BackgroundTransparency = 1,
		ZIndex = 7,
		Parent = row,
	})

	local valBoxFrame = utils.Create("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(44, 22),
		BackgroundTransparency = theme:GetTransparency("ControlBg"),
		BorderSizePixel = 0,
		ZIndex = 7,
		Parent = rightGroup,
	})
	utils.AddCorner(valBoxFrame, 6)
	local valStroke = utils.AddStroke(valBoxFrame, theme:Get("ControlBorder"), 1, theme:GetTransparency("ControlBorder"))
	theme:Bind(valStroke, "Color", "ControlBorder")
	theme:BindTransparency(valStroke, "Transparency", "ControlBorder")
	theme:Bind(valBoxFrame, "BackgroundColor3", "ControlBg")
	theme:BindTransparency(valBoxFrame, "BackgroundTransparency", "ControlBg")

	local valBox = utils.Create("TextBox", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Font = theme.RegularFont,
		TextSize = theme.SmallTextSize,
		ClearTextOnFocus = false,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 8,
		Parent = valBoxFrame,
	})
	theme:Bind(valBox, "TextColor3", "TextPrimary")

	local hitArea = utils.Create("TextButton", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.new(1, -54, 0, 18),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 7,
		Parent = rightGroup,
	})

	local track = utils.Create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.new(1, 0, 0, 4),
		BackgroundTransparency = theme:GetTransparency("SliderTrack"),
		BorderSizePixel = 0,
		ZIndex = 6,
		Parent = hitArea,
	})
	utils.AddCorner(track, 999)
	theme:Bind(track, "BackgroundColor3", "SliderTrack")
	theme:BindTransparency(track, "BackgroundTransparency", "SliderTrack")

	local fill = utils.Create("Frame", {
		Size = UDim2.new(0, 0, 1, 0),
		BorderSizePixel = 0,
		ZIndex = 7,
		Parent = track,
	})
	utils.AddCorner(fill, 999)
	theme:Bind(fill, "BackgroundColor3", "SliderFill")

	local thumb = utils.Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.fromOffset(12, 12),
		BorderSizePixel = 0,
		ZIndex = 8,
		Parent = track,
	})
	utils.AddCorner(thumb, 999)
	theme:Bind(thumb, "BackgroundColor3", "SwitchKnobOn")

	local self = setmetatable({
		Section = section,
		Ctx = ctx,
		Row = row,
		Value = currentVal,
		Min = minVal,
		Max = maxVal,
		Rounding = rounding,
		Suffix = suffix,
		Flag = flag,
		Callback = callback,
		_callbacks = {},
	}, Slider)

	local function formatValue(val)
		return string.format("%." .. tostring(rounding) .. "f", val) .. suffix
	end

	local function updateVisual(animate)
		local span = math.max(self.Max - self.Min, 0.0001)
		local alpha = math.clamp((self.Value - self.Min) / span, 0, 1)
		valBox.Text = formatValue(self.Value)
		if animate then
			local info = TweenInfo.new(0.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)
			utils.Tween(fill, info, { Size = UDim2.new(alpha, 0, 1, 0) })
			utils.Tween(thumb, info, { Position = UDim2.new(alpha, 0, 0.5, 0) })
		else
			fill.Size = UDim2.new(alpha, 0, 1, 0)
			thumb.Position = UDim2.new(alpha, 0, 0.5, 0)
		end
	end

	function self:Set(val, silent)
		local num = tonumber(val) or self.Min
		num = math.clamp(utils.Round(num, self.Rounding), self.Min, self.Max)
		if self.Value == num and not silent then
			valBox.Text = formatValue(num)
			return
		end
		self.Value = num
		updateVisual(true)
		if not silent then
			utils.SafeCall(self.Callback, num)
			for _, fn in ipairs(self._callbacks) do
				utils.SafeCall(fn, num)
			end
		end
	end

	function self:Get()
		return self.Value
	end

	function self:OnChanged(fn)
		table.insert(self._callbacks, fn)
	end

	local dragging = false
	local uis = utils.Services.UserInputService

	local function updateFromX(posX)
		local absPos = track.AbsolutePosition.X
		local absWidth = math.max(track.AbsoluteSize.X, 1)
		local alpha = math.clamp((posX - absPos) / absWidth, 0, 1)
		local raw = self.Min + (self.Max - self.Min) * alpha
		self:Set(raw)
	end

	maid:Connect(hitArea.InputBegan, function(inputObj)
		if inputObj.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = true
			updateFromX(inputObj.Position.X)
			utils.Tween(thumb, TweenInfo.new(0.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), { Size = UDim2.fromOffset(14, 14) })
		end
	end)

	if uis then
		maid:Connect(uis.InputChanged, function(inputObj)
			if dragging and inputObj.UserInputType == Enum.UserInputType.MouseMovement then
				updateFromX(inputObj.Position.X)
			end
		end)
		maid:Connect(uis.InputEnded, function(inputObj)
			if dragging and inputObj.UserInputType == Enum.UserInputType.MouseButton1 then
				dragging = false
				utils.Tween(thumb, TweenInfo.new(0.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), { Size = UDim2.fromOffset(12, 12) })
			end
		end)
	end

	maid:Connect(valBox.FocusLost, function()
		local parsed = tonumber(valBox.Text:gsub("[^%d%.%-]", ""))
		if parsed then
			self:Set(parsed)
		else
			valBox.Text = formatValue(self.Value)
		end
	end)

	updateVisual(false)

	config:Register(flag, {
		IgnoreConfig = opts.IgnoreConfig,
		Get = function()
			return self:Get()
		end,
		Set = function(v)
			self:Set(v)
		end,
	})
	ctx.Library.Options[flag] = self

	return self
end

return Slider

