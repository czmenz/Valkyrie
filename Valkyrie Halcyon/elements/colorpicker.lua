-- Valkyrie Halcyon | elements/colorpicker.lua
-- Informant.wtf style ColorPicker swatch + floating HSV Saturation/Value & Hue popup

local ColorPicker = {}
ColorPicker.__index = ColorPicker

local function buildColorPickerCore(ctx, swatchBorder, swatchFill, opts)
	local utils = ctx.Utils
	local theme = ctx.Theme
	local input = ctx.Input
	local maid = ctx.Maid
	local window = ctx.Window

	local name = opts.Text or opts.Name or "ColorPicker"
	local flag = opts.Flag or name
	local defaultColor = typeof(opts.Default) == "Color3" and opts.Default or Color3.fromRGB(255, 255, 255)
	local callback = opts.Callback

	local h, s, v = defaultColor:ToHSV()

	-- Floating HSV picker popup
	local popW, popH = 196, 178
	local popOuter = utils.Create("Frame", {
		Name = "ColorPickerPopup_" .. tostring(name),
		Size = UDim2.fromOffset(popW, popH),
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 230,
		Parent = window.PopupLayer,
	})
	theme:Bind(popOuter, "BackgroundColor3", "OuterBorder")

	local popBorder = utils.Create("Frame", {
		Position = UDim2.fromOffset(1, 1),
		Size = UDim2.new(1, -2, 1, -2),
		BorderSizePixel = 0,
		ZIndex = 231,
		Parent = popOuter,
	})
	theme:Bind(popBorder, "BackgroundColor3", "ElementBorder")

	local popBody = utils.Create("Frame", {
		Position = UDim2.fromOffset(1, 1),
		Size = UDim2.new(1, -2, 1, -2),
		BorderSizePixel = 0,
		ZIndex = 232,
		Parent = popBorder,
	})
	theme:Bind(popBody, "BackgroundColor3", "PopupBg")

	-- 2D Saturation / Value square (no external images needed)
	local svBorder = utils.Create("Frame", {
		Position = UDim2.fromOffset(7, 7),
		Size = UDim2.fromOffset(154, 136),
		BorderSizePixel = 0,
		ZIndex = 233,
		Parent = popBody,
	})
	theme:Bind(svBorder, "BackgroundColor3", "ElementBorder")

	local svHue = utils.Create("Frame", {
		Position = UDim2.fromOffset(1, 1),
		Size = UDim2.new(1, -2, 1, -2),
		BorderSizePixel = 0,
		BackgroundColor3 = Color3.fromHSV(h, 1, 1),
		ClipsDescendants = true,
		ZIndex = 234,
		Parent = svBorder,
	})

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
		Size = UDim2.fromOffset(6, 6),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 1,
		BorderColor3 = Color3.new(0, 0, 0),
		ZIndex = 238,
		Parent = svHue,
	})

	local svHit = utils.Create("TextButton", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 239,
		Parent = svHue,
	})

	-- Vertical Hue Rainbow bar
	local hueBorder = utils.Create("Frame", {
		Position = UDim2.fromOffset(167, 7),
		Size = UDim2.fromOffset(18, 136),
		BorderSizePixel = 0,
		ZIndex = 233,
		Parent = popBody,
	})
	theme:Bind(hueBorder, "BackgroundColor3", "ElementBorder")

	local hueBar = utils.Create("Frame", {
		Position = UDim2.fromOffset(1, 1),
		Size = UDim2.new(1, -2, 1, -2),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		ZIndex = 234,
		Parent = hueBorder,
	})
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
		Size = UDim2.new(1, 0, 0, 2),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 1,
		BorderColor3 = Color3.new(0, 0, 0),
		ZIndex = 236,
		Parent = hueBar,
	})

	local hueHit = utils.Create("TextButton", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 237,
		Parent = hueBar,
	})

	-- Bottom Hex / RGB readout bar
	local hexBorder = utils.Create("Frame", {
		Position = UDim2.fromOffset(7, 149),
		Size = UDim2.new(1, -14, 0, 19),
		BorderSizePixel = 0,
		ZIndex = 233,
		Parent = popBody,
	})
	theme:Bind(hexBorder, "BackgroundColor3", "ElementBorder")

	local hexInput = utils.Create("TextBox", {
		Position = UDim2.fromOffset(1, 1),
		Size = UDim2.new(1, -2, 1, -2),
		BorderSizePixel = 0,
		Font = theme.Font,
		TextSize = theme.SmallTextSize,
		Text = "",
		ClearTextOnFocus = false,
		ZIndex = 234,
		Parent = hexBorder,
	})
	theme:Bind(hexInput, "BackgroundColor3", "ElementBgDark")
	theme:Bind(hexInput, "TextColor3", "TextPrimary")

	local swatchBtn = utils.Create("TextButton", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 9,
		Parent = swatchBorder,
	})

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
		swatchFill.BackgroundColor3 = self.Value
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
		popOuter.Visible = false
	end

	input:RegisterPopup({
		Frame = popOuter,
		IgnoreFrames = { swatchBorder },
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
		local sPos = swatchBorder.AbsolutePosition
		local sSize = swatchBorder.AbsoluteSize
		local cam = utils.Services.Workspace and utils.Services.Workspace.CurrentCamera
		local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
		local targetX = math.min(sPos.X - layerPos.X + sSize.X - popW, vp.X - popW - 8)
		local targetY = math.min(sPos.Y - layerPos.Y + sSize.Y + 4, vp.Y - popH - 8)
		popOuter.Position = UDim2.fromOffset(math.max(8, targetX), math.max(8, targetY))
		popOuter.Visible = true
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

	local text = opts.Text or opts.Name or "ColorPicker"

	local row = utils.Create("Frame", {
		Name = "ColorPicker_" .. tostring(text),
		Size = UDim2.new(1, 0, 0, 16),
		BackgroundTransparency = 1,
		LayoutOrder = section:_nextOrder(),
		ZIndex = 4,
		Parent = section.Container,
	})

	local label = utils.Create("TextLabel", {
		Size = UDim2.new(1, -28, 1, 0),
		BackgroundTransparency = 1,
		Font = theme.Font,
		TextSize = theme.SmallTextSize,
		Text = tostring(text),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 5,
		Parent = row,
	})
	theme:Bind(label, "TextColor3", "TextPrimary")

	local swatchBorder = utils.Create("Frame", {
		Position = UDim2.new(1, -20, 0, 3),
		Size = UDim2.fromOffset(20, 10),
		BorderSizePixel = 0,
		ZIndex = 6,
		Parent = row,
	})
	theme:Bind(swatchBorder, "BackgroundColor3", "ElementBorder")

	local swatchFill = utils.Create("Frame", {
		Position = UDim2.fromOffset(1, 1),
		Size = UDim2.new(1, -2, 1, -2),
		BorderSizePixel = 0,
		ZIndex = 7,
		Parent = swatchBorder,
	})

	local cp = buildColorPickerCore(ctx, swatchBorder, swatchFill, opts)
	cp.Row = row
	cp.Label = label
	return cp
end

function ColorPicker.NewInline(toggle, opts, order)
	local ctx = toggle.Ctx
	local utils = ctx.Utils
	local theme = ctx.Theme

	local swatchBorder = utils.Create("Frame", {
		Name = "InlineColorPicker",
		Size = UDim2.fromOffset(20, 10),
		BorderSizePixel = 0,
		LayoutOrder = order or 2,
		ZIndex = 7,
		Parent = toggle.AddonsHolder,
	})
	theme:Bind(swatchBorder, "BackgroundColor3", "ElementBorder")

	local swatchFill = utils.Create("Frame", {
		Position = UDim2.fromOffset(1, 1),
		Size = UDim2.new(1, -2, 1, -2),
		BorderSizePixel = 0,
		ZIndex = 8,
		Parent = swatchBorder,
	})

	return buildColorPickerCore(ctx, swatchBorder, swatchFill, opts)
end

return ColorPicker

