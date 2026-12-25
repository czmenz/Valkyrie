local Keybind = {}
Keybind.__index = Keybind

local function registerKeyLogic(ctx, opts, onStateChange)
	local input = ctx.Input
	local config = ctx.Config
	local utils = ctx.Utils

	local name = opts.Name or opts.Text or "Keybind"
	local flag = opts.Flag or name
	local mode = opts.Mode or "Toggle"
	local key = opts.Default
	local active = mode == "Always"
	local showInList = opts.ShowInList ~= false
	local callback = opts.Callback

	local kb = setmetatable({
		Ctx = ctx,
		Name = name,
		Flag = flag,
		Key = key,
		Mode = mode,
		Active = active,
		ShowInList = showInList,
		Callback = callback,
		_listening = false,
		_callbacks = {},
		_onUiRefresh = nil,
	}, Keybind)

	function kb:Matches(inputObj)
		if not self.Key or self._listening then
			return false
		end
		return inputObj.KeyCode == self.Key or inputObj.UserInputType == self.Key
	end

	local function emitState()
		if type(onStateChange) == "function" then
			onStateChange(kb.Active, kb.Mode)
		end
		input:_fireChanged()
		utils.SafeCall(kb.Callback, kb.Active)
		for _, fn in ipairs(kb._callbacks) do
			utils.SafeCall(fn, kb.Active)
		end
	end

	function kb:HandleBegan()
		if self.Mode == "Always" then
			return
		elseif self.Mode == "Hold" then
			self.Active = true
		elseif self.Mode == "Toggle" then
			self.Active = not self.Active
		end
		emitState()
	end

	function kb:HandleEnded()
		if self.Mode == "Hold" then
			self.Active = false
			emitState()
		end
	end

	function kb:GetDisplayState()
		if self.Mode == "Always" then
			return self.Key ~= nil
		end
		return self.Active and self.Key ~= nil
	end

	function kb:GetState()
		if self.Mode == "Always" then
			return true
		end
		return self.Active
	end

	function kb:SetMode(newMode)
		self.Mode = newMode
		if newMode == "Always" then
			self.Active = true
		elseif newMode == "Hold" then
			self.Active = false
		end
		if self._onUiRefresh then
			self._onUiRefresh()
		end
		input:_fireChanged()
	end

	function kb:SetValue(newKey, newMode)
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
		if self._onUiRefresh then
			self._onUiRefresh()
		end
		input:_fireChanged()
	end

	function kb:Get()
		return {
			Key = self.Key,
			Mode = self.Mode,
			ShowInList = self.ShowInList,
		}
	end

	function kb:Set(val)
		if type(val) == "table" then
			if val.ShowInList ~= nil then
				self.ShowInList = val.ShowInList == true
			end
			self:SetValue(val.Key, val.Mode)
		elseif typeof(val) == "EnumItem" then
			self:SetValue(val)
		end
	end

	function kb:OnChanged(fn)
		table.insert(self._callbacks, fn)
	end

	input:RegisterKeybind(kb)

	config:Register(flag .. "_Keybind", {
		IgnoreConfig = opts.IgnoreConfig,
		Get = function()
			return {
				__type = "Keybind",
				key = kb.Key and tostring(kb.Key) or nil,
				mode = kb.Mode,
				show = kb.ShowInList,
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
				if v.show ~= nil then
					kb.ShowInList = v.show == true
				end
				kb:SetValue(resolved, v.mode or "Toggle")
			end
		end,
	})
	ctx.Library.Options[flag] = kb

	return kb
end

local function wireBindCapture(ctx, kb, keyBtn)
	local utils = ctx.Utils
	local input = ctx.Input
	local maid = ctx.Maid
	local uis = utils.Services.UserInputService

	if uis then
		maid:Connect(uis.InputBegan, function(inputObj)
			if not kb._listening then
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
			kb._listening = false
			ctx.IsBindingKey = false
			kb.Key = picked
			if kb._onUiRefresh then
				kb._onUiRefresh()
			end
			input:_fireChanged()
			input:SyncBackdrop()
		end)
	end

	maid:Connect(keyBtn.MouseButton1Click, function()
		kb._listening = true
		ctx.IsBindingKey = true
		if kb._onUiRefresh then
			kb._onUiRefresh()
		end
		input:SyncBackdrop()
	end)
end

function Keybind.AttachRightClick(owner, opts)
	opts = opts or {}
	local ctx = owner.Ctx
	local utils = ctx.Utils
	local theme = ctx.Theme
	local input = ctx.Input
	local maid = ctx.Maid
	local window = ctx.Window

	local kb = registerKeyLogic(ctx, opts, function(active, mode)
		if owner.Set and mode ~= "Always" then
			owner:Set(active)
		end
	end)

	local popup = utils.Create("Frame", {
		Size = UDim2.fromOffset(224, 126),
		BackgroundTransparency = 0.05,
		BorderSizePixel = 0,
		Visible = false,
		ClipsDescendants = true,
		ZIndex = 225,
		Parent = window.PopupLayer,
	})
	utils.AddCorner(popup, 10)
	local popStroke = utils.AddStroke(popup, theme:Get("WindowBorder"), 1, 0.65)
	theme:Bind(popStroke, "Color", "WindowBorder")
	theme:Bind(popup, "BackgroundColor3", "PopupBg")

	local keyRowLabel = utils.Create("TextLabel", {
		Position = UDim2.fromOffset(12, 10),
		Size = UDim2.fromOffset(68, 22),
		BackgroundTransparency = 1,
		Font = theme.Font,
		TextSize = 12,
		Text = "Bind",
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 226,
		Parent = popup,
	})
	theme:Bind(keyRowLabel, "TextColor3", "TextRow")

	local clearBtn = utils.Create("TextButton", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -12, 0, 10),
		Size = UDim2.fromOffset(22, 22),
		BackgroundTransparency = 0.5,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Font = theme.Font,
		TextSize = 11,
		Text = "x",
		ZIndex = 227,
		Parent = popup,
	})
	utils.AddCorner(clearBtn, 6)
	theme:Bind(clearBtn, "BackgroundColor3", "ControlBg")
	theme:Bind(clearBtn, "TextColor3", "TextMuted")

	local keyBtn = utils.Create("TextButton", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -38, 0, 10),
		Size = UDim2.fromOffset(64, 22),
		BackgroundTransparency = 0.5,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Font = theme.MonoFont,
		TextSize = 11,
		ZIndex = 227,
		Parent = popup,
	})
	utils.AddCorner(keyBtn, 6)
	local keyStroke = utils.AddStroke(keyBtn, theme:Get("ControlBorder"), 1, 0.7)
	theme:Bind(keyStroke, "Color", "ControlBorder")
	theme:Bind(keyBtn, "BackgroundColor3", "ControlBg")
	theme:Bind(keyBtn, "TextColor3", "TextPrimary")

	local modeRow = utils.Create("Frame", {
		Position = UDim2.fromOffset(12, 42),
		Size = UDim2.new(1, -24, 0, 24),
		BackgroundTransparency = 1,
		ZIndex = 226,
		Parent = popup,
	})
	utils.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 4),
		Parent = modeRow,
	})

	local modeBtns = {}
	for idx, mName in ipairs({ "Toggle", "Hold", "Always" }) do
		local mBtn = utils.Create("TextButton", {
			Size = UDim2.new(0.333, -3, 1, 0),
			BackgroundTransparency = 0.55,
			BorderSizePixel = 0,
			AutoButtonColor = false,
			Font = theme.Font,
			TextSize = 11,
			Text = mName,
			LayoutOrder = idx,
			ZIndex = 227,
			Parent = modeRow,
		})
		utils.AddCorner(mBtn, 6)
		modeBtns[mName] = mBtn
		maid:Connect(mBtn.MouseButton1Click, function()
			kb:SetMode(mName)
		end)
	end

	local hotLbl = utils.Create("TextLabel", {
		Position = UDim2.fromOffset(12, 76),
		Size = UDim2.fromOffset(120, 20),
		BackgroundTransparency = 1,
		Font = theme.Font,
		TextSize = 12,
		Text = "Show in Hotkeys",
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 226,
		Parent = popup,
	})
	theme:Bind(hotLbl, "TextColor3", "TextRow")

	local hotTrack = utils.Create("TextButton", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -12, 0, 77),
		Size = UDim2.fromOffset(30, 18),
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = "",
		ZIndex = 227,
		Parent = popup,
	})
	utils.AddCorner(hotTrack, 999)
	local hotKnob = utils.Create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Size = UDim2.fromOffset(14, 14),
		BorderSizePixel = 0,
		ZIndex = 228,
		Parent = hotTrack,
	})
	utils.AddCorner(hotKnob, 999)

	local conflictLbl = utils.Create("TextLabel", {
		Position = UDim2.fromOffset(12, 102),
		Size = UDim2.new(1, -24, 0, 16),
		BackgroundTransparency = 1,
		Font = theme.Font,
		TextSize = 11,
		Text = "",
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 226,
		Parent = popup,
	})
	theme:Bind(conflictLbl, "TextColor3", "Warning")

	local function refreshPopup()
		keyBtn.Text = kb._listening and "..." or input.FormatKey(kb.Key)
		keyBtn.TextColor3 = kb._listening and theme:Get("Accent") or theme:Get("TextPrimary")
		keyStroke.Color = kb._listening and theme:Get("Accent") or theme:Get("ControlBorder")
		clearBtn.Visible = (kb.Key ~= nil)

		local conflicts = input:GetKeyConflicts(kb.Key, kb)
		if #conflicts > 0 then
			conflictLbl.Text = "Shared key: " .. tostring(conflicts[1].Name)
			conflictLbl.Visible = true
		else
			conflictLbl.Text = ""
			conflictLbl.Visible = false
		end

		for mName, mBtn in pairs(modeBtns) do
			local activeMode = (mName == kb.Mode)
			mBtn.BackgroundColor3 = activeMode and theme:Get("Accent") or theme:Get("ControlBg")
			mBtn.BackgroundTransparency = activeMode and 0 or 0.55
			mBtn.TextColor3 = activeMode and theme:Get("SwitchKnobOn") or theme:Get("TextRow")
		end

		hotTrack.BackgroundColor3 = kb.ShowInList and theme:Get("Accent") or theme:Get("SwitchOff")
		hotKnob.BackgroundColor3 = kb.ShowInList and theme:Get("SwitchKnobOn") or theme:Get("SwitchKnobOff")
		hotKnob.Position = kb.ShowInList and UDim2.new(0, 14, 0.5, 0) or UDim2.new(0, 2, 0.5, 0)
	end

	kb._onUiRefresh = refreshPopup
	theme:OnChanged(refreshPopup)

	maid:Connect(clearBtn.MouseButton1Click, function()
		kb._listening = false
		ctx.IsBindingKey = false
		kb:SetValue(nil)
		refreshPopup()
	end)

	maid:Connect(hotTrack.MouseButton1Click, function()
		kb.ShowInList = not kb.ShowInList
		refreshPopup()
		input:_fireChanged()
	end)

	wireBindCapture(ctx, kb, keyBtn)

	local menuOpen = false
	local function closeMenu()
		local changed = false
		if kb._listening then
			kb._listening = false
			ctx.IsBindingKey = false
			refreshPopup()
			changed = true
		end
		if menuOpen then
			menuOpen = false
			popup.Visible = false
			changed = true
		end
		if changed then
			input:SyncBackdrop()
		end
	end

	input:RegisterPopup({
		IsOpen = function()
			return menuOpen or kb._listening
		end,
		Close = closeMenu,
	})

	local function openNear(targetInst)
		if menuOpen then
			closeMenu()
			return
		end
		input:CloseAllPopups()
		refreshPopup()
		menuOpen = true
		local abs = targetInst.AbsolutePosition
		local sz = targetInst.AbsoluteSize
		popup.Position = UDim2.fromOffset(abs.X + sz.X - 224, abs.Y + sz.Y + 1)
		popup.Visible = true
		input:SyncBackdrop()
		utils.Tween(popup, TweenInfo.new(0.15, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
			Position = UDim2.fromOffset(abs.X + sz.X - 224, abs.Y + sz.Y + 4),
		})
	end

	function kb:OpenMenu(targetInst)
		openNear(targetInst or owner.Row)
	end

	refreshPopup()
	return kb
