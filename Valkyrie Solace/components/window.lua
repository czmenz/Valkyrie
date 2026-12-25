local Window = {}
Window.__index = Window

local function createTrafficLight(utils, parent, color, xPos, onClick)
	local btn = utils.Create("TextButton", {
		Position = UDim2.fromOffset(xPos, 16),
		Size = UDim2.fromOffset(12, 12),
		BackgroundColor3 = color,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 8,
		Parent = parent,
	})
	utils.AddCorner(btn, 999)
	utils.AddStroke(btn, Color3.fromRGB(0, 0, 0), 1, 0.84)
	if onClick then
		btn.MouseButton1Click:Connect(onClick)
	end
	return btn
end

function Window.New(ctx, opts)
	opts = opts or {}
	local utils = ctx.Utils
	local icons = ctx.Icons
	local theme = ctx.Theme
	local input = ctx.Input
	local maid = ctx.Maid

	local size = opts.Size or UDim2.fromOffset(760, 560)
	local title = opts.Title or "Valkyrie Solace"
	local subtitle = opts.Subtitle or ""
	local toggleKey = opts.ToggleKey or Enum.KeyCode.Insert
	local autoUnlockMouse = opts.AutoUnlockMouse ~= false

	local guiParent = utils.GetGuiParent()
	local screenGui = utils.Create("ScreenGui", {
		Name = "ValkyrieSolace_" .. tostring(math.random(1000, 9999)),
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		IgnoreGuiInset = true,
		DisplayOrder = 100,
		Parent = guiParent,
	})
	maid:Give(screenGui)

	local cam = utils.Services.Workspace and utils.Services.Workspace.CurrentCamera
	local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
	local startPos = opts.Position or UDim2.fromOffset(
		math.max(20, math.floor((vp.X - size.X.Offset) / 2)),
		math.max(20, math.floor((vp.Y - size.Y.Offset) / 2))
	)

	local fullWidth = size.X.Offset
	local fullHeight = size.Y.Offset
	local initialVisible = opts.Visible ~= false

	local modalBackdrop = utils.Create("TextButton", {
		Name = "ModalBackdrop",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		Active = initialVisible and autoUnlockMouse,
		Modal = initialVisible and autoUnlockMouse,
		Visible = initialVisible and autoUnlockMouse,
		ZIndex = 0,
		Parent = screenGui,
	})

	local outerFrame = utils.Create("Frame", {
		Name = "MainWindow",
		Size = initialVisible and UDim2.fromOffset(fullWidth, 0) or size,
		Position = startPos,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Active = true,
		Visible = initialVisible,
		ZIndex = 1,
		Parent = screenGui,
	})
	utils.AddCorner(outerFrame, 12)
	local windowStroke = utils.AddStroke(outerFrame, theme:Get("WindowBorder"), 1, 0)
	theme:Bind(windowStroke, "Color", "WindowBorder")

	local inputSink = utils.Create("TextButton", {
		Name = "InputSink",
		Size = UDim2.fromOffset(fullWidth, fullHeight),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		Active = true,
		Modal = initialVisible and autoUnlockMouse,
		ZIndex = 1,
		Parent = outerFrame,
	})

	local body = utils.Create("Frame", {
		Name = "Body",
		Size = UDim2.fromOffset(fullWidth, fullHeight),
		BackgroundTransparency = 1,
		Active = true,
		ZIndex = 2,
		Parent = outerFrame,
	})

	local sidebarWidth = 212
	local sidebar = utils.Create("Frame", {
		Name = "Sidebar",
		Size = UDim2.new(0, sidebarWidth, 1, 0),
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Active = true,
		ZIndex = 3,
		Parent = body,
	})
	utils.AddCorner(sidebar, 12)
	theme:Bind(sidebar, "BackgroundColor3", "SidebarBg")

	local sidebarSquareEdge = utils.Create("Frame", {
		Position = UDim2.new(1, -12, 0, 0),
		Size = UDim2.new(0, 12, 1, 0),
		BorderSizePixel = 0,
		ZIndex = 3,
		Parent = sidebar,
	})
	theme:Bind(sidebarSquareEdge, "BackgroundColor3", "SidebarBg")

	local sidebarTop = utils.Create("TextButton", {
		Name = "SidebarDrag",
		Size = UDim2.new(1, 0, 0, 44),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 6,
		Parent = sidebar,
	})

	local sidebarDivider = utils.Create("Frame", {
		Name = "SidebarDivider",
		Position = UDim2.new(1, -1, 0, 0),
		Size = UDim2.new(0, 1, 1, 0),
		BorderSizePixel = 0,
		ZIndex = 7,
		Parent = sidebar,
	})
	theme:Bind(sidebarDivider, "BackgroundColor3", "Hairline")

	local sidebarScroll = utils.Create("ScrollingFrame", {
		Name = "SidebarScroll",
		Position = UDim2.fromOffset(0, 46),
		Size = UDim2.new(1, -1, 1, -54),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 2,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ZIndex = 6,
		Parent = sidebar,
	})
	theme:Bind(sidebarScroll, "ScrollBarImageColor3", "TextMuted")
	utils.Create("UIPadding", {
		PaddingLeft = UDim.new(0, 10),
		PaddingRight = UDim.new(0, 10),
		PaddingBottom = UDim.new(0, 12),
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
		Size = UDim2.new(1, -sidebarWidth, 1, 0),
		BorderSizePixel = 0,
		Active = true,
		ZIndex = 2,
		Parent = body,
	})
	utils.AddCorner(rightPane, 12)
	theme:Bind(rightPane, "BackgroundColor3", "ContentBg")

	local rightSquareEdge = utils.Create("Frame", {
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.new(0, 12, 1, 0),
		BorderSizePixel = 0,
		ZIndex = 2,
		Parent = rightPane,
	})
	theme:Bind(rightSquareEdge, "BackgroundColor3", "ContentBg")

	local toolbar = utils.Create("TextButton", {
		Name = "Toolbar",
		Size = UDim2.new(1, 0, 0, 48),
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		Active = true,
		ZIndex = 4,
		Parent = rightPane,
	})
	utils.AddCorner(toolbar, 12)
	theme:Bind(toolbar, "BackgroundColor3", "ToolbarBg")

	local toolbarLeftFill = utils.Create("Frame", {
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.fromOffset(12, 48),
		BorderSizePixel = 0,
		ZIndex = 4,
		Parent = toolbar,
	})
	theme:Bind(toolbarLeftFill, "BackgroundColor3", "ToolbarBg")

	local toolbarBottomRightFill = utils.Create("Frame", {
		Position = UDim2.new(1, -12, 1, -12),
		Size = UDim2.fromOffset(12, 12),
		BorderSizePixel = 0,
		ZIndex = 4,
		Parent = toolbar,
	})
	theme:Bind(toolbarBottomRightFill, "BackgroundColor3", "ToolbarBg")

	local toolbarLine = utils.Create("Frame", {
		Position = UDim2.new(0, 0, 1, -1),
		Size = UDim2.new(1, 0, 0, 1),
		BorderSizePixel = 0,
		ZIndex = 6,
		Parent = toolbar,
	})
	theme:Bind(toolbarLine, "BackgroundColor3", "Hairline")

	local sidebarBtn = utils.Create("TextButton", {
		Name = "SidebarToggle",
		Position = UDim2.fromOffset(14, 12),
		Size = UDim2.fromOffset(26, 24),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 7,
		Parent = toolbar,
	})
	utils.AddCorner(sidebarBtn, 6)
	local sbIconBox = utils.Create("Frame", {
		Position = UDim2.fromOffset(5, 5),
		Size = UDim2.fromOffset(16, 13),
		BackgroundTransparency = 1,
		ZIndex = 8,
		Parent = sidebarBtn,
	})
	utils.AddCorner(sbIconBox, 3)
	local sbStroke = utils.AddStroke(sbIconBox, theme:Get("TextSecondary"), 1.3, 0)
	theme:Bind(sbStroke, "Color", "TextSecondary")
	local sbSplit = utils.Create("Frame", {
		Position = UDim2.fromOffset(5, 1),
		Size = UDim2.new(0, 1, 1, -2),
		BorderSizePixel = 0,
		ZIndex = 8,
		Parent = sbIconBox,
	})
	theme:Bind(sbSplit, "BackgroundColor3", "TextSecondary")

	local backBtn = utils.Create("TextButton", {
		Name = "BackBtn",
		Position = UDim2.fromOffset(46, 12),
		Size = UDim2.fromOffset(22, 24),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 7,
		Parent = toolbar,
	})
	local backIcon = utils.Create("ImageLabel", {
		Position = UDim2.fromOffset(4, 5),
		Size = UDim2.fromOffset(14, 14),
		BackgroundTransparency = 1,
		Image = icons.Get("chevron-right"),
		Rotation = 180,
		ZIndex = 8,
		Parent = backBtn,
	})
	theme:Bind(backIcon, "ImageColor3", "TextMuted")

	local fwdBtn = utils.Create("TextButton", {
		Name = "ForwardBtn",
		Position = UDim2.fromOffset(68, 12),
		Size = UDim2.fromOffset(22, 24),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 7,
		Parent = toolbar,
	})
	local fwdIcon = utils.Create("ImageLabel", {
		Position = UDim2.fromOffset(4, 5),
		Size = UDim2.fromOffset(14, 14),
		BackgroundTransparency = 1,
		Image = icons.Get("chevron-right"),
		ZIndex = 8,
		Parent = fwdBtn,
	})
	theme:Bind(fwdIcon, "ImageColor3", "TextMuted")

	local titleLabel = utils.Create("TextLabel", {
		Name = "Title",
		Position = UDim2.fromOffset(100, 8),
		Size = UDim2.new(1, -295, 0, 18),
		BackgroundTransparency = 1,
		Font = theme.BoldFont,
		TextSize = 14,
		Text = title,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 7,
		Parent = toolbar,
	})
	theme:Bind(titleLabel, "TextColor3", "TextPrimary")

	local subtitleLabel = utils.Create("TextLabel", {
		Name = "Subtitle",
		Position = UDim2.fromOffset(100, 25),
		Size = UDim2.new(1, -295, 0, 14),
		BackgroundTransparency = 1,
		Font = theme.Font,
		TextSize = 11,
		Text = subtitle,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 7,
		Parent = toolbar,
	})
	theme:Bind(subtitleLabel, "TextColor3", "TextMuted")

	local searchBoxFrame = utils.Create("Frame", {
		Name = "SearchBox",
		Position = UDim2.new(1, -184, 0, 10),
		Size = UDim2.fromOffset(170, 27),
		BorderSizePixel = 0,
		ZIndex = 7,
		Parent = toolbar,
	})
	utils.AddCorner(searchBoxFrame, 7)
	local searchStroke = utils.AddStroke(searchBoxFrame, theme:Get("ControlBorder"), 1, 0.3)
	theme:Bind(searchStroke, "Color", "ControlBorder")
	theme:Bind(searchBoxFrame, "BackgroundColor3", "ControlBg")

	local searchIcon = utils.Create("ImageLabel", {
		Position = UDim2.fromOffset(8, 7),
		Size = UDim2.fromOffset(13, 13),
		BackgroundTransparency = 1,
		Image = icons.Get("search"),
		ZIndex = 8,
		Parent = searchBoxFrame,
	})
	theme:Bind(searchIcon, "ImageColor3", "TextMuted")

	local searchInput = utils.Create("TextBox", {
		Position = UDim2.fromOffset(26, 0),
		Size = UDim2.new(1, -34, 1, 0),
		BackgroundTransparency = 1,
		Font = theme.Font,
		TextSize = 12,
		Text = "",
		PlaceholderText = "Search",
		ClearTextOnFocus = false,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		ClipsDescendants = true,
		ZIndex = 8,
		Parent = searchBoxFrame,
	})
	theme:Bind(searchInput, "TextColor3", "TextPrimary")
	theme:Bind(searchInput, "PlaceholderColor3", "TextMuted")

	local contentContainer = utils.Create("Frame", {
		Name = "ContentContainer",
		Position = UDim2.fromOffset(0, 48),
		Size = UDim2.new(1, 0, 1, -48),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		ZIndex = 3,
		Parent = rightPane,
	})

	local popupLayer = utils.Create("Frame", {
		Name = "PopupLayer",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 200,
		Parent = screenGui,
	})

	input:MakeDraggable(sidebarTop, outerFrame, maid)
	input:MakeDraggable(toolbar, outerFrame, maid)

	local self = setmetatable({
		Ctx = ctx,
		ScreenGui = screenGui,
		Root = outerFrame,
		ModalBackdrop = modalBackdrop,
		InputSink = inputSink,
		Body = body,
		Sidebar = sidebar,
		SidebarSquareEdge = sidebarSquareEdge,
		SidebarScroll = sidebarScroll,
		RightPane = rightPane,
		RightSquareEdge = rightSquareEdge,
		TitleLabel = titleLabel,
		SubtitleLabel = subtitleLabel,
		BackIcon = backIcon,
		ForwardIcon = fwdIcon,
		SearchInput = searchInput,
		ContentContainer = contentContainer,
		PopupLayer = popupLayer,
		SidebarSections = {},
		Tabs = {},
		ActiveTab = nil,
		Visible = initialVisible,
		ToggleKey = toggleKey,
		AutoUnlockMouse = autoUnlockMouse,
		SidebarCollapsed = false,
		_sidebarWidth = sidebarWidth,
		_fullWidth = fullWidth,
		_fullHeight = fullHeight,
		_animToken = 0,
		_history = {},
		_historyIdx = 0,
		_navigatingHistory = false,
		_defaultTitle = title,
		_defaultSubtitle = subtitle,
		_prevMouseBehavior = nil,
		_prevMouseIcon = nil,
		_onToggleCallbacks = {},
	}, Window)

	createTrafficLight(utils, sidebarTop, Color3.fromRGB(255, 95, 87), 14, function()
		self:SetVisible(false)
	end)
	createTrafficLight(utils, sidebarTop, Color3.fromRGB(254, 188, 46), 34, function()
		self:ToggleSidebar()
	end)
	createTrafficLight(utils, sidebarTop, Color3.fromRGB(40, 200, 64), 54, function()
		self:SetThemeMode(theme.Mode == "Light" and "Dark" or "Light")
	end)

	maid:Connect(sidebarBtn.MouseButton1Click, function()
		self:ToggleSidebar()
	end)
	maid:Connect(sidebarBtn.MouseEnter, function()
		sidebarBtn.BackgroundTransparency = 0
		utils.Tween(sidebarBtn, TweenInfo.new(0.14, Enum.EasingStyle.Quad), { BackgroundColor3 = theme:Get("ControlBg") })
	end)
	maid:Connect(sidebarBtn.MouseLeave, function()
		sidebarBtn.BackgroundTransparency = 1
	end)

	maid:Connect(backBtn.MouseButton1Click, function()
		self:GoBack()
	end)
	maid:Connect(fwdBtn.MouseButton1Click, function()
		self:GoForward()
	end)

	maid:Connect(searchInput.Focused, function()
		local info = TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		utils.Tween(searchStroke, info, { Color = theme:Get("Accent"), Transparency = 0 })
		utils.Tween(searchBoxFrame, info, { BackgroundColor3 = theme:Get("CardBg") })
		utils.Tween(searchIcon, info, { ImageColor3 = theme:Get("Accent") })
	end)
	maid:Connect(searchInput.FocusLost, function()
		local info = TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		utils.Tween(searchStroke, info, { Color = theme:Get("ControlBorder"), Transparency = 0.3 })
		utils.Tween(searchBoxFrame, info, { BackgroundColor3 = theme:Get("ControlBg") })
		utils.Tween(searchIcon, info, { ImageColor3 = theme:Get("TextMuted") })
	end)
	maid:Connect(searchInput:GetPropertyChangedSignal("Text"), function()
		self:_applySearchFilter(searchInput.Text)
	end)

	if initialVisible then
		local info = TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		utils.Tween(outerFrame, info, { Size = UDim2.fromOffset(fullWidth, fullHeight) })
	end

	local uis = input.UIS
	local runService = utils.Services.RunService
	local cas = utils.Services.ContextActionService
	local sinkActionName = "ValkyrieSolace_MouseSink_" .. tostring(math.random(1000, 9999))
	local sinkBound = false

	local function setMouseSink(enabled)
		if not cas then
			return
		end
		if enabled and not sinkBound then
			sinkBound = true
			pcall(function()
				cas:BindActionAtPriority(
					sinkActionName,
					function()
						return Enum.ContextActionResult.Sink
					end,
					false,
					Enum.ContextActionPriority.High.Value + 5000,
					Enum.UserInputType.MouseButton1,
					Enum.UserInputType.MouseButton2
				)
			end)
		elseif not enabled and sinkBound then
			sinkBound = false
			pcall(function()
				cas:UnbindAction(sinkActionName)
			end)
		end
	end

	local function applyMouseUnlock()
		if not self.AutoUnlockMouse or not uis then
			return
		end
		if self._prevMouseBehavior == nil then
			self._prevMouseBehavior = uis.MouseBehavior
			self._prevMouseIcon = uis.MouseIconEnabled
		end
		if uis.MouseBehavior ~= Enum.MouseBehavior.Default then
			uis.MouseBehavior = Enum.MouseBehavior.Default
		end
		if not uis.MouseIconEnabled then
			uis.MouseIconEnabled = true
		end
	end

	local function restoreMouseState()
		setMouseSink(false)
		if not uis then
			return
		end
		if self._prevMouseBehavior ~= nil then
			pcall(function()
				uis.MouseBehavior = self._prevMouseBehavior
			end)
			self._prevMouseBehavior = nil
		end
		if self._prevMouseIcon ~= nil then
			pcall(function()
				uis.MouseIconEnabled = self._prevMouseIcon
			end)
			self._prevMouseIcon = nil
		end
	end

	self._setMouseSink = setMouseSink
	self._restoreMouse = restoreMouseState
	maid:Give(restoreMouseState)

	if initialVisible and autoUnlockMouse then
		setMouseSink(true)
	end

	if runService then
		maid:Connect(runService.RenderStepped, function()
			if self.Visible and self.AutoUnlockMouse then
				applyMouseUnlock()
			end
		end)
	end

	maid:Connect(uis.InputBegan, function(inputObj, gameProcessed)
		if gameProcessed or ctx.IsBindingKey then
			return
		end
		if input.IsKeyMatch(inputObj, self.ToggleKey) then
			self:Toggle()
		end
	end)

	return self
