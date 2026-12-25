local Keybind = {}
Keybind.__index = Keybind

local BLACKLISTED_KEYS = {
	[Enum.KeyCode.Escape] = true,
	[Enum.KeyCode.Backspace] = true,
}

local function createKeybindCore(ctx, button, opts)
	local utils = ctx.Utils
	local theme = ctx.Theme
	local input = ctx.Input
	local maid = ctx.Maid

	local name = opts.Name or opts.Text or "Keybind"
	local flag = opts.Flag or (name .. "_Keybind")
	local defaultKey = opts.Default
	if type(defaultKey) == "string" then
		defaultKey = input.DeserializeKey(defaultKey)
	end
	local defaultMode = opts.Mode or "Toggle"
	local showInList = opts.NoUI ~= true
	local parentToggle = opts.ParentToggle

	local self = setmetatable({
		Ctx = ctx,
		Button = button,
		Name = name,
		Flag = flag,
		Key = defaultKey,
		Mode = defaultMode,
		Active = (defaultMode == "Always"),
		Listening = false,
		Callback = opts.Callback,
		ChangedCallback = opts.ChangedCallback,
	}, Keybind)

	local id = flag .. "_" .. tostring(math.random(1000, 9999))

	local function updateText()
		if self.Listening then
			button.Text = "..."
			button.TextColor3 = theme:Get("Accent")
		else
			button.Text = input.FormatKey(self.Key)
			button.TextColor3 = self.Key and theme:Get("TextPrimary") or theme:Get("TextSecondary")
		end
		if showInList and ctx.Overlays then
			ctx.Overlays:RegisterKeybind(
				id,
				name,
				input.FormatKey(self.Key),
				self.Mode,
				self.Active
			)
		end
	end

	function self:GetState()
		if self.Mode == "Always" then
			return true
		end
		return self.Active
	end

	function self:SetKey(key, silent)
		self.Key = key
		updateText()
		if not silent then
			utils.SafeCall(self.ChangedCallback, key)
		end
	end

	function self:SetMode(mode)
		self.Mode = mode
		if mode == "Always" then
			self.Active = true
			if parentToggle then
				parentToggle:Set(true)
			end
		elseif mode == "Hold" then
			self.Active = false
		end
		updateText()
	end

	function self:SetValue(data)
		if type(data) == "table" then
			if data.Mode then
				self.Mode = data.Mode
			end
			self:SetKey(type(data.Key) == "string" and input.DeserializeKey(data.Key) or data.Key, true)
		else
			self:SetKey(type(data) == "string" and input.DeserializeKey(data) or data, true)
		end
	end

	if not opts.NoModeMenu then
		local window = ctx.Window
		local modeCard = utils.Create("Frame", {
			Name = "KeybindModePopup",
			Size = UDim2.fromOffset(82, 76),
			BorderSizePixel = 0,
			Visible = false,
			ZIndex = 220,
			Parent = window.PopupLayer,
		})
		utils.AddCorner(modeCard, 8)
		local stroke = utils.AddStroke(modeCard, theme:Get("CardBorder"), 1, 0)
		theme:Bind(stroke, "Color", "CardBorder")
		theme:Bind(modeCard, "BackgroundColor3", "PopupBg")

		utils.Create("UIPadding", {
			PaddingTop = UDim.new(0, 4),
			PaddingBottom = UDim.new(0, 4),
			PaddingLeft = UDim.new(0, 4),
			PaddingRight = UDim.new(0, 4),
			Parent = modeCard,
		})
		utils.Create("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 2),
			Parent = modeCard,
		})

		local modeButtons = {}
		local function refreshModes()
			for m, b in pairs(modeButtons) do
				b.TextColor3 = (self.Mode == m) and theme:Get("Accent") or theme:Get("TextPrimary")
			end
		end

		for i, modeName in ipairs({ "Toggle", "Hold", "Always" }) do
			local mBtn = utils.Create("TextButton", {
				Size = UDim2.new(1, 0, 0, 21),
				BackgroundTransparency = 1,
				Font = theme.Font,
				TextSize = 12,
				Text = modeName,
				AutoButtonColor = false,
				LayoutOrder = i,
				ZIndex = 222,
				Parent = modeCard,
			})
			utils.AddCorner(mBtn, 5)
			modeButtons[modeName] = mBtn
			maid:Connect(mBtn.MouseButton1Click, function()
				self:SetMode(modeName)
				refreshModes()
				modeCard.Visible = false
			end)
			maid:Connect(mBtn.MouseEnter, function()
				mBtn.BackgroundTransparency = 0
				mBtn.BackgroundColor3 = theme:Get("ControlHover")
			end)
			maid:Connect(mBtn.MouseLeave, function()
				mBtn.BackgroundTransparency = 1
			end)
		end

		input:RegisterPopup({
			Frame = modeCard,
			IgnoreFrames = { button },
			IsOpen = function()
				return modeCard.Visible
			end,
			OnClose = function()
				modeCard.Visible = false
			end,
		})

		maid:Connect(button.MouseButton2Click, function()
			if self.Listening then
				return
			end
			input:CloseAllPopups()
			refreshModes()
			local layerPos = window.PopupLayer.AbsolutePosition
			local btnPos = button.AbsolutePosition
			local btnSize = button.AbsoluteSize
			modeCard.Position = UDim2.fromOffset(
				btnPos.X - layerPos.X + btnSize.X - 82,
				btnPos.Y - layerPos.Y + btnSize.Y + 4
			)
			modeCard.Visible = true
		end)
	end

	maid:Connect(button.MouseButton1Click, function()
		if self.Listening then
			return
		end
		input:CloseAllPopups()
		self.Listening = true
		ctx.IsBindingKey = true
		updateText()
	end)

	maid:Connect(input.UIS.InputBegan, function(inputObj, gameProcessed)
		if self.Listening then
			local picked = nil
			if inputObj.UserInputType == Enum.UserInputType.Keyboard then
				if BLACKLISTED_KEYS[inputObj.KeyCode] then
					self.Listening = false
					ctx.IsBindingKey = false
					self:SetKey(nil)
					return
				end
				if inputObj.KeyCode ~= Enum.KeyCode.Unknown then
					picked = inputObj.KeyCode
				end
			elseif inputObj.UserInputType == Enum.UserInputType.MouseButton1
				or inputObj.UserInputType == Enum.UserInputType.MouseButton2
				or inputObj.UserInputType == Enum.UserInputType.MouseButton3
			then
				picked = inputObj.UserInputType
			end

			if picked then
				self.Listening = false
				task.defer(function()
					ctx.IsBindingKey = false
				end)
				self:SetKey(picked)
			end
			return
		end

		if gameProcessed or ctx.IsBindingKey then
			return
		end
		if input.IsKeyMatch(inputObj, self.Key) then
			if self.Mode == "Toggle" then
				if parentToggle and not opts.NoSyncToggle then
					self.Active = not parentToggle.Value
					parentToggle:Set(self.Active)
				else
					self.Active = not self.Active
				end
				updateText()
				utils.SafeCall(self.Callback, self.Active)
			elseif self.Mode == "Hold" then
				self.Active = true
				if parentToggle and not opts.NoSyncToggle then
					parentToggle:Set(true)
				end
				updateText()
				utils.SafeCall(self.Callback, true)
			end
		end
	end)

	maid:Connect(input.UIS.InputEnded, function(inputObj)
		if self.Listening then
			return
		end
		if self.Mode == "Hold" and input.IsKeyMatch(inputObj, self.Key) then
			self.Active = false
			if parentToggle and not opts.NoSyncToggle then
				parentToggle:Set(false)
			end
			updateText()
			utils.SafeCall(self.Callback, false)
		end
	end)

	theme:OnChanged(updateText)
	updateText()

	ctx.Config:Register(flag, {
		Type = "Keybind",
		IgnoreConfig = opts.IgnoreConfig,
		Get = function()
			return { Key = self.Key, Mode = self.Mode }
		end,
		Set = function(v)
			self:SetValue(v)
		end,
	})

	if ctx.Library and ctx.Library.Options then
		ctx.Library.Options[flag] = self
	end

	return self
