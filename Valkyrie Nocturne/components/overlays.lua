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

	local watermark = utils.Create("Frame", {
		Name = "Watermark",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -14, 0, 50),
		Size = UDim2.fromOffset(290, 30),
		BackgroundTransparency = 0.14,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Visible = false,
		Active = true,
		ZIndex = 100,
		Parent = window.ScreenGui,
	})
	utils.AddCorner(watermark, 16)
	local wmStroke = utils.AddStroke(watermark, theme:Get("WindowBorder"), 1, 0.72)
	theme:Bind(wmStroke, "Color", "WindowBorder")
	theme:Bind(watermark, "BackgroundColor3", "OverlayBg")

	local wmInner = utils.Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 101,
		Parent = watermark,
	})
	utils.Create("UIPadding", {
		PaddingLeft = UDim.new(0, 12),
		PaddingRight = UDim.new(0, 12),
		Parent = wmInner,
	})
	utils.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 8),
		Parent = wmInner,
	})

	local initBadge = theme:GetBadge()
	local wmBadge = utils.Create("Frame", {
		Size = UDim2.fromOffset(22, 20),
		BackgroundTransparency = 1,
		Visible = initBadge.Visible,
		LayoutOrder = 1,
		ZIndex = 101,
		Parent = wmInner,
	})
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
		wmBadgeShadow.Text = bState.Text
		wmBadgeFront.Text = bState.Text
		wmBadgeShadow.TextColor3 = bState.AccentColor
		wmBadgeFront.TextColor3 = bState.TextColor
		local tw = math.max(20, math.ceil(utils.GetTextBounds(bState.Text, 13, theme.BoldFont, 120).X) + 4)
		wmBadge.Size = UDim2.fromOffset(tw, 20)
	end
	syncWmBadge(initBadge)
	theme:OnBadgeChanged(syncWmBadge)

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
			Padding = UDim.new(0, 4),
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
			TextSize = 12,
			Text = defaultText,
			LayoutOrder = 2,
			ZIndex = 102,
			Parent = seg,
		})
		theme:Bind(lbl, "TextColor3", "TextPrimary")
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
		TextSize = 12,
		Text = "",
		Visible = false,
		LayoutOrder = 5,
		ZIndex = 102,
		Parent = wmInner,
	})
	theme:Bind(customLbl, "TextColor3", "TextPrimary")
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
	utils.Create("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 6),
		Parent = kbContainer,
	})

	local kbHeader = utils.Create("Frame", {
		Size = UDim2.fromOffset(96, 26),
		BackgroundTransparency = 0.14,
		BorderSizePixel = 0,
		LayoutOrder = 0,
		ZIndex = 101,
		Parent = kbContainer,
	})
	utils.AddCorner(kbHeader, 16)
	local kbHeaderStroke = utils.AddStroke(kbHeader, theme:Get("WindowBorder"), 1, 0.72)
	theme:Bind(kbHeaderStroke, "Color", "WindowBorder")
	theme:Bind(kbHeader, "BackgroundColor3", "OverlayBg")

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
		BackgroundTransparency = 0.25,
		BorderSizePixel = 0,
		ZIndex = 102,
		Parent = kbHeader,
	})
	theme:Bind(kbSep, "BackgroundColor3", "Divider")

	local kbTitle = utils.Create("TextLabel", {
		Position = UDim2.fromOffset(35, 0),
		Size = UDim2.new(1, -42, 1, 0),
		BackgroundTransparency = 1,
		Font = theme.BoldFont,
		TextSize = 13,
		Text = "Hotkeys",
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 102,
		Parent = kbHeader,
	})
	theme:Bind(kbTitle, "TextColor3", "TextSecondary")
	utils.BindDrag(kbHeader, kbContainer, maid)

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
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -14, 0.45, 0),
		Size = UDim2.fromOffset(260, 32),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Visible = false,
		Active = true,
		ZIndex = 100,
		Parent = window.ScreenGui,
	})
	utils.Create("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
		Padding = UDim.new(0, 6),
		Parent = specContainer,
	})

	local specHeader = utils.Create("Frame", {
		Size = UDim2.fromOffset(112, 26),
		BackgroundTransparency = 0.14,
		BorderSizePixel = 0,
		LayoutOrder = 0,
		Visible = window.Visible,
		ZIndex = 101,
		Parent = specContainer,
	})
	utils.AddCorner(specHeader, 16)
	local specHeaderStroke = utils.AddStroke(specHeader, theme:Get("WindowBorder"), 1, 0.72)
	theme:Bind(specHeaderStroke, "Color", "WindowBorder")
	theme:Bind(specHeader, "BackgroundColor3", "OverlayBg")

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
		BackgroundTransparency = 0.25,
		BorderSizePixel = 0,
		ZIndex = 102,
		Parent = specHeader,
	})
	theme:Bind(specSep, "BackgroundColor3", "Divider")

	local specTitle = utils.Create("TextLabel", {
		Position = UDim2.fromOffset(35, 0),
		Size = UDim2.new(1, -42, 1, 0),
		BackgroundTransparency = 1,
		Font = theme.BoldFont,
		TextSize = 13,
		Text = "Spectators",
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 102,
		Parent = specHeader,
	})
	theme:Bind(specTitle, "TextColor3", "TextSecondary")
	utils.BindDrag(specHeader, specContainer, maid)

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
		Padding = UDim.new(0, 6),
		Parent = specRowsHolder,
	})

	window:OnToggle(function(isOpen)
		specHeader.Visible = isOpen
	end)

	local self = setmetatable({
		Ctx = ctx,
		Utils = utils,
		Theme = theme,
		Input = input,
		Watermark = watermark,
		WmInner = wmInner,
		FpsSeg = fpsSeg,
		UserSeg = userSeg,
		TimeSeg = timeSeg,
		FpsLabel = fpsLbl,
		UserLabel = userLbl,
		TimeLabel = timeLbl,
		CustomLabel = customLbl,
		KeybindCard = kbContainer,
		KeybindBody = kbPillsHolder,
		SpectatorsCard = specContainer,
		SpectatorsRows = specRowsHolder,
		CustomWatermark = nil,
		Spectators = {},
	}, Overlays)

	local function refreshKeybinds()
		for _, child in ipairs(kbPillsHolder:GetChildren()) do
			if child:IsA("Frame") then
				child:Destroy()
			end
		end

		local orderIdx = 0
		for _, kb in ipairs(input.Keybinds) do
			if kb.ShowInList ~= false and kb.GetDisplayState and kb:GetDisplayState() then
				orderIdx += 1
				local labelText = tostring(kb.Name or "Bind")
				local textBounds = utils.GetTextBounds(labelText, 12, theme.Font, 220)
				local nameWidth = math.max(54, math.ceil(textBounds.X) + 14)

				local rowWrap = utils.Create("Frame", {
					Size = UDim2.fromOffset(30 + nameWidth + 4, 24),
					BackgroundTransparency = 1,
					LayoutOrder = orderIdx,
					ZIndex = 101,
					Parent = kbPillsHolder,
				})

				local leftPill = utils.Create("Frame", {
					Position = UDim2.fromOffset(-8, 0),
					Size = UDim2.fromOffset(30, 24),
					BackgroundTransparency = 0.25,
					BorderSizePixel = 0,
					ZIndex = 102,
					Parent = rowWrap,
				})
				utils.AddCorner(leftPill, 8)
				theme:Bind(leftPill, "BackgroundColor3", "OverlayBg")

				if kb.Mode == "Hold" then
					local holdDot = utils.Create("Frame", {
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.fromScale(0.5, 0.5),
						Size = UDim2.fromOffset(9, 9),
						BorderSizePixel = 0,
						ZIndex = 103,
						Parent = leftPill,
					})
					utils.AddCorner(holdDot, 999)
					theme:Bind(holdDot, "BackgroundColor3", "Accent")
				else
					local miniTrack = utils.Create("Frame", {
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.fromScale(0.5, 0.5),
						Size = UDim2.fromOffset(18, 11),
						BackgroundTransparency = 0.15,
						BorderSizePixel = 0,
						ZIndex = 103,
						Parent = leftPill,
					})
					utils.AddCorner(miniTrack, 999)
					theme:Bind(miniTrack, "BackgroundColor3", "ControlBg")
					local miniStroke = utils.AddStroke(miniTrack, theme:Get("TextPrimary"), 1.2, 0.2)
					theme:Bind(miniStroke, "Color", "TextPrimary")

					local miniDot = utils.Create("Frame", {
						AnchorPoint = Vector2.new(1, 0.5),
						Position = UDim2.new(1, -2.5, 0.5, 0),
						Size = UDim2.fromOffset(6, 6),
						BorderSizePixel = 0,
						ZIndex = 104,
						Parent = miniTrack,
					})
					utils.AddCorner(miniDot, 999)
					theme:Bind(miniDot, "BackgroundColor3", "TextPrimary")
				end

				local namePill = utils.Create("Frame", {
					Position = UDim2.fromOffset(26, 0),
					Size = UDim2.fromOffset(nameWidth, 24),
					BackgroundTransparency = 0.25,
					BorderSizePixel = 0,
					ZIndex = 102,
					Parent = rowWrap,
				})
				utils.AddCorner(namePill, 8)
				theme:Bind(namePill, "BackgroundColor3", "OverlayBg")

				local nameLbl = utils.Create("TextLabel", {
					Position = UDim2.fromOffset(7, 0),
					Size = UDim2.new(1, -14, 1, 0),
					BackgroundTransparency = 1,
					Font = theme.Font,
					TextSize = 12,
					Text = labelText,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextYAlignment = Enum.TextYAlignment.Center,
					ZIndex = 103,
					Parent = namePill,
				})
				theme:Bind(nameLbl, "TextColor3", "TextRow")

				local revealInfo = TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
				utils.Tween(leftPill, revealInfo, { Position = UDim2.fromOffset(0, 0) })
				utils.Tween(namePill, revealInfo, { Position = UDim2.fromOffset(34, 0) })
			end
		end
	end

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

			if self.CustomWatermark then
				self.FpsSeg.Visible = false
				self.UserSeg.Visible = false
				self.TimeSeg.Visible = false
				self.CustomLabel.Visible = true
				self.CustomLabel.Text = self.CustomWatermark
				local bounds = utils.GetTextBounds(self.CustomWatermark, 12, theme.Font, 600)
				self.Watermark.Size = UDim2.fromOffset(math.max(150, math.ceil(bounds.X) + 56), 30)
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

				local layout = self.WmInner:FindFirstChildOfClass("UIListLayout")
				if layout then
					self.Watermark.Size = UDim2.fromOffset(math.max(210, layout.AbsoluteContentSize.X + 24), 30)
				end
			end
		end)
	end

	return self
