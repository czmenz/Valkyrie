-- Valkyrie Halcyon | core/input.lua
-- Dragging, popup focus management, and keybind serialization/formatting

local Input = {}
Input.__index = Input

local KEY_SHORTCUTS = {
	LeftShift = "LShift",
	RightShift = "RShift",
	LeftControl = "LCtrl",
	RightControl = "RCtrl",
	LeftAlt = "LAlt",
	RightAlt = "RAlt",
	Insert = "Ins",
	Delete = "Del",
	Backspace = "Back",
	Return = "Enter",
	Space = "Space",
	CapsLock = "Caps",
	Tab = "Tab",
	Escape = "Esc",
	MouseButton1 = "MB1",
	MouseButton2 = "MB2",
	MouseButton3 = "MB3",
	PageUp = "PgUp",
	PageDown = "PgDn",
}

function Input.New(utils)
	local self = setmetatable({
		Utils = utils,
		UIS = utils.Services.UserInputService,
		Popups = {},
	}, Input)
	return self
end

function Input:Init(maid)
	maid:Connect(self.UIS.InputBegan, function(input, gameProcessed)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.MouseButton2
		then
			self:CloseOutsidePopups(Vector2.new(input.Position.X, input.Position.Y))
		end
	end)
end

function Input:RegisterPopup(popupData)
	-- popupData: { Frame, IgnoreFrames = {}, OnClose = fn, IsOpen = fn }
	table.insert(self.Popups, popupData)
end

function Input:CloseAllPopups(exceptPopup)
	for _, p in ipairs(self.Popups) do
		if p ~= exceptPopup and p.IsOpen and p.IsOpen() then
			if p.OnClose then
				p.OnClose()
			end
		end
	end
end

function Input:_isPointInGui(gui, pos)
	if not gui or not gui.Visible then
		return false
	end
	local absPos = gui.AbsolutePosition
	local absSize = gui.AbsoluteSize
	return pos.X >= absPos.X
		and pos.X <= absPos.X + absSize.X
		and pos.Y >= absPos.Y
		and pos.Y <= absPos.Y + absSize.Y
end

function Input:CloseOutsidePopups(pos)
	for _, p in ipairs(self.Popups) do
		if p.IsOpen and p.IsOpen() then
			local inside = self:_isPointInGui(p.Frame, pos)
			if not inside and p.IgnoreFrames then
				for _, ig in ipairs(p.IgnoreFrames) do
					if self:_isPointInGui(ig, pos) then
						inside = true
						break
					end
				end
			end
			if not inside and p.OnClose then
				p.OnClose()
			end
		end
	end
end

function Input:MakeDraggable(handle, target, maid)
	local dragging = false
	local dragStart = Vector2.zero
	local startPos = target.Position

	maid:Connect(handle.InputBegan, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = true
			dragStart = Vector2.new(input.Position.X, input.Position.Y)
			startPos = target.Position
		end
	end)

	maid:Connect(self.UIS.InputChanged, function(input)
		if not dragging then
			return
		end
		if input.UserInputType == Enum.UserInputType.MouseMovement then
			local delta = Vector2.new(input.Position.X, input.Position.Y) - dragStart
			local cam = self.Utils.Services.Workspace.CurrentCamera
			local vp = cam and cam.ViewportSize or Vector2.new(1920, 1080)
			local size = target.AbsoluteSize

			local newX = self.Utils.Clamp(startPos.X.Offset + delta.X, 4, math.max(4, vp.X - size.X - 4))
			local newY = self.Utils.Clamp(startPos.Y.Offset + delta.Y, 4, math.max(4, vp.Y - size.Y - 4))
			target.Position = UDim2.fromOffset(newX, newY)
		end
	end)

	maid:Connect(self.UIS.InputEnded, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = false
		end
	end)
end

function Input.FormatKey(key)
	if not key or key == "None" then
		return "None"
	end
	if typeof(key) == "EnumItem" then
		local name = key.Name
		return KEY_SHORTCUTS[name] or name
	end
	if type(key) == "string" then
		return KEY_SHORTCUTS[key] or key
	end
	return "None"
end

function Input.SerializeKey(key)
	if not key or key == "None" then
		return "None"
	end
	if typeof(key) == "EnumItem" then
		return tostring(key)
	end
	return tostring(key)
end

function Input.DeserializeKey(str)
	if type(str) ~= "string" or str == "" or str == "None" then
		return nil
	end
	local enumType, itemName = str:match("^Enum%.([^%.]+)%.(.+)$")
	if enumType and itemName and Enum[enumType] then
		local ok, item = pcall(function()
			return Enum[enumType][itemName]
		end)
		if ok and item then
			return item
		end
	end
	local okKc, kc = pcall(function()
		return Enum.KeyCode[str]
	end)
	if okKc and kc then
		return kc
	end
	local okUt, ut = pcall(function()
		return Enum.UserInputType[str]
	end)
	if okUt and ut then
		return ut
	end
	return nil
end

function Input.IsKeyMatch(inputObj, boundKey)
	if not boundKey then
		return false
	end
	if typeof(boundKey) == "EnumItem" then
		if boundKey.EnumType == Enum.KeyCode then
			return inputObj.KeyCode == boundKey
		elseif boundKey.EnumType == Enum.UserInputType then
			return inputObj.UserInputType == boundKey
		end
	end
	return false
end

return Input