end

function Window:_updateHistoryButtons()
	local theme = self.Ctx.Theme
	self.BackIcon.ImageColor3 = (self._historyIdx > 1) and theme:Get("TextPrimary") or theme:Get("TextMuted")
	self.ForwardIcon.ImageColor3 = (self._historyIdx < #self._history) and theme:Get("TextPrimary") or theme:Get("TextMuted")
end

function Window:_recordHistory(tab)
	if self._navigatingHistory then
		self:_updateHistoryButtons()
		return
	end
	if self._history[self._historyIdx] == tab then
		self:_updateHistoryButtons()
		return
	end
	for i = #self._history, self._historyIdx + 1, -1 do
		table.remove(self._history, i)
	end
	table.insert(self._history, tab)
	self._historyIdx = #self._history
	self:_updateHistoryButtons()
end

function Window:GoBack()
	if self._historyIdx > 1 then
		self._historyIdx -= 1
		self._navigatingHistory = true
		self._history[self._historyIdx]:Select()
		self._navigatingHistory = false
		self:_updateHistoryButtons()
	end
end

function Window:GoForward()
	if self._historyIdx < #self._history then
		self._historyIdx += 1
		self._navigatingHistory = true
		self._history[self._historyIdx]:Select()
		self._navigatingHistory = false
		self:_updateHistoryButtons()
	end
end

function Window:_applySearchFilter(query)
	local q = string.lower((query or ""):gsub("^%s+", ""):gsub("%s+$", ""))
	if not self.ActiveTab then
		return
	end
	for _, sec in ipairs(self.ActiveTab.Sections) do
		local anyVisible = false
		for _, item in ipairs(sec.SearchEntries) do
			local match = (q == "") or (string.find(item.SearchText, q, 1, true) ~= nil)
			item.Row.Visible = match
			if match then
				anyVisible = true
			end
		end
		sec:RefreshDividers()
		if sec.Wrapper then
			sec.Wrapper.Visible = (q == "") or anyVisible
		end
	end
end

function Window:ToggleSidebar()
	self.SidebarCollapsed = not self.SidebarCollapsed
	local w = self.SidebarCollapsed and 0 or self._sidebarWidth
	local info = TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	self.RightSquareEdge.Visible = not self.SidebarCollapsed
	self.Ctx.Utils.Tween(self.Sidebar, info, { Size = UDim2.new(0, w, 1, 0) })
	self.Ctx.Utils.Tween(self.RightPane, info, {
		Position = UDim2.fromOffset(w, 0),
		Size = UDim2.new(1, -w, 1, 0),
	})
end

function Window:AddSidebarSection(title)
	local sec = self.Ctx.Components.Tab.NewSidebarSection(self, title, #self.SidebarSections + 1)
	table.insert(self.SidebarSections, sec)
	return sec
end

function Window:AddSection(title)
	return self:AddSidebarSection(title)
end

function Window:AddTab(name, opts)
	if #self.SidebarSections == 0 then
		self:AddSidebarSection("Navigation")
	end
	return self.SidebarSections[1]:AddTab(name, opts)
end

function Window:SetTitle(text)
	self._defaultTitle = tostring(text or "")
	self.TitleLabel.Text = self._defaultTitle
end

function Window:SetSubtitle(text)
	self._defaultSubtitle = tostring(text or "")
	self.SubtitleLabel.Text = self._defaultSubtitle
end

function Window:SetThemeMode(mode)
	self.Ctx.Theme:SetMode(mode)
	self:_updateHistoryButtons()
end

function Window:SetAutoUnlockMouse(state)
	self.AutoUnlockMouse = state and true or false
	local activeModal = self.Visible and self.AutoUnlockMouse
	self.InputSink.Modal = activeModal
	self.ModalBackdrop.Visible = activeModal
	self.ModalBackdrop.Active = activeModal
	self.ModalBackdrop.Modal = activeModal
	if self._setMouseSink then
		self._setMouseSink(activeModal)
	end
	if not self.AutoUnlockMouse and self._restoreMouse then
		self._restoreMouse()
	end
end

function Window:SetVisible(state)
	local target = state and true or false
	if self.Visible == target then
		return
	end
	self.Visible = target
	self._animToken += 1
	local token = self._animToken
	local utils = self.Ctx.Utils

	local activeModal = target and self.AutoUnlockMouse
	self.InputSink.Modal = activeModal
	self.ModalBackdrop.Visible = activeModal
	self.ModalBackdrop.Active = activeModal
	self.ModalBackdrop.Modal = activeModal
	if self._setMouseSink then
		self._setMouseSink(activeModal)
	end

	if target then
		self.Root.Visible = true
		local info = TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		utils.Tween(self.Root, info, { Size = UDim2.fromOffset(self._fullWidth, self._fullHeight) })
	else
		self.Ctx.Input:CloseAllPopups()
		if self._restoreMouse then
			self._restoreMouse()
		end
		local info = TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		local tw = utils.Tween(self.Root, info, { Size = UDim2.fromOffset(self._fullWidth, 0) })
		if tw then
			tw.Completed:Connect(function()
				if self._animToken == token and not self.Visible and self.Root then
					self.Root.Visible = false
				end
			end)
		else
			self.Root.Visible = false
		end
	end

	for _, fn in ipairs(self._onToggleCallbacks) do
		utils.SafeCall(fn, self.Visible)
	end
end

function Window:Toggle()
	self:SetVisible(not self.Visible)
end

function Window:SetToggleKey(key)
	self.ToggleKey = key
end

function Window:OnToggle(fn)
	if type(fn) == "function" then
		table.insert(self._onToggleCallbacks, fn)
	end
end

function Window:Destroy()
	self.Ctx.Library:Unload()
end

return Window
