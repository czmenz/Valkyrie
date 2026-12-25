local Halcyon = loadstring(game:HttpGet("https://raw.githubusercontent.com/czmenz/Valkyrie/main/Valkyrie%20Halcyon/main.lua"))()

local LoadingSteps = {
	{ Text = "Initializing core services...", Duration = 0.75 },
	{ Text = "Loading UI components...", Duration = 0.85 },
	{ Text = "Preparing theme and overlays...", Duration = 0.75 },
	{ Text = "Finalizing interface...", Duration = 0.65 },
}

Halcyon:Loading({
	Title = "Valkyrie Halcyon",
	Subtitle = "v1.0",
	Accent = Color3.fromRGB(220, 42, 42),
	Steps = LoadingSteps,
})

local Window = Halcyon:Init({
	Title = "Valkyrie Halcyon",
	Subtitle = "v1.0",
	Size = UDim2.fromOffset(540, 590),
	ToggleKey = Enum.KeyCode.Insert,
	ConfigFolder = "ValkyrieHalcyon",
	Accent = Color3.fromRGB(220, 42, 42),
	AutoUnlockMouse = true,
	Watermark = true,
	KeybindList = false,
	Spectators = false,
	Visible = true,
})

local MainTab = Window:AddTab("Main")
local PreviewTab = Window:AddTab("Preview")
local VisualsTab = Window:AddTab("Visuals")
local SettingsTab = Window:AddTab("Settings")

local General = MainTab:AddLeftSection("General")
local Combat = MainTab:AddLeftSection("Combat")
local Movement = MainTab:AddLeftSection("Movement")
local Safety = MainTab:AddLeftSection("Safety")

local Utilities = MainTab:AddRightSection("Utilities")
local Weapon = MainTab:AddRightSection("Weapon")
local Automation = MainTab:AddRightSection("Automation")
local Diagnostics = MainTab:AddRightSection("Diagnostics")

local PreviewControls = PreviewTab:AddLeftSection("Controls")
local PreviewBinds = PreviewTab:AddLeftSection("Keybinds & Colors")
local PreviewDropdowns = PreviewTab:AddRightSection("Dropdowns & Groups")
local PreviewOverlays = PreviewTab:AddRightSection("Overlays & Loading")

local Overlay = VisualsTab:AddLeftSection("Overlay")
local World = VisualsTab:AddRightSection("World")

local Menu = SettingsTab:AddLeftSection("Menu")
local Configs = SettingsTab:AddRightSection("Configs")

local GeneralControls, UtilitiesControls

GeneralControls = General:AddList({
	{
		Type = "Toggle",
		Text = "Feature Enabled",
		Default = false,
		Keybind = { Default = Enum.KeyCode.Q, Mode = "Toggle" },
		Callback = function(state)
			if UtilitiesControls and UtilitiesControls.Status then
				UtilitiesControls.Status:SetText("Status: " .. (state and "Active" or "Idle"))
			end
		end,
	},
	{
		Type = "Toggle",
		Text = "Highlight Accent",
		Default = true,
		ColorPicker = { Default = Color3.fromRGB(220, 42, 42) },
	},
	{
		Type = "Slider",
		Text = "Speed Multiplier",
		Min = 0.1,
		Max = 5.0,
		Default = 1.0,
		Increment = 0.1,
		Rounding = 1,
		Suffix = "x",
	},
	{
		Type = "Separator",
		Text = "Selection",
	},
	{
		Type = "Dropdown",
		Text = "Target Mode",
		Values = { "Closest", "Lowest HP", "Crosshair", "Random" },
		Default = "Closest",
	},
	{
		Type = "Dropdown",
		Text = "Active Channels",
		Values = { "Primary", "Secondary", "Tertiary", "Debug" },
		Multi = true,
		Default = { "Primary" },
	},
	{
		Type = "Button",
		Text = "Run Action",
		Callback = function()
			Window:Notify({
				Title = "Valkyrie Halcyon",
				Content = "Action executed successfully.",
				Type = "Success",
				Duration = 3,
			})
		end,
		SubButton = {
			Text = "Reset",
			Callback = function()
				GeneralControls["Feature Enabled"]:Set(false)
				GeneralControls["Speed Multiplier"]:Set(1.0)
				Window:Notify({
					Title = "Reset",
					Content = "Default values restored.",
					Type = "Info",
					Duration = 2.5,
				})
			end,
		},
	},
})

