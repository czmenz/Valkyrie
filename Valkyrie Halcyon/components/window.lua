-- Valkyrie Halcyon | components/window.lua
-- Main window frame, double border, titlebar, accent bar, tab strip, and popup layer

local Window = {}
Window.__index = Window

function Window.New(ctx, opts)
	opts = opts or {}
	local utils = ctx.Utils
	local theme = ctx.Theme
	local input = ctx.Input
	local maid = ctx.Maid

	local size = opts.Size or UDim2.fromOffset(540, 600)
	local title = opts.Title or "Valkyrie Halcyon"
	local toggleKey = opts.ToggleKey or Enum.KeyCode.RightShift

	local guiParent = utils.GetGuiParent()
	local screenGui = utils.Create("ScreenGui", {
		Name = "ValkyrieHalcyon_" .. tostring(math.random(1000, 9999)),
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		IgnoreGuiInset = true,
		DisplayOrder = 100,
		Parent = guiParent,
	})
	maid:Give(screenGui)

	-- Center default position
	local cam = utils.Services.Workspace and utils.Services.Workspace.CurrentCamera
	local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
	local startPos = opts.Position or UDim2.fromOffset(
		math.max(20, math.floor((vp.X - size.X.Offset) / 2)),
		math.max(20, math.floor((vp.Y - size.Y.Offset) / 2))
	)

	-- Outer 1px border frame
	local outerFrame = utils.Create("Frame", {
		Name = "MainWindow",
		Size = size,
		Position = startPos,
		BorderSizePixel = 0,
		Active = true,
		Parent = screenGui,
	})
	theme:Bind(outerFrame, "BackgroundColor3", "OuterBorder")

	-- Inner 1px border frame
	local innerBorder = utils.Create("Frame", {
		Name = "InnerBorder",
		Position = UDim2.fromOffset(1, 1),
		Size = UDim2.new(1, -2, 1, -2),
		BorderSizePixel = 0,
		Parent = outerFrame,
	})
	theme:Bind(innerBorder, "BackgroundColor3", "InnerBorder")

	-- Window body background
	local body = utils.Create("Frame", {
		Name = "Body",
		Position = UDim2.fromOffset(1, 1),
		Size = UDim2.new(1, -2, 1, -2),
		BorderSizePixel = 0,
		ClipsDescendants = false,
		Parent = innerBorder,
	})
	theme:Bind(body, "BackgroundColor3", "WindowBg")

	utils.Create("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(210, 210, 210)),
		}),
		Parent = body,
	})

	-- TitleBar
	local titleBar = utils.Create("Frame", {
		Name = "TitleBar",
		Size = UDim2.new(1, 0, 0, 24),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Parent = body,
	})

	local titleLabel = utils.Create("TextLabel", {
		Name = "Title",
		Position = UDim2.fromOffset(8, 0),
		Size = UDim2.new(1, -90, 1, 0),
		BackgroundTransparency = 1,
		Font = theme.Font,
		TextSize = theme.TextSize,
		Text = title,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		Parent = titleBar,
	})
	theme:Bind(titleLabel, "TextColor3", "TextPrimary")

	local subtitleLabel = utils.Create("TextLabel", {
		Name = "Subtitle",
		Position = UDim2.new(1, -128, 0, 0),
		Size = UDim2.fromOffset(120, 24),
		BackgroundTransparency = 1,
		Font = theme.Font,
		TextSize = theme.SmallTextSize,
		Text = opts.Subtitle or "",
		TextXAlignment = Enum.TextXAlignment.Right,
		TextYAlignment = Enum.TextYAlignment.Center,
		Parent = titleBar,
	})
	theme:Bind(subtitleLabel, "TextColor3", "TextMuted")

	-- Signature 1px Accent Line right below titlebar
	local accentLine = utils.Create("Frame", {
		Name = "AccentLine",
		Position = UDim2.fromOffset(6, 24),
		Size = UDim2.new(1, -12, 0, 1),
		BorderSizePixel = 0,
		Parent = body,
	})
	theme:Bind(accentLine, "BackgroundColor3", "Accent")

	-- Tab strip
	local tabStrip = utils.Create("Frame", {
		Name = "TabStrip",
		Position = UDim2.fromOffset(6, 29),
		Size = UDim2.new(1, -12, 0, 23),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 3,
		Parent = body,
	})
	utils.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 4),
		VerticalAlignment = Enum.VerticalAlignment.Bottom,
		Parent = tabStrip,
	})

	-- Main content container (1px border around active tab page)
	local contentBorder = utils.Create("Frame", {
		Name = "ContentBorder",
		Position = UDim2.fromOffset(6, 51),
		Size = UDim2.new(1, -12, 1, -57),
		BorderSizePixel = 0,
		ZIndex = 1,
		Parent = body,
	})
	theme:Bind(contentBorder, "BackgroundColor3", "SectionBorder")

	local contentFrame = utils.Create("Frame", {
		Name = "Content",
		Position = UDim2.fromOffset(1, 1),
		Size = UDim2.new(1, -2, 1, -2),
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 2,
		Parent = contentBorder,
	})
	theme:Bind(contentFrame, "BackgroundColor3", "ContentBg")

	-- Global popup layer above main window for dropdowns, colorpickers, keybind modes
	local popupLayer = utils.Create("Frame", {
		Name = "PopupLayer",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 200,
		Parent = screenGui,
	})

	input:MakeDraggable(titleBar, outerFrame, maid)

	local self = setmetatable({
		Ctx = ctx,
		ScreenGui = screenGui,
		Root = outerFrame,
		Body = body,
		TitleLabel = titleLabel,
		SubtitleLabel = subtitleLabel,
		TabStrip = tabStrip,
		ContentFrame = contentFrame,
		PopupLayer = popupLayer,
		Tabs = {},
		ActiveTab = nil,
		Visible = opts.Visible ~= false,
		ToggleKey = toggleKey,
		_onToggleCallbacks = {},
	}, Window)

	outerFrame.Visible = self.Visible

	maid:Connect(input.UIS.InputBegan, function(inputObj, gameProcessed)
		if gameProcessed then
			return
		end
		if ctx.IsBindingKey then
			return
		end
		if input.IsKeyMatch(inputObj, self.ToggleKey) then
			self:Toggle()
		end
	end)

	return self
end

function Window:AddTab(name)
	local tab = self.Ctx.Components.Tab.New(self, name, #self.Tabs + 1)
	table.insert(self.Tabs, tab)
	if not self.ActiveTab then
		tab:Select()
	end
	return tab
end

function Window:SetTitle(text)
	self.TitleLabel.Text = tostring(text or "")
end

function Window:SetSubtitle(text)
	self.SubtitleLabel.Text = tostring(text or "")
end

function Window:SetVisible(state)
	self.Visible = state and true or false
	self.Root.Visible = self.Visible
	if not self.Visible then
		self.Ctx.Input:CloseAllPopups()
	end
	for _, fn in ipairs(self._onToggleCallbacks) do
		self.Ctx.Utils.SafeCall(fn, self.Visible)
	end
end

function Window:Toggle()
	self:SetVisible(not self.Visible)
end

function Window:SetToggleKey(key)
	self.ToggleKey = key
end

function Window:OnToggle(fn)
	if type(fn) == "function" then
		table.insert(self._onToggleCallbacks, fn)
	end
end

function Window:Destroy()
	self.Ctx.Library:Unload()
end

return Window

