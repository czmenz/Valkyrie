local Button = {}
Button.__index = Button

function Button.New(section, opts)
	opts = opts or {}
	local ctx = section.Ctx
	local utils = ctx.Utils
	local theme = ctx.Theme
	local maid = ctx.Maid

	local row = section:CreateRowShell(opts, 37)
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
		BackgroundTransparency = theme:GetTransparency(isPrimary and "PrimaryBtn" or "ControlBg"),
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Font = theme.RegularFont,
		TextSize = theme.TextSize,
		Text = tostring(opts.Text or opts.Name or "Button"),
		ZIndex = 7,
		Parent = container,
	})
	utils.AddCorner(mainBtn, 6)
	local mainStroke = utils.AddStroke(mainBtn, theme:Get("ControlBorder"), 1, theme:GetTransparency("ControlBorder"))
	theme:Bind(mainStroke, "Color", "ControlBorder")
	theme:BindTransparency(mainStroke, "Transparency", "ControlBorder")
	theme:Bind(mainBtn, "BackgroundColor3", isPrimary and "PrimaryBtn" or "ControlBg")
	theme:BindTransparency(mainBtn, "BackgroundTransparency", isPrimary and "PrimaryBtn" or "ControlBg")
	theme:Bind(mainBtn, "TextColor3", "TextPrimary")

	maid:Connect(mainBtn.MouseEnter, function()
		utils.Tween(mainBtn, TweenInfo.new(0.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
			BackgroundColor3 = theme:Get(isPrimary and "PrimaryBtnHover" or "ControlHover"),
			BackgroundTransparency = theme:GetTransparency(isPrimary and "PrimaryBtnHover" or "ControlHover"),
		})
	end)

	maid:Connect(mainBtn.MouseLeave, function()
		utils.Tween(mainStroke, TweenInfo.new(0.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
			Color = theme:Get("ControlBorder"),
			Transparency = theme:GetTransparency("ControlBorder"),
		})
		utils.Tween(mainBtn, TweenInfo.new(0.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
			BackgroundColor3 = theme:Get(isPrimary and "PrimaryBtn" or "ControlBg"),
			BackgroundTransparency = theme:GetTransparency(isPrimary and "PrimaryBtn" or "ControlBg"),
		})
	end)

	maid:Connect(mainBtn.MouseButton1Down, function()
		utils.Tween(mainStroke, TweenInfo.new(0.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
			Color = theme:Get("Accent"),
			Transparency = 0.2,
		})
	end)

	maid:Connect(mainBtn.MouseButton1Up, function()
		utils.Tween(mainStroke, TweenInfo.new(0.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
			Color = theme:Get("ControlBorder"),
			Transparency = theme:GetTransparency("ControlBorder"),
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
			BackgroundTransparency = theme:GetTransparency(subPrimary and "PrimaryBtn" or "ControlBg"),
			BorderSizePixel = 0,
			AutoButtonColor = false,
			Font = theme.RegularFont,
			TextSize = theme.TextSize,
			Text = tostring(subOpts.Text or subOpts.Name or "Action"),
			ZIndex = 7,
			Parent = container,
		})
		utils.AddCorner(subBtn, 6)
		local subStroke = utils.AddStroke(subBtn, theme:Get("ControlBorder"), 1, theme:GetTransparency("ControlBorder"))
		theme:Bind(subStroke, "Color", "ControlBorder")
		theme:BindTransparency(subStroke, "Transparency", "ControlBorder")
		theme:Bind(subBtn, "BackgroundColor3", subPrimary and "PrimaryBtn" or "ControlBg")
		theme:BindTransparency(subBtn, "BackgroundTransparency", subPrimary and "PrimaryBtn" or "ControlBg")
		theme:Bind(subBtn, "TextColor3", "TextPrimary")

		maid:Connect(subBtn.MouseEnter, function()
			utils.Tween(subBtn, TweenInfo.new(0.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
				BackgroundColor3 = theme:Get(subPrimary and "PrimaryBtnHover" or "ControlHover"),
				BackgroundTransparency = theme:GetTransparency(subPrimary and "PrimaryBtnHover" or "ControlHover"),
			})
		end)
		maid:Connect(subBtn.MouseLeave, function()
			utils.Tween(subStroke, TweenInfo.new(0.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
				Color = theme:Get("ControlBorder"),
				Transparency = theme:GetTransparency("ControlBorder"),
			})
			utils.Tween(subBtn, TweenInfo.new(0.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
				BackgroundColor3 = theme:Get(subPrimary and "PrimaryBtn" or "ControlBg"),
				BackgroundTransparency = theme:GetTransparency(subPrimary and "PrimaryBtn" or "ControlBg"),
			})
		end)
		maid:Connect(subBtn.MouseButton1Down, function()
			utils.Tween(subStroke, TweenInfo.new(0.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
				Color = theme:Get("Accent"),
				Transparency = 0.2,
			})
		end)
		maid:Connect(subBtn.MouseButton1Up, function()
			utils.Tween(subStroke, TweenInfo.new(0.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
				Color = theme:Get("ControlBorder"),
				Transparency = theme:GetTransparency("ControlBorder"),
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

