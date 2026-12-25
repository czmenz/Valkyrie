local Tab = {}
Tab.__index = Tab

local Category = {}
Category.__index = Category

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
		Size = UDim2.new(1, 0, 0, 15),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = order,
		ZIndex = 6,
		Parent = window.SidebarScroll,
	})

	local headerLabel = utils.Create("TextLabel", {
		Position = UDim2.fromOffset(10, 0),
		Size = UDim2.new(1, -10, 0, 10),
		BackgroundTransparency = 1,
		Font = theme.RegularFont,
		TextSize = theme.HeadingSize,
		Text = string.upper(tostring(title or "GENERAL")),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 7,
		Parent = wrapper,
	})
	theme:Bind(headerLabel, "TextColor3", "CategoryText")

	local itemsHolder = utils.Create("Frame", {
		Position = UDim2.fromOffset(0, 15),
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 6,
		Parent = wrapper,
	})
	utils.Create("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 5),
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
		Size = UDim2.new(1, 0, 0, 32),
		BorderSizePixel = 0,
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		LayoutOrder = order,
		ZIndex = 7,
		Parent = parentHolder,
	})
	utils.AddCorner(rowBtn, 8)

	local rowIcon = utils.Create("ImageLabel", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 10, 0.5, 0),
		Size = UDim2.fromOffset(14, 14),
		BackgroundTransparency = 1,
		ZIndex = 8,
		Parent = rowBtn,
	})
	bindIcon(ctx, rowIcon, opts.Icon or "crosshair")

	local rowLabel = utils.Create("TextLabel", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 35, 0.5, 0),
		Size = UDim2.new(1, -45, 0, 18),
		BackgroundTransparency = 1,
		Font = theme.Font,
		TextSize = theme.TextSize,
		Text = tostring(name),
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 8,
		Parent = rowBtn,
	})

	local pageScroll = utils.Create("ScrollingFrame", {
		Name = "Page_" .. tostring(name),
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
		Parent = window.ContentContainer,
	})
	theme:Bind(pageScroll, "ScrollBarImageColor3", "TextMuted")

	local columnsHolder = utils.Create("Frame", {
		Position = UDim2.fromOffset(15, 15),
		Size = UDim2.new(1, -30, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 3,
		Parent = pageScroll,
	})
	utils.Create("UIPadding", {
		PaddingBottom = UDim.new(0, 15),
		Parent = columnsHolder,
	})

	local leftColumn = utils.Create("Frame", {
		Name = "LeftColumn",
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.fromOffset(293, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 3,
		Parent = columnsHolder,
	})
	utils.Create("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 15),
		Parent = leftColumn,
	})

	local rightColumn = utils.Create("Frame", {
		Name = "RightColumn",
		Position = UDim2.fromOffset(308, 0),
		Size = UDim2.fromOffset(292, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 3,
		Parent = columnsHolder,
	})
	utils.Create("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 15),
		Parent = rightColumn,
	})

	local self = setmetatable({
		Window = window,
		Category = category,
		Ctx = ctx,
		Name = tostring(name),
		RowButton = rowBtn,
		RowIcon = rowIcon,
		RowLabel = rowLabel,
		Page = pageScroll,
		ColumnsHolder = columnsHolder,
		LeftColumn = leftColumn,
		RightColumn = rightColumn,
		Sections = {},
		Active = false,
		_leftCount = 0,
		_rightCount = 0,
	}, Tab)

	local hovered = false
	local function refreshColors(animate)
		local anim = self.Active and 1 or (hovered and 0.5 or 0)
		local targetBg = theme:Get("SidebarActive")
		local targetTxt = theme:Get("TextRow"):Lerp(theme:Get("TextPrimary"), anim)
		local targetIcon = theme:Get("TextRow"):Lerp(theme:Get("Accent"), anim)
		local targetTxtTrans = 0.4 * (1 - anim)
		local targetTransp = 1 - theme:GetAlpha("SidebarActive") * 0.4 * anim

		if animate then
			local info = TweenInfo.new(0.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)
			rowBtn.BackgroundColor3 = targetBg
			utils.Tween(rowBtn, info, { BackgroundTransparency = targetTransp })
			utils.Tween(rowLabel, info, { TextColor3 = targetTxt, TextTransparency = targetTxtTrans })
			utils.Tween(rowIcon, info, { ImageColor3 = targetIcon, ImageTransparency = targetTxtTrans })
		else
			rowBtn.BackgroundTransparency = targetTransp
			rowBtn.BackgroundColor3 = targetBg
			rowLabel.TextColor3 = targetTxt
			rowLabel.TextTransparency = targetTxtTrans
			rowIcon.ImageColor3 = targetIcon
			rowIcon.ImageTransparency = targetTxtTrans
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
		hovered = true
		if not self.Active then
			refreshColors(true)
		end
	end)

	maid:Connect(rowBtn.MouseLeave, function()
		hovered = false
		if not self.Active then
			refreshColors(true)
		end
	end)

	return self
end

function Tab:Select(instant)
	if self.Active and not instant then
		return
	end
	local win = self.Window
	local utils = self.Ctx.Utils
	self.Ctx.Input:CloseAllPopups()

	for _, t in ipairs(win.Tabs) do
		local isTarget = (t == self)
		t.Active = isTarget
		t.Page.Visible = isTarget
		if t._refreshColors then
			t._refreshColors(not instant)
		end
	end

	win.ActiveTab = self
	if not instant and self.ColumnsHolder then
		self.ColumnsHolder.Position = UDim2.fromOffset(15, 25)
		utils.Tween(
			self.ColumnsHolder,
			TweenInfo.new(0.15, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out),
			{ Position = UDim2.fromOffset(15, 15) }
		)
	end
	if win.SearchInput and win.SearchInput.Text ~= "" then
		self:_applySearch(string.lower(win.SearchInput.Text))
	end
end

function Tab:_applySearch(q)
	for _, sec in ipairs(self.Sections) do
		sec:FilterRows(q)
	end
end

function Tab:AddLeftSection(title, opts)
	self._leftCount += 1
	local sec = self.Ctx.Components.Section.New(self, self.LeftColumn, title, self._leftCount, opts)
	table.insert(self.Sections, sec)
	return sec
end

function Tab:AddRightSection(title, opts)
	self._rightCount += 1
	local sec = self.Ctx.Components.Section.New(self, self.RightColumn, title, self._rightCount, opts)
	table.insert(self.Sections, sec)
	return sec
end

function Tab:AddLeftGroupbox(title, opts)
	return self:AddLeftSection(title, opts)
end

function Tab:AddRightGroupbox(title, opts)
	return self:AddRightSection(title, opts)
end

return Tab

