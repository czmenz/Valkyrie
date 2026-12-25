local ColorPicker = {}
ColorPicker.__index = ColorPicker

local function createColorPickerWidget(ctx, container, layoutOrder, opts)
	opts = opts or {}
	local utils = ctx.Utils
	local theme = ctx.Theme
	local input = ctx.Input
	local maid = ctx.Maid
	local config = ctx.Config
	local window = ctx.Window

	local title = tostring(opts.Title or opts.Name or opts.Text or "Color")
	local flag = opts.Flag or title
	local defaultColor = typeof(opts.Default) == "Color3" and opts.Default or theme:Get("Accent")
	local defaultAlpha = tonumber(opts.Alpha) or 1
	local callback = opts.Callback

	local h, s, v = defaultColor:ToHSV()

	local swatchBtn = utils.Create("TextButton", {
		Size = UDim2.fromOffset(18, 15),
		BackgroundColor3 = defaultColor,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = "",
		LayoutOrder = layoutOrder or 1,
		ZIndex = 8,
		Parent = container,
	})
	utils.AddCorner(swatchBtn, 4)
	local swatchStroke = utils.AddStroke(swatchBtn, theme:Get("ControlBorder"), 1, 0.15)
	theme:Bind(swatchStroke, "Color", "ControlBorder")

	local popup = utils.Create("Frame", {
		Size = UDim2.fromOffset(214, 240),
		BorderSizePixel = 0,
		Visible = false,
		ClipsDescendants = true,
		ZIndex = 230,
		Parent = window.PopupLayer,
	})
	utils.AddCorner(popup, 8)
	local popStroke = utils.AddStroke(popup, theme:Get("ControlBorder"), 1, 0)
	theme:Bind(popStroke, "Color", "ControlBorder")
	theme:Bind(popup, "BackgroundColor3", "PopupBg")

	local popScale = utils.Create("UIScale", {
		Scale = 0.94,
		Parent = popup,
	})

	local svFrame = utils.Create("TextButton", {
		Position = UDim2.fromOffset(10, 10),
		Size = UDim2.fromOffset(194, 140),
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = "",
		ClipsDescendants = true,
		ZIndex = 231,
		Parent = popup,
	})
	utils.AddCorner(svFrame, 6)

	local svSatLayer = utils.Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BorderSizePixel = 0,
		ZIndex = 232,
		Parent = svFrame,
	})
	local satGrad = utils.Create("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
			ColorSequenceKeypoint.new(1, Color3.fromHSV(h, 1, 1)),
		}),
		Parent = svSatLayer,
	})

	local svValLayer = utils.Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BorderSizePixel = 0,
		ZIndex = 233,
		Parent = svFrame,
	})
	utils.Create("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new(Color3.new(0, 0, 0), Color3.new(0, 0, 0)),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(1, 0),
		}),
		Parent = svValLayer,
	})

	local svCursor = utils.Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(s, 0, 1 - v, 0),
		Size = UDim2.fromOffset(10, 10),
		BackgroundTransparency = 1,
		ZIndex = 235,
		Parent = svFrame,
	})
	utils.AddCorner(svCursor, 999)
	utils.AddStroke(svCursor, Color3.new(1, 1, 1), 1.5, 0)

	local hueBar = utils.Create("TextButton", {
		Position = UDim2.fromOffset(10, 160),
		Size = UDim2.fromOffset(194, 10),
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = "",
		ZIndex = 231,
		Parent = popup,
	})
	utils.AddCorner(hueBar, 999)
	utils.Create("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 0, 0)),
			ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255, 255, 0)),
			ColorSequenceKeypoint.new(0.33, Color3.fromRGB(0, 255, 0)),
			ColorSequenceKeypoint.new(0.50, Color3.fromRGB(0, 255, 255)),
			ColorSequenceKeypoint.new(0.67, Color3.fromRGB(0, 0, 255)),
			ColorSequenceKeypoint.new(0.83, Color3.fromRGB(255, 0, 255)),
			ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 0, 0)),
		}),
		Parent = hueBar,
	})

	local hueCursor = utils.Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(h, 0, 0.5, 0),
		Size = UDim2.fromOffset(12, 12),
		BackgroundColor3 = Color3.fromHSV(h, 1, 1),
		BorderSizePixel = 0,
		ZIndex = 233,
		Parent = hueBar,
	})
	utils.AddCorner(hueCursor, 999)
	utils.AddStroke(hueCursor, Color3.new(1, 1, 1), 1.5, 0)

	local alphaBar = utils.Create("TextButton", {
		Position = UDim2.fromOffset(10, 180),
		Size = UDim2.fromOffset(194, 10),
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = "",
		ZIndex = 231,
		Parent = popup,
	})
	utils.AddCorner(alphaBar, 999)
	local alphaGrad = utils.Create("UIGradient", {
		Color = ColorSequence.new(Color3.fromRGB(22, 22, 28), defaultColor),
		Parent = alphaBar,
	})

	local alphaCursor = utils.Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(defaultAlpha, 0, 0.5, 0),
		Size = UDim2.fromOffset(12, 12),
		BorderSizePixel = 0,
		ZIndex = 233,
		Parent = alphaBar,
	})
	utils.AddCorner(alphaCursor, 999)
	theme:Bind(alphaCursor, "BackgroundColor3", "TextPrimary")
	utils.AddStroke(alphaCursor, Color3.fromRGB(20, 20, 26), 1.5, 0)

	local hexBox = utils.Create("TextBox", {
		Position = UDim2.fromOffset(10, 202),
		Size = UDim2.fromOffset(92, 24),
		BorderSizePixel = 0,
		Font = theme.MonoFont,
		TextSize = 11,
		ClearTextOnFocus = false,
		ZIndex = 232,
		Parent = popup,
	})
	utils.AddCorner(hexBox, 5)
	local hexStroke = utils.AddStroke(hexBox, theme:Get("ControlBorder"), 1, 0.15)
	theme:Bind(hexStroke, "Color", "ControlBorder")
	theme:Bind(hexBox, "BackgroundColor3", "ControlBg")
	theme:Bind(hexBox, "TextColor3", "TextPrimary")

	local rgbLabel = utils.Create("TextLabel", {
		Position = UDim2.fromOffset(108, 202),
		Size = UDim2.fromOffset(96, 24),
		BackgroundTransparency = 1,
		Font = theme.MonoFont,
		TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Right,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 232,
		Parent = popup,
	})
	theme:Bind(rgbLabel, "TextColor3", "TextSecondary")

	local self = setmetatable({
		Ctx = ctx,
		Value = defaultColor,
		Alpha = defaultAlpha,
		Hue = h,
		Sat = s,
		Val = v,
		Flag = flag,
		Callback = callback,
		Open = false,
		_animToken = 0,
		_callbacks = {},
	}, ColorPicker)

	local function updateUI(silent)
		local col = Color3.fromHSV(self.Hue, self.Sat, self.Val)
		self.Value = col
		swatchBtn.BackgroundColor3 = col
		swatchBtn.BackgroundTransparency = math.clamp(1 - self.Alpha, 0, 0.8)
		satGrad.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
			ColorSequenceKeypoint.new(1, Color3.fromHSV(self.Hue, 1, 1)),
		})
		alphaGrad.Color = ColorSequence.new(Color3.fromRGB(22, 22, 28), col)
		svCursor.Position = UDim2.new(self.Sat, 0, 1 - self.Val, 0)
		hueCursor.Position = UDim2.new(self.Hue, 0, 0.5, 0)
		hueCursor.BackgroundColor3 = Color3.fromHSV(self.Hue, 1, 1)
		alphaCursor.Position = UDim2.new(self.Alpha, 0, 0.5, 0)
		hexBox.Text = utils.ColorToHex(col)
		rgbLabel.Text = string.format(
			"%d, %d, %d",
			math.round(col.R * 255),
			math.round(col.G * 255),
			math.round(col.B * 255)
		)
		if not silent then
			utils.SafeCall(self.Callback, col, self.Alpha)
			for _, fn in ipairs(self._callbacks) do
				utils.SafeCall(fn, col, self.Alpha)
			end
		end
	end

	function self:Set(color, alphaVal, silent)
		if typeof(color) == "Color3" then
			local nh, ns, nv = color:ToHSV()
			self.Hue, self.Sat, self.Val = nh, ns, nv
		end
		if type(alphaVal) == "number" then
			self.Alpha = math.clamp(alphaVal, 0, 1)
		end
		updateUI(silent)
	end

	function self:Get()
		return self.Value
	end

	function self:OnChanged(fn)
		table.insert(self._callbacks, fn)
	end

	function self:Close()
		if not self.Open then
			return
		end
		self.Open = false
		self._animToken += 1
		local token = self._animToken
		local tw = utils.Tween(popScale, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = 0.94 })
		if tw then
			tw.Completed:Connect(function()
				if self._animToken == token and not self.Open then
					popup.Visible = false
				end
			end)
		else
			popup.Visible = false
		end
	end

	local draggingMode = nil
	local uis = utils.Services.UserInputService

	local function handleInput(pos)
		if draggingMode == "SV" then
			local ax = svFrame.AbsolutePosition.X
			local ay = svFrame.AbsolutePosition.Y
			local aw = math.max(svFrame.AbsoluteSize.X, 1)
			local ah = math.max(svFrame.AbsoluteSize.Y, 1)
			self.Sat = math.clamp((pos.X - ax) / aw, 0, 1)
			self.Val = 1 - math.clamp((pos.Y - ay) / ah, 0, 1)
			updateUI(false)
		elseif draggingMode == "Hue" then
			local ax = hueBar.AbsolutePosition.X
			local aw = math.max(hueBar.AbsoluteSize.X, 1)
			self.Hue = math.clamp((pos.X - ax) / aw, 0, 0.999)
			updateUI(false)
		elseif draggingMode == "Alpha" then
			local ax = alphaBar.AbsolutePosition.X
			local aw = math.max(alphaBar.AbsoluteSize.X, 1)
			self.Alpha = math.clamp((pos.X - ax) / aw, 0, 1)
			updateUI(false)
		end
	end

	maid:Connect(svFrame.InputBegan, function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 then
			draggingMode = "SV"
			handleInput(inp.Position)
		end
	end)
	maid:Connect(hueBar.InputBegan, function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 then
			draggingMode = "Hue"
			handleInput(inp.Position)
		end
	end)
	maid:Connect(alphaBar.InputBegan, function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 then
			draggingMode = "Alpha"
			handleInput(inp.Position)
		end
	end)
	if uis then
		maid:Connect(uis.InputChanged, function(inp)
			if draggingMode and inp.UserInputType == Enum.UserInputType.MouseMovement then
				handleInput(inp.Position)
			end
		end)
		maid:Connect(uis.InputEnded, function(inp)
			if inp.UserInputType == Enum.UserInputType.MouseButton1 then
				draggingMode = nil
			end
		end)
	end

	maid:Connect(hexBox.FocusLost, function()
		local parsed = utils.HexToColor(hexBox.Text)
		if parsed then
			self:Set(parsed, self.Alpha)
		else
			hexBox.Text = utils.ColorToHex(self.Value)
		end
	end)

	input:RegisterPopup({
		IsOpen = function()
			return self.Open
		end,
		Close = function()
			self:Close()
		end,
		ContainsPoint = function(pt)
			if not self.Open then
				return false
			end
			local pPos = popup.AbsolutePosition
			local pSize = popup.AbsoluteSize
			if pt.X >= pPos.X and pt.X <= pPos.X + pSize.X and pt.Y >= pPos.Y and pt.Y <= pPos.Y + pSize.Y then
				return true
			end
			local sPos = swatchBtn.AbsolutePosition
			local sSize = swatchBtn.AbsoluteSize
			return pt.X >= sPos.X and pt.X <= sPos.X + sSize.X and pt.Y >= sPos.Y and pt.Y <= sPos.Y + sSize.Y
		end,
	})

	maid:Connect(swatchBtn.MouseButton1Click, function()
		if self.Open then
			self:Close()
			return
		end
		input:CloseAllPopups()
		self.Open = true
		self._animToken += 1
		local abs = swatchBtn.AbsolutePosition
		local sz = swatchBtn.AbsoluteSize
		popup.Position = UDim2.fromOffset(abs.X - 186, abs.Y + sz.Y + 6)
		popScale.Scale = 0.94
		popup.Visible = true
		utils.Tween(popScale, TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Scale = 1 })
	end)

	updateUI(true)

	config:Register(flag, {
		IgnoreConfig = opts.IgnoreConfig,
		Get = function()
			return self:Get()
		end,
		Set = function(c)
			self:Set(c)
		end,
	})
	ctx.Library.Options[flag] = self

	return self
end

function ColorPicker.New(section, opts)
	opts = opts or {}
	local row = section:CreateRowShell(opts, 30)
	local holder = section.Ctx.Utils.Create("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -10, 0.5, 0),
		Size = UDim2.fromOffset(60, 22),
		BackgroundTransparency = 1,
		ZIndex = 7,
		Parent = row,
	})
	section.Ctx.Utils.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Parent = holder,
	})
	return createColorPickerWidget(section.Ctx, holder, 1, opts)
end

function ColorPicker.AttachInline(owner, container, order, opts)
	return createColorPickerWidget(owner.Ctx, container, order, opts)
end

return ColorPicker

