local Overlays = {}
Overlays.__index = Overlays

local function bindIcon(ctx, img, name)
	if ctx.Icons and ctx.Icons.Bind then
		ctx.Icons.Bind(img, name)
	elseif ctx.Icons and ctx.Icons.Get then
		img.Image = ctx.Icons.Get(name)
	end
end

function Overlays.New(ctx, window)
	local utils = ctx.Utils
	local theme = ctx.Theme
	local input = ctx.Input
	local maid = ctx.Maid

	local runService = utils.Services.RunService
	local players = utils.Services.Players

	local function attachOverlayShadow(targetFrame, radius, spread, alphaMult)
		local sp = spread or 18
		local multScale = alphaMult or 1
		local wrap = utils.Create("Frame", {
			Name = tostring(targetFrame.Name) .. "_Shadow",
			AnchorPoint = targetFrame.AnchorPoint,
			Position = targetFrame.Position,
			Size = targetFrame.Size,
			BackgroundTransparency = 1,
			Visible = targetFrame.Visible,
			ZIndex = math.max(1, targetFrame.ZIndex - 1),
			Parent = targetFrame.Parent,
		})
		if targetFrame.Parent == window.ScreenGui then
			local sc = utils.Create("UIScale", {
				Scale = theme:GetWindowsScale(),
				Parent = wrap,
			})
			theme:OnWindowsScaleChanged(function(ws)
				if sc.Parent then
					sc.Scale = ws
				end
			end)
		end
		local layers = sp >= 16 and { { sp, 0.14 }, { 10, 0.24 }, { 4, 0.36 } } or { { sp, 0.16 }, { 4, 0.30 } }
		for _, spec in ipairs(layers) do
			local half = math.floor(spec[1] * 0.5)
			local f = utils.Create("Frame", {
				Position = UDim2.fromOffset(-half, -half),
				Size = UDim2.new(1, spec[1], 1, spec[1]),
				BorderSizePixel = 0,
				ZIndex = wrap.ZIndex,
				Parent = wrap,
			})
			utils.AddCorner(f, radius + half)
			theme:Bind(f, "BackgroundColor3", "ShadowColor")
			theme:BindTransparency(f, "BackgroundTransparency", "ShadowColor", spec[2] * multScale)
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

	local watermark = utils.Create("Frame", {
		Name = "Watermark",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -5, 0, 5),
		Size = UDim2.fromOffset(290, 29),
		BackgroundTransparency = theme:GetTransparency("OverlayBg"),
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Visible = false,
		Active = true,
		ZIndex = 100,
		Parent = window.ScreenGui,
	})
	local wmCorner = utils.AddCorner(watermark, 14)
	theme:Bind(watermark, "BackgroundColor3", "OverlayBg")
	theme:BindTransparency(watermark, "BackgroundTransparency", "OverlayBg")
	local wmScale = utils.Create("UIScale", {
		Scale = theme:GetWindowsScale(),
		Parent = watermark,
	})
	attachOverlayShadow(watermark, 14, 18, 1)

	local wmInner = utils.Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 101,
		Parent = watermark,
	})
	local wmPad = utils.Create("UIPadding", {
		PaddingLeft = UDim.new(0, 10),
		PaddingRight = UDim.new(0, 10),
		Parent = wmInner,
	})
	local wmLayout = utils.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 11),
		Parent = wmInner,
	})

	local initBadge = theme:GetBadge()
	local wmBadge = utils.Create("Frame", {
		Size = UDim2.fromOffset(22, 20),
		BackgroundColor3 = initBadge.BgColor,
		BackgroundTransparency = initBadge.HasCustomBg and 0.15 or 1,
		BorderSizePixel = 0,
		Visible = initBadge.Visible,
		LayoutOrder = 1,
		ZIndex = 101,
		Parent = wmInner,
	})
	utils.AddCorner(wmBadge, 5)
	local wmBadgeShadow = utils.Create("TextLabel", {
		Position = UDim2.fromOffset(-1, 1),
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Font = theme.BoldFont,
		TextSize = 13,
		Text = initBadge.Text,
		TextColor3 = initBadge.AccentColor,
		ZIndex = 102,
		Parent = wmBadge,
	})
	local wmBadgeFront = utils.Create("TextLabel", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Font = theme.BoldFont,
		TextSize = 13,
		Text = initBadge.Text,
		TextColor3 = initBadge.TextColor,
		ZIndex = 103,
		Parent = wmBadge,
	})
	local function syncWmBadge(bState)
		wmBadge.Visible = bState.Visible
		wmBadge.BackgroundColor3 = bState.BgColor
		wmBadge.BackgroundTransparency = bState.HasCustomBg and 0.15 or 1
		wmBadgeShadow.Text = bState.Text
		wmBadgeFront.Text = bState.Text
		wmBadgeShadow.TextColor3 = bState.AccentColor
		wmBadgeFront.TextColor3 = bState.TextColor
		local tw = math.max(20, math.ceil(utils.GetTextBounds(bState.Text, 13, theme.BoldFont, 120).X) + (bState.HasCustomBg and 8 or 4))
		wmBadge.Size = UDim2.fromOffset(tw, 20)
	end
	syncWmBadge(initBadge)
	theme:OnBadgeChanged(syncWmBadge)

	local wmStatLabels = {}
	local function createStatPair(iconName, defaultText, order)
		local seg = utils.Create("Frame", {
			Size = UDim2.fromOffset(0, 22),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundTransparency = 1,
			LayoutOrder = order,
			ZIndex = 101,
			Parent = wmInner,
		})
		utils.Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 5),
			Parent = seg,
		})
		local ico = utils.Create("ImageLabel", {
			Size = UDim2.fromOffset(12, 12),
			BackgroundTransparency = 1,
			LayoutOrder = 1,
			ZIndex = 102,
			Parent = seg,
		})
		bindIcon(ctx, ico, iconName)
		theme:Bind(ico, "ImageColor3", "Accent")

		local lbl = utils.Create("TextLabel", {
			Size = UDim2.fromOffset(0, 20),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundTransparency = 1,
			Font = theme.Font,
			TextSize = theme.SmallTextSize,
			Text = defaultText,
			LayoutOrder = 2,
			ZIndex = 102,
			Parent = seg,
		})
		theme:Bind(lbl, "TextColor3", "TextSecondary")
		table.insert(wmStatLabels, lbl)
		return seg, lbl
	end

	local fpsSeg, fpsLbl = createStatPair("bar-chart-2", "60 FPS", 2)
	local userSeg, userLbl = createStatPair("user", "Player", 3)
	local timeSeg, timeLbl = createStatPair("clock", "00:00", 4)
	local customLbl = utils.Create("TextLabel", {
		Size = UDim2.fromOffset(0, 20),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		Font = theme.Font,
		TextSize = theme.SmallTextSize,
		Text = "",
		Visible = false,
		LayoutOrder = 5,
		ZIndex = 102,
		Parent = wmInner,
	})
	theme:Bind(customLbl, "TextColor3", "TextSecondary")
	table.insert(wmStatLabels, customLbl)
	utils.BindDrag(watermark, watermark, maid)

	local kbContainer = utils.Create("Frame", {
		Name = "HotkeysOverlay",
		Position = UDim2.new(0, 16, 0.4, 0),
		Size = UDim2.fromOffset(230, 32),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Visible = false,
		Active = true,
		ZIndex = 100,
		Parent = window.ScreenGui,
	})
	local kbScale = utils.Create("UIScale", {
		Scale = theme:GetWindowsScale(),
		Parent = kbContainer,
	})
	utils.Create("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 6),
		Parent = kbContainer,
	})

	local kbHeaderSlot = utils.Create("Frame", {
		Size = UDim2.fromOffset(98, 24),
		BackgroundTransparency = 1,
		LayoutOrder = 0,
		ZIndex = 100,
		Parent = kbContainer,
	})

	local kbHeader = utils.Create("Frame", {
		Size = UDim2.fromOffset(98, 24),
		BackgroundTransparency = theme:GetTransparency("OverlayBg"),
		BorderSizePixel = 0,
		Active = window.Visible,
		ZIndex = 101,
		Parent = kbHeaderSlot,
	})
	utils.AddCorner(kbHeader, 16)
	local kbHeaderStroke = utils.AddStroke(kbHeader, theme:Get("OverlayBg"), 1, 0.9)
	theme:Bind(kbHeaderStroke, "Color", "OverlayBg")
	theme:BindTransparency(kbHeaderStroke, "Transparency", "OverlayBg", 0.2)
	theme:Bind(kbHeader, "BackgroundColor3", "OverlayBg")
	theme:BindTransparency(kbHeader, "BackgroundTransparency", "OverlayBg")
	attachOverlayShadow(kbHeader, 16, 18, 1)
	maid:Connect(kbHeader:GetPropertyChangedSignal("Size"), function()
		kbHeaderSlot.Size = kbHeader.Size
	end)

	local kbIcon = utils.Create("ImageLabel", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 9, 0.5, 0),
		Size = UDim2.fromOffset(13, 13),
		BackgroundTransparency = 1,
		ZIndex = 102,
		Parent = kbHeader,
	})
	bindIcon(ctx, kbIcon, "list")
	theme:Bind(kbIcon, "ImageColor3", "Accent")

	local kbSep = utils.Create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 28, 0.5, 0),
		Size = UDim2.fromOffset(1, 14),
		BackgroundTransparency = 0.9,
		BorderSizePixel = 0,
		ZIndex = 102,
		Parent = kbHeader,
	})
	theme:Bind(kbSep, "BackgroundColor3", "OverlayBg")
	theme:BindTransparency(kbSep, "BackgroundTransparency", "OverlayBg", 0.2)

	local kbTitle = utils.Create("TextLabel", {
		Position = UDim2.fromOffset(35, 0),
		Size = UDim2.new(1, -42, 1, 0),
		BackgroundTransparency = 1,
		Font = theme.BoldFont,
		TextSize = theme.TextSize,
		Text = "Hotkeys",
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 102,
		Parent = kbHeader,
	})
	theme:Bind(kbTitle, "TextColor3", "TextSecondary")

	local kbPillsHolder = utils.Create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = 1,
		ZIndex = 101,
		Parent = kbContainer,
	})
	utils.Create("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 4),
		Parent = kbPillsHolder,
	})

	local specContainer = utils.Create("Frame", {
		Name = "SpectatorsOverlay",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -10, 0.5, 0),
		Size = UDim2.fromOffset(260, 32),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Visible = false,
		Active = true,
		ZIndex = 100,
		Parent = window.ScreenGui,
	})
	local specScale = utils.Create("UIScale", {
		Scale = theme:GetWindowsScale(),
		Parent = specContainer,
	})
	utils.Create("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
		Padding = UDim.new(0, 6),
		Parent = specContainer,
	})

	local specHeaderSlot = utils.Create("Frame", {
		Size = UDim2.fromOffset(112, 24),
		BackgroundTransparency = 1,
		LayoutOrder = 0,
		ZIndex = 100,
		Parent = specContainer,
	})

	local specHeader = utils.Create("Frame", {
		Size = UDim2.fromOffset(112, 24),
		BackgroundTransparency = theme:GetTransparency("OverlayBg"),
		BorderSizePixel = 0,
		Visible = window.Visible,
		Active = window.Visible,
		ZIndex = 101,
		Parent = specHeaderSlot,
	})
	utils.AddCorner(specHeader, 16)
	local specHeaderStroke = utils.AddStroke(specHeader, theme:Get("OverlayBg"), 1, 0.9)
	theme:Bind(specHeaderStroke, "Color", "OverlayBg")
	theme:BindTransparency(specHeaderStroke, "Transparency", "OverlayBg", 0.2)
	theme:Bind(specHeader, "BackgroundColor3", "OverlayBg")
	theme:BindTransparency(specHeader, "BackgroundTransparency", "OverlayBg")
	attachOverlayShadow(specHeader, 16, 18, 1)
	maid:Connect(specHeader:GetPropertyChangedSignal("Visible"), function()
		specHeaderSlot.Visible = specHeader.Visible
	end)

	local specIcon = utils.Create("ImageLabel", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 9, 0.5, 0),
		Size = UDim2.fromOffset(13, 13),
		BackgroundTransparency = 1,
		ZIndex = 102,
		Parent = specHeader,
	})
	bindIcon(ctx, specIcon, "eye")
	theme:Bind(specIcon, "ImageColor3", "Accent")

	local specSep = utils.Create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 28, 0.5, 0),
		Size = UDim2.fromOffset(1, 14),
		BackgroundTransparency = 0.9,
		BorderSizePixel = 0,
		ZIndex = 102,
		Parent = specHeader,
	})
	theme:Bind(specSep, "BackgroundColor3", "OverlayBg")
	theme:BindTransparency(specSep, "BackgroundTransparency", "OverlayBg", 0.2)

	local specTitle = utils.Create("TextLabel", {
		Position = UDim2.fromOffset(35, 0),
		Size = UDim2.new(1, -42, 1, 0),
		BackgroundTransparency = 1,
		Font = theme.BoldFont,
		TextSize = theme.TextSize,
		Text = "Spectators",
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 102,
		Parent = specHeader,
	})
	theme:Bind(specTitle, "TextColor3", "TextSecondary")

	local specRowsHolder = utils.Create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = 1,
		ZIndex = 101,
		Parent = specContainer,
	})
	utils.Create("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
		Padding = UDim.new(0, 8),
		Parent = specRowsHolder,
	})

	theme:OnWindowsScaleChanged(function(ws)
		wmScale.Scale = ws
		kbScale.Scale = ws
		specScale.Scale = ws
	end)

	local self = setmetatable({
		Ctx = ctx,
		Window = window,
		Utils = utils,
		Theme = theme,
		Input = input,
		Watermark = watermark,
		WmInner = wmInner,
		WmCorner = wmCorner,
		WmPad = wmPad,
		WmLayout = wmLayout,
		WmStatLabels = wmStatLabels,
		FpsSeg = fpsSeg,
		UserSeg = userSeg,
		TimeSeg = timeSeg,
		FpsLabel = fpsLbl,
		UserLabel = userLbl,
		TimeLabel = timeLbl,
		CustomLabel = customLbl,
		KeybindCard = kbContainer,
		KeybindHeader = kbHeader,
		KeybindBody = kbPillsHolder,
		SpectatorsCard = specContainer,
		SpectatorsHeader = specHeader,
		SpectatorsRows = specRowsHolder,
		WatermarkEnabled = false,
		WatermarkDensity = "Default",
		WatermarkPosition = "Top-Right",
		HotkeysEnabled = false,
		HotkeysStyle = "Default",
		HotkeysRightAligned = false,
		HotkeysDynamicHeader = false,
		SpectatorsEnabled = false,
		CustomWatermark = nil,
		Spectators = {},
		_wmHeight = 29,
		_wmPad = 10,
		_kbVisToken = 0,
		_specVisToken = 0,
		_wmVisToken = 0,
		_refreshKeybinds = nil,
		_syncOverlayVis = nil,
	}, Overlays)

	local function bindMenuGatedDrag(handle, target, isAllowedFn)
		local uis = utils.Services.UserInputService
		if not uis then
			return
		end
		local dragging = false
		local dragStart, startPos
		maid:Connect(handle.InputBegan, function(inp)
			if inp.UserInputType == Enum.UserInputType.MouseButton1 and isAllowedFn() then
				dragging = true
				dragStart = inp.Position
				startPos = target.Position
			end
		end)
		maid:Connect(uis.InputChanged, function(inp)
			if dragging and inp.UserInputType == Enum.UserInputType.MouseMovement then
				if not isAllowedFn() then
					dragging = false
					return
				end
				local d = inp.Position - dragStart
				target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
			end
		end)
		maid:Connect(uis.InputEnded, function(inp)
			if inp.UserInputType == Enum.UserInputType.MouseButton1 then
				dragging = false
			end
		end)
	end
	bindMenuGatedDrag(kbHeader, kbContainer, function()
		return window.Visible and self.HotkeysEnabled
	end)
	bindMenuGatedDrag(specHeader, specContainer, function()
		return window.Visible and self.SpectatorsEnabled
	end)

	local function countLiveKeybinds()
		local n = 0
		for _, kb in ipairs(input.Keybinds) do
			if kb.ShowInList ~= false and kb.GetDisplayState and kb:GetDisplayState() then
				n += 1
			end
		end
		return n
	end

	local function syncOverlayVisibility()
		local anyLiveKb = countLiveKeybinds() > 0
		local showKb = self.HotkeysEnabled and (window.Visible or anyLiveKb)
		self._kbVisToken += 1
		local kbTk = self._kbVisToken
		local info = TweenInfo.new(0.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)
		kbHeader.Active = window.Visible and self.HotkeysEnabled
		if showKb then
			kbContainer.Visible = true
			utils.Tween(kbHeader, info, { BackgroundTransparency = theme:GetTransparency("OverlayBg") })
			utils.Tween(kbTitle, info, { TextTransparency = 0 })
			utils.Tween(kbIcon, info, { ImageTransparency = 0 })
		elseif kbContainer.Visible then
			utils.Tween(kbHeader, info, { BackgroundTransparency = 1 })
			utils.Tween(kbTitle, info, { TextTransparency = 1 })
			utils.Tween(kbIcon, info, { ImageTransparency = 1 })
			task.delay(0.2, function()
				if self._kbVisToken == kbTk and kbContainer.Parent then
					kbContainer.Visible = false
				end
			end)
		end

		local liveSpecs = #self.Spectators
		local showSpecs = self.SpectatorsEnabled and (window.Visible or liveSpecs > 0)
		local showSpecHeader = self.SpectatorsEnabled and window.Visible
		self._specVisToken += 1
		local spTk = self._specVisToken
		specHeader.Active = showSpecHeader
		if showSpecs then
			specContainer.Visible = true
			if showSpecHeader then
				specHeader.Visible = true
				utils.Tween(specHeader, info, { BackgroundTransparency = theme:GetTransparency("OverlayBg") })
				utils.Tween(specTitle, info, { TextTransparency = 0 })
				utils.Tween(specIcon, info, { ImageTransparency = 0 })
			else
				utils.Tween(specHeader, info, { BackgroundTransparency = 1 })
				utils.Tween(specTitle, info, { TextTransparency = 1 })
				utils.Tween(specIcon, info, { ImageTransparency = 1 })
				task.delay(0.2, function()
					if self._specVisToken == spTk and not window.Visible and specHeader.Parent then
						specHeader.Visible = false
					end
				end)
			end
		elseif specContainer.Visible then
			utils.Tween(specHeader, info, { BackgroundTransparency = 1 })
			utils.Tween(specTitle, info, { TextTransparency = 1 })
			utils.Tween(specIcon, info, { ImageTransparency = 1 })
			task.delay(0.2, function()
				if self._specVisToken == spTk and specContainer.Parent then
					specContainer.Visible = false
				end
			end)
		end
	end
	self._syncOverlayVis = syncOverlayVisibility

	window:OnToggle(function()
		syncOverlayVisibility()
	end)

	local function formatKbValueText(kb)
		local val = kb.GetDisplayValue and kb:GetDisplayValue() or nil
		if type(val) == "boolean" then
			return nil, val
		end
		if val ~= nil then
			local s = tostring(val)
			if #s > 20 then
				s = s:sub(1, 20) .. "..."
			end
			return s, nil
		end
		return nil, true
	end

	local function refreshKeybinds()
		for _, child in ipairs(kbPillsHolder:GetChildren()) do
			if child:IsA("Frame") then
				child:Destroy()
			end
		end

		local inverted = (self.HotkeysStyle == "Inverted")
		local rightAlign = (self.HotkeysRightAligned == true)
		local titleTextW = math.ceil(utils.GetTextBounds("Hotkeys", theme.TextSize, theme.BoldFont, 200).X)
		local intrinsicHeaderW = 18 + 13 + 12 + 1 + titleTextW

		local activeList = {}
		local colW = 0
		for _, kb in ipairs(input.Keybinds) do
			if kb.ShowInList ~= false and kb.GetDisplayState and kb:GetDisplayState() then
				local labelText = tostring(kb.Name or "Bind")
				local valText, valBool = formatKbValueText(kb)
				local isIconVal = (valText == nil)
				local nameW = math.ceil(utils.GetTextBounds(labelText, theme.SmallTextSize, theme.RegularFont, 240).X) + 12
				local valW = isIconVal and 24 or (math.ceil(utils.GetTextBounds(valText, theme.SmallTextSize, theme.RegularFont, 200).X) + 12)
				local firstW = inverted and nameW or valW
				colW = math.max(colW, firstW + 6)
				table.insert(activeList, {
					Kb = kb,
					Label = labelText,
					ValText = valText,
					ValBool = valBool,
					IsIcon = isIconVal,
					NameW = nameW,
					ValW = valW,
				})
			end
		end

		local targetW = intrinsicHeaderW
		for _, item in ipairs(activeList) do
			local secondW = inverted and item.ValW or item.NameW
			targetW = math.max(targetW, colW + secondW)
		end

		local info = TweenInfo.new(0.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)
		local headerW = self.HotkeysDynamicHeader and math.max(intrinsicHeaderW, targetW) or intrinsicHeaderW
		utils.Tween(kbHeader, info, { Size = UDim2.fromOffset(headerW, 24) })

		local rowH = 22
		for idx, item in ipairs(activeList) do
			local firstW = inverted and item.NameW or item.ValW
			local secondW = inverted and item.ValW or item.NameW
			local totalRowW = math.max(targetW, colW + secondW)

			local rowWrap = utils.Create("Frame", {
				Size = UDim2.fromOffset(totalRowW, rowH),
				BackgroundTransparency = 1,
				LayoutOrder = idx,
				ZIndex = 101,
				Parent = kbPillsHolder,
			})

			local firstX = 0
			local secondX = colW
			if rightAlign and not inverted then
				firstX = math.max(0, colW - firstW - 6)
			end
			if rightAlign and inverted then
				secondX = math.max(colW, totalRowW - secondW)
			end

			local function makeCell(cx, cw, isNameCell)
				local pill = utils.Create("Frame", {
					Position = UDim2.fromOffset(cx - 8, 0),
					Size = UDim2.fromOffset(cw, rowH),
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					ZIndex = 102,
					Parent = rowWrap,
				})
				utils.AddCorner(pill, 8)
				theme:Bind(pill, "BackgroundColor3", "OverlayBg")

				if isNameCell then
					local lbl = utils.Create("TextLabel", {
						Position = UDim2.fromOffset(6, 0),
						Size = UDim2.new(1, -12, 1, 0),
						BackgroundTransparency = 1,
						Font = theme.RegularFont,
						TextSize = theme.SmallTextSize,
						Text = item.Label,
						TextTransparency = 1,
						TextXAlignment = Enum.TextXAlignment.Left,
						TextYAlignment = Enum.TextYAlignment.Center,
						ZIndex = 103,
						Parent = pill,
					})
					theme:Bind(lbl, "TextColor3", "TextRow")
					utils.Tween(lbl, info, { TextTransparency = 0 })
				elseif item.IsIcon then
					local ico = utils.Create("ImageLabel", {
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.fromScale(0.5, 0.5),
						Size = UDim2.fromOffset(13, 13),
						BackgroundTransparency = 1,
						ImageTransparency = 1,
						ZIndex = 103,
						Parent = pill,
					})
					bindIcon(ctx, ico, item.ValBool and "toggle-right" or "toggle-left")
					theme:Bind(ico, "ImageColor3", "TextRow")
					utils.Tween(ico, info, { ImageTransparency = 0 })
				else
					local vLbl = utils.Create("TextLabel", {
						Position = UDim2.fromOffset(6, 0),
						Size = UDim2.new(1, -12, 1, 0),
						BackgroundTransparency = 1,
						Font = theme.RegularFont,
						TextSize = theme.SmallTextSize,
						Text = tostring(item.ValText),
						TextTransparency = 1,
						TextXAlignment = Enum.TextXAlignment.Center,
						TextYAlignment = Enum.TextYAlignment.Center,
						ZIndex = 103,
						Parent = pill,
					})
					theme:Bind(vLbl, "TextColor3", "TextRow")
					utils.Tween(vLbl, info, { TextTransparency = 0 })
				end

				utils.Tween(pill, info, {
					Position = UDim2.fromOffset(cx, 0),
					BackgroundTransparency = theme:GetTransparency("OverlayBg", 0.5),
				})
			end

			if inverted then
				makeCell(firstX, firstW, true)
				makeCell(secondX, secondW, false)
			else
				makeCell(firstX, firstW, false)
				makeCell(secondX, secondW, true)
			end
		end

		syncOverlayVisibility()
	end
	self._refreshKeybinds = refreshKeybinds

	input:OnKeybindsChanged(refreshKeybinds)
	refreshKeybinds()

	local fps = 60
	local lastUpdate = 0
	if runService then
		maid:Connect(runService.RenderStepped, function(dt)
			if dt > 0 then
				fps = math.round(fps * 0.9 + (1 / dt) * 0.1)
			end
			if not self.Watermark.Visible then
				return
			end
			local now = os.clock()
			if now - lastUpdate < 0.25 then
				return
			end
			lastUpdate = now

			local h = self._wmHeight
			local pad = self._wmPad
			local fontSize = self.WatermarkDensity == "Compact" and 10 or (self.WatermarkDensity == "Spacious" and 13 or 12)
			if self.CustomWatermark then
				self.FpsSeg.Visible = false
				self.UserSeg.Visible = false
				self.TimeSeg.Visible = false
				self.CustomLabel.Visible = true
				self.CustomLabel.Text = self.CustomWatermark
				local bounds = utils.GetTextBounds(self.CustomWatermark, fontSize, theme.Font, 600)
				local w = math.max(120, math.ceil(bounds.X) + pad * 2 + (wmBadge.Visible and (wmBadge.Size.X.Offset + 11) or 0))
				self.Watermark.Size = UDim2.fromOffset(w, h)
			else
				self.FpsSeg.Visible = true
				self.UserSeg.Visible = true
				self.TimeSeg.Visible = true
				self.CustomLabel.Visible = false
				local lp = players and players.LocalPlayer
				local uname = lp and lp.Name or "Player"
				local timeStr = tostring(os.date("%H:%M"))
				self.FpsLabel.Text = tostring(fps) .. " FPS"
				self.UserLabel.Text = uname
				self.TimeLabel.Text = timeStr

				if self.WmLayout then
					local w = math.max(180, self.WmLayout.AbsoluteContentSize.X + pad * 2)
					self.Watermark.Size = UDim2.fromOffset(w, h)
				end
			end
			self.WmCorner.CornerRadius = UDim.new(0, math.min(16, math.floor(0.5 * math.min(self.Watermark.Size.X.Offset, h))))
		end)
	end

	return self
