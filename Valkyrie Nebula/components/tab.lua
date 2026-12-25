local Tab = {}
Tab.__index = Tab

local Category = {}
Category.__index = Category

local SubTab = {}
SubTab.__index = SubTab

local function bindIcon(ctx, img, name)
	if ctx.Icons and ctx.Icons.Bind then
		ctx.Icons.Bind(img, name)
	elseif ctx.Icons and ctx.Icons.Get then
		img.Image = ctx.Icons.Get(name)
	end
end

function Tab.NewCategory(window, title, order)
	local ctx = window.Ctx
	local utils = ctx.Utils
	local theme = ctx.Theme

	local wrapper = utils.Create("Frame", {
		Name = "Category_" .. tostring(title),
		Size = UDim2.new(1, 0, 0, 20),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = order,
		ZIndex = 6,
		Parent = window.SidebarScroll,
	})

	local headerLabel = utils.Create("TextLabel", {
		Position = UDim2.fromOffset(8, 2),
		Size = UDim2.new(1, -12, 0, 16),
		BackgroundTransparency = 1,
		Font = theme.Font,
		TextSize = 11,
		Text = tostring(title or "General"),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 7,
		Parent = wrapper,
	})
	theme:Bind(headerLabel, "TextColor3", "TextMuted")

	local itemsHolder = utils.Create("Frame", {
		Position = UDim2.fromOffset(0, 21),
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 6,
		Parent = wrapper,
	})
	utils.Create("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 3),
		Parent = itemsHolder,
	})

	local cat = setmetatable({
		Window = window,
		Ctx = ctx,
		Wrapper = wrapper,
		ItemsHolder = itemsHolder,
		_itemCount = 0,
	}, Category)

	window.Categories[tostring(title)] = cat
	return cat
end

function Category:AddTab(name, opts)
	self._itemCount += 1
	return Tab.New(self.Window, self, name, self._itemCount, opts)
end

function Tab.New(window, category, name, order, opts)
	opts = opts or {}
	local ctx = window.Ctx
	local utils = ctx.Utils
	local theme = ctx.Theme
	local maid = ctx.Maid

	local parentHolder = category and category.ItemsHolder or window.SidebarScroll

	local rowBtn = utils.Create("TextButton", {
		Name = "SidebarTab_" .. tostring(name),
		Size = UDim2.new(1, 0, 0, 30),
		BorderSizePixel = 0,
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		LayoutOrder = order,
		ZIndex = 7,
		Parent = parentHolder,
	})
	utils.AddCorner(rowBtn, 6)
	local rowStroke = utils.AddStroke(rowBtn, theme:Get("Hairline"), 1, 1)
	theme:Bind(rowStroke, "Color", "Hairline")

	local rowIcon = utils.Create("ImageLabel", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 10, 0.5, 0),
		Size = UDim2.fromOffset(14, 14),
		BackgroundTransparency = 1,
		ZIndex = 8,
		Parent = rowBtn,
	})
	bindIcon(ctx, rowIcon, opts.Icon or "layers")

	local rowLabel = utils.Create("TextLabel", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 32, 0.5, 0),
		Size = UDim2.new(1, -40, 0, 18),
		BackgroundTransparency = 1,
		Font = theme.Font,
		TextSize = 12,
		Text = tostring(name),
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 8,
		Parent = rowBtn,
	})

	local self = setmetatable({
		Window = window,
		Category = category,
		Ctx = ctx,
		Name = tostring(name),
		RowButton = rowBtn,
		RowStroke = rowStroke,
		RowIcon = rowIcon,
		RowLabel = rowLabel,
		SubTabs = {},
		ActiveSubTab = nil,
		Active = false,
		_subOrder = 0,
		_defaultSubTab = nil,
	}, Tab)

	local function refreshColors(animate)
		local targetBg = theme:Get("SidebarActive")
		local targetTxt = self.Active and theme:Get("TextPrimary") or theme:Get("TextSecondary")
		local targetIcon = self.Active and theme:Get("Accent") or theme:Get("TextMuted")
		local targetTransp = self.Active and 0 or 1
		local targetStrokeTransp = self.Active and 0.25 or 1

		if animate then
			local info = TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			if self.Active then
				rowBtn.BackgroundColor3 = targetBg
			end
			utils.Tween(rowBtn, info, { BackgroundTransparency = targetTransp })
			utils.Tween(rowStroke, info, { Transparency = targetStrokeTransp })
			utils.Tween(rowLabel, info, { TextColor3 = targetTxt })
			utils.Tween(rowIcon, info, { ImageColor3 = targetIcon })
		else
			rowBtn.BackgroundTransparency = targetTransp
			rowBtn.BackgroundColor3 = targetBg
			rowStroke.Transparency = targetStrokeTransp
			rowLabel.TextColor3 = targetTxt
			rowIcon.ImageColor3 = targetIcon
		end
	end

	self._refreshColors = refreshColors
	theme:OnChanged(function()
		refreshColors(false)
	end)

	table.insert(window.Tabs, self)
	if not window.ActiveTab then
		self:Select(true)
	else
		refreshColors(false)
	end

	maid:Connect(rowBtn.MouseButton1Click, function()
		self:Select()
	end)

	maid:Connect(rowBtn.MouseEnter, function()
		if not self.Active then
			rowBtn.BackgroundColor3 = theme:Get("SidebarHover")
			utils.Tween(rowBtn, TweenInfo.new(0.12, Enum.EasingStyle.Quad), { BackgroundTransparency = 0 })
		end
	end)

	maid:Connect(rowBtn.MouseLeave, function()
		if not self.Active then
			utils.Tween(rowBtn, TweenInfo.new(0.12, Enum.EasingStyle.Quad), { BackgroundTransparency = 1 })
		end
	end)

	return self
