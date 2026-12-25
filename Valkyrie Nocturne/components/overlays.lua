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
		Position = UDim2.new(1, -18, 0, 50),
		Size = UDim2.fromOffset(290, 30),
		BackgroundTransparency = 0.2,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Visible = false,
		Active = true,
		ZIndex = 100,
		Parent = window.ScreenGui,
	})
	utils.AddCorner(watermark, 8)
	local wmStroke = utils.AddStroke(watermark, theme:Get("WindowBorder"), 1, 0.7)
	theme:Bind(wmStroke, "Color", "WindowBorder")
	theme:Bind(watermark, "BackgroundColor3", "OverlayBg")

	local wmInner = utils.Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 101,
		Parent = watermark,
	})
	utils.Create("UIPadding", {
		PaddingLeft = UDim.new(0, 10),
		PaddingRight = UDim.new(0, 10),
		Parent = wmInner,
	})
	utils.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 7),
		Parent = wmInner,
	})

	local wmBadge = utils.Create("Frame", {
		Size = UDim2.fromOffset(22, 20),
		BackgroundTransparency = 1,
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
		Text = "NC",
		ZIndex = 102,
		Parent = wmBadge,
	})
	theme:Bind(wmBadgeShadow, "TextColor3", "BadgeShadow")
	local wmBadgeFront = utils.Create("TextLabel", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Font = theme.BoldFont,
		TextSize = 13,
		Text = "NC",
		ZIndex = 103,
		Parent = wmBadge,
	})
	theme:Bind(wmBadgeFront, "TextColor3", "TextPrimary")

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
		Position = UDim2.fromOffset(24, 160),
		Size = UDim2.fromOffset(220, 32),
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
		Size = UDim2.fromOffset(112, 30),
		BackgroundTransparency = 0.22,
		BorderSizePixel = 0,
		LayoutOrder = 0,
		ZIndex = 101,
		Parent = kbContainer,
	})
	utils.AddCorner(kbHeader, 10)
	local kbHeaderStroke = utils.AddStroke(kbHeader, theme:Get("WindowBorder"), 1, 0.72)
	theme:Bind(kbHeaderStroke, "Color", "WindowBorder")
	theme:Bind(kbHeader, "BackgroundColor3", "OverlayBg")

	local kbIcon = utils.Create("ImageLabel", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 11, 0.5, 0),
		Size = UDim2.fromOffset(14, 14),
		BackgroundTransparency = 1,
		ZIndex = 102,
		Parent = kbHeader,
	})
	bindIcon(ctx, kbIcon, "list")
	theme:Bind(kbIcon, "ImageColor3", "Accent")

	local kbTitle = utils.Create("TextLabel", {
		Position = UDim2.fromOffset(31, 0),
		Size = UDim2.new(1, -38, 1, 0),
		BackgroundTransparency = 1,
		Font = theme.BoldFont,
		TextSize = 13,
		Text = "Hotkeys",
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 102,
		Parent = kbHeader,
	})
	theme:Bind(kbTitle, "TextColor3", "TextPrimary")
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
		Padding = UDim.new(0, 5),
		Parent = kbPillsHolder,
	})

	local specContainer = utils.Create("Frame", {
		Name = "SpectatorsOverlay",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -24, 0, 210),
		Size = UDim2.fromOffset(260, 30),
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
	utils.BindDrag(specContainer, specContainer, maid)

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
				local pillWidth = math.max(106, math.ceil(textBounds.X) + 46)

				local pill = utils.Create("Frame", {
					Size = UDim2.fromOffset(pillWidth, 26),
					BackgroundTransparency = 0.22,
					BorderSizePixel = 0,
					LayoutOrder = orderIdx,
					ZIndex = 101,
					Parent = kbPillsHolder,
				})
				utils.AddCorner(pill, 8)
				local pStroke = utils.AddStroke(pill, theme:Get("WindowBorder"), 1, 0.72)
				theme:Bind(pStroke, "Color", "WindowBorder")
				theme:Bind(pill, "BackgroundColor3", "OverlayBg")

				local miniTrack = utils.Create("Frame", {
					AnchorPoint = Vector2.new(0, 0.5),
					Position = UDim2.new(0, 8, 0.5, 0),
					Size = UDim2.fromOffset(20, 12),
					BackgroundTransparency = 0.15,
					BorderSizePixel = 0,
					ZIndex = 102,
					Parent = pill,
				})
				utils.AddCorner(miniTrack, 999)
				theme:Bind(miniTrack, "BackgroundColor3", "ControlBg")
				local miniStroke = utils.AddStroke(miniTrack, theme:Get("TextPrimary"), 1.2, 0.2)
				theme:Bind(miniStroke, "Color", "TextPrimary")

				local miniDot = utils.Create("Frame", {
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, -2.5, 0.5, 0),
					Size = UDim2.fromOffset(7, 7),
					BorderSizePixel = 0,
					ZIndex = 103,
					Parent = miniTrack,
				})
				utils.AddCorner(miniDot, 999)
				theme:Bind(miniDot, "BackgroundColor3", "TextPrimary")

				local nameLbl = utils.Create("TextLabel", {
					Position = UDim2.fromOffset(35, 0),
					Size = UDim2.new(1, -43, 1, 0),
					BackgroundTransparency = 1,
					Font = theme.Font,
					TextSize = 12,
					Text = labelText,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextYAlignment = Enum.TextYAlignment.Center,
					ZIndex = 102,
					Parent = pill,
				})
				theme:Bind(nameLbl, "TextColor3", "TextPrimary")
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
					self.Watermark.Size = UDim2.fromOffset(math.max(210, layout.AbsoluteContentSize.X + 20), 30)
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
	for _, child in ipairs(self.SpectatorsCard:GetChildren()) do
		if child:IsA("Frame") then
			child:Destroy()
		end
	end

	for i, item in ipairs(self.Spectators) do
		local displayName = type(item) == "table" and tostring(item.Name or item.Text or "Player") or tostring(item)
		local prefix = type(item) == "table" and item.Prefix and (tostring(item.Prefix) .. " | ") or ""
		local userId = type(item) == "table" and tonumber(item.UserId) or nil
		local fullLabel = prefix .. displayName

		local bounds = self.Utils.GetTextBounds(fullLabel, 12, self.Theme.Font, 260)
		local pillWidth = math.max(104, math.ceil(bounds.X) + 46)

		local pill = self.Utils.Create("Frame", {
			Size = UDim2.fromOffset(pillWidth, 28),
			BackgroundTransparency = 0.2,
			BorderSizePixel = 0,
			LayoutOrder = i,
			ZIndex = 101,
			Parent = self.SpectatorsCard,
		})
		self.Utils.AddCorner(pill, 999)
		self.Utils.AddStroke(pill, Color3.fromRGB(168, 132, 68), 1, 0.52)
		self.Theme:Bind(pill, "BackgroundColor3", "OverlayBg")

		local lbl = self.Utils.Create("TextLabel", {
			Position = UDim2.fromOffset(12, 0),
			Size = UDim2.new(1, -44, 1, 0),
			BackgroundTransparency = 1,
			Font = self.Theme.Font,
			TextSize = 12,
			Text = fullLabel,
			TextTruncate = Enum.TextTruncate.AtEnd,
			TextXAlignment = Enum.TextXAlignment.Right,
			TextYAlignment = Enum.TextYAlignment.Center,
			ZIndex = 102,
			Parent = pill,
		})
		self.Theme:Bind(lbl, "TextColor3", "TextPrimary")

		local avatar = self.Utils.Create("ImageLabel", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -3, 0.5, 0),
			Size = UDim2.fromOffset(22, 22),
			BorderSizePixel = 0,
			ScaleType = Enum.ScaleType.Crop,
			ZIndex = 102,
			Parent = pill,
		})
		self.Utils.AddCorner(avatar, 999)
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
