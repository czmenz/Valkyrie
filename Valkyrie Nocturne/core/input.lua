local Input = {}
Input.__index = Input

local IGNORED_KEYS = {
	[Enum.KeyCode.W] = true,
	[Enum.KeyCode.A] = true,
	[Enum.KeyCode.S] = true,
	[Enum.KeyCode.D] = true,
	[Enum.KeyCode.Space] = true,
	[Enum.KeyCode.Unknown] = true,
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
	local aliases = {
		RightShift = "RShift",
		LeftShift = "LShift",
		RightControl = "RCtrl",
		LeftControl = "LCtrl",
		RightAlt = "RAlt",
		LeftAlt = "LAlt",
		Insert = "Ins",
		Delete = "Del",
		MouseButton1 = "M1",
		MouseButton2 = "M2",
		MouseButton3 = "M3",
	}
	return aliases[name] or name
end

function Input:IsIgnored(key)
	return IGNORED_KEYS[key] == true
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
	table.insert(self.Keybinds, kb)
	self:_fireChanged()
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
