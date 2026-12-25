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

	local row, titleLbl = section:CreateRowShell(opts, 37)

	local hitBtn = utils.Create("TextButton", {
		Size = UDim2.new(1, -14, 1, 0),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 6,
		Parent = row,
	})

	local rightHolder = utils.Create("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -14, 0.5, 0),
		Size = UDim2.fromOffset(170, 24),
		BackgroundTransparency = 1,
		ZIndex = 7,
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

	local trackBtn = utils.Create("TextButton", {
		Size = UDim2.fromOffset(32, 19),
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = "",
		LayoutOrder = 100,
		ZIndex = 8,
		Parent = rightHolder,
	})
	utils.AddCorner(trackBtn, 999)

	local knob = utils.Create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Size = UDim2.fromOffset(15, 15),
		BorderSizePixel = 0,
		ZIndex = 9,
		Parent = trackBtn,
	})
	utils.AddCorner(knob, 999)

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
		local targetBg = self.Value and theme:Get("SwitchOn") or theme:Get("SwitchOff")
		local targetKnob = self.Value and theme:Get("SwitchKnobOn") or theme:Get("SwitchKnobOff")
		local targetPos = self.Value and UDim2.new(0, 15, 0.5, 0) or UDim2.new(0, 2, 0.5, 0)
		local targetTxt = self.Value and theme:Get("TextPrimary") or theme:Get("TextRow")

		if animate then
			local info = TweenInfo.new(0.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)
			utils.Tween(trackBtn, info, { BackgroundColor3 = targetBg })
			utils.Tween(knob, info, { Position = targetPos, BackgroundColor3 = targetKnob })
			utils.Tween(titleLbl, info, { TextColor3 = targetTxt })
		else
			trackBtn.BackgroundColor3 = targetBg
			knob.Position = targetPos
			knob.BackgroundColor3 = targetKnob
			titleLbl.TextColor3 = targetTxt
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
		kbOpts.Name = kbOpts.Name or text
		if self._boundKey then
			self._boundKey:SetValue(kbOpts.Default, kbOpts.Mode)
			return self._boundKey
		end
		self._boundKey = ctx.Elements.Keybind.AttachRightClick(self, kbOpts)
		return self._boundKey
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

		local dotsBtn = utils.Create("TextButton", {
			Size = UDim2.fromOffset(20, 20),
			BackgroundTransparency = 1,
			Text = "",
			AutoButtonColor = false,
			LayoutOrder = order,
			ZIndex = 8,
			Parent = self.RightHolder,
		})
		utils.AddCorner(dotsBtn, 5)

		local dotsIcon = utils.Create("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(14, 14),
			BackgroundTransparency = 1,
			ZIndex = 9,
			Parent = dotsBtn,
		})
		bindIcon(ctx, dotsIcon, "more-horizontal")
		theme:Bind(dotsIcon, "ImageColor3", "TextMuted")

		local popupCard = utils.Create("Frame", {
			Size = UDim2.fromOffset(220, 30),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = theme:GetTransparency("PopupBg"),
			BorderSizePixel = 0,
			Visible = false,
			ClipsDescendants = true,
			ZIndex = 220,
			Parent = window.PopupLayer,
		})
		utils.AddCorner(popupCard, 12)
		local pStroke = utils.AddStroke(popupCard, theme:Get("WindowBorder"), 1, theme:GetTransparency("WindowBorder"))
		theme:Bind(pStroke, "Color", "WindowBorder")
		theme:BindTransparency(pStroke, "Transparency", "WindowBorder")
		theme:Bind(popupCard, "BackgroundColor3", "PopupBg")
		theme:BindTransparency(popupCard, "BackgroundTransparency", "PopupBg")
		if window.AddPopupShadow then
			window:AddPopupShadow(popupCard, 12, 219)
		end

		local itemsHolder = utils.Create("Frame", {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			ZIndex = 221,
			Parent = popupCard,
		})
		utils.Create("UIPadding", {
			PaddingTop = UDim.new(0, 4),
			PaddingBottom = UDim.new(0, 4),
			Parent = itemsHolder,
		})
		utils.Create("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 0),
			Parent = itemsHolder,
		})

		local subSection = setmetatable({
			Tab = section.Tab,
			Window = window,
			Ctx = ctx,
			Title = text .. " Settings",
			Wrapper = popupCard,
			Card = popupCard,
			ItemsHolder = itemsHolder,
			_rows = {},
			_itemOrder = 0,
		}, getmetatable(section))

		if type(buildFn) == "function" then
			buildFn(subSection)
		end

		local openState = false
		local function closePopup()
			if not openState then
				return
			end
			openState = false
			popupCard.Visible = false
			input:SyncBackdrop()
			utils.Tween(dotsIcon, TweenInfo.new(0.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), { ImageColor3 = theme:Get("TextMuted") })
		end

		input:RegisterPopup({
			IsOpen = function()
				return openState
			end,
			Close = closePopup,
		})

		maid:Connect(dotsBtn.MouseEnter, function()
			utils.Tween(dotsIcon, TweenInfo.new(0.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), { ImageColor3 = theme:Get("TextPrimary") })
		end)
		maid:Connect(dotsBtn.MouseLeave, function()
			if not openState then
				utils.Tween(dotsIcon, TweenInfo.new(0.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), { ImageColor3 = theme:Get("TextMuted") })
			end
		end)
		maid:Connect(dotsBtn.MouseButton1Click, function()
			if openState then
				closePopup()
				return
			end
			input:CloseAllPopups()
			openState = true
			local s = math.max(theme:GetScale(), 0.01)
			local abs = dotsBtn.AbsolutePosition
			local sz = dotsBtn.AbsoluteSize
			local ax, ay = abs.X / s, abs.Y / s
			local ah = sz.Y / s
			popupCard.Position = UDim2.fromOffset(ax - 188, ay + ah + 2)
			popupCard.Visible = true
			input:SyncBackdrop()
			utils.Tween(dotsIcon, TweenInfo.new(0.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), { ImageColor3 = theme:Get("Accent") })
			utils.Tween(popupCard, TweenInfo.new(0.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
				Position = UDim2.fromOffset(ax - 188, ay + ah + 6),
			})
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

	local function openBindMenu()
		if not self._boundKey then
			self:AddKeybind({ Name = text, Flag = flag .. "_Bind", Default = nil, ShowInList = true })
		end
		self._boundKey:OpenMenu(row)
	end

	maid:Connect(hitBtn.MouseButton1Click, toggleAction)
	maid:Connect(trackBtn.MouseButton1Click, toggleAction)
	maid:Connect(hitBtn.MouseButton2Click, openBindMenu)
	maid:Connect(trackBtn.MouseButton2Click, openBindMenu)

	if opts.Keybind then
		self:AddKeybind(type(opts.Keybind) == "table" and opts.Keybind or { Name = text })
	end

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

