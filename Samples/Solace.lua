local okApi, api = pcall(game.HttpGet, game, "https://api.github.com/repos/czmenz/Valkyrie/commits/main")
local sha = (okApi and type(api) == "string" and api:match('"sha"%s*:%s*"([0-9a-f]+)"'))
if not sha then
	local okFeed, feed = pcall(game.HttpGet, game, "https://github.com/czmenz/Valkyrie/commits/main.atom")
	sha = (okFeed and type(feed) == "string" and feed:match("Commit/([0-9a-f]+)")) or "main"
end
local Solace = loadstring(game:HttpGet("https://cdn.jsdelivr.net/gh/czmenz/Valkyrie@" .. sha .. "/Valkyrie%20Solace/main.lua"))()

local LoadingSteps = {
	{ Text = "Initializing core modules...", Duration = 0.75 },
	{ Text = "Building macOS sidebar tree...", Duration = 0.85 },
	{ Text = "Preparing grouped controls...", Duration = 0.75 },
	{ Text = "Finalizing interface...", Duration = 0.65 },
}

Solace:Loading({
	Title = "Valkyrie Solace",
	Subtitle = "v1.0",
	ThemeMode = "Light",
	Accent = Color3.fromRGB(0, 122, 255),
	Steps = LoadingSteps,
})

local Window = Solace:Init({
	Title = "Valkyrie Solace",
	Subtitle = "v1.0",
	ThemeMode = "Light",
	Accent = Color3.fromRGB(0, 122, 255),
	Size = UDim2.fromOffset(760, 560),
	ToggleKey = Enum.KeyCode.Insert,
	ConfigFolder = "ValkyrieSolace",
	AutoUnlockMouse = true,
	Watermark = true,
	KeybindList = false,
	Spectators = false,
	Visible = true,
})

local GeneralSection = Window:AddSidebarSection("General")
local PreviewTab = GeneralSection:AddTab("Preview", {
	Title = "Valkyrie Solace",
	Subtitle = "macOS Settings UI",
	Icon = "sparkles",
})
local ComponentsTab = GeneralSection:AddTab("Components", {
	Title = "Components",
	Subtitle = "Sliders, inputs, and keybinds",
	Icon = "sliders-horizontal",
})
local OverlaysTab = GeneralSection:AddTab("Overlays", {
	Title = "Overlays",
	Subtitle = "Watermark, keybinds, and spectators",
	Icon = "layers",
})

local SystemSection = Window:AddSidebarSection("System")
local AppearanceTab = SystemSection:AddTab("Appearance", {
	Title = "Appearance",
	Subtitle = "Light, Dark, and Accent",
	Icon = "palette",
})
local NestedOne = AppearanceTab:AddSubPage("Theme Presets", {
	Title = "Theme Presets",
	Subtitle = "Quick style switches",
	Icon = "wrench",
})
local NestedTwo = NestedOne:AddSubPage("Color Details", {
	Title = "Color Details",
	Subtitle = "Custom swatches",
	Icon = "eye",
})
local ConfigsTab = SystemSection:AddTab("Configs", {
	Title = "Configs",
	Subtitle = "Save and load presets",
	Icon = "folder",
})

local Group1 = PreviewTab:AddGroup("")
Group1:AddList({
	{
		Type = "Toggle",
		Text = "Enable Feature",
		Default = true,
	},
	{
		Type = "Toggle",
		Text = "Secondary Switch",
		Default = false,
		Keybind = { Default = Enum.KeyCode.Q, Mode = "Toggle" },
	},
	{
		Type = "Info",
		Text = "Framework Status",
		Value = "Ready",
		InfoText = "All Solace UI components are active.",
	},
})

local Group2 = PreviewTab:AddGroup("")
Group2:AddList({
	{
		Type = "Stepper",
		Text = "Multiplier",
		Subtitle = "Step value with arrows or input",
		Min = 0.5,
		Max = 10.0,
		Default = 3.00,
		Increment = 0.25,
		Rounding = 2,
		Unit = "x",
	},
	{
		Type = "Toggle",
		Text = "Auto Unlock Mouse",
		Default = true,
		Callback = function(state)
			Window:SetAutoUnlockMouse(state)
		end,
	},
})

