local Tab = {}
Tab.__index = Tab

local SidebarSection = {}
SidebarSection.__index = SidebarSection

local function createDocGlyph(utils, parent)
	local box = utils.Create("Frame", {
		Size = UDim2.fromOffset(11, 13),
		BackgroundTransparency = 1,
		ZIndex = 6,
		Parent = parent,
	})
	utils.AddCorner(box, 2)
	local stroke = utils.AddStroke(box, Color3.fromRGB(0, 122, 255), 1.3, 0)

	local line1 = utils.Create("Frame", {
		Position = UDim2.fromOffset(2, 4),
		Size = UDim2.fromOffset(7, 1),
		BorderSizePixel = 0,
		ZIndex = 7,
		Parent = box,
	})
	local line2 = utils.Create("Frame", {
		Position = UDim2.fromOffset(2, 7),
		Size = UDim2.fromOffset(5, 1),
		BorderSizePixel = 0,
		ZIndex = 7,
		Parent = box,
	})
	return box, stroke, line1, line2
end

function Tab.NewSidebarSection(window, title, order)
	local ctx = window.Ctx
	local utils = ctx.Utils
	local theme = ctx.Theme
	local maid = ctx.Maid

	local wrapper = utils.Create("Frame", {
		Name = "SidebarSection_" .. tostring(title),
		Size = UDim2.new(1, 0, 0, 22),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = order,
		ZIndex = 4,
		Parent = window.SidebarScroll,
	})

	local headerBtn = utils.Create("TextButton", {
		Size = UDim2.new(1, 0, 0, 22),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 5,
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
		ZIndex = 6,
		Parent = headerBtn,
	})
	theme:Bind(headerLabel, "TextColor3", "TextMuted")

	local chevron = utils.Create("TextLabel", {
		Position = UDim2.new(1, -18, 0, 0),
		Size = UDim2.fromOffset(14, 22),
		BackgroundTransparency = 1,
		Font = theme.Font,
		TextSize = 11,
		Text = "v",
		ZIndex = 6,
		Parent = headerBtn,
	})
	theme:Bind(chevron, "TextColor3", "TextMuted")

	local itemsHolder = utils.Create("Frame", {
		Position = UDim2.fromOffset(0, 24),
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 4,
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
		chevron.Text = self.Expanded and "v" or ">"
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
	local theme = ctx.Theme
	local maid = ctx.Maid

	local indent = 8 + (depth * 14)

	local rowBtn = utils.Create("TextButton", {
		Name = "SidebarItem_" .. tostring(name),
		Size = UDim2.new(1, 0, 0, 28),
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = "",
		LayoutOrder = order,
		ZIndex = 5,
		Parent = sidebarSec.ItemsHolder,
	})
	utils.AddCorner(rowBtn, 7)

	local glyphHolder = utils.Create("Frame", {
		Position = UDim2.fromOffset(indent, 7),
		Size = UDim2.fromOffset(13, 14),
		BackgroundTransparency = 1,
		ZIndex = 6,
		Parent = rowBtn,
	})
	local _, glyphStroke, glyphLine1, glyphLine2 = createDocGlyph(utils, glyphHolder)

	local rowLabel = utils.Create("TextLabel", {
		Position = UDim2.fromOffset(indent + 19, 0),
		Size = UDim2.new(1, -(indent + 24), 1, 0),
		BackgroundTransparency = 1,
		Font = theme.Font,
		TextSize = 13,
		Text = tostring(name),
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 6,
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
		ZIndex = 2,
		Parent = window.ContentContainer,
	})
	theme:Bind(pageScroll, "ScrollBarImageColor3", "TextMuted")

	utils.Create("UIPadding", {
		PaddingTop = UDim.new(0, 14),
		PaddingBottom = UDim.new(0, 18),
		PaddingLeft = UDim.new(0, 16),
		PaddingRight = UDim.new(0, 16),
		Parent = pageScroll,
	})

	utils.Create("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 12),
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
		RowLabel = rowLabel,
		GlyphStroke = glyphStroke,
		GlyphLine1 = glyphLine1,
		GlyphLine2 = glyphLine2,
		Page = pageScroll,
		Sections = {},
		Active = false,
		_sectionCount = 0,
	}, Tab)

	local function refreshColors()
		if self.Active then
			rowBtn.BackgroundTransparency = 0
			rowBtn.BackgroundColor3 = theme:Get("Accent")
			rowLabel.TextColor3 = theme:Get("TextOnAccent")
			glyphStroke.Color = theme:Get("TextOnAccent")
			glyphLine1.BackgroundColor3 = theme:Get("TextOnAccent")
			glyphLine2.BackgroundColor3 = theme:Get("TextOnAccent")
		else
			rowBtn.BackgroundTransparency = 1
			rowLabel.TextColor3 = theme:Get("TextPrimary")
			glyphStroke.Color = theme:Get("Accent")
			glyphLine1.BackgroundColor3 = theme:Get("Accent")
			glyphLine2.BackgroundColor3 = theme:Get("Accent")
		end
	end

	self._refreshColors = refreshColors
	theme:OnChanged(refreshColors)

	table.insert(window.Tabs, self)
	if not window.ActiveTab then
		self:Select()
	else
		refreshColors()
	end

	maid:Connect(rowBtn.MouseButton1Click, function()
		self:Select()
	end)

	maid:Connect(rowBtn.MouseEnter, function()
		if not self.Active then
			rowBtn.BackgroundTransparency = 0
			rowBtn.BackgroundColor3 = theme:Get("SidebarHover")
		end
	end)

	maid:Connect(rowBtn.MouseLeave, function()
		if not self.Active then
			rowBtn.BackgroundTransparency = 1
		end
	end)

	return self
end

function Tab:Select()
	local win = self.Window
	self.Ctx.Input:CloseAllPopups()

	for _, t in ipairs(win.Tabs) do
		local isTarget = (t == self)
		t.Active = isTarget
		t.Page.Visible = isTarget
		if t._refreshColors then
			t._refreshColors()
		end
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
