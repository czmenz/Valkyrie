local Overlays = {}
Overlays.__index = Overlays

function Overlays.New(ctx, window)
	local utils = ctx.Utils
	local theme = ctx.Theme
	local input = ctx.Input
	local maid = ctx.Maid

	local stats = utils.Services.Stats
	local runService = utils.Services.RunService
	local players = utils.Services.Players

	local watermark = utils.Create("Frame", {
		Name = "Watermark",
		Position = UDim2.fromOffset(18, 16),
		Size = UDim2.fromOffset(220, 26),
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Visible = false,
		Active = true,
		ZIndex = 100,
		Parent = window.ScreenGui,
	})
	utils.AddCorner(watermark, 6)
	local wmStroke = utils.AddStroke(watermark, theme:Get("WindowBorder"), 1, 0)
	theme:Bind(wmStroke, "Color", "WindowBorder")
	theme:Bind(watermark, "BackgroundColor3", "WindowBg")

	local wmAccent = utils.Create("Frame", {
		Position = UDim2.fromOffset(8, 0),
		Size = UDim2.new(1, -16, 0, 2),
		BorderSizePixel = 0,
		ZIndex = 101,
		Parent = watermark,
	})
	utils.AddCorner(wmAccent, 999)
	theme:Bind(wmAccent, "BackgroundColor3", "Accent")

	local wmText = utils.Create("TextLabel", {
		Position = UDim2.fromOffset(10, 2),
		Size = UDim2.new(1, -20, 1, -2),
		BackgroundTransparency = 1,
		Font = theme.Font,
		TextSize = 11,
		Text = "Nebula | v1.0",
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 102,
		Parent = watermark,
	})
	theme:Bind(wmText, "TextColor3", "TextPrimary")
	utils.BindDrag(watermark, watermark, maid)

	local kbCard = utils.Create("Frame", {
		Name = "KeybindList",
		Position = UDim2.fromOffset(18, 52),
		Size = UDim2.fromOffset(200, 32),
		AutomaticSize = Enum.AutomaticSize.Y,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Visible = false,
		Active = true,
		ZIndex = 100,
		Parent = window.ScreenGui,
	})
	utils.AddCorner(kbCard, 8)
	local kbStroke = utils.AddStroke(kbCard, theme:Get("WindowBorder"), 1, 0)
	theme:Bind(kbStroke, "Color", "WindowBorder")
	theme:Bind(kbCard, "BackgroundColor3", "WindowBg")

	local kbTop = utils.Create("Frame", {
		Size = UDim2.new(1, 0, 0, 26),
		BorderSizePixel = 0,
		ZIndex = 101,
		Parent = kbCard,
	})
	utils.AddCorner(kbTop, 8)
	theme:Bind(kbTop, "BackgroundColor3", "GroupHeaderBg")

	local kbTopFill = utils.Create("Frame", {
		Position = UDim2.new(0, 0, 1, -8),
		Size = UDim2.new(1, 0, 0, 8),
		BorderSizePixel = 0,
		ZIndex = 101,
		Parent = kbTop,
	})
	theme:Bind(kbTopFill, "BackgroundColor3", "GroupHeaderBg")

	local kbTitle = utils.Create("TextLabel", {
		Position = UDim2.fromOffset(10, 0),
		Size = UDim2.new(1, -20, 1, 0),
		BackgroundTransparency = 1,
		Font = theme.BoldFont,
		TextSize = 11,
		Text = "Keybinds",
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 102,
		Parent = kbTop,
	})
	theme:Bind(kbTitle, "TextColor3", "TextPrimary")

	local kbBody = utils.Create("Frame", {
		Position = UDim2.fromOffset(0, 28),
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 101,
		Parent = kbCard,
	})
	utils.Create("UIPadding", {
		PaddingTop = UDim.new(0, 4),
		PaddingBottom = UDim.new(0, 6),
		PaddingLeft = UDim.new(0, 10),
		PaddingRight = UDim.new(0, 10),
		Parent = kbBody,
	})
	utils.Create("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 3),
		Parent = kbBody,
	})
	utils.BindDrag(kbCard, kbCard, maid)

	local specCard = utils.Create("Frame", {
		Name = "Spectators",
		Position = UDim2.fromOffset(18, 180),
		Size = UDim2.fromOffset(200, 32),
		AutomaticSize = Enum.AutomaticSize.Y,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Visible = false,
		Active = true,
		ZIndex = 100,
		Parent = window.ScreenGui,
	})
	utils.AddCorner(specCard, 8)
	local specStroke = utils.AddStroke(specCard, theme:Get("WindowBorder"), 1, 0)
	theme:Bind(specStroke, "Color", "WindowBorder")
	theme:Bind(specCard, "BackgroundColor3", "WindowBg")

	local specTop = utils.Create("Frame", {
		Size = UDim2.new(1, 0, 0, 26),
		BorderSizePixel = 0,
		ZIndex = 101,
		Parent = specCard,
	})
	utils.AddCorner(specTop, 8)
	theme:Bind(specTop, "BackgroundColor3", "GroupHeaderBg")

	local specTopFill = utils.Create("Frame", {
		Position = UDim2.new(0, 0, 1, -8),
		Size = UDim2.new(1, 0, 0, 8),
		BorderSizePixel = 0,
		ZIndex = 101,
		Parent = specTop,
	})
	theme:Bind(specTopFill, "BackgroundColor3", "GroupHeaderBg")

	local specTitle = utils.Create("TextLabel", {
		Position = UDim2.fromOffset(10, 0),
		Size = UDim2.new(1, -20, 1, 0),
		BackgroundTransparency = 1,
		Font = theme.BoldFont,
		TextSize = 11,
		Text = "Spectators",
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 102,
		Parent = specTop,
	})
	theme:Bind(specTitle, "TextColor3", "TextPrimary")

	local specBody = utils.Create("Frame", {
		Position = UDim2.fromOffset(0, 28),
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 101,
		Parent = specCard,
	})
	utils.Create("UIPadding", {
		PaddingTop = UDim.new(0, 4),
		PaddingBottom = UDim.new(0, 6),
		PaddingLeft = UDim.new(0, 10),
		PaddingRight = UDim.new(0, 10),
		Parent = specBody,
	})
	utils.Create("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 3),
		Parent = specBody,
	})
	utils.BindDrag(specCard, specCard, maid)

	local self = setmetatable({
		Ctx = ctx,
		Utils = utils,
		Theme = theme,
		Input = input,
		Watermark = watermark,
		WatermarkText = wmText,
		KeybindCard = kbCard,
		KeybindBody = kbBody,
		SpectatorsCard = specCard,
		SpectatorsBody = specBody,
		CustomWatermark = nil,
		Spectators = {},
	}, Overlays)

	local function refreshKeybinds()
		for _, child in ipairs(kbBody:GetChildren()) do
			if child:IsA("Frame") or child:IsA("TextLabel") then
				child:Destroy()
			end
		end

		local orderIdx = 0
		for _, kb in ipairs(input.Keybinds) do
			if kb.ShowInList ~= false and kb.GetDisplayState and kb:GetDisplayState() then
				orderIdx += 1
				local row = utils.Create("Frame", {
					Size = UDim2.new(1, 0, 0, 18),
					BackgroundTransparency = 1,
					LayoutOrder = orderIdx,
					ZIndex = 102,
					Parent = kbBody,
				})
				local nameLbl = utils.Create("TextLabel", {
					Size = UDim2.new(1, -54, 1, 0),
					BackgroundTransparency = 1,
					Font = theme.Font,
					TextSize = 11,
					Text = tostring(kb.Name or "Bind"),
					TextTruncate = Enum.TextTruncate.AtEnd,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextYAlignment = Enum.TextYAlignment.Center,
					ZIndex = 103,
					Parent = row,
				})
				theme:Bind(nameLbl, "TextColor3", "TextPrimary")

				local modeLbl = utils.Create("TextLabel", {
					Position = UDim2.new(1, -50, 0, 0),
					Size = UDim2.fromOffset(50, 18),
					BackgroundTransparency = 1,
					Font = theme.MonoFont,
					TextSize = 10,
					Text = "[" .. tostring(kb.Mode or "Toggle") .. "]",
					TextXAlignment = Enum.TextXAlignment.Right,
					TextYAlignment = Enum.TextYAlignment.Center,
					ZIndex = 103,
					Parent = row,
				})
				theme:Bind(modeLbl, "TextColor3", "Accent")
			end
		end

		if orderIdx == 0 then
			local emptyLbl = utils.Create("TextLabel", {
				Size = UDim2.new(1, 0, 0, 16),
				BackgroundTransparency = 1,
				Font = theme.Font,
				TextSize = 11,
				Text = "No active binds",
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 103,
				Parent = kbBody,
			})
			theme:Bind(emptyLbl, "TextColor3", "TextMuted")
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

			local textToShow = self.CustomWatermark
			if not textToShow then
				local lp = players and players.LocalPlayer
				local uname = lp and lp.Name or "Player"
				local ping = 0
				pcall(function()
					if stats and stats.Network and stats.Network.ServerStatsItem then
						local item = stats.Network.ServerStatsItem["Data Ping"]
						if item then
							ping = math.round(item:GetValue())
						end
					end
				end)
				textToShow = string.format("Nebula | %s | %d fps | %dms", uname, fps, ping)
			end
			self.WatermarkText.Text = textToShow
			local bounds = utils.GetTextBounds(textToShow, 11, theme.Font, 600)
			self.Watermark.Size = UDim2.fromOffset(math.max(150, math.ceil(bounds.X) + 22), 26)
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
		self.WatermarkText.Text = self.CustomWatermark
	end
