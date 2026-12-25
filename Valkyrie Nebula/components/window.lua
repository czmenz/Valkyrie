local Window = {}
Window.__index = Window

function Window.New(ctx, opts)
	opts = opts or {}
	local utils = ctx.Utils
	local theme = ctx.Theme
	local input = ctx.Input
	local maid = ctx.Maid

	local size = opts.Size or UDim2.fromOffset(740, 540)
	local title = tostring(opts.Title or "Nebula")
	local toggleKey = opts.ToggleKey or Enum.KeyCode.Insert
	local autoUnlockMouse = opts.AutoUnlockMouse ~= false

	local footerLeftText = tostring(opts.FooterLeft or "Nebula for Roblox")
	local usageTimeText = tostring(opts.UsageTime or "32 days left")
	local usernameText = tostring(opts.Username or "Nebula")

	local guiParent = utils.GetGuiParent()
	local screenGui = utils.Create("ScreenGui", {
		Name = "ValkyrieNebula_" .. tostring(math.random(1000, 9999)),
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = 500,
		Parent = guiParent,
	})
	maid:Add(screenGui)

	local fullWidth = size.X.Offset
	local fullHeight = size.Y.Offset
	local sidebarWidth = 174
	local topBarHeight = 48
	local footerHeight = 28

	local startPos = opts.Position or UDim2.new(0.5, -math.floor(fullWidth / 2), 0.5, -math.floor(fullHeight / 2))
	local initialVisible = opts.Visible ~= false

	local outerFrame = utils.Create("Frame", {
		Name = "MainWindow",
		Size = size,
		Position = startPos,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Active = true,
		Visible = false,
		ZIndex = 1,
		Parent = screenGui,
	})
	utils.AddCorner(outerFrame, 10)
	theme:Bind(outerFrame, "BackgroundColor3", "WindowBg")
	local windowStroke = utils.AddStroke(outerFrame, theme:Get("WindowBorder"), 1, 0)
	theme:Bind(windowStroke, "Color", "WindowBorder")

	local windowScale = utils.Create("UIScale", {
		Scale = initialVisible and 0.96 or 1,
		Parent = outerFrame,
	})

	local inputSink = utils.Create("TextButton", {
		Name = "InputSink",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		Active = true,
		Modal = initialVisible and autoUnlockMouse,
		ZIndex = 1,
		Parent = outerFrame,
	})

	local sidebar = utils.Create("Frame", {
		Name = "Sidebar",
		Size = UDim2.new(0, sidebarWidth, 1, -footerHeight),
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Active = true,
		ZIndex = 3,
		Parent = outerFrame,
	})
	utils.AddCorner(sidebar, 10)
	theme:Bind(sidebar, "BackgroundColor3", "SidebarBg")

	local sidebarRightFill = utils.Create("Frame", {
		Position = UDim2.new(1, -10, 0, 0),
		Size = UDim2.new(0, 10, 1, 0),
		BorderSizePixel = 0,
		ZIndex = 3,
		Parent = sidebar,
	})
	theme:Bind(sidebarRightFill, "BackgroundColor3", "SidebarBg")

	local sidebarBottomFill = utils.Create("Frame", {
		Position = UDim2.new(0, 0, 1, -10),
		Size = UDim2.new(1, 0, 0, 10),
		BorderSizePixel = 0,
		ZIndex = 3,
		Parent = sidebar,
	})
	theme:Bind(sidebarBottomFill, "BackgroundColor3", "SidebarBg")

	local sidebarDivider = utils.Create("Frame", {
		Name = "SidebarDivider",
		Position = UDim2.new(1, -1, 0, 0),
		Size = UDim2.new(0, 1, 1, 0),
		BorderSizePixel = 0,
		ZIndex = 6,
		Parent = sidebar,
	})
	theme:Bind(sidebarDivider, "BackgroundColor3", "Hairline")

	local brandHeader = utils.Create("TextButton", {
		Name = "BrandHeader",
		Size = UDim2.new(1, 0, 0, topBarHeight),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 6,
		Parent = sidebar,
	})

	local brandBox = utils.Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, -24, 0, 26),
		BackgroundTransparency = 1,
		ZIndex = 7,
		Parent = brandHeader,
	})

	local titleBounds = utils.GetTextBounds(title, 18, theme.BoldFont, 140)
	local titleWidth = math.ceil(titleBounds.X) + 4
	local brandLabel = utils.Create("TextLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, -1),
		Size = UDim2.fromOffset(titleWidth, 22),
		BackgroundTransparency = 1,
		Font = theme.BoldFont,
		TextSize = 18,
		Text = title,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 8,
		Parent = brandBox,
	})
	theme:Bind(brandLabel, "TextColor3", "TextPrimary")

	local highlightLen = tonumber(opts.BrandHighlight) or math.max(2, math.ceil(#title * 0.55))
	local highlightWidth = math.max(18, math.floor(titleWidth * (math.min(highlightLen, #title) / math.max(#title, 1))))
	local brandUnderline = utils.Create("Frame", {
		Position = UDim2.new(0.5, -math.floor(titleWidth / 2), 1, -2),
		Size = UDim2.fromOffset(highlightWidth, 2),
		BorderSizePixel = 0,
		ZIndex = 9,
		Parent = brandBox,
	})
	utils.AddCorner(brandUnderline, 1)
	theme:Bind(brandUnderline, "BackgroundColor3", "Accent")

	local sidebarScroll = utils.Create("ScrollingFrame", {
		Name = "SidebarScroll",
		Position = UDim2.fromOffset(0, topBarHeight + 4),
		Size = UDim2.new(1, -1, 1, -(topBarHeight + 10)),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 2,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ZIndex = 5,
		Parent = sidebar,
	})
	theme:Bind(sidebarScroll, "ScrollBarImageColor3", "TextMuted")
	utils.Create("UIPadding", {
		PaddingTop = UDim.new(0, 2),
		PaddingLeft = UDim.new(0, 10),
		PaddingRight = UDim.new(0, 10),
		PaddingBottom = UDim.new(0, 10),
		Parent = sidebarScroll,
	})
	utils.Create("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 4),
		Parent = sidebarScroll,
	})

	local rightPane = utils.Create("Frame", {
		Name = "RightPane",
		Position = UDim2.fromOffset(sidebarWidth, 0),
		Size = UDim2.new(1, -sidebarWidth, 1, -footerHeight),
		BackgroundTransparency = 1,
		Active = true,
		ZIndex = 2,
		Parent = outerFrame,
	})

	local topBar = utils.Create("TextButton", {
		Name = "TopBar",
		Size = UDim2.new(1, 0, 0, topBarHeight),
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		Active = true,
		ZIndex = 4,
		Parent = rightPane,
	})
	utils.AddCorner(topBar, 10)
	theme:Bind(topBar, "BackgroundColor3", "TopBarBg")

	local topBarLeftFill = utils.Create("Frame", {
		Size = UDim2.new(0, 10, 1, 0),
		BorderSizePixel = 0,
		ZIndex = 4,
		Parent = topBar,
	})
	theme:Bind(topBarLeftFill, "BackgroundColor3", "TopBarBg")

	local topBarBottomFill = utils.Create("Frame", {
		Position = UDim2.new(0, 0, 1, -10),
		Size = UDim2.new(1, 0, 0, 10),
		BorderSizePixel = 0,
		ZIndex = 4,
		Parent = topBar,
	})
	theme:Bind(topBarBottomFill, "BackgroundColor3", "TopBarBg")

	local topBarLine = utils.Create("Frame", {
		Position = UDim2.new(0, 0, 1, -1),
		Size = UDim2.new(1, 0, 0, 1),
		BorderSizePixel = 0,
		ZIndex = 5,
		Parent = topBar,
	})
	theme:Bind(topBarLine, "BackgroundColor3", "Hairline")

	local subTabStrip = utils.Create("Frame", {
		Name = "SubTabStrip",
		Position = UDim2.fromOffset(14, 0),
		Size = UDim2.new(1, -28, 1, -1),
		BackgroundTransparency = 1,
		ZIndex = 6,
		Parent = topBar,
	})
	utils.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 6),
		Parent = subTabStrip,
	})

	local contentContainer = utils.Create("Frame", {
		Name = "ContentContainer",
		Position = UDim2.fromOffset(0, topBarHeight),
		Size = UDim2.new(1, 0, 1, -topBarHeight),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		ZIndex = 3,
		Parent = rightPane,
	})

	local footerBar = utils.Create("Frame", {
		Name = "FooterBar",
		Position = UDim2.new(0, 0, 1, -footerHeight),
		Size = UDim2.new(1, 0, 0, footerHeight),
		BorderSizePixel = 0,
		ZIndex = 6,
		Parent = outerFrame,
	})
	utils.AddCorner(footerBar, 10)
	theme:Bind(footerBar, "BackgroundColor3", "FooterBg")

	local footerTopFill = utils.Create("Frame", {
		Size = UDim2.new(1, 0, 0, 10),
		BorderSizePixel = 0,
		ZIndex = 6,
		Parent = footerBar,
	})
	theme:Bind(footerTopFill, "BackgroundColor3", "FooterBg")

	local footerTopLine = utils.Create("Frame", {
		Size = UDim2.new(1, 0, 0, 1),
		BorderSizePixel = 0,
		ZIndex = 7,
		Parent = footerBar,
	})
	theme:Bind(footerTopLine, "BackgroundColor3", "Hairline")

	local footerLeftLabel = utils.Create("TextLabel", {
		Position = UDim2.fromOffset(14, 0),
		Size = UDim2.new(0.55, -14, 1, 0),
		BackgroundTransparency = 1,
		Font = theme.Font,
		TextSize = 11,
		Text = footerLeftText,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 8,
		Parent = footerBar,
	})
	theme:Bind(footerLeftLabel, "TextColor3", "TextMuted")

	local footerRightHolder = utils.Create("Frame", {
		Position = UDim2.new(0.5, 0, 0, 0),
		Size = UDim2.new(0.5, -14, 1, 0),
		BackgroundTransparency = 1,
		ZIndex = 8,
		Parent = footerBar,
	})
	utils.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 4),
		Parent = footerRightHolder,
	})

	local usageLabel = utils.Create("TextLabel", {
		Size = UDim2.fromOffset(0, 20),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		Font = theme.Font,
		TextSize = 11,
		Text = usageTimeText .. ",",
		TextYAlignment = Enum.TextYAlignment.Center,
		LayoutOrder = 1,
		ZIndex = 8,
		Parent = footerRightHolder,
	})
	theme:Bind(usageLabel, "TextColor3", "TextMuted")

	local userLabel = utils.Create("TextLabel", {
		Size = UDim2.fromOffset(0, 20),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		Font = theme.BoldFont,
		TextSize = 11,
		Text = usernameText,
		TextYAlignment = Enum.TextYAlignment.Center,
		LayoutOrder = 2,
		ZIndex = 8,
		Parent = footerRightHolder,
	})
	theme:Bind(userLabel, "TextColor3", "Accent")

	local popupLayer = utils.Create("Frame", {
		Name = "PopupLayer",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 200,
		Parent = screenGui,
	})

	local popupBackdrop = utils.Create("TextButton", {
		Name = "PopupBackdrop",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		Active = false,
		Visible = false,
		ZIndex = 201,
		Parent = popupLayer,
	})
	input:SetBackdrop(popupBackdrop)
	maid:Connect(popupBackdrop.MouseButton1Down, function()
		input:CloseAllPopups()
	end)
	maid:Connect(popupBackdrop.MouseButton2Down, function()
		input:CloseAllPopups()
	end)

	utils.BindDrag(brandHeader, outerFrame, maid)
	utils.BindDrag(topBar, outerFrame, maid)

	local self = setmetatable({
		Ctx = ctx,
		ScreenGui = screenGui,
		MainFrame = outerFrame,
		WindowScale = windowScale,
		WindowStroke = windowStroke,
		InputSink = inputSink,
		Sidebar = sidebar,
		SidebarScroll = sidebarScroll,
		BrandLabel = brandLabel,
		BrandUnderline = brandUnderline,
		SubTabStrip = subTabStrip,
		ContentContainer = contentContainer,
		FooterLeftLabel = footerLeftLabel,
		UsageLabel = usageLabel,
		UserLabel = userLabel,
		PopupLayer = popupLayer,
		Categories = {},
		Tabs = {},
		ActiveTab = nil,
		Visible = initialVisible,
		ToggleKey = toggleKey,
		AutoUnlockMouse = autoUnlockMouse,
		FullSize = size,
		_categoryCount = 0,
		_tabCount = 0,
		_onToggle = {},
		_animToken = 0,
		_usageRaw = usageTimeText,
		_usernameRaw = usernameText,
	}, Window)

	if initialVisible then
		outerFrame.Visible = true
		outerFrame.BackgroundTransparency = 0
		windowScale.Scale = 0.94
		utils.Tween(windowScale, TweenInfo.new(0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 })
		if autoUnlockMouse then
			input:SetMouseUnlocked(true)
		end
	end

	local uis = utils.Services.UserInputService
	if uis then
		maid:Connect(uis.InputBegan, function(inputObj, gameProcessed)
			if gameProcessed or ctx.IsBindingKey then
				return
			end
			if inputObj.KeyCode == self.ToggleKey then
				self:Toggle()
			end
		end)
	end

	return self