end

function Overlays:SetWatermarkVisible(state)
	local target = state == true
	self.WatermarkEnabled = target
	self._wmVisToken += 1
	local tk = self._wmVisToken
	local info = TweenInfo.new(0.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)
	if target then
		self.Watermark.Visible = true
		self.Utils.Tween(self.Watermark, info, { BackgroundTransparency = self.Theme:GetTransparency("OverlayBg") })
	elseif self.Watermark.Visible then
		self.Utils.Tween(self.Watermark, info, { BackgroundTransparency = 1 })
		task.delay(0.2, function()
			if self._wmVisToken == tk and not self.WatermarkEnabled and self.Watermark.Parent then
				self.Watermark.Visible = false
			end
		end)
	end
end

function Overlays:SetWatermarkDensity(density)
	local d = tostring(density or "Default")
	local h, pad, fontSize = 29, 10, 12
	if d == "Compact" then
		h, pad, fontSize = 26, 9, 10
	elseif d == "Spacious" then
		h, pad, fontSize = 34, 12, 13
	else
		d = "Default"
	end
	self.WatermarkDensity = d
	self._wmHeight = h
	self._wmPad = pad
	self.WmPad.PaddingLeft = UDim.new(0, pad)
	self.WmPad.PaddingRight = UDim.new(0, pad)
	for _, lbl in ipairs(self.WmStatLabels) do
		lbl.TextSize = fontSize
	end
	self.WmCorner.CornerRadius = UDim.new(0, math.min(16, math.floor(0.5 * h)))
	self.Watermark.Size = UDim2.fromOffset(self.Watermark.Size.X.Offset, h)
