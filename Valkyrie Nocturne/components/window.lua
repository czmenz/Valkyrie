local Window = {}
Window.__index = Window

local function bindIcon(ctx, img, name)
	if ctx.Icons and ctx.Icons.Bind then
		ctx.Icons.Bind(img, name)
	elseif ctx.Icons and ctx.Icons.Get then
		img.Image = ctx.Icons.Get(name)
	end
end

local function formatSubscriptionText(endTs, nowTs, lifetimeText)
	if not endTs or endTs <= 0 then
		return nil
	end
	local remaining = endTs - nowTs
	if remaining >= 157680001 then
		return lifetimeText
	elseif remaining >= 86401 then
		return tostring(math.floor(remaining / 86400)) .. " days left"
	end
	return "1 day left"
end

local function formatProfileDate(endTs, fallbackDetail)
	if not endTs or endTs <= 0 then
		return (fallbackDetail and fallbackDetail ~= "") and fallbackDetail or "-"
	end
	local ok, formatted = pcall(os.date, "%B %d %Y", endTs)
	if ok and type(formatted) == "string" and formatted ~= "" then
		return formatted
	end
	return "-"
end

local function addDropShadowSibling(utils, theme, maid, targetFrame, parentLayer, radius, zIndex, scaleObj)
	local wrap = utils.Create("Frame", {
		Name = tostring(targetFrame.Name) .. "_Shadow",
		AnchorPoint = targetFrame.AnchorPoint,
		Position = targetFrame.Position,
		Size = targetFrame.Size,
		BackgroundTransparency = 1,
		Visible = targetFrame.Visible,
		ZIndex = zIndex or math.max(1, targetFrame.ZIndex - 1),
		Parent = parentLayer,
	})
	if scaleObj then
		local sc = utils.Create("UIScale", {
			Scale = scaleObj.Scale,
			Parent = wrap,
		})
		maid:Connect(scaleObj:GetPropertyChangedSignal("Scale"), function()
			sc.Scale = scaleObj.Scale
		end)
	end

	local layers = {
		{ Expand = 18, Mult = 0.14 },
		{ Expand = 10, Mult = 0.24 },
		{ Expand = 4, Mult = 0.36 },
	}
	for _, spec in ipairs(layers) do
		local half = math.floor(spec.Expand * 0.5)
		local f = utils.Create("Frame", {
			Position = UDim2.fromOffset(-half, -half),
			Size = UDim2.new(1, spec.Expand, 1, spec.Expand),
			BorderSizePixel = 0,
			ZIndex = wrap.ZIndex,
			Parent = wrap,
		})
		utils.AddCorner(f, radius + half)
		theme:Bind(f, "BackgroundColor3", "ShadowColor")
		theme:BindTransparency(f, "BackgroundTransparency", "ShadowColor", spec.Mult)
	end

	maid:Connect(targetFrame:GetPropertyChangedSignal("Position"), function()
		wrap.Position = targetFrame.Position
	end)
	maid:Connect(targetFrame:GetPropertyChangedSignal("Size"), function()
		wrap.Size = targetFrame.Size
	end)
	maid:Connect(targetFrame:GetPropertyChangedSignal("Visible"), function()
		wrap.Visible = targetFrame.Visible
	end)
	return wrap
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
	local username = tostring(opts.Username or "User")
	local userSub = tostring(opts.UserSub or "Lifetime")
	local lifetimeText = tostring(opts.LifetimeText or "Lifetime")
	local subscriptionEnd = tonumber(opts.SubscriptionEnd) or 0
	local aboutBranch = tostring(opts.Branch or "-")
	local aboutUpdated = tostring(opts.Updated or "Sep 16 2026")
	local aboutFooterText = tostring(opts.AboutFooter or "Valkyrie Nocturne")
	local toggleKey = opts.ToggleKey or Enum.KeyCode.Insert
	local autoUnlockMouse = opts.AutoUnlockMouse ~= false

	local initialFooterSub = formatSubscriptionText(subscriptionEnd, os.time(), lifetimeText) or userSub
	local initialDateSub = formatProfileDate(subscriptionEnd, userSub)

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
		BackgroundTransparency = theme:GetTransparency("SidebarBg"),
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Active = true,
		Visible = initialVisible,
		ZIndex = 2,
		Parent = screenGui,
	})
	utils.AddCorner(outerFrame, 16)
	theme:Bind(outerFrame, "BackgroundColor3", "SidebarBg")
	theme:BindTransparency(outerFrame, "BackgroundTransparency", "SidebarBg")

	local menuBlurEnabled = opts.MenuBlur ~= false
	local outerBlurSheen = utils.Create("UIGradient", {
		Rotation = 135,
		Enabled = menuBlurEnabled,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.5, 0.05),
			NumberSequenceKeypoint.new(1, 0.02),
		}),
		Parent = outerFrame,
	})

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
		Position = UDim2.fromOffset(initBadge.Visible and 60 or 15, 13),
		Size = UDim2.fromOffset(initBadge.Visible and 105 or 150, 17),
		BackgroundTransparency = 1,
		Font = theme.BoldFont,
		TextSize = theme.TitleSize,
		Text = title,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 7,
		Parent = brandDrag,
	})
	theme:Bind(titleLabel, "TextColor3", "TextPrimary")

	local subtitleLabel = utils.Create("TextLabel", {
		Position = UDim2.fromOffset(initBadge.Visible and 60 or 15, 32),
		Size = UDim2.fromOffset(initBadge.Visible and 105 or 150, 11),
		BackgroundTransparency = 1,
		Font = theme.Font,
		TextSize = theme.BrandSubSize,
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
		Position = UDim2.fromOffset(10, 55),
		Size = UDim2.fromOffset(sidebarWidth - 20, 1),
		BackgroundTransparency = theme:GetTransparency("Divider"),
		BorderSizePixel = 0,
		ZIndex = 6,
		Parent = sidebar,
	})
	theme:Bind(headerSep, "BackgroundColor3", "Divider")
	theme:BindTransparency(headerSep, "BackgroundTransparency", "Divider")

	local sidebarScroll = utils.Create("ScrollingFrame", {
		Name = "SidebarScroll",
		Position = UDim2.fromOffset(0, 66),
		Size = UDim2.new(1, 0, 1, -122),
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
		PaddingBottom = UDim.new(0, 10),
		Parent = sidebarScroll,
	})
	utils.Create("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 15),
		Parent = sidebarScroll,
	})

	local footerSep = utils.Create("Frame", {
		Name = "SidebarFooterSep",
		Position = UDim2.new(0, 10, 1, -56),
		Size = UDim2.fromOffset(sidebarWidth - 20, 1),
		BackgroundTransparency = theme:GetTransparency("Divider"),
		BorderSizePixel = 0,
		ZIndex = 6,
		Parent = sidebar,
	})
	theme:Bind(footerSep, "BackgroundColor3", "Divider")
	theme:BindTransparency(footerSep, "BackgroundTransparency", "Divider")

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
		Position = UDim2.fromOffset(50, 6),
		Size = UDim2.fromOffset(78, 16),
		BackgroundTransparency = 1,
		Font = theme.Font,
		TextSize = 13,
		Text = username,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 8,
		Parent = profileCard,
	})
	theme:Bind(userLbl, "TextColor3", "TextPrimary")

	local userSubLbl = utils.Create("TextLabel", {
		Position = UDim2.fromOffset(50, 22),
		Size = UDim2.fromOffset(78, 12),
		BackgroundTransparency = 1,
		Font = theme.RegularFont,
		TextSize = 11,
		Text = initialFooterSub,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 8,
		Parent = profileCard,
	})
	theme:Bind(userSubLbl, "TextColor3", "CategoryText")

	local userChevron = utils.Create("ImageLabel", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -5, 0.5, 0),
		Size = UDim2.fromOffset(12, 12),
		BackgroundTransparency = 1,
		ZIndex = 8,
		Parent = profileCard,
	})
	bindIcon(ctx, userChevron, "chevron-right")
	theme:Bind(userChevron, "ImageColor3", "TextRow")

	local rightPane = utils.Create("Frame", {
		Name = "RightPane",
		Position = UDim2.fromOffset(sidebarWidth, 0),
		Size = UDim2.fromOffset(contentWidth, fullHeight),
		BackgroundTransparency = theme:GetTransparency("ContentBg", menuBlurEnabled and 0.7 or 0.85),
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Active = true,
		ZIndex = 2,
		Parent = body,
	})
	utils.AddCorner(rightPane, 16)
	theme:Bind(rightPane, "BackgroundColor3", "ContentBg")
	theme:BindTransparency(rightPane, "BackgroundTransparency", "ContentBg", menuBlurEnabled and 0.7 or 0.85)
	local rightBlurSheen = utils.Create("UIGradient", {
		Rotation = 135,
		Enabled = menuBlurEnabled,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.5, 0.04),
			NumberSequenceKeypoint.new(1, 0.01),
		}),
		Parent = rightPane,
	})
	local rightStroke = utils.AddStroke(rightPane, theme:Get("WindowBorder"), 1, theme:GetTransparency("WindowBorder"))
	theme:Bind(rightStroke, "Color", "WindowBorder")
	theme:BindTransparency(rightStroke, "Transparency", "WindowBorder")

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
		BackgroundTransparency = theme:GetTransparency("Divider"),
		BorderSizePixel = 0,
		ZIndex = 6,
		Parent = rightPane,
	})
	theme:Bind(topDivider, "BackgroundColor3", "Divider")
	theme:BindTransparency(topDivider, "BackgroundTransparency", "Divider")

	local activePresetObj = config.GetActivePreset and config:GetActivePreset() or nil
	local activeCfgName = activePresetObj and activePresetObj.name or "Unnamed"
	local cfgComboFrame = utils.Create("Frame", {
		Position = UDim2.fromOffset(10, 13),
		Size = UDim2.fromOffset(168, 29),
		BackgroundTransparency = theme:GetTransparency("ControlBg"),
		BorderSizePixel = 0,
		ZIndex = 7,
		Parent = topBar,
	})
	utils.AddCorner(cfgComboFrame, 6)
	theme:Bind(cfgComboFrame, "BackgroundColor3", "ControlBg")
	theme:BindTransparency(cfgComboFrame, "BackgroundTransparency", "ControlBg")
	local cfgComboStroke = utils.AddStroke(cfgComboFrame, theme:Get("ControlBorder"), 1, theme:GetTransparency("ControlBorder"))
	theme:Bind(cfgComboStroke, "Color", "ControlBorder")
	theme:BindTransparency(cfgComboStroke, "Transparency", "ControlBorder")

	local saveBtn = utils.Create("TextButton", {
		Size = UDim2.fromOffset(35, 29),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 8,
		Parent = cfgComboFrame,
	})
	utils.AddCorner(saveBtn, 6)
	theme:Bind(saveBtn, "BackgroundColor3", "ControlHover")

	local saveIco = utils.Create("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(13, 13),
		BackgroundTransparency = 1,
		ImageTransparency = 0,
		ZIndex = 9,
		Parent = saveBtn,
	})
	bindIcon(ctx, saveIco, "save")
	theme:Bind(saveIco, "ImageColor3", "TextRow")

	local checkIco = utils.Create("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(13, 13),
		BackgroundTransparency = 1,
		ImageTransparency = 1,
		ZIndex = 9,
		Parent = saveBtn,
	})
	bindIcon(ctx, checkIco, "check")
	theme:Bind(checkIco, "ImageColor3", "TextPrimary")

	local saveDivider = utils.Create("Frame", {
		Position = UDim2.fromOffset(35, 0),
		Size = UDim2.fromOffset(1, 29),
		BackgroundTransparency = theme:GetTransparency("ControlBorder"),
		BorderSizePixel = 0,
		ZIndex = 8,
		Parent = cfgComboFrame,
	})
	theme:Bind(saveDivider, "BackgroundColor3", "ControlBorder")
	theme:BindTransparency(saveDivider, "BackgroundTransparency", "ControlBorder")

	local cfgSelectBtn = utils.Create("TextButton", {
		Position = UDim2.fromOffset(36, 0),
		Size = UDim2.new(1, -36, 1, 0),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 8,
		Parent = cfgComboFrame,
	})
	utils.AddCorner(cfgSelectBtn, 6)
	theme:Bind(cfgSelectBtn, "BackgroundColor3", "SidebarActive")

	local cfgSelectLabel = utils.Create("TextLabel", {
		Position = UDim2.fromOffset(12, 0),
		Size = UDim2.new(1, -44, 1, 0),
		BackgroundTransparency = 1,
		Font = theme.Font,
		TextSize = theme.TextSize,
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
		Position = UDim2.new(1, -10, 0.5, 0),
		Size = UDim2.fromOffset(11, 11),
		BackgroundTransparency = 1,
		ZIndex = 9,
		Parent = cfgSelectBtn,
	})
	bindIcon(ctx, cfgArrow, "chevron-down")
	theme:Bind(cfgArrow, "ImageColor3", "TextRow")

	local function syncSelectorWidth()
		local curActive = config.GetActivePreset and config:GetActivePreset() or nil
		local name = curActive and curActive.name or activeCfgName
		activeCfgName = name
		cfgSelectLabel.Text = name
		local tw = math.ceil(utils.GetTextBounds(name, theme.TextSize, theme.Font, 230).X)
		local selectorW = math.min(math.max(48, contentWidth - 91), math.min(230, tw + 11 + 36))
		cfgComboFrame.Size = UDim2.fromOffset(35 + selectorW, 29)
	end
	syncSelectorWidth()

	local configPill = {
		Button = cfgSelectBtn,
		AnchorFrame = cfgComboFrame,
		IconButton = saveBtn,
		SaveIcon = saveIco,
		CheckIcon = checkIco,
		Stroke = cfgComboStroke,
		Label = cfgSelectLabel,
		Arrow = cfgArrow,
		Open = false,
	}

	local searchToggleBtn = utils.Create("TextButton", {
		Position = UDim2.fromOffset(contentWidth - 45, 13),
		Size = UDim2.fromOffset(35, 29),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 7,
		Parent = topBar,
	})
	utils.AddCorner(searchToggleBtn, 6)
	theme:Bind(searchToggleBtn, "BackgroundColor3", "ControlHover")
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

	local searchInputH = 26
	local searchBoxFrame = utils.Create("Frame", {
		Name = "MainSearchOverlay",
		Position = UDim2.fromOffset(10, 13),
		Size = UDim2.fromOffset(contentWidth - 20, searchInputH),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Visible = false,
		ZIndex = 230,
		Parent = rightPane,
	})
	utils.AddCorner(searchBoxFrame, 10)
	local searchStroke = utils.AddStroke(searchBoxFrame, theme:Get("WindowBorder"), 1, 1)
	theme:Bind(searchStroke, "Color", "WindowBorder")
	theme:Bind(searchBoxFrame, "BackgroundColor3", "PopupBg")

	local searchHeaderRow = utils.Create("Frame", {
		Size = UDim2.new(1, 0, 0, searchInputH),
		BackgroundTransparency = 1,
		ZIndex = 231,
		Parent = searchBoxFrame,
	})
	local searchFieldIco = utils.Create("ImageLabel", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 11, 0.5, 0),
		Size = UDim2.fromOffset(13, 13),
		BackgroundTransparency = 1,
		ZIndex = 232,
		Parent = searchHeaderRow,
	})
	bindIcon(ctx, searchFieldIco, "search")
	theme:Bind(searchFieldIco, "ImageColor3", "TextMuted")

	local searchInput = utils.Create("TextBox", {
		Position = UDim2.fromOffset(35, 0),
		Size = UDim2.new(1, -72, 1, 0),
		BackgroundTransparency = 1,
		Font = theme.RegularFont,
		TextSize = theme.TextSize,
		Text = "",
		PlaceholderText = "Search...",
		ClearTextOnFocus = false,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 232,
		Parent = searchHeaderRow,
	})
	theme:Bind(searchInput, "TextColor3", "TextPrimary")
	theme:Bind(searchInput, "PlaceholderColor3", "TextMuted")

	local searchCloseBtn = utils.Create("TextButton", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -6, 0.5, 0),
		Size = UDim2.fromOffset(26, 26),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 232,
		Parent = searchHeaderRow,
	})
	utils.AddCorner(searchCloseBtn, 6)
	local searchCloseIco = utils.Create("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(13, 13),
		BackgroundTransparency = 1,
		ZIndex = 233,
		Parent = searchCloseBtn,
	})
	bindIcon(ctx, searchCloseIco, "x")
	theme:Bind(searchCloseIco, "ImageColor3", "TextRow")

	local searchDiv = utils.Create("Frame", {
		Position = UDim2.fromOffset(0, searchInputH),
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundTransparency = theme:GetTransparency("Divider"),
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 231,
		Parent = searchBoxFrame,
	})
	theme:Bind(searchDiv, "BackgroundColor3", "Divider")
	theme:BindTransparency(searchDiv, "BackgroundTransparency", "Divider")

	local searchResultsScroll = utils.Create("ScrollingFrame", {
		Position = UDim2.fromOffset(0, searchInputH + 1),
		Size = UDim2.new(1, 0, 0, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 2,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ZIndex = 231,
		Parent = searchBoxFrame,
	})
	theme:Bind(searchResultsScroll, "ScrollBarImageColor3", "TextMuted")
	utils.AddPadding(searchResultsScroll, 10, 10, 10, 10)
	local searchResultsList = utils.Create("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 15),
		Parent = searchResultsScroll,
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
		RightPane = rightPane,
		Body = body,
		WindowStroke = nil,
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
		MenuBlur = menuBlurEnabled,
		FullSize = size,
		_outerBlurSheen = outerBlurSheen,
		_rightBlurSheen = rightBlurSheen,
		_categoryCount = 0,
		_tabCount = 0,
		_onToggle = {},
		_animToken = 0,
		_searchOpen = false,
		_profileState = {
			Username = username,
			UserSub = userSub,
			LifetimeText = lifetimeText,
			SubscriptionEnd = subscriptionEnd,
		},
		_syncProfile = nil,
	}, Window)

	local windowScaleObj = utils.Create("UIScale", {
		Scale = theme:GetScale(),
		Parent = outerFrame,
	})
	local popupScaleObj = utils.Create("UIScale", {
		Scale = theme:GetScale(),
		Parent = popupLayer,
	})
	theme:OnScaleChanged(function(s)
		windowScaleObj.Scale = s
		popupScaleObj.Scale = s
	end)

	addDropShadowSibling(utils, theme, maid, outerFrame, screenGui, 16, 1, windowScaleObj)

	function self:AddPopupShadow(targetFrame, radius, zIndex)
		return addDropShadowSibling(utils, theme, maid, targetFrame, popupLayer, radius or 10, zIndex or math.max(202, targetFrame.ZIndex - 1))
	end

	if config.AttachWindow then
		config:AttachWindow(self)
	end
	if config.StartAutosave then
		config:StartAutosave(maid)
	end

	local saveCheckToken = 0
	local function triggerSaveCheckFade(icoSave, icoCheck)
		saveCheckToken += 1
		local tk = saveCheckToken
		local info = TweenInfo.new(0.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)
		utils.Tween(icoSave, info, { ImageTransparency = 1 })
		utils.Tween(icoCheck, info, { ImageTransparency = 0 })
		task.delay(2.5, function()
			if saveCheckToken == tk and icoSave.Parent and icoCheck.Parent then
				utils.Tween(icoSave, info, { ImageTransparency = 0 })
				utils.Tween(icoCheck, info, { ImageTransparency = 1 })
			end
		end)
	end

	local presetsPop = utils.Create("Frame", {
		Name = "PresetsPopup",
		Size = UDim2.fromOffset(310, 140),
		BackgroundTransparency = theme:GetTransparency("PopupBg"),
		BorderSizePixel = 0,
		Visible = false,
		ClipsDescendants = true,
		ZIndex = 215,
		Parent = popupLayer,
	})
	utils.AddCorner(presetsPop, 6)
	local pStroke = utils.AddStroke(presetsPop, theme:Get("WindowBorder"), 1, theme:GetTransparency("WindowBorder"))
	theme:Bind(pStroke, "Color", "WindowBorder")
	theme:BindTransparency(pStroke, "Transparency", "WindowBorder")
	theme:Bind(presetsPop, "BackgroundColor3", "PopupBg")
	theme:BindTransparency(presetsPop, "BackgroundTransparency", "PopupBg")
	self:AddPopupShadow(presetsPop, 6, 214)

	local pInner = utils.Create("Frame", {
		Position = UDim2.fromOffset(7, 7),
		Size = UDim2.new(1, -14, 1, -14),
		BackgroundTransparency = 1,
		ZIndex = 216,
		Parent = presetsPop,
	})

	local pHeadRow = utils.Create("Frame", {
		Size = UDim2.new(1, 0, 0, 28),
		BackgroundTransparency = 1,
		ZIndex = 217,
		Parent = pInner,
	})

	local pTabPill = utils.Create("Frame", {
		Size = UDim2.fromOffset(92, 28),
		BackgroundTransparency = 1 - theme:GetAlpha("SidebarActive") * 0.2,
		BorderSizePixel = 0,
		ZIndex = 218,
		Parent = pHeadRow,
	})
	utils.AddCorner(pTabPill, 8)
	theme:Bind(pTabPill, "BackgroundColor3", "SidebarActive")

	local pTabIco = utils.Create("ImageLabel", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 10, 0.5, 0),
		Size = UDim2.fromOffset(14, 14),
		BackgroundTransparency = 1,
		ZIndex = 219,
		Parent = pTabPill,
	})
	bindIcon(ctx, pTabIco, "cloud")
	theme:Bind(pTabIco, "ImageColor3", "Accent")

	local pTabLbl = utils.Create("TextLabel", {
		Position = UDim2.fromOffset(30, 0),
		Size = UDim2.new(1, -36, 1, 0),
		BackgroundTransparency = 1,
		Font = theme.Font,
		TextSize = theme.TextSize,
		Text = "Presets",
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 219,
		Parent = pTabPill,
	})
	theme:Bind(pTabLbl, "TextColor3", "Accent")

	local function makeHeadIconBtn(xOff, iconName)
		local b = utils.Create("TextButton", {
			Position = UDim2.new(1, xOff, 0, 0),
			Size = UDim2.fromOffset(28, 28),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			AutoButtonColor = false,
			Text = "",
			ZIndex = 218,
			Parent = pHeadRow,
		})
		utils.AddCorner(b, 6)
		theme:Bind(b, "BackgroundColor3", "SidebarActive")
		local ico = utils.Create("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(14, 14),
			BackgroundTransparency = 1,
			ZIndex = 219,
			Parent = b,
		})
		bindIcon(ctx, ico, iconName)
		theme:Bind(ico, "ImageColor3", "TextRow")
		maid:Connect(b.MouseEnter, function()
			if b.Active then
				utils.Tween(b, TweenInfo.new(0.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
					BackgroundTransparency = 1 - theme:GetAlpha("SidebarActive") * 0.25,
				})
			end
		end)
		maid:Connect(b.MouseLeave, function()
			utils.Tween(b, TweenInfo.new(0.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
				BackgroundTransparency = 1,
			})
		end)
		return b, ico
	end

	local pAutoBtn, pAutoIco = makeHeadIconBtn(-84, "rotate-ccw")
	local pTrashBtn, pTrashIco = makeHeadIconBtn(-56, "trash-2")
	local pCreateBtn, _ = makeHeadIconBtn(-28, "plus")

	local pDiv1 = utils.Create("Frame", {
		Position = UDim2.fromOffset(0, 33),
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundTransparency = theme:GetTransparency("Divider"),
		BorderSizePixel = 0,
		ZIndex = 217,
		Parent = pInner,
	})
	theme:Bind(pDiv1, "BackgroundColor3", "Divider")
	theme:BindTransparency(pDiv1, "BackgroundTransparency", "Divider")

	local pSearchRow = utils.Create("Frame", {
		Position = UDim2.fromOffset(0, 39),
		Size = UDim2.new(1, 0, 0, 28),
		BackgroundTransparency = 1,
		ZIndex = 217,
		Parent = pInner,
	})
	local pSearchBoxFrame = utils.Create("Frame", {
		Size = UDim2.new(1, -33, 1, 0),
		BackgroundTransparency = theme:GetTransparency("ControlBg"),
		BorderSizePixel = 0,
		ZIndex = 218,
		Parent = pSearchRow,
	})
	utils.AddCorner(pSearchBoxFrame, 6)
	local pSearchStroke = utils.AddStroke(pSearchBoxFrame, theme:Get("ControlBorder"), 1, theme:GetTransparency("ControlBorder"))
	theme:Bind(pSearchStroke, "Color", "ControlBorder")
	theme:BindTransparency(pSearchStroke, "Transparency", "ControlBorder")
	theme:Bind(pSearchBoxFrame, "BackgroundColor3", "ControlBg")
	theme:BindTransparency(pSearchBoxFrame, "BackgroundTransparency", "ControlBg")

	local pSearchIco = utils.Create("ImageLabel", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 9, 0.5, 0),
		Size = UDim2.fromOffset(12, 12),
		BackgroundTransparency = 1,
		ZIndex = 219,
		Parent = pSearchBoxFrame,
	})
	bindIcon(ctx, pSearchIco, "search")
	theme:Bind(pSearchIco, "ImageColor3", "TextMuted")

	local pSearchBox = utils.Create("TextBox", {
		Position = UDim2.fromOffset(27, 0),
		Size = UDim2.new(1, -33, 1, 0),
		BackgroundTransparency = 1,
		Font = theme.Font,
		TextSize = theme.TextSize,
		Text = "",
		PlaceholderText = "Search...",
		ClearTextOnFocus = false,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 219,
		Parent = pSearchBoxFrame,
	})
	theme:Bind(pSearchBox, "TextColor3", "TextPrimary")
	theme:Bind(pSearchBox, "PlaceholderColor3", "TextMuted")

	local pSortBtn = utils.Create("TextButton", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, 0),
		Size = UDim2.fromOffset(28, 28),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = "",
		ZIndex = 218,
		Parent = pSearchRow,
	})
	utils.AddCorner(pSortBtn, 6)
	theme:Bind(pSortBtn, "BackgroundColor3", "SidebarActive")
	local pSortIco = utils.Create("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(14, 14),
		BackgroundTransparency = 1,
		ZIndex = 219,
		Parent = pSortBtn,
	})
	bindIcon(ctx, pSortIco, "arrow-up-down")
	theme:Bind(pSortIco, "ImageColor3", "TextRow")

	local pDiv2 = utils.Create("Frame", {
		Position = UDim2.fromOffset(0, 72),
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundTransparency = theme:GetTransparency("Divider"),
		BorderSizePixel = 0,
		ZIndex = 217,
		Parent = pInner,
	})
	theme:Bind(pDiv2, "BackgroundColor3", "Divider")
	theme:BindTransparency(pDiv2, "BackgroundTransparency", "Divider")

	local pListScroll = utils.Create("ScrollingFrame", {
		Position = UDim2.fromOffset(0, 78),
		Size = UDim2.new(1, 0, 0, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 2,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ZIndex = 217,
		Parent = pInner,
	})
	theme:Bind(pListScroll, "ScrollBarImageColor3", "ScrollThumb")
	utils.Create("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 5),
		Parent = pListScroll,
	})

	local pImportRow = utils.Create("Frame", {
		Position = UDim2.fromOffset(0, 84),
		Size = UDim2.new(1, 0, 0, 26),
		BackgroundTransparency = 1,
		ZIndex = 217,
		Parent = pInner,
	})
	local pImportBox = utils.Create("TextBox", {
		Size = UDim2.new(1, -64, 1, 0),
		BackgroundTransparency = theme:GetTransparency("ControlBg"),
		BorderSizePixel = 0,
		Font = theme.RegularFont,
		TextSize = theme.SmallTextSize,
		Text = "",
		PlaceholderText = "Paste MSCFG1:... code",
		ClearTextOnFocus = false,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 218,
		Parent = pImportRow,
	})
	utils.AddCorner(pImportBox, 6)
	utils.AddPadding(pImportBox, 0, 8, 0, 8)
	theme:Bind(pImportBox, "BackgroundColor3", "ControlBg")
	theme:BindTransparency(pImportBox, "BackgroundTransparency", "ControlBg")
	theme:Bind(pImportBox, "TextColor3", "TextPrimary")
	theme:Bind(pImportBox, "PlaceholderColor3", "TextMuted")

	local pImportBtn = utils.Create("TextButton", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, 0),
		Size = UDim2.fromOffset(58, 26),
		BackgroundTransparency = theme:GetTransparency("PrimaryBtn"),
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Font = theme.Font,
		TextSize = theme.SmallTextSize,
		Text = "Import",
		ZIndex = 218,
		Parent = pImportRow,
	})
	utils.AddCorner(pImportBtn, 6)
	theme:Bind(pImportBtn, "BackgroundColor3", "PrimaryBtn")
	theme:BindTransparency(pImportBtn, "BackgroundTransparency", "PrimaryBtn")
	theme:Bind(pImportBtn, "TextColor3", "TextPrimary")

	local sortPop = utils.Create("Frame", {
		Size = UDim2.fromOffset(162, 100),
		BackgroundTransparency = theme:GetTransparency("PopupBg"),
		BorderSizePixel = 0,
		Visible = false,
		ClipsDescendants = true,
		ZIndex = 220,
		Parent = popupLayer,
	})
	utils.AddCorner(sortPop, 6)
	local sortStroke = utils.AddStroke(sortPop, theme:Get("WindowBorder"), 1, theme:GetTransparency("WindowBorder"))
	theme:Bind(sortStroke, "Color", "WindowBorder")
	theme:BindTransparency(sortStroke, "Transparency", "WindowBorder")
	theme:Bind(sortPop, "BackgroundColor3", "PopupBg")
	theme:BindTransparency(sortPop, "BackgroundTransparency", "PopupBg")
	self:AddPopupShadow(sortPop, 6, 219)
	utils.AddPadding(sortPop, 7, 7, 7, 7)
	utils.Create("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 0),
		Parent = sortPop,
	})

	local trashPop = utils.Create("Frame", {
		Size = UDim2.fromOffset(220, 44),
		BackgroundTransparency = theme:GetTransparency("PopupBg"),
		BorderSizePixel = 0,
		Visible = false,
		ClipsDescendants = true,
		ZIndex = 220,
		Parent = popupLayer,
	})
	utils.AddCorner(trashPop, 6)
	local trashStroke = utils.AddStroke(trashPop, theme:Get("WindowBorder"), 1, theme:GetTransparency("WindowBorder"))
	theme:Bind(trashStroke, "Color", "WindowBorder")
	theme:BindTransparency(trashStroke, "Transparency", "WindowBorder")
	theme:Bind(trashPop, "BackgroundColor3", "PopupBg")
	theme:BindTransparency(trashPop, "BackgroundTransparency", "PopupBg")
	self:AddPopupShadow(trashPop, 6, 219)

	local trashScroll = utils.Create("ScrollingFrame", {
		Position = UDim2.fromOffset(7, 7),
		Size = UDim2.new(1, -14, 1, -14),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 2,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ZIndex = 221,
		Parent = trashPop,
	})
	theme:Bind(trashScroll, "ScrollBarImageColor3", "ScrollThumb")
	utils.Create("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 0),
		Parent = trashScroll,
	})

	local contextPop = utils.Create("Frame", {
		Size = UDim2.fromOffset(172, 162),
		BackgroundTransparency = theme:GetTransparency("PopupBg"),
		BorderSizePixel = 0,
		Visible = false,
		ClipsDescendants = true,
		ZIndex = 222,
		Parent = popupLayer,
	})
	utils.AddCorner(contextPop, 6)
	local ctxStroke = utils.AddStroke(contextPop, theme:Get("WindowBorder"), 1, theme:GetTransparency("WindowBorder"))
	theme:Bind(ctxStroke, "Color", "WindowBorder")
	theme:BindTransparency(ctxStroke, "Transparency", "WindowBorder")
	theme:Bind(contextPop, "BackgroundColor3", "PopupBg")
	theme:BindTransparency(contextPop, "BackgroundTransparency", "PopupBg")
	self:AddPopupShadow(contextPop, 6, 221)
	utils.AddPadding(contextPop, 7, 7, 7, 7)
	utils.Create("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 0),
		Parent = contextPop,
	})

	local sortOpen = false
	local trashOpen = false
	local contextId = nil
	local renamingId = nil
	local rebuildPresetsList

	local function closeSubMenus()
		sortOpen = false
		sortPop.Visible = false
		trashOpen = false
		trashPop.Visible = false
		contextId = nil
		contextPop.Visible = false
	end

	local function closePresetsPop()
		if not configPill.Open then
			return
		end
		configPill.Open = false
		renamingId = nil
		closeSubMenus()
		presetsPop.Visible = false
		input:SyncBackdrop()
		local info = TweenInfo.new(0.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)
		utils.Tween(configPill.Arrow, info, { Rotation = 0 })
		utils.Tween(cfgSelectBtn, info, { BackgroundTransparency = 1 })
	end

	local function rebuildSortMenu()
		for _, ch in ipairs(sortPop:GetChildren()) do
			if ch:IsA("TextButton") then
				ch:Destroy()
			end
		end
		local sortLabels = { "Newest First", "Recently Modified", "Alphabetical" }
		local curSort = config.GetSort and config:GetSort() or 0
		for idx, lblText in ipairs(sortLabels) do
			local modeVal = idx - 1
			local btn = utils.Create("TextButton", {
				Size = UDim2.new(1, 0, 0, 28),
				BackgroundTransparency = (curSort == modeVal) and (1 - theme:GetAlpha("SidebarActive") * 0.25) or 1,
				BorderSizePixel = 0,
				AutoButtonColor = false,
				Text = "",
				LayoutOrder = idx,
				ZIndex = 221,
				Parent = sortPop,
			})
			utils.AddCorner(btn, 6)
			theme:Bind(btn, "BackgroundColor3", "SidebarActive")
			local lbl = utils.Create("TextLabel", {
				Position = UDim2.fromOffset(10, 0),
				Size = UDim2.new(1, -20, 1, 0),
				BackgroundTransparency = 1,
				Font = theme.Font,
				TextSize = theme.TextSize,
				Text = lblText,
				TextColor3 = (curSort == modeVal) and theme:Get("TextPrimary") or theme:Get("TextRow"),
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 222,
				Parent = btn,
			})
			maid:Connect(btn.MouseEnter, function()
				utils.Tween(btn, TweenInfo.new(0.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
					BackgroundTransparency = 1 - theme:GetAlpha("SidebarActive") * 0.4,
				})
			end)
			maid:Connect(btn.MouseLeave, function()
				utils.Tween(btn, TweenInfo.new(0.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
					BackgroundTransparency = (curSort == modeVal) and (1 - theme:GetAlpha("SidebarActive") * 0.25) or 1,
				})
			end)
			maid:Connect(btn.MouseButton1Click, function()
				if config.SetSort then
					config:SetSort(modeVal)
				end
				sortOpen = false
				sortPop.Visible = false
				rebuildPresetsList()
			end)
		end
	end

	local function rebuildTrashMenu()
		for _, ch in ipairs(trashScroll:GetChildren()) do
			if ch:IsA("Frame") then
				ch:Destroy()
			end
		end
		local deleted = config.GetDeleted and config:GetDeleted() or {}
		if #deleted == 0 then
			trashOpen = false
			trashPop.Visible = false
			return
		end
		for idx, p in ipairs(deleted) do
			local row = utils.Create("Frame", {
				Size = UDim2.new(1, 0, 0, 28),
				BackgroundTransparency = 1,
				LayoutOrder = idx,
				ZIndex = 222,
				Parent = trashScroll,
			})
			local lbl = utils.Create("TextLabel", {
				Position = UDim2.fromOffset(6, 0),
				Size = UDim2.new(1, -62, 1, 0),
				BackgroundTransparency = 1,
				Font = theme.Font,
				TextSize = theme.TextSize,
				Text = p.name,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextColor3 = theme:Get("TextRow"),
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 223,
				Parent = row,
			})
			local eraseBtn = utils.Create("TextButton", {
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -28, 0.5, 0),
				Size = UDim2.fromOffset(24, 24),
				BackgroundTransparency = 1,
				AutoButtonColor = false,
				Text = "",
				ZIndex = 223,
				Parent = row,
			})
			local eraseIco = utils.Create("ImageLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(12, 12),
				BackgroundTransparency = 1,
				ImageColor3 = theme:Get("Danger"),
				ZIndex = 224,
				Parent = eraseBtn,
			})
			bindIcon(ctx, eraseIco, "trash-2")
			maid:Connect(eraseBtn.MouseButton1Click, function()
				config:Erase(p.id)
				rebuildTrashMenu()
				rebuildPresetsList()
			end)

			local restoreBtn = utils.Create("TextButton", {
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -2, 0.5, 0),
				Size = UDim2.fromOffset(24, 24),
				BackgroundTransparency = 1,
				AutoButtonColor = false,
				Text = "",
				ZIndex = 223,
				Parent = row,
			})
			local restoreIco = utils.Create("ImageLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(12, 12),
				BackgroundTransparency = 1,
				ImageColor3 = theme:Get("TextRow"),
				ZIndex = 224,
				Parent = restoreBtn,
			})
			bindIcon(ctx, restoreIco, "rotate-ccw")
			maid:Connect(restoreBtn.MouseButton1Click, function()
				config:Restore(p.id)
				rebuildTrashMenu()
				rebuildPresetsList()
			end)
		end
		local h = math.min(#deleted * 28 + 14, 220)
		trashPop.Size = UDim2.fromOffset(230, h)
	end

	local function openContextMenu(presetObj, anchorBtn)
		for _, ch in ipairs(contextPop:GetChildren()) do
			if ch:IsA("TextButton") or ch:IsA("Frame") then
				ch:Destroy()
			end
		end
		contextId = presetObj.id
		local items = {
			{ Label = "Reload", Icon = "refresh-cw", Danger = false, Run = function()
				local ok, res = config:Reload(presetObj.id)
				if ctx.Notifications then
					ctx.Notifications:Notify({
						Title = "Presets",
						Content = ok and ("Reloaded '" .. tostring(res) .. "'") or tostring(res),
						Type = ok and "Success" or "Warning",
						Duration = 2.5,
					})
				end
			end },
			{ Sep = true },
			{ Label = "Share", Icon = "share", Danger = false, Run = function()
				local code, err = config:Share(presetObj.id, false)
				if code then
					if type(setclipboard) == "function" then
						pcall(setclipboard, code)
					end
					if ctx.Notifications then
						ctx.Notifications:Notify({
							Title = "Presets",
							Content = "Copied share code to clipboard",
							Type = "Success",
							Duration = 2.5,
						})
					end
				elseif ctx.Notifications then
					ctx.Notifications:Notify({ Title = "Presets", Content = tostring(err), Type = "Danger", Duration = 2.5 })
				end
			end },
			{ Label = "Share One-Time", Icon = "link", Danger = false, Run = function()
				local code, err = config:Share(presetObj.id, true)
				if code then
					if type(setclipboard) == "function" then
						pcall(setclipboard, code)
					end
					if ctx.Notifications then
						ctx.Notifications:Notify({
							Title = "Presets",
							Content = "One-time link copied to clipboard",
							Type = "Success",
							Duration = 2.5,
						})
					end
				elseif ctx.Notifications then
					ctx.Notifications:Notify({ Title = "Presets", Content = tostring(err), Type = "Danger", Duration = 2.5 })
				end
			end },
			{ Label = "Duplicate", Icon = "copy", Danger = false, Run = function()
				local ok, res = config:Duplicate(presetObj.id)
				rebuildPresetsList()
				if ctx.Notifications then
					ctx.Notifications:Notify({
						Title = "Presets",
						Content = ok and ("Duplicated '" .. tostring(res.name) .. "'") or tostring(res),
						Type = ok and "Success" or "Warning",
						Duration = 2.5,
					})
				end
			end },
			{ Sep = true },
			{ Label = "Delete", Icon = "trash-2", Danger = true, Run = function()
				local ok, res = config:Delete(presetObj.id)
				rebuildPresetsList()
				syncSelectorWidth()
				if ctx.Notifications then
					ctx.Notifications:Notify({
						Title = "Presets",
						Content = ok and ("Moved '" .. tostring(res) .. "' to Recently Deleted") or tostring(res),
						Type = "Warning",
						Duration = 2.5,
					})
				end
			end },
		}

		local totalH = 14
		for idx, spec in ipairs(items) do
			if spec.Sep then
				totalH += 7
				local sw = utils.Create("Frame", {
					Size = UDim2.new(1, 0, 0, 7),
					BackgroundTransparency = 1,
					LayoutOrder = idx,
					ZIndex = 223,
					Parent = contextPop,
				})
				local ln = utils.Create("Frame", {
					Position = UDim2.fromOffset(0, 3),
					Size = UDim2.new(1, 0, 0, 1),
					BackgroundTransparency = theme:GetTransparency("Divider"),
					BorderSizePixel = 0,
					ZIndex = 223,
					Parent = sw,
				})
				theme:Bind(ln, "BackgroundColor3", "Divider")
				theme:BindTransparency(ln, "BackgroundTransparency", "Divider")
			else
				totalH += 28
				local btn = utils.Create("TextButton", {
					Size = UDim2.new(1, 0, 0, 28),
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					AutoButtonColor = false,
					Text = "",
					LayoutOrder = idx,
					ZIndex = 223,
					Parent = contextPop,
				})
				utils.AddCorner(btn, 6)
				theme:Bind(btn, "BackgroundColor3", "SidebarActive")
				local ico = utils.Create("ImageLabel", {
					AnchorPoint = Vector2.new(0, 0.5),
					Position = UDim2.new(0, 7, 0.5, 0),
					Size = UDim2.fromOffset(13, 13),
					BackgroundTransparency = 1,
					ImageColor3 = spec.Danger and theme:Get("Danger") or theme:Get("TextRow"),
					ZIndex = 224,
					Parent = btn,
				})
				bindIcon(ctx, ico, spec.Icon)
				local lbl = utils.Create("TextLabel", {
					Position = UDim2.fromOffset(27, 0),
					Size = UDim2.new(1, -32, 1, 0),
					BackgroundTransparency = 1,
					Font = theme.Font,
					TextSize = theme.TextSize,
					Text = spec.Label,
					TextColor3 = spec.Danger and theme:Get("Danger") or theme:Get("TextRow"),
					TextXAlignment = Enum.TextXAlignment.Left,
					ZIndex = 224,
					Parent = btn,
				})
				maid:Connect(btn.MouseEnter, function()
					utils.Tween(btn, TweenInfo.new(0.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
						BackgroundTransparency = 1 - theme:GetAlpha("SidebarActive") * 0.4,
					})
				end)
				maid:Connect(btn.MouseLeave, function()
					utils.Tween(btn, TweenInfo.new(0.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
						BackgroundTransparency = 1,
					})
				end)
				maid:Connect(btn.MouseButton1Click, function()
					contextId = nil
					contextPop.Visible = false
					spec.Run()
				end)
			end
		end

		local s = math.max(theme:GetScale(), 0.01)
		local abs = anchorBtn.AbsolutePosition
		local sz = anchorBtn.AbsoluteSize
		contextPop.Size = UDim2.fromOffset(172, totalH)
		contextPop.Position = UDim2.fromOffset(abs.X / s, abs.Y / s + sz.Y / s + 5)
		contextPop.Visible = true
	end

	rebuildPresetsList = function()
		for _, ch in ipairs(pListScroll:GetChildren()) do
			if ch:IsA("Frame") or ch:IsA("TextButton") then
				ch:Destroy()
			end
		end

		local isAuto = config.GetAutomatic and config:GetAutomatic() or false
		pAutoIco.ImageColor3 = isAuto and theme:Get("Accent") or theme:Get("TextRow")
		local deletedList = config.GetDeleted and config:GetDeleted() or {}
		pTrashBtn.Active = #deletedList > 0
		pTrashIco.ImageTransparency = (#deletedList > 0) and 0 or 0.65

		local items = config.GetVisible and config:GetVisible(pSearchBox.Text, false) or {}
		if #items == 0 then
			local legacyNames = config:List()
			for _, ln in ipairs(legacyNames) do
				if pSearchBox.Text == "" or string.find(string.lower(ln), string.lower(pSearchBox.Text), 1, true) then
					table.insert(items, { id = ln, name = ln, _legacy = true })
				end
			end
		end

		local activeP = config.GetActivePreset and config:GetActivePreset() or nil
		local activeId = activeP and activeP.id or activeCfgName

		for idx, p in ipairs(items) do
			local isSelected = (p.id == activeId) or (p._legacy and p.name == activeCfgName)
			local card = utils.Create("TextButton", {
				Size = UDim2.new(1, 0, 0, 34),
				BackgroundTransparency = theme:GetTransparency("GroupBg"),
				BorderSizePixel = 0,
				AutoButtonColor = false,
				Text = "",
				LayoutOrder = idx,
				ZIndex = 218,
				Parent = pListScroll,
			})
			utils.AddCorner(card, 6)
			theme:Bind(card, "BackgroundColor3", "GroupBg")
			theme:BindTransparency(card, "BackgroundTransparency", "GroupBg")
			local cStroke = utils.AddStroke(
				card,
				isSelected and theme:Get("Accent") or theme:Get("WindowBorder"),
				1,
				isSelected and 0.6 or theme:GetTransparency("WindowBorder")
			)

			local moreBtn = utils.Create("TextButton", {
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -34, 0.5, 0),
				Size = UDim2.fromOffset(24, 24),
				BackgroundTransparency = 1,
				AutoButtonColor = false,
				Text = "",
				ZIndex = 220,
				Parent = card,
			})
			local moreIco = utils.Create("ImageLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(13, 13),
				BackgroundTransparency = 1,
				ImageColor3 = theme:Get("TextRow"),
				ZIndex = 221,
				Parent = moreBtn,
			})
			bindIcon(ctx, moreIco, "more-horizontal")

			local actBtn = utils.Create("TextButton", {
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -6, 0.5, 0),
				Size = UDim2.fromOffset(24, 24),
				BackgroundTransparency = 1,
				AutoButtonColor = false,
				Text = "",
				ZIndex = 220,
				Parent = card,
			})
			local actIco = utils.Create("ImageLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(13, 13),
				BackgroundTransparency = 1,
				ImageColor3 = isSelected and theme:Get("TextPrimary") or theme:Get("TextRow"),
				ZIndex = 221,
				Parent = actBtn,
			})
			bindIcon(ctx, actIco, isSelected and "save" or "cloud")

			local actCheckIco = utils.Create("ImageLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(13, 13),
				BackgroundTransparency = 1,
				ImageTransparency = 1,
				ImageColor3 = theme:Get("TextPrimary"),
				ZIndex = 221,
				Parent = actBtn,
			})
			bindIcon(ctx, actCheckIco, "check")

			if renamingId == p.id and not p._legacy then
				local rBox = utils.Create("TextBox", {
					Position = UDim2.fromOffset(10, 4),
					Size = UDim2.new(1, -74, 1, -8),
					BackgroundTransparency = theme:GetTransparency("ControlBg"),
					BorderSizePixel = 0,
					Font = theme.Font,
					TextSize = theme.TextSize,
					Text = p.name,
					ClearTextOnFocus = false,
					TextXAlignment = Enum.TextXAlignment.Left,
					ZIndex = 220,
					Parent = card,
				})
				utils.AddCorner(rBox, 4)
				utils.AddPadding(rBox, 0, 6, 0, 6)
				theme:Bind(rBox, "BackgroundColor3", "ControlBg")
				theme:Bind(rBox, "TextColor3", "TextPrimary")
				task.defer(function()
					if rBox.Parent then
						rBox:CaptureFocus()
					end
				end)
				maid:Connect(rBox.FocusLost, function(enterPressed)
					if enterPressed and rBox.Text:gsub("%s+", "") ~= "" then
						config:Rename(p.id, rBox.Text)
					end
					renamingId = nil
					rebuildPresetsList()
					syncSelectorWidth()
				end)
			else
				local nameLbl = utils.Create("TextLabel", {
					Position = UDim2.fromOffset(12, 0),
					Size = UDim2.new(1, -76, 1, 0),
					BackgroundTransparency = 1,
					Font = theme.Font,
					TextSize = theme.TextSize,
					Text = p.name,
					TextTruncate = Enum.TextTruncate.AtEnd,
					TextColor3 = isSelected and theme:Get("TextPrimary") or theme:Get("TextInactive"),
					TextXAlignment = Enum.TextXAlignment.Left,
					ZIndex = 219,
					Parent = card,
				})
				if isSelected and not p._legacy then
					local renameTap = utils.Create("TextButton", {
						Position = UDim2.fromOffset(12, 0),
						Size = UDim2.new(1, -76, 1, 0),
						BackgroundTransparency = 1,
						Text = "",
						ZIndex = 220,
						Parent = card,
					})
					maid:Connect(renameTap.MouseButton1Click, function()
						renamingId = p.id
						rebuildPresetsList()
					end)
				end
			end

			maid:Connect(card.MouseEnter, function()
				if not isSelected then
					cStroke.Color = theme:Get("SidebarActive")
				end
			end)
			maid:Connect(card.MouseLeave, function()
				if not isSelected then
					cStroke.Color = theme:Get("WindowBorder")
				end
			end)
			maid:Connect(card.MouseButton1Click, function()
				closeSubMenus()
				local ok, res = config:Load(p.id)
				syncSelectorWidth()
				rebuildPresetsList()
				if ctx.Notifications then
					ctx.Notifications:Notify({
						Title = "Presets",
						Content = ok and ("Loaded '" .. tostring(res) .. "'") or tostring(res),
						Type = ok and "Success" or "Warning",
						Duration = 2.5,
					})
				end
			end)
			maid:Connect(actBtn.MouseButton1Click, function()
				closeSubMenus()
				if isSelected then
					local ok, res = config:Save(p._legacy and p.name or p.id)
					if ok then
						triggerSaveCheckFade(actIco, actCheckIco)
						triggerSaveCheckFade(saveIco, checkIco)
					end
					if ctx.Notifications then
						ctx.Notifications:Notify({
							Title = "Presets",
							Content = ok and ("Saved '" .. tostring(res) .. "'") or tostring(res),
							Type = ok and "Success" or "Danger",
							Duration = 2.5,
						})
					end
				else
					local ok, res = config:Load(p.id)
					syncSelectorWidth()
					rebuildPresetsList()
					if ctx.Notifications then
						ctx.Notifications:Notify({
							Title = "Presets",
							Content = ok and ("Loaded '" .. tostring(res) .. "'") or tostring(res),
							Type = ok and "Success" or "Warning",
							Duration = 2.5,
						})
					end
				end
			end)
			maid:Connect(moreBtn.MouseButton1Click, function()
				if p._legacy then
					return
				end
				sortOpen = false
				sortPop.Visible = false
				trashOpen = false
				trashPop.Visible = false
				if contextId == p.id and contextPop.Visible then
					contextId = nil
					contextPop.Visible = false
				else
					openContextMenu(p, moreBtn)
				end
			end)
		end

		local rawListH = #items > 0 and (#items * 39 - 5) or 0
		local listH = math.min(300, rawListH)
		pListScroll.Size = UDim2.new(1, 0, 0, listH)
		local importY = 78 + (listH > 0 and (listH + 6) or 0)
		pImportRow.Position = UDim2.fromOffset(0, importY)
		presetsPop.Size = UDim2.fromOffset(310, importY + 26 + 14)
	end

	maid:Connect(pAutoBtn.MouseButton1Click, function()
		if config.SetAutomatic then
			config:SetAutomatic(not config:GetAutomatic())
			rebuildPresetsList()
		end
	end)
	maid:Connect(pTrashBtn.MouseButton1Click, function()
		if not pTrashBtn.Active then
			return
		end
		sortOpen = false
		sortPop.Visible = false
		contextPop.Visible = false
		trashOpen = not trashOpen
		if trashOpen then
			rebuildTrashMenu()
			if trashOpen then
				local s = math.max(theme:GetScale(), 0.01)
				local abs = pTrashBtn.AbsolutePosition
				local sz = pTrashBtn.AbsoluteSize
				trashPop.Position = UDim2.fromOffset(abs.X / s, abs.Y / s + sz.Y / s + 5)
				trashPop.Visible = true
			end
		else
			trashPop.Visible = false
		end
	end)
	maid:Connect(pCreateBtn.MouseButton1Click, function()
		closeSubMenus()
		local name = pSearchBox.Text:gsub("^%s+", ""):gsub("%s+$", "")
		local ok, created = config:Create(name ~= "" and name or "Unnamed")
		if ok and type(created) == "table" then
			renamingId = created.id
			pSearchBox.Text = ""
			syncSelectorWidth()
			rebuildPresetsList()
		elseif ctx.Notifications then
			ctx.Notifications:Notify({ Title = "Presets", Content = tostring(created), Type = "Danger", Duration = 2.5 })
		end
	end)
	maid:Connect(pSortBtn.MouseButton1Click, function()
		trashOpen = false
		trashPop.Visible = false
		contextPop.Visible = false
		sortOpen = not sortOpen
		if sortOpen then
			rebuildSortMenu()
			local s = math.max(theme:GetScale(), 0.01)
			local abs = pSortBtn.AbsolutePosition
			local sz = pSortBtn.AbsoluteSize
			sortPop.Position = UDim2.fromOffset(abs.X / s, abs.Y / s + sz.Y / s + 5)
			sortPop.Visible = true
		else
			sortPop.Visible = false
		end
	end)
	maid:Connect(pSearchBox:GetPropertyChangedSignal("Text"), function()
		rebuildPresetsList()
	end)
	maid:Connect(pImportBtn.MouseButton1Click, function()
		local ok, res = config:Import(pImportBox.Text)
		if ok then
			pImportBox.Text = ""
			syncSelectorWidth()
			rebuildPresetsList()
		end
		if ctx.Notifications then
			ctx.Notifications:Notify({
				Title = "Presets",
				Content = ok and ("Imported '" .. tostring(res.name) .. "'") or tostring(res),
				Type = ok and "Success" or "Danger",
				Duration = 2.5,
			})
		end
	end)

	input:RegisterPopup({
		IsOpen = function()
			return configPill.Open
		end,
		Close = closePresetsPop,
	})

	maid:Connect(cfgSelectBtn.MouseButton1Click, function()
		if configPill.Open then
			closePresetsPop()
			return
		end
		input:CloseAllPopups()
		configPill.Open = true
		rebuildPresetsList()
		local s = math.max(theme:GetScale(), 0.01)
		local abs = cfgComboFrame.AbsolutePosition
		local sz = cfgComboFrame.AbsoluteSize
		local ax, ay = abs.X / s, abs.Y / s
		local ah = sz.Y / s
		presetsPop.Position = UDim2.fromOffset(ax, ay + ah + 2)
		presetsPop.Visible = true
		input:SyncBackdrop()
		local info = TweenInfo.new(0.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)
		utils.Tween(presetsPop, info, { Position = UDim2.fromOffset(ax, ay + ah + 5) })
		utils.Tween(configPill.Arrow, info, { Rotation = 180 })
		utils.Tween(cfgSelectBtn, info, { BackgroundTransparency = 1 - theme:GetAlpha("SidebarActive") * 0.2 })
	end)

	if config.OnPresetsChanged then
		config:OnPresetsChanged(function()
			syncSelectorWidth()
			if configPill.Open then
				rebuildPresetsList()
			end
		end)
	end

	maid:Connect(saveBtn.MouseEnter, function()
		utils.Tween(saveBtn, TweenInfo.new(0.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
			BackgroundTransparency = theme:GetTransparency("ControlHover"),
		})
	end)
	maid:Connect(saveBtn.MouseLeave, function()
		utils.Tween(saveBtn, TweenInfo.new(0.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
			BackgroundTransparency = 1,
		})
	end)
	maid:Connect(saveBtn.MouseButton1Click, function()
		local active = config.GetActivePreset and config:GetActivePreset() or nil
		local target = active and active.id or activeCfgName
		local ok, res = config:Save(target)
		if ok then
			triggerSaveCheckFade(saveIco, checkIco)
			syncSelectorWidth()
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

	local function rebuildSearchResults()
		for _, ch in ipairs(searchResultsScroll:GetChildren()) do
			if ch:IsA("Frame") then
				ch:Destroy()
			end
		end
		local q = string.lower((searchInput.Text or ""):gsub("^%s+", ""):gsub("%s+$", ""))
		if q == "" then
			searchDiv.Visible = false
			searchResultsScroll.Size = UDim2.new(1, 0, 0, 0)
			return 0
		end

		local groups = {}
		for _, tab in ipairs(self.Tabs) do
			for _, sec in ipairs(tab.Sections) do
				local matchedRows = {}
				for _, rEntry in ipairs(sec._rows) do
					local hitRow = string.find(string.lower(rEntry.Label), q, 1, true)
						or string.find(string.lower(sec.Title), q, 1, true)
						or string.find(string.lower(tab.Name), q, 1, true)
					if hitRow then
						table.insert(matchedRows, rEntry)
					end
				end
				if #matchedRows > 0 then
					table.insert(groups, {
						Title = string.upper(tab.Name .. " / " .. sec.Title),
						Tab = tab,
						Rows = matchedRows,
					})
					if #groups >= 6 then
						break
					end
				end
			end
			if #groups >= 6 then
				break
			end
		end

		if #groups == 0 then
			searchDiv.Visible = false
			searchResultsScroll.Size = UDim2.new(1, 0, 0, 0)
			return 0
		end

		searchDiv.Visible = true
		local contentH = 20
		for gIdx, grp in ipairs(groups) do
			local gWrap = utils.Create("Frame", {
				Size = UDim2.new(1, 0, 0, 15 + 14 + #grp.Rows * 37),
				BackgroundTransparency = 1,
				LayoutOrder = gIdx,
				ZIndex = 232,
				Parent = searchResultsScroll,
			})
			local gTitle = utils.Create("TextLabel", {
				Position = UDim2.fromOffset(14, 0),
				Size = UDim2.new(1, -28, 0, 10),
				BackgroundTransparency = 1,
				Font = theme.RegularFont,
				TextSize = theme.HeadingSize,
				Text = grp.Title,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 233,
				Parent = gWrap,
			})
			theme:Bind(gTitle, "TextColor3", "TextMuted")

			local gCard = utils.Create("Frame", {
				Position = UDim2.fromOffset(0, 15),
				Size = UDim2.new(1, 0, 0, 14 + #grp.Rows * 37),
				BackgroundTransparency = theme:GetTransparency("GroupBg"),
				BorderSizePixel = 0,
				ClipsDescendants = true,
				ZIndex = 232,
				Parent = gWrap,
			})
			utils.AddCorner(gCard, 15)
			theme:Bind(gCard, "BackgroundColor3", "GroupBg")
			local gcStroke = utils.AddStroke(gCard, theme:Get("WindowBorder"), 1, theme:GetTransparency("WindowBorder"))
			theme:Bind(gcStroke, "Color", "WindowBorder")
			theme:BindTransparency(gcStroke, "Transparency", "WindowBorder")

			for rIdx, rEntry in ipairs(grp.Rows) do
				local ry = 7 + (rIdx - 1) * 37
				if rIdx > 1 then
					local rDiv = utils.Create("Frame", {
						Position = UDim2.fromOffset(14, ry),
						Size = UDim2.new(1, -28, 0, 1),
						BackgroundTransparency = theme:GetTransparency("Divider"),
						BorderSizePixel = 0,
						ZIndex = 233,
						Parent = gCard,
					})
					theme:Bind(rDiv, "BackgroundColor3", "Divider")
					theme:BindTransparency(rDiv, "BackgroundTransparency", "Divider")
				end
				local rBtn = utils.Create("TextButton", {
					Position = UDim2.fromOffset(0, ry),
					Size = UDim2.new(1, 0, 0, 37),
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					AutoButtonColor = false,
					Text = "",
					ZIndex = 233,
					Parent = gCard,
				})
				theme:Bind(rBtn, "BackgroundColor3", "SidebarActive")
				local rLbl = utils.Create("TextLabel", {
					Position = UDim2.fromOffset(14, 0),
					Size = UDim2.new(1, -48, 1, 0),
					BackgroundTransparency = 1,
					Font = theme.RegularFont,
					TextSize = theme.TextSize,
					Text = rEntry.Label,
					TextXAlignment = Enum.TextXAlignment.Left,
					ZIndex = 234,
					Parent = rBtn,
				})
				theme:Bind(rLbl, "TextColor3", "TextRow")
				local rJump = utils.Create("ImageLabel", {
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, -14, 0.5, 0),
					Size = UDim2.fromOffset(12, 12),
					BackgroundTransparency = 1,
					ZIndex = 234,
					Parent = rBtn,
				})
				bindIcon(ctx, rJump, "chevron-right")
				theme:Bind(rJump, "ImageColor3", "TextMuted")
				maid:Connect(rBtn.MouseEnter, function()
					utils.Tween(rBtn, TweenInfo.new(0.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
						BackgroundTransparency = 1 - theme:GetAlpha("SidebarActive") * 0.15,
					})
				end)
				maid:Connect(rBtn.MouseLeave, function()
					utils.Tween(rBtn, TweenInfo.new(0.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
						BackgroundTransparency = 1,
					})
				end)
				maid:Connect(rBtn.MouseButton1Click, function()
					grp.Tab:Select()
					self._searchOpen = false
					searchInput.Text = ""
					searchBoxFrame.Visible = false
					self:_applySearchFilter("")
				end)
			end
			contentH += 15 + 14 + #grp.Rows * 37
			if gIdx < #groups then
				contentH += 15
			end
		end

		local resH = math.min(contentH, 450)
		searchResultsScroll.Size = UDim2.new(1, 0, 0, resH)
		return resH + 1
	end

	local function closeMainSearch()
		if not self._searchOpen then
			return
		end
		self._searchOpen = false
		searchInput.Text = ""
		searchDiv.Visible = false
		searchResultsScroll.Size = UDim2.new(1, 0, 0, 0)
		local info = TweenInfo.new(0.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)
		local tw = utils.Tween(searchBoxFrame, info, {
			Size = UDim2.fromOffset(contentWidth - 20, searchInputH),
			BackgroundTransparency = 1,
		})
		utils.Tween(searchStroke, info, { Transparency = 1 })
		utils.Tween(searchBtnIcon, info, { ImageColor3 = theme:Get("TextSecondary") })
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

	local function openMainSearch()
		if self._searchOpen then
			closeMainSearch()
			return
		end
		input:CloseAllPopups()
		self._searchOpen = true
		searchBoxFrame.Size = UDim2.fromOffset(contentWidth - 20, searchInputH)
		searchBoxFrame.BackgroundTransparency = 1
		searchStroke.Transparency = 1
		searchBoxFrame.Visible = true
		local resExtra = rebuildSearchResults()
		local info = TweenInfo.new(0.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)
		utils.Tween(searchBoxFrame, info, {
			Size = UDim2.fromOffset(contentWidth - 20, searchInputH + resExtra),
			BackgroundTransparency = 0.05,
		})
		utils.Tween(searchStroke, info, { Transparency = theme:GetTransparency("WindowBorder") })
		utils.Tween(searchBtnIcon, info, { ImageColor3 = theme:Get("Accent") })
		searchInput:CaptureFocus()
	end

	maid:Connect(searchToggleBtn.MouseEnter, function()
		utils.Tween(searchToggleBtn, TweenInfo.new(0.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
			BackgroundTransparency = theme:GetTransparency("ControlHover"),
		})
		utils.Tween(searchBtnIcon, TweenInfo.new(0.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), { ImageColor3 = theme:Get("TextPrimary") })
	end)
	maid:Connect(searchToggleBtn.MouseLeave, function()
		utils.Tween(searchToggleBtn, TweenInfo.new(0.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
			BackgroundTransparency = 1,
		})
		if not self._searchOpen then
			utils.Tween(searchBtnIcon, TweenInfo.new(0.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), { ImageColor3 = theme:Get("TextSecondary") })
		end
	end)
	maid:Connect(searchToggleBtn.MouseButton1Click, openMainSearch)
	maid:Connect(searchCloseBtn.MouseButton1Click, closeMainSearch)
	maid:Connect(searchInput:GetPropertyChangedSignal("Text"), function()
		if self._searchOpen then
			local resExtra = rebuildSearchResults()
			utils.Tween(searchBoxFrame, TweenInfo.new(0.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
				Size = UDim2.fromOffset(contentWidth - 20, searchInputH + resExtra),
			})
		end
		self:_applySearchFilter(searchInput.Text)
	end)

	local userPopup = utils.Create("Frame", {
		Name = "UserInfoPopup",
		Size = UDim2.fromOffset(230, 360),
		BackgroundTransparency = theme:GetTransparency("PopupBg"),
		BorderSizePixel = 0,
		Visible = false,
		ClipsDescendants = true,
		ZIndex = 222,
		Parent = popupLayer,
	})
	utils.AddCorner(userPopup, 15)
	local upStroke = utils.AddStroke(userPopup, theme:Get("WindowBorder"), 1, theme:GetTransparency("WindowBorder"))
	theme:Bind(upStroke, "Color", "WindowBorder")
	theme:BindTransparency(upStroke, "Transparency", "WindowBorder")
	theme:Bind(userPopup, "BackgroundColor3", "PopupBg")
	theme:BindTransparency(userPopup, "BackgroundTransparency", "PopupBg")
	self:AddPopupShadow(userPopup, 15, 221)

	local upScroll = utils.Create("ScrollingFrame", {
		Name = "UserInfoScroll",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 2,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ZIndex = 223,
		Parent = userPopup,
	})
	theme:Bind(upScroll, "ScrollBarImageColor3", "TextMuted")
	utils.Create("UIPadding", {
		PaddingTop = UDim.new(0, 7),
		PaddingBottom = UDim.new(0, 7),
		PaddingLeft = UDim.new(0, 7),
		PaddingRight = UDim.new(0, 7),
		Parent = upScroll,
	})
	local upList = utils.Create("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 0),
		Parent = upScroll,
	})

	local function getUserPopupHeight()
		local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
		local s = math.max(theme:GetScale(), 0.01)
		local fullH = math.max(120, math.ceil(upList.AbsoluteContentSize.Y) + 14)
		return math.min(fullH, math.max(120, vp.Y / s - 20)), fullH
	end
	local function syncUserPopupSize()
		local clampedH = getUserPopupHeight()
		userPopup.Size = UDim2.fromOffset(230, clampedH)
	end
	maid:Connect(upList:GetPropertyChangedSignal("AbsoluteContentSize"), syncUserPopupSize)

	local function addPopupDivider(order)
		local wrap = utils.Create("Frame", {
			Size = UDim2.new(1, 0, 0, 7),
			BackgroundTransparency = 1,
			LayoutOrder = order,
			ZIndex = 223,
			Parent = upScroll,
		})
		local line = utils.Create("Frame", {
			Position = UDim2.fromOffset(12, 3),
			Size = UDim2.new(1, -24, 0, 1),
			BackgroundTransparency = theme:GetTransparency("Divider"),
			BorderSizePixel = 0,
			ZIndex = 223,
			Parent = wrap,
		})
		theme:Bind(line, "BackgroundColor3", "Divider")
		theme:BindTransparency(line, "BackgroundTransparency", "Divider")
		return wrap
	end

	local upHeaderWrap = utils.Create("Frame", {
		Size = UDim2.new(1, 0, 0, 62),
		BackgroundTransparency = 1,
		LayoutOrder = 1,
		ZIndex = 223,
		Parent = upScroll,
	})

	local upAvatar = utils.Create("ImageLabel", {
		Position = UDim2.fromOffset(12, 7),
		Size = UDim2.fromOffset(40, 40),
		BorderSizePixel = 0,
		ScaleType = Enum.ScaleType.Crop,
		ZIndex = 223,
		Parent = upHeaderWrap,
	})
	utils.AddCorner(upAvatar, 999)
	theme:Bind(upAvatar, "BackgroundColor3", "BadgeBg")
	if lp then
		upAvatar.Image = avatarImg.Image
	else
		bindIcon(ctx, upAvatar, "user")
	end

	local upHeader = utils.Create("TextLabel", {
		Position = UDim2.fromOffset(62, 7),
		Size = UDim2.new(1, -74, 0, 17),
		BackgroundTransparency = 1,
		Font = theme.BoldFont,
		TextSize = 13,
		Text = username,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 223,
		Parent = upHeaderWrap,
	})
	theme:Bind(upHeader, "TextColor3", "TextPrimary")

	local upSubHeader = utils.Create("TextLabel", {
		Position = UDim2.fromOffset(62, 24),
		Size = UDim2.new(1, -74, 0, 16),
		BackgroundTransparency = 1,
		Font = theme.RegularFont,
		TextSize = 12,
		Text = "Till: " .. initialDateSub,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 223,
		Parent = upHeaderWrap,
	})
	theme:Bind(upSubHeader, "TextColor3", "TextRow")

	local renewTextW = math.ceil(utils.GetTextBounds("Renew", 12, theme.BoldFont, 120).X)
	local renewBtn = utils.Create("TextButton", {
		Position = UDim2.fromOffset(56, 40),
		Size = UDim2.fromOffset(renewTextW + 12, 17),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Font = theme.BoldFont,
		TextSize = 12,
		Text = "Renew",
		TextTransparency = 0.44,
		ZIndex = 224,
		Parent = upHeaderWrap,
	})
	utils.AddCorner(renewBtn, 6)
	theme:Bind(renewBtn, "BackgroundColor3", "SidebarActive")
	theme:Bind(renewBtn, "TextColor3", "Accent")
	maid:Connect(renewBtn.MouseEnter, function()
		local info = TweenInfo.new(0.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)
		utils.Tween(renewBtn, info, { BackgroundTransparency = 0.6, TextTransparency = 0.2 })
	end)
	maid:Connect(renewBtn.MouseLeave, function()
		local info = TweenInfo.new(0.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)
		utils.Tween(renewBtn, info, { BackgroundTransparency = 1, TextTransparency = 0.44 })
	end)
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

	addPopupDivider(2)

	local styleSection = utils.Create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = 3,
		ZIndex = 223,
		Parent = upScroll,
	})
	utils.Create("UIPadding", {
		PaddingTop = UDim.new(0, 3),
		PaddingBottom = UDim.new(0, 4),
		PaddingLeft = UDim.new(0, 7),
		PaddingRight = UDim.new(0, 7),
		Parent = styleSection,
	})
	utils.Create("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 5),
		Parent = styleSection,
	})

	local upThemeTitle = utils.Create("TextLabel", {
		Size = UDim2.new(1, 0, 0, 13),
		BackgroundTransparency = 1,
		Font = theme.RegularFont,
		TextSize = theme.HeadingSize,
		Text = "STYLE",
		TextXAlignment = Enum.TextXAlignment.Left,
		LayoutOrder = 1,
		ZIndex = 223,
		Parent = styleSection,
	})
	theme:Bind(upThemeTitle, "TextColor3", "TextMuted")

	local stylePillsRow = utils.Create("Frame", {
		Size = UDim2.new(1, 0, 0, 25),
		BackgroundTransparency = 1,
		LayoutOrder = 2,
		ZIndex = 223,
		Parent = styleSection,
	})
	local darkPill = utils.Create("TextButton", {
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.fromOffset(98, 25),
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Font = theme.RegularFont,
		TextSize = theme.SmallTextSize,
		Text = "Dark",
		ZIndex = 224,
		Parent = stylePillsRow,
	})
	utils.AddCorner(darkPill, 6)

	local lightPill = utils.Create("TextButton", {
		Position = UDim2.fromOffset(104, 0),
		Size = UDim2.fromOffset(98, 25),
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Font = theme.RegularFont,
		TextSize = theme.SmallTextSize,
		Text = "Light",
		ZIndex = 224,
		Parent = stylePillsRow,
	})
	utils.AddCorner(lightPill, 6)

	local upColorTitle = utils.Create("TextLabel", {
		Size = UDim2.new(1, 0, 0, 13),
		BackgroundTransparency = 1,
		Font = theme.RegularFont,
		TextSize = theme.HeadingSize,
		Text = "ACCENT COLOR",
		TextXAlignment = Enum.TextXAlignment.Left,
		LayoutOrder = 3,
		ZIndex = 223,
		Parent = styleSection,
	})
	theme:Bind(upColorTitle, "TextColor3", "TextMuted")

	local swatchRow = utils.Create("Frame", {
		Size = UDim2.new(1, 0, 0, 22),
		BackgroundTransparency = 1,
		LayoutOrder = 4,
		ZIndex = 223,
		Parent = styleSection,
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

	addPopupDivider(4)

	local badgeSection = utils.Create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = 5,
		ZIndex = 223,
		Parent = upScroll,
	})
	utils.Create("UIPadding", {
		PaddingTop = UDim.new(0, 3),
		PaddingBottom = UDim.new(0, 4),
		PaddingLeft = UDim.new(0, 7),
		PaddingRight = UDim.new(0, 7),
		Parent = badgeSection,
	})
	utils.Create("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 5),
		Parent = badgeSection,
	})

	local badgeHeadRow = utils.Create("Frame", {
		Size = UDim2.new(1, 0, 0, 18),
		BackgroundTransparency = 1,
		LayoutOrder = 1,
		ZIndex = 223,
		Parent = badgeSection,
	})
	local badgeTitle = utils.Create("TextLabel", {
		Size = UDim2.fromOffset(80, 18),
		BackgroundTransparency = 1,
		Font = theme.RegularFont,
		TextSize = theme.HeadingSize,
		Text = "BADGE",
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 223,
		Parent = badgeHeadRow,
	})
	theme:Bind(badgeTitle, "TextColor3", "TextMuted")

	local badgeResetBtn = utils.Create("TextButton", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -38, 0.5, 0),
		Size = UDim2.fromOffset(42, 16),
		BackgroundTransparency = theme:GetTransparency("ControlBg"),
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Font = theme.Font,
		TextSize = 10,
		Text = "Reset",
		ZIndex = 224,
		Parent = badgeHeadRow,
	})
	utils.AddCorner(badgeResetBtn, 4)
	theme:Bind(badgeResetBtn, "BackgroundColor3", "ControlBg")
	theme:BindTransparency(badgeResetBtn, "BackgroundTransparency", "ControlBg")
	theme:Bind(badgeResetBtn, "TextColor3", "TextRow")
	maid:Connect(badgeResetBtn.MouseButton1Click, function()
		theme:ResetBadge()
	end)

	local badgeVisTrack = utils.Create("TextButton", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(32, 18),
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = "",
		ZIndex = 224,
		Parent = badgeHeadRow,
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

	local badgeTextRow = utils.Create("Frame", {
		Size = UDim2.new(1, 0, 0, 24),
		BackgroundTransparency = 1,
		LayoutOrder = 2,
		ZIndex = 223,
		Parent = badgeSection,
	})
	local badgeBox = utils.Create("TextBox", {
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.fromOffset(74, 24),
		BackgroundTransparency = theme:GetTransparency("ControlBg"),
		BorderSizePixel = 0,
		Font = theme.BoldFont,
		TextSize = 12,
		Text = initBadge.Text,
		PlaceholderText = "Badge",
		ClearTextOnFocus = false,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 224,
		Parent = badgeTextRow,
	})
	utils.AddCorner(badgeBox, 6)
	theme:Bind(badgeBox, "BackgroundColor3", "ControlBg")
	theme:BindTransparency(badgeBox, "BackgroundTransparency", "ControlBg")
	theme:Bind(badgeBox, "TextColor3", "TextPrimary")

	local aboutBox = utils.Create("TextBox", {
		Position = UDim2.fromOffset(80, 0),
		Size = UDim2.fromOffset(122, 24),
		BackgroundTransparency = theme:GetTransparency("ControlBg"),
		BorderSizePixel = 0,
		Font = theme.Font,
		TextSize = 11,
		Text = initBadge.AboutText,
		PlaceholderText = "About text...",
		ClearTextOnFocus = false,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 224,
		Parent = badgeTextRow,
	})
	utils.AddCorner(aboutBox, 6)
	utils.AddPadding(aboutBox, 0, 6, 0, 6)
	theme:Bind(aboutBox, "BackgroundColor3", "ControlBg")
	theme:BindTransparency(aboutBox, "BackgroundTransparency", "ControlBg")
	theme:Bind(aboutBox, "TextColor3", "TextPrimary")
	theme:Bind(aboutBox, "PlaceholderColor3", "TextMuted")

	local function addBadgeColorRow(order, labelText, fieldKey, swatches)
		local row = utils.Create("Frame", {
			Size = UDim2.new(1, 0, 0, 18),
			BackgroundTransparency = 1,
			LayoutOrder = order,
			ZIndex = 223,
			Parent = badgeSection,
		})
		local lbl = utils.Create("TextLabel", {
			Size = UDim2.fromOffset(44, 18),
			BackgroundTransparency = 1,
			Font = theme.Font,
			TextSize = 11,
			Text = labelText,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 224,
			Parent = row,
		})
		theme:Bind(lbl, "TextColor3", "TextSecondary")

		for idx, col in ipairs(swatches) do
			local sw = utils.Create("TextButton", {
				Position = UDim2.fromOffset(46 + (idx - 1) * 22, 1),
				Size = UDim2.fromOffset(16, 16),
				BackgroundColor3 = col,
				BorderSizePixel = 0,
				AutoButtonColor = false,
				Text = "",
				ZIndex = 224,
				Parent = row,
			})
			utils.AddCorner(sw, 4)
			utils.AddStroke(sw, Color3.new(1, 1, 1), 1, 0.72)
			maid:Connect(sw.MouseButton1Click, function()
				theme:SetBadge({ [fieldKey] = col })
			end)
		end

		local clearBtn = utils.Create("TextButton", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, 0, 0.5, 0),
			Size = UDim2.fromOffset(38, 16),
			BackgroundTransparency = theme:GetTransparency("ControlBg"),
			BorderSizePixel = 0,
			AutoButtonColor = false,
			Font = theme.Font,
			TextSize = 10,
			Text = "Theme",
			ZIndex = 224,
			Parent = row,
		})
		utils.AddCorner(clearBtn, 4)
		theme:Bind(clearBtn, "BackgroundColor3", "ControlBg")
		theme:BindTransparency(clearBtn, "BackgroundTransparency", "ControlBg")
		theme:Bind(clearBtn, "TextColor3", "TextMuted")
		maid:Connect(clearBtn.MouseButton1Click, function()
			theme:SetBadge({ [fieldKey] = false })
		end)
	end

	addBadgeColorRow(3, "Bg", "BgColor", {
		Color3.fromRGB(7, 17, 31),
		Color3.fromRGB(24, 24, 34),
		Color3.fromRGB(16, 42, 82),
		Color3.fromRGB(38, 20, 56),
	})
	addBadgeColorRow(4, "Text", "TextColor", {
		Color3.fromRGB(242, 242, 242),
		Color3.fromRGB(79, 125, 255),
		Color3.fromRGB(56, 211, 126),
		Color3.fromRGB(246, 180, 68),
	})
	addBadgeColorRow(5, "Accent", "AccentColor", {
		Color3.fromRGB(79, 125, 255),
		Color3.fromRGB(3, 168, 245),
		Color3.fromRGB(124, 92, 255),
		Color3.fromRGB(219, 99, 97),
	})

	maid:Connect(badgeBox.FocusLost, function()
		theme:SetBadge({ Text = badgeBox.Text })
	end)
	maid:Connect(aboutBox.FocusLost, function()
		theme:SetBadge({ AboutText = aboutBox.Text })
	end)
	maid:Connect(badgeVisTrack.MouseButton1Click, function()
		local cur = theme:GetBadge()
		theme:SetBadge({ Visible = not cur.Visible })
	end)

	addPopupDivider(6)

	local menuScaleOptions = theme.MenuScalePresets
	local menuScaleIdx = theme:GetMenuScaleIndex() + 1

	local scaleRow = utils.Create("Frame", {
		Size = UDim2.new(1, 0, 0, 28),
		BackgroundTransparency = 1,
		LayoutOrder = 7,
		ZIndex = 223,
		Parent = upScroll,
	})
	utils.Create("UIPadding", {
		PaddingLeft = UDim.new(0, 7),
		PaddingRight = UDim.new(0, 7),
		Parent = scaleRow,
	})
	local scaleLbl = utils.Create("TextLabel", {
		Size = UDim2.new(1, -72, 1, 0),
		BackgroundTransparency = 1,
		Font = theme.RegularFont,
		TextSize = 13,
		Text = "Menu Scale",
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 224,
		Parent = scaleRow,
	})
	theme:Bind(scaleLbl, "TextColor3", "TextRow")

	local scalePill = utils.Create("TextButton", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(64, 22),
		BackgroundTransparency = theme:GetTransparency("ControlBg"),
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Font = theme.Font,
		TextSize = 12,
		Text = menuScaleOptions[menuScaleIdx].Label,
		ZIndex = 224,
		Parent = scaleRow,
	})
	utils.AddCorner(scalePill, 6)
	theme:Bind(scalePill, "BackgroundColor3", "ControlBg")
	theme:BindTransparency(scalePill, "BackgroundTransparency", "ControlBg")
	theme:Bind(scalePill, "TextColor3", "TextPrimary")
	maid:Connect(scalePill.MouseButton1Click, function()
		local nextIdx = (theme:GetMenuScaleIndex() + 1) % #menuScaleOptions
		theme:SetMenuScaleIndex(nextIdx)
		menuScaleIdx = nextIdx + 1
		scalePill.Text = menuScaleOptions[menuScaleIdx].Label
	end)

	local windowsScaleOptions = theme.WindowsScalePresets
	local winScaleIdx = theme:GetWindowsScaleIndex() + 1

	local winScaleRow = utils.Create("Frame", {
		Size = UDim2.new(1, 0, 0, 28),
		BackgroundTransparency = 1,
		LayoutOrder = 8,
		ZIndex = 223,
		Parent = upScroll,
	})
	utils.Create("UIPadding", {
		PaddingLeft = UDim.new(0, 7),
		PaddingRight = UDim.new(0, 7),
		Parent = winScaleRow,
	})
	local winScaleLbl = utils.Create("TextLabel", {
		Size = UDim2.new(1, -72, 1, 0),
		BackgroundTransparency = 1,
		Font = theme.RegularFont,
		TextSize = 13,
		Text = "Windows Scale",
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 224,
		Parent = winScaleRow,
	})
	theme:Bind(winScaleLbl, "TextColor3", "TextRow")

	local winScalePill = utils.Create("TextButton", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(64, 22),
		BackgroundTransparency = theme:GetTransparency("ControlBg"),
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Font = theme.Font,
		TextSize = 12,
		Text = windowsScaleOptions[winScaleIdx].Label,
		ZIndex = 224,
		Parent = winScaleRow,
	})
	utils.AddCorner(winScalePill, 6)
	theme:Bind(winScalePill, "BackgroundColor3", "ControlBg")
	theme:BindTransparency(winScalePill, "BackgroundTransparency", "ControlBg")
	theme:Bind(winScalePill, "TextColor3", "TextPrimary")
	maid:Connect(winScalePill.MouseButton1Click, function()
		local nextIdx = (theme:GetWindowsScaleIndex() + 1) % #windowsScaleOptions
		theme:SetWindowsScaleIndex(nextIdx)
		winScaleIdx = nextIdx + 1
		winScalePill.Text = windowsScaleOptions[winScaleIdx].Label
	end)

	addPopupDivider(9)

	local syncRow = utils.Create("Frame", {
		Size = UDim2.new(1, 0, 0, 30),
		BackgroundTransparency = 1,
		LayoutOrder = 10,
		ZIndex = 223,
		Parent = upScroll,
	})
	utils.Create("UIPadding", {
		PaddingLeft = UDim.new(0, 7),
		PaddingRight = UDim.new(0, 7),
		Parent = syncRow,
	})
	local syncLbl = utils.Create("TextLabel", {
		Size = UDim2.new(1, -40, 1, 0),
		BackgroundTransparency = 1,
		Font = theme.RegularFont,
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
		local info = TweenInfo.new(0.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)
		utils.Tween(syncTrack, info, { BackgroundColor3 = syncEnabled and theme:Get("SwitchOn") or theme:Get("SwitchOff") })
		utils.Tween(syncKnob, info, {
			Position = syncEnabled and UDim2.new(0, 16, 0.5, 0) or UDim2.new(0, 2, 0.5, 0),
			BackgroundColor3 = syncEnabled and theme:Get("SwitchKnobOn") or theme:Get("SwitchKnobOff"),
		})
	end)

	addPopupDivider(11)

	local footerRow = utils.Create("Frame", {
		Size = UDim2.new(1, 0, 0, 30),
		BackgroundTransparency = 1,
		LayoutOrder = 12,
		ZIndex = 223,
		Parent = upScroll,
	})
	utils.Create("UIPadding", {
		PaddingTop = UDim.new(0, 2),
		PaddingLeft = UDim.new(0, 7),
		PaddingRight = UDim.new(0, 7),
		Parent = footerRow,
	})

	local aboutModal = utils.Create("TextButton", {
		Name = "AboutOverlay",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = theme:GetTransparency("ContentBg", 0.85),
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = "",
		Visible = false,
		ZIndex = 240,
		Parent = outerFrame,
	})
	utils.AddCorner(aboutModal, 16)
	theme:Bind(aboutModal, "BackgroundColor3", "ContentBg")
	theme:BindTransparency(aboutModal, "BackgroundTransparency", "ContentBg", 0.85)

	local aboutLogoBox = utils.Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 111),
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
		Position = UDim2.new(0.5, 0, 0, 174),
		Size = UDim2.fromOffset(152, 22),
		BackgroundTransparency = theme:GetTransparency("ControlBg"),
		BorderSizePixel = 0,
		Font = theme.RegularFont,
		TextSize = 13,
		Text = initBadge.AboutText,
		ZIndex = 241,
		Parent = aboutModal,
	})
	utils.AddCorner(aboutBadgePill, 6)
	theme:Bind(aboutBadgePill, "BackgroundColor3", "ControlBg")
	theme:BindTransparency(aboutBadgePill, "BackgroundTransparency", "ControlBg")
	theme:Bind(aboutBadgePill, "TextColor3", "TextPrimary")
	local aboutBadgeStroke = utils.AddStroke(aboutBadgePill, theme:Get("ControlBorder"), 1, theme:GetTransparency("ControlBorder"))
	theme:Bind(aboutBadgeStroke, "Color", "ControlBorder")
	theme:BindTransparency(aboutBadgeStroke, "Transparency", "ControlBorder")

	local function syncWindowBadges(bState)
		brandBadge.Visible = bState.Visible
		brandBadge.BackgroundColor3 = bState.BgColor
		badgeShadow.Text = bState.Text
		badgeShadow.TextColor3 = bState.AccentColor
		badgeFront.Text = bState.Text
		badgeFront.TextColor3 = bState.TextColor
		titleLabel.Position = UDim2.fromOffset(bState.Visible and 60 or 15, 13)
		titleLabel.Size = UDim2.fromOffset(bState.Visible and 105 or 150, 17)
		subtitleLabel.Position = UDim2.fromOffset(bState.Visible and 60 or 15, 32)
		subtitleLabel.Size = UDim2.fromOffset(bState.Visible and 105 or 150, 11)

		aboutLogoBox.Visible = bState.Visible
		aboutLogoBox.BackgroundColor3 = bState.BgColor
		aboutLogoShadow.Text = bState.Text
		aboutLogoShadow.TextColor3 = bState.AccentColor
		aboutLogoText.Text = bState.Text
		aboutLogoText.TextColor3 = bState.TextColor
		aboutBadgePill.Text = bState.AboutText
		local aboutPillW = math.max(96, math.ceil(utils.GetTextBounds(bState.AboutText, 13, theme.RegularFont, 320).X) + 16)
		aboutBadgePill.Size = UDim2.fromOffset(aboutPillW, 22)

		badgeBox.Text = bState.Text
		aboutBox.Text = bState.AboutText
		badgeVisTrack.BackgroundColor3 = bState.Visible and theme:Get("SwitchOn") or theme:Get("SwitchOff")
		badgeVisKnob.BackgroundColor3 = bState.Visible and theme:Get("SwitchKnobOn") or theme:Get("SwitchKnobOff")
		badgeVisKnob.Position = bState.Visible and UDim2.new(0, 16, 0.5, 0) or UDim2.new(0, 2, 0.5, 0)
	end
	syncWindowBadges(initBadge)
	theme:OnBadgeChanged(syncWindowBadges)

	local aboutPanel = utils.Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 211),
		Size = UDim2.fromOffset(300, 147),
		BackgroundTransparency = theme:GetTransparency("GroupBg"),
		BorderSizePixel = 0,
		ZIndex = 241,
		Parent = aboutModal,
	})
	utils.AddCorner(aboutPanel, 15)
	theme:Bind(aboutPanel, "BackgroundColor3", "GroupBg")
	theme:BindTransparency(aboutPanel, "BackgroundTransparency", "GroupBg")
	local aboutPanelStroke = utils.AddStroke(aboutPanel, theme:Get("WindowBorder"), 1, theme:GetTransparency("WindowBorder"))
	theme:Bind(aboutPanelStroke, "Color", "WindowBorder")
	theme:BindTransparency(aboutPanelStroke, "Transparency", "WindowBorder")

	local function addAboutRow(parentPanel, yPos, k, v, hasLine, valColorKey)
		local hasVal = v ~= nil and v ~= ""
		local kl = utils.Create("TextLabel", {
			Position = UDim2.fromOffset(14, yPos),
			Size = UDim2.fromOffset(hasVal and 120 or 272, 22),
			BackgroundTransparency = 1,
			Font = theme.RegularFont,
			TextSize = 13,
			Text = k,
			TextXAlignment = hasVal and Enum.TextXAlignment.Left or Enum.TextXAlignment.Center,
			ZIndex = 242,
			Parent = parentPanel,
		})
		theme:Bind(kl, "TextColor3", hasVal and "TextPrimary" or "TextMuted")
		local vl = utils.Create("TextLabel", {
			Position = UDim2.fromOffset(134, yPos),
			Size = UDim2.fromOffset(152, 22),
			BackgroundTransparency = 1,
			Font = theme.RegularFont,
			TextSize = 13,
			Text = tostring(v or ""),
			TextTruncate = Enum.TextTruncate.AtEnd,
			TextXAlignment = Enum.TextXAlignment.Right,
			Visible = hasVal,
			ZIndex = 242,
			Parent = parentPanel,
		})
		theme:Bind(vl, "TextColor3", valColorKey or "Accent")
		if hasLine then
			local sep = utils.Create("Frame", {
				Position = UDim2.fromOffset(14, yPos + 29),
				Size = UDim2.new(1, -28, 0, 1),
				BackgroundTransparency = theme:GetTransparency("Divider"),
				BorderSizePixel = 0,
				ZIndex = 242,
				Parent = parentPanel,
			})
			theme:Bind(sep, "BackgroundColor3", "Divider")
			theme:BindTransparency(sep, "BackgroundTransparency", "Divider")
		end
		return vl
	end
	local aboutUserVal = addAboutRow(aboutPanel, 7, "Username", username, true, "Accent")
	addAboutRow(aboutPanel, 44, "Branch", aboutBranch, true, "Accent")
	addAboutRow(aboutPanel, 81, "Updated", aboutUpdated, true, "Accent")
	local aboutExpVal = addAboutRow(aboutPanel, 118, "Expires On", initialDateSub, false, "Accent")

	local aboutLinks = utils.Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 375),
		Size = UDim2.fromOffset(300, 73),
		BackgroundTransparency = theme:GetTransparency("GroupBg"),
		BorderSizePixel = 0,
		ZIndex = 241,
		Parent = aboutModal,
	})
	utils.AddCorner(aboutLinks, 15)
	theme:Bind(aboutLinks, "BackgroundColor3", "GroupBg")
	theme:BindTransparency(aboutLinks, "BackgroundTransparency", "GroupBg")
	local aboutLinksStroke = utils.AddStroke(aboutLinks, theme:Get("WindowBorder"), 1, theme:GetTransparency("WindowBorder"))
	theme:Bind(aboutLinksStroke, "Color", "WindowBorder")
	theme:BindTransparency(aboutLinksStroke, "Transparency", "WindowBorder")

	local aboutToggleKeyVal = addAboutRow(aboutLinks, 7, "Toggle Key", input:GetKeyName(toggleKey), true, "TextRow")
	addAboutRow(aboutLinks, 44, "Click anywhere to close", "", false, "TextRow")

	local aboutFooter = utils.Create("TextLabel", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 465),
		Size = UDim2.fromOffset(300, 18),
		BackgroundTransparency = 1,
		Font = theme.RegularFont,
		TextSize = 13,
		Text = aboutFooterText,
		ZIndex = 241,
		Parent = aboutModal,
	})
	theme:Bind(aboutFooter, "TextColor3", "TextRow")

	maid:Connect(aboutModal.MouseButton1Click, function()
		aboutModal.Visible = false
	end)

	local aboutMiniBtn = utils.Create("TextButton", {
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.fromOffset(98, 26),
		BackgroundTransparency = theme:GetTransparency("ControlBg"),
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Font = theme.Font,
		TextSize = 12,
		Text = "About",
		ZIndex = 224,
		Parent = footerRow,
	})
	utils.AddCorner(aboutMiniBtn, 6)
	theme:Bind(aboutMiniBtn, "BackgroundColor3", "ControlBg")
	theme:BindTransparency(aboutMiniBtn, "BackgroundTransparency", "ControlBg")
	theme:Bind(aboutMiniBtn, "TextColor3", "TextRow")

	local unloadMiniBtn = utils.Create("TextButton", {
		Position = UDim2.fromOffset(104, 0),
		Size = UDim2.fromOffset(98, 26),
		BackgroundTransparency = theme:GetTransparency("ControlBg"),
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Font = theme.Font,
		TextSize = 12,
		Text = "Unload UI",
		ZIndex = 224,
		Parent = footerRow,
	})
	utils.AddCorner(unloadMiniBtn, 6)
	theme:Bind(unloadMiniBtn, "BackgroundColor3", "ControlBg")
	theme:BindTransparency(unloadMiniBtn, "BackgroundTransparency", "ControlBg")
	theme:Bind(unloadMiniBtn, "TextColor3", "Danger")

	local function syncProfileDisplay()
		local p = self._profileState
		local fSub = formatSubscriptionText(p.SubscriptionEnd, os.time(), p.LifetimeText) or p.UserSub
		local dSub = formatProfileDate(p.SubscriptionEnd, p.UserSub)
		userLbl.Text = p.Username
		userSubLbl.Text = fSub
		upHeader.Text = p.Username
		upSubHeader.Text = "Till: " .. dSub
		aboutUserVal.Text = p.Username
		aboutExpVal.Text = dSub
	end
	self._syncProfile = syncProfileDisplay
	self._aboutToggleKeyVal = aboutToggleKeyVal

	local function refreshUserPopup()
		local isDark = theme.Mode == "Dark"
		local ctrlTrans = theme:GetTransparency("ControlBg")
		darkPill.BackgroundColor3 = isDark and theme:Get("Accent") or theme:Get("ControlBg")
		darkPill.BackgroundTransparency = isDark and 0 or ctrlTrans
		darkPill.TextColor3 = isDark and theme:Get("SwitchKnobOn") or theme:Get("TextRow")
		lightPill.BackgroundColor3 = (not isDark) and theme:Get("Accent") or theme:Get("ControlBg")
		lightPill.BackgroundTransparency = (not isDark) and 0 or ctrlTrans
		lightPill.TextColor3 = (not isDark) and theme:Get("SwitchKnobOn") or theme:Get("TextRow")
		menuScaleIdx = theme:GetMenuScaleIndex() + 1
		winScaleIdx = theme:GetWindowsScaleIndex() + 1
		scalePill.Text = menuScaleOptions[menuScaleIdx] and menuScaleOptions[menuScaleIdx].Label or (tostring(math.round(theme:GetScale() * 100)) .. "%")
		winScalePill.Text = windowsScaleOptions[winScaleIdx] and windowsScaleOptions[winScaleIdx].Label or (tostring(math.round(theme:GetWindowsScale() * 100)) .. "%")
		syncProfileDisplay()
	end
	refreshUserPopup()
	theme:OnChanged(refreshUserPopup)
	theme:OnScaleChanged(refreshUserPopup)
	theme:OnWindowsScaleChanged(refreshUserPopup)

	maid:Connect(darkPill.MouseButton1Click, function()
		theme:SetMode("Dark")
	end)
	maid:Connect(lightPill.MouseButton1Click, function()
		theme:SetMode("Light")
	end)
	maid:Connect(unloadMiniBtn.MouseButton1Click, function()
		self:Destroy()
	end)

	local userMenuOpen = false
	local profileHovered = false
	local function updateProfileHighlight()
		local sideA = theme:GetAlpha("SidebarActive")
		local targetAlpha = userMenuOpen and (1 - sideA * 0.4) or (profileHovered and (1 - sideA * 0.2) or 1)
		utils.Tween(profileCard, TweenInfo.new(0.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
			BackgroundTransparency = targetAlpha,
		})
	end

	local function closeUserMenu()
		if not userMenuOpen then
			return
		end
		userMenuOpen = false
		userPopup.Visible = false
		updateProfileHighlight()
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
		profileHovered = true
		updateProfileHighlight()
	end)
	maid:Connect(profileCard.MouseLeave, function()
		profileHovered = false
		updateProfileHighlight()
	end)
	maid:Connect(profileCard.MouseButton1Click, function()
		if userMenuOpen then
			closeUserMenu()
			return
		end
		input:CloseAllPopups()
		refreshUserPopup()
		syncWindowBadges(theme:GetBadge())
		syncUserPopupSize()
		userMenuOpen = true
		updateProfileHighlight()
		local s = math.max(theme:GetScale(), 0.01)
		local sideAbs = sidebar.AbsolutePosition
		local sideSize = sidebar.AbsoluteSize
		local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
		local popupH = userPopup.Size.Y.Offset
		local targetX = sideAbs.X / s + sideSize.X / s - 5
		local targetY = math.clamp(sideAbs.Y / s + sideSize.Y / s - popupH - 6, 10, math.max(10, vp.Y / s - popupH - 10))
		userPopup.Position = UDim2.fromOffset(targetX - 8, targetY)
		userPopup.Visible = true
		input:SyncBackdrop()
		utils.Tween(userPopup, TweenInfo.new(0.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
			Position = UDim2.fromOffset(targetX, targetY),
		})
	end)

	maid:Connect(searchInput:GetPropertyChangedSignal("Text"), function()
		self:_applySearchFilter(searchInput.Text)
	end)

	if initialVisible then
		outerFrame.Visible = true
		utils.Tween(outerFrame, TweenInfo.new(0.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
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

function Window:SetProfile(username, subText, subscriptionEnd)
	if username ~= nil then
		self._profileState.Username = tostring(username)
	end
	if subText ~= nil then
		self._profileState.UserSub = tostring(subText)
	end
	if subscriptionEnd ~= nil then
		self._profileState.SubscriptionEnd = tonumber(subscriptionEnd) or 0
	end
	if self._syncProfile then
		self._syncProfile()
	end
end

function Window:SetMenuBlur(state)
	local enabled = state == true
	self.MenuBlur = enabled
	if self._outerBlurSheen then
		self._outerBlurSheen.Enabled = enabled
	end
	if self._rightBlurSheen then
		self._rightBlurSheen.Enabled = enabled
	end
	if self.RightPane then
		self.Ctx.Theme:BindTransparency(self.RightPane, "BackgroundTransparency", "ContentBg", enabled and 0.7 or 0.85)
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
		utils.Tween(self.MainFrame, TweenInfo.new(0.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
			Size = self.FullSize,
		})
		if self.AutoUnlockMouse then
			self.Ctx.Input:SetMouseUnlocked(true)
		end
	else
		self.Ctx.Input:SetMouseUnlocked(false)
		local tw = utils.Tween(self.MainFrame, TweenInfo.new(0.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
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
		if self._aboutToggleKeyVal then
			self._aboutToggleKeyVal.Text = self.Ctx.Input:GetKeyName(keyCode)
		end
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

function Window:ExportPreset(nameOrId, oneTime)
	return self.Ctx.Config:Share(nameOrId, oneTime)
end

function Window:ImportPreset(code)
	return self.Ctx.Config:Import(code)
end

function Window:DuplicateConfig(nameOrId)
	return self.Ctx.Config:Duplicate(nameOrId)
end

function Window:RenameConfig(idOrName, newName)
	return self.Ctx.Config:Rename(idOrName, newName)
end

function Window:SetAutosave(enabled)
	return self.Ctx.Config:SetAutomatic(enabled)
end

function Window:SetSort(mode)
	return self.Ctx.Config:SetSort(mode)
end

return Window
