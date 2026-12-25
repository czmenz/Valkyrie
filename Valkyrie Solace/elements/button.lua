local Button = {}
Button.__index = Button

local function createPillButton(ctx, parent, text, callback, primary, order)
	local utils = ctx.Utils
	local theme = ctx.Theme
	local maid = ctx.Maid

	local labelText = tostring(text or "Button")
	local bounds = utils.GetTextSize(labelText, theme.Font, 12)
	local width = math.max(66, math.ceil(bounds.X) + 22)

	local btn = utils.Create("TextButton", {
		Name = "Btn_" .. labelText,
		Size = UDim2.fromOffset(width, 25),
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Font = theme.Font,
		TextSize = 12,
		Text = labelText,
		LayoutOrder = order or 1,
		ZIndex = 7,
		Parent = parent,
	})
	utils.AddCorner(btn, 6)

	local stroke = utils.AddStroke(btn, theme:Get("ControlBorder"), 1, primary and 1 or 0.25)

	local function refreshColors()
		if primary then
			btn.BackgroundColor3 = theme:Get("Accent")
			btn.TextColor3 = theme:Get("TextOnAccent")
			stroke.Transparency = 1
		else
			btn.BackgroundColor3 = theme:Get("ControlBg")
			btn.TextColor3 = theme:Get("TextPrimary")
			stroke.Color = theme:Get("ControlBorder")
			stroke.Transparency = 0.25
		end
	end
	refreshColors()
	theme:OnChanged(refreshColors)

	maid:Connect(btn.MouseEnter, function()
		btn.BackgroundColor3 = primary and theme:Get("AccentHover") or theme:Get("ControlHover")
	end)
	maid:Connect(btn.MouseLeave, function()
		refreshColors()
	end)

	local cb = callback
	maid:Connect(btn.MouseButton1Click, function()
		utils.SafeCall(cb)
	end)

	return btn, function(newCb)
		cb = newCb
	end
end

function Button.New(section, opts)
	opts = opts or {}
	local ctx = section.Ctx
	local utils = ctx.Utils

	local text = opts.Text or opts.Name or "Button"
	local callback = opts.Callback

	local row = section:CreateRowShell({
		Text = opts.RowText or text,
		Subtitle = opts.Subtitle,
	})

	local rightHolder = utils.Create("Frame", {
		Position = UDim2.new(1, -14, 0.5, 0),
		AnchorPoint = Vector2.new(1, 0.5),
		Size = UDim2.fromOffset(220, 26),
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

	local primaryBtn, setPrimaryCb = createPillButton(ctx, rightHolder, text, callback, opts.Primary == true, 1)

	local self = setmetatable({
		Section = section,
		Ctx = ctx,
		Row = row,
		RightHolder = rightHolder,
		Button = primaryBtn,
		_setCb = setPrimaryCb,
	}, Button)

	function self:SetText(newText)
		self.Button.Text = tostring(newText or "")
	end

	function self:SetCallback(fn)
		self._setCb(fn)
	end

	function self:AddButton(subOpts, subCallback)
		if type(subOpts) == "string" then
			subOpts = { Text = subOpts, Callback = subCallback }
		end
		subOpts = subOpts or {}
		local subBtn, setSubCb = createPillButton(
			ctx,
			self.RightHolder,
			subOpts.Text or subOpts.Name or "Reset",
			subOpts.Callback,
			subOpts.Primary == true,
			2
		)
		return {
			Button = subBtn,
			SetText = function(_, t)
				subBtn.Text = tostring(t or "")
			end,
			SetCallback = function(_, fn)
				setSubCb(fn)
			end,
		}
	end

	return self
end

return Button

