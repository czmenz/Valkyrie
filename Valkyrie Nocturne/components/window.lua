local Window = {}
Window.__index = Window

local function bindIcon(ctx, img, name)
	if ctx.Icons and ctx.Icons.Bind then
		ctx.Icons.Bind(img, name)
	elseif ctx.Icons and ctx.Icons.Get then
		img.Image = ctx.Icons.Get(name)
	end
end

local function createTopPill(ctx, parent, xPos, width, iconName, initialLabel)
	local utils = ctx.Utils
	local theme = ctx.Theme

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
	local stroke = utils.AddStroke(pillBtn, theme:Get("ControlBorder"), 1, 0.72)
	theme:Bind(stroke, "Color", "ControlBorder")
	theme:Bind(pillBtn, "BackgroundColor3", "ControlBg")

	local iconBtn = nil
	local leftOffset = 10
	if iconName then
		iconBtn = utils.Create("TextButton", {
			Position = UDim2.fromOffset(0, 0),
			Size = UDim2.fromOffset(28, 29),
			BackgroundTransparency = 1,
			Text = "",
			AutoButtonColor = false,
			ZIndex = 8,
			Parent = pillBtn,
		})
		local ico = utils.Create("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(13, 13),
			BackgroundTransparency = 1,
			ZIndex = 9,
			Parent = iconBtn,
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
		TextSize = 13,
		Text = tostring(initialLabel),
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
		IconButton = iconBtn,
		Stroke = stroke,
		Label = label,
		Arrow = arrow,
		Open = false,
	}
end

