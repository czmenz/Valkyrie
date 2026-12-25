local TextBox = {}
TextBox.__index = TextBox

function TextBox.New(section, opts)
	opts = opts or {}
	local ctx = section.Ctx
	local utils = ctx.Utils
	local theme = ctx.Theme
	local maid = ctx.Maid

	local text = opts.Text or opts.Name or "TextBox"
	local flag = opts.Flag or text
	local placeholder = opts.Placeholder or opts.PlaceHolder or "Enter text..."
	local default = tostring(opts.Default or "")
	local numeric = opts.Numeric == true
	local finishedOnly = opts.Finished == true
	local callback = opts.Callback

	local row = section:CreateRowShell(opts)

	local boxFrame = utils.Create("Frame", {
		Position = UDim2.new(1, -14, 0.5, 0),
		AnchorPoint = Vector2.new(1, 0.5),
		Size = UDim2.fromOffset(170, 26),
		BorderSizePixel = 0,
		ZIndex = 7,
		Parent = row,
	})
	utils.AddCorner(boxFrame, 6)
	local boxStroke = utils.AddStroke(boxFrame, theme:Get("ControlBorder"), 1, 0.25)
	theme:Bind(boxStroke, "Color", "ControlBorder")
	theme:Bind(boxFrame, "BackgroundColor3", "ControlBg")

	local inputBox = utils.Create("TextBox", {
		Position = UDim2.fromOffset(8, 0),
		Size = UDim2.new(1, -16, 1, 0),
		BackgroundTransparency = 1,
		Font = theme.Font,
		TextSize = 12,
		Text = default,
		PlaceholderText = tostring(placeholder),
		ClearTextOnFocus = opts.ClearOnFocus == true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		ClipsDescendants = true,
		ZIndex = 8,
		Parent = boxFrame,
	})
	theme:Bind(inputBox, "TextColor3", "TextPrimary")
	theme:Bind(inputBox, "PlaceholderColor3", "TextMuted")

	local self = setmetatable({
		Section = section,
		Ctx = ctx,
		Row = row,
		Input = inputBox,
		Value = default,
		Flag = flag,
		Callback = callback,
		_callbacks = {},
	}, TextBox)

	function self:Set(val, silent)
		local str = tostring(val or "")
		if numeric then
			str = str:gsub("[^%d%.%-]", "")
		end
		self.Value = str
		if inputBox.Text ~= str then
			inputBox.Text = str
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
		if type(fn) == "function" then
			table.insert(self._callbacks, fn)
		end
		return self
	end

	maid:Connect(inputBox.Focused, function()
		local info = TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		utils.Tween(boxStroke, info, { Color = theme:Get("Accent"), Transparency = 0 })
		utils.Tween(boxFrame, info, { BackgroundColor3 = theme:Get("CardBg") })
	end)

	maid:Connect(inputBox.FocusLost, function()
		local info = TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		utils.Tween(boxStroke, info, { Color = theme:Get("ControlBorder"), Transparency = 0.25 })
		utils.Tween(boxFrame, info, { BackgroundColor3 = theme:Get("ControlBg") })
		self:Set(inputBox.Text, false)
	end)

	if not finishedOnly then
		maid:Connect(inputBox:GetPropertyChangedSignal("Text"), function()
			local txt = inputBox.Text
			if numeric then
				local cleaned = txt:gsub("[^%d%.%-]", "")
				if cleaned ~= txt then
					inputBox.Text = cleaned
					return
				end
			end
			self.Value = txt
			utils.SafeCall(self.Callback, txt)
			for _, fn in ipairs(self._callbacks) do
				utils.SafeCall(fn, txt)
			end
		end)
	end

	ctx.Config:Register(flag, {
		Type = "TextBox",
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

return TextBox