end

function Overlays:SetWatermarkPosition(pos)
	local p = tostring(pos or "Top-Right")
	self.WatermarkPosition = p
	if p == "Top-Left" then
		self.Watermark.AnchorPoint = Vector2.new(0, 0)
		self.Watermark.Position = UDim2.new(0, 5, 0, 5)
	elseif p == "Top-Center" then
		self.Watermark.AnchorPoint = Vector2.new(0.5, 0)
		self.Watermark.Position = UDim2.new(0.5, 0, 0, 5)
	elseif p == "Bottom-Right" then
		self.Watermark.AnchorPoint = Vector2.new(1, 1)
		self.Watermark.Position = UDim2.new(1, -5, 1, -5)
	elseif p == "Bottom-Center" then
		self.Watermark.AnchorPoint = Vector2.new(0.5, 1)
		self.Watermark.Position = UDim2.new(0.5, 0, 1, -5)
	elseif p == "Bottom-Left" then
		self.Watermark.AnchorPoint = Vector2.new(0, 1)
		self.Watermark.Position = UDim2.new(0, 5, 1, -5)
	else
		self.Watermark.AnchorPoint = Vector2.new(1, 0)
		self.Watermark.Position = UDim2.new(1, -5, 0, 5)
	end
end

function Overlays:SetWatermarkText(text)
	if text == nil or text == "" then
		self.CustomWatermark = nil
	else
		self.CustomWatermark = tostring(text)
	end
