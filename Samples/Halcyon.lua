-- Samples/Halcyon.lua
-- Template UI napojený přímo na GitHub: https://github.com/czmenz/Valkyrie

local REPO_RAW = "https://raw.githubusercontent.com/czmenz/Valkyrie/main/Valkyrie%20Halcyon/"
local Halcyon = loadstring(game:HttpGet(REPO_RAW .. "main.lua"))()
local Library = Halcyon.Init({
	BaseUrl = REPO_RAW,
	ConfigFolder = "ValkyrieHalcyon",
})

-- ── Vytvoření hlavního okna ───────────────────────────────────────────────
local Window = Library:CreateWindow({
	Title = "Valkyrie Halcyon",
	Subtitle = "v1.0",
	Size = UDim2.fromOffset(540, 590),
	ToggleKey = Enum.KeyCode.RightShift,
	Visible = true,
})

-- ── Záložky (Tabs) ────────────────────────────────────────────────────────
local MainTab = Window:AddTab("Main")
local VisualsTab = Window:AddTab("Visuals")
local SettingsTab = Window:AddTab("Settings")

-- =========================================================================
-- TAB 1: MAIN
-- =========================================================================
local GeneralSection = MainTab:AddLeftSection("General")
local UtilitiesSection = MainTab:AddRightSection("Utilities")

local StatusLabel -- dopředná deklarace pro živou aktualizaci stavu

-- 1. Toggle + inline Keybind
local EnabledToggle = GeneralSection:AddToggle({
	Text = "Feature Enabled",
	Flag = "Main_Enabled",
	Default = false,
	Callback = function(state)
		if StatusLabel then
			StatusLabel:SetText("Status: " .. (state and "Active" or "Idle"))
		end
	end,
})

EnabledToggle:AddKeybind({
	Name = "Feature Toggle",
	Flag = "Main_EnabledBind",
	Default = Enum.KeyCode.Q,
	Mode = "Toggle",
})

-- 2. Toggle + inline ColorPicker
local HighlightToggle = GeneralSection:AddToggle({
	Text = "Highlight Accent",
	Flag = "Main_Highlight",
	Default = true,
	Callback = function(state)
		-- Logika pro zvýraznění
	end,
})

HighlightToggle:AddColorPicker({
	Name = "Highlight Color",
	Flag = "Main_HighlightColor",
	Default = Color3.fromRGB(220, 42, 42),
})

-- 3. Slider s +/- kroky
GeneralSection:AddSlider({
	Text = "Speed Multiplier",
	Flag = "Main_Multiplier",
	Min = 0.1,
	Max = 5.0,
	Default = 1.0,
	Increment = 0.1,
	Rounding = 1,
	Suffix = "x",
	Callback = function(val)
		-- Logika při změně slideru
	end,
})

GeneralSection:AddSeparator("Selection")

-- 4. Single Dropdown (List)
GeneralSection:AddDropdown({
	Text = "Target Mode",
	Flag = "Main_TargetMode",
	Values = { "Closest", "Lowest HP", "Crosshair", "Random" },
	Default = "Closest",
	Callback = function(selected)
		-- Logika při změně režimu
	end,
})

-- 5. Multi Dropdown (List)
GeneralSection:AddDropdown({
	Text = "Active Channels",
	Flag = "Main_Channels",
	Values = { "Primary", "Secondary", "Tertiary", "Debug" },
	Multi = true,
	Default = { "Primary" },
	Callback = function(map)
		-- map obsahuje {[klíč] = true}
	end,
})

-- 6. Split Button (hlavní + vedlejší tlačítko)
local ActionBtn = GeneralSection:AddButton({
	Text = "Run Action",
	Callback = function()
		Library:Notify({
			Title = "Valkyrie Halcyon",
			Content = "Akce byla úspěšně provedena.",
			Type = "Success",
			Duration = 3,
		})
	end,
})