end

function Overlays:SetWatermarkVisible(state)
	self.Watermark.Visible = state == true
end

function Overlays:SetWatermarkText(text)
	if text == nil or text == "" then
		self.CustomWatermark = nil
	else
		self.CustomWatermark = tostring(text)
	end
end

function Overlays:SetKeybindListVisible(state)
	self.KeybindCard.Visible = state == true
end

function Overlays:SetSpectatorsVisible(state)
	self.SpectatorsCard.Visible = state == true
end

function Overlays:SetSpectators(entries)
	self.Spectators = type(entries) == "table" and entries or {}
	for _, child in ipairs(self.SpectatorsRows:GetChildren()) do
		if child:IsA("Frame") then
			child:Destroy()
		end
	end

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

		local bounds = self.Utils.GetTextBounds(fullLabel, 13, self.Theme.BoldFont, 260)
		local plateH = 26
		local pillWidth = math.max(96, plateH + math.ceil(bounds.X) + 18)

		local pill = self.Utils.Create("Frame", {
			Size = UDim2.fromOffset(pillWidth, plateH),
			BackgroundTransparency = 0.16,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			LayoutOrder = i,
			ZIndex = 101,
			Parent = self.SpectatorsRows,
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
			Position = UDim2.fromOffset(9, 0),
			Size = UDim2.new(1, -(plateH + 15), 1, 0),
			BackgroundTransparency = 1,
			Font = self.Theme.BoldFont,
			TextSize = 13,
			Text = fullLabel,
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
	end
end

return Overlays
