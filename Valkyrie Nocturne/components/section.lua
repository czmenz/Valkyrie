local Section = {}
Section.__index = Section

local function bindIcon(ctx, img, name)
	if ctx.Icons and ctx.Icons.Bind then
		ctx.Icons.Bind(img, name)
	elseif ctx.Icons and ctx.Icons.Get then
		img.Image = ctx.Icons.Get(name)
	end
end

function Section.New(tab, columnFrame, title, order, opts)
	opts = opts or {}
	local ctx = tab.Ctx
	local utils = ctx.Utils
	local theme = ctx.Theme

	local wrapper = utils.Create("Frame", {
		Name = "SectionGroup_" .. tostring(title),
		Size = UDim2.new(1, 0, 0, 24),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = order,
		ZIndex = 4,
		Parent = columnFrame,
	})

	local titleLbl = utils.Create("TextLabel", {
		Position = UDim2.fromOffset(14, 0),
		Size = UDim2.new(1, -28, 0, 10),
		BackgroundTransparency = 1,
		Font = theme.RegularFont,
		TextSize = theme.HeadingSize,
		Text = string.upper(tostring(title or "MAIN")),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 5,
		Parent = wrapper,
	})
	theme:Bind(titleLbl, "TextColor3", "TextMuted")

	local card = utils.Create("Frame", {
		Name = "Card_" .. tostring(title),
		Position = UDim2.fromOffset(0, 15),
		Size = UDim2.new(1, 0, 0, 12),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = theme:GetTransparency("GroupBg"),
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 4,
		Parent = wrapper,
	})
	utils.AddCorner(card, 15)
	local cardStroke = utils.AddStroke(card, theme:Get("WindowBorder"), 1, theme:GetTransparency("WindowBorder"))
	theme:Bind(cardStroke, "Color", "WindowBorder")
	theme:BindTransparency(cardStroke, "Transparency", "WindowBorder")
	theme:Bind(card, "BackgroundColor3", "GroupBg")
	theme:BindTransparency(card, "BackgroundTransparency", "GroupBg")

	local itemsHolder = utils.Create("Frame", {
		Name = "ItemsHolder",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 5,
		Parent = card,
	})
	utils.Create("UIPadding", {
		PaddingTop = UDim.new(0, 7),
		PaddingBottom = UDim.new(0, 7),
		Parent = itemsHolder,
	})
	utils.Create("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 0),
		Parent = itemsHolder,
	})

	return setmetatable({
		Tab = tab,
		Window = tab.Window,
		Ctx = ctx,
		Title = tostring(title or "MAIN"),
		Wrapper = wrapper,
		Card = card,
		ItemsHolder = itemsHolder,
		_rows = {},
		_itemOrder = 0,
	}, Section)
end

function Section:CreateRowShell(opts, customHeight)
	opts = opts or {}
	local ctx = self.Ctx
	local utils = ctx.Utils
	local theme = ctx.Theme

	self._itemOrder += 1
	local order = self._itemOrder
	local h = customHeight or 37

	local row = utils.Create("Frame", {
		Name = "Row_" .. tostring(opts.Text or order),
		Size = UDim2.new(1, 0, 0, h),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = order,
		ZIndex = 5,
		Parent = self.ItemsHolder,
	})
	theme:Bind(row, "BackgroundColor3", "SidebarActive")

	self.Ctx.Maid:Connect(row.MouseEnter, function()
		local targetTrans = 1 - theme:GetAlpha("SidebarActive") * 0.15
		utils.Tween(row, TweenInfo.new(0.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), { BackgroundTransparency = targetTrans })
	end)
	self.Ctx.Maid:Connect(row.MouseLeave, function()
		utils.Tween(row, TweenInfo.new(0.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), { BackgroundTransparency = 1 })
	end)

	local divider = nil
	if order > 1 then
		divider = utils.Create("Frame", {
			Position = UDim2.fromOffset(14, 0),
			Size = UDim2.new(1, -28, 0, 1),
			BackgroundTransparency = theme:GetTransparency("Divider"),
			BorderSizePixel = 0,
			ZIndex = 5,
			Parent = row,
		})
		theme:Bind(divider, "BackgroundColor3", "Divider")
		theme:BindTransparency(divider, "BackgroundTransparency", "Divider")
	end

	local labelText = tostring(opts.Text or opts.Name or "Option")
	local label = utils.Create("TextLabel", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 14, 0.5, 0),
		Size = UDim2.new(1, -110, 0, 18),
		BackgroundTransparency = 1,
		Font = theme.RegularFont,
		TextSize = theme.TextSize,
		Text = labelText,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 6,
		Parent = row,
	})
	theme:Bind(label, "TextColor3", "TextRow")

	table.insert(self._rows, { Frame = row, Label = labelText, Divider = divider })
	return row, label
