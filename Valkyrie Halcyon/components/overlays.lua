-- Valkyrie Halcyon | components/overlays.lua
-- Informant.wtf style top-left Watermark bar + Active Keybinds floating list

local Overlays = {}
Overlays.__index = Overlays

function Overlays.New(ctx, window)
	local utils = ctx.Utils
	local theme = ctx.Theme
	local input = ctx.Input
	local maid = ctx.Maid

	local self = setmetatable({
		Ctx = ctx,
		Window = window,
		_keybinds = {},
	}, Overlays)

	-- ── Watermark ─────────────────────────────────────────────
	local wmOuter = utils.Create("Frame", {
		Name = "Watermark",
		Position = UDim2.fromOffset(14, 14),
		Size = UDim2.fromOffset(260, 22),
		BorderSizePixel = 0,
		Visible = false,
		Active = true,
		ZIndex = 150,
		Parent = window.ScreenGui,
	})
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
	self.WatermarkFrame = wmOuter
	self.WatermarkLabel = wmLabel

	-- ── Keybind List ──────────────────────────────────────────
	local kbOuter = utils.Create("Frame", {
		Name = "KeybindList",
		Position = UDim2.fromOffset(14, 48),
		Size = UDim2.fromOffset(185, 26),
		AutomaticSize = Enum.AutomaticSize.Y,
		BorderSizePixel = 0,
		Visible = false,
		Active = true,
		ZIndex = 150,
		Parent = window.ScreenGui,
	})
	theme:Bind(kbOuter, "BackgroundColor3", "OuterBorder")

	local kbBorder = utils.Create("Frame", {
		Position = UDim2.fromOffset(1, 1),
		Size = UDim2.new(1, -2, 1, -2),
		AutomaticSize = Enum.AutomaticSize.Y,
		BorderSizePixel = 0,
		ZIndex = 151,
		Parent = kbOuter,
	})
	theme:Bind(kbBorder, "BackgroundColor3", "SectionBorder")

	local kbBody = utils.Create("Frame", {
		Position = UDim2.fromOffset(1, 1),
		Size = UDim2.new(1, -2, 1, -2),
		AutomaticSize = Enum.AutomaticSize.Y,
		BorderSizePixel = 0,
		ZIndex = 152,
		Parent = kbBorder,
	})
	theme:Bind(kbBody, "BackgroundColor3", "WindowBg")

	local kbAccent = utils.Create("Frame", {
		Size = UDim2.new(1, 0, 0, 1),
		BorderSizePixel = 0,
		ZIndex = 153,
		Parent = kbBody,
	})
	theme:Bind(kbAccent, "BackgroundColor3", "Accent")

	local kbHeader = utils.Create("TextLabel", {
		Position = UDim2.fromOffset(7, 2),
		Size = UDim2.new(1, -14, 0, 17),
		BackgroundTransparency = 1,
		Font = theme.Font,
		TextSize = theme.SmallTextSize,
		Text = "Keybinds",
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 153,
		Parent = kbBody,
	})
	theme:Bind(kbHeader, "TextColor3", "TextPrimary")

	local kbDivider = utils.Create("Frame", {
		Position = UDim2.fromOffset(5, 20),
		Size = UDim2.new(1, -10, 0, 1),
		BorderSizePixel = 0,
		ZIndex = 153,
		Parent = kbBody,
	})
	theme:Bind(kbDivider, "BackgroundColor3", "SectionBorder")

	local kbContainer = utils.Create("Frame", {
		Position = UDim2.fromOffset(0, 23),
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 153,
		Parent = kbBody,
	})
	utils.Create("UIPadding", {
		PaddingLeft = UDim.new(0, 7),
		PaddingRight = UDim.new(0, 7),
		PaddingBottom = UDim.new(0, 6),
		Parent = kbContainer,
	})
	utils.Create("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 3),
		Parent = kbContainer,
	})

	input:MakeDraggable(kbOuter, kbOuter, maid)
	self.KeybindListFrame = kbOuter
	self.KeybindContainer = kbContainer

	return self
end

function Overlays:SetWatermarkVisible(state)
	self.WatermarkFrame.Visible = state and true or false
end

function Overlays:SetWatermarkText(text)
	local str = tostring(text or "")
	self.WatermarkLabel.Text = str
	local bounds = self.Ctx.Utils.GetTextSize(str, self.Ctx.Theme.Font, self.Ctx.Theme.SmallTextSize)
	self.WatermarkFrame.Size = UDim2.fromOffset(math.max(120, math.ceil(bounds.X) + 20), 22)
end

function Overlays:SetKeybindListVisible(state)
	self.KeybindListFrame.Visible = state and true or false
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

