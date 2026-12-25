local TextBox = {}
TextBox.__index = TextBox

function TextBox.New(section, opts)
	opts = opts or {}
	local ctx = section.Ctx
	local utils = ctx.Utils
	local theme = ctx.Theme
	local maid = ctx.Maid
	local config = ctx.Config

	local text = opts.Text or opts.Name or "Input"
	local flag = opts.Flag or text
	local placeholder = tostring(opts.Placeholder or "Enter text...")
	local current = tostring(opts.Default or "")
	local finishedOnly = opts.Finished == true
	local callback = opts.Callback

	local row, titleLbl = section:CreateRowShell(opts, 37)
	titleLbl.Size = UDim2.new(1, -158, 0, 18)

	local frame = utils.Create("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -14, 0.5, 0),
		Size = UDim2.fromOffset(134, 24),
		BackgroundTransparency = theme:GetTransparency("ControlBg"),
		BorderSizePixel = 0,
		ZIndex = 7,
		Parent = row,
	})
	utils.AddCorner(frame, 6)
	local stroke = utils.AddStroke(frame, theme:Get("ControlBorder"), 1, theme:GetTransparency("ControlBorder"))
	theme:Bind(stroke, "Color", "ControlBorder")
	theme:BindTransparency(stroke, "Transparency", "ControlBorder")
	theme:Bind(frame, "BackgroundColor3", "ControlBg")
	theme:BindTransparency(frame, "BackgroundTransparency", "ControlBg")

	local box = utils.Create("TextBox", {
		Position = UDim2.fromOffset(8, 0),
		Size = UDim2.new(1, -16, 1, 0),
		BackgroundTransparency = 1,
		Font = theme.RegularFont,
		TextSize = theme.SmallTextSize,
		Text = current,
		PlaceholderText = placeholder,
		ClearTextOnFocus = false,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 8,
		Parent = frame,
	})
	theme:Bind(box, "TextColor3", "TextPrimary")
	theme:Bind(box, "PlaceholderColor3", "TextMuted")

	local self = setmetatable({
		Section = section,
		Ctx = ctx,
		Row = row,
		Box = box,
		Value = current,
		Flag = flag,
		Callback = callback,
		_callbacks = {},
	}, TextBox)

	function self:Set(val, silent)
		local str = tostring(val or "")
		self.Value = str
		if box.Text ~= str then
			box.Text = str
		end
		if not silent then
			utils.SafeCall(self.Callback, str)
			for _, fn in ipairs(self._callbacks) do
				utils.SafeCall(fn, str)
			end
		end
	end

	function self:Get()
		return self.Value
	end

	function self:OnChanged(fn)
		table.insert(self._callbacks, fn)
	end

	maid:Connect(box.Focused, function()
		utils.Tween(stroke, TweenInfo.new(0.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), { Color = theme:Get("Accent"), Transparency = 0.2 })
	end)

	maid:Connect(box.FocusLost, function()
		utils.Tween(stroke, TweenInfo.new(0.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
			Color = theme:Get("ControlBorder"),
			Transparency = theme:GetTransparency("ControlBorder"),
		})
		self:Set(box.Text)
	end)

	maid:Connect(box:GetPropertyChangedSignal("Text"), function()
		self.Value = box.Text
		if not finishedOnly then
			utils.SafeCall(self.Callback, self.Value)
			for _, fn in ipairs(self._callbacks) do
				utils.SafeCall(fn, self.Value)
			end
		end
	end)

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

return TextBox

