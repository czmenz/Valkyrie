local Window = {}
Window.__index = Window

local function bindIcon(ctx, img, name)
	if ctx.Icons and ctx.Icons.Bind then
		ctx.Icons.Bind(img, name)
	elseif ctx.Icons and ctx.Icons.Get then
		img.Image = ctx.Icons.Get(name)
	end
end

local function createTopSelector(ctx, parent, maid, xPos, width, iconName, values, defaultVal, onSelected)
	local utils = ctx.Utils
	local theme = ctx.Theme
	local input = ctx.Input

	local pillBtn = utils.Create("TextButton", {
		Position = UDim2.fromOffset(xPos, 13),
		Size = UDim2.fromOffset(width, 29),
		BackgroundTransparency = 0.53,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 7,
		Parent = parent,
	})
	utils.AddCorner(pillBtn, 6)
	local stroke = utils.AddStroke(pillBtn, theme:Get("ControlBorder"), 1, 0.76)
	theme:Bind(stroke, "Color", "ControlBorder")
	theme:Bind(pillBtn, "BackgroundColor3", "ControlBg")

	local leftOffset = 10
	if iconName then
		local ico = utils.Create("ImageLabel", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 10, 0.5, 0),
			Size = UDim2.fromOffset(13, 13),
			BackgroundTransparency = 1,
			ZIndex = 8,
			Parent = pillBtn,
		})
		bindIcon(ctx, ico, iconName)
		theme:Bind(ico, "ImageColor3", "TextPrimary")
		leftOffset = 29
	end

	local label = utils.Create("TextLabel", {
		Position = UDim2.fromOffset(leftOffset, 0),
		Size = UDim2.new(1, -(leftOffset + 22), 1, 0),
		BackgroundTransparency = 1,
		Font = theme.Font,
		TextSize = 12,
		Text = tostring(defaultVal or (values and values[1]) or "Select"),
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 8,
		Parent = pillBtn,
	})
	theme:Bind(label, "TextColor3", "TextPrimary")

	local arrow = utils.Create("ImageLabel", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -8, 0.5, 0),
		Size = UDim2.fromOffset(11, 11),
		BackgroundTransparency = 1,
		Rotation = 0,
		ZIndex = 8,
		Parent = pillBtn,
	})
	bindIcon(ctx, arrow, "chevron-down")
	theme:Bind(arrow, "ImageColor3", "TextMuted")

	return {
		Button = pillBtn,
		Stroke = stroke,
		Label = label,
		Arrow = arrow,
		Values = values or {},
		Value = defaultVal or (values and values[1]) or "",
		OnSelected = onSelected,
		Open = false,
	}
end

