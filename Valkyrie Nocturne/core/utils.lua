local Utils = {}

local _cloneref = cloneref or function(obj)
	return obj
end

Utils.Services = setmetatable({}, {
	__index = function(self, name)
		local ok, svc = pcall(function()
			return _cloneref(game:GetService(name))
		end)
		if ok and svc then
			rawset(self, name, svc)
			return svc
		end
		return nil
	end,
})

function Utils.GetGuiParent()
	local okCore, coreGui = pcall(function()
		return Utils.Services.CoreGui
	end)
	if okCore and coreGui then
		local okTest = pcall(function()
			return coreGui.Name
		end)
		if okTest then
			return coreGui
		end
	end

	local players = Utils.Services.Players
	local lp = players and players.LocalPlayer
	if lp then
		return lp:FindFirstChildOfClass("PlayerGui") or lp:WaitForChild("PlayerGui", 5)
	end

	if typeof(gethui) == "function" then
		local ok, hui = pcall(gethui)
		if ok and hui then
			return hui
		end
	end
	return nil
end

function Utils.Create(className, props, children)
	local inst = Instance.new(className)
	if props then
		for k, v in pairs(props) do
			if k ~= "Parent" then
				inst[k] = v
			end
		end
	end
	if children then
		for _, child in ipairs(children) do
			if child then
				child.Parent = inst
			end
		end
	end
	if props and props.Parent then
		inst.Parent = props.Parent
	end
	return inst
end

function Utils.AddCorner(parent, radius)
	return Utils.Create("UICorner", {
		CornerRadius = UDim.new(0, radius or 6),
		Parent = parent,
	})
end

function Utils.AddStroke(parent, color, thickness, transparency)
	return Utils.Create("UIStroke", {
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Color = color or Color3.fromRGB(60, 60, 60),
		Thickness = thickness or 1,
		Transparency = transparency or 0.76,
		Parent = parent,
	})
end

function Utils.AddPadding(parent, top, right, bottom, left)
	return Utils.Create("UIPadding", {
		PaddingTop = UDim.new(0, top or 0),
		PaddingRight = UDim.new(0, right or top or 0),
		PaddingBottom = UDim.new(0, bottom or top or 0),
		PaddingLeft = UDim.new(0, left or right or top or 0),
		Parent = parent,
	})
end

function Utils.Tween(inst, info, props)
	local ts = Utils.Services.TweenService
	if not ts then
		for k, v in pairs(props) do
			inst[k] = v
		end
		return nil
	end
	local tween = ts:Create(inst, info, props)
	tween:Play()
	return tween
end

function Utils.BindDrag(dragHandle, targetFrame, maid)
	local uis = Utils.Services.UserInputService
	local dragging = false
	local dragStart
	local startPos

	maid:Connect(dragHandle.InputBegan, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = true
			dragStart = input.Position
			startPos = targetFrame.Position
		end
	end)

	maid:Connect(uis.InputChanged, function(input)
		if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
			local delta = input.Position - dragStart
			targetFrame.Position = UDim2.new(
				startPos.X.Scale,
				startPos.X.Offset + delta.X,
				startPos.Y.Scale,
				startPos.Y.Offset + delta.Y
			)
		end
	end)

	maid:Connect(uis.InputEnded, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = false
		end
	end)
end

function Utils.GetTextBounds(text, textSize, font, maxWidth)
	local textService = Utils.Services.TextService
	local str = tostring(text or "")
	if not textService then
		return Vector2.new(#str * textSize * 0.55, textSize + 4)
	end
	return textService:GetTextSize(str, textSize, font, Vector2.new(maxWidth or 10000, 10000))
end

function Utils.ColorToHex(color)
	local r = math.clamp(math.round(color.R * 255), 0, 255)
	local g = math.clamp(math.round(color.G * 255), 0, 255)
	local b = math.clamp(math.round(color.B * 255), 0, 255)
	return string.format("#%02X%02X%02X", r, g, b)
end

function Utils.HexToColor(hexStr)
	local cleaned = tostring(hexStr or ""):gsub("#", ""):gsub("%s+", "")
	if #cleaned ~= 6 then
		return nil
	end
	local r = tonumber(cleaned:sub(1, 2), 16)
	local g = tonumber(cleaned:sub(3, 4), 16)
	local b = tonumber(cleaned:sub(5, 6), 16)
	if not (r and g and b) then
		return nil
	end
	return Color3.fromRGB(r, g, b)
end

function Utils.Round(num, decimals)
	local mult = 10 ^ (decimals or 0)
	return math.round(num * mult) / mult
end

function Utils.SafeCall(fn, ...)
	if type(fn) ~= "function" then
		return
	end
	local ok, err = pcall(fn, ...)
	if not ok then
		warn("[Valkyrie Nocturne] Callback error: " .. tostring(err))
	end
end

function Utils.NewMaid()
	local maid = {
		_tasks = {},
		_cleaned = false,
	}

	function maid:Add(taskObj)
		if self._cleaned then
			if typeof(taskObj) == "RBXScriptConnection" then
				taskObj:Disconnect()
			elseif typeof(taskObj) == "Instance" then
				taskObj:Destroy()
			elseif type(taskObj) == "function" then
				pcall(taskObj)
			end
			return taskObj
		end
		table.insert(self._tasks, taskObj)
		return taskObj
	end

	function maid:Connect(signal, callback)
		return self:Add(signal:Connect(callback))
	end

	function maid:Cleanup()
		if self._cleaned then
			return
		end
		self._cleaned = true
		for i = #self._tasks, 1, -1 do
			local taskObj = self._tasks[i]
			self._tasks[i] = nil
			local t = typeof(taskObj)
			if t == "RBXScriptConnection" then
				taskObj:Disconnect()
			elseif t == "Instance" then
				taskObj:Destroy()
			elseif type(taskObj) == "function" then
				pcall(taskObj)
			end
		end
	end

	return maid
end

return Utils

