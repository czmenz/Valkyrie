-- Valkyrie Halcyon | elements/button.lua
-- Informant.wtf style crisp bordered button with optional split sub-button

local Button = {}
Button.__index = Button

local function buildButtonBox(ctx, parent, text, callback)
	local utils = ctx.Utils
	local theme = ctx.Theme
	local maid = ctx.Maid

	local border = utils.Create("Frame", {
		Name = "BtnBorder",
		Size = UDim2.new(1, 0, 1, 0),
		BorderSizePixel = 0,
		ZIndex = 5,
		Parent = parent,
	})
	theme:Bind(border, "BackgroundColor3", "ElementBorder")

	local btn = utils.Create("TextButton", {
		Name = "BtnFill",
		Position = UDim2.fromOffset(1, 1),
		Size = UDim2.new(1, -2, 1, -2),
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Font = theme.Font,
		TextSize = theme.SmallTextSize,
		Text = tostring(text or "Button"),
		ZIndex = 6,
		Parent = border,
	})
	theme:Bind(btn, "BackgroundColor3", "ElementBg")
	theme:Bind(btn, "TextColor3", "TextPrimary")

	utils.Create("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(215, 215, 215)),
		}),
		Parent = btn,
	})

	maid:Connect(btn.MouseEnter, function()
		border.BackgroundColor3 = theme:Get("ElementBorderHover")
		btn.BackgroundColor3 = theme:Get("ElementHover")
	end)

	maid:Connect(btn.MouseLeave, function()
		border.BackgroundColor3 = theme:Get("ElementBorder")
		btn.BackgroundColor3 = theme:Get("ElementBg")
	end)

	maid:Connect(btn.MouseButton1Down, function()
		border.BackgroundColor3 = theme:Get("Accent")
	end)

	maid:Connect(btn.MouseButton1Up, function()
		border.BackgroundColor3 = theme:Get("ElementBorderHover")
	end)

	local cb = callback
	maid:Connect(btn.MouseButton1Click, function()
		utils.SafeCall(cb)
	end)

	return border, btn, function(newCb)
		cb = newCb
	end
end

function Button.New(section, opts)
	opts = opts or {}
	local ctx = section.Ctx
	local utils = ctx.Utils

	local text = opts.Text or opts.Name or "Button"
	local callback = opts.Callback

	local row = utils.Create("Frame", {
		Name = "ButtonRow_" .. tostring(text),
		Size = UDim2.new(1, 0, 0, 20),
		BackgroundTransparency = 1,
		LayoutOrder = section:_nextOrder(),
		ZIndex = 4,
		Parent = section.Container,
	})

	local leftHolder = utils.Create("Frame", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		ZIndex = 5,
		Parent = row,
	})

	local _, primaryBtn, setPrimaryCb = buildButtonBox(ctx, leftHolder, text, callback)

	local self = setmetatable({
		Section = section,
		Ctx = ctx,
		Row = row,
		LeftHolder = leftHolder,
		Button = primaryBtn,
		_setCb = setPrimaryCb,
	}, Button)

	function self:SetText(newText)
		self.Button.Text = tostring(newText or "")
	end

	function self:SetCallback(fn)
		self._setCb(fn)
	end

	-- Split button: puts a second button on the right half of the same row
	function self:AddButton(subOpts, subCallback)
		if type(subOpts) == "string" then
			subOpts = { Text = subOpts, Callback = subCallback }
		end
		subOpts = subOpts or {}

		self.LeftHolder.Size = UDim2.new(0.5, -3, 1, 0)
		local rightHolder = utils.Create("Frame", {
			Position = UDim2.new(0.5, 3, 0, 0),
			Size = UDim2.new(0.5, -3, 1, 0),
			BackgroundTransparency = 1,
			ZIndex = 5,
			Parent = self.Row,
		})
		local _, subBtn, setSubCb = buildButtonBox(
			ctx,
			rightHolder,
			subOpts.Text or subOpts.Name or "SubButton",
			subOpts.Callback
		)
		return {
			Button = subBtn,
			SetText = function(_, t)
				subBtn.Text = tostring(t or "")
			end,
			SetCallback = function(_, fn)
				setSubCb(fn)
			end,
		}
	end

	return self
end

return Button