end

function Section:FilterRows(query)
	local q = string.lower(tostring(query or ""))
	if q == "" then
		self.Wrapper.Visible = true
		for idx, entry in ipairs(self._rows) do
			entry.Frame.Visible = true
			if entry.Divider then
				entry.Divider.Visible = (idx > 1)
			end
		end
		return
	end

	local anyVisible = false
	local hasFirst = false
	for _, entry in ipairs(self._rows) do
		local match = string.find(string.lower(entry.Label), q, 1, true) ~= nil
			or string.find(string.lower(self.Title), q, 1, true) ~= nil
		entry.Frame.Visible = match
		if match then
			if entry.Divider then
				entry.Divider.Visible = hasFirst
			end
			hasFirst = true
			anyVisible = true
		end
	end
	self.Wrapper.Visible = anyVisible
end

function Section:AddSubMenu(text, buildFn)
	local ctx = self.Ctx
	local utils = ctx.Utils
	local theme = ctx.Theme
	local maid = ctx.Maid
	local input = ctx.Input
	local window = self.Window

	local row, titleLbl = self:CreateRowShell({ Text = text }, 37)
	titleLbl.Size = UDim2.new(1, -46, 0, 18)

	local rowBtn = utils.Create("TextButton", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 7,
		Parent = row,
	})

	local chev = utils.Create("ImageLabel", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -14, 0.5, 0),
		Size = UDim2.fromOffset(12, 12),
		BackgroundTransparency = 1,
		ZIndex = 8,
		Parent = row,
	})
	bindIcon(ctx, chev, "chevron-right")
	theme:Bind(chev, "ImageColor3", "TextMuted")

	local popupCard = utils.Create("Frame", {
		Size = UDim2.fromOffset(230, 30),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = theme:GetTransparency("PopupBg"),
		BorderSizePixel = 0,
		Visible = false,
		ClipsDescendants = true,
		ZIndex = 220,
		Parent = window.PopupLayer,
	})
	utils.AddCorner(popupCard, 12)
	local pStroke = utils.AddStroke(popupCard, theme:Get("WindowBorder"), 1, theme:GetTransparency("WindowBorder"))
	theme:Bind(pStroke, "Color", "WindowBorder")
	theme:BindTransparency(pStroke, "Transparency", "WindowBorder")
	theme:Bind(popupCard, "BackgroundColor3", "PopupBg")
	theme:BindTransparency(popupCard, "BackgroundTransparency", "PopupBg")
	if window.AddPopupShadow then
		window:AddPopupShadow(popupCard, 12, 219)
	end

	local itemsHolder = utils.Create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 221,
		Parent = popupCard,
	})
	utils.Create("UIPadding", {
		PaddingTop = UDim.new(0, 4),
		PaddingBottom = UDim.new(0, 4),
		Parent = itemsHolder,
	})
	utils.Create("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 0),
		Parent = itemsHolder,
	})

	local subSection = setmetatable({
		Tab = self.Tab,
		Window = window,
		Ctx = ctx,
		Title = tostring(text),
		Wrapper = popupCard,
		Card = popupCard,
		ItemsHolder = itemsHolder,
		_rows = {},
		_itemOrder = 0,
	}, Section)

	if type(buildFn) == "function" then
		buildFn(subSection)
	end

	local openState = false
	local function closeSub()
		if not openState then
			return
		end
		openState = false
		popupCard.Visible = false
		input:SyncBackdrop()
		utils.Tween(chev, TweenInfo.new(0.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), { ImageColor3 = theme:Get("TextMuted") })
	end

	input:RegisterPopup({
		IsOpen = function()
			return openState
		end,
		Close = closeSub,
	})

	maid:Connect(rowBtn.MouseEnter, function()
		utils.Tween(titleLbl, TweenInfo.new(0.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), { TextColor3 = theme:Get("TextPrimary") })
	end)
	maid:Connect(rowBtn.MouseLeave, function()
		if not openState then
			utils.Tween(titleLbl, TweenInfo.new(0.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), { TextColor3 = theme:Get("TextRow") })
		end
	end)
	maid:Connect(rowBtn.MouseButton1Click, function()
		if openState then
			closeSub()
			return
		end
		input:CloseAllPopups()
		openState = true
		local s = math.max(theme:GetScale(), 0.01)
		local abs = row.AbsolutePosition
		local sz = row.AbsoluteSize
		local ax, ay = abs.X / s, abs.Y / s
		local aw, ah = sz.X / s, sz.Y / s
		popupCard.Position = UDim2.fromOffset(ax + aw - 230, ay + ah + 1)
		popupCard.Visible = true
		input:SyncBackdrop()
		utils.Tween(chev, TweenInfo.new(0.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), { ImageColor3 = theme:Get("Accent") })
		utils.Tween(popupCard, TweenInfo.new(0.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
			Position = UDim2.fromOffset(ax + aw - 230, ay + ah + 4),
		})
	end)

	return subSection