end

function Tab:Select(instant)
	if self.Active and not instant then
		return
	end
	local win = self.Window
	self.Ctx.Input:CloseAllPopups()

	for _, t in ipairs(win.Tabs) do
		local isTarget = (t == self)
		t.Active = isTarget
		if t._refreshColors then
			t._refreshColors(not instant)
		end
		for _, sub in ipairs(t.SubTabs) do
			sub.TopButton.Visible = isTarget
			sub.Page.Visible = isTarget and (sub == t.ActiveSubTab)
		end
	end

	win.ActiveTab = self
	if self.ActiveSubTab then
		self.ActiveSubTab:Select(instant)
	elseif #self.SubTabs > 0 then
		self.SubTabs[1]:Select(instant)
	end
end

function Tab:AddSubTab(name, opts)
	opts = opts or {}
	self._subOrder += 1
	local win = self.Window
	local ctx = self.Ctx
	local utils = ctx.Utils
	local theme = ctx.Theme
	local maid = ctx.Maid

	local labelStr = tostring(name or "Tab")
	local bounds = utils.GetTextBounds(labelStr, 12, theme.BoldFont, 180)
	local btnWidth = math.max(58, math.ceil(bounds.X) + 26)

	local topBtn = utils.Create("TextButton", {
		Name = "SubTab_" .. labelStr,
		Size = UDim2.fromOffset(btnWidth, 30),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		Visible = self.Active,
		LayoutOrder = self._subOrder,
		ZIndex = 7,
		Parent = win.SubTabStrip,
	})
	utils.AddCorner(topBtn, 6)
	theme:Bind(topBtn, "BackgroundColor3", "SubTabActiveBg")

	local topLabel = utils.Create("TextLabel", {
		Size = UDim2.new(1, 0, 1, -2),
		BackgroundTransparency = 1,
		Font = theme.Font,
		TextSize = 12,
		Text = labelStr,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 8,
		Parent = topBtn,
	})

	local underline = utils.Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, 0),
		Size = UDim2.fromOffset(math.max(20, btnWidth - 20), 2),
		BorderSizePixel = 0,
		ZIndex = 9,
		Parent = topBtn,
	})
	utils.AddCorner(underline, 1)
	theme:Bind(underline, "BackgroundColor3", "Accent")

	local pageScroll = utils.Create("ScrollingFrame", {
		Name = "SubPage_" .. labelStr,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 3,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		BottomImage = "rbxasset://textures/ui/Scroll/scroll-middle.png",
		TopImage = "rbxasset://textures/ui/Scroll/scroll-middle.png",
		Visible = false,
		ZIndex = 3,
		Parent = win.ContentContainer,
	})
	theme:Bind(pageScroll, "ScrollBarImageColor3", "TextMuted")

	local columnsHolder = utils.Create("Frame", {
		Position = UDim2.fromOffset(12, 12),
		Size = UDim2.new(1, -28, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 3,
		Parent = pageScroll,
	})
	utils.Create("UIPadding", {
		PaddingBottom = UDim.new(0, 14),
		Parent = columnsHolder,
	})

	local leftColumn = utils.Create("Frame", {
		Name = "LeftColumn",
		Size = UDim2.new(0.5, -5, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 3,
		Parent = columnsHolder,
	})
	utils.Create("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 10),
		Parent = leftColumn,
	})

	local rightColumn = utils.Create("Frame", {
		Name = "RightColumn",
		Position = UDim2.new(0.5, 5, 0, 0),
		Size = UDim2.new(0.5, -5, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 3,
		Parent = columnsHolder,
	})
	utils.Create("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 10),
		Parent = rightColumn,
	})

	local sub = setmetatable({
		Tab = self,
		Window = win,
		Ctx = ctx,
		Name = labelStr,
		TopButton = topBtn,
		TopLabel = topLabel,
		Underline = underline,
		Page = pageScroll,
		ColumnsHolder = columnsHolder,
		LeftColumn = leftColumn,
		RightColumn = rightColumn,
		Active = false,
		_leftCount = 0,
		_rightCount = 0,
		_underMaxW = math.max(20, btnWidth - 20),
	}, SubTab)

	local function refreshSubColors(animate)
		local bgTransp = sub.Active and 0 or 1
		local txtColor = sub.Active and theme:Get("TextPrimary") or theme:Get("TextMuted")
		local underSize = sub.Active and UDim2.fromOffset(sub._underMaxW, 2) or UDim2.fromOffset(0, 2)
		local underTransp = sub.Active and 0 or 1

		if animate then
			local info = TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
			utils.Tween(topBtn, info, { BackgroundTransparency = bgTransp })
			utils.Tween(topLabel, info, { TextColor3 = txtColor })
			utils.Tween(underline, info, { Size = underSize, BackgroundTransparency = underTransp })
		else
			topBtn.BackgroundTransparency = bgTransp
			topLabel.TextColor3 = txtColor
			underline.Size = underSize
			underline.BackgroundTransparency = underTransp
		end
	end

	sub._refreshColors = refreshSubColors
	theme:OnChanged(function()
		refreshSubColors(false)
	end)

	table.insert(self.SubTabs, sub)
	if not self.ActiveSubTab then
		sub:Select(true)
	else
		refreshSubColors(false)
	end

	maid:Connect(topBtn.MouseButton1Click, function()
		sub:Select()
	end)

	maid:Connect(topBtn.MouseEnter, function()
		if not sub.Active then
			utils.Tween(topLabel, TweenInfo.new(0.12, Enum.EasingStyle.Quad), {
				TextColor3 = theme:Get("TextSecondary"),
			})
		end
	end)

	maid:Connect(topBtn.MouseLeave, function()
		if not sub.Active then
			utils.Tween(topLabel, TweenInfo.new(0.12, Enum.EasingStyle.Quad), {
				TextColor3 = theme:Get("TextMuted"),
			})
		end
	end)

	return sub
end

function SubTab:Select(instant)
	if self.Active and not instant then
		return
	end
	local tab = self.Tab
	local utils = self.Ctx.Utils
	self.Ctx.Input:CloseAllPopups()

	for _, s in ipairs(tab.SubTabs) do
		local isTarget = (s == self)
		s.Active = isTarget
		s.Page.Visible = tab.Active and isTarget
		if s._refreshColors then
			s._refreshColors(not instant)
		end
	end

	tab.ActiveSubTab = self
	if not instant and tab.Active and self.ColumnsHolder then
		self.ColumnsHolder.Position = UDim2.fromOffset(12, 18)
		utils.Tween(
			self.ColumnsHolder,
			TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
			{ Position = UDim2.fromOffset(12, 12) }
		)
	end
end

function SubTab:AddLeftSection(title, opts)
	self._leftCount += 1
	return self.Ctx.Components.Section.New(self, self.LeftColumn, title, self._leftCount, opts)
end

function SubTab:AddRightSection(title, opts)
	self._rightCount += 1
	return self.Ctx.Components.Section.New(self, self.RightColumn, title, self._rightCount, opts)
end

function SubTab:AddLeftGroupbox(title, opts)
	return self:AddLeftSection(title, opts)
end

function SubTab:AddRightGroupbox(title, opts)
	return self:AddRightSection(title, opts)
end

function Tab:_ensureDefaultSubTab()
	if self._defaultSubTab then
		return self._defaultSubTab
	end
	if #self.SubTabs > 0 then
		return self.SubTabs[1]
	end
	local sub = self:AddSubTab(self.Name)
	self._defaultSubTab = sub
	return sub
end

function Tab:AddLeftSection(title, opts)
	return self:_ensureDefaultSubTab():AddLeftSection(title, opts)
end

function Tab:AddRightSection(title, opts)
	return self:_ensureDefaultSubTab():AddRightSection(title, opts)
end

function Tab:AddLeftGroupbox(title, opts)
	return self:AddLeftSection(title, opts)
end

function Tab:AddRightGroupbox(title, opts)
	return self:AddRightSection(title, opts)
end

return Tab

