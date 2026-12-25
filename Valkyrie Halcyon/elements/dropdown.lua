-- Valkyrie Halcyon | elements/dropdown.lua
-- Informant.wtf style List / Dropdown (single & multi-select) with floating popup menu

local Dropdown = {}
Dropdown.__index = Dropdown

function Dropdown.New(section, opts)
	opts = opts or {}
	local ctx = section.Ctx
	local utils = ctx.Utils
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

	local row = utils.Create("Frame", {
		Name = "Dropdown_" .. tostring(text),
		Size = UDim2.new(1, 0, 0, 35),
		BackgroundTransparency = 1,
		LayoutOrder = section:_nextOrder(),
		ZIndex = 4,
		Parent = section.Container,
	})

	local titleLbl = utils.Create("TextLabel", {
		Size = UDim2.new(1, 0, 0, 14),
		BackgroundTransparency = 1,
		Font = theme.Font,
		TextSize = theme.SmallTextSize,
		Text = tostring(text),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 5,
		Parent = row,
	})
	theme:Bind(titleLbl, "TextColor3", "TextPrimary")

	local boxBorder = utils.Create("Frame", {
		Position = UDim2.fromOffset(0, 16),
		Size = UDim2.new(1, 0, 0, 19),
		BorderSizePixel = 0,
		ZIndex = 5,
		Parent = row,
	})
	theme:Bind(boxBorder, "BackgroundColor3", "ElementBorder")

	local boxBtn = utils.Create("TextButton", {
		Position = UDim2.fromOffset(1, 1),
		Size = UDim2.new(1, -2, 1, -2),
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = "",
		ZIndex = 6,
		Parent = boxBorder,
	})
	theme:Bind(boxBtn, "BackgroundColor3", "ElementBgDark")

	local valueLbl = utils.Create("TextLabel", {
		Position = UDim2.fromOffset(6, 0),
		Size = UDim2.new(1, -24, 1, 0),
		BackgroundTransparency = 1,
		Font = theme.Font,
		TextSize = theme.SmallTextSize,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 7,
		Parent = boxBtn,
	})
	theme:Bind(valueLbl, "TextColor3", "TextPrimary")

	local arrowLbl = utils.Create("TextLabel", {
		Position = UDim2.new(1, -16, 0, 0),
		Size = UDim2.fromOffset(14, 17),
		BackgroundTransparency = 1,
		Font = theme.Font,
		TextSize = theme.SmallTextSize,
		Text = "+",
		TextXAlignment = Enum.TextXAlignment.Center,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 7,
		Parent = boxBtn,
	})
	theme:Bind(arrowLbl, "TextColor3", "TextSecondary")

	-- Floating popup list
	local popupBorder = utils.Create("Frame", {
		Name = "DropdownPopup_" .. tostring(text),
		Size = UDim2.fromOffset(180, 60),
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 210,
		Parent = window.PopupLayer,
	})
	theme:Bind(popupBorder, "BackgroundColor3", "ElementBorder")

	local popupScroll = utils.Create("ScrollingFrame", {
		Position = UDim2.fromOffset(1, 1),
		Size = UDim2.new(1, -2, 1, -2),
		BorderSizePixel = 0,
		ScrollBarThickness = 2,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ZIndex = 211,
		Parent = popupBorder,
	})
	theme:Bind(popupScroll, "BackgroundColor3", "PopupBg")
	theme:Bind(popupScroll, "ScrollBarImageColor3", "Accent")

	utils.Create("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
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
		_itemButtons = {},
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
		for optKey, itemBtn in pairs(self._itemButtons) do
			local active = self.Multi and (self.Value[optKey] == true) or (tostring(self.Value) == optKey)
			itemBtn.TextColor3 = active and theme:Get("Accent") or theme:Get("TextSecondary")
		end
	end

	local function rebuildItems()
		for _, child in ipairs(popupScroll:GetChildren()) do
			if child:IsA("TextButton") then
				child:Destroy()
			end
		end
		table.clear(self._itemButtons)

		for idx, val in ipairs(self.Values) do
			local optKey = tostring(val)
			local itemBtn = utils.Create("TextButton", {
				Size = UDim2.new(1, 0, 0, 19),
				BackgroundTransparency = 1,
				Font = theme.Font,
				TextSize = theme.SmallTextSize,
				Text = " " .. optKey,
				TextXAlignment = Enum.TextXAlignment.Left,
				AutoButtonColor = false,
				LayoutOrder = idx,
				ZIndex = 212,
				Parent = popupScroll,
			})
			self._itemButtons[optKey] = itemBtn

			maid:Connect(itemBtn.MouseEnter, function()
				itemBtn.BackgroundTransparency = 0
				itemBtn.BackgroundColor3 = theme:Get("ElementHover")
			end)
			maid:Connect(itemBtn.MouseLeave, function()
				itemBtn.BackgroundTransparency = 1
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

		local count = math.max(1, #self.Values)
		local totalH = math.min(count * 19 + 2, 160)
		popupBorder.Size = UDim2.fromOffset(math.max(60, boxBorder.AbsoluteSize.X), totalH)
		refreshHighlights()
	end

	function self:OpenMenu()
		input:CloseAllPopups()
		self.Open = true
		arrowLbl.Text = "-"
		local count = math.max(1, #self.Values)
		local totalH = math.min(count * 19 + 2, 160)
		local layerPos = window.PopupLayer.AbsolutePosition
		local bPos = boxBorder.AbsolutePosition
		local bSize = boxBorder.AbsoluteSize
		popupBorder.Position = UDim2.fromOffset(bPos.X - layerPos.X, bPos.Y - layerPos.Y + bSize.Y + 1)
		popupBorder.Size = UDim2.fromOffset(bSize.X, totalH)
		popupBorder.Visible = true
	end

	function self:Close()
		self.Open = false
		arrowLbl.Text = "+"
		popupBorder.Visible = false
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
		Frame = popupBorder,
		IgnoreFrames = { boxBorder },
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
		boxBorder.BackgroundColor3 = theme:Get("ElementBorderHover")
	end)
	maid:Connect(boxBtn.MouseLeave, function()
		boxBorder.BackgroundColor3 = theme:Get("ElementBorder")
	end)

	theme:OnChanged(function()
		refreshHighlights()
	end)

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

