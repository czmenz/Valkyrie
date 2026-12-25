local Toggle = {}
Toggle.__index = Toggle

function Toggle.New(section, opts)
	opts = opts or {}
	local ctx = section.Ctx
	local utils = ctx.Utils
	local theme = ctx.Theme
	local maid = ctx.Maid

	local text = opts.Text or opts.Name or "Toggle"
	local flag = opts.Flag or text
	local default = opts.Default == true
	local callback = opts.Callback

	local row, label = section:CreateRowShell(opts)

	local clickBtn = utils.Create("TextButton", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 5,
		Parent = row,
	})

	local rightHolder = utils.Create("Frame", {
		Position = UDim2.new(1, -14, 0.5, 0),
		AnchorPoint = Vector2.new(1, 0.5),
		Size = UDim2.fromOffset(180, 24),
		BackgroundTransparency = 1,
		ZIndex = 6,
		Parent = row,
	})
	utils.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 8),
		Parent = rightHolder,
	})

	local switchTrack = utils.Create("TextButton", {
		Name = "Switch",
		Size = UDim2.fromOffset(38, 22),
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		LayoutOrder = 99,
		ZIndex = 7,
		Parent = rightHolder,
	})
	utils.AddCorner(switchTrack, 999)

	local knob = utils.Create("Frame", {
		Name = "Knob",
		Position = UDim2.fromOffset(2, 2),
		Size = UDim2.fromOffset(18, 18),
		BorderSizePixel = 0,
		ZIndex = 8,
		Parent = switchTrack,
	})
	utils.AddCorner(knob, 999)
	theme:Bind(knob, "BackgroundColor3", "SwitchKnob")

	local self = setmetatable({
		Section = section,
		Ctx = ctx,
		Row = row,
		Label = label,
		AddonsHolder = rightHolder,
		Value = default,
		Flag = flag,
		Callback = callback,
		_callbacks = {},
		_addonOrder = 0,
	}, Toggle)

	local function refreshVisual(animate)
		local targetBg = self.Value and theme:Get("Accent") or theme:Get("SwitchOff")
		local targetPos = self.Value and UDim2.fromOffset(18, 2) or UDim2.fromOffset(2, 2)
		if animate then
			local info = TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			utils.Tween(switchTrack, info, { BackgroundColor3 = targetBg })
			utils.Tween(knob, info, { Position = targetPos })
		else
			switchTrack.BackgroundColor3 = targetBg
			knob.Position = targetPos
		end
	end

	theme:OnChanged(function()
		refreshVisual(false)
	end)

	function self:Set(state, silent)
		local nextVal = state and true or false
		self.Value = nextVal
		refreshVisual(true)
		if not silent then
			utils.SafeCall(self.Callback, nextVal)
			for _, fn in ipairs(self._callbacks) do
				utils.SafeCall(fn, nextVal)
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

	function self:SetText(newText)
		self.Label.Text = tostring(newText or "")
	end

	function self:AddKeybind(kbOpts)
		kbOpts = kbOpts or {}
		kbOpts.ParentToggle = self
		kbOpts.Name = kbOpts.Name or (tostring(text) .. " Bind")
		self._addonOrder += 1
		return ctx.Elements.Keybind.NewInline(self, kbOpts, self._addonOrder)
	end

	function self:AddColorPicker(cpOpts)
		cpOpts = cpOpts or {}
		self._addonOrder += 1
		return ctx.Elements.ColorPicker.NewInline(self, cpOpts, self._addonOrder)
	end

	maid:Connect(clickBtn.MouseButton1Click, function()
		self:Set(not self.Value)
	end)
	maid:Connect(switchTrack.MouseButton1Click, function()
		self:Set(not self.Value)
	end)

	refreshVisual(false)
	ctx.Config:Register(flag, {
		Type = "Toggle",
		IgnoreConfig = opts.IgnoreConfig,
		Get = function()
			return self.Value
		end,
		Set = function(v)
			self:Set(v)
		end,
	})

	if ctx.Library and ctx.Library.Toggles then
		ctx.Library.Toggles[flag] = self
	end

	return self
end

return Toggle