end

function Section:AddToggle(opts)
	return self.Ctx.Elements.Toggle.New(self, opts)
end

function Section:AddButton(opts)
	return self.Ctx.Elements.Button.New(self, opts)
end

function Section:AddSlider(opts)
	return self.Ctx.Elements.Slider.New(self, opts)
end

function Section:AddDropdown(opts)
	return self.Ctx.Elements.Dropdown.New(self, opts)
end

function Section:AddKeybind(opts)
	return self.Ctx.Elements.Keybind.New(self, opts)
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

function Section:AddList(items)
	local created = {}
	if type(items) ~= "table" then
		return created
	end

	for _, item in ipairs(items) do
		if type(item) == "table" then
			local kind = string.lower(tostring(item.Type or ""))
			local obj = nil
			if kind == "toggle" or kind == "checkbox" then
				obj = self:AddToggle(item)
			elseif kind == "button" then
				obj = self:AddButton(item)
			elseif kind == "slider" then
				obj = self:AddSlider(item)
			elseif kind == "dropdown" or kind == "list" then
				obj = self:AddDropdown(item)
			elseif kind == "keybind" or kind == "bind" then
				obj = self:AddKeybind(item)
			elseif kind == "textbox" or kind == "input" then
				obj = self:AddTextBox(item)
			elseif kind == "colorpicker" or kind == "color" then
				obj = self:AddColorPicker(item)
			elseif kind == "separator" or kind == "divider" then
				obj = self:AddSeparator(item.Text or item.Label)
			elseif kind == "label" or kind == "text" then
				obj = self:AddLabel(item.Text or item.Label or "", item.Color)
			end
			if obj then
				local key = item.Flag or item.Text or item.Name
				if key then
					created[key] = obj
				else
					table.insert(created, obj)
				end
			end
		end
	end

	return created
end

function Section:AddItems(items)
	return self:AddList(items)
end

return Section