Combat:AddList({
	{
		Type = "Toggle",
		Text = "Silent Aim",
		Default = false,
		Keybind = { Default = Enum.KeyCode.E, Mode = "Hold" },
	},
	{
		Type = "Toggle",
		Text = "Triggerbot",
		Default = false,
		Keybind = { Default = Enum.KeyCode.T, Mode = "Hold" },
	},
	{
		Type = "Toggle",
		Text = "Team Check",
		Default = true,
	},
	{
		Type = "Toggle",
		Text = "Wall Check",
		Default = true,
	},
	{
		Type = "Slider",
		Text = "FOV Radius",
		Min = 10,
		Max = 450,
		Default = 120,
		Increment = 5,
		Rounding = 0,
		Suffix = "px",
	},
	{
		Type = "Slider",
		Text = "Smoothing",
		Min = 0,
		Max = 100,
		Default = 25,
		Increment = 1,
		Rounding = 0,
		Suffix = "%",
	},
	{
		Type = "Slider",
		Text = "Hit Chance",
		Min = 1,
		Max = 100,
		Default = 85,
		Increment = 1,
		Rounding = 0,
		Suffix = "%",
	},
	{
		Type = "Dropdown",
		Text = "Hitboxes",
		Values = { "Head", "UpperTorso", "LowerTorso", "Arms", "Legs" },
		Multi = true,
		Default = { "Head", "UpperTorso" },
	},
})

Movement:AddList({
	{
		Type = "Toggle",
		Text = "Speed Hack",
		Default = false,
		Keybind = { Default = Enum.KeyCode.Z, Mode = "Toggle" },
	},
	{
		Type = "Slider",
		Text = "Walk Speed",
		Min = 16,
		Max = 150,
		Default = 24,
		Increment = 1,
		Rounding = 0,
	},
	{
		Type = "Toggle",
		Text = "Fly",
		Default = false,
		Keybind = { Default = Enum.KeyCode.V, Mode = "Toggle" },
	},
	{
		Type = "Slider",
		Text = "Fly Speed",
		Min = 10,
		Max = 200,
		Default = 55,
		Increment = 5,
		Rounding = 0,
	},
	{
		Type = "Toggle",
		Text = "Infinite Jump",
		Default = false,
	},
	{
		Type = "Toggle",
		Text = "NoClip",
		Default = false,
		Keybind = { Default = Enum.KeyCode.N, Mode = "Toggle" },
	},
	{
		Type = "Slider",
		Text = "Jump Power",
		Min = 50,
		Max = 200,
		Default = 50,
		Increment = 5,
		Rounding = 0,
	},
})

Safety:AddList({
	{
		Type = "Toggle",
		Text = "Anti AFK",
		Default = true,
	},
	{
		Type = "Toggle",
		Text = "Staff Watcher",
		Default = false,
	},
	{
		Type = "Dropdown",
		Text = "Alert Action",
		Values = { "Notify", "Server Hop", "Disconnect" },
		Default = "Notify",
	},
	{
		Type = "Button",
		Text = "Server Hop",
		Callback = function()
			Window:Notify({ Title = "Safety", Content = "Server hop triggered.", Type = "Warning", Duration = 2.5 })
		end,
		SubButton = {
			Text = "Rejoin",
			Callback = function()
				Window:Notify({ Title = "Safety", Content = "Rejoin triggered.", Type = "Info", Duration = 2.5 })
			end,
		},
	},
})

UtilitiesControls = Utilities:AddList({
	{
		Type = "Keybind",
		Text = "Quick Bind",
		Default = Enum.KeyCode.F,
		Mode = "Hold",
		Callback = function(isActive)
			if UtilitiesControls and UtilitiesControls.Status then
				UtilitiesControls.Status:SetText("Status: " .. (isActive and "Quick Bind Held" or "Idle"))
			end
		end,
	},
	{
		Type = "TextBox",
		Text = "Custom Label",
		Placeholder = "Enter custom text...",
		Default = "",
		Finished = true,
		Callback = function(text)
			if text ~= "" and UtilitiesControls and UtilitiesControls.Status then
				UtilitiesControls.Status:SetText("Text: " .. text)
			end
		end,
	},
	{
		Type = "ColorPicker",
		Text = "Primary Color",
		Default = Color3.fromRGB(255, 255, 255),
	},
	{
		Type = "Separator",
		Text = "Info",
	},
	{
		Type = "Label",
		Key = "Status",
		Text = "Status: Idle",
	},
	{
		Type = "Label",
		Key = "Hint",
		Text = "Press Insert to toggle menu.",
		Color = Color3.fromRGB(150, 150, 150),
	},
})

