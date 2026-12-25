-- Valkyrie Halcyon | core/utils.lua
-- Shared utilities, safe Roblox service access, instance builders, and connection cleanup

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
	if typeof(gethui) == "function" then
		local ok, hui = pcall(gethui)
		if ok and hui then
			return hui
		end
	end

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

function Utils.AddStroke(parent, color, thickness, transparency)
	return Utils.Create("UIStroke", {
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		LineJoinMode = Enum.LineJoinMode.Miter,
		Color = color or Color3.fromRGB(44, 44, 44),
		Thickness = thickness or 1,
		Transparency = transparency or 0,
		Parent = parent,
	})
end

function Utils.GetTextSize(text, font, textSize, maxWidth)
	local textService = Utils.Services.TextService
	if not textService then
		return Vector2.new(#tostring(text) * (textSize * 0.55), textSize)
	end
	return textService:GetTextSize(
		tostring(text or ""),
		textSize or 13,
		font or Enum.Font.Code,
		Vector2.new(maxWidth or 10000, 10000)
	)
end

function Utils.Round(num, decimals)
	local mult = 10 ^ (decimals or 0)
	return math.floor(num * mult + 0.5) / mult
end

function Utils.Clamp(val, minVal, maxVal)
	if val < minVal then
		return minVal
	elseif val > maxVal then
		return maxVal
	end
	return val
end

function Utils.SafeCall(fn, ...)
	if type(fn) ~= "function" then
		return true
	end
	local ok, err = pcall(fn, ...)
	if not ok then
		warn("[Valkyrie Halcyon] Callback error:", err)
	end
	return ok
end

function Utils.Tween(inst, info, props)
	local ts = Utils.Services.TweenService
	if not ts or not inst then
		return nil
	end
	local tween = ts:Create(inst, info, props)
	tween:Play()
	return tween
end

-- Maid / Janitor for deterministic cleanup of RBXScriptConnections & Instances
local Maid = {}
Maid.__index = Maid

function Utils.NewMaid()
	return setmetatable({
		_tasks = {},
		_cleaned = false,
	}, Maid)
end

function Maid:Give(taskObj)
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

function Maid:Connect(signal, callback)
	if not signal then
		return nil
	end
	local conn = signal:Connect(callback)
	return self:Give(conn)
end

function Maid:Cleanup()
	if self._cleaned then
		return
	end
	self._cleaned = true
	for i = #self._tasks, 1, -1 do
		local t = self._tasks[i]
		self._tasks[i] = nil
		local kind = typeof(t)
		if kind == "RBXScriptConnection" then
			pcall(function()
				t:Disconnect()
			end)
		elseif kind == "Instance" then
			pcall(function()
				t:Destroy()
			end)
		elseif type(t) == "function" then
			pcall(t)
		elseif type(t) == "table" and type(t.Cleanup) == "function" then
			pcall(t.Cleanup, t)
		end
	end
end

return Utils