local Group3 = PreviewTab:AddGroup("")
Group3:AddList({
	{
		Type = "Info",
		Text = "Active Mode",
		Subtitle = "Hover or click info icon for details",
		Value = "Standard",
		InfoText = "Solace supports both Light and Dark macOS themes.",
	},
	{
		Type = "Dropdown",
		Text = "Single Picker",
		Values = { "Option A", "Option B", "Option C" },
		Default = "Option A",
	},
	{
		Type = "Dropdown",
		Text = "Multi Picker",
		Values = { "Boxes", "Names", "Tracers", "Distance" },
		Multi = true,
		Default = { "Boxes", "Names" },
	},
	{
		Type = "TextBox",
		Text = "Custom Text",
		Subtitle = "Saved inside config JSON",
		Placeholder = "Enter text...",
		Default = "",
	},
	{
		Type = "Radio",
		Text = "Alignment",
		Values = { "Option 1", "Option 2" },
		Default = "Option 1",
	},
	{
		Type = "Dropdown",
		Text = "Profile",
		Values = { "Balanced", "Minimal", "Expanded" },
		Default = "Balanced",
	},
})

local CompGroup = ComponentsTab:AddGroup("Interactive Controls")
CompGroup:AddList({
	{
		Type = "Slider",
		Text = "Smooth Slider",
		Subtitle = "Drag knob along track",
		Min = 0,
		Max = 100,
		Default = 45,
		Increment = 1,
		Rounding = 0,
		Suffix = "%",
	},
	{
		Type = "Keybind",
		Text = "Action Keybind",
		Subtitle = "Right-click to switch mode",
		Default = Enum.KeyCode.F,
		Mode = "Hold",
	},
	{
		Type = "ColorPicker",
		Text = "Highlight Swatch",
		Default = Color3.fromRGB(0, 122, 255),
	},
	{
		Type = "Button",
		Text = "Notify",
		RowText = "Actions",
		Subtitle = "Trigger a banner toast",
		Primary = true,
		Callback = function()
			Window:Notify({
				Title = "Valkyrie Solace",
				Content = "Notification preview triggered.",
				Type = "Success",
				Duration = 3,
			})
		end,
		SubButton = {
			Text = "Reset",
			Callback = function()
				Window:Notify({
					Title = "Reset",
					Content = "Controls reset to defaults.",
					Type = "Info",
					Duration = 2,
				})
			end,
		},
	},
})

local OverlayGroup = OverlaysTab:AddGroup("Floating Overlays")
OverlayGroup:AddList({
	{
		Type = "Toggle",
		Text = "Show Watermark",
		Default = true,
		Callback = function(state)
			Window:SetWatermarkVisible(state)
		end,
	},
	{
		Type = "Toggle",
		Text = "Preview Keybind List",
		Default = false,
		Callback = function(state)
			Window:SetKeybindListVisible(state)
		end,
	},
	{
		Type = "Toggle",
		Text = "Preview Spectators",
		Default = false,
		Callback = function(state)
			if state then
				Window:SetSpectators({ "Viewer_01", "Observer_02" })
			else
				Window:SetSpectators({})
			end
			Window:SetSpectatorsVisible(state)
		end,
	},
	{
		Type = "Button",
		Text = "Replay Loading",
		RowText = "Loading Card",
		Primary = true,
		Callback = function()
			task.spawn(function()
				Solace:Loading({
					Title = "Valkyrie Solace",
					Subtitle = "v1.0",
					ThemeMode = Window.Theme.Mode,
					Accent = Window.Theme:Get("Accent"),
					Steps = LoadingSteps,
				})
			end)
		end,
	},
})

local AppearanceGroup = AppearanceTab:AddGroup("Theme & Menu")
AppearanceGroup:AddList({
	{
		Type = "Radio",
		Text = "Appearance Mode",
		Subtitle = "Switch macOS Light or Dark mode live",
		Values = { "Light", "Dark" },
		Default = "Light",
		Callback = function(mode)
			Window:SetThemeMode(mode)
		end,
	},
	{
		Type = "ColorPicker",
		Text = "Accent Color",
		Default = Window.Theme:Get("Accent"),
		Callback = function(color)
			Window:SetAccent(color)
		end,
	},
	{
		Type = "Keybind",
		Text = "Menu Keybind",
		Default = Enum.KeyCode.Insert,
		NoUI = true,
		NoModeMenu = true,
		IgnoreConfig = true,
		ChangedCallback = function(newKey)
			if newKey then
				Window:SetToggleKey(newKey)
			end
		end,
	},
	{
		Type = "Button",
		Text = "Unload UI",
		RowText = "Session",
		Callback = function()
			Window:Unload()
		end,
	},
})

