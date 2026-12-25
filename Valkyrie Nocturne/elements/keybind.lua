local Keybind = {}
Keybind.__index = Keybind

local MENU_KEYBIND_LIMIT = 128

local function bindIcon(ctx, img, name)
	if ctx.Icons and ctx.Icons.Bind then
		ctx.Icons.Bind(img, name)
	elseif ctx.Icons and ctx.Icons.Get then
		img.Image = ctx.Icons.Get(name)
	end
end

local function makeBindId(counter)
	return string.format("%08x%08x%08x%08x", os.time(), math.random(0, 0x7FFFFFFF), counter or 1, math.random(0, 0x7FFFFFFF))
end

local function deserializeKey(raw)
	if typeof(raw) == "EnumItem" then
		return raw
	end
	if type(raw) == "string" and raw ~= "" then
		local parts = raw:split(".")
		if #parts == 3 and parts[1] == "Enum" and Enum[parts[2]] then
			return Enum[parts[2]][parts[3]]
		end
	end
	return nil
end

local function createBindEntry(ctx, owner, opts, onChanged, idCounter)
	local input = ctx.Input
	local utils = ctx.Utils

	local name = tostring(opts.Name or opts.Text or (owner and owner.Flag) or "Keybind")
	local mode = opts.Mode or "Toggle"
	local key = opts.Default ~= nil and opts.Default or opts.Key
	local overrideVal = opts.Value
	if overrideVal == nil then
		overrideVal = true
	end
	local active = (mode == "Always")
	local showInList = opts.ShowInList ~= false

	local entry = {
		Ctx = ctx,
		Owner = owner,
		Id = opts.Id or makeBindId(idCounter),
		Name = name,
		Flag = opts.Flag or name,
		Key = key,
		Mode = mode,
		Active = active,
		ShowInList = showInList,
		OverrideValue = overrideVal,
		Callback = opts.Callback,
		_listening = false,
		_captureReady = false,
		_retiring = false,
		_callbacks = {},
		_onUiRefresh = nil,
	}

	function entry:Matches(inputObj)
		if self._retiring or not self.Key or self._listening then
			return false
		end
		return inputObj.KeyCode == self.Key or inputObj.UserInputType == self.Key
	end

	local function emit()
		if type(onChanged) == "function" then
			onChanged(entry)
		end
		input:_fireChanged()
		utils.SafeCall(entry.Callback, entry.Active)
		for _, fn in ipairs(entry._callbacks) do
			utils.SafeCall(fn, entry.Active)
		end
	end

	function entry:HandleBegan()
		if self._retiring then
			return
		end
		if self.Mode == "Always" then
			return
		elseif self.Mode == "Hold" then
			self.Active = true
		else
			self.Active = not self.Active
		end
		emit()
	end

	function entry:HandleEnded()
		if self._retiring then
			return
		end
		if self.Mode == "Hold" then
			self.Active = false
			emit()
		end
	end

	function entry:GetDisplayState()
		if self._retiring then
			return false
		end
		if self.Mode == "Always" then
			return self.Key ~= nil
		end
		return self.Active and self.Key ~= nil
	end

	function entry:GetDisplayValue()
		return self.OverrideValue
	end

	function entry:GetState()
		if self.Mode == "Always" then
			return true
		end
		return self.Active
	end

	function entry:SetMode(newMode)
		self.Mode = newMode or "Toggle"
		if self.Mode == "Always" then
			self.Active = true
		elseif self.Mode == "Hold" then
			self.Active = false
		end
		if self._onUiRefresh then
			self._onUiRefresh()
		end
		emit()
	end

	function entry:SetValue(newKey, newMode)
		if typeof(newKey) == "EnumItem" or newKey == nil then
			self.Key = newKey
		elseif type(newKey) == "table" then
			self.Key = newKey.Key
			if newKey.Mode then
				self.Mode = newKey.Mode
			end
			if newKey.Value ~= nil then
				self.OverrideValue = newKey.Value
			end
		end
		if newMode then
			self.Mode = newMode
		end
		if self.Mode == "Always" then
			self.Active = true
		end
		if self._onUiRefresh then
			self._onUiRefresh()
		end
		emit()
	end

	function entry:Get()
		return {
			Key = self.Key,
			Mode = self.Mode,
			ShowInList = self.ShowInList,
			Value = self.OverrideValue,
		}
	end

	function entry:Set(val)
		if type(val) == "table" then
			if val.ShowInList ~= nil then
				self.ShowInList = val.ShowInList == true
			end
			if val.Value ~= nil then
				self.OverrideValue = val.Value
			end
			self:SetValue(val.Key, val.Mode)
		elseif typeof(val) == "EnumItem" then
			self:SetValue(val)
		end
	end

	function entry:OnChanged(fn)
		table.insert(self._callbacks, fn)
	end

	if #input:GetAllKeybinds() < MENU_KEYBIND_LIMIT then
		input:RegisterKeybind(entry)
	end
	return entry
end

