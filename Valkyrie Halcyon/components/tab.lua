-- Valkyrie Halcyon | components/tab.lua
-- Tab button in TabStrip + 2-column scrollable page + Section builder

local Tab = {}
Tab.__index = Tab

function Tab.New(window, name, order)
	local ctx = window.Ctx
	local utils = ctx.Utils
	local theme = ctx.Theme
	local maid = ctx.Maid

	local textBounds = utils.GetTextSize(name, theme.Font, theme.TextSize)
	local width = math.max(54, math.ceil(textBounds.X) + 18)

	-- Outer tab frame (acts as 1px border around tab)
	local tabBorder = utils.Create("Frame", {
		Name = "Tab_" .. tostring(name),
		Size = UDim2.fromOffset(width, 22),
		BorderSizePixel = 0,
		LayoutOrder = order,
		ZIndex = 4,
		Parent = window.TabStrip,
	})
	theme:Bind(tabBorder, "BackgroundColor3", "SectionBorder")

	local tabFill = utils.Create("TextButton", {
		Name = "Button",
		Position = UDim2.fromOffset(1, 1),
		Size = UDim2.new(1, -2, 1, -2),
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Font = theme.Font,
		TextSize = theme.TextSize,
		Text = tostring(name),
		ZIndex = 5,
		Parent = tabBorder,
	})
	theme:Bind(tabFill, "BackgroundColor3", "TabInactiveBg")
	theme:Bind(tabFill, "TextColor3", "TextSecondary")

	-- Bottom 1px connector bar so the active tab seamlessly merges with ContentBg
	local bottomBridge = utils.Create("Frame", {
		Name = "BottomBridge",
		Position = UDim2.new(0, 1, 1, -1),
		Size = UDim2.new(1, -2, 0, 2),
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 6,
		Parent = tabBorder,
	})
	theme:Bind(bottomBridge, "BackgroundColor3", "TabActiveBg")

	-- Tab Page with 2 scrollable columns
	local page = utils.Create("Frame", {
		Name = "Page_" .. tostring(name),
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Visible = false,
		ZIndex = 2,
		Parent = window.ContentFrame,
	})

	local function createColumn(colName, pos, size)
		local scroll = utils.Create("ScrollingFrame", {
			Name = colName,
			Position = pos,
			Size = size,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ScrollBarThickness = 2,
			CanvasSize = UDim2.new(0, 0, 0, 0),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			BottomImage = "rbxasset://textures/ui/Scroll/scroll-middle.png",
			TopImage = "rbxasset://textures/ui/Scroll/scroll-middle.png",
			ZIndex = 2,
			Parent = page,
		})
		theme:Bind(scroll, "ScrollBarImageColor3", "Accent")

		utils.Create("UIPadding", {
			PaddingTop = UDim.new(0, 8),
			PaddingBottom = UDim.new(0, 8),
			PaddingLeft = UDim.new(0, 4),
			PaddingRight = UDim.new(0, 4),
			Parent = scroll,
		})

		utils.Create("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 10),
			Parent = scroll,
		})
		return scroll
	end

	local leftCol = createColumn(
		"LeftColumn",
		UDim2.fromOffset(4, 0),
		UDim2.new(0.5, -6, 1, 0)
	)
	local rightCol = createColumn(
		"RightColumn",
		UDim2.new(0.5, 2, 0, 0),
		UDim2.new(0.5, -6, 1, 0)
	)

	local self = setmetatable({
		Window = window,
		Ctx = ctx,
		Name = name,
		TabBorder = tabBorder,
		TabButton = tabFill,
		BottomBridge = bottomBridge,
		Page = page,
		LeftColumn = leftCol,
		RightColumn = rightCol,
		_sectionCount = 0,
		Active = false,
	}, Tab)

	maid:Connect(tabFill.MouseButton1Click, function()
		self:Select()
	end)

	maid:Connect(tabFill.MouseEnter, function()
		if not self.Active then
			tabFill.TextColor3 = theme:Get("TextPrimary")
		end
	end)

	maid:Connect(tabFill.MouseLeave, function()
		if not self.Active then
			tabFill.TextColor3 = theme:Get("TextSecondary")
		end
	end)

	return self
end

function Tab:Select()
	local win = self.Window
	local theme = self.Ctx.Theme
	self.Ctx.Input:CloseAllPopups()

	for _, t in ipairs(win.Tabs) do
		local isTarget = (t == self)
		t.Active = isTarget
		t.Page.Visible = isTarget
		t.BottomBridge.Visible = isTarget
		t.TabBorder.Size = UDim2.fromOffset(t.TabBorder.Size.X.Offset, isTarget and 23 or 22)
		t.TabButton.BackgroundColor3 = theme:Get(isTarget and "TabActiveBg" or "TabInactiveBg")
		t.TabButton.TextColor3 = theme:Get(isTarget and "TextPrimary" or "TextSecondary")
	end
	win.ActiveTab = self
end

function Tab:AddSection(title, side)
	self._sectionCount += 1
	local targetSide = side
	if not targetSide or targetSide == "Auto" then
		targetSide = (self._sectionCount % 2 == 1) and "Left" or "Right"
	end
	local column = (tostring(targetSide):lower() == "right") and self.RightColumn or self.LeftColumn
	return self.Ctx.Components.Section.New(self, column, title, self._sectionCount)
end

function Tab:AddLeftSection(title)
	return self:AddSection(title, "Left")
end

function Tab:AddRightSection(title)
	return self:AddSection(title, "Right")
end

return Tab

