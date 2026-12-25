local Misc = {}

function Misc.NewSeparator(section, text)
	local ctx = section.Ctx
	local utils = ctx.Utils
	local theme = ctx.Theme

	section._itemOrder += 1
	local order = section._itemOrder

	local row = utils.Create("Frame", {
		Size = UDim2.new(1, 0, 0, text and 24 or 10),
		BackgroundTransparency = 1,
		LayoutOrder = order,
		ZIndex = 5,
		Parent = section.ItemsHolder,
	})

	if text and text ~= "" then
		local lbl = utils.Create("TextLabel", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 14, 0.5, 0),
			Size = UDim2.new(1, -28, 0, 16),
			BackgroundTransparency = 1,
			Font = theme.RegularFont,
			TextSize = theme.HeadingSize,
			Text = string.upper(tostring(text)),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Center,
			ZIndex = 6,
			Parent = row,
		})
		theme:Bind(lbl, "TextColor3", "TextMuted")
	else
		local line = utils.Create("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 14, 0.5, 0),
			Size = UDim2.new(1, -28, 0, 1),
			BackgroundTransparency = theme:GetTransparency("Divider"),
			BorderSizePixel = 0,
			ZIndex = 6,
			Parent = row,
		})
		theme:Bind(line, "BackgroundColor3", "Divider")
		theme:BindTransparency(line, "BackgroundTransparency", "Divider")
	end

	return row
end

function Misc.NewLabel(section, text, color)
	local ctx = section.Ctx
	local utils = ctx.Utils
	local theme = ctx.Theme

	local row, lbl = section:CreateRowShell({ Text = tostring(text or "") }, 37)
	lbl.Size = UDim2.new(1, -28, 1, 0)
	if typeof(color) == "Color3" then
		lbl.TextColor3 = color
	end

	local obj = {
		Row = row,
		Label = lbl,
	}
	function obj:SetText(v)
		lbl.Text = tostring(v or "")
	end
	function obj:SetColor(c)
		if typeof(c) == "Color3" then
			lbl.TextColor3 = c
		end
	end
	return obj
end

return Misc

