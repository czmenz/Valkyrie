local Button = {}
Button.__index = Button

function Button.New(section, opts)
	opts = opts or {}
	local ctx = section.Ctx
	local utils = ctx.Utils
	local theme = ctx.Theme
	local maid = ctx.Maid

	local row = section:CreateRowShell(opts, 34)
	for _, child in ipairs(row:GetChildren()) do
		if child:IsA("TextLabel") then
			child:Destroy()
		end
	end

	local container = utils.Create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 14, 0.5, 0),
		Size = UDim2.new(1, -28, 0, 26),
		BackgroundTransparency = 1,
		ZIndex = 6,
		Parent = row,
	})

	local isPrimary = opts.Primary == true

	local mainBtn = utils.Create("TextButton", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = isPrimary and 0 or 0.53,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Font = theme.Font,
		TextSize = theme.TextSize,
		Text = tostring(opts.Text or opts.Name or "Button"),
		ZIndex = 7,
		Parent = container,
	})
	utils.AddCorner(mainBtn, 6)
	local mainStroke = utils.AddStroke(mainBtn, theme:Get("ControlBorder"), 1, isPrimary and 0.45 or 0.76)

	local function refreshColors()
		if isPrimary then
			mainBtn.BackgroundColor3 = theme:Get("Accent")
			mainBtn.TextColor3 = theme:Get("SwitchKnobOn")
			mainStroke.Color = theme:Get("Accent")
		else
			mainBtn.BackgroundColor3 = theme:Get("ControlBg")
			mainBtn.TextColor3 = theme:Get("TextPrimary")
			mainStroke.Color = theme:Get("ControlBorder")
		end
	end

	refreshColors()
	theme:OnChanged(refreshColors)

	maid:Connect(mainBtn.MouseEnter, function()
		utils.Tween(mainBtn, TweenInfo.new(0.12, Enum.EasingStyle.Quad), {
			BackgroundColor3 = isPrimary and theme:Get("AccentHover") or theme:Get("ControlHover"),
			BackgroundTransparency = isPrimary and 0 or 0.25,
		})
	end)

	maid:Connect(mainBtn.MouseLeave, function()
		utils.Tween(mainStroke, TweenInfo.new(0.12, Enum.EasingStyle.Quad), {
			Color = isPrimary and theme:Get("Accent") or theme:Get("ControlBorder"),
			Transparency = isPrimary and 0.45 or 0.76,
		})
		utils.Tween(mainBtn, TweenInfo.new(0.12, Enum.EasingStyle.Quad), {
			BackgroundColor3 = isPrimary and theme:Get("Accent") or theme:Get("ControlBg"),
			BackgroundTransparency = isPrimary and 0 or 0.53,
		})
	end)

	maid:Connect(mainBtn.MouseButton1Down, function()
		utils.Tween(mainStroke, TweenInfo.new(0.08, Enum.EasingStyle.Quad), {
			Color = theme:Get("Accent"),
			Transparency = 0.2,
		})
	end)

	maid:Connect(mainBtn.MouseButton1Up, function()
		utils.Tween(mainStroke, TweenInfo.new(0.12, Enum.EasingStyle.Quad), {
			Color = isPrimary and theme:Get("Accent") or theme:Get("ControlBorder"),
			Transparency = isPrimary and 0.45 or 0.76,
		})
	end)

	maid:Connect(mainBtn.MouseButton1Click, function()
		utils.SafeCall(opts.Callback)
	end)

	local self = setmetatable({
		Row = row,
		Container = container,
		MainButton = mainBtn,
		SubButton = nil,
	}, Button)

	function self:AddButton(subOpts)
		subOpts = subOpts or {}
		local subPrimary = subOpts.Primary == true
		mainBtn.Size = UDim2.new(0.5, -4, 1, 0)

		local subBtn = utils.Create("TextButton", {
			Position = UDim2.new(0.5, 4, 0, 0),
			Size = UDim2.new(0.5, -4, 1, 0),
			BackgroundTransparency = subPrimary and 0 or 0.53,
			BorderSizePixel = 0,
			AutoButtonColor = false,
			Font = theme.Font,
			TextSize = theme.TextSize,
			Text = tostring(subOpts.Text or subOpts.Name or "Action"),
			ZIndex = 7,
			Parent = container,
		})
		utils.AddCorner(subBtn, 6)
		local subStroke = utils.AddStroke(subBtn, theme:Get("ControlBorder"), 1, subPrimary and 0.45 or 0.76)

		local function refreshSub()
			if subPrimary then
				subBtn.BackgroundColor3 = theme:Get("Accent")
				subBtn.TextColor3 = theme:Get("SwitchKnobOn")
				subStroke.Color = theme:Get("Accent")
			else
				subBtn.BackgroundColor3 = theme:Get("ControlBg")
				subBtn.TextColor3 = theme:Get("TextPrimary")
				subStroke.Color = theme:Get("ControlBorder")
			end
		end
		refreshSub()
		theme:OnChanged(refreshSub)

		maid:Connect(subBtn.MouseEnter, function()
			utils.Tween(subBtn, TweenInfo.new(0.12, Enum.EasingStyle.Quad), {
				BackgroundColor3 = subPrimary and theme:Get("AccentHover") or theme:Get("ControlHover"),
				BackgroundTransparency = subPrimary and 0 or 0.25,
			})
		end)
		maid:Connect(subBtn.MouseLeave, function()
			utils.Tween(subStroke, TweenInfo.new(0.12, Enum.EasingStyle.Quad), {
				Color = subPrimary and theme:Get("Accent") or theme:Get("ControlBorder"),
				Transparency = subPrimary and 0.45 or 0.76,
			})
			utils.Tween(subBtn, TweenInfo.new(0.12, Enum.EasingStyle.Quad), {
				BackgroundColor3 = subPrimary and theme:Get("Accent") or theme:Get("ControlBg"),
				BackgroundTransparency = subPrimary and 0 or 0.53,
			})
		end)
		maid:Connect(subBtn.MouseButton1Down, function()
			utils.Tween(subStroke, TweenInfo.new(0.08, Enum.EasingStyle.Quad), {
				Color = theme:Get("Accent"),
				Transparency = 0.2,
			})
		end)
		maid:Connect(subBtn.MouseButton1Up, function()
			utils.Tween(subStroke, TweenInfo.new(0.12, Enum.EasingStyle.Quad), {
				Color = subPrimary and theme:Get("Accent") or theme:Get("ControlBorder"),
				Transparency = subPrimary and 0.45 or 0.76,
			})
		end)
		maid:Connect(subBtn.MouseButton1Click, function()
			utils.SafeCall(subOpts.Callback)
		end)

		self.SubButton = subBtn
		return self
	end

	function self:SetText(txt)
		mainBtn.Text = tostring(txt or "")
	end

	return self
end

return Button