local function wireBindCapture(ctx, getTargetBind, keyBtn, onCaptured)
	local utils = ctx.Utils
	local input = ctx.Input
	local maid = ctx.Maid
	local uis = utils.Services.UserInputService

	if uis then
		maid:Connect(uis.InputBegan, function(inputObj)
			local kb = getTargetBind()
			if not kb or not kb._listening or not kb._captureReady then
				return
			end
			local picked = nil
			if inputObj.UserInputType == Enum.UserInputType.Keyboard then
				if inputObj.KeyCode == Enum.KeyCode.Escape then
					picked = nil
				elseif not input:IsIgnored(inputObj.KeyCode) then
					picked = inputObj.KeyCode
				else
					return
				end
			elseif inputObj.UserInputType == Enum.UserInputType.MouseButton1
				or inputObj.UserInputType == Enum.UserInputType.MouseButton2
				or inputObj.UserInputType == Enum.UserInputType.MouseButton3 then
				picked = inputObj.UserInputType
			else
				return
			end
			kb._listening = false
			kb._captureReady = false
			ctx.IsBindingKey = false
			kb.Key = picked
			if kb._onUiRefresh then
				kb._onUiRefresh()
			end
			if type(onCaptured) == "function" then
				onCaptured(kb)
			end
			input:_fireChanged()
			input:SyncBackdrop()
		end)
	end

	maid:Connect(keyBtn.MouseButton1Click, function()
		local kb = getTargetBind()
		if not kb then
			return
		end
		kb._listening = true
		kb._captureReady = false
		ctx.IsBindingKey = true
		if kb._onUiRefresh then
			kb._onUiRefresh()
		end
		input:SyncBackdrop()
		task.defer(function()
			if kb._listening then
				kb._captureReady = true
			end
		end)
	end)
end

