local Toggle = {}
Toggle.__index = Toggle

local function bindIcon(ctx, img, name)
	if ctx.Icons and ctx.Icons.Bind then
		ctx.Icons.Bind(img, name)
	elseif ctx.Icons and ctx.Icons.Get then
		img.Image = ctx.Icons.Get(name)
	end
end

function Toggle.New(section, opts)
	opts = opts or {}
	local ctx = section.Ctx
	local utils = ctx.Utils
	local theme = ctx.Theme
	local maid = ctx.Maid
	local config = ctx.Config

	local text = opts.Text or opts.Name or "Toggle"
	local flag = opts.Flag or text
	local state = opts.Default == true
	local callback = opts.Callback
	local style = string.lower(tostring(opts.Style or "checkbox"))

	local row, titleLbl = section:CreateRowShell(opts, 30)

	local hitBtn = utils.Create("TextButton", {
		Size = UDim2.new(1, -12, 1, 0),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 6,
		Parent = row,
	})

	local rightHolder = utils.Create("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0.5, 0),
		Size = UDim2.fromOffset(170, 22),
		BackgroundTransparency = 1,
		ZIndex = 7,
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

	local boxBtn = nil
	local checkIcon = nil
	local boxStroke = nil
	local trackBtn = nil
	local knob = nil

	if style == "switch" then
		trackBtn = utils.Create("TextButton", {
			Size = UDim2.fromOffset(30, 16),
			BorderSizePixel = 0,
			AutoButtonColor = false,
			Text = "",
			LayoutOrder = 100,
			ZIndex = 8,
			Parent = rightHolder,
		})
		utils.AddCorner(trackBtn, 999)

		knob = utils.Create("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			Size = UDim2.fromOffset(12, 12),
			BorderSizePixel = 0,
			ZIndex = 9,
			Parent = trackBtn,
		})
		utils.AddCorner(knob, 999)
		theme:Bind(knob, "BackgroundColor3", "SwitchKnob")
	else
		boxBtn = utils.Create("TextButton", {
			Size = UDim2.fromOffset(15, 15),
			BorderSizePixel = 0,
			AutoButtonColor = false,
			Text = "",
			LayoutOrder = 100,
			ZIndex = 8,
			Parent = rightHolder,
		})
		utils.AddCorner(boxBtn, 4)
		boxStroke = utils.AddStroke(boxBtn, theme:Get("ControlBorder"), 1, 0)

		checkIcon = utils.Create("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(10, 10),
			BackgroundTransparency = 1,
			ZIndex = 9,
			Parent = boxBtn,
		})
		bindIcon(ctx, checkIcon, "check")
		theme:Bind(checkIcon, "ImageColor3", "TextOnAccent")
	end

	local self = setmetatable({
		Section = section,
		Ctx = ctx,
		Row = row,
		RightHolder = rightHolder,
		Value = state,
		Flag = flag,
		Callback = callback,
		_callbacks = {},
		_inlineOrder = 10,
	}, Toggle)

	local function renderVisual(animate)
		local targetTxt = self.Value and theme:Get("TextPrimary") or theme:Get("TextSecondary")
		if style == "switch" then
			local targetBg = self.Value and theme:Get("Accent") or theme:Get("SwitchOff")
			local targetPos = self.Value and UDim2.new(0, 16, 0.5, 0) or UDim2.new(0, 2, 0.5, 0)
			if animate then
				local info = TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
				utils.Tween(trackBtn, info, { BackgroundColor3 = targetBg })
				utils.Tween(knob, info, { Position = targetPos })
				utils.Tween(titleLbl, info, { TextColor3 = targetTxt })
			else
				trackBtn.BackgroundColor3 = targetBg
				knob.Position = targetPos
				titleLbl.TextColor3 = targetTxt
			end
		else
			local targetBg = self.Value and theme:Get("Accent") or theme:Get("CheckboxBg")
			local targetStroke = self.Value and theme:Get("Accent") or theme:Get("ControlBorder")
			local targetImgTransp = self.Value and 0 or 1
			if animate then
				local info = TweenInfo.new(0.16, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
				utils.Tween(boxBtn, info, { BackgroundColor3 = targetBg })
				utils.Tween(boxStroke, info, { Color = targetStroke })
				utils.Tween(checkIcon, info, { ImageTransparency = targetImgTransp })
				utils.Tween(titleLbl, info, { TextColor3 = targetTxt })
			else
				boxBtn.BackgroundColor3 = targetBg
				boxStroke.Color = targetStroke
				checkIcon.ImageTransparency = targetImgTransp
				titleLbl.TextColor3 = targetTxt
			end
		end
	end

	function self:Set(newVal, silent)
		local b = newVal == true
		if self.Value == b and not silent then
			return
		end
		self.Value = b
		renderVisual(true)
		if not silent then
			utils.SafeCall(self.Callback, b)
			for _, fn in ipairs(self._callbacks) do
				utils.SafeCall(fn, b)
			end
		end
	end

	function self:Get()
		return self.Value
	end

	function self:OnChanged(fn)
		table.insert(self._callbacks, fn)
	end

	function self:AddKeybind(kbOpts)
		kbOpts = kbOpts or {}
		self._inlineOrder += 1
		return ctx.Elements.Keybind.AttachInline(self, self.RightHolder, self._inlineOrder, kbOpts)
	end

	function self:AddColorPicker(cpOpts)
		cpOpts = cpOpts or {}
		self._inlineOrder += 1
		return ctx.Elements.ColorPicker.AttachInline(self, self.RightHolder, self._inlineOrder, cpOpts)
	end

	function self:AddSettings(buildFn)
		self._inlineOrder += 1
		local order = self._inlineOrder
		local window = section.Window
		local input = ctx.Input

		local gearBtn = utils.Create("TextButton", {
			Size = UDim2.fromOffset(18, 18),
			BackgroundTransparency = 1,
			Text = "",
			AutoButtonColor = false,
			LayoutOrder = order,
			ZIndex = 8,
			Parent = self.RightHolder,
		})
		utils.AddCorner(gearBtn, 4)

		local gearIcon = utils.Create("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(12, 12),
			BackgroundTransparency = 1,
			ZIndex = 9,
			Parent = gearBtn,
		})
		bindIcon(ctx, gearIcon, "settings")
		theme:Bind(gearIcon, "ImageColor3", "TextMuted")

		local popupCard = utils.Create("Frame", {
			Size = UDim2.fromOffset(210, 34),
			AutomaticSize = Enum.AutomaticSize.Y,
			BorderSizePixel = 0,
			Visible = false,
			ClipsDescendants = true,
			ZIndex = 220,
			Parent = window.PopupLayer,
		})
		utils.AddCorner(popupCard, 8)
		local pStroke = utils.AddStroke(popupCard, theme:Get("ControlBorder"), 1, 0)
		theme:Bind(pStroke, "Color", "ControlBorder")
		theme:Bind(popupCard, "BackgroundColor3", "PopupBg")

		local itemsHolder = utils.Create("Frame", {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			ZIndex = 221,
			Parent = popupCard,
		})
		utils.Create("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 0),
			Parent = itemsHolder,
		})

		local subSection = setmetatable({
			Tab = section.Tab,
			SubTab = section.SubTab,
			Window = window,
			Ctx = ctx,
			Title = text .. " Settings",
			Card = popupCard,
			ItemsHolder = itemsHolder,
			_itemOrder = 0,
		}, getmetatable(section))

		if type(buildFn) == "function" then
			buildFn(subSection)
		end

		local openState = false
		local animToken = 0
		local function closePopup()
			if not openState then
				return
			end
			openState = false
			animToken += 1
			input:SyncBackdrop()
			popupCard.Visible = false
			utils.Tween(gearIcon, TweenInfo.new(0.12, Enum.EasingStyle.Quad), { ImageColor3 = theme:Get("TextMuted") })
		end

		input:RegisterPopup({
			IsOpen = function()
				return openState
			end,
			Close = closePopup,
		})

		maid:Connect(gearBtn.MouseEnter, function()
			utils.Tween(gearIcon, TweenInfo.new(0.12, Enum.EasingStyle.Quad), { ImageColor3 = theme:Get("TextPrimary") })
		end)
		maid:Connect(gearBtn.MouseLeave, function()
			if not openState then
				utils.Tween(gearIcon, TweenInfo.new(0.12, Enum.EasingStyle.Quad), { ImageColor3 = theme:Get("TextMuted") })
			end
		end)
		maid:Connect(gearBtn.MouseButton1Click, function()
			if openState then
				closePopup()
				return
			end
			input:CloseAllPopups()
			openState = true
			animToken += 1
			local abs = gearBtn.AbsolutePosition
			local sz = gearBtn.AbsoluteSize
			popupCard.Position = UDim2.fromOffset(abs.X - 180, abs.Y + sz.Y + 2)
			popupCard.BackgroundTransparency = 0.35
			pStroke.Transparency = 0.6
			popupCard.Visible = true
			input:SyncBackdrop()
			utils.Tween(gearIcon, TweenInfo.new(0.14, Enum.EasingStyle.Quad), { ImageColor3 = theme:Get("Accent") })
			utils.Tween(popupCard, TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
				Position = UDim2.fromOffset(abs.X - 180, abs.Y + sz.Y + 6),
				BackgroundTransparency = 0,
			})
			utils.Tween(pStroke, TweenInfo.new(0.16, Enum.EasingStyle.Quad), { Transparency = 0 })
		end)

		return subSection
	end

	renderVisual(false)
	theme:OnChanged(function()
		renderVisual(false)
	end)

	local function toggleAction()
		self:Set(not self.Value)
	end

	maid:Connect(hitBtn.MouseButton1Click, toggleAction)
	maid:Connect((boxBtn or trackBtn).MouseButton1Click, toggleAction)

	config:Register(flag, {
		IgnoreConfig = opts.IgnoreConfig,
		Get = function()
			return self:Get()
		end,
		Set = function(v)
			self:Set(v)
		end,
	})
	ctx.Library.Toggles[flag] = self

	return self
end

return Toggle

