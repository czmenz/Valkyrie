// Valkyrie UI Frameworks Registry
// Organized into UI Categories so new frameworks plug right in.

window.VALKYRIE_CATEGORIES = [
	{ id: "all", label: "All Frameworks" },
	{ id: "classic", label: "Classic / Informant" },
	{ id: "modern", label: "Modern / Sleek" },
	{ id: "compact", label: "Minimal / Compact" },
];

window.VALKYRIE_FRAMEWORKS = [
	{
		id: "halcyon",
		name: "Valkyrie Halcyon",
		category: "classic",
		categoryLabel: "Classic / Informant",
		version: "v1.0.0",
		styleTag: "Sharp 1px / Crimson",
		tagline:
			"Modular Roblox UI framework featuring sharp 1px double borders, cutout section headers, crimson accent lines, floating HSV color picker, keybind modes, watermark, keybind list, notifications, and JSON config management.",
		previewImage: "assets/halcyon-preview.png",
		repoUrl: "https://github.com/czmenz/Valkyrie",
		rawMainUrl:
			"https://raw.githubusercontent.com/czmenz/Valkyrie/main/Valkyrie%20Halcyon/main.lua",
		rawSampleUrl:
			"https://raw.githubusercontent.com/czmenz/Valkyrie/main/Samples/Halcyon.lua",
		sampleFilename: "Halcyon.lua",
		sampleCode: `-- Samples/Halcyon.lua
-- Template UI napojený přímo na GitHub: https://github.com/czmenz/Valkyrie

local REPO_RAW = "https://raw.githubusercontent.com/czmenz/Valkyrie/main/Valkyrie%20Halcyon/"
local Halcyon = loadstring(game:HttpGet(REPO_RAW .. "main.lua"))()
local Library = Halcyon.Init({
\tBaseUrl = REPO_RAW,
\tConfigFolder = "ValkyrieHalcyon",
})

local Window = Library:CreateWindow({
\tTitle = "Valkyrie Halcyon",
\tSubtitle = "v1.0",
\tSize = UDim2.fromOffset(540, 590),
\tToggleKey = Enum.KeyCode.RightShift,
\tVisible = true,
})

local MainTab = Window:AddTab("Main")
local VisualsTab = Window:AddTab("Visuals")
local SettingsTab = Window:AddTab("Settings")

local GeneralSection = MainTab:AddLeftSection("General")
local UtilitiesSection = MainTab:AddRightSection("Utilities")

local StatusLabel

local EnabledToggle = GeneralSection:AddToggle({
\tText = "Feature Enabled",
\tFlag = "Main_Enabled",
\tDefault = false,
\tCallback = function(state)
\t\tif StatusLabel then
\t\t\tStatusLabel:SetText("Status: " .. (state and "Active" or "Idle"))
\t\tend
\tend,
})

EnabledToggle:AddKeybind({
\tName = "Feature Toggle",
\tFlag = "Main_EnabledBind",
\tDefault = Enum.KeyCode.Q,
\tMode = "Toggle",
})

local HighlightToggle = GeneralSection:AddToggle({
\tText = "Highlight Accent",
\tFlag = "Main_Highlight",
\tDefault = true,
})

HighlightToggle:AddColorPicker({
\tName = "Highlight Color",
\tFlag = "Main_HighlightColor",
\tDefault = Color3.fromRGB(220, 42, 42),
})

GeneralSection:AddSlider({
\tText = "Speed Multiplier",
\tFlag = "Main_Multiplier",
\tMin = 0.1,
\tMax = 5.0,
\tDefault = 1.0,
\tIncrement = 0.1,
\tRounding = 1,
\tSuffix = "x",
})

GeneralSection:AddSeparator("Selection")

GeneralSection:AddDropdown({
\tText = "Target Mode",
\tFlag = "Main_TargetMode",
\tValues = { "Closest", "Lowest HP", "Crosshair", "Random" },
\tDefault = "Closest",
})

GeneralSection:AddDropdown({
\tText = "Active Channels",
\tFlag = "Main_Channels",
\tValues = { "Primary", "Secondary", "Tertiary", "Debug" },
\tMulti = true,
\tDefault = { "Primary" },
})

local ActionBtn = GeneralSection:AddButton({
\tText = "Run Action",
\tCallback = function()
\t\tLibrary:Notify({
\t\t\tTitle = "Valkyrie Halcyon",
\t\t\tContent = "Action executed.",
\t\t\tType = "Success",
\t\t\tDuration = 3,
\t\t})
\tend,
})

ActionBtn:AddButton({
\tText = "Reset",
\tCallback = function()
\t\tLibrary.Toggles.Main_Enabled:Set(false)
\t\tLibrary.Options.Main_Multiplier:Set(1.0)
\tend,
})

UtilitiesSection:AddKeybind({
\tText = "Quick Bind",
\tFlag = "Util_QuickBind",
\tDefault = Enum.KeyCode.F,
\tMode = "Hold",
\tCallback = function(isActive)
\t\tif StatusLabel then
\t\t\tStatusLabel:SetText("Status: " .. (isActive and "Quick Bind Held" or "Idle"))
\t\tend
\tend,
})

UtilitiesSection:AddTextBox({
\tText = "Custom Label",
\tFlag = "Util_CustomLabel",
\tPlaceholder = "Enter text...",
\tDefault = "",
\tFinished = true,
\tCallback = function(text)
\t\tif text ~= "" and StatusLabel then
\t\t\tStatusLabel:SetText("Tag: " .. text)
\t\tend
\tend,
})

UtilitiesSection:AddColorPicker({
\tText = "Primary Color",
\tFlag = "Util_PrimaryColor",
\tDefault = Color3.fromRGB(255, 255, 255),
})

UtilitiesSection:AddSeparator("Info")
StatusLabel = UtilitiesSection:AddLabel("Status: Idle")
UtilitiesSection:AddLabel("Press RightShift to toggle menu.", Color3.fromRGB(150, 150, 150))

local MenuSection = SettingsTab:AddLeftSection("Menu")
local ConfigSection = SettingsTab:AddRightSection("Configs")

MenuSection:AddKeybind({
\tText = "Menu Keybind",
\tFlag = "Settings_MenuKey",
\tDefault = Enum.KeyCode.RightShift,
\tNoUI = true,
\tNoModeMenu = true,
\tIgnoreConfig = true,
\tChangedCallback = function(newKey)
\t\tif newKey then Window:SetToggleKey(newKey) end
\tend,
})

MenuSection:AddColorPicker({
\tText = "Theme Accent",
\tFlag = "Settings_Accent",
\tDefault = Color3.fromRGB(220, 42, 42),
\tCallback = function(color) Library:SetAccent(color) end,
})

MenuSection:AddToggle({
\tText = "Show Watermark",
\tFlag = "Settings_Watermark",
\tDefault = true,
\tCallback = function(state) Library:SetWatermarkVisible(state) end,
})

MenuSection:AddToggle({
\tText = "Show Keybind List",
\tFlag = "Settings_KeybindList",
\tDefault = false,
\tCallback = function(state) Library:SetKeybindListVisible(state) end,
})

MenuSection:AddButton({
\tText = "Unload UI",
\tCallback = function() Library:Unload() end,
})

local ConfigNameBox = ConfigSection:AddTextBox({
\tText = "Config Name",
\tFlag = "Cfg_Name",
\tPlaceholder = "default",
\tDefault = "default",
\tIgnoreConfig = true,
})

local ConfigDropdown = ConfigSection:AddDropdown({
\tText = "Saved Configs",
\tFlag = "Cfg_Selected",
\tValues = Library:ListConfigs(),
\tIgnoreConfig = true,
})

local SaveLoadRow = ConfigSection:AddButton({
\tText = "Save",
\tCallback = function()
\t\tlocal name = ConfigNameBox:Get()
\t\tif name == "" then name = tostring(ConfigDropdown:Get() or "default") end
\t\tlocal ok = Library:SaveConfig(name)
\t\tif ok then ConfigDropdown:Refresh(Library:ListConfigs(), name) end
\tend,
})

SaveLoadRow:AddButton({
\tText = "Load",
\tCallback = function()
\t\tLibrary:LoadConfig(tostring(ConfigDropdown:Get() or ConfigNameBox:Get()))
\tend,
})
`,
		initCode: `local Halcyon = loadstring(game:HttpGet("https://raw.githubusercontent.com/czmenz/Valkyrie/main/Valkyrie%20Halcyon/main.lua"))()
local Library = Halcyon.Init({
\tConfigFolder = "ValkyrieHalcyon",
})`,
		localInitCode: `local Halcyon = assert(loadfile("Frameworks/Valkyrie Halcyon/main.lua"))()
local Library = Halcyon.Init({
\tLocal = true,
\tRoot = "Frameworks/Valkyrie Halcyon/",
\tConfigFolder = "ValkyrieHalcyon",
})`,
		initOptions: [
			{ name: "BaseUrl", type: "string", def: "GitHub raw URL", desc: "Forces remote module loading via game:HttpGet from this URL." },
			{ name: "Root", type: "string", def: "\"Frameworks/Valkyrie Halcyon/\"", desc: "Local directory path used when loading modules via loadfile." },
			{ name: "Local", type: "boolean", def: "false", desc: "Prefers local loadfile over BaseUrl." },
			{ name: "ConfigFolder", type: "string", def: "\"ValkyrieHalcyon\"", desc: "Workspace folder for saved JSON configs and autoload.txt." },
			{ name: "Theme", type: "table", def: "Theme.Defaults", desc: "Optional color overrides, e.g. { Accent = Color3.fromRGB(220, 42, 42) }." },
		],
		libraryMethods: [
			{ name: "Library:CreateWindow(opts)", desc: "Creates the main window, notification stack, and watermark/keybind overlays." },
			{ name: "Library:Notify(opts)", desc: "Displays a toast notification (Title, Content, Duration, Type: Info | Success | Warning | Danger)." },
			{ name: "Library:SetWatermarkVisible(bool)", desc: "Shows or hides the draggable top-left watermark bar." },
			{ name: "Library:SetWatermarkText(str)", desc: "Updates the watermark label and automatically resizes the frame." },
			{ name: "Library:SetKeybindListVisible(bool)", desc: "Shows or hides the floating Active Keybinds window." },
			{ name: "Library:SetAccent(Color3)", desc: "Updates the primary accent color across all active UI elements live." },
			{ name: "Library:SaveConfig(name)", desc: "Serializes all registered flags (except IgnoreConfig = true) to JSON." },
			{ name: "Library:LoadConfig(name)", desc: "Loads a saved JSON config and invokes element callbacks." },
			{ name: "Library:DeleteConfig(name)", desc: "Deletes a saved config file from disk." },
			{ name: "Library:ListConfigs()", desc: "Returns a sorted list of saved config names." },
			{ name: "Library:SetAutoload(name) / LoadAutoload()", desc: "Sets or loads the default autoload config." },
			{ name: "Library:Unload()", desc: "Disconnects all signals via Maid and destroys the ScreenGui." },
		],
		windowApi: `local Window = Library:CreateWindow({
\tTitle = "Valkyrie Halcyon",
\tSubtitle = "v1.0",
\tSize = UDim2.fromOffset(540, 590),
\tToggleKey = Enum.KeyCode.RightShift,
\tVisible = true,
})

local MainTab = Window:AddTab("Main")
local LeftSec = MainTab:AddLeftSection("General")
local RightSec = MainTab:AddRightSection("Utilities")`,
		windowMethods: [
			{ name: "Window:AddTab(name)", desc: "Creates a tab button and a two-column scrollable page." },
			{ name: "Window:SetTitle(str) / SetSubtitle(str)", desc: "Updates the header title or right-aligned version subtitle." },
			{ name: "Window:SetVisible(bool) / Toggle()", desc: "Shows, hides, or toggles the window and closes open popups." },
			{ name: "Window:SetToggleKey(Enum.KeyCode)", desc: "Changes the global key used to toggle menu visibility." },
			{ name: "Window:OnToggle(fn) / Destroy()", desc: "Subscribes to visibility changes or unloads the UI." },
			{ name: "Tab:AddLeftSection(title) / AddRightSection(title)", desc: "Adds a cutout-header groupbox to the left or right column." },
		],
		elements: [
			{
				id: "toggle",
				group: "Inputs",
				title: "Toggle",
				method: "Section:AddToggle(opts)",
				summary: "Sharp 11x11 checkbox with optional inline :AddKeybind() and :AddColorPicker() attachments.",
				demoType: "toggle",
				code: `local Toggle = LeftSec:AddToggle({
\tText = "Feature Enabled",
\tFlag = "Main_Enabled",
\tDefault = false,
\tCallback = function(state)
\t\tprint("Toggle:", state)
\tend,
})

Toggle:AddKeybind({
\tName = "Feature Bind",
\tFlag = "Main_EnabledBind",
\tDefault = Enum.KeyCode.Q,
\tMode = "Toggle", -- "Toggle" | "Hold" | "Always"
})

Toggle:AddColorPicker({
\tFlag = "Main_Color",
\tDefault = Color3.fromRGB(220, 42, 42),
})`,
				options: [
					{ name: "Text", type: "string", def: "\"Toggle\"", desc: "Label displayed next to the checkbox." },
					{ name: "Flag", type: "string", def: "Text", desc: "Unique key in Library.Toggles and JSON configs." },
					{ name: "Default", type: "boolean", def: "false", desc: "Initial toggle state." },
					{ name: "Callback", type: "function", def: "nil", desc: "Fired whenever the toggle state changes." },
				],
			},
			{
				id: "button",
				group: "Inputs",
				title: "Button",
				method: "Section:AddButton(opts)",
				summary: "Full-width crisp rectangular button. Chain :AddButton() on the returned object for a 50/50 split row.",
				demoType: "button",
				code: `local Btn = LeftSec:AddButton({
\tText = "Run Action",
\tCallback = function()
\t\tLibrary:Notify({ Title = "Halcyon", Content = "Action executed!", Type = "Success" })
\tend,
})

Btn:AddButton({
\tText = "Reset",
\tCallback = function()
\t\tLibrary.Toggles.Main_Enabled:Set(false)
\tend,
})`,
				options: [
					{ name: "Text", type: "string", def: "\"Button\"", desc: "Centered text inside the button." },
					{ name: "Callback", type: "function", def: "nil", desc: "Invoked on MouseButton1Click." },
				],
			},
			{
				id: "slider",
				group: "Inputs",
				title: "Slider",
				method: "Section:AddSlider(opts)",
				summary: "Smooth horizontal slider with value readout and clickable + / - stepper controls.",
				demoType: "slider",
				code: `local Slider = LeftSec:AddSlider({
\tText = "Speed Multiplier",
\tFlag = "Main_Mult",
\tMin = 0.1,
\tMax = 5.0,
\tDefault = 1.0,
\tIncrement = 0.1,
\tRounding = 1,
\tSuffix = "x",
\tCallback = function(val)
\t\tprint("Value:", val)
\tend,
})`,
				options: [
					{ name: "Min / Max", type: "number", def: "0 / 100", desc: "Range bounds." },
					{ name: "Default", type: "number", def: "Min", desc: "Initial numeric value." },
					{ name: "Increment", type: "number", def: "10^-Rounding", desc: "Snap & +/- step amount." },
					{ name: "Rounding", type: "number", def: "0 or 1", desc: "Decimal places shown." },
					{ name: "Suffix", type: "string", def: "\"\"", desc: "Unit appended to value (e.g. \"x\", \"m\", \"%\")." },
				],
			},
			{
				id: "dropdown",
				group: "Lists & Pickers",
				title: "Dropdown / List",
				method: "Section:AddDropdown(opts)",
				summary: "Single or multi-select list with a floating popup menu and :Refresh(values, default).",
				demoType: "dropdown",
				code: `local ModeList = LeftSec:AddDropdown({
\tText = "Target Mode",
\tFlag = "Main_Mode",
\tValues = { "Closest", "Lowest HP", "Crosshair" },
\tDefault = "Closest",
\tMulti = false,
\tCallback = function(val)
\t\tprint("Selected:", val)
\tend,
})

ModeList:Refresh({ "Head", "Torso" }, "Head")`,
				options: [
					{ name: "Values", type: "table", def: "{}", desc: "Array of selectable items." },
					{ name: "Multi", type: "boolean", def: "false", desc: "Enables multi-select map { [item] = true }." },
					{ name: "Default", type: "any", def: "Values[1]", desc: "String for single, or table for Multi." },
					{ name: "Callback", type: "function", def: "nil", desc: "Called with selected string or map." },
				],
			},
			{
				id: "keybind",
				group: "Lists & Pickers",
				title: "Keybind",
				method: "Section:AddKeybind(opts)",
				summary: "Left-click to bind keyboard/mouse buttons (Esc/Backspace clears). Right-click opens Toggle/Hold/Always menu.",
				demoType: "keybind",
				code: `local Bind = RightSec:AddKeybind({
\tText = "Quick Bind",
\tFlag = "Util_Bind",
\tDefault = Enum.KeyCode.F,
\tMode = "Hold",
\tCallback = function(active)
\t\tprint("Keybind active:", active)
\tend,
})`,
				options: [
					{ name: "Default", type: "EnumItem", def: "nil", desc: "Initial KeyCode or UserInputType." },
					{ name: "Mode", type: "string", def: "\"Toggle\"", desc: "\"Toggle\" | \"Hold\" | \"Always\"." },
					{ name: "NoUI", type: "boolean", def: "false", desc: "Hides the bind from the Keybind List overlay." },
					{ name: "NoModeMenu", type: "boolean", def: "false", desc: "Disables right-click mode selection." },
				],
			},
			{
				id: "textbox",
				group: "Inputs",
				title: "TextBox",
				method: "Section:AddTextBox(opts)",
				summary: "Labeled text field with placeholder, optional numeric filter, and accent border on focus.",
				demoType: "textbox",
				code: `local Input = RightSec:AddTextBox({
\tText = "Custom Label",
\tFlag = "Util_Label",
\tPlaceholder = "Enter text...",
\tDefault = "",
\tNumeric = false,
\tFinished = true,
\tCallback = function(text)
\t\tprint("Input:", text)
\tend,
})`,
				options: [
					{ name: "Placeholder", type: "string", def: "\"Enter text...\"", desc: "Hint shown when empty." },
					{ name: "Numeric", type: "boolean", def: "false", desc: "Restricts input to numeric characters." },
					{ name: "Finished", type: "boolean", def: "false", desc: "When true, fires Callback only on FocusLost." },
				],
			},
			{
				id: "colorpicker",
				group: "Lists & Pickers",
				title: "ColorPicker",
				method: "Section:AddColorPicker(opts)",
				summary: "Color swatch opening a floating 2D Saturation/Value box, Hue rainbow bar, and #RRGGBB Hex input.",
				demoType: "colorpicker",
				code: `RightSec:AddColorPicker({
\tText = "Primary Color",
\tFlag = "Util_Color",
\tDefault = Color3.fromRGB(220, 42, 42),
\tCallback = function(color)
\t\tLibrary:SetAccent(color)
\tend,
})`,
				options: [
					{ name: "Default", type: "Color3", def: "White", desc: "Initial swatch Color3 value." },
					{ name: "Callback", type: "function", def: "nil", desc: "Fired live while dragging SV/Hue or editing Hex." },
				],
			},
			{
				id: "misc",
				group: "Layout & Info",
				title: "Separator & Label",
				method: "Section:AddSeparator / AddLabel",
				summary: "Horizontal divider (with optional centered text) and dynamically updatable wrapped text label.",
				demoType: "misc",
				code: `RightSec:AddSeparator("Info")
local Status = RightSec:AddLabel("Status: Idle")
Status:SetText("Status: Ready")
Status:SetColor(Color3.fromRGB(70, 200, 110))`,
				options: [
					{ name: "AddSeparator(text?)", type: "string?", def: "nil", desc: "Centered text divider, or plain 1px line when omitted." },
					{ name: "AddLabel(text, color?)", type: "string, Color3?", def: "TextPrimary", desc: "Returns object with :SetText() and :SetColor()." },
				],
			},
		],
	},
];