Weapon:AddList({
	{
		Type = "Toggle",
		Text = "No Recoil",
		Default = false,
	},
	{
		Type = "Toggle",
		Text = "No Spread",
		Default = false,
	},
	{
		Type = "Toggle",
		Text = "Rapid Fire",
		Default = false,
	},
	{
		Type = "Slider",
		Text = "Recoil Scale",
		Min = 0,
		Max = 100,
		Default = 100,
		Increment = 5,
		Rounding = 0,
		Suffix = "%",
	},
	{
		Type = "Slider",
		Text = "Spread Scale",
		Min = 0,
		Max = 100,
		Default = 100,
		Increment = 5,
		Rounding = 0,
		Suffix = "%",
	},
	{
		Type = "Slider",
		Text = "Fire Rate Mult",
		Min = 1.0,
		Max = 3.0,
		Default = 1.0,
		Increment = 0.1,
		Rounding = 1,
		Suffix = "x",
	},
	{
		Type = "Toggle",
		Text = "Instant Reload",
		Default = false,
	},
})

Automation:AddList({
	{
		Type = "Toggle",
		Text = "Auto Collect",
		Default = false,
	},
	{
		Type = "Slider",
		Text = "Collect Range",
		Min = 5,
		Max = 100,
		Default = 25,
		Increment = 5,
		Rounding = 0,
		Suffix = "m",
	},
	{
		Type = "Toggle",
		Text = "Auto Sell",
		Default = false,
	},
	{
		Type = "Slider",
		Text = "Sell Interval",
		Min = 1,
		Max = 60,
		Default = 10,
		Increment = 1,
		Rounding = 0,
		Suffix = "s",
	},
	{
		Type = "Dropdown",
		Text = "Priority Items",
		Values = { "Coins", "Gems", "Crates", "Boosts", "Tokens" },
		Multi = true,
		Default = { "Coins", "Gems" },
	},
	{
		Type = "TextBox",
		Text = "Target Player",
		Placeholder = "Username...",
		Default = "",
	},
	{
		Type = "Button",
		Text = "Teleport to Target",
		Callback = function()
			Window:Notify({ Title = "Automation", Content = "Teleport requested.", Type = "Info", Duration = 2 })
		end,
	},
})

Diagnostics:AddList({
	{
		Type = "Label",
		Text = "Scroll test active across both columns.",
	},
	{
		Type = "Separator",
		Text = "Telemetry",
	},
	{
		Type = "Toggle",
		Text = "Log Network Events",
		Default = false,
	},
	{
		Type = "Toggle",
		Text = "Show Debug Toast",
		Default = false,
		Callback = function(v)
			if v then
				Window:Notify({ Title = "Debug", Content = "Debug logging enabled.", Type = "Info", Duration = 2 })
			end
		end,
	},
	{
		Type = "Button",
		Text = "Test Notification",
		Callback = function()
			Window:Notify({ Title = "Diagnostics", Content = "Notification stack test.", Type = "Success", Duration = 3 })
		end,
	},
})

local PreviewControlItems
PreviewControlItems = PreviewControls:AddList({
	{
		Type = "Toggle",
		Text = "Preview Toggle",
		Default = true,
		Keybind = { Default = Enum.KeyCode.P, Mode = "Toggle" },
	},
	{
		Type = "Toggle",
		Text = "Color Attachment",
		Default = false,
		ColorPicker = { Default = Color3.fromRGB(10, 132, 255) },
	},
	{
		Type = "Slider",
		Text = "Preview Scale",
		Min = 0.0,
		Max = 10.0,
		Default = 2.5,
		Increment = 0.5,
		Rounding = 1,
		Suffix = "x",
	},
	{
		Type = "Separator",
		Text = "Inputs",
	},
	{
		Type = "TextBox",
		Text = "Preview Input",
		Placeholder = "Type something...",
		Default = "",
	},
	{
		Type = "Button",
		Text = "Show Success",
		Callback = function()
			Window:Notify({ Title = "Preview", Content = "Sample notification.", Type = "Success", Duration = 2.5 })
		end,
		SubButton = {
			Text = "Show Warning",
			Callback = function()
				Window:Notify({ Title = "Preview", Content = "Warning example.", Type = "Warning", Duration = 2.5 })
			end,
		},
	},
	{
		Type = "Label",
		Text = "Clean spacing with zero overlap.",
		Color = Color3.fromRGB(155, 155, 155),
	},
})

PreviewBinds:AddList({
	{
		Type = "Keybind",
		Text = "Hold Mode Bind",
		Default = Enum.KeyCode.H,
		Mode = "Hold",
	},
	{
		Type = "Keybind",
		Text = "Toggle Mode Bind",
		Default = Enum.KeyCode.G,
		Mode = "Toggle",
	},
	{
		Type = "Separator",
		Text = "Swatches",
	},
	{
		Type = "ColorPicker",
		Text = "Primary Swatch",
		Default = Color3.fromRGB(220, 42, 42),
	},
	{
		Type = "ColorPicker",
		Text = "Secondary Swatch",
		Default = Color3.fromRGB(70, 200, 110),
	},
})

