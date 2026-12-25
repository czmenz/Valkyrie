local Overlays = {}
Overlays.__index = Overlays

local function createFloatingPanel(ctx, window, name, titleText, startPos, width)
	local utils = ctx.Utils
	local theme = ctx.Theme
	local input = ctx.Input
	local maid = ctx.Maid

	local outer = utils.Create("Frame", {
		Name = name,
		Position = startPos,
		Size = UDim2.fromOffset(width, 26),
		AutomaticSize = Enum.AutomaticSize.Y,
		BorderSizePixel = 0,
		Visible = false,
		Active = true,
		ZIndex = 150,
		Parent = window.ScreenGui,
	})
	theme:Bind(outer, "BackgroundColor3", "OuterBorder")

	local border = utils.Create("Frame", {
		Position = UDim2.fromOffset(1, 1),
		Size = UDim2.new(1, -2, 1, -2),
		AutomaticSize = Enum.AutomaticSize.Y,
		BorderSizePixel = 0,
		ZIndex = 151,
		Parent = outer,
	})
	theme:Bind(border, "BackgroundColor3", "SectionBorder")

	local body = utils.Create("Frame", {
		Position = UDim2.fromOffset(1, 1),
		Size = UDim2.new(1, -2, 1, -2),
		AutomaticSize = Enum.AutomaticSize.Y,
		BorderSizePixel = 0,
		ZIndex = 152,
		Parent = border,
	})
	theme:Bind(body, "BackgroundColor3", "WindowBg")

	local accent = utils.Create("Frame", {
		Size = UDim2.new(1, 0, 0, 1),
		BorderSizePixel = 0,
		ZIndex = 153,
		Parent = body,
	})
	theme:Bind(accent, "BackgroundColor3", "Accent")

	local header = utils.Create("TextLabel", {
		Position = UDim2.fromOffset(7, 2),
		Size = UDim2.new(1, -14, 0, 17),
		BackgroundTransparency = 1,
		Font = theme.Font,
		TextSize = theme.SmallTextSize,
		Text = titleText,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 153,
		Parent = body,
	})
	theme:Bind(header, "TextColor3", "TextPrimary")

	local divider = utils.Create("Frame", {
		Position = UDim2.fromOffset(5, 20),
		Size = UDim2.new(1, -10, 0, 1),
		BorderSizePixel = 0,
		ZIndex = 153,
		Parent = body,
	})
	theme:Bind(divider, "BackgroundColor3", "SectionBorder")

	local container = utils.Create("Frame", {
		Position = UDim2.fromOffset(0, 23),
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 153,
		Parent = body,
	})
	utils.Create("UIPadding", {
		PaddingLeft = UDim.new(0, 7),
		PaddingRight = UDim.new(0, 7),
		PaddingBottom = UDim.new(0, 6),
		Parent = container,
	})
	utils.Create("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 3),
		Parent = container,
	})

	input:MakeDraggable(outer, outer, maid)
	return outer, container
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

	local cam = utils.Services.Workspace and utils.Services.Workspace.CurrentCamera
	local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
	local wmDefaultW = 260

	local wmOuter = utils.Create("Frame", {
		Name = "Watermark",
		Position = UDim2.fromOffset(math.max(14, math.floor(vp.X) - wmDefaultW - 14), 14),
		Size = UDim2.fromOffset(wmDefaultW, 22),
		BorderSizePixel = 0,
		Visible = false,
		Active = true,
		ZIndex = 150,
		Parent = window.ScreenGui,
	})
	self._wmRightAligned = true
	theme:Bind(wmOuter, "BackgroundColor3", "OuterBorder")

	local wmBorder = utils.Create("Frame", {
		Position = UDim2.fromOffset(1, 1),
		Size = UDim2.new(1, -2, 1, -2),
		BorderSizePixel = 0,
		ZIndex = 151,
		Parent = wmOuter,
	})
	theme:Bind(wmBorder, "BackgroundColor3", "SectionBorder")

	local wmBody = utils.Create("Frame", {
		Position = UDim2.fromOffset(1, 1),
		Size = UDim2.new(1, -2, 1, -2),
		BorderSizePixel = 0,
		ZIndex = 152,
		Parent = wmBorder,
	})
	theme:Bind(wmBody, "BackgroundColor3", "WindowBg")

	local wmAccent = utils.Create("Frame", {
		Size = UDim2.new(1, 0, 0, 1),
		BorderSizePixel = 0,
		ZIndex = 153,
		Parent = wmBody,
	})
	theme:Bind(wmAccent, "BackgroundColor3", "Accent")

	local wmLabel = utils.Create("TextLabel", {
		Position = UDim2.fromOffset(8, 1),
		Size = UDim2.new(1, -16, 1, -1),
		BackgroundTransparency = 1,
		Font = theme.Font,
		TextSize = theme.SmallTextSize,
		Text = "Valkyrie Halcyon",
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 153,
		Parent = wmBody,
	})
	theme:Bind(wmLabel, "TextColor3", "TextPrimary")

	input:MakeDraggable(wmOuter, wmOuter, maid)
	maid:Connect(wmOuter.InputBegan, function(io)
		if io.UserInputType == Enum.UserInputType.MouseButton1 then
			self._wmRightAligned = false
		end
	end)
	self.WatermarkFrame = wmOuter
	self.WatermarkLabel = wmLabel

	local kbOuter, kbContainer = createFloatingPanel(
		ctx,
		window,
		"KeybindList",
		"Keybinds",
		UDim2.fromOffset(14, math.max(14, math.floor(vp.Y * 0.5) - 60)),
		185
	)
	self.KeybindListFrame = kbOuter
	self.KeybindContainer = kbContainer

	local specOuter, specContainer = createFloatingPanel(
		ctx,
		window,
		"SpectatorsList",
		"Spectators",
		UDim2.fromOffset(14, 150),
		185
	)
	self.SpectatorsFrame = specOuter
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
	local bounds = self.Ctx.Utils.GetTextSize(str, self.Ctx.Theme.Font, self.Ctx.Theme.SmallTextSize)
	local newW = math.max(120, math.ceil(bounds.X) + 20)
	self.WatermarkFrame.Size = UDim2.fromOffset(newW, 22)
	if self._wmRightAligned then
		local cam = self.Ctx.Utils.Services.Workspace and self.Ctx.Utils.Services.Workspace.CurrentCamera
		local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
		self.WatermarkFrame.Position = UDim2.fromOffset(math.max(14, math.floor(vp.X) - newW - 14), self.WatermarkFrame.Position.Y.Offset)
	end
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
			Size = UDim2.new(1, 0, 0, 14),
			BackgroundTransparency = 1,
			Font = theme.Font,
			TextSize = theme.SmallTextSize,
			Text = "None",
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 154,
			Parent = self.SpectatorsContainer,
		})
		theme:Bind(emptyLbl, "TextColor3", "TextMuted")
		table.insert(self._spectatorRows, emptyLbl)
		return
	end

	for idx, entryName in ipairs(list) do
		local lbl = utils.Create("TextLabel", {
			Size = UDim2.new(1, 0, 0, 14),
			BackgroundTransparency = 1,
			Font = theme.Font,
			TextSize = theme.SmallTextSize,
			Text = tostring(entryName),
			TextXAlignment = Enum.TextXAlignment.Left,
			LayoutOrder = idx,
			ZIndex = 154,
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
			Size = UDim2.new(1, 0, 0, 14),
			BackgroundTransparency = 1,
			ZIndex = 154,
			Parent = self.KeybindContainer,
		})
		local left = utils.Create("TextLabel", {
			Size = UDim2.new(0.65, 0, 1, 0),
			BackgroundTransparency = 1,
			Font = theme.Font,
			TextSize = theme.SmallTextSize,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 154,
			Parent = row,
		})
		local right = utils.Create("TextLabel", {
			Position = UDim2.new(0.65, 0, 0, 0),
			Size = UDim2.new(0.35, 0, 1, 0),
			BackgroundTransparency = 1,
			Font = theme.Font,
			TextSize = theme.SmallTextSize,
			TextXAlignment = Enum.TextXAlignment.Right,
			ZIndex = 154,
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
