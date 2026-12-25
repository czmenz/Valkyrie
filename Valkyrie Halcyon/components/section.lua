-- Valkyrie Halcyon | components/section.lua
-- Informant.wtf style groupbox with cutout title border and top accent line

local Section = {}
Section.__index = Section

function Section.New(tab, parentColumn, title, order)
	local ctx = tab.Ctx
	local utils = ctx.Utils
	local theme = ctx.Theme

	local titleText = tostring(title or "Section")
	local textSize = utils.GetTextSize(titleText, theme.Font, theme.SmallTextSize)
	local titleW = math.ceil(textSize.X) + 4

	local root = utils.Create("Frame", {
		Name = "Section_" .. titleText,
		Size = UDim2.new(1, 0, 0, 32),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = order,
		Parent = parentColumn,
	})

	-- Inner fill box starting at y=6 so the title straddles the top border line
	local fill = utils.Create("Frame", {
		Name = "Fill",
		Position = UDim2.fromOffset(0, 6),
		Size = UDim2.new(1, 0, 1, -6),
		BorderSizePixel = 0,
		ZIndex = 2,
		Parent = root,
	})
	theme:Bind(fill, "BackgroundColor3", "SectionBg")

	-- Crisp 1px perimeter lines (with cutout on top for title)
	local topLeftLine = utils.Create("Frame", {
		Name = "TopLeft",
		Position = UDim2.fromOffset(0, 6),
		Size = UDim2.fromOffset(8, 1),
		BorderSizePixel = 0,
		ZIndex = 4,
		Parent = root,
	})
	theme:Bind(topLeftLine, "BackgroundColor3", "SectionBorder")

	local topRightX = 12 + titleW + 4
	local topRightLine = utils.Create("Frame", {
		Name = "TopRight",
		Position = UDim2.fromOffset(topRightX, 6),
		Size = UDim2.new(1, -topRightX, 0, 1),
		BorderSizePixel = 0,
		ZIndex = 4,
		Parent = root,
	})
	theme:Bind(topRightLine, "BackgroundColor3", "SectionBorder")

	local leftLine = utils.Create("Frame", {
		Name = "LeftLine",
		Position = UDim2.fromOffset(0, 6),
		Size = UDim2.new(0, 1, 1, -6),
		BorderSizePixel = 0,
		ZIndex = 4,
		Parent = root,
	})
	theme:Bind(leftLine, "BackgroundColor3", "SectionBorder")

	local rightLine = utils.Create("Frame", {
		Name = "RightLine",
		Position = UDim2.new(1, -1, 0, 6),
		Size = UDim2.new(0, 1, 1, -6),
		BorderSizePixel = 0,
		ZIndex = 4,
		Parent = root,
	})
	theme:Bind(rightLine, "BackgroundColor3", "SectionBorder")

	local bottomLine = utils.Create("Frame", {
		Name = "BottomLine",
		Position = UDim2.new(0, 0, 1, -1),
		Size = UDim2.new(1, 0, 0, 1),
		BorderSizePixel = 0,
		ZIndex = 4,
		Parent = root,
	})
	theme:Bind(bottomLine, "BackgroundColor3", "SectionBorder")

	-- Title label sitting in the cutout gap
	local titleLabel = utils.Create("TextLabel", {
		Name = "Title",
		Position = UDim2.fromOffset(11, 0),
		Size = UDim2.fromOffset(titleW, 13),
		BackgroundTransparency = 1,
		Font = theme.Font,
		TextSize = theme.SmallTextSize,
		Text = titleText,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 5,
		Parent = root,
	})
	theme:Bind(titleLabel, "TextColor3", "TextPrimary")

	-- Signature crimson accent underline inside section header
	local headerAccent = utils.Create("Frame", {
		Name = "HeaderAccent",
		Position = UDim2.fromOffset(6, 15),
		Size = UDim2.new(1, -12, 0, 1),
		BorderSizePixel = 0,
		ZIndex = 4,
		Parent = root,
	})
	theme:Bind(headerAccent, "BackgroundColor3", "Accent")

	-- Elements container
	local container = utils.Create("Frame", {
		Name = "Container",
		Position = UDim2.fromOffset(0, 21),
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 3,
		Parent = root,
	})

	utils.Create("UIPadding", {
		PaddingLeft = UDim.new(0, 8),
		PaddingRight = UDim.new(0, 8),
		PaddingBottom = UDim.new(0, 9),
		Parent = container,
	})

	utils.Create("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 6),
		Parent = container,
	})

	return setmetatable({
		Tab = tab,
		Window = tab.Window,
		Ctx = ctx,
		Root = root,
		Container = container,
		_order = 0,
	}, Section)
end

function Section:_nextOrder()
	self._order += 1
	return self._order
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

function Section:AddKeybind(opts)
	return self.Ctx.Elements.Keybind.New(self, opts)
end

function Section:AddDropdown(opts)
	return self.Ctx.Elements.Dropdown.New(self, opts)
end

function Section:AddList(opts)
	-- Pokud je předán seznam definic ({ { Type = "Toggle", ... }, ... }), vytvoří všechny prvky najednou
	if type(opts) == "table" and #opts > 0 and type(opts[1]) == "table" and opts[1].Type ~= nil then
		return self:AddItems(opts)
	end
	return self:AddDropdown(opts)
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
			elseif kind == "dropdown" or kind == "list" then
				obj = self:AddDropdown(item)
			elseif kind == "keybind" then
				obj = self:AddKeybind(item)
			elseif kind == "textbox" or kind == "input" then
				obj = self:AddTextBox(item)
			elseif kind == "colorpicker" or kind == "color" then
				obj = self:AddColorPicker(item)
			elseif kind == "separator" then
				obj = self:AddSeparator(item.Text)
			elseif kind == "label" then
				obj = self:AddLabel(item.Text, item.Color)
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

function Section:AddLabel(text, color)
	return self.Ctx.Elements.Misc.NewLabel(self, text, color)
end

return Section

