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

	local row = section:CreateRowShell(opts, 44)
	for _, child in ipairs(row:GetChildren()) do
		if child:IsA("TextLabel") then
			child:Destroy()
		end
	end

	local titleLbl = utils.Create("TextLabel", {
		Position = UDim2.fromOffset(12, 6),
		Size = UDim2.new(1, -90, 0, 16),
		BackgroundTransparency = 1,
		Font = theme.Font,
		TextSize = theme.TextSize,
		Text = tostring(text),
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 6,
		Parent = row,
	})
	theme:Bind(titleLbl, "TextColor3", "TextSecondary")

	local valBox = utils.Create("TextBox", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -12, 0, 6),
		Size = UDim2.fromOffset(64, 16),
		BackgroundTransparency = 1,
		Font = theme.MonoFont,
		TextSize = 11,
		ClearTextOnFocus = false,
		TextXAlignment = Enum.TextXAlignment.Right,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 7,
		Parent = row,
	})
	theme:Bind(valBox, "TextColor3", "TextPrimary")

	local hitArea = utils.Create("TextButton", {
		Position = UDim2.fromOffset(12, 24),
		Size = UDim2.new(1, -24, 0, 16),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 7,
		Parent = row,
	})

	local track = utils.Create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.new(1, 0, 0, 4),
		BorderSizePixel = 0,
		ZIndex = 6,
		Parent = hitArea,
	})
	utils.AddCorner(track, 999)
	theme:Bind(track, "BackgroundColor3", "ControlBg")

	local fill = utils.Create("Frame", {
		Size = UDim2.new(0, 0, 1, 0),
		BorderSizePixel = 0,
		ZIndex = 7,
		Parent = track,
	})
	utils.AddCorner(fill, 999)
	theme:Bind(fill, "BackgroundColor3", "Accent")

	local thumb = utils.Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.fromOffset(11, 11),
		BorderSizePixel = 0,
		ZIndex = 8,
		Parent = track,
	})
	utils.AddCorner(thumb, 999)
	theme:Bind(thumb, "BackgroundColor3", "TextPrimary")
	local thumbStroke = utils.AddStroke(thumb, theme:Get("Accent"), 1.5, 0)
	theme:Bind(thumbStroke, "Color", "Accent")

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
			local info = TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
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
			utils.Tween(thumb, TweenInfo.new(0.12, Enum.EasingStyle.Quad), { Size = UDim2.fromOffset(13, 13) })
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
				utils.Tween(thumb, TweenInfo.new(0.12, Enum.EasingStyle.Quad), { Size = UDim2.fromOffset(11, 11) })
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

