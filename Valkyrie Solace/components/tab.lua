local Tab = {}
Tab.__index = Tab

local SidebarSection = {}
SidebarSection.__index = SidebarSection

function Tab.NewSidebarSection(window, title, order)
	local ctx = window.Ctx
	local utils = ctx.Utils
	local function bindIcon(img, name)
		if ctx.Icons and ctx.Icons.Bind then
			ctx.Icons.Bind(img, name)
		elseif ctx.Icons and ctx.Icons.Get then
			img.Image = ctx.Icons.Get(name)
		end
	end
	local theme = ctx.Theme
	local maid = ctx.Maid

	local wrapper = utils.Create("Frame", {
		Name = "SidebarSection_" .. tostring(title),
		Size = UDim2.new(1, 0, 0, 22),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = order,
		ZIndex = 6,
		Parent = window.SidebarScroll,
	})

	local headerBtn = utils.Create("TextButton", {
		Size = UDim2.new(1, 0, 0, 22),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 7,
		Parent = wrapper,
	})

	local headerLabel = utils.Create("TextLabel", {
		Position = UDim2.fromOffset(6, 0),
		Size = UDim2.new(1, -24, 1, 0),
		BackgroundTransparency = 1,
		Font = theme.Font,
		TextSize = 11,
		Text = tostring(title or "Section"),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 8,
		Parent = headerBtn,
	})
	theme:Bind(headerLabel, "TextColor3", "TextMuted")

	local chevron = utils.Create("ImageLabel", {
		Position = UDim2.new(1, -18, 0, 5),
		Size = UDim2.fromOffset(12, 12),
		BackgroundTransparency = 1,
		Rotation = 0,
		ZIndex = 8,
		Parent = headerBtn,
	})
	bindIcon(chevron, "chevron-down")
	theme:Bind(chevron, "ImageColor3", "TextMuted")

	local itemsHolder = utils.Create("Frame", {
		Position = UDim2.fromOffset(0, 24),
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 6,
		Parent = wrapper,
	})
	utils.Create("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 2),
		Parent = itemsHolder,
	})

	local self = setmetatable({
		Window = window,
		Ctx = ctx,
		Wrapper = wrapper,
		ItemsHolder = itemsHolder,
		Expanded = true,
		_itemCount = 0,
	}, SidebarSection)

	maid:Connect(headerBtn.MouseButton1Click, function()
		self.Expanded = not self.Expanded
		itemsHolder.Visible = self.Expanded
		utils.Tween(chevron, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Rotation = self.Expanded and 0 or -90,
		})
	end)

	return self
end

function SidebarSection:AddTab(name, opts)
	opts = opts or {}
	self._itemCount += 1
	return Tab.New(self.Window, self, name, self._itemCount, opts.Depth or 0, opts)
end

function Tab.New(window, sidebarSec, name, order, depth, opts)
	opts = opts or {}
	local ctx = window.Ctx
	local utils = ctx.Utils
	local function bindIcon(img, name)
		if ctx.Icons and ctx.Icons.Bind then
			ctx.Icons.Bind(img, name)
		elseif ctx.Icons and ctx.Icons.Get then
			img.Image = ctx.Icons.Get(name)
		end
	end
	local theme = ctx.Theme
	local maid = ctx.Maid

	local indent = 8 + (depth * 14)

	local rowBtn = utils.Create("TextButton", {
		Name = "SidebarItem_" .. tostring(name),
		Size = UDim2.new(1, 0, 0, 28),
		BorderSizePixel = 0,
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		LayoutOrder = order,
		ZIndex = 7,
		Parent = sidebarSec.ItemsHolder,
	})
	utils.AddCorner(rowBtn, 7)

	local rowIcon = utils.Create("ImageLabel", {
		Position = UDim2.fromOffset(indent, 6),
		Size = UDim2.fromOffset(15, 15),
		BackgroundTransparency = 1,
		ZIndex = 8,
		Parent = rowBtn,
	})
	bindIcon(rowIcon, opts.Icon or "layers")

	local rowLabel = utils.Create("TextLabel", {
		Position = UDim2.fromOffset(indent + 21, 0),
		Size = UDim2.new(1, -(indent + 26), 1, 0),
		BackgroundTransparency = 1,
		Font = theme.Font,
		TextSize = 13,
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

	local pagePadding = utils.Create("UIPadding", {
		PaddingTop = UDim.new(0, 12),
		PaddingBottom = UDim.new(0, 16),
		PaddingLeft = UDim.new(0, 16),
		PaddingRight = UDim.new(0, 16),
		Parent = pageScroll,
	})

	utils.Create("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 10),
		Parent = pageScroll,
	})

	local self = setmetatable({
		Window = window,
		SidebarSection = sidebarSec,
		Ctx = ctx,
		Name = tostring(name),
		Title = opts.Title or tostring(name),
		Subtitle = opts.Subtitle or "",
		Depth = depth,
		RowButton = rowBtn,
		RowIcon = rowIcon,
		RowLabel = rowLabel,
		Page = pageScroll,
		PagePadding = pagePadding,
		Sections = {},
		Active = false,
		_sectionCount = 0,
	}, Tab)

	local function refreshColors(animate)
		local targetBg = theme:Get("Accent")
		local targetTxt = self.Active and theme:Get("TextOnAccent") or theme:Get("TextPrimary")
		local targetIcon = self.Active and theme:Get("TextOnAccent") or theme:Get("Accent")
		local targetTransp = self.Active and 0 or 1

		if animate then
			local info = TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			if self.Active then
				rowBtn.BackgroundColor3 = targetBg
			end
			utils.Tween(rowBtn, info, { BackgroundTransparency = targetTransp })
			utils.Tween(rowLabel, info, { TextColor3 = targetTxt })
			utils.Tween(rowIcon, info, { ImageColor3 = targetIcon })
		else
			rowBtn.BackgroundTransparency = targetTransp
			rowBtn.BackgroundColor3 = targetBg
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

	if not instant and self.PagePadding then
		self.PagePadding.PaddingTop = UDim.new(0, 22)
		utils.Tween(
			self.PagePadding,
			TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
			{ PaddingTop = UDim.new(0, 12) }
		)
	end

	win.ActiveTab = self
	win.TitleLabel.Text = self.Title
	win.SubtitleLabel.Text = self.Subtitle
	win:_recordHistory(self)
	if win.SearchInput.Text ~= "" then
		win:_applySearchFilter(win.SearchInput.Text)
	end
end

function Tab:AddSubPage(name, opts)
	opts = opts or {}
	self.SidebarSection._itemCount += 1
	return Tab.New(
		self.Window,
		self.SidebarSection,
		name,
		self.SidebarSection._itemCount,
		self.Depth + 1,
		opts
	)
end

function Tab:AddSection(title)
	self._sectionCount += 1
	return self.Ctx.Components.Section.New(self, title, self._sectionCount)
end

function Tab:AddGroup(title)
	return self:AddSection(title)
end

return Tab
