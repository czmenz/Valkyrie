local ColorPicker = {}
ColorPicker.__index = ColorPicker

local function buildColorPickerCore(ctx, swatchBtn, opts)
	local utils = ctx.Utils
	local theme = ctx.Theme
	local input = ctx.Input
	local maid = ctx.Maid
	local window = ctx.Window

	local name = opts.Text or opts.Name or "ColorPicker"
	local flag = opts.Flag or name
	local defaultColor = typeof(opts.Default) == "Color3" and opts.Default or Color3.fromRGB(0, 122, 255)
	local callback = opts.Callback

	local h, s, v = defaultColor:ToHSV()

	local popW, popH = 200, 182
	local popCard = utils.Create("Frame", {
		Name = "ColorPickerPopup_" .. tostring(name),
		Size = UDim2.fromOffset(popW, popH),
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 230,
		Parent = window.PopupLayer,
	})
	utils.AddCorner(popCard, 10)
	local popStroke = utils.AddStroke(popCard, theme:Get("CardBorder"), 1, 0)
	theme:Bind(popStroke, "Color", "CardBorder")
	theme:Bind(popCard, "BackgroundColor3", "PopupBg")

	local svHue = utils.Create("Frame", {
		Position = UDim2.fromOffset(10, 10),
		Size = UDim2.fromOffset(152, 132),
		BorderSizePixel = 0,
		BackgroundColor3 = Color3.fromHSV(h, 1, 1),
		ClipsDescendants = true,
		ZIndex = 234,
		Parent = popCard,
	})
	utils.AddCorner(svHue, 6)

	local whiteLayer = utils.Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		ZIndex = 235,
		Parent = svHue,
	})
	utils.Create("UIGradient", {
		Rotation = 0,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Parent = whiteLayer,
	})

	local blackLayer = utils.Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BorderSizePixel = 0,
		ZIndex = 236,
		Parent = svHue,
	})
	utils.Create("UIGradient", {
		Rotation = 90,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(1, 0),
		}),
		Parent = blackLayer,
	})

	local svCursor = utils.Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(8, 8),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		ZIndex = 238,
		Parent = svHue,
	})
	utils.AddCorner(svCursor, 999)
	utils.AddStroke(svCursor, Color3.new(0, 0, 0), 1.5, 0)

	local svHit = utils.Create("TextButton", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 239,
		Parent = svHue,
	})

	local hueBar = utils.Create("Frame", {
		Position = UDim2.fromOffset(170, 10),
		Size = UDim2.fromOffset(18, 132),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		ZIndex = 234,
		Parent = popCard,
	})
	utils.AddCorner(hueBar, 6)
	utils.Create("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0.000, Color3.fromRGB(255, 0, 0)),
			ColorSequenceKeypoint.new(0.167, Color3.fromRGB(255, 255, 0)),
			ColorSequenceKeypoint.new(0.333, Color3.fromRGB(0, 255, 0)),
			ColorSequenceKeypoint.new(0.500, Color3.fromRGB(0, 255, 255)),
			ColorSequenceKeypoint.new(0.667, Color3.fromRGB(0, 0, 255)),
			ColorSequenceKeypoint.new(0.833, Color3.fromRGB(255, 0, 255)),
			ColorSequenceKeypoint.new(1.000, Color3.fromRGB(255, 0, 0)),
		}),
		Parent = hueBar,
	})

	local hueCursor = utils.Create("Frame", {
		Size = UDim2.new(1, 0, 0, 3),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		ZIndex = 236,
		Parent = hueBar,
	})
	utils.AddCorner(hueCursor, 999)
	utils.AddStroke(hueCursor, Color3.new(0, 0, 0), 1, 0.2)

	local hueHit = utils.Create("TextButton", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 237,
		Parent = hueBar,
	})

	local hexInput = utils.Create("TextBox", {
		Position = UDim2.fromOffset(10, 150),
		Size = UDim2.new(1, -20, 0, 22),
		BorderSizePixel = 0,
		Font = theme.MonoFont,
		TextSize = 12,
		Text = "",
		ClearTextOnFocus = false,
		ZIndex = 234,
		Parent = popCard,
	})
	utils.AddCorner(hexInput, 6)
	local hexStroke = utils.AddStroke(hexInput, theme:Get("ControlBorder"), 1, 0.25)
	theme:Bind(hexStroke, "Color", "ControlBorder")
	theme:Bind(hexInput, "BackgroundColor3", "ControlBg")
	theme:Bind(hexInput, "TextColor3", "TextPrimary")

	local self = setmetatable({
		Ctx = ctx,
		Value = defaultColor,
		Hue = h,
		Sat = s,
		Val = v,
		Flag = flag,
		Callback = callback,
		_callbacks = {},
		Open = false,
	}, ColorPicker)

	local function toHex(c)
		return string.format("#%02X%02X%02X", math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5))
	end

	local function updateVisuals()
		swatchBtn.BackgroundColor3 = self.Value
		svHue.BackgroundColor3 = Color3.fromHSV(self.Hue, 1, 1)
		svCursor.Position = UDim2.new(self.Sat, 0, 1 - self.Val, 0)
		hueCursor.Position = UDim2.new(0, 0, self.Hue, -1)
		hexInput.Text = toHex(self.Value)
	end

	function self:Set(color, silent)
		if typeof(color) ~= "Color3" then
			return
		end
		self.Value = color
		self.Hue, self.Sat, self.Val = color:ToHSV()
		updateVisuals()
		if not silent then
			utils.SafeCall(self.Callback, color)
			for _, fn in ipairs(self._callbacks) do
				utils.SafeCall(fn, color)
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

	local function applyHSV(silent)
		self.Value = Color3.fromHSV(self.Hue, self.Sat, self.Val)
		updateVisuals()
		if not silent then
			utils.SafeCall(self.Callback, self.Value)
			for _, fn in ipairs(self._callbacks) do
				utils.SafeCall(fn, self.Value)
			end
		end
	end

	local draggingSV, draggingHue = false, false

	local function updateSV(pos)
		local absP = svHue.AbsolutePosition
		local absS = svHue.AbsoluteSize
		self.Sat = utils.Clamp((pos.X - absP.X) / math.max(1, absS.X), 0, 1)
		self.Val = 1 - utils.Clamp((pos.Y - absP.Y) / math.max(1, absS.Y), 0, 1)
		applyHSV()
	end

	local function updateHue(pos)
		local absP = hueBar.AbsolutePosition
		local absS = hueBar.AbsoluteSize
		self.Hue = utils.Clamp((pos.Y - absP.Y) / math.max(1, absS.Y), 0, 0.999)
		applyHSV()
	end

	maid:Connect(svHit.InputBegan, function(io)
		if io.UserInputType == Enum.UserInputType.MouseButton1 then
			draggingSV = true
			updateSV(io.Position)
		end
	end)
	maid:Connect(hueHit.InputBegan, function(io)
		if io.UserInputType == Enum.UserInputType.MouseButton1 then
			draggingHue = true
			updateHue(io.Position)
		end
	end)
	maid:Connect(input.UIS.InputChanged, function(io)
		if io.UserInputType == Enum.UserInputType.MouseMovement then
			if draggingSV then
				updateSV(io.Position)
			elseif draggingHue then
				updateHue(io.Position)
			end
		end
	end)
	maid:Connect(input.UIS.InputEnded, function(io)
		if io.UserInputType == Enum.UserInputType.MouseButton1 then
			draggingSV = false
			draggingHue = false
		end
	end)

	maid:Connect(hexInput.FocusLost, function()
		local hex = hexInput.Text:gsub("#", "")
		if #hex == 6 then
			local r = tonumber(hex:sub(1, 2), 16)
			local g = tonumber(hex:sub(3, 4), 16)
			local b = tonumber(hex:sub(5, 6), 16)
			if r and g and b then
				self:Set(Color3.fromRGB(r, g, b))
				return
			end
		end
		updateVisuals()
	end)

	local function closePopup()
		self.Open = false
		popCard.Visible = false
	end

	input:RegisterPopup({
		Frame = popCard,
		IgnoreFrames = { swatchBtn },
		IsOpen = function()
			return self.Open
		end,
		OnClose = closePopup,
	})

	maid:Connect(swatchBtn.MouseButton1Click, function()
		if self.Open then
			closePopup()
			return
		end
		input:CloseAllPopups()
		self.Open = true
		local layerPos = window.PopupLayer.AbsolutePosition
		local sPos = swatchBtn.AbsolutePosition
		local sSize = swatchBtn.AbsoluteSize
		local cam = utils.Services.Workspace and utils.Services.Workspace.CurrentCamera
		local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
		local targetX = math.min(sPos.X - layerPos.X + sSize.X - popW, vp.X - popW - 8)
		local targetY = math.min(sPos.Y - layerPos.Y + sSize.Y + 6, vp.Y - popH - 8)
		popCard.Position = UDim2.fromOffset(math.max(8, targetX), math.max(8, targetY))
		popCard.Visible = true
	end)

	updateVisuals()
	ctx.Config:Register(flag, {
		Type = "ColorPicker",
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

function ColorPicker.New(section, opts)
	opts = opts or {}
	local ctx = section.Ctx
	local utils = ctx.Utils
	local theme = ctx.Theme

	local row = section:CreateRowShell(opts)

	local swatchBtn = utils.Create("TextButton", {
		Position = UDim2.new(1, -14, 0.5, 0),
		AnchorPoint = Vector2.new(1, 0.5),
		Size = UDim2.fromOffset(28, 18),
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 7,
		Parent = row,
	})
	utils.AddCorner(swatchBtn, 5)
	local stroke = utils.AddStroke(swatchBtn, theme:Get("ControlBorder"), 1, 0.15)
	theme:Bind(stroke, "Color", "ControlBorder")

	local cp = buildColorPickerCore(ctx, swatchBtn, opts)
	cp.Row = row
	return cp
end

function ColorPicker.NewInline(toggle, opts, order)
	local ctx = toggle.Ctx
	local utils = ctx.Utils
	local theme = ctx.Theme

	local swatchBtn = utils.Create("TextButton", {
		Name = "InlineColorPicker",
		Size = UDim2.fromOffset(26, 18),
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		LayoutOrder = order or 2,
		ZIndex = 7,
		Parent = toggle.AddonsHolder,
	})
	utils.AddCorner(swatchBtn, 5)
	local stroke = utils.AddStroke(swatchBtn, theme:Get("ControlBorder"), 1, 0.15)
	theme:Bind(stroke, "Color", "ControlBorder")

	return buildColorPickerCore(ctx, swatchBtn, opts)
end

return ColorPicker