end

function Window:AddCategory(title)
	self._categoryCount += 1
	return self.Ctx.Components.Tab.NewCategory(self, title, self._categoryCount)
end

function Window:AddSidebarSection(title)
	return self:AddCategory(title)
end

function Window:AddTab(name, opts)
	opts = opts or {}
	if opts.Category then
		local cat = self.Categories[tostring(opts.Category)] or self:AddCategory(opts.Category)
		return cat:AddTab(name, opts)
	end
	self._tabCount += 1
	return self.Ctx.Components.Tab.New(self, nil, name, self._tabCount, opts)
end

function Window:SetTitle(newTitle)
	local str = tostring(newTitle or "Nebula")
	self.BrandLabel.Text = str
end

function Window:SetFooterLeft(text)
	self.FooterLeftLabel.Text = tostring(text or "")
end

function Window:SetUsageTime(text)
	self._usageRaw = tostring(text or "")
	if self._usageRaw ~= "" then
		self.UsageLabel.Text = self._usageRaw .. ","
		self.UsageLabel.Visible = true
	else
		self.UsageLabel.Text = ""
		self.UsageLabel.Visible = false
	end
end

function Window:SetUsername(text)
	self._usernameRaw = tostring(text or "")
	self.UserLabel.Text = self._usernameRaw