end

function Keybind.New(section, opts)
	opts = opts or {}
	local ctx = section.Ctx
	local utils = ctx.Utils
	local theme = ctx.Theme
	local input = ctx.Input
	local maid = ctx.Maid
	local window = ctx.Window

	local row = section:CreateRowShell(opts, 34)
	local holder = utils.Create("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -14, 0.5, 0),
		Size = UDim2.fromOffset(100, 24),
		BackgroundTransparency = 1,
		ZIndex = 7,
		Parent = row,
	})
	utils.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Parent = holder,
	})

	local badgeBtn = utils.Create("TextButton", {
		Size = UDim2.fromOffset(42, 22),
		BackgroundTransparency = 0.53,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Font = theme.MonoFont,
		TextSize = 11,
		ZIndex = 8,
		Parent = holder,
	})
	utils.AddCorner(badgeBtn, 6)
	local badgeStroke = utils.AddStroke(badgeBtn, theme:Get("ControlBorder"), 1, 0.72)
	theme:Bind(badgeStroke, "Color", "ControlBorder")
	theme:Bind(badgeBtn, "BackgroundColor3", "ControlBg")
	theme:Bind(badgeBtn, "TextColor3", "TextPrimary")

	local kb = registerKeyLogic(ctx, opts)

	local function refreshText()
		local str = kb._listening and "..." or input.FormatKey(kb.Key)
		badgeBtn.Text = str
		local bounds = utils.GetTextBounds(str, 11, theme.MonoFont, 120)
		badgeBtn.Size = UDim2.fromOffset(math.max(32, math.ceil(bounds.X) + 14), 22)
		badgeBtn.TextColor3 = kb._listening and theme:Get("Accent") or theme:Get("TextPrimary")
		badgeStroke.Color = kb._listening and theme:Get("Accent") or theme:Get("ControlBorder")
	end

	kb._onUiRefresh = refreshText
	theme:OnChanged(refreshText)
	wireBindCapture(ctx, kb, badgeBtn)

	input:RegisterPopup({
		IsOpen = function()
			return kb._listening
		end,
		Close = function()
			if kb._listening then
				kb._listening = false
				ctx.IsBindingKey = false
				refreshText()
				input:SyncBackdrop()
			end
		end,
	})

	refreshText()
	kb.Button = badgeBtn
	return kb
end

return Keybind
