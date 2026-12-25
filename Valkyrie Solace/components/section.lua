local Section = {}
Section.__index = Section

function Section.New(tab, title, order)
	local ctx = tab.Ctx
	local utils = ctx.Utils
	local theme = ctx.Theme

	local hasTitle = type(title) == "string" and title ~= ""

	local wrapper = utils.Create("Frame", {
		Name = "SectionGroup_" .. tostring(title or order),
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = order,
		ZIndex = 2,
		Parent = tab.Page,
	})

	utils.Create("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 6),
		Parent = wrapper,
	})

	if hasTitle then
		local lbl = utils.Create("TextLabel", {
			Size = UDim2.new(1, -8, 0, 16),
			BackgroundTransparency = 1,
			Font = theme.Font,
			TextSize = 11,
			Text = string.upper(title),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Center,
			LayoutOrder = 1,
			ZIndex = 3,
			Parent = wrapper,
		})
		utils.Create("UIPadding", {
			PaddingLeft = UDim.new(0, 6),
			Parent = lbl,
		})
		theme:Bind(lbl, "TextColor3", "TextMuted")
	end

	local card = utils.Create("Frame", {
		Name = "InsetCard",
		Size = UDim2.new(1, 0, 0, 10),
		AutomaticSize = Enum.AutomaticSize.Y,
		BorderSizePixel = 0,
		LayoutOrder = 2,
		ZIndex = 3,
		Parent = wrapper,
	})
	utils.AddCorner(card, 10)
	local cardStroke = utils.AddStroke(card, theme:Get("CardBorder"), 1, 0)
	theme:Bind(cardStroke, "Color", "CardBorder")
	theme:Bind(card, "BackgroundColor3", "CardBg")

	utils.Create("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 0),
		Parent = card,
	})

	local self = setmetatable({
		Tab = tab,
		Window = tab.Window,
		Ctx = ctx,
		Wrapper = wrapper,
		Container = card,
		SearchEntries = {},
		_order = 0,
	}, Section)

	table.insert(tab.Sections, self)
	return self
end

function Section:_nextOrder()
	self._order += 1
	return self._order
end

function Section:RefreshDividers()
	local firstSeen = false
	for _, entry in ipairs(self.SearchEntries) do
		if entry.Row and entry.Row.Visible then
			if entry.Divider then
				entry.Divider.Visible = firstSeen
			end
			firstSeen = true
		end
	end
end

function Section:_registerRow(row, searchLabel, divider)
	table.insert(self.SearchEntries, {
		Row = row,
		SearchText = string.lower(tostring(searchLabel or "")),
		Divider = divider,
	})
	self:RefreshDividers()
end

function Section:CreateRowShell(opts, height)
	opts = opts or {}
	local utils = self.Ctx.Utils
	local theme = self.Ctx.Theme

	local hasSub = type(opts.Subtitle) == "string" and opts.Subtitle ~= ""
	local rowH = height or (hasSub and 46 or 36)

	local row = utils.Create("Frame", {
		Name = "Row_" .. tostring(opts.Text or opts.Name or self._order + 1),
		Size = UDim2.new(1, 0, 0, rowH),
		BackgroundTransparency = 1,
		LayoutOrder = self:_nextOrder(),
		ZIndex = 4,
		Parent = self.Container,
	})

	local divider = utils.Create("Frame", {
		Name = "Hairline",
		Position = UDim2.fromOffset(14, 0),
		Size = UDim2.new(1, -14, 0, 1),
		BorderSizePixel = 0,
		ZIndex = 5,
		Parent = row,
	})
	theme:Bind(divider, "BackgroundColor3", "Hairline")

	local leftBox = utils.Create("Frame", {
		Position = UDim2.fromOffset(14, 0),
		Size = UDim2.new(0.55, -14, 1, 0),
		BackgroundTransparency = 1,
		ZIndex = 5,
		Parent = row,
	})

	if hasSub then
		local tLbl = utils.Create("TextLabel", {
			Position = UDim2.fromOffset(0, 7),
			Size = UDim2.new(1, 0, 0, 18),
			BackgroundTransparency = 1,
			Font = theme.Font,
			TextSize = theme.TextSize,
			Text = tostring(opts.Text or opts.Name or ""),
			TextTruncate = Enum.TextTruncate.AtEnd,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Center,
			ZIndex = 5,
			Parent = leftBox,
		})
		theme:Bind(tLbl, "TextColor3", "TextPrimary")

		local sLbl = utils.Create("TextLabel", {
			Position = UDim2.fromOffset(0, 25),
			Size = UDim2.new(1, 0, 0, 15),
			BackgroundTransparency = 1,
			Font = theme.Font,
			TextSize = theme.SmallTextSize,
			Text = tostring(opts.Subtitle),
			TextTruncate = Enum.TextTruncate.AtEnd,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Center,
			ZIndex = 5,
			Parent = leftBox,
		})
		theme:Bind(sLbl, "TextColor3", "TextMuted")
		self:_registerRow(row, tostring(opts.Text or "") .. " " .. tostring(opts.Subtitle), divider)
		return row, tLbl, sLbl
	else
		local tLbl = utils.Create("TextLabel", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			Font = theme.Font,
			TextSize = theme.TextSize,
			Text = tostring(opts.Text or opts.Name or ""),
			TextTruncate = Enum.TextTruncate.AtEnd,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Center,
			ZIndex = 5,
			Parent = leftBox,
		})
		theme:Bind(tLbl, "TextColor3", "TextPrimary")
		self:_registerRow(row, tostring(opts.Text or ""), divider)
		return row, tLbl, nil
	end
