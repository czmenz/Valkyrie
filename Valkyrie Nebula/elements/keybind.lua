local Keybind = {}
Keybind.__index = Keybind

local function createKeybindWidget(ctx, parentContainer, layoutOrder, opts)
	opts = opts or {}
	local utils = ctx.Utils
	local theme = ctx.Theme
	local input = ctx.Input
	local maid = ctx.Maid
	local config = ctx.Config
	local window = ctx.Window

	local name = opts.Name or opts.Text or "Keybind"
	local flag = opts.Flag or name
	local mode = opts.Mode or "Toggle"
	local key = opts.Default
	local active = mode == "Always"
	local callback = opts.Callback
	local showInList = opts.ShowInList ~= false

	local badgeBtn = utils.Create("TextButton", {
		Size = UDim2.fromOffset(38, 20),
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Font = theme.MonoFont,
		TextSize = 10,
		LayoutOrder = layoutOrder or 1,
		ZIndex = 8,
		Parent = parentContainer,
	})
	utils.AddCorner(badgeBtn, 5)
	local badgeStroke = utils.AddStroke(badgeBtn, theme:Get("ControlBorder"), 1, 0.15)
	theme:Bind(badgeStroke, "Color", "ControlBorder")
	theme:Bind(badgeBtn, "BackgroundColor3", "ControlBg")
	theme:Bind(badgeBtn, "TextColor3", "TextPrimary")

	local modeMenu = utils.Create("Frame", {
		Size = UDim2.fromOffset(92, 82),
		BorderSizePixel = 0,
		Visible = false,
		ClipsDescendants = true,
		ZIndex = 225,
		Parent = window.PopupLayer,
	})
	utils.AddCorner(modeMenu, 7)
	local menuStroke = utils.AddStroke(modeMenu, theme:Get("ControlBorder"), 1, 0)
	theme:Bind(menuStroke, "Color", "ControlBorder")
	theme:Bind(modeMenu, "BackgroundColor3", "PopupBg")
	utils.Create("UIPadding", {
		PaddingTop = UDim.new(0, 4),
		PaddingBottom = UDim.new(0, 4),
		PaddingLeft = UDim.new(0, 4),
		PaddingRight = UDim.new(0, 4),
		Parent = modeMenu,
	})
	utils.Create("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 2),
		Parent = modeMenu,
	})

	local self = setmetatable({
		Ctx = ctx,
		Name = name,
		Flag = flag,
		Key = key,
		Mode = mode,
		Active = active,
		ShowInList = showInList,
		Callback = callback,
		Button = badgeBtn,
		_listening = false,
		_menuOpen = false,
		_modeButtons = {},
		_callbacks = {},
	}, Keybind)

	local function refreshText()
		local str = self._listening and "..." or input.FormatKey(self.Key)
		badgeBtn.Text = str
		local bounds = utils.GetTextBounds(str, 10, theme.MonoFont, 120)
		badgeBtn.Size = UDim2.fromOffset(math.max(28, math.ceil(bounds.X) + 14), 20)
		badgeBtn.TextColor3 = self._listening and theme:Get("Accent") or theme:Get("TextPrimary")
		badgeStroke.Color = self._listening and theme:Get("Accent") or theme:Get("ControlBorder")

		for mName, mBtn in pairs(self._modeButtons) do
			local selected = mName == self.Mode
			mBtn.TextColor3 = selected and theme:Get("Accent") or theme:Get("TextPrimary")
		end
	end

	for idx, mName in ipairs({ "Toggle", "Hold", "Always" }) do
		local mBtn = utils.Create("TextButton", {
			Size = UDim2.new(1, 0, 0, 22),
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			Font = theme.Font,
			TextSize = 11,
			Text = mName,
			LayoutOrder = idx,
			ZIndex = 226,
			Parent = modeMenu,
		})
		utils.AddCorner(mBtn, 5)
		self._modeButtons[mName] = mBtn

		maid:Connect(mBtn.MouseEnter, function()
			mBtn.BackgroundColor3 = theme:Get("ControlHover")
			utils.Tween(mBtn, TweenInfo.new(0.1, Enum.EasingStyle.Quad), { BackgroundTransparency = 0 })
		end)
		maid:Connect(mBtn.MouseLeave, function()
			utils.Tween(mBtn, TweenInfo.new(0.1, Enum.EasingStyle.Quad), { BackgroundTransparency = 1 })
		end)
		maid:Connect(mBtn.MouseButton1Click, function()
			self:SetMode(mName)
			self:CloseModeMenu()
		end)
	end

	function self:Matches(inputObj)
		if not self.Key or self._listening then
			return false
		end
		return inputObj.KeyCode == self.Key or inputObj.UserInputType == self.Key
	end

	function self:HandleBegan()
		if self.Mode == "Always" then
			return
		elseif self.Mode == "Hold" then
			self.Active = true
		elseif self.Mode == "Toggle" then
			self.Active = not self.Active
		end
		input:_fireChanged()
		utils.SafeCall(self.Callback, self.Active)
		for _, fn in ipairs(self._callbacks) do
			utils.SafeCall(fn, self.Active)
		end
	end

	function self:HandleEnded()
		if self.Mode == "Hold" then
			self.Active = false
			input:_fireChanged()
			utils.SafeCall(self.Callback, self.Active)
			for _, fn in ipairs(self._callbacks) do
				utils.SafeCall(fn, self.Active)
			end
		end
	end

	function self:GetDisplayState()
		if self.Mode == "Always" then
			return true
		end
		return self.Active and self.Key ~= nil
	end

	function self:GetState()
		if self.Mode == "Always" then
			return true
		end
		return self.Active
	end

	function self:SetMode(newMode)
		self.Mode = newMode
		if newMode == "Always" then
			self.Active = true
		elseif newMode == "Hold" then
			self.Active = false
		end
		refreshText()
		input:_fireChanged()
	end

	function self:SetValue(newKey, newMode)
		if typeof(newKey) == "EnumItem" or newKey == nil then
			self.Key = newKey
		elseif type(newKey) == "table" then
			self.Key = newKey.Key
			if newKey.Mode then
				self.Mode = newKey.Mode
			end
		end
		if newMode then
			self.Mode = newMode
		end
		refreshText()
		input:_fireChanged()
	end

	function self:Get()
		return {
			Key = self.Key,
			Mode = self.Mode,
		}
	end

	function self:Set(val)
		if type(val) == "table" then
			self:SetValue(val.Key, val.Mode)
		elseif typeof(val) == "EnumItem" then
			self:SetValue(val)
		end
	end

	function self:CloseModeMenu()
		local changed = false
		if self._listening then
			self._listening = false
			ctx.IsBindingKey = false
			refreshText()
			changed = true
		end
		if self._menuOpen then
			self._menuOpen = false
			changed = true
			self._menuToken = (self._menuToken or 0) + 1
			modeMenu.Visible = false
		end
		if changed then
			input:SyncBackdrop()
		end
	end

	function self:OnChanged(fn)
		table.insert(self._callbacks, fn)
	end

	input:RegisterPopup({
		IsOpen = function()
			return self._menuOpen or self._listening
		end,
		Close = function()
			self:CloseModeMenu()
		end,
	})

	maid:Connect(badgeBtn.MouseButton1Click, function()
		input:CloseAllPopups()
		self._listening = true
		ctx.IsBindingKey = true
		refreshText()
		input:SyncBackdrop()
	end)

	maid:Connect(badgeBtn.MouseButton2Click, function()
		if self._menuOpen then
			self:CloseModeMenu()
			return
		end
		input:CloseAllPopups()
		self._menuOpen = true
		self._menuToken = (self._menuToken or 0) + 1
		local abs = badgeBtn.AbsolutePosition
		local sz = badgeBtn.AbsoluteSize
		modeMenu.Position = UDim2.fromOffset(abs.X, abs.Y + sz.Y + 1)
		modeMenu.BackgroundTransparency = 0.35
		menuStroke.Transparency = 0.6
		modeMenu.Visible = true
		input:SyncBackdrop()
		utils.Tween(modeMenu, TweenInfo.new(0.16, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
			Position = UDim2.fromOffset(abs.X, abs.Y + sz.Y + 4),
			BackgroundTransparency = 0,
		})
		utils.Tween(menuStroke, TweenInfo.new(0.14, Enum.EasingStyle.Quad), { Transparency = 0 })
	end)

	local uis = utils.Services.UserInputService
	if uis then
		maid:Connect(uis.InputBegan, function(inputObj)
			if not self._listening then
				return
			end
			local picked = nil
			if inputObj.UserInputType == Enum.UserInputType.Keyboard then
				if inputObj.KeyCode == Enum.KeyCode.Escape or inputObj.KeyCode == Enum.KeyCode.Backspace then
					picked = nil
				elseif not input:IsIgnored(inputObj.KeyCode) then
					picked = inputObj.KeyCode
				else
					return
				end
			elseif inputObj.UserInputType == Enum.UserInputType.MouseButton2 or inputObj.UserInputType == Enum.UserInputType.MouseButton3 then
				picked = inputObj.UserInputType
			else
				return
			end
			self._listening = false
			ctx.IsBindingKey = false
			self.Key = picked
			refreshText()
			input:_fireChanged()
			input:SyncBackdrop()
		end)
	end

	refreshText()
	theme:OnChanged(refreshText)
	input:RegisterKeybind(self)

	config:Register(flag .. "_Keybind", {
		IgnoreConfig = opts.IgnoreConfig,
		Get = function()
			return {
				__type = "Keybind",
				key = self.Key and tostring(self.Key) or nil,
				mode = self.Mode,
			}
		end,
		Set = function(v)
			if type(v) == "table" then
				local resolved = nil
				if type(v.key) == "string" then
					local parts = v.key:split(".")
					if #parts == 3 and parts[1] == "Enum" and Enum[parts[2]] then
						resolved = Enum[parts[2]][parts[3]]
					end
				end
				self:SetValue(resolved, v.mode or "Toggle")
			end
		end,
	})
	ctx.Library.Options[flag] = self

	return self
end

function Keybind.New(section, opts)
	opts = opts or {}
	local row = section:CreateRowShell(opts, 30)
	local holder = section.Ctx.Utils.Create("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0.5, 0),
		Size = UDim2.fromOffset(100, 22),
		BackgroundTransparency = 1,
		ZIndex = 7,
		Parent = row,
	})
	section.Ctx.Utils.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Parent = holder,
	})
	return createKeybindWidget(section.Ctx, holder, 1, opts)
end

function Keybind.AttachInline(owner, container, order, opts)
	return createKeybindWidget(owner.Ctx, container, order, opts)
end

return Keybind

