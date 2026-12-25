local Overlays = {}
Overlays.__index = Overlays

local function createFloatingCard(ctx, window, name, titleText, startPos, width)
	local utils = ctx.Utils
	local theme = ctx.Theme
	local input = ctx.Input
	local maid = ctx.Maid

	local card = utils.Create("Frame", {
		Name = name,
		Position = startPos,
		Size = UDim2.fromOffset(width, 30),
		AutomaticSize = Enum.AutomaticSize.Y,
		BorderSizePixel = 0,
		Visible = false,
		Active = true,
		ZIndex = 150,
		Parent = window.ScreenGui,
	})
	utils.AddCorner(card, 10)
	local stroke = utils.AddStroke(card, theme:Get("CardBorder"), 1, 0)
	theme:Bind(stroke, "Color", "CardBorder")
	theme:Bind(card, "BackgroundColor3", "CardBg")

	local header = utils.Create("TextLabel", {
		Position = UDim2.fromOffset(10, 4),
		Size = UDim2.new(1, -20, 0, 18),
		BackgroundTransparency = 1,
		Font = theme.BoldFont,
		TextSize = 12,
		Text = titleText,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 152,
		Parent = card,
	})
	theme:Bind(header, "TextColor3", "TextPrimary")

	local divider = utils.Create("Frame", {
		Position = UDim2.fromOffset(8, 25),
		Size = UDim2.new(1, -16, 0, 1),
		BorderSizePixel = 0,
		ZIndex = 152,
		Parent = card,
	})
	theme:Bind(divider, "BackgroundColor3", "Hairline")

	local container = utils.Create("Frame", {
		Position = UDim2.fromOffset(0, 29),
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 152,
		Parent = card,
	})
	utils.Create("UIPadding", {
		PaddingLeft = UDim.new(0, 10),
		PaddingRight = UDim.new(0, 10),
		PaddingBottom = UDim.new(0, 8),
		Parent = container,
	})
	utils.Create("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 4),
		Parent = container,
	})

	input:MakeDraggable(card, card, maid)
	return card, container
end

function Overlays.New(ctx, window)
	local utils = ctx.Utils
	local theme = ctx.Theme
	local input = ctx.Input
	local maid = ctx.Maid

	local self = setmetatable({
		Ctx = ctx,
		Window = window,
		_keybinds = {},
		_spectatorRows = {},
	}, Overlays)

	local wmCard = utils.Create("Frame", {
		Name = "Watermark",
		Position = UDim2.fromOffset(14, 14),
		Size = UDim2.fromOffset(250, 26),
		BorderSizePixel = 0,
		Visible = false,
		Active = true,
		ZIndex = 150,
		Parent = window.ScreenGui,
	})
	utils.AddCorner(wmCard, 999)
	local wmStroke = utils.AddStroke(wmCard, theme:Get("CardBorder"), 1, 0)
	theme:Bind(wmStroke, "Color", "CardBorder")
	theme:Bind(wmCard, "BackgroundColor3", "CardBg")

	local wmDot = utils.Create("Frame", {
		Position = UDim2.fromOffset(10, 9),
		Size = UDim2.fromOffset(8, 8),
		BorderSizePixel = 0,
		ZIndex = 152,
		Parent = wmCard,
	})
	utils.AddCorner(wmDot, 999)
	theme:Bind(wmDot, "BackgroundColor3", "Accent")

	local wmLabel = utils.Create("TextLabel", {
		Position = UDim2.fromOffset(24, 0),
		Size = UDim2.new(1, -34, 1, 0),
		BackgroundTransparency = 1,
		Font = theme.Font,
		TextSize = 12,
		Text = "Valkyrie Solace",
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 152,
		Parent = wmCard,
	})
	theme:Bind(wmLabel, "TextColor3", "TextPrimary")

	input:MakeDraggable(wmCard, wmCard, maid)
	self.WatermarkFrame = wmCard
	self.WatermarkLabel = wmLabel

	local kbCard, kbContainer = createFloatingCard(
		ctx,
		window,
		"KeybindList",
		"Keybinds",
		UDim2.fromOffset(14, 48),
		195
	)
	self.KeybindListFrame = kbCard
	self.KeybindContainer = kbContainer

	local specCard, specContainer = createFloatingCard(
		ctx,
		window,
		"SpectatorsList",
		"Spectators",
		UDim2.fromOffset(14, 155),
		195
	)
	self.SpectatorsFrame = specCard
	self.SpectatorsContainer = specContainer
	self:SetSpectators({})

	return self
