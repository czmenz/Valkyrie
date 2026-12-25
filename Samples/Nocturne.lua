local Nocturne = loadstring(game:HttpGet("https://cdn.jsdelivr.net/gh/czmenz/Valkyrie@main/Valkyrie%20Nocturne/main.lua"))()

local LoadingSteps = {
	{ Text = "Initialization in progress", Duration = 0.45 },
	{ Text = "Loading Neverlose geometry", Duration = 0.45 },
	{ Text = "Loading palette & glass surface", Duration = 0.45 },
	{ Text = "Synchronizing Lucide icons", Duration = 0.50 },
	{ Text = "Mounting HUD overlays", Duration = 0.45 },
	{ Text = "Ready to inject", Duration = 0.45 },
}

local NocturneBadge = {
	Visible = true,
	Text = "NC",
	AboutText = "Valkyrie Nocturne",
}

Nocturne:Loading({
	Title = "Nocturne",
	Subtitle = "Valkyrie Nocturne",
	Badge = NocturneBadge,
	Accent = Color3.fromRGB(79, 125, 255),
	Steps = LoadingSteps,
})

local Window = Nocturne:Init({
	Title = "Nocturne",
	Subtitle = "Valkyrie Nocturne",
	Username = "Nocturne",
	UserSub = "Lifetime",
	SubscriptionEnd = os.time() + 157680001,
	LifetimeText = "Lifetime",
	Branch = "Main",
	Updated = "Sep 16 2026",
	AboutFooter = "Valkyrie Nocturne",
	Badge = NocturneBadge,
	ToggleKey = Enum.KeyCode.Insert,
	ConfigFolder = "ValkyrieNocturne",
	Accent = Color3.fromRGB(79, 125, 255),
	Scale = 1,
	WindowsScale = 1,
	AutoUnlockMouse = true,
	Watermark = true,
	KeybindList = true,
	Spectators = true,
	Visible = true,
})

local AimbotCat = Window:AddCategory("AIMBOT")
local RageTab = AimbotCat:AddTab("Rage", { Icon = "crosshair" })
local LegitTab = AimbotCat:AddTab("Legit", { Icon = "shield" })

local CommonCat = Window:AddCategory("COMMON")
local VisualsTab = CommonCat:AddTab("Visuals", { Icon = "eye" })
local InventoryTab = CommonCat:AddTab("Inventory", { Icon = "package" })
local MiscTab = CommonCat:AddTab("Miscellaneous", { Icon = "sliders-horizontal" })

local MainSec = RageTab:AddLeftSection("MAIN")

local EnabledToggle = MainSec:AddToggle({
	Text = "Enabled",
	Default = false,
	Callback = function(v)
		Window:Notify({
			Title = "Ragebot",
			Content = v and "Enabled" or "Disabled",
			Type = v and "Success" or "Warning",
			Duration = 2,
		})
	end,
})
EnabledToggle:AddSettings(function(sub)
	sub:AddToggle({ Text = "Resolver", Default = true })
	sub:AddSlider({ Text = "Max Targets", Min = 1, Max = 16, Default = 6 })
end)

local SilentToggle = MainSec:AddToggle({
	Text = "Silent Aim",
	Default = true,
})
SilentToggle:AddSettings(function(sub)
	sub:AddToggle({ Text = "PSilent", Default = true })
end)

MainSec:AddToggle({
	Text = "Automatic Fire",
	Default = true,
})

MainSec:AddToggle({
	Text = "Aim Through Walls",
	Default = false,
})

MainSec:AddSlider({
	Text = "Field of View",
	Min = 0,
	Max = 180,
	Rounding = 1,
	Default = 180.0,
	Suffix = "°",
})

local SelectionSec = RageTab:AddLeftSection("SELECTION")

SelectionSec:AddDropdown({
	Text = "Target",
	Values = { "Highest Damage", "Nearest Crosshair", "Lowest Health" },
	Default = "Highest Damage",
})

SelectionSec:AddDropdown({
	Text = "Hitboxes",
	Values = { "Head", "Chest", "Stomach", "Arms", "Legs" },
	Multi = true,
	Default = { "Head", "Chest", "Stomach" },
})

local MultipointDrop = SelectionSec:AddDropdown({
	Text = "Multipoint",
	Values = { "Head", "Chest", "Stomach" },
	Multi = true,
	Default = { "Head", "Chest" },
})

