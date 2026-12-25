local okApi, api = pcall(game.HttpGet, game, "https://api.github.com/repos/czmenz/Valkyrie/commits/main")
local sha = (okApi and type(api) == "string" and api:match('"sha"%s*:%s*"([0-9a-f]+)"'))
if not sha then
	local okFeed, feed = pcall(game.HttpGet, game, "https://github.com/czmenz/Valkyrie/commits/main.atom")
	sha = (okFeed and type(feed) == "string" and feed:match("Commit/([0-9a-f]+)")) or "main"
end
local Nebula = loadstring(game:HttpGet("https://cdn.jsdelivr.net/gh/czmenz/Valkyrie@" .. sha .. "/Valkyrie%20Nebula/main.lua"))()

local LoadingSteps = {
	{ Text = "Initializing Nebula runtime...", Duration = 0.7 },
	{ Text = "Synchronizing Lucide icon pack...", Duration = 0.8 },
	{ Text = "Building modular UI tree...", Duration = 0.75 },
	{ Text = "Ready to inject...", Duration = 0.55 },
}

Nebula:Loading({
	Title = "Nebula",
	Subtitle = "v1.0",
	Accent = Color3.fromRGB(124, 92, 255),
	Steps = LoadingSteps,
})

local Window = Nebula:Init({
	Title = "Nebula",
	BrandHighlight = 3,
	FooterLeft = "Valkyrie Nebula for Roblox",
	UsageTime = "32 days left",
	Username = "Nebula",
	Size = UDim2.fromOffset(740, 540),
	ToggleKey = Enum.KeyCode.Insert,
	ConfigFolder = "ValkyrieNebula",
	Accent = Color3.fromRGB(124, 92, 255),
	AutoUnlockMouse = true,
	Watermark = true,
	KeybindList = false,
	Spectators = false,
	Visible = true,
})

local CombatCat = Window:AddCategory("Combat")
local AimTab = CombatCat:AddTab("Targeting", { Icon = "crosshair" })

local VisualsCat = Window:AddCategory("Visuals")
local PlayersTab = VisualsCat:AddTab("Players", { Icon = "users" })
local WorldTab = VisualsCat:AddTab("World", { Icon = "globe" })

local SystemCat = Window:AddCategory("System")
local MiscTab = SystemCat:AddTab("Misc", { Icon = "sliders-horizontal" })
local ConfigTab = SystemCat:AddTab("Settings", { Icon = "folder" })

local EnemiesSub = PlayersTab:AddSubTab("Enemies")
local TeammatesSub = PlayersTab:AddSubTab("Teammates")
local SelfSub = PlayersTab:AddSubTab("Self")

local EnemiesGeneral = EnemiesSub:AddLeftSection("General", {
	Icon = "user",
	HasToggle = true,
	Toggle = {
		Default = true,
		Flag = "EnemiesMaster",
		Callback = function(state)
			Window:Notify({
				Title = "Enemies ESP",
				Content = state and "Enabled" or "Disabled",
				Type = state and "Success" or "Warning",
				Duration = 2,
			})
		end,
	},
})

EnemiesGeneral:AddToggle({
	Text = "Enable ESP",
	Default = true,
})

EnemiesGeneral:AddToggle({
	Text = "Through walls",
	Default = true,
})

local SharedEspToggle = EnemiesGeneral:AddToggle({
	Text = "Shared ESP",
	Default = false,
})
SharedEspToggle:AddColorPicker({
	Name = "Shared Color",
	Default = Color3.fromRGB(124, 92, 255),
})

local NameToggle = EnemiesGeneral:AddToggle({
	Text = "Name",
	Default = true,
})
NameToggle:AddColorPicker({
	Name = "Name Color",
	Default = Color3.fromRGB(240, 240, 246),
})
NameToggle:AddSettings(function(sub)
	sub:AddToggle({ Text = "Use DisplayName", Default = true })
	sub:AddSlider({ Text = "Font Size", Min = 10, Max = 18, Default = 13 })
end)

local WeaponToggle = EnemiesGeneral:AddToggle({
	Text = "Weapon",
	Default = false,
})
WeaponToggle:AddColorPicker({
	Name = "Weapon Color",
	Default = Color3.fromRGB(164, 164, 176),
})

