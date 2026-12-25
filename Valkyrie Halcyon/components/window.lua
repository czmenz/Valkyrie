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
	local toggleKey = opts.ToggleKey or Enum.KeyCode.Insert
	local autoUnlockMouse = opts.AutoUnlockMouse ~= false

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

	local cam = utils.Services.Workspace and utils.Services.Workspace.CurrentCamera
	local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
	local startPos = opts.Position or UDim2.fromOffset(
		math.max(20, math.floor((vp.X - size.X.Offset) / 2)),
		math.max(20, math.floor((vp.Y - size.Y.Offset) / 2))
	)

	local outerFrame = utils.Create("Frame", {
		Name = "MainWindow",
		Size = size,
		Position = startPos,
		BorderSizePixel = 0,
		Active = true,
		Parent = screenGui,
	})
	theme:Bind(outerFrame, "BackgroundColor3", "OuterBorder")

	local uiScale = utils.Create("UIScale", {
		Scale = 1,
		Parent = outerFrame,
	})

	local innerBorder = utils.Create("Frame", {
		Name = "InnerBorder",
		Position = UDim2.fromOffset(1, 1),
		Size = UDim2.new(1, -2, 1, -2),
		BorderSizePixel = 0,
		Parent = outerFrame,
	})
	theme:Bind(innerBorder, "BackgroundColor3", "InnerBorder")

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

	local accentLine = utils.Create("Frame", {
		Name = "AccentLine",
		Position = UDim2.fromOffset(6, 24),
		Size = UDim2.new(1, -12, 0, 1),
		BorderSizePixel = 0,
		Parent = body,
	})
	theme:Bind(accentLine, "BackgroundColor3", "Accent")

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

	local popupLayer = utils.Create("Frame", {
		Name = "PopupLayer",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 200,
		Parent = screenGui,
	})

	input:MakeDraggable(titleBar, outerFrame, maid)

	local initialVisible = opts.Visible ~= false
	local self = setmetatable({
		Ctx = ctx,
		ScreenGui = screenGui,
		Root = outerFrame,
		UIScale = uiScale,
		Body = body,
		TitleLabel = titleLabel,
		SubtitleLabel = subtitleLabel,
		TabStrip = tabStrip,
		ContentFrame = contentFrame,
		PopupLayer = popupLayer,
		Tabs = {},
		ActiveTab = nil,
		Visible = initialVisible,
		ToggleKey = toggleKey,
		AutoUnlockMouse = autoUnlockMouse,
		_animToken = 0,
		_savedPos = startPos,
		_prevMouseBehavior = nil,
		_prevMouseIcon = nil,
		_onToggleCallbacks = {},
	}, Window)

	outerFrame.Visible = initialVisible
	if initialVisible then
		uiScale.Scale = 0.94
		outerFrame.Position = UDim2.fromOffset(startPos.X.Offset, startPos.Y.Offset + 10)
		local info = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		utils.Tween(uiScale, info, { Scale = 1 })
		utils.Tween(outerFrame, info, { Position = startPos })
	end

	local uis = input.UIS
	local runService = utils.Services.RunService

	local function applyMouseUnlock()
		if not self.AutoUnlockMouse or not uis then
			return
		end
		if self._prevMouseBehavior == nil then
			self._prevMouseBehavior = uis.MouseBehavior
			self._prevMouseIcon = uis.MouseIconEnabled
		end
		if uis.MouseBehavior ~= Enum.MouseBehavior.Default then
			uis.MouseBehavior = Enum.MouseBehavior.Default
		end
		if not uis.MouseIconEnabled then
			uis.MouseIconEnabled = true
		end
	end

	local function restoreMouseState()
		if not uis then
			return
		end
		if self._prevMouseBehavior ~= nil then
			pcall(function()
				uis.MouseBehavior = self._prevMouseBehavior
			end)
			self._prevMouseBehavior = nil
		end
		if self._prevMouseIcon ~= nil then
			pcall(function()
				uis.MouseIconEnabled = self._prevMouseIcon
			end)
			self._prevMouseIcon = nil
		end
	end

	self._restoreMouse = restoreMouseState
	maid:Give(restoreMouseState)

	if runService then
		maid:Connect(runService.RenderStepped, function()
			if self.Visible and self.AutoUnlockMouse then
				applyMouseUnlock()
			end
		end)
	end

	maid:Connect(uis.InputBegan, function(inputObj, gameProcessed)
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

function Window:SetAutoUnlockMouse(state)
	self.AutoUnlockMouse = state and true or false
	if not self.AutoUnlockMouse and self._restoreMouse then
		self._restoreMouse()
	end
end

function Window:SetVisible(state)
	local target = state and true or false
	if self.Visible == target then
		return
	end
	self.Visible = target
	self._animToken += 1
	local token = self._animToken
	local utils = self.Ctx.Utils

	if target then
		local basePos = self._savedPos or self.Root.Position
		self.UIScale.Scale = 0.94
		self.Root.Position = UDim2.fromOffset(basePos.X.Offset, basePos.Y.Offset + 10)
		self.Root.Visible = true

		local info = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		utils.Tween(self.UIScale, info, { Scale = 1 })
		utils.Tween(self.Root, info, { Position = basePos })
	else
		self.Ctx.Input:CloseAllPopups()
		self._savedPos = self.Root.Position
		if self._restoreMouse then
			self._restoreMouse()
		end

		local closePos = UDim2.fromOffset(self._savedPos.X.Offset, self._savedPos.Y.Offset + 10)
		local info = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		utils.Tween(self.UIScale, info, { Scale = 0.94 })
		local tw = utils.Tween(self.Root, info, { Position = closePos })
		if tw then
			tw.Completed:Connect(function()
				if self._animToken == token and not self.Visible and self.Root then
					self.Root.Visible = false
					self.Root.Position = self._savedPos
					self.UIScale.Scale = 1
				end
			end)
		else
			self.Root.Visible = false
			self.UIScale.Scale = 1
		end
	end

	for _, fn in ipairs(self._onToggleCallbacks) do
		utils.SafeCall(fn, self.Visible)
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