function Keybind.AttachRightClick(owner, opts)
	opts = opts or {}
	local ctx = owner.Ctx
	local utils = ctx.Utils
	local theme = ctx.Theme
	local input = ctx.Input
	local maid = ctx.Maid
	local config = ctx.Config
	local window = ctx.Window

	local baseFlag = opts.Flag or (owner.Flag and (owner.Flag .. "_Keybind")) or "Keybind"
	local targetName = tostring(opts.Name or opts.Text or owner.Flag or "Option")
	local targetPath = tostring(opts.Path or (owner.Section and (owner.Section.Title .. " / " .. targetName)) or targetName)
	local binds = {}
	local bindSeq = 0
	local editorBind = nil
	local applyingOverride = false
	local baseValue = owner.Get and owner:Get() or false

	if owner.OnChanged then
		owner:OnChanged(function(val)
			if not applyingOverride then
				baseValue = val
			end
		end)
	end

	local function recomputeTargetOverride()
		if not owner.Set then
			return
		end
		local hasOverride = false
		local nextVal = baseValue
		for _, b in ipairs(binds) do
			if not b._retiring and b.Active and (b.Key ~= nil or b.Mode == "Always") then
				hasOverride = true
				nextVal = (b.OverrideValue == true)
			end
		end
		applyingOverride = true
		owner:Set(hasOverride and nextVal or baseValue)
		applyingOverride = false
	end

	local popup = utils.Create("Frame", {
		Size = UDim2.fromOffset(204, 120),
		BackgroundTransparency = theme:GetTransparency("PopupBg"),
		BorderSizePixel = 0,
		Visible = false,
		ClipsDescendants = true,
		ZIndex = 225,
		Parent = window.PopupLayer,
	})
	utils.AddCorner(popup, 10)
	local popStroke = utils.AddStroke(popup, theme:Get("WindowBorder"), 1, theme:GetTransparency("WindowBorder"))
	theme:Bind(popStroke, "Color", "WindowBorder")
	theme:BindTransparency(popStroke, "Transparency", "WindowBorder")
	theme:Bind(popup, "BackgroundColor3", "PopupBg")
	theme:BindTransparency(popup, "BackgroundTransparency", "PopupBg")
	if window.AddPopupShadow then
		window:AddPopupShadow(popup, 10, 224)
	end

	local rootWrap = utils.Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 226,
		Parent = popup,
	})
	utils.AddPadding(rootWrap, 7, 7, 7, 7)

	local listScroll = utils.Create("ScrollingFrame", {
		Size = UDim2.new(1, 0, 0, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 2,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ZIndex = 226,
		Parent = rootWrap,
	})
	theme:Bind(listScroll, "ScrollBarImageColor3", "TextMuted")
	utils.Create("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 0),
		Parent = listScroll,
	})

	local actionsWrap = utils.Create("Frame", {
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.new(1, 0, 0, 85),
		BackgroundTransparency = 1,
		ZIndex = 226,
		Parent = rootWrap,
	})
	utils.Create("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 0),
		Parent = actionsWrap,
	})

	local function createMenuBtn(parent, order, iconName, labelText, textColorKey)
		local btn = utils.Create("TextButton", {
			Size = UDim2.new(1, 0, 0, 26),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			AutoButtonColor = false,
			Text = "",
			LayoutOrder = order,
			ZIndex = 227,
			Parent = parent,
		})
		utils.AddCorner(btn, 7)
		theme:Bind(btn, "BackgroundColor3", "SidebarActive")

		local ico = utils.Create("ImageLabel", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 12, 0.5, 0),
			Size = UDim2.fromOffset(13, 13),
			BackgroundTransparency = 1,
			ZIndex = 228,
			Parent = btn,
		})
		bindIcon(ctx, ico, iconName)
		theme:Bind(ico, "ImageColor3", textColorKey or "TextRow")

		local lbl = utils.Create("TextLabel", {
			Position = UDim2.fromOffset(32, 0),
			Size = UDim2.new(1, -44, 1, 0),
			BackgroundTransparency = 1,
			Font = theme.RegularFont,
			TextSize = theme.TextSize,
			Text = labelText,
			TextTruncate = Enum.TextTruncate.AtEnd,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Center,
			ZIndex = 228,
			Parent = btn,
		})
		theme:Bind(lbl, "TextColor3", textColorKey or "TextRow")

		return btn, ico, lbl
	end

	local newBtn, newIco, newLbl = createMenuBtn(actionsWrap, 1, "plus", "New Hotkey")

	local sepWrap = utils.Create("Frame", {
		Size = UDim2.new(1, 0, 0, 7),
		BackgroundTransparency = 1,
		LayoutOrder = 2,
		ZIndex = 226,
		Parent = actionsWrap,
	})
	local sepLine = utils.Create("Frame", {
		Position = UDim2.fromOffset(0, 3),
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundTransparency = theme:GetTransparency("Divider"),
		BorderSizePixel = 0,
		ZIndex = 226,
		Parent = sepWrap,
	})
	theme:Bind(sepLine, "BackgroundColor3", "Divider")
	theme:BindTransparency(sepLine, "BackgroundTransparency", "Divider")

	local copyBtn, copyIco, copyLbl = createMenuBtn(actionsWrap, 3, "copy", "Copy Path")
	local resetBtn, resetIco, resetLbl = createMenuBtn(actionsWrap, 4, "rotate-ccw", "Reset", "Danger")

	local flyout = utils.Create("Frame", {
		Size = UDim2.fromOffset(234, 158),
		BackgroundTransparency = theme:GetTransparency("PopupBg"),
		BorderSizePixel = 0,
		Visible = false,
		ClipsDescendants = true,
		ZIndex = 228,
		Parent = window.PopupLayer,
	})
	utils.AddCorner(flyout, 10)
	local flyStroke = utils.AddStroke(flyout, theme:Get("WindowBorder"), 1, theme:GetTransparency("WindowBorder"))
	theme:Bind(flyStroke, "Color", "WindowBorder")
	theme:BindTransparency(flyStroke, "Transparency", "WindowBorder")
	theme:Bind(flyout, "BackgroundColor3", "PopupBg")
	theme:BindTransparency(flyout, "BackgroundTransparency", "PopupBg")
	if window.AddPopupShadow then
		window:AddPopupShadow(flyout, 10, 227)
	end

	local flyWrap = utils.Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 229,
		Parent = flyout,
	})
	utils.AddPadding(flyWrap, 7, 7, 7, 7)
	utils.Create("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 0),
		Parent = flyWrap,
	})

	local keyRowBtn, _, _ = createMenuBtn(flyWrap, 1, "key", "Key")
	keyRowBtn.ZIndex = 229

	local keyBadge = utils.Create("TextButton", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -6, 0.5, 0),
		Size = UDim2.fromOffset(30, 22),
		BackgroundTransparency = 1 - theme:GetAlpha("SidebarActive") * 0.2,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Font = theme.RegularFont,
		TextSize = theme.TextSize,
		Text = "-",
		ZIndex = 230,
		Parent = keyRowBtn,
	})
	utils.AddCorner(keyBadge, 6)
	theme:Bind(keyBadge, "BackgroundColor3", "SidebarActive")
	theme:Bind(keyBadge, "TextColor3", "TextInactive")

	local modeRowBtn, _, _ = createMenuBtn(flyWrap, 2, "keyboard", "Mode")
	modeRowBtn.ZIndex = 229

	local modePillsWrap = utils.Create("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -6, 0.5, 0),
		Size = UDim2.fromOffset(118, 22),
		BackgroundTransparency = 1,
		ZIndex = 230,
		Parent = modeRowBtn,
	})
	utils.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 3),
		Parent = modePillsWrap,
	})

	local function createModePill(order, iconName, labelText)
		local pill = utils.Create("TextButton", {
			Size = UDim2.fromOffset(26, 22),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			AutoButtonColor = false,
			ClipsDescendants = true,
			Text = "",
			LayoutOrder = order,
			ZIndex = 231,
			Parent = modePillsWrap,
		})
		utils.AddCorner(pill, 8)
		theme:Bind(pill, "BackgroundColor3", "SidebarActive")

		local ico = utils.Create("ImageLabel", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 6, 0.5, 0),
			Size = UDim2.fromOffset(13, 13),
			BackgroundTransparency = 1,
			ZIndex = 232,
			Parent = pill,
		})
		bindIcon(ctx, ico, iconName)

		local lbl = utils.Create("TextLabel", {
			Position = UDim2.fromOffset(24, 0),
			Size = UDim2.new(1, -28, 1, 0),
			BackgroundTransparency = 1,
			Font = theme.RegularFont,
			TextSize = theme.TextSize,
			Text = labelText,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Center,
			ZIndex = 232,
			Parent = pill,
		})
		return pill, ico, lbl
	end

	local togglePill, toggleIco, toggleLbl = createModePill(1, "toggle-right", "Toggle")
	local holdPill, holdIco, holdLbl = createModePill(2, "key", "Hold")

	local flySep1 = utils.Create("Frame", {
		Size = UDim2.new(1, 0, 0, 7),
		BackgroundTransparency = 1,
		LayoutOrder = 3,
		ZIndex = 229,
		Parent = flyWrap,
	})
	local flySepLine1 = utils.Create("Frame", {
		Position = UDim2.fromOffset(0, 3),
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundTransparency = theme:GetTransparency("Divider"),
		BorderSizePixel = 0,
		ZIndex = 229,
		Parent = flySep1,
	})
	theme:Bind(flySepLine1, "BackgroundColor3", "Divider")
	theme:BindTransparency(flySepLine1, "BackgroundTransparency", "Divider")

	local valRowBtn, _, _ = createMenuBtn(flyWrap, 4, "link", "Value")
	valRowBtn.ZIndex = 229
	local valTrack = utils.Create("TextButton", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -6, 0.5, 0),
		Size = UDim2.fromOffset(32, 18),
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = "",
		ZIndex = 230,
		Parent = valRowBtn,
	})
	utils.AddCorner(valTrack, 999)
	local valKnob = utils.Create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 2, 0.5, 0),
		Size = UDim2.fromOffset(14, 14),
		BorderSizePixel = 0,
		ZIndex = 231,
		Parent = valTrack,
	})
	utils.AddCorner(valKnob, 999)

	local shownRowBtn, _, _ = createMenuBtn(flyWrap, 5, "eye", "Visible")
	shownRowBtn.ZIndex = 229
	local shownTrack = utils.Create("TextButton", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -6, 0.5, 0),
		Size = UDim2.fromOffset(32, 18),
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = "",
		ZIndex = 230,
		Parent = shownRowBtn,
	})
	utils.AddCorner(shownTrack, 999)
	local shownKnob = utils.Create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 2, 0.5, 0),
		Size = UDim2.fromOffset(14, 14),
		BorderSizePixel = 0,
		ZIndex = 231,
		Parent = shownTrack,
	})
	utils.AddCorner(shownKnob, 999)

	local flySep2 = utils.Create("Frame", {
		Size = UDim2.new(1, 0, 0, 7),
		BackgroundTransparency = 1,
		LayoutOrder = 6,
		ZIndex = 229,
		Parent = flyWrap,
	})
	local flySepLine2 = utils.Create("Frame", {
		Position = UDim2.fromOffset(0, 3),
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundTransparency = theme:GetTransparency("Divider"),
		BorderSizePixel = 0,
		ZIndex = 229,
		Parent = flySep2,
	})
	theme:Bind(flySepLine2, "BackgroundColor3", "Divider")
	theme:BindTransparency(flySepLine2, "BackgroundTransparency", "Divider")

	local delBtn, _, _ = createMenuBtn(flyWrap, 7, "trash-2", "Delete", "Danger")
	delBtn.ZIndex = 229

	local conflictLbl = utils.Create("TextLabel", {
		Size = UDim2.new(1, 0, 0, 16),
		BackgroundTransparency = 1,
		Font = theme.RegularFont,
		TextSize = 11,
		Text = "",
		Visible = false,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Left,
		LayoutOrder = 8,
		ZIndex = 229,
		Parent = flyWrap,
	})
	theme:Bind(conflictLbl, "TextColor3", "Warning")

	local shownTip = utils.Create("Frame", {
		Size = UDim2.fromOffset(162, 32),
		BackgroundTransparency = theme:GetTransparency("PopupBg"),
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 235,
		Parent = window.PopupLayer,
	})
	utils.AddCorner(shownTip, 8)
	local tipStroke = utils.AddStroke(shownTip, theme:Get("WindowBorder"), 1, theme:GetTransparency("WindowBorder"))
	theme:Bind(tipStroke, "Color", "WindowBorder")
	theme:BindTransparency(tipStroke, "Transparency", "WindowBorder")
	theme:Bind(shownTip, "BackgroundColor3", "PopupBg")
	theme:BindTransparency(shownTip, "BackgroundTransparency", "PopupBg")
	local tipLbl = utils.Create("TextLabel", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Font = theme.RegularFont,
		TextSize = theme.TextSize,
		Text = "Display in Hotkey List",
		TextTransparency = 1,
		ZIndex = 236,
		Parent = shownTip,
	})
	theme:Bind(tipLbl, "TextColor3", "TextPrimary")

	local menuOpen = false
	local tipToken = 0
	local entryRows = {}

	local function refreshFlyout(animate)
		if not editorBind or editorBind._retiring then
			flyout.Visible = false
			shownTip.Visible = false
			return
		end
		local b = editorBind
		local keyStr = b._listening and "..." or input.FormatKey(b.Key)
		keyBadge.Text = keyStr
		local kbW = math.max(10, math.ceil(utils.GetTextBounds(keyStr, theme.TextSize, theme.RegularFont, 160).X)) + 12
		keyBadge.Size = UDim2.fromOffset(kbW, 22)
		keyBadge.TextColor3 = b._listening and theme:Get("Accent") or theme:Get("TextInactive")
		keyBadge.BackgroundTransparency = 1 - theme:GetAlpha("SidebarActive") * (b._listening and 0.4 or 0.2)

		local conflicts = input:GetKeyConflicts(b.Key, b)
		if #conflicts > 0 then
			conflictLbl.Text = "Shared key: " .. tostring(conflicts[1].Name)
			conflictLbl.Visible = true
		else
			conflictLbl.Text = ""
			conflictLbl.Visible = false
		end

		local isToggle = (b.Mode ~= "Hold")
		local info = TweenInfo.new(0.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)
		local togW = isToggle and (26 + math.ceil(utils.GetTextBounds("Toggle", theme.TextSize, theme.RegularFont, 80).X) + 6) or 26
		local holdW = (not isToggle) and (26 + math.ceil(utils.GetTextBounds("Hold", theme.TextSize, theme.RegularFont, 80).X) + 6) or 26
		local activeFillTrans = 1 - theme:GetAlpha("SidebarActive") * 0.2

		local function syncModeVisual(pill, ico, lbl, activeMode, targetW)
			local ink = activeMode and theme:Get("Accent") or theme:Get("TextRow")
			ico.ImageColor3 = ink
			lbl.TextColor3 = ink
			if animate then
				utils.Tween(pill, info, {
					Size = UDim2.fromOffset(targetW, 22),
					BackgroundTransparency = activeMode and activeFillTrans or 1,
				})
				utils.Tween(lbl, info, { TextTransparency = activeMode and 0 or 1 })
			else
				pill.Size = UDim2.fromOffset(targetW, 22)
				pill.BackgroundTransparency = activeMode and activeFillTrans or 1
				lbl.TextTransparency = activeMode and 0 or 1
			end
		end

		syncModeVisual(togglePill, toggleIco, toggleLbl, isToggle, togW)
		syncModeVisual(holdPill, holdIco, holdLbl, not isToggle, holdW)

		local valOn = (b.OverrideValue == true)
		local showOn = (b.ShowInList ~= false)
		valTrack.BackgroundColor3 = valOn and theme:Get("SwitchOn") or theme:Get("SwitchOff")
		valKnob.BackgroundColor3 = valOn and theme:Get("SwitchKnobOn") or theme:Get("SwitchKnobOff")
		valKnob.Position = valOn and UDim2.new(0, 16, 0.5, 0) or UDim2.new(0, 2, 0.5, 0)

		shownTrack.BackgroundColor3 = showOn and theme:Get("SwitchOn") or theme:Get("SwitchOff")
		shownKnob.BackgroundColor3 = showOn and theme:Get("SwitchKnobOn") or theme:Get("SwitchKnobOff")
		shownKnob.Position = showOn and UDim2.new(0, 16, 0.5, 0) or UDim2.new(0, 2, 0.5, 0)

		local flyH = 14 + 5 * 26 + 2 * 7 + (conflictLbl.Visible and 16 or 0)
		local flyW = math.max(230, 88 + kbW, 88 + togW + holdW)
		flyout.Size = UDim2.fromOffset(flyW, flyH)
	end

	local function positionFlyout()
		if not editorBind or not menuOpen then
			flyout.Visible = false
			return
		end
		local s = math.max(theme:GetScale(), 0.01)
		local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
		local vpW = vp.X / s
		local px = popup.Position.X.Offset
		local py = popup.Position.Y.Offset
		local pw = popup.Size.X.Offset
		local fw = flyout.Size.X.Offset
		local fx = px + pw + 4
		if fx + fw > vpW - 4 then
			fx = px - fw - 4
		end
		flyout.Position = UDim2.fromOffset(math.max(4, fx), py)
		flyout.Visible = true
	end

	local function rebuildRootList()
		for _, ch in ipairs(listScroll:GetChildren()) do
			if ch:IsA("TextButton") then
				ch:Destroy()
			end
		end
		table.clear(entryRows)

		local hasUnbound = false
		local maxTextW = 134
		for _, txt in ipairs({ "New Hotkey", "Copy Path", "Reset" }) do
			maxTextW = math.max(maxTextW, math.ceil(utils.GetTextBounds(txt, theme.TextSize, theme.RegularFont, 260).X) + 56)
		end

		local liveCount = 0
		for idx, b in ipairs(binds) do
			if not b._retiring then
				liveCount += 1
				if b.Key == nil then
					hasUnbound = true
				end
				local modeLabel = (b.Mode == "Hold") and "Hold" or "Toggle"
				local entryText = b.Key and (modeLabel .. ' "' .. input.FormatKey(b.Key) .. '"') or "Unbound"
				maxTextW = math.max(maxTextW, math.ceil(utils.GetTextBounds(entryText, theme.TextSize, theme.RegularFont, 260).X) + 74)

				local rowBtn, _, rowLbl = createMenuBtn(listScroll, idx, "key", entryText)
				local chev = utils.Create("ImageLabel", {
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, -8, 0.5, 0),
					Size = UDim2.fromOffset(11, 11),
					BackgroundTransparency = 1,
					ZIndex = 228,
					Parent = rowBtn,
				})
				bindIcon(ctx, chev, "chevron-right")
				theme:Bind(chev, "ImageColor3", "TextRow")

				local isSel = (editorBind == b)
				rowBtn.BackgroundTransparency = isSel and (1 - theme:GetAlpha("SidebarActive") * 0.4) or 1
				maid:Connect(rowBtn.MouseEnter, function()
					if editorBind ~= b then
						utils.Tween(rowBtn, TweenInfo.new(0.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
							BackgroundTransparency = 1 - theme:GetAlpha("SidebarActive") * 0.25,
						})
					end
				end)
				maid:Connect(rowBtn.MouseLeave, function()
					if editorBind ~= b then
						utils.Tween(rowBtn, TweenInfo.new(0.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
							BackgroundTransparency = 1,
						})
					end
				end)
				maid:Connect(rowBtn.MouseButton1Click, function()
					if editorBind and editorBind._listening then
						editorBind._listening = false
						editorBind._captureReady = false
						ctx.IsBindingKey = false
					end
					editorBind = b
					rebuildRootList()
					refreshFlyout(false)
					positionFlyout()
				end)

				entryRows[b] = { Button = rowBtn, Label = rowLbl }
			end
		end

		local s = math.max(theme:GetScale(), 0.01)
		local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
		local maxBody = math.max(0, vp.Y / s - 24 - 14 - 85)
		local bodyH = math.min(liveCount * 26, maxBody)
		listScroll.Size = UDim2.new(1, 0, 0, bodyH)
		actionsWrap.Position = UDim2.fromOffset(0, bodyH)
		local totalW = math.max(194, maxTextW + 14)
		local totalH = 14 + bodyH + 85
		popup.Size = UDim2.fromOffset(totalW, totalH)

		local newDisabled = hasUnbound or (#input:GetAllKeybinds() >= MENU_KEYBIND_LIMIT)
		newBtn.Active = not newDisabled
		newLbl.TextTransparency = newDisabled and 0.6 or 0
		newIco.ImageTransparency = newDisabled and 0.6 or 0

		if editorBind and editorBind._retiring then
			editorBind = nil
		end
		if menuOpen and editorBind then
			refreshFlyout(false)
			positionFlyout()
		else
			flyout.Visible = false
		end
	end

	local function addBind(bindOpts)
		if #input:GetAllKeybinds() >= MENU_KEYBIND_LIMIT then
			return nil
		end
		bindSeq += 1
		local b = createBindEntry(ctx, owner, bindOpts, function()
			recomputeTargetOverride()
		end, bindSeq)
		b._onUiRefresh = function()
			if menuOpen then
				rebuildRootList()
				refreshFlyout(true)
			end
		end
		table.insert(binds, b)
		recomputeTargetOverride()
		return b
	end

	if opts.Default ~= nil or opts.Mode ~= nil or opts.CreateBind == true then
		addBind(opts)
	end

	local function hoverBtn(btn, isDanger)
		maid:Connect(btn.MouseEnter, function()
			if not btn.Active then
				return
			end
			utils.Tween(btn, TweenInfo.new(0.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
				BackgroundTransparency = 1 - theme:GetAlpha("SidebarActive") * 0.25,
			})
		end)
		maid:Connect(btn.MouseLeave, function()
			utils.Tween(btn, TweenInfo.new(0.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
				BackgroundTransparency = 1,
			})
		end)
	end
	hoverBtn(newBtn)
	hoverBtn(copyBtn)
	hoverBtn(resetBtn, true)
	hoverBtn(keyRowBtn)
	hoverBtn(modeRowBtn)
	hoverBtn(valRowBtn)
	hoverBtn(shownRowBtn)
	hoverBtn(delBtn, true)

	maid:Connect(newBtn.MouseButton1Click, function()
		if not newBtn.Active then
			return
		end
		local b = addBind({ Name = targetName, Mode = "Toggle", Default = nil, ShowInList = true, Value = true })
		if b then
			editorBind = b
			rebuildRootList()
			refreshFlyout(false)
			positionFlyout()
		end
	end)

	maid:Connect(copyBtn.MouseButton1Click, function()
		if type(setclipboard) == "function" then
			pcall(setclipboard, targetPath)
		end
		if ctx.Notifications then
			ctx.Notifications:Notify({
				Title = "Keybinds",
				Content = "Copied path: " .. targetPath,
				Type = "Info",
				Duration = 2,
			})
		end
	end)

	maid:Connect(resetBtn.MouseButton1Click, function()
		for _, b in ipairs(binds) do
			b._retiring = true
			b.Active = false
			input:UnregisterKeybind(b)
		end
		table.clear(binds)
		editorBind = nil
		recomputeTargetOverride()
		rebuildRootList()
	end)

	maid:Connect(togglePill.MouseButton1Click, function()
		if editorBind then
			editorBind:SetMode("Toggle")
			refreshFlyout(true)
			rebuildRootList()
		end
	end)
	maid:Connect(holdPill.MouseButton1Click, function()
		if editorBind then
			editorBind:SetMode("Hold")
			refreshFlyout(true)
			rebuildRootList()
		end
	end)

	local function flipOverrideValue()
		if editorBind then
			editorBind.OverrideValue = not (editorBind.OverrideValue == true)
			recomputeTargetOverride()
			refreshFlyout(true)
		end
	end
	maid:Connect(valRowBtn.MouseButton1Click, flipOverrideValue)
	maid:Connect(valTrack.MouseButton1Click, flipOverrideValue)

	local function flipShown()
		if editorBind then
			editorBind.ShowInList = not (editorBind.ShowInList ~= false)
			refreshFlyout(true)
			input:_fireChanged()
		end
	end
	maid:Connect(shownRowBtn.MouseButton1Click, flipShown)
	maid:Connect(shownTrack.MouseButton1Click, flipShown)

	maid:Connect(shownRowBtn.MouseEnter, function()
		tipToken += 1
		local tk = tipToken
		task.delay(0.35, function()
			if tipToken == tk and menuOpen and flyout.Visible then
				local tw = math.ceil(utils.GetTextBounds("Display in Hotkey List", theme.TextSize, theme.RegularFont, 300).X) + 20
				shownTip.Size = UDim2.fromOffset(tw, 32)
				shownTip.Position = UDim2.fromOffset(flyout.Position.X.Offset + 7, flyout.Position.Y.Offset + 7 + 4 * 26 + 7 + 7)
				shownTip.Visible = true
				tipLbl.TextTransparency = 1
				utils.Tween(tipLbl, TweenInfo.new(0.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), { TextTransparency = 0 })
			end
		end)
	end)
	maid:Connect(shownRowBtn.MouseLeave, function()
		tipToken += 1
		shownTip.Visible = false
	end)

	maid:Connect(delBtn.MouseButton1Click, function()
		if not editorBind then
			return
		end
		local victim = editorBind
		victim._retiring = true
		victim.Active = false
		editorBind = nil
		flyout.Visible = false
		shownTip.Visible = false
		input:UnregisterKeybind(victim)
		recomputeTargetOverride()

		local rowEntry = entryRows[victim]
		if rowEntry and rowEntry.Button and rowEntry.Button.Parent then
			local tw = utils.Tween(rowEntry.Button, TweenInfo.new(0.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
				Size = UDim2.new(1, 0, 0, 0),
			})
			local function cleanupRetired()
				for i = #binds, 1, -1 do
					if binds[i] == victim then
						table.remove(binds, i)
					end
				end
				if menuOpen then
					rebuildRootList()
				end
			end
			if tw then
				tw.Completed:Connect(cleanupRetired)
			else
				cleanupRetired()
			end
		else
			for i = #binds, 1, -1 do
				if binds[i] == victim then
					table.remove(binds, i)
				end
			end
			rebuildRootList()
		end
	end)

	wireBindCapture(ctx, function()
		return editorBind
	end, keyBadge, function()
		rebuildRootList()
		refreshFlyout(true)
	end)
	wireBindCapture(ctx, function()
		return editorBind
	end, keyRowBtn, function()
		rebuildRootList()
		refreshFlyout(true)
	end)

	local function closeMenu()
		local changed = false
		if editorBind and editorBind._listening then
			editorBind._listening = false
			editorBind._captureReady = false
			ctx.IsBindingKey = false
			changed = true
		end
		tipToken += 1
		shownTip.Visible = false
		if menuOpen then
			menuOpen = false
			popup.Visible = false
			flyout.Visible = false
			changed = true
		end
		if changed then
			input:SyncBackdrop()
		end
	end

	input:RegisterPopup({
		IsOpen = function()
			return menuOpen or (editorBind ~= nil and editorBind._listening)
		end,
		Close = closeMenu,
	})

	local controller = {}
	function controller:OpenMenu(targetInst)
		if menuOpen then
			closeMenu()
			return
		end
		input:CloseAllPopups()
		if #binds == 1 and not editorBind then
			editorBind = binds[1]
		end
		menuOpen = true
		rebuildRootList()
		local anchor = targetInst or owner.Row
		local s = math.max(theme:GetScale(), 0.01)
		local abs = anchor.AbsolutePosition
		local sz = anchor.AbsoluteSize
		local ax, ay = abs.X / s, abs.Y / s
		local aw, ah = sz.X / s, sz.Y / s
		local pw = popup.Size.X.Offset
		popup.Position = UDim2.fromOffset(ax + aw - pw, ay + ah + 1)
		popup.Visible = true
		if editorBind then
			refreshFlyout(false)
			positionFlyout()
		end
		input:SyncBackdrop()
		utils.Tween(popup, TweenInfo.new(0.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
			Position = UDim2.fromOffset(ax + aw - pw, ay + ah + 4),
		})
	end

	function controller:SetValue(newKey, newMode)
		if #binds == 0 then
			addBind({ Name = targetName, Default = newKey, Mode = newMode or "Toggle", ShowInList = true, Value = true })
		else
			binds[1]:SetValue(newKey, newMode)
		end
	end

	function controller:SetMode(newMode)
		if #binds == 0 then
			addBind({ Name = targetName, Mode = newMode or "Toggle", ShowInList = true, Value = true })
		else
			binds[1]:SetMode(newMode)
		end
	end

	function controller:Get()
		if #binds == 0 then
			return { Key = nil, Mode = "Toggle", ShowInList = true }
		end
		return binds[1]:Get()
	end

	function controller:Set(val)
		if #binds == 0 then
			addBind({ Name = targetName, Default = val and val.Key, Mode = (val and val.Mode) or "Toggle", ShowInList = true, Value = true })
		else
			binds[1]:Set(val)
		end
	end

	function controller:GetBinds()
		return binds
	end

	function controller:OnChanged(fn)
		if #binds > 0 then
			binds[1]:OnChanged(fn)
		end
	end

	config:Register(baseFlag, {
		IgnoreConfig = opts.IgnoreConfig,
		Get = function()
			local serialized = {}
			for _, b in ipairs(binds) do
				if not b._retiring then
					table.insert(serialized, {
						id = b.Id,
						key = b.Key and tostring(b.Key) or nil,
						mode = b.Mode,
						show = b.ShowInList ~= false,
						value = b.OverrideValue,
					})
				end
			end
			return {
				__type = "KeybindList",
				items = serialized,
			}
		end,
		Set = function(v)
			if type(v) ~= "table" then
				return
			end
			for _, b in ipairs(binds) do
				b._retiring = true
				b.Active = false
				input:UnregisterKeybind(b)
			end
			table.clear(binds)
			editorBind = nil
			if v.__type == "KeybindList" and type(v.items) == "table" then
				for _, item in ipairs(v.items) do
					addBind({
						Id = item.id,
						Name = targetName,
						Default = deserializeKey(item.key),
						Mode = item.mode or "Toggle",
						ShowInList = item.show ~= false,
						Value = item.value ~= nil and item.value or true,
					})
				end
			elseif v.key ~= nil or v.mode ~= nil then
				addBind({
					Name = targetName,
					Default = deserializeKey(v.key),
					Mode = v.mode or "Toggle",
					ShowInList = v.show ~= false,
					Value = v.value ~= nil and v.value or true,
				})
			end
			recomputeTargetOverride()
		end,
	})
	ctx.Library.Options[baseFlag] = controller

	theme:OnChanged(function()
		if menuOpen then
			rebuildRootList()
			refreshFlyout(false)
		end
	end)

	return controller
end

function Keybind.New(section, opts)
	opts = opts or {}
	local ctx = section.Ctx
	local utils = ctx.Utils
	local theme = ctx.Theme
	local input = ctx.Input
	local maid = ctx.Maid
	local config = ctx.Config

	local name = tostring(opts.Name or opts.Text or "Keybind")
	local flag = opts.Flag or name

	local row = section:CreateRowShell(opts, 37)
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
		Size = UDim2.fromOffset(22, 22),
		BackgroundTransparency = 1 - theme:GetAlpha("SidebarActive") * 0.2,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Font = theme.RegularFont,
		TextSize = theme.TextSize,
		ZIndex = 8,
		Parent = holder,
	})
	utils.AddCorner(badgeBtn, 6)
	theme:Bind(badgeBtn, "BackgroundColor3", "SidebarActive")
	theme:Bind(badgeBtn, "TextColor3", "TextRow")

	local kb = createBindEntry(ctx, nil, opts, nil, 1)
	local hovered = false

	local function refreshText()
		local str = kb._listening and "..." or input.FormatBadgeKey(kb.Key)
		badgeBtn.Text = str
		local bounds = utils.GetTextBounds(str, theme.TextSize, theme.RegularFont, 120)
		local w = math.max(10, math.ceil(bounds.X)) + 12
		badgeBtn.Size = UDim2.fromOffset(w, 22)
		local motion = (kb._listening or hovered) and 1 or 0
		local targetAlpha = theme:GetAlpha("SidebarActive") * (0.2 + 0.2 * motion)
		utils.Tween(badgeBtn, TweenInfo.new(0.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
			BackgroundTransparency = 1 - targetAlpha,
		})
		badgeBtn.TextColor3 = kb._listening and theme:Get("Accent") or theme:Get("TextRow")
	end

	kb._onUiRefresh = refreshText
	theme:OnChanged(refreshText)

	maid:Connect(badgeBtn.MouseEnter, function()
		hovered = true
		refreshText()
	end)
	maid:Connect(badgeBtn.MouseLeave, function()
		hovered = false
		refreshText()
	end)

	wireBindCapture(ctx, function()
		return kb
	end, badgeBtn)

	input:RegisterPopup({
		IsOpen = function()
			return kb._listening
		end,
		Close = function()
			if kb._listening then
				kb._listening = false
				kb._captureReady = false
				ctx.IsBindingKey = false
				refreshText()
				input:SyncBackdrop()
			end
		end,
	})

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
				if v.show ~= nil then
					kb.ShowInList = v.show == true
				end
				kb:SetValue(deserializeKey(v.key), v.mode or "Toggle")
			end
		end,
	})
	ctx.Library.Options[flag] = kb

	refreshText()
	kb.Button = badgeBtn
	return kb
end

return Keybind