end

function Overlays:SetWatermarkVisible(state)
	self.WatermarkFrame.Visible = state and true or false
end

function Overlays:SetWatermarkText(text)
	local str = tostring(text or "")
	self.WatermarkLabel.Text = str
	local bounds = self.Ctx.Utils.GetTextSize(str, self.Ctx.Theme.Font, 12)
	self.WatermarkFrame.Size = UDim2.fromOffset(math.max(130, math.ceil(bounds.X) + 36), 26)
end

function Overlays:SetKeybindListVisible(state)
	self.KeybindListFrame.Visible = state and true or false
end

function Overlays:SetSpectatorsVisible(state)
	self.SpectatorsFrame.Visible = state and true or false
end

function Overlays:SetSpectators(names)
	for _, row in ipairs(self._spectatorRows) do
		if row and row.Parent then
			row:Destroy()
		end
	end
	table.clear(self._spectatorRows)

	local utils = self.Ctx.Utils
	local theme = self.Ctx.Theme
	local list = type(names) == "table" and names or {}

	if #list == 0 then
		local emptyLbl = utils.Create("TextLabel", {
			Size = UDim2.new(1, 0, 0, 15),
			BackgroundTransparency = 1,
			Font = theme.Font,
			TextSize = 12,
			Text = "None",
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 153,
			Parent = self.SpectatorsContainer,
		})
		theme:Bind(emptyLbl, "TextColor3", "TextMuted")
		table.insert(self._spectatorRows, emptyLbl)
		return
	end

	for idx, entryName in ipairs(list) do
		local lbl = utils.Create("TextLabel", {
			Size = UDim2.new(1, 0, 0, 15),
			BackgroundTransparency = 1,
			Font = theme.Font,
			TextSize = 12,
			Text = tostring(entryName),
			TextXAlignment = Enum.TextXAlignment.Left,
			LayoutOrder = idx,
			ZIndex = 153,
			Parent = self.SpectatorsContainer,
		})
		theme:Bind(lbl, "TextColor3", "TextPrimary")
		table.insert(self._spectatorRows, lbl)
	end
end

function Overlays:RegisterKeybind(id, label, keyStr, mode, active)
	local utils = self.Ctx.Utils
	local theme = self.Ctx.Theme
	local entry = self._keybinds[id]
	if not entry then
		local row = utils.Create("Frame", {
			Size = UDim2.new(1, 0, 0, 15),
			BackgroundTransparency = 1,
			ZIndex = 153,
			Parent = self.KeybindContainer,
		})
		local left = utils.Create("TextLabel", {
			Size = UDim2.new(0.65, 0, 1, 0),
			BackgroundTransparency = 1,
			Font = theme.Font,
			TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 153,
			Parent = row,
		})
		local right = utils.Create("TextLabel", {
			Position = UDim2.new(0.65, 0, 0, 0),
			Size = UDim2.new(0.35, 0, 1, 0),
			BackgroundTransparency = 1,
			Font = theme.Font,
			TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Right,
			ZIndex = 153,
			Parent = row,
		})
		entry = { Row = row, Left = left, Right = right }
		self._keybinds[id] = entry
	end

	local hasKey = keyStr and keyStr ~= "None"
	entry.Row.Visible = (active and hasKey) or (mode == "Always")
	entry.Left.Text = tostring(label)
	entry.Right.Text = string.format("[%s]", tostring(keyStr or "None"))
	entry.Left.TextColor3 = active and theme:Get("TextPrimary") or theme:Get("TextMuted")
	entry.Right.TextColor3 = active and theme:Get("Accent") or theme:Get("TextMuted")
end

return Overlays