end

function Window:SetFooter(leftText, usageText, userText)
	if leftText ~= nil then
		self:SetFooterLeft(leftText)
	end
	if usageText ~= nil then
		self:SetUsageTime(usageText)
	end
	if userText ~= nil then
		self:SetUsername(userText)
	end
end

function Window:SetVisible(state)
	local target = state == true
	if self.Visible == target then
		return
	end
	self.Visible = target
	self._animToken += 1
	local token = self._animToken
	self.Ctx.Input:CloseAllPopups()

	local utils = self.Ctx.Utils
	self.InputSink.Modal = target and self.AutoUnlockMouse

	if target then
		self.MainFrame.Visible = true
		self.MainFrame.BackgroundTransparency = 0
		self.WindowScale.Scale = 0.93
		utils.Tween(self.WindowScale, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
			Scale = 1,
		})
		if self.AutoUnlockMouse then
			self.Ctx.Input:SetMouseUnlocked(true)
		end
	else
		self.Ctx.Input:SetMouseUnlocked(false)
		local tw = utils.Tween(self.WindowScale, TweenInfo.new(0.15, Enum.EasingStyle.Quint, Enum.EasingDirection.In), {
			Scale = 0.93,
		})
		if tw then
			tw.Completed:Connect(function()
				if self._animToken == token and not self.Visible then
					self.MainFrame.Visible = false
				end
			end)
		else
			self.MainFrame.Visible = false
		end
	end

	for _, fn in ipairs(self._onToggle) do
		pcall(fn, target)
	end
end

function Window:Toggle()
	self:SetVisible(not self.Visible)
end

function Window:SetToggleKey(keyCode)
	if typeof(keyCode) == "EnumItem" then
		self.ToggleKey = keyCode
	end
end

function Window:SetAutoUnlockMouse(state)
	self.AutoUnlockMouse = state == true
	self.InputSink.Modal = self.Visible and self.AutoUnlockMouse
	if self.Visible then
		self.Ctx.Input:SetMouseUnlocked(self.AutoUnlockMouse)
	end
end

function Window:OnToggle(fn)
	table.insert(self._onToggle, fn)
end

function Window:Destroy()
	if self.Unload then
		self:Unload()
	else
		self.Ctx.Maid:Cleanup()
	end
end

return Window