local HitChanceSlider = SelectionSec:AddSlider({
	Text = "Hit Chance",
	Min = 0,
	Max = 100,
	Default = 50,
	Suffix = "%",
})

SelectionSec:AddSlider({
	Text = "Min Damage",
	Min = 0,
	Max = 120,
	Default = 15,
})

local QuickStopToggle = SelectionSec:AddToggle({
	Text = "Quick Stop",
	Default = true,
})
QuickStopToggle:AddSettings(function(sub)
	sub:AddToggle({ Text = "Between Shots", Default = true })
	sub:AddToggle({ Text = "Early Stop", Default = false })
end)

SelectionSec:AddToggle({
	Text = "Quick Scope",
	Default = true,
})

local OtherSec = RageTab:AddRightSection("OTHER")

OtherSec:AddDropdown({
	Text = "History",
	Values = { "Off", "Low", "Medium", "High" },
	Default = "High",
})

OtherSec:AddToggle({
	Text = "Delay Shot",
	Default = false,
})

OtherSec:AddToggle({
	Text = "Remove Recoil",
	Default = true,
})

OtherSec:AddToggle({
	Text = "Remove Spread",
	Default = false,
})

OtherSec:AddToggle({
	Text = "Jump Bug",
	Default = false,
	Keybind = {
		Name = "Jump Bug",
		Default = Enum.KeyCode.G,
		Mode = "Always",
	},
})

OtherSec:AddToggle({
	Text = "Force Shot",
	Default = true,
	Keybind = {
		Name = "Force Shot",
		Default = Enum.KeyCode.F,
		Mode = "Always",
	},
})

local QuickPeekToggle = OtherSec:AddToggle({
	Text = "Quick Peek Assist",
	Default = false,
})
QuickPeekToggle:AddSettings(function(sub)
	sub:AddColorPicker({ Text = "Ring Color", Default = Color3.fromRGB(79, 125, 255) })
end)

OtherSec:AddToggle({
	Text = "Double Tap",
	Default = true,
})

local AntiAimSec = RageTab:AddRightSection("ANTI-AIM")

local AaToggle = AntiAimSec:AddToggle({
	Text = "Enabled",
	Default = false,
})
AaToggle:AddSettings(function(sub)
	sub:AddDropdown({ Text = "Base", Values = { "At Targets", "Local View" }, Default = "At Targets" })
end)

AntiAimSec:AddSubMenu("Pitch", function(sub)
	sub:AddDropdown({ Text = "Pitch Mode", Values = { "Down", "Up", "Zero" }, Default = "Down" })
end)

AntiAimSec:AddSubMenu("Yaw", function(sub)
	sub:AddSlider({ Text = "Yaw Offset", Min = -180, Max = 180, Default = 180 })
	sub:AddToggle({ Text = "Jitter", Default = true })
end)

AntiAimSec:AddSubMenu("Freestanding", function(sub)
	sub:AddToggle({ Text = "Auto Direction", Default = false })
end)

local LegitMain = LegitTab:AddLeftSection("LEGITBOT")
LegitMain:AddList({
	{ Type = "Toggle", Text = "Enabled", Default = false },
	{ Type = "Keybind", Text = "Trigger Key", Default = Enum.KeyCode.Q, Mode = "Hold" },
	{ Type = "Slider", Text = "Smoothness", Min = 1, Max = 20, Rounding = 1, Default = 5.5 },
	{ Type = "Dropdown", Text = "Bone", Values = { "Head", "Chest", "Nearest" }, Default = "Head" },
})

local VisualsLeft = VisualsTab:AddLeftSection("PLAYERS")
local BoxToggle = VisualsLeft:AddToggle({ Text = "Bounding Box", Default = true })
BoxToggle:AddColorPicker({ Name = "Box Color", Default = Color3.fromRGB(79, 125, 255) })
VisualsLeft:AddToggle({ Text = "Health Bar", Default = true })
VisualsLeft:AddToggle({ Text = "Name Tags", Default = true })

local InvSec = InventoryTab:AddLeftSection("SKINS")
InvSec:AddList({
	{ Type = "Toggle", Text = "Override Skin", Default = false },
	{ Type = "Dropdown", Text = "Finish", Values = { "Printstream", "Fade", "Doppler" }, Default = "Printstream" },
})

