local Input = {}
Input.__index = Input

local KEY_ALIASES = {
	MouseButton1 = "Mouse 1",
	MouseButton2 = "Mouse 2",
	MouseButton3 = "Mouse 3",
	MouseButton4 = "Mouse 4",
	MouseButton5 = "Mouse 5",
	Zero = "0",
	One = "1",
	Two = "2",
	Three = "3",
	Four = "4",
	Five = "5",
	Six = "6",
	Seven = "7",
	Eight = "8",
	Nine = "9",
	Return = "Enter",
	BackSpace = "Backspace",
	Backspace = "Backspace",
	CapsLock = "Caps Lock",
	PageUp = "Page Up",
	PageDown = "Page Down",
	Print = "Print Screen",
	LeftSuper = "Left Win",
	RightSuper = "Right Win",
	KeypadZero = "Num 0",
	KeypadOne = "Num 1",
	KeypadTwo = "Num 2",
	KeypadThree = "Num 3",
	KeypadFour = "Num 4",
	KeypadFive = "Num 5",
	KeypadSix = "Num 6",
	KeypadSeven = "Num 7",
	KeypadEight = "Num 8",
	KeypadNine = "Num 9",
	KeypadMultiply = "Num *",
	KeypadPlus = "Num +",
	KeypadMinus = "Num -",
	KeypadPeriod = "Num .",
	KeypadDivide = "Num /",
	NumLock = "Num Lock",
	ScrollLock = "Scroll Lock",
	LeftShift = "Left Shift",
	RightShift = "Right Shift",
	LeftControl = "Left Ctrl",
	RightControl = "Right Ctrl",
	LeftAlt = "Left Alt",
	RightAlt = "Right Alt",
	Semicolon = ";",
	Equals = "=",
	Comma = ",",
	Minus = "-",
	Period = ".",
	Slash = "/",
	Backquote = "`",
	LeftBracket = "[",
	BackSlash = "\\",
	RightBracket = "]",
	Quote = "'",
}

local BADGE_SHORT_ALIASES = {
	MouseButton1 = "M1",
	MouseButton2 = "M2",
	MouseButton3 = "M3",
	MouseButton4 = "M4",
	MouseButton5 = "M5",
}

function Input.New(utils)
	return setmetatable({
		Utils = utils,
		UIS = utils.Services.UserInputService,
		Keybinds = {},
		Popups = {},
		Backdrop = nil,
		MouseUnlocked = false,
		SavedMouseState = nil,
		OnChangedCallbacks = {},
	}, Input)
end

function Input.FormatKey(key)
	if not key then
		return "-"
	end
	local name = key.Name
	return KEY_ALIASES[name] or name
end

function Input.FormatBadgeKey(key)
	if not key then
		return "-"
	end
	local name = key.Name
	return BADGE_SHORT_ALIASES[name] or Input.FormatKey(key)
end

function Input:GetKeyName(key)
	return Input.FormatKey(key)
end

function Input:IsIgnored(key)
	return key == Enum.KeyCode.Unknown
end

function Input:GetKeyConflicts(key, excludeKb)
	if not key then
		return {}
	end
	local conflicts = {}
	for _, kb in ipairs(self.Keybinds) do
		if kb ~= excludeKb and kb.Key == key then
			table.insert(conflicts, kb)
		end
	end
	return conflicts
end

function Input:SetMouseUnlocked(unlock)
	local uis = self.UIS
	if not uis then
		return
	end
	if unlock then
		if not self.MouseUnlocked then
			self.SavedMouseState = {
				IconEnabled = uis.MouseIconEnabled,
				Behavior = uis.MouseBehavior,
			}
		end
		self.MouseUnlocked = true
		uis.MouseIconEnabled = true
		uis.MouseBehavior = Enum.MouseBehavior.Default
	elseif self.MouseUnlocked then
		self.MouseUnlocked = false
		if self.SavedMouseState then
			uis.MouseIconEnabled = self.SavedMouseState.IconEnabled
			uis.MouseBehavior = self.SavedMouseState.Behavior
			self.SavedMouseState = nil
		end
	end
end

function Input:MaintainMouseUnlock(active)
	local uis = self.UIS
	if active and self.MouseUnlocked and uis then
		if not uis.MouseIconEnabled then
			uis.MouseIconEnabled = true
		end
		if uis.MouseBehavior ~= Enum.MouseBehavior.Default then
			uis.MouseBehavior = Enum.MouseBehavior.Default
		end
	end
end

function Input:SetBackdrop(btn)
	self.Backdrop = btn
	self:SyncBackdrop()
end

function Input:SyncBackdrop()
	if not self.Backdrop then
		return
	end
	local anyOpen = false
	for _, popup in ipairs(self.Popups) do
		if popup.IsOpen and popup:IsOpen() then
			anyOpen = true
			break
		end
	end
	self.Backdrop.Visible = anyOpen
	self.Backdrop.Active = anyOpen
end

function Input:RegisterPopup(popup)
	table.insert(self.Popups, popup)
end

function Input:CloseAllPopups(exceptPopup)
	for _, popup in ipairs(self.Popups) do
		if popup ~= exceptPopup and popup.Close then
			popup:Close()
		end
	end
	self:SyncBackdrop()
end

function Input:RegisterKeybind(kb)
	for _, existing in ipairs(self.Keybinds) do
		if existing == kb then
			return
		end
	end
	table.insert(self.Keybinds, kb)
	self:_fireChanged()
end

function Input:UnregisterKeybind(kb)
	for i = #self.Keybinds, 1, -1 do
		if self.Keybinds[i] == kb then
			table.remove(self.Keybinds, i)
			self:_fireChanged()
			return true
		end
	end
	return false
end

function Input:GetAllKeybinds()
	return self.Keybinds
end

function Input:OnKeybindsChanged(fn)
	table.insert(self.OnChangedCallbacks, fn)
end

function Input:_fireChanged()
	for _, fn in ipairs(self.OnChangedCallbacks) do
		pcall(fn, self.Keybinds)
	end
end

function Input:Init(maid)
	local uis = self.UIS
	local runService = self.Utils.Services.RunService
	if not uis then
		return
	end

	maid:Connect(uis.InputBegan, function(inputObj, gameProcessed)
		if gameProcessed then
			return
		end
		for _, kb in ipairs(self.Keybinds) do
			if kb.Matches and kb:Matches(inputObj) then
				kb:HandleBegan()
			end
		end
	end)

	maid:Connect(uis.InputEnded, function(inputObj)
		for _, kb in ipairs(self.Keybinds) do
			if kb.Matches and kb:Matches(inputObj) then
				kb:HandleEnded()
			end
		end
	end)

	if runService then
		maid:Connect(runService.RenderStepped, function()
			if self.MouseUnlocked then
				self:MaintainMouseUnlock(true)
			end
		end)
	end

	maid:Add(function()
		self:SetMouseUnlocked(false)
	end)
end

return Input