NestedOne:AddGroup("Presets"):AddList({
	{
		Type = "Button",
		Text = "Blue Light",
		RowText = "Apple Default",
		Primary = true,
		Callback = function()
			Window:SetThemeMode("Light")
			Window:SetAccent(Color3.fromRGB(0, 122, 255))
		end,
	},
	{
		Type = "Button",
		Text = "Indigo Dark",
		RowText = "Midnight Style",
		Callback = function()
			Window:SetThemeMode("Dark")
			Window:SetAccent(Color3.fromRGB(94, 92, 230))
		end,
	},
})

NestedTwo:AddGroup("Swatches"):AddList({
	{
		Type = "ColorPicker",
		Text = "Custom Tint",
		Default = Color3.fromRGB(52, 199, 89),
		Callback = function(c)
			Window:SetAccent(c)
		end,
	},
})

local ConfigGroup = ConfigsTab:AddGroup("Configuration")
local ConfigControls
local function refreshConfigs(selectName)
	if ConfigControls and ConfigControls["Saved Configs"] then
		ConfigControls["Saved Configs"]:Refresh(Window:ListConfigs(), selectName)
	end
end

ConfigControls = ConfigGroup:AddList({
	{
		Type = "TextBox",
		Text = "Config Name",
		Placeholder = "default",
		Default = "default",
		IgnoreConfig = true,
	},
	{
		Type = "Dropdown",
		Text = "Saved Configs",
		Values = Window:ListConfigs(),
		IgnoreConfig = true,
	},
	{
		Type = "Button",
		Text = "Save",
		RowText = "Manage",
		Primary = true,
		Callback = function()
			local name = ConfigControls["Config Name"]:Get()
			if name == "" then
				name = tostring(ConfigControls["Saved Configs"]:Get() or "default")
			end
			local ok, err = Window:SaveConfig(name)
			if ok then
				refreshConfigs(name)
				Window:Notify({ Title = "Config", Content = "Saved: " .. name, Type = "Success" })
			else
				Window:Notify({ Title = "Config Error", Content = tostring(err), Type = "Danger" })
			end
		end,
		SubButton = {
			Text = "Load",
			Callback = function()
				local name = tostring(ConfigControls["Saved Configs"]:Get() or "")
				if name == "" then
					name = ConfigControls["Config Name"]:Get()
				end
				local ok, err = Window:LoadConfig(name)
				if ok then
					Window:Notify({ Title = "Config", Content = "Loaded: " .. name, Type = "Success" })
				else
					Window:Notify({ Title = "Config Error", Content = tostring(err), Type = "Danger" })
				end
			end,
		},
	},
	{
		Type = "Button",
		Text = "Delete",
		RowText = "Maintenance",
		Callback = function()
			local name = tostring(ConfigControls["Saved Configs"]:Get() or "")
			local ok, err = Window:DeleteConfig(name)
			if ok then
				refreshConfigs()
				Window:Notify({ Title = "Config", Content = "Deleted: " .. name, Type = "Warning" })
			else
				Window:Notify({ Title = "Config Error", Content = tostring(err), Type = "Danger" })
			end
		end,
		SubButton = {
			Text = "Refresh",
			Callback = function()
				refreshConfigs()
			end,
		},
	},
	{
		Type = "Button",
		Text = "Set Autoload",
		RowText = "Startup",
		Callback = function()
			local name = tostring(ConfigControls["Saved Configs"]:Get() or "")
			if name ~= "" and name ~= "None" then
				Window:SetAutoload(name)
				Window:Notify({ Title = "Autoload", Content = "Set to: " .. name, Type = "Info" })
			end
		end,
	},
})

do
	local Players = Window.Utils.Services.Players
	local RunService = Window.Utils.Services.RunService
	local Stats = Window.Utils.Services.Stats

	local lp = Players and Players.LocalPlayer
	local playerName = lp and lp.Name or "User"

	local frameCount = 0
	local lastTick = os.clock()
	local currentFps = 60

	Window.Maid:Connect(RunService.RenderStepped, function()
		frameCount += 1
		local now = os.clock()
		local dt = now - lastTick
		if dt >= 0.5 then
			currentFps = math.floor(frameCount / dt + 0.5)
			frameCount = 0
			lastTick = now

			local pingMs = 0
			pcall(function()
				local net = Stats and Stats.Network
				local serverStats = net and net.ServerStatsItem
				local dataPing = serverStats and serverStats["Data Ping"]
				if dataPing then
					pingMs = math.floor(dataPing:GetValue() + 0.5)
				end
			end)

			Window:SetWatermarkText(
				string.format("Valkyrie Solace | v1.0 | %s | %d fps | %dms", playerName, currentFps, pingMs)
			)
		end
	end)
end

Window:LoadAutoload()