ActionBtn:AddButton({
	Text = "Reset",
	Callback = function()
		Library.Toggles.Main_Enabled:Set(false)
		Library.Options.Main_Multiplier:Set(1.0)
		Library:Notify({
			Title = "Reset",
			Content = "Základní hodnoty obnoveny.",
			Type = "Info",
			Duration = 2.5,
		})
	end,
})

-- Pravý sloupec: Utilities
UtilitiesSection:AddKeybind({
	Text = "Quick Bind",
	Flag = "Util_QuickBind",
	Default = Enum.KeyCode.F,
	Mode = "Hold",
	Callback = function(isActive)
		if StatusLabel then
			StatusLabel:SetText("Status: " .. (isActive and "Quick Bind Held" or "Idle"))
		end
	end,
})

UtilitiesSection:AddTextBox({
	Text = "Custom Label",
	Flag = "Util_CustomLabel",
	Placeholder = "Napiš vlastní text...",
	Default = "",
	Finished = true,
	Callback = function(text)
		if text ~= "" and StatusLabel then
			StatusLabel:SetText("Tag: " .. text)
		end
	end,
})

UtilitiesSection:AddColorPicker({
	Text = "Primary Color",
	Flag = "Util_PrimaryColor",
	Default = Color3.fromRGB(255, 255, 255),
})

UtilitiesSection:AddSeparator("Info")

StatusLabel = UtilitiesSection:AddLabel("Status: Idle")
UtilitiesSection:AddLabel("Press RightShift to toggle menu.", Color3.fromRGB(150, 150, 150))

-- =========================================================================
-- TAB 2: VISUALS
-- =========================================================================
local OverlaySection = VisualsTab:AddLeftSection("Overlay")
local WorldSection = VisualsTab:AddRightSection("World")

OverlaySection:AddToggle({
	Text = "Show Boxes",
	Flag = "Vis_Boxes",
	Default = false,
}):AddColorPicker({
	Flag = "Vis_BoxColor",
	Default = Color3.fromRGB(255, 255, 255),
})

OverlaySection:AddToggle({
	Text = "Show Names",
	Flag = "Vis_Names",
	Default = false,
})

OverlaySection:AddSlider({
	Text = "Render Distance",
	Flag = "Vis_Distance",
	Min = 50,
	Max = 1500,
	Default = 500,
	Increment = 50,
	Rounding = 0,
	Suffix = "m",
})

WorldSection:AddSlider({
	Text = "Field of View",
	Flag = "World_FOV",
	Min = 60,
	Max = 120,
	Default = 70,
	Increment = 1,
	Rounding = 0,
})

WorldSection:AddColorPicker({
	Text = "Ambient Tint",
	Flag = "World_Tint",
	Default = Color3.fromRGB(200, 200, 220),
})

WorldSection:AddButton({
	Text = "Apply Visual Preset",
	Callback = function()
		Library:Notify({
			Title = "Visuals",
			Content = "Vizuální nastavení aplikováno.",
			Type = "Info",
			Duration = 2.5,
		})
	end,
})

-- =========================================================================
-- TAB 3: SETTINGS
-- =========================================================================
local MenuSection = SettingsTab:AddLeftSection("Menu")
local ConfigSection = SettingsTab:AddRightSection("Configs")

MenuSection:AddKeybind({
	Text = "Menu Keybind",
	Flag = "Settings_MenuKey",
	Default = Enum.KeyCode.RightShift,
	NoUI = true,
	NoModeMenu = true,
	IgnoreConfig = true,
	ChangedCallback = function(newKey)
		if newKey then
			Window:SetToggleKey(newKey)
		end
	end,
})

MenuSection:AddColorPicker({
	Text = "Theme Accent",
	Flag = "Settings_Accent",
	Default = Color3.fromRGB(220, 42, 42),
	Callback = function(color)
		Library:SetAccent(color)
	end,
})

MenuSection:AddToggle({
	Text = "Show Watermark",
	Flag = "Settings_Watermark",
	Default = true,
	Callback = function(state)
		Library:SetWatermarkVisible(state)
	end,
})

