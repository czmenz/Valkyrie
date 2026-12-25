-- Valkyrie Halcyon | elements/textbox.lua
-- Informant.wtf style labeled text input box with placeholder and focus border highlight

local TextBox = {}
TextBox.__index = TextBox

function TextBox.New(section, opts)
	opts = opts or {}
	local ctx = section.Ctx
	local utils = ctx.Utils
	local theme = ctx.Theme
	local maid = ctx.Maid

	local text = opts.Text or opts.Name or "TextBox"
	local flag = opts.Flag or text
	local placeholder = opts.Placeholder or opts.PlaceHolder or "Enter text..."
	local default = tostring(opts.Default or "")
	local numeric = opts.Numeric == true
	local finishedOnly = opts.Finished == true
	local callback = opts.Callback

	local row = utils.Create("Frame", {
		Name = "TextBox_" .. tostring(text),
		Size = UDim2.new(1, 0, 0, 35),
		BackgroundTransparency = 1,
		LayoutOrder = section:_nextOrder(),
		ZIndex = 4,
		Parent = section.Container,
	})

	local titleLbl = utils.Create("TextLabel", {
		Size = UDim2.new(1, 0, 0, 14),
		BackgroundTransparency = 1,
		Font = theme.Font,
		TextSize = theme.SmallTextSize,
		Text = tostring(text),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 5,
		Parent = row,
	})
	theme:Bind(titleLbl, "TextColor3", "TextPrimary")

	local boxBorder = utils.Create("Frame", {
		Position = UDim2.fromOffset(0, 16),
		Size = UDim2.new(1, 0, 0, 19),
		BorderSizePixel = 0,
		ZIndex = 5,
		Parent = row,
	})
	theme:Bind(boxBorder, "BackgroundColor3", "ElementBorder")

	local boxBg = utils.Create("Frame", {
		Position = UDim2.fromOffset(1, 1),
		Size = UDim2.new(1, -2, 1, -2),
		BorderSizePixel = 0,
		ZIndex = 6,
		Parent = boxBorder,
	})
	theme:Bind(boxBg, "BackgroundColor3", "ElementBgDark")

	local inputBox = utils.Create("TextBox", {
		Position = UDim2.fromOffset(6, 0),
		Size = UDim2.new(1, -12, 1, 0),
		BackgroundTransparency = 1,
		Font = theme.Font,
		TextSize = theme.SmallTextSize,
		Text = default,
		PlaceholderText = tostring(placeholder),
		ClearTextOnFocus = opts.ClearOnFocus == true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		ClipsDescendants = true,
		ZIndex = 7,
		Parent = boxBg,
	})
	theme:Bind(inputBox, "TextColor3", "TextPrimary")
	theme:Bind(inputBox, "PlaceholderColor3", "TextMuted")

	local self = setmetatable({
		Section = section,
		Ctx = ctx,
		Row = row,
		Input = inputBox,
		Value = default,
		Flag = flag,
		Callback = callback,
		_callbacks = {},
	}, TextBox)

	function self:Set(val, silent)
		local str = tostring(val or "")
		if numeric then
			str = str:gsub("[^%d%.%-]", "")
		end
		self.Value = str
		if inputBox.Text ~= str then
			inputBox.Text = str
		end
		if not silent then
			utils.SafeCall(self.Callback, str)
			for _, fn in ipairs(self._callbacks) do
				utils.SafeCall(fn, str)
			end
		end
	end

	function self:Get()
		return self.Value
	end

	function self:OnChanged(fn)
		if type(fn) == "function" then
			table.insert(self._callbacks, fn)
		end
		return self
	end

	maid:Connect(inputBox.Focused, function()
		boxBorder.BackgroundColor3 = theme:Get("Accent")
	end)

	maid:Connect(inputBox.FocusLost, function(enterPressed)
		boxBorder.BackgroundColor3 = theme:Get("ElementBorder")
		self:Set(inputBox.Text, false)
	end)

	if not finishedOnly then
		maid:Connect(inputBox:GetPropertyChangedSignal("Text"), function()
			local txt = inputBox.Text
			if numeric then
				local cleaned = txt:gsub("[^%d%.%-]", "")
				if cleaned ~= txt then
					inputBox.Text = cleaned
					return
				end
			end
			self.Value = txt
			utils.SafeCall(self.Callback, txt)
			for _, fn in ipairs(self._callbacks) do
				utils.SafeCall(fn, txt)
			end
		end)
	end

	ctx.Config:Register(flag, {
		Type = "TextBox",
		IgnoreConfig = opts.IgnoreConfig,
		Get = function()
			return self.Value
		end,
		Set = function(v)
			self:Set(v)
		end,
	})

	if ctx.Library and ctx.Library.Options then
		ctx.Library.Options[flag] = self
	end

	return self
end

return TextBox