EnemiesGeneral:AddDropdown({
	Text = "Flags",
	Values = { "Scoped", "Flashed", "Reloading", "Armor" },
	Multi = true,
	Default = { "Scoped", "Flashed" },
})

local EnemiesBox = EnemiesSub:AddLeftSection("Bounding Box", {
	Icon = "box",
	HasToggle = true,
	Default = false,
})

EnemiesBox:AddList({
	{ Type = "Dropdown", Text = "Box Style", Values = { "Corner", "Full", "Minimal" }, Default = "Corner" },
	{ Type = "Slider", Text = "Thickness", Min = 1, Max = 4, Rounding = 1, Default = 1.5, Suffix = "px" },
	{ Type = "ColorPicker", Text = "Box Tint", Default = Color3.fromRGB(124, 92, 255) },
})

local EnemiesModels = EnemiesSub:AddRightSection("Chams", {
	Icon = "eye",
	HasToggle = true,
	Default = false,
})

local VisibleChams = EnemiesModels:AddToggle({
	Text = "Visible Layer",
	Default = true,
})
VisibleChams:AddColorPicker({
	Name = "Visible Chams",
	Default = Color3.fromRGB(124, 92, 255),
})

local HiddenChams = EnemiesModels:AddToggle({
	Text = "Occluded Layer",
	Default = false,
})
HiddenChams:AddColorPicker({
	Name = "Occluded Chams",
	Default = Color3.fromRGB(70, 52, 160),
})

HiddenChams:AddSettings(function(sub)
	sub:AddSlider({ Text = "Opacity", Min = 0, Max = 100, Default = 65, Suffix = "%" })
end)

EnemiesModels:AddDropdown({
	Text = "Material",
	Values = { "Flat", "Metallic", "Pulse", "Wireframe" },
	Default = "Flat",
})

local EnemiesExtras = EnemiesSub:AddRightSection("Effects", {
	Icon = "sparkles",
	HasToggle = true,
	Default = true,
})

local SnaplinesToggle = EnemiesExtras:AddToggle({
	Text = "Snaplines",
	Default = false,
})
SnaplinesToggle:AddColorPicker({
	Name = "Snapline Color",
	Default = Color3.fromRGB(240, 240, 246),
})
SnaplinesToggle:AddKeybind({
	Name = "Snapline Bind",
	Default = Enum.KeyCode.G,
	Mode = "Hold",
})

EnemiesExtras:AddSlider({
	Text = "Max Distance",
	Min = 100,
	Max = 2500,
	Default = 1200,
	Suffix = "m",
})

local TeamSection = TeammatesSub:AddLeftSection("Teammates", {
	Icon = "users",
	HasToggle = true,
	Default = false,
})
TeamSection:AddList({
	{ Type = "Toggle", Text = "Show Teammates", Default = false },
	{ Type = "ColorPicker", Text = "Team Accent", Default = Color3.fromRGB(56, 211, 126) },
	{ Type = "Slider", Text = "Distance Fade", Min = 0, Max = 100, Default = 50, Suffix = "%" },
})

local SelfSection = SelfSub:AddLeftSection("Self Visuals", {
	Icon = "user",
	HasToggle = true,
	Default = true,
})
SelfSection:AddList({
	{ Type = "Slider", Text = "Camera FOV", Min = 60, Max = 120, Default = 90, Suffix = "deg" },
	{ Type = "Toggle", Text = "Thirdperson", Default = false },
})

local AimMain = AimTab:AddSubTab("Main"):AddLeftSection("Controls", {
	Icon = "crosshair",
	HasToggle = true,
	Default = false,
})
AimMain:AddList({
	{ Type = "Keybind", Text = "Active Bind", Default = Enum.KeyCode.Q, Mode = "Hold" },
	{ Type = "Slider", Text = "Smoothness", Min = 1, Max = 25, Rounding = 1, Default = 6.5 },
	{ Type = "Dropdown", Text = "Target Part", Values = { "Head", "UpperTorso", "Nearest" }, Default = "Head" },
})