MenuSection:AddToggle({
	Text = "Show Keybind List",
	Flag = "Settings_KeybindList",
	Default = false,
	Callback = function(state)
		Library:SetKeybindListVisible(state)
	end,
})

MenuSection:AddSeparator("Session")

MenuSection:AddButton({
	Text = "Unload UI",
	Callback = function()
		Library:Unload()
	end,
})

-- Config manager UI
local ConfigNameBox = ConfigSection:AddTextBox({
	Text = "Config Name",
	Flag = "Cfg_Name",
	Placeholder = "default",
	Default = "default",
	IgnoreConfig = true,
})

local ConfigDropdown = ConfigSection:AddDropdown({
	Text = "Saved Configs",
	Flag = "Cfg_Selected",
	Values = Library:ListConfigs(),
	IgnoreConfig = true,
})

local function refreshConfigList(selectName)
	ConfigDropdown:Refresh(Library:ListConfigs(), selectName)
end

local SaveLoadRow = ConfigSection:AddButton({
	Text = "Save",
	Callback = function()
		local name = ConfigNameBox:Get()
		if name == "" then
			name = tostring(ConfigDropdown:Get() or "default")
		end
		local ok, err = Library:SaveConfig(name)
		if ok then
			refreshConfigList(name)
			Library:Notify({ Title = "Config", Content = "Uloženo: " .. name, Type = "Success" })
		else
			Library:Notify({ Title = "Config Error", Content = tostring(err), Type = "Danger" })
		end
	end,
})

SaveLoadRow:AddButton({
	Text = "Load",
	Callback = function()
		local name = tostring(ConfigDropdown:Get() or "")
		if name == "" then
			name = ConfigNameBox:Get()
		end
		local ok, err = Library:LoadConfig(name)
		if ok then
			Library:Notify({ Title = "Config", Content = "Načteno: " .. name, Type = "Success" })
		else
			Library:Notify({ Title = "Config Error", Content = tostring(err), Type = "Danger" })
		end
	end,
})

local DeleteRefreshRow = ConfigSection:AddButton({
	Text = "Delete",
	Callback = function()
		local name = tostring(ConfigDropdown:Get() or "")
		local ok, err = Library:DeleteConfig(name)
		if ok then
			refreshConfigList()
			Library:Notify({ Title = "Config", Content = "Smazáno: " .. name, Type = "Warning" })
		else
			Library:Notify({ Title = "Config Error", Content = tostring(err), Type = "Danger" })
		end
	end,
})

DeleteRefreshRow:AddButton({
	Text = "Refresh",
	Callback = function()
		refreshConfigList()
	end,
})

ConfigSection:AddButton({
	Text = "Set as Autoload",
	Callback = function()
		local name = tostring(ConfigDropdown:Get() or "")
		if name ~= "" and name ~= "None" then
			Library:SetAutoload(name)
			Library:Notify({ Title = "Autoload", Content = "Nastaveno na: " .. name, Type = "Info" })
		end
	end,
})

-- ── Live Watermark Updater (FPS + Ping) ───────────────────────────────────
Library:SetWatermarkVisible(true)
do
	local Players = Library.Utils.Services.Players
	local RunService = Library.Utils.Services.RunService
	local Stats = Library.Utils.Services.Stats

	local lp = Players and Players.LocalPlayer
	local playerName = lp and lp.Name or "User"

	local frameCount = 0
	local lastTick = os.clock()
	local currentFps = 60

	Library.Maid:Connect(RunService.RenderStepped, function()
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

			Library:SetWatermarkText(
				string.format("Valkyrie Halcyon | v1.0 | %s | %d fps | %dms", playerName, currentFps, pingMs)
			)
		end
	end)
end

-- Autoload konfigurace při startu (pokud existuje)
Library:LoadAutoload()

Library:Notify({
	Title = "Valkyrie Halcyon",
	Content = "Framework připraven. Stiskni RightShift pro skrytí/zobrazení.",
	Type = "Info",
	Duration = 4,
})

