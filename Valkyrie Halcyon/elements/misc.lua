-- Valkyrie Halcyon | elements/misc.lua
-- Informant.wtf style Separator (with optional centered text) and updatable Label

local Misc = {}

function Misc.NewSeparator(section, text)
	local ctx = section.Ctx
	local utils = ctx.Utils
	local theme = ctx.Theme

	local hasText = type(text) == "string" and text ~= ""
	local row = utils.Create("Frame", {
		Name = "Separator_" .. tostring(text or "Line"),
		Size = UDim2.new(1, 0, 0, hasText and 14 or 8),
		BackgroundTransparency = 1,
		LayoutOrder = section:_nextOrder(),
		ZIndex = 4,
		Parent = section.Container,
	})

	if not hasText then
		local line = utils.Create("Frame", {
			Position = UDim2.new(0, 0, 0.5, 0),
			Size = UDim2.new(1, 0, 0, 1),
			BorderSizePixel = 0,
			ZIndex = 5,
			Parent = row,
		})
		theme:Bind(line, "BackgroundColor3", "SectionBorder")
	else
		local bounds = utils.GetTextSize(text, theme.Font, theme.SmallTextSize)
		local textW = math.ceil(bounds.X) + 12

		local leftLine = utils.Create("Frame", {
			Position = UDim2.new(0, 0, 0.5, 0),
			Size = UDim2.new(0.5, -math.floor(textW / 2), 0, 1),
			BorderSizePixel = 0,
			ZIndex = 5,
			Parent = row,
		})
		theme:Bind(leftLine, "BackgroundColor3", "SectionBorder")

		local rightLine = utils.Create("Frame", {
			Position = UDim2.new(0.5, math.floor(textW / 2), 0.5, 0),
			Size = UDim2.new(0.5, -math.floor(textW / 2), 0, 1),
			BorderSizePixel = 0,
			ZIndex = 5,
			Parent = row,
		})
		theme:Bind(rightLine, "BackgroundColor3", "SectionBorder")

		local lbl = utils.Create("TextLabel", {
			Position = UDim2.new(0.5, -math.floor(textW / 2), 0, 0),
			Size = UDim2.fromOffset(textW, 14),
			BackgroundTransparency = 1,
			Font = theme.Font,
			TextSize = theme.SmallTextSize,
			Text = text,
			TextXAlignment = Enum.TextXAlignment.Center,
			TextYAlignment = Enum.TextYAlignment.Center,
			ZIndex = 6,
			Parent = row,
		})
		theme:Bind(lbl, "TextColor3", "TextPrimary")
	end

	return {
		Row = row,
	}
end

function Misc.NewLabel(section, text, color)
	local ctx = section.Ctx
	local utils = ctx.Utils
	local theme = ctx.Theme

	local lbl = utils.Create("TextLabel", {
		Name = "Label",
		Size = UDim2.new(1, 0, 0, 14),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Font = theme.Font,
		TextSize = theme.SmallTextSize,
		Text = tostring(text or ""),
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		LayoutOrder = section:_nextOrder(),
		ZIndex = 5,
		Parent = section.Container,
	})

	if typeof(color) == "Color3" then
		lbl.TextColor3 = color
	else
		theme:Bind(lbl, "TextColor3", "TextPrimary")
	end

	local obj = {
		Label = lbl,
	}

	function obj:SetText(newText)
		lbl.Text = tostring(newText or "")
	end

	function obj:SetColor(newColor)
		if typeof(newColor) == "Color3" then
			lbl.TextColor3 = newColor
		end
	end

	return obj
end

return Misc

