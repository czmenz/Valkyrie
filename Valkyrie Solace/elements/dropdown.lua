local Dropdown = {}
Dropdown.__index = Dropdown

function Dropdown.New(section, opts)
	opts = opts or {}
	local ctx = section.Ctx
	local utils = ctx.Utils
	local function bindIcon(img, name)
		if ctx.Icons and ctx.Icons.Bind then
			ctx.Icons.Bind(img, name)
		elseif ctx.Icons and ctx.Icons.Get then
			img.Image = ctx.Icons.Get(name)
		end
	end
	local theme = ctx.Theme
	local input = ctx.Input
	local maid = ctx.Maid
	local window = section.Window

	local text = opts.Text or opts.Name or "List"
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

	local row = section:CreateRowShell(opts)

	local boxBtn = utils.Create("TextButton", {
		Position = UDim2.new(1, -14, 0.5, 0),
		AnchorPoint = Vector2.new(1, 0.5),
		Size = UDim2.fromOffset(148, 25),
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = "",
		ZIndex = 7,
		Parent = row,
	})
	utils.AddCorner(boxBtn, 6)
	local boxStroke = utils.AddStroke(boxBtn, theme:Get("ControlBorder"), 1, 0.25)
	theme:Bind(boxStroke, "Color", "ControlBorder")
	theme:Bind(boxBtn, "BackgroundColor3", "ControlBg")

	local valueLbl = utils.Create("TextLabel", {
		Position = UDim2.fromOffset(10, 0),
		Size = UDim2.new(1, -28, 1, 0),
		BackgroundTransparency = 1,
		Font = theme.Font,
		TextSize = 12,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 8,
		Parent = boxBtn,
	})
	theme:Bind(valueLbl, "TextColor3", "TextPrimary")

	local arrowIcon = utils.Create("ImageLabel", {
		Position = UDim2.new(1, -19, 0.5, -6),
		Size = UDim2.fromOffset(12, 12),
		BackgroundTransparency = 1,
		Rotation = 0,
		ZIndex = 8,
		Parent = boxBtn,
	})
	bindIcon(arrowIcon, "chevron-down")
	theme:Bind(arrowIcon, "ImageColor3", "TextSecondary")

	local popupCard = utils.Create("Frame", {
		Name = "DropdownPopup_" .. tostring(text),
		Size = UDim2.fromOffset(160, 0),
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Visible = false,
		ZIndex = 210,
		Parent = window.PopupLayer,
	})
	utils.AddCorner(popupCard, 8)
	local popStroke = utils.AddStroke(popupCard, theme:Get("CardBorder"), 1, 0)
	theme:Bind(popStroke, "Color", "CardBorder")
	theme:Bind(popupCard, "BackgroundColor3", "PopupBg")

	local popupScroll = utils.Create("ScrollingFrame", {
		Position = UDim2.fromOffset(4, 4),
		Size = UDim2.new(1, -8, 1, -8),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 2,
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
				Size = UDim2.new(1, -28, 1, 0),
				BackgroundTransparency = 1,
				Font = theme.Font,
				TextSize = 12,
				Text = optKey,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Center,
				ZIndex = 213,
				Parent = itemBtn,
			})

			local checkIcon = utils.Create("ImageLabel", {
				Position = UDim2.new(1, -18, 0.5, -6),
				Size = UDim2.fromOffset(12, 12),
				BackgroundTransparency = 1,
				Visible = false,
				ZIndex = 213,
				Parent = itemBtn,
			})
			bindIcon(checkIcon, "check")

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

		local count = math.max(1, #self.Values)
		local totalH = math.min(count * 26 + 8, 180)
		local layerPos = window.PopupLayer.AbsolutePosition
		local bPos = boxBtn.AbsolutePosition
		local bSize = boxBtn.AbsoluteSize

		popupCard.Position = UDim2.fromOffset(bPos.X - layerPos.X, bPos.Y - layerPos.Y + bSize.Y + 4)
		popupCard.Size = UDim2.fromOffset(bSize.X, 0)
		popupCard.Visible = true

		local openInfo = TweenInfo.new(0.16, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		utils.Tween(popupCard, openInfo, { Size = UDim2.fromOffset(bSize.X, totalH) })
		utils.Tween(arrowIcon, openInfo, { Rotation = 180 })
		utils.Tween(boxStroke, openInfo, { Color = theme:Get("Accent"), Transparency = 0 })
	end

	function self:Close()
		if not self.Open then
			return
		end
		self.Open = false
		self._animToken += 1
		local token = self._animToken
		local bWidth = popupCard.Size.X.Offset

		local closeInfo = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		utils.Tween(arrowIcon, closeInfo, { Rotation = 0 })
		utils.Tween(boxStroke, closeInfo, { Color = theme:Get("ControlBorder"), Transparency = 0.25 })
		local tw = utils.Tween(popupCard, closeInfo, { Size = UDim2.fromOffset(bWidth, 0) })
		if tw then
			tw.Completed:Connect(function()
				if self._animToken == token and not self.Open and popupCard then
					popupCard.Visible = false
				end
			end)
		else
			popupCard.Visible = false
		end
	end

	function self:Set(val, silent)
		if self.Multi then
			local nextMap = {}
			if type(val) == "table" then
				for k, v in pairs(val) do
					if type(k) == "number" then
						nextMap[tostring(v)] = true
					elseif v == true then
						nextMap[tostring(k)] = true
					end
				end
			end
			self.Value = nextMap
		else
			self.Value = val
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

	function self:Refresh(newValues, newDefault)
		self.Values = newValues or {}
		if newDefault ~= nil then
			self:Set(newDefault, true)
		elseif not self.Multi and #self.Values > 0 then
			local found = false
			for _, v in ipairs(self.Values) do
				if v == self.Value then
					found = true
					break
				end
			end
			if not found then
				self.Value = self.Values[1]
			end
		end
		rebuildItems()
	end

	function self:OnChanged(fn)
		if type(fn) == "function" then
			table.insert(self._callbacks, fn)
		end
		return self
	end

	input:RegisterPopup({
		Frame = popupCard,
		IgnoreFrames = { boxBtn },
		IsOpen = function()
			return self.Open
		end,
		OnClose = function()
			self:Close()
		end,
	})

	maid:Connect(boxBtn.MouseButton1Click, function()
		if self.Open then
			self:Close()
		else
			self:OpenMenu()
		end
	end)

	maid:Connect(boxBtn.MouseEnter, function()
		utils.Tween(boxBtn, TweenInfo.new(0.12, Enum.EasingStyle.Quad), { BackgroundColor3 = theme:Get("ControlHover") })
	end)
	maid:Connect(boxBtn.MouseLeave, function()
		utils.Tween(boxBtn, TweenInfo.new(0.12, Enum.EasingStyle.Quad), { BackgroundColor3 = theme:Get("ControlBg") })
	end)

	theme:OnChanged(refreshHighlights)
	rebuildItems()

	ctx.Config:Register(flag, {
		Type = "Dropdown",
		IgnoreConfig = opts.IgnoreConfig,
		Get = function()
			return self.Value
		end,
		Set = function(v)
			self:Set(v)
		end,
	})

	if ctx.Library and ctx.Library.Options then
		ctx.Library.Options[flag] = self
	end

	return self
end

return Dropdown
