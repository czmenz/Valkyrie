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

	local row, titleLbl = section:CreateRowShell(opts, 37)
	titleLbl.Size = UDim2.new(1, -158, 0, 18)

	local boxBtn = utils.Create("TextButton", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -14, 0.5, 0),
		Size = UDim2.fromOffset(134, 24),
		BackgroundTransparency = theme:GetTransparency("ControlBg"),
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = "",
		ZIndex = 7,
		Parent = row,
	})
	utils.AddCorner(boxBtn, 6)
	local boxStroke = utils.AddStroke(boxBtn, theme:Get("ControlBorder"), 1, theme:GetTransparency("ControlBorder"))
	theme:Bind(boxStroke, "Color", "ControlBorder")
	theme:BindTransparency(boxStroke, "Transparency", "ControlBorder")
	theme:Bind(boxBtn, "BackgroundColor3", "ControlBg")
	theme:BindTransparency(boxBtn, "BackgroundTransparency", "ControlBg")

	local valueLbl = utils.Create("TextLabel", {
		Position = UDim2.fromOffset(8, 0),
		Size = UDim2.new(1, -24, 1, 0),
		BackgroundTransparency = 1,
		Font = theme.RegularFont,
		TextSize = theme.TextSize,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 8,
		Parent = boxBtn,
	})
	theme:Bind(valueLbl, "TextColor3", "TextPrimary")

	local arrowIcon = utils.Create("ImageLabel", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -7, 0.5, 0),
		Size = UDim2.fromOffset(11, 11),
		BackgroundTransparency = 1,
		Rotation = 0,
		ZIndex = 8,
		Parent = boxBtn,
	})
	bindIcon(ctx, arrowIcon, "chevron-down")
	theme:Bind(arrowIcon, "ImageColor3", "TextMuted")

	local popupCard = utils.Create("Frame", {
		Size = UDim2.fromOffset(134, 10),
		BackgroundTransparency = theme:GetTransparency("PopupBg"),
		BorderSizePixel = 0,
		Visible = false,
		ClipsDescendants = true,
		ZIndex = 210,
		Parent = window.PopupLayer,
	})
	utils.AddCorner(popupCard, 8)
	local popupStroke = utils.AddStroke(popupCard, theme:Get("ControlBorder"), 1, theme:GetTransparency("ControlBorder"))
	theme:Bind(popupStroke, "Color", "ControlBorder")
	theme:BindTransparency(popupStroke, "Transparency", "ControlBorder")
	theme:Bind(popupCard, "BackgroundColor3", "PopupBg")
	theme:BindTransparency(popupCard, "BackgroundTransparency", "PopupBg")
	if window.AddPopupShadow then
		window:AddPopupShadow(popupCard, 8, 209)
	end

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
			entry.Label.TextColor3 = active and theme:Get("Accent") or theme:Get("TextRow")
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
				Size = UDim2.new(1, -24, 1, 0),
				BackgroundTransparency = 1,
				Font = theme.RegularFont,
				TextSize = theme.TextSize,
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
				utils.Tween(itemBtn, TweenInfo.new(0.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), { BackgroundTransparency = 0.25 })
			end)
			maid:Connect(itemBtn.MouseLeave, function()
				utils.Tween(itemBtn, TweenInfo.new(0.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), { BackgroundTransparency = 1 })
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
		local s = math.max(theme:GetScale(), 0.01)
		local absPos = boxBtn.AbsolutePosition
		local absSize = boxBtn.AbsoluteSize
		local ax, ay = absPos.X / s, absPos.Y / s
		local aw, ah = absSize.X / s, absSize.Y / s
		local count = math.max(#self.Values, 1)
		local rawH = count * 26 + 8
		local maxH = 176
		local targetH = math.min(rawH, maxH)
		popupScroll.ScrollBarThickness = (rawH > maxH) and 2 or 0

		popupCard.Position = UDim2.fromOffset(ax, ay + ah + 1)
		popupCard.Size = UDim2.fromOffset(aw, targetH)
		popupCard.Visible = true
		input:SyncBackdrop()

		local info = TweenInfo.new(0.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)
		utils.Tween(popupCard, info, {
			Position = UDim2.fromOffset(ax, ay + ah + 4),
		})
		utils.Tween(arrowIcon, info, {
			Rotation = 180,
		})
		utils.Tween(boxStroke, info, {
			Color = theme:Get("Accent"),
			Transparency = 0.2,
		})
	end

	function self:Close()
		if not self.Open then
			return
		end
		self.Open = false
		self._animToken += 1
		input:SyncBackdrop()
		popupCard.Visible = false
		local info = TweenInfo.new(0.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)
		utils.Tween(arrowIcon, info, {
			Rotation = 0,
		})
		utils.Tween(boxStroke, info, {
			Color = theme:Get("ControlBorder"),
			Transparency = theme:GetTransparency("ControlBorder"),
		})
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
	})

	maid:Connect(boxBtn.MouseEnter, function()
		utils.Tween(boxBtn, TweenInfo.new(0.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
			BackgroundColor3 = theme:Get("ControlHover"),
			BackgroundTransparency = theme:GetTransparency("ControlHover"),
		})
	end)
	maid:Connect(boxBtn.MouseLeave, function()
		utils.Tween(boxBtn, TweenInfo.new(0.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
			BackgroundColor3 = theme:Get("ControlBg"),
			BackgroundTransparency = theme:GetTransparency("ControlBg"),
		})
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