PreviewDropdowns:AddList({
	{
		Type = "Dropdown",
		Text = "Single Selection",
		Values = { "Alpha", "Beta", "Gamma", "Delta" },
		Default = "Alpha",
	},
	{
		Type = "Dropdown",
		Text = "Multi Selection",
		Values = { "Boxes", "Names", "Health", "Tracers", "Distance" },
		Multi = true,
		Default = { "Boxes", "Names" },
	},
	{
		Type = "Dropdown",
		Text = "Preset Profile",
		Values = { "Minimal", "Balanced", "Maximum" },
		Default = "Balanced",
	},
})

PreviewOverlays:AddList({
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
		Type = "Toggle",
		Text = "Preview Keybinds",
		Default = false,
		Callback = function(state)
			Window:SetKeybindListVisible(state)
		end,
	},
	{
		Type = "Separator",
		Text = "Loader",
	},
	{
		Type = "Button",
		Text = "Replay Loading Screen",
		Callback = function()
			task.spawn(function()
				Halcyon:Loading({
					Title = "Valkyrie Halcyon",
					Subtitle = "v1.0",
					Accent = Window.Theme:Get("Accent"),
					Steps = LoadingSteps,
				})
			end)
		end,
	},
})

Overlay:AddList({
	{
		Type = "Toggle",
		Text = "Show Boxes",
		Default = false,
		ColorPicker = { Default = Color3.fromRGB(255, 255, 255) },
	},
	{
		Type = "Toggle",
		Text = "Show Names",
		Default = false,
	},
	{
		Type = "Toggle",
		Text = "Show Health Bar",
		Default = false,
		ColorPicker = { Default = Color3.fromRGB(70, 200, 110) },
	},
	{
		Type = "Toggle",
		Text = "Show Tracers",
		Default = false,
		ColorPicker = { Default = Color3.fromRGB(220, 42, 42) },
	},
	{
		Type = "Slider",
		Text = "Render Distance",
		Min = 50,
		Max = 1500,
		Default = 500,
		Increment = 50,
		Rounding = 0,
		Suffix = "m",
	},
})

World:AddList({
	{
		Type = "Slider",
		Text = "Field of View",
		Min = 60,
		Max = 120,
		Default = 70,
		Increment = 1,
		Rounding = 0,
	},
	{
		Type = "Slider",
		Text = "Clock Time",
		Min = 0,
		Max = 24,
		Default = 14,
		Increment = 0.5,
		Rounding = 1,
		Suffix = "h",
	},
	{
		Type = "ColorPicker",
		Text = "Ambient Tint",
		Default = Color3.fromRGB(200, 200, 220),
	},
	{
		Type = "Button",
		Text = "Apply Visual Preset",
		Callback = function()
			Window:Notify({
				Title = "Visuals",
				Content = "Visual preset applied.",
				Type = "Info",
				Duration = 2.5,
			})
		end,
	},
})

Menu:AddList({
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
		Type = "ColorPicker",
		Text = "Theme Accent",
		Default = Window.Theme:Get("Accent"),
		Callback = function(color)
			Window:SetAccent(color)
		end,
	},
	{
		Type = "Toggle",
		Text = "Auto Unlock Mouse",
		Default = true,
		Callback = function(state)
			Window:SetAutoUnlockMouse(state)
		end,
	},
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
		Text = "Show Keybind List",
		Default = false,
		Callback = function(state)
			Window:SetKeybindListVisible(state)
		end,
	},
	{
		Type = "Toggle",
		Text = "Show Spectators",
		Default = false,
		Callback = function(state)
			Window:SetSpectatorsVisible(state)
		end,
	},
	{
		Type = "Separator",
		Text = "Session",
	},
	{
		Type = "Button",
		Text = "Unload UI",
		Callback = function()
			Window:Unload()
		end,
	},
})

local ConfigControls
local function refreshConfigs(selectName)
	if ConfigControls and ConfigControls["Saved Configs"] then
		ConfigControls["Saved Configs"]:Refresh(Window:ListConfigs(), selectName)
	end
end

ConfigControls = Configs:AddList({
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
		Text = "Set as Autoload",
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
				string.format("Valkyrie Halcyon | v1.0 | %s | %d fps | %dms", playerName, currentFps, pingMs)
			)
		end
	end)
end

Window:LoadAutoload()
