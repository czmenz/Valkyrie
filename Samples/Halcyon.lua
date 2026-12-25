local Halcyon = loadstring(game:HttpGet("https://cdn.jsdelivr.net/gh/czmenz/Valkyrie@main/Valkyrie%20Halcyon/main.lua"))()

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
	Size = UDim2.fromOffset(540, 500),
	ToggleKey = Enum.KeyCode.Insert,
	ConfigFolder = "ValkyrieHalcyon",
	Accent = Color3.fromRGB(220, 42, 42),
	AutoUnlockMouse = true,
	Watermark = true,
	KeybindList = false,
	Spectators = false,
	Visible = true,
})

local PreviewTab = Window:AddTab("Preview")
local SettingsTab = Window:AddTab("Settings")

local Elements = PreviewTab:AddLeftSection("Elements")
local Extras = PreviewTab:AddRightSection("Inputs & Overlays")

local Menu = SettingsTab:AddLeftSection("Menu")
local Configs = SettingsTab:AddRightSection("Configs")

local ElementControls, ExtraControls

ElementControls = Elements:AddList({
	{
		Type = "Toggle",
		Text = "Toggle",
		Default = false,
		Keybind = { Default = Enum.KeyCode.Q, Mode = "Toggle" },
		Callback = function(state)
			if ExtraControls and ExtraControls.Status then
				ExtraControls.Status:SetText("Status: " .. (state and "Enabled" or "Ready"))
			end
		end,
	},
	{
		Type = "Toggle",
		Text = "Color Attachment",
		Default = true,
		ColorPicker = { Default = Color3.fromRGB(220, 42, 42) },
	},
	{
		Type = "Slider",
		Text = "Slider",
		Min = 0.0,
		Max = 10.0,
		Default = 2.5,
		Increment = 0.5,
		Rounding = 1,
		Suffix = "x",
	},
	{
		Type = "Separator",
		Text = "Selection",
	},
	{
		Type = "Dropdown",
		Text = "Single List",
		Values = { "Option 1", "Option 2", "Option 3" },
		Default = "Option 1",
	},
	{
		Type = "Dropdown",
		Text = "Multi List",
		Values = { "Alpha", "Beta", "Gamma", "Delta" },
		Multi = true,
		Default = { "Alpha", "Beta" },
	},
	{
		Type = "Button",
		Text = "Notify",
		Callback = function()
			Window:Notify({
				Title = "Valkyrie Halcyon",
				Content = "Notification preview.",
				Type = "Success",
				Duration = 3,
			})
		end,
		SubButton = {
			Text = "Reset",
			Callback = function()
				ElementControls["Toggle"]:Set(false)
				ElementControls["Slider"]:Set(2.5)
				Window:Notify({
					Title = "Reset",
					Content = "Preview values restored.",
					Type = "Info",
					Duration = 2,
				})
			end,
		},
	},
})

ExtraControls = Extras:AddList({
	{
		Type = "Keybind",
		Text = "Keybind",
		Default = Enum.KeyCode.F,
		Mode = "Hold",
		Callback = function(isActive)
			if ExtraControls and ExtraControls.Status then
				ExtraControls.Status:SetText("Status: " .. (isActive and "Keybind Held" or "Ready"))
			end
		end,
	},
	{
		Type = "TextBox",
		Text = "TextBox",
		Placeholder = "Enter text...",
		Default = "",
		Finished = true,
		Callback = function(text)
			if text ~= "" and ExtraControls and ExtraControls.Status then
				ExtraControls.Status:SetText("Input: " .. text)
			end
		end,
	},
	{
		Type = "ColorPicker",
		Text = "ColorPicker",
		Default = Color3.fromRGB(255, 255, 255),
	},
	{
		Type = "Separator",
		Text = "Overlays",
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
		Type = "Toggle",
		Text = "Preview Keybinds",
		Default = false,
		Callback = function(state)
			Window:SetKeybindListVisible(state)
		end,
	},
	{
		Type = "Label",
		Key = "Status",
		Text = "Status: Ready",
	},
	{
		Type = "Button",
		Text = "Replay Loading",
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