end

function Overlays:SetKeybindListVisible(state)
	self.HotkeysEnabled = state == true
	if self._syncOverlayVis then
		self._syncOverlayVis()
	end
end

function Overlays:SetHotkeysStyle(style)
	self.HotkeysStyle = (tostring(style) == "Inverted") and "Inverted" or "Default"
	if self._refreshKeybinds then
		self._refreshKeybinds()
	end
end

function Overlays:SetHotkeysRightAligned(enabled)
	self.HotkeysRightAligned = enabled == true
	if self._refreshKeybinds then
		self._refreshKeybinds()
	end
end

function Overlays:SetHotkeysDynamicHeader(enabled)
	self.HotkeysDynamicHeader = enabled == true
	if self._refreshKeybinds then
		self._refreshKeybinds()
	end
end

function Overlays:SetSpectatorsVisible(state)
	self.SpectatorsEnabled = state == true
	if self._syncOverlayVis then
		self._syncOverlayVis()
	end
end

function Overlays:SetSpectators(entries)
	self.Spectators = type(entries) == "table" and entries or {}
	for _, child in ipairs(self.SpectatorsRows:GetChildren()) do
		if child:IsA("Frame") then
			child:Destroy()
		end
	end

	local plateH = 22
	local info = TweenInfo.new(0.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)

	for i, item in ipairs(self.Spectators) do
		local displayName = type(item) == "table" and tostring(item.Name or item.Text or "Player") or tostring(item)
		local prefix = type(item) == "table" and item.Prefix and (tostring(item.Prefix) .. " | ") or ""
		local userId = type(item) == "table" and tonumber(item.UserId) or nil
		local teamTag = type(item) == "table" and tostring(item.Team or "T") or "T"
		local fullLabel = prefix .. displayName

		local accentLineCol = Color3.fromRGB(235, 210, 140)
		if teamTag == "CT" then
			accentLineCol = Color3.fromRGB(180, 210, 240)
		elseif teamTag == "Spec" then
			accentLineCol = Color3.fromRGB(230, 230, 230)
		end

		local bounds = self.Utils.GetTextBounds(fullLabel, self.Theme.TextSize, self.Theme.BoldFont, 260)
		local pillWidth = math.max(84, plateH + math.ceil(bounds.X) + 12)

		local rowWrap = self.Utils.Create("Frame", {
			Size = UDim2.fromOffset(pillWidth + 10, plateH),
			BackgroundTransparency = 1,
			LayoutOrder = i,
			ZIndex = 101,
			Parent = self.SpectatorsRows,
		})

		local pillShadow = self.Utils.Create("Frame", {
			Position = UDim2.fromOffset(-5, -5),
			Size = UDim2.fromOffset(pillWidth + 10, plateH + 10),
			BorderSizePixel = 0,
			ZIndex = 100,
			Parent = rowWrap,
		})
		self.Utils.AddCorner(pillShadow, 15)
		self.Theme:Bind(pillShadow, "BackgroundColor3", "ShadowColor")
		self.Theme:BindTransparency(pillShadow, "BackgroundTransparency", "ShadowColor", 0.16)

		local pill = self.Utils.Create("Frame", {
			Position = UDim2.fromOffset(-8, 0),
			Size = UDim2.fromOffset(pillWidth, plateH),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			ZIndex = 101,
			Parent = rowWrap,
		})
		self.Utils.AddCorner(pill, 10)
		self.Theme:Bind(pill, "BackgroundColor3", "OverlayBg")

		local leftStrip = self.Utils.Create("Frame", {
			Position = UDim2.fromOffset(0, 0),
			Size = UDim2.fromOffset(3, plateH),
			BackgroundColor3 = accentLineCol,
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			ZIndex = 103,
			Parent = pill,
		})
		self.Utils.AddCorner(leftStrip, 3)
		self.Utils.Create("UIGradient", {
			Rotation = 90,
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.1, 1),
				NumberSequenceKeypoint.new(0.5, 0.14),
				NumberSequenceKeypoint.new(0.9, 1),
				NumberSequenceKeypoint.new(1, 1),
			}),
			Parent = leftStrip,
		})

		local lbl = self.Utils.Create("TextLabel", {
			Position = UDim2.fromOffset(6, 0),
			Size = UDim2.new(1, -(plateH + 12), 1, 0),
			BackgroundTransparency = 1,
			Font = self.Theme.BoldFont,
			TextSize = self.Theme.TextSize,
			Text = fullLabel,
			TextTransparency = 1,
			TextTruncate = Enum.TextTruncate.AtEnd,
			TextXAlignment = Enum.TextXAlignment.Right,
			TextYAlignment = Enum.TextYAlignment.Center,
			ZIndex = 102,
			Parent = pill,
		})
		self.Theme:Bind(lbl, "TextColor3", "TextSecondary")

		local avatar = self.Utils.Create("ImageLabel", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, 0, 0.5, 0),
			Size = UDim2.fromOffset(plateH, plateH),
			BorderSizePixel = 0,
			ScaleType = Enum.ScaleType.Crop,
			ImageTransparency = 1,
			ZIndex = 102,
			Parent = pill,
		})
		self.Utils.AddCorner(avatar, 10)
		self.Theme:Bind(avatar, "BackgroundColor3", "BadgeBg")
		if userId and userId > 0 then
			avatar.Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(userId) .. "&w=100&h=100"
		else
			bindIcon(self.Ctx, avatar, "user")
			avatar.ImageColor3 = self.Theme:Get("TextMuted")
		end

		self.Utils.Tween(pill, info, {
			Position = UDim2.fromOffset(0, 0),
			BackgroundTransparency = self.Theme:GetTransparency("OverlayBg"),
		})
		self.Utils.Tween(lbl, info, { TextTransparency = 0 })
		self.Utils.Tween(avatar, info, { ImageTransparency = 0 })
	end

	if self._syncOverlayVis then
		self._syncOverlayVis()
	end
end

return Overlays
