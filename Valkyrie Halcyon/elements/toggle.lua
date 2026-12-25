-- Valkyrie Halcyon | elements/toggle.lua
-- Informant.wtf style checkbox toggle with optional inline Keybind & ColorPicker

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

	local row = utils.Create("Frame", {
		Name = "Toggle_" .. tostring(text),
		Size = UDim2.new(1, 0, 0, 16),
		BackgroundTransparency = 1,
		LayoutOrder = section:_nextOrder(),
		ZIndex = 4,
		Parent = section.Container,
	})

	local clickBtn = utils.Create("TextButton", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 5,
		Parent = row,
	})

	-- Crisp 11x11 checkbox
	local boxBorder = utils.Create("Frame", {
		Name = "BoxBorder",
		Position = UDim2.fromOffset(0, 2),
		Size = UDim2.fromOffset(11, 11),
		BorderSizePixel = 0,
		ZIndex = 5,
		Parent = row,
	})
	theme:Bind(boxBorder, "BackgroundColor3", "ElementBorder")

	local boxFill = utils.Create("Frame", {
		Name = "BoxFill",
		Position = UDim2.fromOffset(1, 1),
		Size = UDim2.new(1, -2, 1, -2),
		BorderSizePixel = 0,
		ZIndex = 6,
		Parent = boxBorder,
	})

	local label = utils.Create("TextLabel", {
		Name = "Label",
		Position = UDim2.fromOffset(18, 0),
		Size = UDim2.new(1, -60, 1, 0),
		BackgroundTransparency = 1,
		Font = theme.Font,
		TextSize = theme.SmallTextSize,
		Text = tostring(text),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 5,
		Parent = row,
	})

	-- Right-side container for inline attachments (Keybind / ColorPicker)
	local addonsHolder = utils.Create("Frame", {
		Name = "Addons",
		Position = UDim2.new(1, 0, 0, 0),
		AnchorPoint = Vector2.new(1, 0),
		Size = UDim2.fromOffset(100, 16),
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
		Parent = addonsHolder,
	})

	local self = setmetatable({
		Section = section,
		Ctx = ctx,
		Row = row,
		BoxFill = boxFill,
		BoxBorder = boxBorder,
		Label = label,
		AddonsHolder = addonsHolder,
		Value = default,
		Flag = flag,
		Callback = callback,
		_callbacks = {},
		_addonOrder = 0,
	}, Toggle)

	local function refreshVisual()
		if self.Value then
			boxFill.BackgroundColor3 = theme:Get("Accent")
			label.TextColor3 = theme:Get("Accent")
		else
			boxFill.BackgroundColor3 = theme:Get("ElementBgDark")
			label.TextColor3 = theme:Get("TextSecondary")
		end
	end

	theme:OnChanged(function()
		refreshVisual()
	end)

	function self:Set(state, silent)
		local nextVal = state and true or false
		self.Value = nextVal
		refreshVisual()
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

	maid:Connect(clickBtn.MouseEnter, function()
		boxBorder.BackgroundColor3 = theme:Get("ElementBorderHover")
		if not self.Value then
			label.TextColor3 = theme:Get("TextPrimary")
		end
	end)

	maid:Connect(clickBtn.MouseLeave, function()
		boxBorder.BackgroundColor3 = theme:Get("ElementBorder")
		refreshVisual()
	end)

	refreshVisual()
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