end

function Section:AddToggle(opts)
	return self.Ctx.Elements.Toggle.New(self, opts)
end

function Section:AddButton(opts, callback)
	if type(opts) == "string" then
		opts = { Text = opts, Callback = callback }
	end
	return self.Ctx.Elements.Button.New(self, opts)
end

function Section:AddSlider(opts)
	return self.Ctx.Elements.Slider.New(self, opts)
end

function Section:AddStepper(opts)
	return self.Ctx.Elements.Slider.NewStepper(self, opts)
end

function Section:AddKeybind(opts)
	return self.Ctx.Elements.Keybind.New(self, opts)
end

function Section:AddDropdown(opts)
	return self.Ctx.Elements.Dropdown.New(self, opts)
end

function Section:AddList(opts)
	if type(opts) == "table" and #opts > 0 and type(opts[1]) == "table" and opts[1].Type ~= nil then
		return self:AddItems(opts)
	end
	return self:AddDropdown(opts)
end

function Section:AddRadio(opts)
	return self.Ctx.Elements.Misc.NewRadio(self, opts)
end

function Section:AddTextBox(opts)
	return self.Ctx.Elements.TextBox.New(self, opts)
end

function Section:AddInput(opts)
	return self:AddTextBox(opts)
end

function Section:AddColorPicker(opts)
	return self.Ctx.Elements.ColorPicker.New(self, opts)
end

function Section:AddSeparator(text)
	return self.Ctx.Elements.Misc.NewSeparator(self, text)
end

function Section:AddLabel(text, valueText, infoText)
	if type(text) == "table" then
		return self.Ctx.Elements.Misc.NewInfo(self, text)
	end
	return self.Ctx.Elements.Misc.NewLabel(self, text, valueText, infoText)
end

function Section:AddInfo(opts)
	return self.Ctx.Elements.Misc.NewInfo(self, opts)
end

function Section:AddItems(items)
	local created = {}
	if type(items) ~= "table" then
		return created
	end

	for idx, item in ipairs(items) do
		if type(item) == "table" then
			local kind = string.lower(tostring(item.Type or ""))
			local obj = nil

			if kind == "toggle" then
				obj = self:AddToggle(item)
				if item.Keybind then
					obj:AddKeybind(item.Keybind)
				end
				if item.ColorPicker then
					obj:AddColorPicker(item.ColorPicker)
				end
			elseif kind == "button" then
				obj = self:AddButton(item)
				if item.SubButton then
					obj:AddButton(item.SubButton)
				end
			elseif kind == "slider" then
				obj = self:AddSlider(item)
			elseif kind == "stepper" then
				obj = self:AddStepper(item)
			elseif kind == "dropdown" or kind == "list" then
				obj = self:AddDropdown(item)
			elseif kind == "radio" then
				obj = self:AddRadio(item)
			elseif kind == "keybind" then
				obj = self:AddKeybind(item)
			elseif kind == "textbox" or kind == "input" then
				obj = self:AddTextBox(item)
			elseif kind == "colorpicker" or kind == "color" then
				obj = self:AddColorPicker(item)
			elseif kind == "separator" then
				obj = self:AddSeparator(item.Text)
			elseif kind == "info" or kind == "label" then
				if item.Value ~= nil or item.Info ~= nil or item.Subtitle ~= nil then
					obj = self:AddInfo(item)
				else
					obj = self:AddLabel(item.Text, item.Color)
				end
			end

			if obj then
				local key = item.Key or item.Text or item.Name or idx
				created[key] = obj
			end
		end
	end

	return created
end

function Section:AddElements(items)
	return self:AddItems(items)
end

return Section

