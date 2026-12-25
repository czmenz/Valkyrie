local Section = {}
Section.__index = Section

local function bindIcon(ctx, img, name)
	if ctx.Icons and ctx.Icons.Bind then
		ctx.Icons.Bind(img, name)
	elseif ctx.Icons and ctx.Icons.Get then
		img.Image = ctx.Icons.Get(name)
	end
end

function Section.New(pageOwner, columnFrame, title, order, opts)
	opts = opts or {}
	local ctx = pageOwner.Ctx
	local utils = ctx.Utils
	local theme = ctx.Theme
	local maid = ctx.Maid
	local config = ctx.Config

	local card = utils.Create("Frame", {
		Name = "Section_" .. tostring(title),
		Size = UDim2.new(1, 0, 0, 34),
		AutomaticSize = Enum.AutomaticSize.Y,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		LayoutOrder = order,
		ZIndex = 4,
		Parent = columnFrame,
	})
	utils.AddCorner(card, 8)
	local cardStroke = utils.AddStroke(card, theme:Get("Hairline"), 1, 0)
	theme:Bind(cardStroke, "Color", "Hairline")
	theme:Bind(card, "BackgroundColor3", "GroupBg")

	local header = utils.Create("Frame", {
		Name = "Header",
		Size = UDim2.new(1, 0, 0, 34),
		BorderSizePixel = 0,
		ZIndex = 5,
		Parent = card,
	})
	utils.AddCorner(header, 8)
	theme:Bind(header, "BackgroundColor3", "GroupHeaderBg")

	local headerBottomFill = utils.Create("Frame", {
		Position = UDim2.new(0, 0, 1, -8),
		Size = UDim2.new(1, 0, 0, 8),
		BorderSizePixel = 0,
		ZIndex = 5,
		Parent = header,
	})
	theme:Bind(headerBottomFill, "BackgroundColor3", "GroupHeaderBg")

	local iconBadge = utils.Create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 10, 0.5, 0),
		Size = UDim2.fromOffset(20, 20),
		BorderSizePixel = 0,
		ZIndex = 6,
		Parent = header,
	})
	utils.AddCorner(iconBadge, 999)
	theme:Bind(iconBadge, "BackgroundColor3", "AccentSoft")

	local headerIcon = utils.Create("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(12, 12),
		BackgroundTransparency = 1,
		ZIndex = 7,
		Parent = iconBadge,
	})
	bindIcon(ctx, headerIcon, opts.Icon or "user")
	theme:Bind(headerIcon, "ImageColor3", "Accent")

	local hasMaster = opts.HasToggle == true or opts.Toggle ~= nil or opts.MasterToggle ~= nil
	local headerTitle = utils.Create("TextLabel", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 38, 0.5, 0),
		Size = UDim2.new(1, hasMaster and -86 or -48, 0, 18),
		BackgroundTransparency = 1,
		Font = theme.BoldFont,
		TextSize = 12,
		Text = tostring(title or "General"),
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 6,
		Parent = header,
	})
	theme:Bind(headerTitle, "TextColor3", "TextPrimary")

	local headerLine = utils.Create("Frame", {
		Position = UDim2.new(0, 0, 1, -1),
		Size = UDim2.new(1, 0, 0, 1),
		BorderSizePixel = 0,
		ZIndex = 6,
		Parent = header,
	})
	theme:Bind(headerLine, "BackgroundColor3", "Hairline")

	local itemsHolder = utils.Create("Frame", {
		Name = "ItemsHolder",
		Position = UDim2.fromOffset(0, 34),
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 5,
		Parent = card,
	})
	utils.Create("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 0),
		Parent = itemsHolder,
	})

	local self = setmetatable({
		Tab = pageOwner.Tab or pageOwner,
		SubTab = pageOwner,
		Window = pageOwner.Window,
		Ctx = ctx,
		Title = tostring(title or "General"),
		Card = card,
		Header = header,
		ItemsHolder = itemsHolder,
		MasterToggle = nil,
		_itemOrder = 0,
	}, Section)

	if hasMaster then
		local tOpts = type(opts.Toggle) == "table" and opts.Toggle
			or (type(opts.MasterToggle) == "table" and opts.MasterToggle or {})
		local masterState = false
		if type(opts.Toggle) == "boolean" then
			masterState = opts.Toggle
		elseif type(opts.MasterToggle) == "boolean" then
			masterState = opts.MasterToggle
		elseif tOpts.Default ~= nil then
			masterState = tOpts.Default == true
		elseif opts.Default ~= nil then
			masterState = opts.Default == true
		end
		local masterFlag = tOpts.Flag or opts.Flag or (tostring(title) .. "_Master")
		local masterCb = tOpts.Callback or opts.Callback

		local trackBtn = utils.Create("TextButton", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -10, 0.5, 0),
			Size = UDim2.fromOffset(32, 17),
			BorderSizePixel = 0,
			AutoButtonColor = false,
			Text = "",
			ZIndex = 7,
			Parent = header,
		})
		utils.AddCorner(trackBtn, 999)

		local knob = utils.Create("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			Size = UDim2.fromOffset(13, 13),
			BorderSizePixel = 0,
			ZIndex = 8,
			Parent = trackBtn,
		})
		utils.AddCorner(knob, 999)
		theme:Bind(knob, "BackgroundColor3", "SwitchKnob")

		local masterObj = { Value = masterState }
		local function renderMaster(animate)
			local targetColor = masterObj.Value and theme:Get("Accent") or theme:Get("SwitchOff")
			local targetPos = masterObj.Value and UDim2.new(0, 17, 0.5, 0) or UDim2.new(0, 2, 0.5, 0)
			if animate then
				local info = TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
				utils.Tween(trackBtn, info, { BackgroundColor3 = targetColor })
				utils.Tween(knob, info, { Position = targetPos })
			else
				trackBtn.BackgroundColor3 = targetColor
				knob.Position = targetPos
			end
		end

		function masterObj:Set(val)
			self.Value = val == true
			renderMaster(true)
			utils.SafeCall(masterCb, self.Value)
		end

		function masterObj:Get()
			return self.Value
		end

		renderMaster(false)
		theme:OnChanged(function()
			renderMaster(false)
		end)

		maid:Connect(trackBtn.MouseButton1Click, function()
			masterObj:Set(not masterObj.Value)
		end)

		config:Register(masterFlag, {
			IgnoreConfig = opts.IgnoreConfig,
			Get = function()
				return masterObj:Get()
			end,
			Set = function(v)
				masterObj:Set(v)
			end,
		})
		ctx.Library.Toggles[masterFlag] = masterObj
		self.MasterToggle = masterObj
	end

	return self
