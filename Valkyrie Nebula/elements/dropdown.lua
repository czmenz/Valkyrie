local Dropdown = {}
Dropdown.__index = Dropdown

local function bindIcon(ctx, img, name)
	if ctx.Icons and ctx.Icons.Bind then
		ctx.Icons.Bind(img, name)
	elseif ctx.Icons and ctx.Icons.Get then
		img.Image = ctx.Icons.Get(name)
	end
end

function Dropdown.New(section, opts)
	opts = opts or {}
	local ctx = section.Ctx
	local utils = ctx.Utils
	local theme = ctx.Theme
	local input = ctx.Input
	local maid = ctx.Maid
	local config = ctx.Config
	local window = section.Window

	local text = opts.Text or opts.Name or "Dropdown"
	local flag = opts.Flag or text
	local values = opts.Values or opts.Options or {}
	local multi = opts.Multi == true
	local callback = opts.Callback

	local selected = nil
	if multi then
		selected = {}
		if type(opts.Default) == "table" then
			for k, v in pairs(opts.Default) do
				if type(k) == "number" then
					selected[tostring(v)] = true
				elseif v == true then
					selected[tostring(k)] = true
				end
			end
		end
	else
		selected = opts.Default
		if selected == nil and #values > 0 then
			selected = values[1]
		end
	end

	local row = section:CreateRowShell(opts, 32)

	local boxBtn = utils.Create("TextButton", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0.5, 0),
		Size = UDim2.fromOffset(132, 22),
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = "",
		ZIndex = 7,
		Parent = row,
	})
	utils.AddCorner(boxBtn, 5)
	local boxStroke = utils.AddStroke(boxBtn, theme:Get("ControlBorder"), 1, 0.15)
	theme:Bind(boxStroke, "Color", "ControlBorder")
	theme:Bind(boxBtn, "BackgroundColor3", "ControlBg")

	local valueLbl = utils.Create("TextLabel", {
		Position = UDim2.fromOffset(8, 0),
		Size = UDim2.new(1, -26, 1, 0),
		BackgroundTransparency = 1,
		Font = theme.Font,
		TextSize = 11,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 8,
		Parent = boxBtn,
	})
	theme:Bind(valueLbl, "TextColor3", "TextPrimary")

	local arrowIcon = utils.Create("ImageLabel", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -6, 0.5, 0),
		Size = UDim2.fromOffset(12, 12),
		BackgroundTransparency = 1,
		Rotation = 0,
		ZIndex = 8,
		Parent = boxBtn,
	})
	bindIcon(ctx, arrowIcon, "chevron-down")
	theme:Bind(arrowIcon, "ImageColor3", "TextMuted")

	local popupCard = utils.Create("Frame", {
		Size = UDim2.fromOffset(132, 10),
		BorderSizePixel = 0,
		Visible = false,
		ClipsDescendants = true,
		ZIndex = 210,
		Parent = window.PopupLayer,
	})
	utils.AddCorner(popupCard, 7)
	local popupStroke = utils.AddStroke(popupCard, theme:Get("ControlBorder"), 1, 0)
	theme:Bind(popupStroke, "Color", "ControlBorder")
	theme:Bind(popupCard, "BackgroundColor3", "PopupBg")

	local popupScale = utils.Create("UIScale", {
		Scale = 0.94,
		Parent = popupCard,
	})

	local popupScroll = utils.Create("ScrollingFrame", {
		Position = UDim2.fromOffset(4, 4),
		Size = UDim2.new(1, -8, 1, -8),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 0,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ZIndex = 211,
		Parent = popupCard,
	})
	theme:Bind(popupScroll, "ScrollBarImageColor3", "TextMuted")

	utils.Create("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 2),
		Parent = popupScroll,
	})

	local self = setmetatable({
		Section = section,
		Ctx = ctx,
		Row = row,
		Values = values,
		Multi = multi,
		Value = selected,
		Flag = flag,
		Callback = callback,
		_callbacks = {},
		_itemEntries = {},
		_animToken = 0,
		Open = false,
	}, Dropdown)

	local function getDisplayText()
		if self.Multi then
			local picked = {}
			for _, v in ipairs(self.Values) do
				local key = tostring(v)
				if self.Value[key] then
					table.insert(picked, key)
				end
			end
			if #picked == 0 then
				return "None"
			end
			return table.concat(picked, ", ")
		else
			return self.Value ~= nil and tostring(self.Value) or "None"
		end
	end

	local function refreshHighlights()
		valueLbl.Text = getDisplayText()
		for optKey, entry in pairs(self._itemEntries) do
			local active = self.Multi and (self.Value[optKey] == true) or (tostring(self.Value) == optKey)
			entry.Label.TextColor3 = active and theme:Get("Accent") or theme:Get("TextPrimary")
			entry.Check.Visible = active
			entry.Check.ImageColor3 = theme:Get("Accent")
		end
	end

	local function rebuildItems()
		for _, child in ipairs(popupScroll:GetChildren()) do
			if child:IsA("TextButton") then
				child:Destroy()
			end
		end
		table.clear(self._itemEntries)

		for idx, val in ipairs(self.Values) do
			local optKey = tostring(val)
			local itemBtn = utils.Create("TextButton", {
				Size = UDim2.new(1, 0, 0, 24),
				BackgroundTransparency = 1,
				Text = "",
				AutoButtonColor = false,
				LayoutOrder = idx,
				ZIndex = 212,
				Parent = popupScroll,
			})
			utils.AddCorner(itemBtn, 5)

			local itemLbl = utils.Create("TextLabel", {
				Position = UDim2.fromOffset(8, 0),
				Size = UDim2.new(1, -26, 1, 0),
				BackgroundTransparency = 1,
				Font = theme.Font,
				TextSize = 11,
				Text = optKey,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Center,
				ZIndex = 213,
				Parent = itemBtn,
			})

			local checkIcon = utils.Create("ImageLabel", {
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -6, 0.5, 0),
				Size = UDim2.fromOffset(11, 11),
				BackgroundTransparency = 1,
				Visible = false,
				ZIndex = 213,
				Parent = itemBtn,
			})
			bindIcon(ctx, checkIcon, "check")

			self._itemEntries[optKey] = {
				Button = itemBtn,
				Label = itemLbl,
				Check = checkIcon,
			}

			maid:Connect(itemBtn.MouseEnter, function()
				itemBtn.BackgroundColor3 = theme:Get("ControlHover")
				utils.Tween(itemBtn, TweenInfo.new(0.1, Enum.EasingStyle.Quad), { BackgroundTransparency = 0 })
			end)
			maid:Connect(itemBtn.MouseLeave, function()
				utils.Tween(itemBtn, TweenInfo.new(0.1, Enum.EasingStyle.Quad), { BackgroundTransparency = 1 })
			end)
			maid:Connect(itemBtn.MouseButton1Click, function()
				if self.Multi then
					self.Value[optKey] = not self.Value[optKey]
					if not self.Value[optKey] then
						self.Value[optKey] = nil
					end
					self:Set(self.Value)
				else
					self:Set(val)
					self:Close()
				end
			end)
		end

		refreshHighlights()
	end

	function self:OpenMenu()
		input:CloseAllPopups()
		self.Open = true
		self._animToken += 1
		local absPos = boxBtn.AbsolutePosition
		local absSize = boxBtn.AbsoluteSize
		local count = math.max(#self.Values, 1)
		local rawH = count * 26 + 8
		local maxH = 176
		local targetH = math.min(rawH, maxH)
		popupScroll.ScrollBarThickness = (rawH > maxH) and 2 or 0

		popupCard.Position = UDim2.fromOffset(absPos.X, absPos.Y + absSize.Y + 4)
		popupCard.Size = UDim2.fromOffset(absSize.X, targetH)
		popupScale.Scale = 0.94
		popupCard.Visible = true

		utils.Tween(popupScale, TweenInfo.new(0.16, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
			Scale = 1,
		})
		utils.Tween(arrowIcon, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Rotation = 180,
		})
		utils.Tween(boxStroke, TweenInfo.new(0.14, Enum.EasingStyle.Quad), {
			Color = theme:Get("Accent"),
		})
	end

	function self:Close()
		if not self.Open then
			return
		end
		self.Open = false
		self._animToken += 1
		local token = self._animToken

		local tw = utils.Tween(popupScale, TweenInfo.new(0.11, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
			Scale = 0.94,
		})
		utils.Tween(arrowIcon, TweenInfo.new(0.14, Enum.EasingStyle.Quad), {
			Rotation = 0,
		})
		utils.Tween(boxStroke, TweenInfo.new(0.14, Enum.EasingStyle.Quad), {
			Color = theme:Get("ControlBorder"),
		})
		if tw then
			tw.Completed:Connect(function()
				if self._animToken == token and not self.Open then
					popupCard.Visible = false
				end
			end)
		else
			popupCard.Visible = false
		end
	end

	function self:Set(newVal, silent)
		if self.Multi then
			local nextMap = {}
			if type(newVal) == "table" then
				for k, v in pairs(newVal) do
					if type(k) == "number" then
						nextMap[tostring(v)] = true
					elseif v == true then
						nextMap[tostring(k)] = true
					end
				end
			end
			self.Value = nextMap
		else
			self.Value = newVal
		end
		refreshHighlights()
		if not silent then
			utils.SafeCall(self.Callback, self.Value)
			for _, fn in ipairs(self._callbacks) do
				utils.SafeCall(fn, self.Value)
			end
		end
	end

	function self:Get()
		return self.Value
	end

	function self:SetValues(newList)
		self.Values = type(newList) == "table" and newList or {}
		rebuildItems()
	end

	function self:OnChanged(fn)
		table.insert(self._callbacks, fn)
	end

	rebuildItems()
	theme:OnChanged(refreshHighlights)

	input:RegisterPopup({
		IsOpen = function()
			return self.Open
		end,
		Close = function()
			self:Close()
		end,
		ContainsPoint = function(pt)
			if not self.Open then
				return false
			end
			local pPos = popupCard.AbsolutePosition
			local pSize = popupCard.AbsoluteSize
			if pt.X >= pPos.X and pt.X <= pPos.X + pSize.X and pt.Y >= pPos.Y and pt.Y <= pPos.Y + pSize.Y then
				return true
			end
			local bPos = boxBtn.AbsolutePosition
			local bSize = boxBtn.AbsoluteSize
			return pt.X >= bPos.X and pt.X <= bPos.X + bSize.X and pt.Y >= bPos.Y and pt.Y <= bPos.Y + bSize.Y
		end,
	})

	maid:Connect(boxBtn.MouseEnter, function()
		utils.Tween(boxBtn, TweenInfo.new(0.12, Enum.EasingStyle.Quad), { BackgroundColor3 = theme:Get("ControlHover") })
	end)
	maid:Connect(boxBtn.MouseLeave, function()
		utils.Tween(boxBtn, TweenInfo.new(0.12, Enum.EasingStyle.Quad), { BackgroundColor3 = theme:Get("ControlBg") })
	end)
	maid:Connect(boxBtn.MouseButton1Click, function()
		if self.Open then
			self:Close()
		else
			self:OpenMenu()
		end
	end)

	config:Register(flag, {
		IgnoreConfig = opts.IgnoreConfig,
		Get = function()
			return self:Get()
		end,
		Set = function(v)
			self:Set(v)
		end,
	})
	ctx.Library.Options[flag] = self

	return self
end

return Dropdown