local MiscLeft = MiscTab:AddLeftSection("INTERFACE")
MiscLeft:AddList({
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
		Text = "Hotkeys Overlay",
		Default = true,
		Callback = function(v)
			Window:SetKeybindListVisible(v)
		end,
	},
	{
		Type = "Toggle",
		Text = "Spectators Overlay",
		Default = true,
		Callback = function(v)
			Window:SetSpectatorsVisible(v)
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
		Default = Color3.fromRGB(79, 125, 255),
		Callback = function(col)
			Window:SetAccent(col)
		end,
	},
	{
		Type = "Dropdown",
		Text = "Watermark Density",
		Values = { "Compact", "Default", "Spacious" },
		Default = "Default",
		Callback = function(v)
			Window:SetWatermarkDensity(v)
		end,
	},
	{
		Type = "Dropdown",
		Text = "Hotkeys Style",
		Values = { "Default", "Inverted" },
		Default = "Default",
		Callback = function(v)
			Window:SetHotkeysStyle(v)
		end,
	},
	{
		Type = "Toggle",
		Text = "Show NC Badge",
		Default = true,
		Callback = function(v)
			Window:SetBadge({ Visible = v })
		end,
	},
	{
		Type = "TextBox",
		Text = "Badge Text",
		Default = "NC",
		Finished = true,
		Callback = function(v)
			Window:SetBadge({ Text = v })
		end,
	},
})

local ConfigSec = MiscTab:AddRightSection("CONFIGURATION")
local SelectedConfig = "default"

local CfgBox = ConfigSec:AddTextBox({
	Text = "Profile Name",
	Default = "default",
	Placeholder = "Enter profile...",
	Callback = function(val)
		if val ~= "" then
			SelectedConfig = val
		end
	end,
})

local CfgDrop = ConfigSec:AddDropdown({
	Text = "Saved Configs",
	Values = Window:ListConfigs(),
	Callback = function(v)
		if v then
			SelectedConfig = v
			CfgBox:Set(v)
		end
	end,
})

ConfigSec:AddButton({
	Text = "Save",
	Primary = true,
	Callback = function()
		local ok, res = Window:SaveConfig(SelectedConfig)
		CfgDrop:SetValues(Window:ListConfigs())
		Window:Notify({
			Title = "Nocturne",
			Content = ok and ("Saved '" .. tostring(res) .. "'") or tostring(res),
			Type = ok and "Success" or "Danger",
		})
	end,
}):AddButton({
	Text = "Load",
	Callback = function()
		local ok, res = Window:LoadConfig(SelectedConfig)
		Window:Notify({
			Title = "Nocturne",
			Content = ok and ("Loaded '" .. tostring(res) .. "'") or tostring(res),
			Type = ok and "Success" or "Danger",
		})
	end,
})

ConfigSec:AddButton({
	Text = "Duplicate",
	Callback = function()
		local ok, res = Window:DuplicateConfig(SelectedConfig)
		CfgDrop:SetValues(Window:ListConfigs())
		Window:Notify({
			Title = "Nocturne",
			Content = ok and ("Duplicated as '" .. tostring(res.name) .. "'") or tostring(res),
			Type = ok and "Success" or "Warning",
		})
	end,
}):AddButton({
	Text = "Share Code",
	Callback = function()
		local code, err = Window:ExportPreset(SelectedConfig, false)
		if code and type(setclipboard) == "function" then
			pcall(setclipboard, code)
		end
		Window:Notify({
			Title = "Nocturne",
			Content = code and "Share code copied to clipboard" or tostring(err),
			Type = code and "Success" or "Danger",
		})
	end,
})

ConfigSec:AddToggle({
	Text = "Automatic Save",
	Default = false,
	Callback = function(v)
		Window:SetAutosave(v)
	end,
})

ConfigSec:AddButton({
	Text = "Unload UI",
	Callback = function()
		Window:Unload()
	end,
})

local lp = game:GetService("Players").LocalPlayer
Window:SetSpectators({
	{ Name = lp and lp.Name or "Nocturne", Prefix = "127ms", UserId = lp and lp.UserId or 1 },
	{ Name = "Observer_01", Prefix = "64ms", UserId = 1 },
})

Window:Notify({
	Title = "Valkyrie Nocturne",
	Content = "Press Insert to toggle the menu.",
	Type = "Info",
	Duration = 3,
})