function Window.New(ctx, opts)
	opts = opts or {}
	local utils = ctx.Utils
	local theme = ctx.Theme
	local input = ctx.Input
	local config = ctx.Config
	local maid = ctx.Maid

	local fullWidth = 800
	local fullHeight = 613
	local sidebarWidth = 170
	local topBarHeight = 56
	local size = opts.Size or UDim2.fromOffset(fullWidth, fullHeight)
	fullWidth = size.X.Offset
	fullHeight = size.Y.Offset
	local contentWidth = fullWidth - sidebarWidth

	local title = tostring(opts.Title or "Nocturne")
	local subtitle = tostring(opts.Subtitle or "Valkyrie Nocturne")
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

	local startPos = opts.Position or UDim2.new(0.5, -math.floor(fullWidth / 2), 0.5, -math.floor(fullHeight / 2) + 18)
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
	local windowStroke = utils.AddStroke(outerFrame, theme:Get("WindowBorder"), 1, 0.72)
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

	local initBadge = theme:GetBadge()
	local brandBadge = utils.Create("Frame", {
		Position = UDim2.fromOffset(15, 10),
		Size = UDim2.fromOffset(35, 35),
		BackgroundColor3 = initBadge.BgColor,
		Visible = initBadge.Visible,
		BorderSizePixel = 0,
		ZIndex = 7,
		Parent = brandDrag,
	})
	utils.AddCorner(brandBadge, 8)

	local badgeShadow = utils.Create("TextLabel", {
		Position = UDim2.fromOffset(-1, 1),
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Font = theme.BoldFont,
		TextSize = 15,
		Text = initBadge.Text,
		TextColor3 = initBadge.AccentColor,
		ZIndex = 8,
		Parent = brandBadge,
	})

	local badgeFront = utils.Create("TextLabel", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Font = theme.BoldFont,
		TextSize = 15,
		Text = initBadge.Text,
		TextColor3 = initBadge.TextColor,
		ZIndex = 9,
		Parent = brandBadge,
	})

	local titleLabel = utils.Create("TextLabel", {
		Position = UDim2.fromOffset(initBadge.Visible and 59 or 15, 10),
		Size = UDim2.fromOffset(initBadge.Visible and 102 or 146, 18),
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
		Position = UDim2.fromOffset(initBadge.Visible and 59 or 15, 28),
		Size = UDim2.fromOffset(initBadge.Visible and 102 or 146, 13),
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

	local headerSep = utils.Create("Frame", {
		Name = "SidebarTopSep",
		Position = UDim2.fromOffset(10, 56),
		Size = UDim2.fromOffset(sidebarWidth - 20, 1),
		BackgroundTransparency = 0.53,
		BorderSizePixel = 0,
		ZIndex = 6,
		Parent = sidebar,
	})
	theme:Bind(headerSep, "BackgroundColor3", "Divider")

	local sidebarScroll = utils.Create("ScrollingFrame", {
		Name = "SidebarScroll",
		Position = UDim2.fromOffset(0, 64),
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

	local footerSep = utils.Create("Frame", {
		Name = "SidebarFooterSep",
		Position = UDim2.new(0, 10, 1, -56),
		Size = UDim2.fromOffset(sidebarWidth - 20, 1),
		BackgroundTransparency = 0.53,
		BorderSizePixel = 0,
		ZIndex = 6,
		Parent = sidebar,
	})
	theme:Bind(footerSep, "BackgroundColor3", "Divider")

	local profileCard = utils.Create("TextButton", {
		Name = "UserProfile",
		Position = UDim2.new(0, 10, 1, -50),
		Size = UDim2.fromOffset(150, 45),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 7,
		Parent = sidebar,
	})
	utils.AddCorner(profileCard, 6)
	theme:Bind(profileCard, "BackgroundColor3", "SidebarActive")

	local avatarImg = utils.Create("ImageLabel", {
		Position = UDim2.fromOffset(5, 5),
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
		Position = UDim2.fromOffset(47, 5),
		Size = UDim2.fromOffset(82, 16),
		BackgroundTransparency = 1,
		Font = theme.BoldFont,
		TextSize = 13,
		Text = username,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 8,
		Parent = profileCard,
	})
	theme:Bind(userLbl, "TextColor3", "TextPrimary")

	local userSubLbl = utils.Create("TextLabel", {
		Position = UDim2.fromOffset(47, 21),
		Size = UDim2.fromOffset(82, 13),
		BackgroundTransparency = 1,
		Font = theme.Font,
		TextSize = 11,
		Text = userSub,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 8,
		Parent = profileCard,
	})
	theme:Bind(userSubLbl, "TextColor3", "TextMuted")

	local userChevron = utils.Create("ImageLabel", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -5, 0.5, 0),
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
		BackgroundTransparency = 0.25,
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

	local topDivider = utils.Create("Frame", {
		Position = UDim2.fromOffset(11, topBarHeight - 1),
		Size = UDim2.new(1, -22, 0, 1),
		BackgroundTransparency = 0.53,
		BorderSizePixel = 0,
		ZIndex = 6,
		Parent = rightPane,
	})
	theme:Bind(topDivider, "BackgroundColor3", "Divider")

	local activeCfgName = "default"
	local cfgComboFrame = utils.Create("Frame", {
		Position = UDim2.fromOffset(11, 13),
		Size = UDim2.fromOffset(168, 29),
		BackgroundTransparency = 0.53,
		BorderSizePixel = 0,
		ZIndex = 7,
		Parent = topBar,
	})
	utils.AddCorner(cfgComboFrame, 6)
	theme:Bind(cfgComboFrame, "BackgroundColor3", "ControlBg")
	local cfgComboStroke = utils.AddStroke(cfgComboFrame, theme:Get("ControlBorder"), 1, 0.72)
	theme:Bind(cfgComboStroke, "Color", "ControlBorder")

	local saveBtn = utils.Create("TextButton", {
		Size = UDim2.fromOffset(35, 29),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 8,
		Parent = cfgComboFrame,
	})
	local saveIco = utils.Create("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(13, 13),
		BackgroundTransparency = 1,
		ZIndex = 9,
		Parent = saveBtn,
	})
	bindIcon(ctx, saveIco, "save")
	theme:Bind(saveIco, "ImageColor3", "TextRow")

	local saveDivider = utils.Create("Frame", {
		Position = UDim2.fromOffset(35, 0),
		Size = UDim2.fromOffset(1, 29),
		BackgroundTransparency = 0.72,
		BorderSizePixel = 0,
		ZIndex = 8,
		Parent = cfgComboFrame,
	})
	theme:Bind(saveDivider, "BackgroundColor3", "ControlBorder")

	local cfgSelectBtn = utils.Create("TextButton", {
		Position = UDim2.fromOffset(36, 0),
		Size = UDim2.new(1, -36, 1, 0),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 8,
		Parent = cfgComboFrame,
	})
	local cfgSelectLabel = utils.Create("TextLabel", {
		Position = UDim2.fromOffset(10, 0),
		Size = UDim2.new(1, -30, 1, 0),
		BackgroundTransparency = 1,
		Font = theme.Font,
		TextSize = 13,
		Text = activeCfgName,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 9,
		Parent = cfgSelectBtn,
	})
	theme:Bind(cfgSelectLabel, "TextColor3", "TextRow")

	local cfgArrow = utils.Create("ImageLabel", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -9, 0.5, 0),
		Size = UDim2.fromOffset(11, 11),
		BackgroundTransparency = 1,
		ZIndex = 9,
		Parent = cfgSelectBtn,
	})
	bindIcon(ctx, cfgArrow, "chevron-down")
	theme:Bind(cfgArrow, "ImageColor3", "TextRow")

	local configPill = {
		Button = cfgSelectBtn,
		AnchorFrame = cfgComboFrame,
		IconButton = saveBtn,
		SaveIcon = saveIco,
		Stroke = cfgComboStroke,
		Label = cfgSelectLabel,
		Arrow = cfgArrow,
		Open = false,
	}

	local scopePill = createTopPill(ctx, topBar, 190, 86, nil, "Global")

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
	theme:Bind(themeIcon, "ImageColor3", "TextSecondary")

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
	theme:Bind(searchBtnIcon, "ImageColor3", "TextSecondary")

	local searchBoxFrame = utils.Create("Frame", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -48, 0, 13),
		Size = UDim2.fromOffset(0, 29),
		BackgroundTransparency = 0.06,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Visible = false,
		ZIndex = 9,
		Parent = topBar,
	})
	utils.AddCorner(searchBoxFrame, 6)
	local searchStroke = utils.AddStroke(searchBoxFrame, theme:Get("ControlBorder"), 1, 0.72)
	theme:Bind(searchStroke, "Color", "ControlBorder")
	theme:Bind(searchBoxFrame, "BackgroundColor3", "ControlBg")

	local searchInput = utils.Create("TextBox", {
		Position = UDim2.fromOffset(10, 0),
		Size = UDim2.new(1, -18, 1, 0),
		BackgroundTransparency = 1,
		Font = theme.Font,
		TextSize = 13,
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

	local windowScaleObj = utils.Create("UIScale", {
		Scale = theme:GetScale(),
		Parent = outerFrame,
	})
	theme:OnScaleChanged(function(s)
		windowScaleObj.Scale = s
	end)

	local function buildTopMenu(pillObj, getValues, getSelected, onPick, customCfgMode)
		local pop = utils.Create("Frame", {
			Size = UDim2.fromOffset(pillObj.Button.AbsoluteSize.X, 10),
			BackgroundTransparency = 0.06,
			BorderSizePixel = 0,
			Visible = false,
			ClipsDescendants = true,
			ZIndex = 215,
			Parent = popupLayer,
		})
		utils.AddCorner(pop, 10)
		local pStroke = utils.AddStroke(pop, theme:Get("ControlBorder"), 1, 0.55)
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

		local function closePop()
			if not pillObj.Open then
				return
			end
			pillObj.Open = false
			pop.Visible = false
			input:SyncBackdrop()
			utils.Tween(pillObj.Arrow, TweenInfo.new(0.14, Enum.EasingStyle.Quad), { Rotation = 0 })
		end

		local function rebuild()
			for _, ch in ipairs(list:GetChildren()) do
				if ch:IsA("TextButton") or ch:IsA("Frame") then
					ch:Destroy()
				end
			end
			local vals = getValues()
			local current = tostring(getSelected())
			local rowCount = 0

			if customCfgMode then
				rowCount += 1
				local createRow = utils.Create("Frame", {
					Size = UDim2.new(1, 0, 0, 26),
					BackgroundTransparency = 1,
					LayoutOrder = 0,
					ZIndex = 217,
					Parent = list,
				})
				local newBox = utils.Create("TextBox", {
					Position = UDim2.fromOffset(2, 1),
					Size = UDim2.new(1, -30, 0, 24),
					BackgroundTransparency = 0.5,
					BorderSizePixel = 0,
					Font = theme.Font,
					TextSize = 12,
					Text = "",
					PlaceholderText = "New config...",
					ClearTextOnFocus = false,
					TextXAlignment = Enum.TextXAlignment.Left,
					ZIndex = 218,
					Parent = createRow,
				})
				utils.AddCorner(newBox, 5)
				utils.AddPadding(newBox, 0, 6, 0, 6)
				theme:Bind(newBox, "BackgroundColor3", "ControlBg")
				theme:Bind(newBox, "TextColor3", "TextPrimary")
				theme:Bind(newBox, "PlaceholderColor3", "TextMuted")

				local addBtn = utils.Create("TextButton", {
					AnchorPoint = Vector2.new(1, 0),
					Position = UDim2.new(1, -1, 0, 1),
					Size = UDim2.fromOffset(24, 24),
					BackgroundTransparency = 0.35,
					BorderSizePixel = 0,
					AutoButtonColor = false,
					Font = theme.BoldFont,
					TextSize = 14,
					Text = "+",
					ZIndex = 218,
					Parent = createRow,
				})
				utils.AddCorner(addBtn, 5)
				theme:Bind(addBtn, "BackgroundColor3", "Accent")
				theme:Bind(addBtn, "TextColor3", "SwitchKnobOn")

				local function createCfg()
					local nextName = config:SanitizeName(newBox.Text)
					if newBox.Text:gsub("%s+", "") == "" then
						return
					end
					local ok, savedName = config:Save(nextName)
					if ok then
						activeCfgName = savedName
						pillObj.Label.Text = savedName
						closePop()
						if ctx.Notifications then
							ctx.Notifications:Notify({
								Title = "Nocturne",
								Content = "Created config '" .. tostring(savedName) .. "'",
								Type = "Success",
								Duration = 2.5,
							})
						end
					end
				end
				maid:Connect(addBtn.MouseButton1Click, createCfg)
				maid:Connect(newBox.FocusLost, function(enterPressed)
					if enterPressed then
						createCfg()
					end
				end)
			end

			local autoName = customCfgMode and config:GetAutoload() or nil
			for idx, v in ipairs(vals) do
				rowCount += 1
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
					Size = UDim2.new(1, customCfgMode and -54 or -16, 1, 0),
					BackgroundTransparency = 1,
					Font = theme.Font,
					TextSize = 13,
					Text = str,
					TextTruncate = Enum.TextTruncate.AtEnd,
					TextColor3 = (str == current) and theme:Get("Accent") or theme:Get("TextRow"),
					TextXAlignment = Enum.TextXAlignment.Left,
					ZIndex = 218,
					Parent = b,
				})
				if customCfgMode then
					local starBtn = utils.Create("TextButton", {
						AnchorPoint = Vector2.new(1, 0.5),
						Position = UDim2.new(1, -26, 0.5, 0),
						Size = UDim2.fromOffset(20, 20),
						BackgroundTransparency = 1,
						AutoButtonColor = false,
						Text = "",
						ZIndex = 219,
						Parent = b,
					})
					local starIco = utils.Create("ImageLabel", {
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.fromScale(0.5, 0.5),
						Size = UDim2.fromOffset(11, 11),
						BackgroundTransparency = 1,
						ImageColor3 = (autoName == str) and theme:Get("Warning") or theme:Get("TextMuted"),
						ZIndex = 220,
						Parent = starBtn,
					})
					bindIcon(ctx, starIco, "star")
					maid:Connect(starBtn.MouseButton1Click, function()
						local nextAuto = (autoName == str) and "" or str
						config:SetAutoload(nextAuto)
						autoName = nextAuto ~= "" and str or nil
						starIco.ImageColor3 = autoName == str and theme:Get("Warning") or theme:Get("TextMuted")
					end)

					local delBtn = utils.Create("TextButton", {
						AnchorPoint = Vector2.new(1, 0.5),
						Position = UDim2.new(1, -4, 0.5, 0),
						Size = UDim2.fromOffset(20, 20),
						BackgroundTransparency = 1,
						AutoButtonColor = false,
						Text = "",
						ZIndex = 219,
						Parent = b,
					})
					local delIco = utils.Create("ImageLabel", {
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.fromScale(0.5, 0.5),
						Size = UDim2.fromOffset(11, 11),
						BackgroundTransparency = 1,
						ImageColor3 = theme:Get("Danger"),
						ZIndex = 220,
						Parent = delBtn,
					})
					bindIcon(ctx, delIco, "trash-2")
					maid:Connect(delBtn.MouseButton1Click, function()
						local ok = config:Delete(str)
						if ok then
							closePop()
							if ctx.Notifications then
								ctx.Notifications:Notify({
									Title = "Nocturne",
									Content = "Deleted config '" .. str .. "'",
									Type = "Warning",
									Duration = 2,
								})
							end
						end
					end)
				end
				maid:Connect(b.MouseEnter, function()
					b.BackgroundColor3 = theme:Get("ControlHover")
					utils.Tween(b, TweenInfo.new(0.1, Enum.EasingStyle.Quad), { BackgroundTransparency = 0.25 })
				end)
				maid:Connect(b.MouseLeave, function()
					utils.Tween(b, TweenInfo.new(0.1, Enum.EasingStyle.Quad), { BackgroundTransparency = 1 })
				end)
				maid:Connect(b.MouseButton1Click, function()
					pillObj.Label.Text = str
					closePop()
					onPick(str)
				end)
			end
			return rowCount
		end

		input:RegisterPopup({
			IsOpen = function()
				return pillObj.Open
			end,
			Close = closePop,
		})

		maid:Connect(pillObj.Button.MouseButton1Click, function()
			if pillObj.Open then
				closePop()
				return
			end
			input:CloseAllPopups()
			pillObj.Open = true
			local count = rebuild()
			local anchor = pillObj.AnchorFrame or pillObj.Button
			local abs = anchor.AbsolutePosition
			local sz = anchor.AbsoluteSize
			local h = math.max(count, 1) * 26 + 8
			pop.Position = UDim2.fromOffset(abs.X, abs.Y + sz.Y + 2)
			pop.Size = UDim2.fromOffset(math.max(sz.X, customCfgMode and 196 or 116), h)
			pop.Visible = true
			input:SyncBackdrop()
			utils.Tween(pop, TweenInfo.new(0.15, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
				Position = UDim2.fromOffset(abs.X, abs.Y + sz.Y + 5),
			})
			utils.Tween(pillObj.Arrow, TweenInfo.new(0.15, Enum.EasingStyle.Quad), { Rotation = 180 })
		end)
	end

	buildTopMenu(
		configPill,
		function()
			local cfgs = config:List()
			if #cfgs == 0 then
				return { "default" }
			end
			return cfgs
		end,
		function()
			return activeCfgName
		end,
		function(name)
			activeCfgName = name
			local ok, res = config:Load(name)
			if ctx.Notifications then
				ctx.Notifications:Notify({
					Title = "Nocturne",
					Content = ok and ("Loaded config '" .. tostring(res) .. "'") or tostring(res),
					Type = ok and "Success" or "Warning",
					Duration = 2.5,
				})
			end
		end,
		true
	)

	if configPill.IconButton then
		maid:Connect(configPill.IconButton.MouseButton1Click, function()
			local ok, res = config:Save(activeCfgName)
			if ok and configPill.SaveIcon then
				bindIcon(ctx, configPill.SaveIcon, "check")
				configPill.SaveIcon.ImageColor3 = theme:Get("TextPrimary")
				task.delay(1.4, function()
					if configPill.SaveIcon and configPill.SaveIcon.Parent then
						bindIcon(ctx, configPill.SaveIcon, "save")
						configPill.SaveIcon.ImageColor3 = theme:Get("TextRow")
					end
				end)
			end
			if ctx.Notifications then
				ctx.Notifications:Notify({
					Title = "Nocturne",
					Content = ok and ("Saved config '" .. tostring(res) .. "'") or tostring(res),
					Type = ok and "Success" or "Danger",
					Duration = 2.5,
				})
			end
		end)
	end

	local currentScope = "Global"
	buildTopMenu(
		scopePill,
		function()
			return { "Global", "Shared", "Local" }
		end,
		function()
			return currentScope
		end,
		function(val)
			currentScope = val
		end
	)

	maid:Connect(themeBtn.MouseEnter, function()
		utils.Tween(themeIcon, TweenInfo.new(0.12, Enum.EasingStyle.Quad), { ImageColor3 = theme:Get("TextPrimary") })
	end)
	maid:Connect(themeBtn.MouseLeave, function()
		utils.Tween(themeIcon, TweenInfo.new(0.12, Enum.EasingStyle.Quad), { ImageColor3 = theme:Get("TextSecondary") })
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
			utils.Tween(searchBtnIcon, TweenInfo.new(0.12, Enum.EasingStyle.Quad), { ImageColor3 = theme:Get("TextSecondary") })
		end
	end)
	maid:Connect(searchToggleBtn.MouseButton1Click, function()
		self._searchOpen = not self._searchOpen
		if self._searchOpen then
			themeBtn.Visible = false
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
			utils.Tween(searchBtnIcon, TweenInfo.new(0.14, Enum.EasingStyle.Quad), { ImageColor3 = theme:Get("TextSecondary") })
			if tw then
				tw.Completed:Connect(function()
					if not self._searchOpen then
						searchBoxFrame.Visible = false
						themeBtn.Visible = true
					end
				end)
			else
				searchBoxFrame.Visible = false
				themeBtn.Visible = true
			end
		end
	end)

	local userPopupH = 382
	local userPopup = utils.Create("Frame", {
		Name = "UserInfoPopup",
		Size = UDim2.fromOffset(230, userPopupH),
		BackgroundTransparency = 0.04,
		BorderSizePixel = 0,
		Visible = false,
		ClipsDescendants = true,
		ZIndex = 222,
		Parent = popupLayer,
	})
	utils.AddCorner(userPopup, 15)
	local upStroke = utils.AddStroke(userPopup, theme:Get("WindowBorder"), 1, 0.65)
	theme:Bind(upStroke, "Color", "WindowBorder")
	theme:Bind(userPopup, "BackgroundColor3", "PopupBg")

	local upAvatar = utils.Create("ImageLabel", {
		Position = UDim2.fromOffset(14, 14),
		Size = UDim2.fromOffset(40, 40),
		BorderSizePixel = 0,
		ScaleType = Enum.ScaleType.Crop,
		ZIndex = 223,
		Parent = userPopup,
	})
	utils.AddCorner(upAvatar, 999)
	theme:Bind(upAvatar, "BackgroundColor3", "BadgeBg")
	if lp then
		upAvatar.Image = avatarImg.Image
	else
		bindIcon(ctx, upAvatar, "user")
	end

	local upHeader = utils.Create("TextLabel", {
		Position = UDim2.fromOffset(64, 14),
		Size = UDim2.new(1, -76, 0, 17),
		BackgroundTransparency = 1,
		Font = theme.BoldFont,
		TextSize = 13,
		Text = username,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 223,
		Parent = userPopup,
	})
	theme:Bind(upHeader, "TextColor3", "TextPrimary")

	local upSubHeader = utils.Create("TextLabel", {
		Position = UDim2.fromOffset(64, 31),
		Size = UDim2.new(1, -130, 0, 15),
		BackgroundTransparency = 1,
		Font = theme.Font,
		TextSize = 12,
		Text = "Till: " .. userSub,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 223,
		Parent = userPopup,
	})
	theme:Bind(upSubHeader, "TextColor3", "TextRow")

	local renewBtn = utils.Create("TextButton", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -12, 0, 31),
		Size = UDim2.fromOffset(50, 16),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Font = theme.BoldFont,
		TextSize = 12,
		Text = "Renew",
		ZIndex = 224,
		Parent = userPopup,
	})
	theme:Bind(renewBtn, "TextColor3", "Accent")
	maid:Connect(renewBtn.MouseButton1Click, function()
		if ctx.Notifications then
			ctx.Notifications:Notify({
				Title = "Subscription",
				Content = "License status: " .. tostring(userSubLbl.Text),
				Type = "Info",
				Duration = 2.5,
			})
		end
	end)

	local upTopDiv = utils.Create("Frame", {
		Position = UDim2.fromOffset(14, 62),
		Size = UDim2.new(1, -28, 0, 1),
		BorderSizePixel = 0,
		ZIndex = 223,
		Parent = userPopup,
	})
	theme:Bind(upTopDiv, "BackgroundColor3", "Divider")

	local upThemeTitle = utils.Create("TextLabel", {
		Position = UDim2.fromOffset(14, 72),
		Size = UDim2.new(1, -28, 0, 14),
		BackgroundTransparency = 1,
		Font = theme.BoldFont,
		TextSize = 10,
		Text = "STYLE",
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 223,
		Parent = userPopup,
	})
	theme:Bind(upThemeTitle, "TextColor3", "TextMuted")

	local darkPill = utils.Create("TextButton", {
		Position = UDim2.fromOffset(14, 90),
		Size = UDim2.fromOffset(98, 25),
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Font = theme.Font,
		TextSize = 12,
		Text = "Dark",
		ZIndex = 224,
		Parent = userPopup,
	})
	utils.AddCorner(darkPill, 6)

	local lightPill = utils.Create("TextButton", {
		Position = UDim2.fromOffset(118, 90),
		Size = UDim2.fromOffset(98, 25),
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Font = theme.Font,
		TextSize = 12,
		Text = "Light",
		ZIndex = 224,
		Parent = userPopup,
	})
	utils.AddCorner(lightPill, 6)

	local upColorTitle = utils.Create("TextLabel", {
		Position = UDim2.fromOffset(14, 123),
		Size = UDim2.new(1, -28, 0, 14),
		BackgroundTransparency = 1,
		Font = theme.BoldFont,
		TextSize = 10,
		Text = "ACCENT COLOR",
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 223,
		Parent = userPopup,
	})
	theme:Bind(upColorTitle, "TextColor3", "TextMuted")

	local swatchRow = utils.Create("Frame", {
		Position = UDim2.fromOffset(14, 140),
		Size = UDim2.new(1, -28, 0, 22),
		BackgroundTransparency = 1,
		ZIndex = 223,
		Parent = userPopup,
	})
	utils.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 8),
		Parent = swatchRow,
	})

	local presetSwatches = {
		Color3.fromRGB(79, 125, 255),
		Color3.fromRGB(3, 168, 245),
		Color3.fromRGB(124, 92, 255),
		Color3.fromRGB(56, 211, 126),
		Color3.fromRGB(220, 42, 42),
		Color3.fromRGB(246, 180, 68),
	}
	for _, col in ipairs(presetSwatches) do
		local sw = utils.Create("TextButton", {
			Size = UDim2.fromOffset(20, 20),
			BackgroundColor3 = col,
			BorderSizePixel = 0,
			AutoButtonColor = false,
			Text = "",
			ZIndex = 224,
			Parent = swatchRow,
		})
		utils.AddCorner(sw, 6)
		utils.AddStroke(sw, Color3.new(1, 1, 1), 1, 0.72)
		maid:Connect(sw.MouseButton1Click, function()
			theme:Set("Accent", col)
		end)
	end

	local upDivBadge = utils.Create("Frame", {
		Position = UDim2.fromOffset(14, 169),
		Size = UDim2.new(1, -28, 0, 1),
		BorderSizePixel = 0,
		ZIndex = 223,
		Parent = userPopup,
	})
	theme:Bind(upDivBadge, "BackgroundColor3", "Divider")

	local badgeTitle = utils.Create("TextLabel", {
		Position = UDim2.fromOffset(14, 177),
		Size = UDim2.fromOffset(90, 14),
		BackgroundTransparency = 1,
		Font = theme.BoldFont,
		TextSize = 10,
		Text = "BADGE",
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 223,
		Parent = userPopup,
	})
	theme:Bind(badgeTitle, "TextColor3", "TextMuted")

	local badgeRow = utils.Create("Frame", {
		Position = UDim2.fromOffset(14, 195),
		Size = UDim2.new(1, -28, 0, 26),
		BackgroundTransparency = 1,
		ZIndex = 223,
		Parent = userPopup,
	})
	local badgeBox = utils.Create("TextBox", {
		Size = UDim2.fromOffset(82, 24),
		BackgroundTransparency = 0.45,
		BorderSizePixel = 0,
		Font = theme.BoldFont,
		TextSize = 12,
		Text = initBadge.Text,
		PlaceholderText = "Badge...",
		ClearTextOnFocus = false,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 224,
		Parent = badgeRow,
	})
	utils.AddCorner(badgeBox, 6)
	theme:Bind(badgeBox, "BackgroundColor3", "ControlBg")
	theme:Bind(badgeBox, "TextColor3", "TextPrimary")

	local badgeBgSwatches = {
		Color3.fromRGB(7, 17, 31),
		Color3.fromRGB(24, 24, 34),
		Color3.fromRGB(16, 42, 82),
	}
	for idx, bgCol in ipairs(badgeBgSwatches) do
		local bsw = utils.Create("TextButton", {
			Position = UDim2.fromOffset(88 + (idx - 1) * 22, 3),
			Size = UDim2.fromOffset(18, 18),
			BackgroundColor3 = bgCol,
			BorderSizePixel = 0,
			AutoButtonColor = false,
			Text = "",
			ZIndex = 224,
			Parent = badgeRow,
		})
		utils.AddCorner(bsw, 5)
		utils.AddStroke(bsw, Color3.new(1, 1, 1), 1, 0.72)
		maid:Connect(bsw.MouseButton1Click, function()
			theme:SetBadge({ BgColor = bgCol })
		end)
	end

	local badgeVisTrack = utils.Create("TextButton", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(32, 18),
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = "",
		ZIndex = 224,
		Parent = badgeRow,
	})
	utils.AddCorner(badgeVisTrack, 999)
	local badgeVisKnob = utils.Create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Size = UDim2.fromOffset(14, 14),
		BorderSizePixel = 0,
		ZIndex = 225,
		Parent = badgeVisTrack,
	})
	utils.AddCorner(badgeVisKnob, 999)

	maid:Connect(badgeBox.FocusLost, function()
		theme:SetBadge({ Text = badgeBox.Text })
	end)
	maid:Connect(badgeVisTrack.MouseButton1Click, function()
		local cur = theme:GetBadge()
		theme:SetBadge({ Visible = not cur.Visible })
	end)

	local scaleRow = utils.Create("Frame", {
		Position = UDim2.fromOffset(14, 229),
		Size = UDim2.new(1, -28, 0, 26),
		BackgroundTransparency = 1,
		ZIndex = 223,
		Parent = userPopup,
	})
	local scaleLbl = utils.Create("TextLabel", {
		Size = UDim2.new(1, -110, 1, 0),
		BackgroundTransparency = 1,
		Font = theme.Font,
		TextSize = 13,
		Text = "Menu Scale",
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 224,
		Parent = scaleRow,
	})
	theme:Bind(scaleLbl, "TextColor3", "TextRow")

	local scaleValues = { 0.75, 1, 1.25, 1.5 }
	local scalePill = utils.Create("TextButton", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(64, 22),
		BackgroundTransparency = 0.45,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Font = theme.Font,
		TextSize = 12,
		Text = tostring(math.round(theme:GetScale() * 100)) .. "%",
		ZIndex = 224,
		Parent = scaleRow,
	})
	utils.AddCorner(scalePill, 6)
	theme:Bind(scalePill, "BackgroundColor3", "ControlBg")
	theme:Bind(scalePill, "TextColor3", "TextPrimary")
	maid:Connect(scalePill.MouseButton1Click, function()
		local cur = theme:GetScale()
		local nextVal = scaleValues[1]
		for i, v in ipairs(scaleValues) do
			if math.abs(cur - v) < 0.05 then
				nextVal = scaleValues[(i % #scaleValues) + 1]
				break
			end
		end
		theme:SetScale(nextVal)
		scalePill.Text = tostring(math.round(nextVal * 100)) .. "%"
	end)

	local upDiv = utils.Create("Frame", {
		Position = UDim2.fromOffset(14, 263),
		Size = UDim2.new(1, -28, 0, 1),
		BorderSizePixel = 0,
		ZIndex = 223,
		Parent = userPopup,
	})
	theme:Bind(upDiv, "BackgroundColor3", "Divider")

	local syncRow = utils.Create("Frame", {
		Position = UDim2.fromOffset(14, 271),
		Size = UDim2.new(1, -28, 0, 28),
		BackgroundTransparency = 1,
		ZIndex = 223,
		Parent = userPopup,
	})
	local syncLbl = utils.Create("TextLabel", {
		Size = UDim2.new(1, -40, 1, 0),
		BackgroundTransparency = 1,
		Font = theme.Font,
		TextSize = 13,
		Text = "Synchronization",
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 224,
		Parent = syncRow,
	})
	theme:Bind(syncLbl, "TextColor3", "TextRow")

	local syncEnabled = false
	local syncTrack = utils.Create("TextButton", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(32, 18),
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = "",
		ZIndex = 224,
		Parent = syncRow,
	})
	utils.AddCorner(syncTrack, 999)
	theme:Bind(syncTrack, "BackgroundColor3", "SwitchOff")
	local syncKnob = utils.Create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 2, 0.5, 0),
		Size = UDim2.fromOffset(14, 14),
		BorderSizePixel = 0,
		ZIndex = 225,
		Parent = syncTrack,
	})
	utils.AddCorner(syncKnob, 999)
	theme:Bind(syncKnob, "BackgroundColor3", "SwitchKnobOff")

	maid:Connect(syncTrack.MouseButton1Click, function()
		syncEnabled = not syncEnabled
		local info = TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		utils.Tween(syncTrack, info, { BackgroundColor3 = syncEnabled and theme:Get("Accent") or theme:Get("SwitchOff") })
		utils.Tween(syncKnob, info, {
			Position = syncEnabled and UDim2.new(0, 16, 0.5, 0) or UDim2.new(0, 2, 0.5, 0),
			BackgroundColor3 = syncEnabled and theme:Get("SwitchKnobOn") or theme:Get("SwitchKnobOff"),
		})
	end)

	local aboutModal = utils.Create("TextButton", {
		Name = "AboutOverlay",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 0.14,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = "",
		Visible = false,
		ZIndex = 240,
		Parent = outerFrame,
	})
	utils.AddCorner(aboutModal, 16)
	theme:Bind(aboutModal, "BackgroundColor3", "ContentBg")

	local aboutLogoBox = utils.Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 118),
		Size = UDim2.fromOffset(58, 58),
		BackgroundColor3 = initBadge.BgColor,
		Visible = initBadge.Visible,
		BorderSizePixel = 0,
		ZIndex = 241,
		Parent = aboutModal,
	})
	utils.AddCorner(aboutLogoBox, 14)
	local aboutLogoShadow = utils.Create("TextLabel", {
		Position = UDim2.fromOffset(-1, 1),
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Font = theme.BoldFont,
		TextSize = 24,
		Text = initBadge.Text,
		TextColor3 = initBadge.AccentColor,
		ZIndex = 242,
		Parent = aboutLogoBox,
	})
	local aboutLogoText = utils.Create("TextLabel", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Font = theme.BoldFont,
		TextSize = 24,
		Text = initBadge.Text,
		TextColor3 = initBadge.TextColor,
		ZIndex = 243,
		Parent = aboutLogoBox,
	})

	local aboutBadgePill = utils.Create("TextLabel", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 186),
		Size = UDim2.fromOffset(152, 22),
		BackgroundTransparency = 0.45,
		BorderSizePixel = 0,
		Font = theme.Font,
		TextSize = 12,
		Text = initBadge.AboutText,
		ZIndex = 241,
		Parent = aboutModal,
	})
	utils.AddCorner(aboutBadgePill, 6)
	theme:Bind(aboutBadgePill, "BackgroundColor3", "ControlBg")
	theme:Bind(aboutBadgePill, "TextColor3", "TextRow")

	local function syncWindowBadges(bState)
		brandBadge.Visible = bState.Visible
		brandBadge.BackgroundColor3 = bState.BgColor
		badgeShadow.Text = bState.Text
		badgeShadow.TextColor3 = bState.AccentColor
		badgeFront.Text = bState.Text
		badgeFront.TextColor3 = bState.TextColor
		titleLabel.Position = UDim2.fromOffset(bState.Visible and 59 or 15, 10)
		titleLabel.Size = UDim2.fromOffset(bState.Visible and 102 or 146, 18)
		subtitleLabel.Position = UDim2.fromOffset(bState.Visible and 59 or 15, 28)
		subtitleLabel.Size = UDim2.fromOffset(bState.Visible and 102 or 146, 13)

		aboutLogoBox.Visible = bState.Visible
		aboutLogoBox.BackgroundColor3 = bState.BgColor
		aboutLogoShadow.Text = bState.Text
		aboutLogoShadow.TextColor3 = bState.AccentColor
		aboutLogoText.Text = bState.Text
		aboutLogoText.TextColor3 = bState.TextColor
		aboutBadgePill.Text = bState.AboutText

		badgeBox.Text = bState.Text
		badgeVisTrack.BackgroundColor3 = bState.Visible and theme:Get("Accent") or theme:Get("SwitchOff")
		badgeVisKnob.BackgroundColor3 = bState.Visible and theme:Get("SwitchKnobOn") or theme:Get("SwitchKnobOff")
		badgeVisKnob.Position = bState.Visible and UDim2.new(0, 16, 0.5, 0) or UDim2.new(0, 2, 0.5, 0)
	end
	syncWindowBadges(initBadge)
	theme:OnBadgeChanged(syncWindowBadges)

	local aboutPanel = utils.Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 224),
		Size = UDim2.fromOffset(300, 148),
		BackgroundTransparency = 0.25,
		BorderSizePixel = 0,
		ZIndex = 241,
		Parent = aboutModal,
	})
	utils.AddCorner(aboutPanel, 15)
	theme:Bind(aboutPanel, "BackgroundColor3", "GroupBg")
	local aboutPanelStroke = utils.AddStroke(aboutPanel, theme:Get("WindowBorder"), 1, 0.72)
	theme:Bind(aboutPanelStroke, "Color", "WindowBorder")

	local function addAboutRow(yPos, k, v, hasLine)
		local kl = utils.Create("TextLabel", {
			Position = UDim2.fromOffset(14, yPos),
			Size = UDim2.fromOffset(120, 20),
			BackgroundTransparency = 1,
			Font = theme.Font,
			TextSize = 13,
			Text = k,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 242,
			Parent = aboutPanel,
		})
		theme:Bind(kl, "TextColor3", "TextMuted")
		local vl = utils.Create("TextLabel", {
			Position = UDim2.fromOffset(134, yPos),
			Size = UDim2.fromOffset(152, 20),
			BackgroundTransparency = 1,
			Font = theme.Font,
			TextSize = 13,
			Text = v,
			TextXAlignment = Enum.TextXAlignment.Right,
			ZIndex = 242,
			Parent = aboutPanel,
		})
		theme:Bind(vl, "TextColor3", "TextPrimary")
		if hasLine then
			local sep = utils.Create("Frame", {
				Position = UDim2.fromOffset(14, yPos + 27),
				Size = UDim2.new(1, -28, 0, 1),
				BorderSizePixel = 0,
				ZIndex = 242,
				Parent = aboutPanel,
			})
			theme:Bind(sep, "BackgroundColor3", "Divider")
		end
	end
	addAboutRow(10, "Product", title, true)
	addAboutRow(45, "Version", "1.0.0", true)
	addAboutRow(80, "Toggle Key", "Insert", true)
	addAboutRow(115, "Subscription", userSub, false)

	local aboutFooter = utils.Create("TextLabel", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 390),
		Size = UDim2.fromOffset(260, 18),
		BackgroundTransparency = 1,
		Font = theme.Font,
		TextSize = 12,
		Text = "Click anywhere to close",
		ZIndex = 241,
		Parent = aboutModal,
	})
	theme:Bind(aboutFooter, "TextColor3", "TextMuted")

	maid:Connect(aboutModal.MouseButton1Click, function()
		aboutModal.Visible = false
	end)

	local aboutMiniBtn = utils.Create("TextButton", {
		Position = UDim2.fromOffset(14, 340),
		Size = UDim2.fromOffset(98, 26),
		BackgroundTransparency = 0.45,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Font = theme.Font,
		TextSize = 12,
		Text = "About",
		ZIndex = 224,
		Parent = userPopup,
	})
	utils.AddCorner(aboutMiniBtn, 6)
	theme:Bind(aboutMiniBtn, "BackgroundColor3", "ControlBg")
	theme:Bind(aboutMiniBtn, "TextColor3", "TextRow")

	local unloadMiniBtn = utils.Create("TextButton", {
		Position = UDim2.fromOffset(118, 340),
		Size = UDim2.fromOffset(98, 26),
		BackgroundTransparency = 0.45,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Font = theme.Font,
		TextSize = 12,
		Text = "Unload UI",
		ZIndex = 224,
		Parent = userPopup,
	})
	utils.AddCorner(unloadMiniBtn, 6)
	theme:Bind(unloadMiniBtn, "BackgroundColor3", "ControlBg")
	theme:Bind(unloadMiniBtn, "TextColor3", "Danger")

	local function refreshUserPopup()
		local isDark = theme.Mode == "Dark"
		darkPill.BackgroundColor3 = isDark and theme:Get("Accent") or theme:Get("ControlBg")
		darkPill.TextColor3 = isDark and theme:Get("SwitchKnobOn") or theme:Get("TextRow")
		lightPill.BackgroundColor3 = (not isDark) and theme:Get("Accent") or theme:Get("ControlBg")
		lightPill.TextColor3 = (not isDark) and theme:Get("SwitchKnobOn") or theme:Get("TextRow")
		scalePill.Text = tostring(math.round(theme:GetScale() * 100)) .. "%"
		upHeader.Text = userLbl.Text
		upSubHeader.Text = "Till: " .. userSubLbl.Text
	end
	refreshUserPopup()
	theme:OnChanged(refreshUserPopup)
	theme:OnScaleChanged(refreshUserPopup)

	maid:Connect(darkPill.MouseButton1Click, function()
		theme:SetMode("Dark")
		bindIcon(ctx, themeIcon, "sun")
	end)
	maid:Connect(lightPill.MouseButton1Click, function()
		theme:SetMode("Light")
		bindIcon(ctx, themeIcon, "moon")
	end)
	maid:Connect(unloadMiniBtn.MouseButton1Click, function()
		self:Destroy()
	end)

	local userMenuOpen = false
	local function closeUserMenu()
		if not userMenuOpen then
			return
		end
		userMenuOpen = false
		userPopup.Visible = false
		input:SyncBackdrop()
	end

	maid:Connect(aboutMiniBtn.MouseButton1Click, function()
		closeUserMenu()
		aboutModal.Visible = true
	end)

	input:RegisterPopup({
		IsOpen = function()
			return userMenuOpen
		end,
		Close = closeUserMenu,
	})

	maid:Connect(profileCard.MouseEnter, function()
		utils.Tween(profileCard, TweenInfo.new(0.14, Enum.EasingStyle.Quad), { BackgroundTransparency = 0.72 })
	end)
	maid:Connect(profileCard.MouseLeave, function()
		utils.Tween(profileCard, TweenInfo.new(0.14, Enum.EasingStyle.Quad), { BackgroundTransparency = 1 })
	end)
	maid:Connect(profileCard.MouseButton1Click, function()
		if userMenuOpen then
			closeUserMenu()
			return
		end
		input:CloseAllPopups()
		refreshUserPopup()
		syncWindowBadges(theme:GetBadge())
		userMenuOpen = true
		local sideAbs = sidebar.AbsolutePosition
		local sideSize = sidebar.AbsoluteSize
		local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
		local targetX = sideAbs.X + sideSize.X - 5
		local targetY = math.clamp(sideAbs.Y + sideSize.Y - userPopupH - 6, 44, vp.Y - userPopupH - 6)
		userPopup.Position = UDim2.fromOffset(targetX - 8, targetY)
		userPopup.Visible = true
		input:SyncBackdrop()
		utils.Tween(userPopup, TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
			Position = UDim2.fromOffset(targetX, targetY),
		})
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

function Window:SetMenuBlur(state)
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