local WorldGroup = WorldTab:AddSubTab("Environment"):AddLeftSection("Lighting", {
	Icon = "sun",
	HasToggle = true,
	Default = false,
})
WorldGroup:AddList({
	{ Type = "ColorPicker", Text = "Ambient Tint", Default = Color3.fromRGB(124, 92, 255) },
	{ Type = "Slider", Text = "Exposure", Min = -2, Max = 2, Rounding = 2, Default = 0 },
})

local MiscGroup = MiscTab:AddLeftSection("Interface", { Icon = "sliders-horizontal" })
MiscGroup:AddList({
	{
		Type = "Toggle",
		Text = "Watermark",
		Default = true,
		Callback = function(v)
			Window:SetWatermarkVisible(v)
		end,
	},
	{
		Type = "Toggle",
		Text = "Keybind List",
		Default = false,
		Callback = function(v)
			Window:SetKeybindListVisible(v)
		end,
	},
	{
		Type = "Toggle",
		Text = "Spectators",
		Default = false,
		Callback = function(v)
			Window:SetSpectatorsVisible(v)
			Window:SetSpectators({ "Viewer_01", "Observer_02" })
		end,
	},
	{
		Type = "Toggle",
		Text = "Auto Unlock Mouse",
		Default = true,
		Callback = function(v)
			Window:SetAutoUnlockMouse(v)
		end,
	},
	{
		Type = "ColorPicker",
		Text = "Accent Color",
		Default = Color3.fromRGB(124, 92, 255),
		Callback = function(col)
			Window:SetAccent(col)
		end,
	},
})

local NotifGroup = MiscTab:AddRightSection("Notifications", { Icon = "bell" })
NotifGroup:AddButton({
	Text = "Test Info Notice",
	Primary = true,
	Callback = function()
		Window:Notify({
			Title = "Nebula",
			Content = "Everything is running cleanly.",
			Type = "Info",
			Duration = 3,
		})
	end,
}):AddButton({
	Text = "Warning",
	Callback = function()
		Window:Notify({
			Title = "Warning",
			Content = "Sample warning banner preview.",
			Type = "Warning",
			Duration = 3,
		})
	end,
})

local ConfigLeft = ConfigTab:AddLeftSection("Configuration", { Icon = "folder" })
local SelectedConfig = "default"

local CfgInput = ConfigLeft:AddTextBox({
	Text = "Config Name",
	Default = "default",
	Placeholder = "Enter config name...",
	Callback = function(val)
		if val ~= "" then
			SelectedConfig = val
		end
	end,
})

local CfgDropdown = ConfigLeft:AddDropdown({
	Text = "Saved Profiles",
	Values = Window:ListConfigs(),
	Callback = function(val)
		if val then
			SelectedConfig = val
			CfgInput:Set(val)
		end
	end,
})

ConfigLeft:AddButton({
	Text = "Save Config",
	Primary = true,
	Callback = function()
		local ok, res = Window:SaveConfig(SelectedConfig)
		CfgDropdown:SetValues(Window:ListConfigs())
		Window:Notify({
			Title = "Config",
			Content = ok and ("Saved '" .. tostring(res) .. "'") or tostring(res),
			Type = ok and "Success" or "Danger",
		})
	end,
}):AddButton({
	Text = "Load Config",
	Callback = function()
		local ok, res = Window:LoadConfig(SelectedConfig)
		Window:Notify({
			Title = "Config",
			Content = ok and ("Loaded '" .. tostring(res) .. "'") or tostring(res),
			Type = ok and "Success" or "Danger",
		})
	end,
})

local ConfigRight = ConfigTab:AddRightSection("Session", { Icon = "settings" })
ConfigRight:AddButton({
	Text = "Refresh List",
	Callback = function()
		CfgDropdown:SetValues(Window:ListConfigs())
	end,
}):AddButton({
	Text = "Unload UI",
	Callback = function()
		Window:Unload()
	end,
})

PlayersTab:Select(true)
Window:Notify({
	Title = "Valkyrie Nebula",
	Content = "Press Insert to toggle the menu.",
	Type = "Info",
	Duration = 3,
})

