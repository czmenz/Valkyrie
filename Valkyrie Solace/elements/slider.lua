local Slider = {}
Slider.__index = Slider

local function formatNum(v, rounding)
	if rounding <= 0 then
		return tostring(math.floor(v + 0.5))
	end
	return string.format("%." .. tostring(rounding) .. "f", v)
end

function Slider.New(section, opts)
	opts = opts or {}
	local ctx = section.Ctx
	local utils = ctx.Utils
	local theme = ctx.Theme
	local input = ctx.Input
	local maid = ctx.Maid

	local text = opts.Text or opts.Name or "Slider"
	local flag = opts.Flag or text
	local minVal = tonumber(opts.Min) or 0
	local maxVal = tonumber(opts.Max) or 100
	local rounding = tonumber(opts.Rounding)
	local increment = tonumber(opts.Increment)
	local suffix = tostring(opts.Suffix or "")
	local callback = opts.Callback

	if rounding == nil then
		rounding = (increment and increment < 1) and 1 or 0
	end
	if not increment then
		increment = 10 ^ (-rounding)
	end

	local default = utils.Clamp(tonumber(opts.Default) or minVal, minVal, maxVal)
	local row = section:CreateRowShell(opts)

	local rightBox = utils.Create("Frame", {
		Position = UDim2.new(1, -14, 0.5, 0),
		AnchorPoint = Vector2.new(1, 0.5),
		Size = UDim2.fromOffset(210, 24),
		BackgroundTransparency = 1,
		ZIndex = 6,
		Parent = row,
	})

	local valLabel = utils.Create("TextLabel", {
		Position = UDim2.new(1, -48, 0, 0),
		Size = UDim2.fromOffset(48, 24),
		BackgroundTransparency = 1,
		Font = theme.Font,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Right,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 7,
		Parent = rightBox,
	})
	theme:Bind(valLabel, "TextColor3", "TextSecondary")

	local track = utils.Create("Frame", {
		Position = UDim2.fromOffset(0, 10),
		Size = UDim2.new(1, -56, 0, 4),
		BorderSizePixel = 0,
		ZIndex = 7,
		Parent = rightBox,
	})
	utils.AddCorner(track, 999)
	theme:Bind(track, "BackgroundColor3", "SwitchOff")

	local fill = utils.Create("Frame", {
		Size = UDim2.new(0, 0, 1, 0),
		BorderSizePixel = 0,
		ZIndex = 8,
		Parent = track,
	})
	utils.AddCorner(fill, 999)
	theme:Bind(fill, "BackgroundColor3", "Accent")

	local knob = utils.Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.fromOffset(14, 14),
		BorderSizePixel = 0,
		ZIndex = 9,
		Parent = track,
	})
	utils.AddCorner(knob, 999)
	local knobStroke = utils.AddStroke(knob, theme:Get("ControlBorder"), 1, 0.15)
	theme:Bind(knobStroke, "Color", "ControlBorder")
	theme:Bind(knob, "BackgroundColor3", "SwitchKnob")

	local hitBtn = utils.Create("TextButton", {
		Position = UDim2.fromOffset(-4, -8),
		Size = UDim2.new(1, 8, 1, 16),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 10,
		Parent = track,
	})

	local self = setmetatable({
		Section = section,
		Ctx = ctx,
		Row = row,
		Value = default,
		Min = minVal,
		Max = maxVal,
		Rounding = rounding,
		Increment = increment,
		Suffix = suffix,
		Flag = flag,
		Callback = callback,
		_callbacks = {},
	}, Slider)

	local function updateDisplay()
		local pct = 0
		if self.Max > self.Min then
			pct = utils.Clamp((self.Value - self.Min) / (self.Max - self.Min), 0, 1)
		end
		fill.Size = UDim2.new(pct, 0, 1, 0)
		knob.Position = UDim2.new(pct, 0, 0.5, 0)
		valLabel.Text = formatNum(self.Value, self.Rounding) .. self.Suffix
	end

	function self:Set(val, silent)
		local num = tonumber(val) or self.Min
		local snapped = math.floor((num - self.Min) / self.Increment + 0.5) * self.Increment + self.Min
		snapped = utils.Round(utils.Clamp(snapped, self.Min, self.Max), self.Rounding)
		self.Value = snapped
		updateDisplay()
		if not silent then
			utils.SafeCall(self.Callback, snapped)
			for _, fn in ipairs(self._callbacks) do
				utils.SafeCall(fn, snapped)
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

	local dragging = false
	local function setFromX(mouseX)
		local absPos = track.AbsolutePosition.X
		local absWidth = math.max(1, track.AbsoluteSize.X)
		local pct = utils.Clamp((mouseX - absPos) / absWidth, 0, 1)
		self:Set(self.Min + (self.Max - self.Min) * pct)
	end

	maid:Connect(hitBtn.InputBegan, function(inputObj)
		if inputObj.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = true
			setFromX(inputObj.Position.X)
		end
	end)

	maid:Connect(input.UIS.InputChanged, function(inputObj)
		if dragging and inputObj.UserInputType == Enum.UserInputType.MouseMovement then
			setFromX(inputObj.Position.X)
		end
	end)

	maid:Connect(input.UIS.InputEnded, function(inputObj)
		if inputObj.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = false
		end
	end)

	updateDisplay()
	ctx.Config:Register(flag, {
		Type = "Slider",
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

function Slider.NewStepper(section, opts)
	opts = opts or {}
	local ctx = section.Ctx
	local utils = ctx.Utils
	local theme = ctx.Theme
	local maid = ctx.Maid

	local text = opts.Text or opts.Name or "Stepper"
	local flag = opts.Flag or text
	local minVal = tonumber(opts.Min) or 0
	local maxVal = tonumber(opts.Max) or 100
	local increment = tonumber(opts.Increment) or 0.5
	local rounding = tonumber(opts.Rounding)
	if rounding == nil then
		rounding = (increment < 1) and 2 or 0
	end
	local unitLabel = tostring(opts.Unit or opts.Suffix or "")
	local callback = opts.Callback
	local default = utils.Clamp(tonumber(opts.Default) or minVal, minVal, maxVal)

	local row = section:CreateRowShell(opts)

	local rightHolder = utils.Create("Frame", {
		Position = UDim2.new(1, -14, 0.5, 0),
		AnchorPoint = Vector2.new(1, 0.5),
		Size = UDim2.fromOffset(170, 26),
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

	local numBox = utils.Create("Frame", {
		Size = UDim2.fromOffset(74, 24),
		BorderSizePixel = 0,
		LayoutOrder = 1,
		ZIndex = 7,
		Parent = rightHolder,
	})
	utils.AddCorner(numBox, 6)
	local numStroke = utils.AddStroke(numBox, theme:Get("ControlBorder"), 1, 0.25)
	theme:Bind(numStroke, "Color", "ControlBorder")
	theme:Bind(numBox, "BackgroundColor3", "ControlBg")

	local numInput = utils.Create("TextBox", {
		Position = UDim2.fromOffset(6, 0),
		Size = UDim2.new(1, -24, 1, 0),
		BackgroundTransparency = 1,
		Font = theme.Font,
		TextSize = 12,
		Text = formatNum(default, rounding),
		ClearTextOnFocus = false,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 8,
		Parent = numBox,
	})
	theme:Bind(numInput, "TextColor3", "TextPrimary")

	local stepDiv = utils.Create("Frame", {
		Position = UDim2.new(1, -18, 0, 2),
		Size = UDim2.new(0, 1, 1, -4),
		BorderSizePixel = 0,
		ZIndex = 8,
		Parent = numBox,
	})
	theme:Bind(stepDiv, "BackgroundColor3", "Hairline")

	local upBtn = utils.Create("TextButton", {
		Position = UDim2.new(1, -17, 0, 1),
		Size = UDim2.fromOffset(16, 11),
		BackgroundTransparency = 1,
		Font = theme.Font,
		TextSize = 9,
		Text = "^",
		AutoButtonColor = false,
		ZIndex = 8,
		Parent = numBox,
	})
	theme:Bind(upBtn, "TextColor3", "TextSecondary")

	local downBtn = utils.Create("TextButton", {
		Position = UDim2.new(1, -17, 0, 12),
		Size = UDim2.fromOffset(16, 11),
		BackgroundTransparency = 1,
		Font = theme.Font,
		TextSize = 9,
		Text = "v",
		AutoButtonColor = false,
		ZIndex = 8,
		Parent = numBox,
	})
	theme:Bind(downBtn, "TextColor3", "TextSecondary")

	if unitLabel ~= "" then
		local unitW = math.ceil(utils.GetTextSize(unitLabel, theme.Font, 12).X) + 4
		local uLbl = utils.Create("TextLabel", {
			Size = UDim2.fromOffset(unitW, 24),
			BackgroundTransparency = 1,
			Font = theme.Font,
			TextSize = 12,
			Text = unitLabel,
			TextXAlignment = Enum.TextXAlignment.Right,
			LayoutOrder = 2,
			ZIndex = 7,
			Parent = rightHolder,
		})
		theme:Bind(uLbl, "TextColor3", "TextSecondary")
	end

	local self = setmetatable({
		Section = section,
		Ctx = ctx,
		Row = row,
		Value = default,
		Min = minVal,
		Max = maxVal,
		Increment = increment,
		Rounding = rounding,
		Flag = flag,
		Callback = callback,
		_callbacks = {},
	}, Slider)

	function self:Set(val, silent)
		local num = tonumber(val) or self.Min
		local snapped = math.floor((num - self.Min) / self.Increment + 0.5) * self.Increment + self.Min
		snapped = utils.Round(utils.Clamp(snapped, self.Min, self.Max), self.Rounding)
		self.Value = snapped
		numInput.Text = formatNum(snapped, self.Rounding)
		if not silent then
			utils.SafeCall(self.Callback, snapped)
			for _, fn in ipairs(self._callbacks) do
				utils.SafeCall(fn, snapped)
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

	maid:Connect(upBtn.MouseButton1Click, function()
		self:Set(self.Value + self.Increment)
	end)
	maid:Connect(downBtn.MouseButton1Click, function()
		self:Set(self.Value - self.Increment)
	end)
	maid:Connect(numInput.FocusLost, function()
		self:Set(tonumber(numInput.Text) or self.Value)
	end)

	ctx.Config:Register(flag, {
		Type = "Slider",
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

return Slider