end

function Overlays:SetKeybindListVisible(state)
	self.KeybindCard.Visible = state == true
end

function Overlays:SetSpectatorsVisible(state)
	self.SpectatorsCard.Visible = state == true
end

function Overlays:SetSpectators(names)
	self.Spectators = type(names) == "table" and names or {}
	for _, child in ipairs(self.SpectatorsBody:GetChildren()) do
		if child:IsA("TextLabel") then
			child:Destroy()
		end
	end

	if #self.Spectators == 0 then
		local emptyLbl = self.Utils.Create("TextLabel", {
			Size = UDim2.new(1, 0, 0, 16),
			BackgroundTransparency = 1,
			Font = self.Theme.Font,
			TextSize = 11,
			Text = "None",
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 103,
			Parent = self.SpectatorsBody,
		})
		self.Theme:Bind(emptyLbl, "TextColor3", "TextMuted")
		return
	end

	for i, name in ipairs(self.Spectators) do
		local lbl = self.Utils.Create("TextLabel", {
			Size = UDim2.new(1, 0, 0, 16),
			BackgroundTransparency = 1,
			Font = self.Theme.Font,
			TextSize = 11,
			Text = tostring(name),
			TextXAlignment = Enum.TextXAlignment.Left,
			LayoutOrder = i,
			ZIndex = 103,
			Parent = self.SpectatorsBody,
		})
		self.Theme:Bind(lbl, "TextColor3", "TextPrimary")
	end
end

return Overlays