end

function Keybind.New(section, opts)
	opts = opts or {}
	local ctx = section.Ctx
	local utils = ctx.Utils
	local theme = ctx.Theme

	local row = section:CreateRowShell(opts)

	local btn = utils.Create("TextButton", {
		Position = UDim2.new(1, -14, 0.5, 0),
		AnchorPoint = Vector2.new(1, 0.5),
		Size = UDim2.fromOffset(66, 23),
		BorderSizePixel = 0,
		Font = theme.Font,
		TextSize = 11,
		Text = "None",
		AutoButtonColor = false,
		ZIndex = 7,
		Parent = row,
	})
	utils.AddCorner(btn, 6)
	local stroke = utils.AddStroke(btn, theme:Get("ControlBorder"), 1, 0.25)
	theme:Bind(stroke, "Color", "ControlBorder")
	theme:Bind(btn, "BackgroundColor3", "ControlBg")

	local kb = createKeybindCore(ctx, btn, opts)
	kb.Row = row
	return kb
end

function Keybind.NewInline(toggle, opts, order)
	local ctx = toggle.Ctx
	local utils = ctx.Utils
	local theme = ctx.Theme

	local btn = utils.Create("TextButton", {
		Name = "InlineKeybind",
		Size = UDim2.fromOffset(52, 21),
		BorderSizePixel = 0,
		Font = theme.Font,
		TextSize = 11,
		Text = "None",
		AutoButtonColor = false,
		LayoutOrder = order or 1,
		ZIndex = 7,
		Parent = toggle.AddonsHolder,
	})
	utils.AddCorner(btn, 6)
	local stroke = utils.AddStroke(btn, theme:Get("ControlBorder"), 1, 0.25)
	theme:Bind(stroke, "Color", "ControlBorder")
	theme:Bind(btn, "BackgroundColor3", "ControlBg")

	return createKeybindCore(ctx, btn, opts)
end

return Keybind

