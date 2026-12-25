-- Valkyrie Halcyon | elements/slider.lua
-- Informant.wtf style slider with "Name: val" header + clickable [+] [-] steppers

local Slider = {}
Slider.__index = Slider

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

	local row = utils.Create("Frame", {
		Name = "Slider_" .. tostring(text),
		Size = UDim2.new(1, 0, 0, 27),
		BackgroundTransparency = 1,
		LayoutOrder = section:_nextOrder(),
		ZIndex = 4,
		Parent = section.Container,
	})

	local headerLbl = utils.Create("TextLabel", {
		Name = "Header",
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.new(1, -34, 0, 14),
		BackgroundTransparency = 1,
		Font = theme.Font,
		TextSize = theme.SmallTextSize,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 5,
		Parent = row,
	})
	theme:Bind(headerLbl, "TextColor3", "TextPrimary")

	local plusBtn = utils.Create("TextButton", {
		Name = "Plus",
		Position = UDim2.new(1, -26, 0, 0),
		Size = UDim2.fromOffset(12, 14),
		BackgroundTransparency = 1,
		Font = theme.Font,
		TextSize = theme.SmallTextSize,
		Text = "+",
		AutoButtonColor = false,
		ZIndex = 6,
		Parent = row,
	})
	theme:Bind(plusBtn, "TextColor3", "TextSecondary")

	local minusBtn = utils.Create("TextButton", {
		Name = "Minus",
		Position = UDim2.new(1, -12, 0, 0),
		Size = UDim2.fromOffset(12, 14),
		BackgroundTransparency = 1,
		Font = theme.Font,
		TextSize = theme.SmallTextSize,
		Text = "-",
		AutoButtonColor = false,
		ZIndex = 6,
		Parent = row,
	})
	theme:Bind(minusBtn, "TextColor3", "TextSecondary")

	-- Track bar
	local trackBorder = utils.Create("Frame", {
		Name = "TrackBorder",
		Position = UDim2.fromOffset(0, 16),
		Size = UDim2.new(1, 0, 0, 9),
		BorderSizePixel = 0,
		ZIndex = 5,
		Parent = row,
	})
	theme:Bind(trackBorder, "BackgroundColor3", "ElementBorder")

	local trackBg = utils.Create("Frame", {
		Name = "TrackBg",
		Position = UDim2.fromOffset(1, 1),
		Size = UDim2.new(1, -2, 1, -2),
		BorderSizePixel = 0,
		ZIndex = 6,
		Parent = trackBorder,
	})
	theme:Bind(trackBg, "BackgroundColor3", "ElementBgDark")

	local fill = utils.Create("Frame", {
		Name = "Fill",
		Size = UDim2.new(0, 0, 1, 0),
		BorderSizePixel = 0,
		ZIndex = 7,
		Parent = trackBg,
	})
	theme:Bind(fill, "BackgroundColor3", "Accent")

	local hitBtn = utils.Create("TextButton", {
		Position = UDim2.fromOffset(0, -3),
		Size = UDim2.new(1, 0, 1, 6),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 8,
		Parent = trackBorder,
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

	local function formatValue(v)
		if rounding <= 0 then
			return tostring(math.floor(v + 0.5))
		end
		return string.format("%." .. tostring(rounding) .. "f", v)
	end

	local function updateDisplay()
		local pct = 0
		if self.Max > self.Min then
			pct = utils.Clamp((self.Value - self.Min) / (self.Max - self.Min), 0, 1)
		end
		fill.Size = UDim2.new(pct, 0, 1, 0)
		headerLbl.Text = string.format("%s: %s%s", tostring(text), formatValue(self.Value), self.Suffix)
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
		local absPos = trackBg.AbsolutePosition.X
		local absWidth = math.max(1, trackBg.AbsoluteSize.X)
		local pct = utils.Clamp((mouseX - absPos) / absWidth, 0, 1)
		local rawVal = self.Min + (self.Max - self.Min) * pct
		self:Set(rawVal)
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

	maid:Connect(hitBtn.MouseEnter, function()
		trackBorder.BackgroundColor3 = theme:Get("ElementBorderHover")
	end)

	maid:Connect(hitBtn.MouseLeave, function()
		trackBorder.BackgroundColor3 = theme:Get("ElementBorder")
	end)

	maid:Connect(plusBtn.MouseButton1Click, function()
		self:Set(self.Value + self.Increment)
	end)
	maid:Connect(minusBtn.MouseButton1Click, function()
		self:Set(self.Value - self.Increment)
	end)

	for _, b in ipairs({ plusBtn, minusBtn }) do
		maid:Connect(b.MouseEnter, function()
			b.TextColor3 = theme:Get("TextPrimary")
		end)
		maid:Connect(b.MouseLeave, function()
			b.TextColor3 = theme:Get("TextSecondary")
		end)
	end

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

return Slider