function Window.New(ctx, opts)
	opts = opts or {}
	local utils = ctx.Utils
	local theme = ctx.Theme
	local input = ctx.Input
	local maid = ctx.Maid

	local fullWidth = 800
	local fullHeight = 613
	local sidebarWidth = 170
	local contentWidth = fullWidth - sidebarWidth
	local topBarHeight = 56
	local size = opts.Size or UDim2.fromOffset(fullWidth, fullHeight)
	fullWidth = size.X.Offset
	fullHeight = size.Y.Offset
	contentWidth = fullWidth - sidebarWidth

	local title = tostring(opts.Title or "Nocturne")
	local subtitle = tostring(opts.Subtitle or "Valkyrie Nocturne")
	local badgeText = tostring(opts.BadgeText or "NC")
	local username = tostring(opts.Username or "Nocturne")
	local userSub = tostring(opts.UserSub or "LifeTime")
	local toggleKey = opts.ToggleKey or Enum.KeyCode.Insert
	local autoUnlockMouse = opts.AutoUnlockMouse ~= false

	local guiParent = utils.GetGuiParent()
	local screenGui = utils.Create("ScreenGui", {
		Name = "ValkyrieNocturne_" .. tostring(math.random(1000, 9999)),
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = 500,
		Parent = guiParent,
	})
	maid:Add(screenGui)

	local startPos = opts.Position or UDim2.new(0.5, -math.floor(fullWidth / 2), 0.5, -math.floor(fullHeight / 2))
	local initialVisible = opts.Visible ~= false

	local outerFrame = utils.Create("Frame", {
		Name = "MainWindow",
		Size = initialVisible and UDim2.fromOffset(fullWidth, 0) or size,
		Position = startPos,
		BackgroundTransparency = 0.14,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Active = true,
		Visible = initialVisible,
		ZIndex = 1,
		Parent = screenGui,
	})
	utils.AddCorner(outerFrame, 16)
	theme:Bind(outerFrame, "BackgroundColor3", "SidebarBg")
	local windowStroke = utils.AddStroke(outerFrame, theme:Get("WindowBorder"), 1, 0.76)
	theme:Bind(windowStroke, "Color", "WindowBorder")

	local body = utils.Create("Frame", {
		Name = "Body",
		Size = UDim2.fromOffset(fullWidth, fullHeight),
		BackgroundTransparency = 1,
		ZIndex = 2,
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
		Parent = body,
	})

	local sidebar = utils.Create("Frame", {
		Name = "Sidebar",
		Size = UDim2.fromOffset(sidebarWidth, fullHeight),
		BackgroundTransparency = 1,
		ZIndex = 3,
		Parent = body,
	})

	local brandDrag = utils.Create("TextButton", {
		Name = "BrandHeader",
		Size = UDim2.fromOffset(sidebarWidth, 56),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 6,
		Parent = sidebar,
	})

	local brandBadge = utils.Create("Frame", {
		Position = UDim2.fromOffset(15, 10),
		Size = UDim2.fromOffset(35, 35),
		BorderSizePixel = 0,
		ZIndex = 7,
		Parent = brandDrag,
	})
	utils.AddCorner(brandBadge, 7)
	theme:Bind(brandBadge, "BackgroundColor3", "BadgeBg")

	local badgeShadow = utils.Create("TextLabel", {
		Position = UDim2.fromOffset(-1, 1),
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Font = theme.BoldFont,
		TextSize = 14,
		Text = badgeText,
		ZIndex = 8,
		Parent = brandBadge,
	})
	theme:Bind(badgeShadow, "TextColor3", "BadgeShadow")

	local badgeFront = utils.Create("TextLabel", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Font = theme.BoldFont,
		TextSize = 14,
		Text = badgeText,
		ZIndex = 9,
		Parent = brandBadge,
	})
	theme:Bind(badgeFront, "TextColor3", "TextPrimary")

	local titleLabel = utils.Create("TextLabel", {
		Position = UDim2.fromOffset(59, 10),
		Size = UDim2.fromOffset(102, 18),
		BackgroundTransparency = 1,
		Font = theme.BoldFont,
		TextSize = 14,
		Text = title,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 7,
		Parent = brandDrag,
	})
	theme:Bind(titleLabel, "TextColor3", "TextPrimary")

	local subtitleLabel = utils.Create("TextLabel", {
		Position = UDim2.fromOffset(59, 28),
		Size = UDim2.fromOffset(102, 13),
		BackgroundTransparency = 1,
		Font = theme.Font,
		TextSize = 10,
		Text = subtitle,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 7,
		Parent = brandDrag,
	})
	theme:Bind(subtitleLabel, "TextColor3", "TextMuted")

	local sidebarScroll = utils.Create("ScrollingFrame", {
		Name = "SidebarScroll",
		Position = UDim2.fromOffset(0, 62),
		Size = UDim2.new(1, 0, 1, -124),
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
		PaddingLeft = UDim.new(0, 10),
		PaddingRight = UDim.new(0, 10),
		PaddingBottom = UDim.new(0, 8),
		Parent = sidebarScroll,
	})
	utils.Create("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 4),
		Parent = sidebarScroll,
	})

	local profileCard = utils.Create("Frame", {
		Name = "UserProfile",
		Position = UDim2.new(0, 15, 1, -46),
		Size = UDim2.fromOffset(145, 36),
		BackgroundTransparency = 1,
		ZIndex = 7,
		Parent = sidebar,
	})

	local avatarImg = utils.Create("ImageLabel", {
		Size = UDim2.fromOffset(35, 35),
		BorderSizePixel = 0,
		ScaleType = Enum.ScaleType.Crop,
		ZIndex = 8,
		Parent = profileCard,
	})
	utils.AddCorner(avatarImg, 999)
	theme:Bind(avatarImg, "BackgroundColor3", "BadgeBg")
	local avatarStroke = utils.AddStroke(avatarImg, theme:Get("WindowBorder"), 1, 0.72)
	theme:Bind(avatarStroke, "Color", "WindowBorder")

	local playersSvc = utils.Services.Players
	local lp = playersSvc and playersSvc.LocalPlayer
	if lp then
		avatarImg.Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(lp.UserId) .. "&w=150&h=150"
		task.spawn(function()
			local ok, thumb = pcall(function()
				return playersSvc:GetUserThumbnailAsync(lp.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
			end)
			if ok and type(thumb) == "string" and thumb ~= "" and avatarImg.Parent then
				avatarImg.Image = thumb
			end
		end)
	else
		bindIcon(ctx, avatarImg, "user")
	end

	local userLbl = utils.Create("TextLabel", {
		Position = UDim2.fromOffset(44, 3),
		Size = UDim2.fromOffset(82, 16),
		BackgroundTransparency = 1,
		Font = theme.BoldFont,
		TextSize = 12,
		Text = username,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 8,
		Parent = profileCard,
	})
	theme:Bind(userLbl, "TextColor3", "TextPrimary")

	local userSubLbl = utils.Create("TextLabel", {
		Position = UDim2.fromOffset(44, 19),
		Size = UDim2.fromOffset(82, 13),
		BackgroundTransparency = 1,
		Font = theme.Font,
		TextSize = 10,
		Text = userSub,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 8,
		Parent = profileCard,
	})
	theme:Bind(userSubLbl, "TextColor3", "TextMuted")

	local userChevron = utils.Create("ImageLabel", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(12, 12),
		BackgroundTransparency = 1,
		ZIndex = 8,
		Parent = profileCard,
	})
	bindIcon(ctx, userChevron, "chevron-right")
	theme:Bind(userChevron, "ImageColor3", "TextMuted")

	local rightPane = utils.Create("Frame", {
		Name = "RightPane",
		Position = UDim2.fromOffset(sidebarWidth, 0),
		Size = UDim2.fromOffset(contentWidth, fullHeight),
		BackgroundTransparency = 0.08,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Active = true,
		ZIndex = 2,
		Parent = body,
	})
	utils.AddCorner(rightPane, 16)
	theme:Bind(rightPane, "BackgroundColor3", "ContentBg")
	local rightStroke = utils.AddStroke(rightPane, theme:Get("WindowBorder"), 1, 0.76)
	theme:Bind(rightStroke, "Color", "WindowBorder")

	local topBar = utils.Create("TextButton", {
		Name = "TopBar",
		Size = UDim2.new(1, 0, 0, topBarHeight),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		Active = true,
		ZIndex = 5,
		Parent = rightPane,
	})

	local presetValues = type(opts.PresetValues) == "table" and opts.PresetValues or { "Rage", "Legit", "Semi-Rage" }
	local scopeValues = type(opts.ScopeValues) == "table" and opts.ScopeValues or { "Global", "Weapon", "Custom" }

	local presetSelector = createTopSelector(
		ctx,
		topBar,
		maid,
		11,
		133,
		"save",
		presetValues,
		opts.PresetDefault or presetValues[1],
		opts.OnPresetChanged
	)
	local scopeSelector = createTopSelector(
		ctx,
		topBar,
		maid,
		160,
		84,
		nil,
		scopeValues,
		opts.ScopeDefault or scopeValues[1],
		opts.OnScopeChanged
	)

	local themeBtn = utils.Create("TextButton", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -48, 0, 13),
		Size = UDim2.fromOffset(29, 29),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 7,
		Parent = topBar,
	})
	utils.AddCorner(themeBtn, 6)
	local themeIcon = utils.Create("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(14, 14),
		BackgroundTransparency = 1,
		ZIndex = 8,
		Parent = themeBtn,
	})
	bindIcon(ctx, themeIcon, theme.Mode == "Light" and "moon" or "sun")
	theme:Bind(themeIcon, "ImageColor3", "TextMuted")

	local searchToggleBtn = utils.Create("TextButton", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -13, 0, 13),
		Size = UDim2.fromOffset(29, 29),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 7,
		Parent = topBar,
	})
	utils.AddCorner(searchToggleBtn, 6)
	local searchBtnIcon = utils.Create("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(14, 14),
		BackgroundTransparency = 1,
		ZIndex = 8,
		Parent = searchToggleBtn,
	})
	bindIcon(ctx, searchBtnIcon, "search")
	theme:Bind(searchBtnIcon, "ImageColor3", "TextMuted")

	local searchBoxFrame = utils.Create("Frame", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -48, 0, 13),
		Size = UDim2.fromOffset(0, 29),
		BackgroundTransparency = 0.53,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Visible = false,
		ZIndex = 9,
		Parent = topBar,
	})
	utils.AddCorner(searchBoxFrame, 6)
	local searchStroke = utils.AddStroke(searchBoxFrame, theme:Get("ControlBorder"), 1, 0.76)
	theme:Bind(searchStroke, "Color", "ControlBorder")
	theme:Bind(searchBoxFrame, "BackgroundColor3", "ControlBg")

	local searchInput = utils.Create("TextBox", {
		Position = UDim2.fromOffset(10, 0),
		Size = UDim2.new(1, -18, 1, 0),
		BackgroundTransparency = 1,
		Font = theme.Font,
		TextSize = 12,
		Text = "",
		PlaceholderText = "Search...",
		ClearTextOnFocus = false,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 10,
		Parent = searchBoxFrame,
	})
	theme:Bind(searchInput, "TextColor3", "TextPrimary")
	theme:Bind(searchInput, "PlaceholderColor3", "TextMuted")

	local contentContainer = utils.Create("Frame", {
		Name = "ContentContainer",
		Position = UDim2.fromOffset(0, topBarHeight),
		Size = UDim2.new(1, 0, 1, -topBarHeight),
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

	utils.BindDrag(brandDrag, outerFrame, maid)
	utils.BindDrag(topBar, outerFrame, maid)

	local self = setmetatable({
		Ctx = ctx,
		ScreenGui = screenGui,
		MainFrame = outerFrame,
		Body = body,
		WindowStroke = windowStroke,
		InputSink = inputSink,
		Sidebar = sidebar,
		SidebarScroll = sidebarScroll,
		TitleLabel = titleLabel,
		SubtitleLabel = subtitleLabel,
		UserLabel = userLbl,
		UserSubLabel = userSubLbl,
		SearchInput = searchInput,
		ContentContainer = contentContainer,
		PopupLayer = popupLayer,
		PresetSelector = presetSelector,
		ScopeSelector = scopeSelector,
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
		_searchOpen = false,
	}, Window)

	local function wireTopDropdown(selObj)
		local pop = utils.Create("Frame", {
			Size = UDim2.fromOffset(selObj.Button.AbsoluteSize.X, 10),
			BorderSizePixel = 0,
			Visible = false,
			ClipsDescendants = true,
			ZIndex = 215,
			Parent = popupLayer,
		})
		utils.AddCorner(pop, 7)
		local pStroke = utils.AddStroke(pop, theme:Get("ControlBorder"), 1, 0.5)
		theme:Bind(pStroke, "Color", "ControlBorder")
		theme:Bind(pop, "BackgroundColor3", "PopupBg")

		local list = utils.Create("Frame", {
			Position = UDim2.fromOffset(4, 4),
			Size = UDim2.new(1, -8, 1, -8),
			BackgroundTransparency = 1,
			ZIndex = 216,
			Parent = pop,
		})
		utils.Create("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 2),
			Parent = list,
		})

		local itemLabels = {}
		local function rebuildTopItems()
			for _, ch in ipairs(list:GetChildren()) do
				if ch:IsA("TextButton") then
					ch:Destroy()
				end
			end
			table.clear(itemLabels)
			for idx, v in ipairs(selObj.Values) do
				local str = tostring(v)
				local b = utils.Create("TextButton", {
					Size = UDim2.new(1, 0, 0, 24),
					BackgroundTransparency = 1,
					AutoButtonColor = false,
					Text = "",
					LayoutOrder = idx,
					ZIndex = 217,
					Parent = list,
				})
				utils.AddCorner(b, 5)
				local lbl = utils.Create("TextLabel", {
					Position = UDim2.fromOffset(8, 0),
					Size = UDim2.new(1, -16, 1, 0),
					BackgroundTransparency = 1,
					Font = theme.Font,
					TextSize = 12,
					Text = str,
					TextColor3 = (str == tostring(selObj.Value)) and theme:Get("Accent") or theme:Get("TextRow"),
					TextXAlignment = Enum.TextXAlignment.Left,
					ZIndex = 218,
					Parent = b,
				})
				itemLabels[str] = lbl

				maid:Connect(b.MouseEnter, function()
					b.BackgroundColor3 = theme:Get("ControlHover")
					utils.Tween(b, TweenInfo.new(0.1, Enum.EasingStyle.Quad), { BackgroundTransparency = 0.25 })
				end)
				maid:Connect(b.MouseLeave, function()
					utils.Tween(b, TweenInfo.new(0.1, Enum.EasingStyle.Quad), { BackgroundTransparency = 1 })
				end)
				maid:Connect(b.MouseButton1Click, function()
					selObj.Value = v
					selObj.Label.Text = str
					for k, l in pairs(itemLabels) do
						l.TextColor3 = (k == str) and theme:Get("Accent") or theme:Get("TextRow")
					end
					selObj.Open = false
					pop.Visible = false
					input:SyncBackdrop()
					utils.Tween(selObj.Arrow, TweenInfo.new(0.14, Enum.EasingStyle.Quad), { Rotation = 0 })
					utils.SafeCall(selObj.OnSelected, v)
				end)
			end
		end

		rebuildTopItems()
		theme:OnChanged(function()
			for k, l in pairs(itemLabels) do
				l.TextColor3 = (k == tostring(selObj.Value)) and theme:Get("Accent") or theme:Get("TextRow")
			end
		end)

		local function closeTopPop()
			if not selObj.Open then
				return
			end
			selObj.Open = false
			pop.Visible = false
			input:SyncBackdrop()
			utils.Tween(selObj.Arrow, TweenInfo.new(0.14, Enum.EasingStyle.Quad), { Rotation = 0 })
		end

		input:RegisterPopup({
			IsOpen = function()
				return selObj.Open
			end,
			Close = closeTopPop,
		})

		maid:Connect(selObj.Button.MouseButton1Click, function()
			if selObj.Open then
				closeTopPop()
				return
			end
			input:CloseAllPopups()
			selObj.Open = true
			local abs = selObj.Button.AbsolutePosition
			local sz = selObj.Button.AbsoluteSize
			local h = math.max(#selObj.Values, 1) * 26 + 6
			pop.Position = UDim2.fromOffset(abs.X, abs.Y + sz.Y + 1)
			pop.Size = UDim2.fromOffset(math.max(sz.X, 110), h)
			pop.Visible = true
			input:SyncBackdrop()
			utils.Tween(pop, TweenInfo.new(0.15, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
				Position = UDim2.fromOffset(abs.X, abs.Y + sz.Y + 4),
			})
			utils.Tween(selObj.Arrow, TweenInfo.new(0.15, Enum.EasingStyle.Quad), { Rotation = 180 })
		end)
	end

	wireTopDropdown(presetSelector)
	wireTopDropdown(scopeSelector)

	maid:Connect(themeBtn.MouseEnter, function()
		utils.Tween(themeIcon, TweenInfo.new(0.12, Enum.EasingStyle.Quad), { ImageColor3 = theme:Get("TextPrimary") })
	end)
	maid:Connect(themeBtn.MouseLeave, function()
		utils.Tween(themeIcon, TweenInfo.new(0.12, Enum.EasingStyle.Quad), { ImageColor3 = theme:Get("TextMuted") })
	end)
	maid:Connect(themeBtn.MouseButton1Click, function()
		local nextMode = theme.Mode == "Dark" and "Light" or "Dark"
		theme:SetMode(nextMode)
		bindIcon(ctx, themeIcon, nextMode == "Light" and "moon" or "sun")
	end)

	maid:Connect(searchToggleBtn.MouseEnter, function()
		utils.Tween(searchBtnIcon, TweenInfo.new(0.12, Enum.EasingStyle.Quad), { ImageColor3 = theme:Get("TextPrimary") })
	end)
	maid:Connect(searchToggleBtn.MouseLeave, function()
		if not self._searchOpen then
			utils.Tween(searchBtnIcon, TweenInfo.new(0.12, Enum.EasingStyle.Quad), { ImageColor3 = theme:Get("TextMuted") })
		end
	end)
	maid:Connect(searchToggleBtn.MouseButton1Click, function()
		self._searchOpen = not self._searchOpen
		if self._searchOpen then
			searchBoxFrame.Visible = true
			utils.Tween(searchBoxFrame, TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
				Size = UDim2.fromOffset(170, 29),
			})
			utils.Tween(searchBtnIcon, TweenInfo.new(0.14, Enum.EasingStyle.Quad), { ImageColor3 = theme:Get("Accent") })
			searchInput:CaptureFocus()
		else
			searchInput.Text = ""
			local tw = utils.Tween(searchBoxFrame, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				Size = UDim2.fromOffset(0, 29),
			})
			utils.Tween(searchBtnIcon, TweenInfo.new(0.14, Enum.EasingStyle.Quad), { ImageColor3 = theme:Get("TextMuted") })
			if tw then
				tw.Completed:Connect(function()
					if not self._searchOpen then
						searchBoxFrame.Visible = false
					end
				end)
			else
				searchBoxFrame.Visible = false
			end
		end
	end)

	maid:Connect(searchInput:GetPropertyChangedSignal("Text"), function()
		self:_applySearchFilter(searchInput.Text)
	end)

	if initialVisible then
		outerFrame.Visible = true
		utils.Tween(outerFrame, TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
			Size = size,
		})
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

function Window:_applySearchFilter(query)
	local q = string.lower((tostring(query or "")):gsub("^%s+", ""):gsub("%s+$", ""))
	if self.ActiveTab and self.ActiveTab._applySearch then
		self.ActiveTab:_applySearch(q)
	end
end

function Window:AddCategory(title)
	self._categoryCount += 1
	return self.Ctx.Components.Tab.NewCategory(self, title, self._categoryCount)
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
	self.TitleLabel.Text = tostring(newTitle or "Nocturne")
end

function Window:SetSubtitle(newSub)
	self.SubtitleLabel.Text = tostring(newSub or "")
end

function Window:SetProfile(username, subText)
	if username ~= nil then
		self.UserLabel.Text = tostring(username)
	end
	if subText ~= nil then
		self.UserSubLabel.Text = tostring(subText)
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
		utils.Tween(self.MainFrame, TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
			Size = self.FullSize,
		})
		if self.AutoUnlockMouse then
			self.Ctx.Input:SetMouseUnlocked(true)
		end
	else
		self.Ctx.Input:SetMouseUnlocked(false)
		local tw = utils.Tween(self.MainFrame, TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.In), {
			Size = UDim2.fromOffset(self.FullSize.X.Offset, 0),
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
