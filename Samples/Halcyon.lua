-- Samples/Halcyon.lua
-- Template UI napojený přímo na GitHub: https://github.com/czmenz/Valkyrie

local Halcyon = loadstring(game:HttpGet("https://raw.githubusercontent.com/czmenz/Valkyrie/main/Valkyrie%20Halcyon/main.lua"))()

local Window = Halcyon:Init({
	Title = "Valkyrie Halcyon",
	Subtitle = "v1.0",
	Size = UDim2.fromOffset(540, 590),
	ToggleKey = Enum.KeyCode.RightShift,
	ConfigFolder = "ValkyrieHalcyon",
	Watermark = true,
	KeybindList = false,
	Visible = true,
})

-- ── Záložky a sekce ───────────────────────────────────────────────────────
local MainTab = Window:AddTab("Main")
local VisualsTab = Window:AddTab("Visuals")
local SettingsTab = Window:AddTab("Settings")

local General = MainTab:AddLeftSection("General")
local Utilities = MainTab:AddRightSection("Utilities")

local Overlay = VisualsTab:AddLeftSection("Overlay")
local World = VisualsTab:AddRightSection("World")

local Menu = SettingsTab:AddLeftSection("Menu")
local Configs = SettingsTab:AddRightSection("Configs")

-- ── MAIN: Levý sloupec (list prvků) ───────────────────────────────────────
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
				Content = "Akce byla úspěšně provedena.",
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
					Content = "Základní hodnoty obnoveny.",
					Type = "Info",
					Duration = 2.5,
				})
			end,
		},
	},
})

-- ── MAIN: Pravý sloupec (list prvků) ──────────────────────────────────────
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
		Placeholder = "Napiš vlastní text...",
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
		Text = "Press RightShift to toggle menu.",
		Color = Color3.fromRGB(150, 150, 150),
	},
})

-- ── VISUALS (list prvků) ──────────────────────────────────────────────────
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
				Content = "Vizuální nastavení aplikováno.",
				Type = "Info",
				Duration = 2.5,
			})
		end,
	},
})

-- ── SETTINGS (list prvků) ─────────────────────────────────────────────────
Menu:AddList({
	{
		Type = "Keybind",
		Text = "Menu Keybind",
		Default = Enum.KeyCode.RightShift,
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
		Default = Color3.fromRGB(220, 42, 42),
		Callback = function(color)
			Window:SetAccent(color)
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
				Window:Notify({ Title = "Config", Content = "Uloženo: " .. name, Type = "Success" })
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
					Window:Notify({ Title = "Config", Content = "Načteno: " .. name, Type = "Success" })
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
				Window:Notify({ Title = "Config", Content = "Smazáno: " .. name, Type = "Warning" })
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
				Window:Notify({ Title = "Autoload", Content = "Nastaveno na: " .. name, Type = "Info" })
			end
		end,
	},
})

-- ── Live Watermark Updater (FPS + Ping) ───────────────────────────────────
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

Window:Notify({
	Title = "Valkyrie Halcyon",
	Content = "Framework připraven. Stiskni RightShift pro skrytí/zobrazení.",
	Type = "Info",
	Duration = 4,
})