end

function Section:CreateRowShell(opts, customHeight)
	opts = opts or {}
	local ctx = self.Ctx
	local utils = ctx.Utils
	local theme = ctx.Theme

	self._itemOrder += 1
	local order = self._itemOrder
	local h = customHeight or 30

	local row = utils.Create("Frame", {
		Name = "Row_" .. tostring(opts.Text or order),
		Size = UDim2.new(1, 0, 0, h),
		BackgroundTransparency = 1,
		LayoutOrder = order,
		ZIndex = 5,
		Parent = self.ItemsHolder,
	})

	if order > 1 then
		local topLine = utils.Create("Frame", {
			Position = UDim2.fromOffset(12, 0),
			Size = UDim2.new(1, -24, 0, 1),
			BorderSizePixel = 0,
			ZIndex = 5,
			Parent = row,
		})
		theme:Bind(topLine, "BackgroundColor3", "Hairline")
	end

	local label = utils.Create("TextLabel", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 12, 0.5, 0),
		Size = UDim2.new(1, -104, 0, 18),
		BackgroundTransparency = 1,
		Font = theme.Font,
		TextSize = theme.TextSize,
		Text = tostring(opts.Text or opts.Name or "Option"),
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 6,
		Parent = row,
	})
	theme:Bind(label, "TextColor3", "TextSecondary")

	return row, label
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

