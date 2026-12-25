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
			"Modular Roblox UI framework with sharp 1px double borders, cutout section headers, crimson accents, loading screen, smooth open/close animation, auto mouse unlock, watermark, keybind list, spectators list, notifications, and JSON config saving.",
		previewImage: "assets/halcyon-preview.png",
		repoUrl: "https://github.com/czmenz/Valkyrie",
		rawMainUrl:
			"https://raw.githubusercontent.com/czmenz/Valkyrie/main/Valkyrie%20Halcyon/main.lua",
		rawSampleUrl:
			"https://raw.githubusercontent.com/czmenz/Valkyrie/main/Samples/Halcyon.lua",
		sampleFilename: "Halcyon.lua",
		sampleCode: `local Halcyon = loadstring(game:HttpGet("https://raw.githubusercontent.com/czmenz/Valkyrie/main/Valkyrie%20Halcyon/main.lua"))()

local Window = Halcyon:Init({
\tTitle = "Valkyrie Halcyon",
\tSubtitle = "v1.0",
\tSize = UDim2.fromOffset(540, 590),
\tToggleKey = Enum.KeyCode.Insert,
\tConfigFolder = "ValkyrieHalcyon",
\tAccent = Color3.fromRGB(220, 42, 42),
\tAutoUnlockMouse = true,
\tWatermark = true,
\tKeybindList = false,
\tSpectators = false,
\tVisible = true,
})`,
		initCode: `local Halcyon = loadstring(game:HttpGet("https://raw.githubusercontent.com/czmenz/Valkyrie/main/Valkyrie%20Halcyon/main.lua"))()

local Window = Halcyon:Init({
\tTitle = "Valkyrie Halcyon",
\tSubtitle = "v1.0",
\tSize = UDim2.fromOffset(540, 590),
\tToggleKey = Enum.KeyCode.Insert,
\tConfigFolder = "ValkyrieHalcyon",
\tAccent = Color3.fromRGB(220, 42, 42),
\tAutoUnlockMouse = true,
\tWatermark = true,
\tKeybindList = false,
\tSpectators = false,
})`,
		localInitCode: "",
		initOptions: [
			{ name: "Title", type: "string", def: "\"Valkyrie Halcyon\"", desc: "Header title shown in the top-left of the window." },
			{ name: "Subtitle", type: "string", def: "\"\"", desc: "Optional muted version label shown in the top-right of the title bar." },
			{ name: "Size", type: "UDim2", def: "UDim2.fromOffset(540, 600)", desc: "Initial width and height of the menu window." },
			{ name: "ToggleKey", type: "Enum.KeyCode", def: "Enum.KeyCode.Insert", desc: "Keybind used to open and close the menu with animation." },
			{ name: "Accent", type: "Color3", def: "Color3.fromRGB(220, 42, 42)", desc: "Primary accent color applied across borders, sliders, toggles, and overlays." },
			{ name: "AutoUnlockMouse", type: "boolean", def: "true", desc: "Automatically frees and shows the cursor while the menu is open." },
			{ name: "Watermark", type: "boolean", def: "false", desc: "Shows or hides the top-left draggable watermark bar on startup." },
			{ name: "KeybindList", type: "boolean", def: "false", desc: "Shows or hides the floating Active Keybinds overlay on startup." },
			{ name: "Spectators", type: "boolean", def: "false", desc: "Shows or hides the floating Spectators overlay on startup." },
			{ name: "ConfigFolder", type: "string", def: "\"ValkyrieHalcyon\"", desc: "Folder name used for saved JSON configs and autoload.txt." },
			{ name: "Theme", type: "table", def: "Theme.Defaults", desc: "Optional color overrides, such as { Accent = Color3.fromRGB(220, 42, 42) }." },
		],
		libraryMethods: [
			{ name: "Halcyon:Loading(opts)", desc: "Shows a Halcyon-styled loading screen with customizable step texts, progress bar, and optional per-step Task functions." },
			{ name: "Window:Notify(opts)", desc: "Displays a toast notification (Title, Content, Duration, Type: Info | Success | Warning | Danger)." },
			{ name: "Window:SetWatermarkVisible(bool)", desc: "Shows or hides the draggable top-left watermark bar." },
			{ name: "Window:SetWatermarkText(str)", desc: "Updates the watermark label and automatically resizes the bar." },
			{ name: "Window:SetKeybindListVisible(bool)", desc: "Shows or hides the floating Keybinds list." },
			{ name: "Window:SetSpectatorsVisible(bool)", desc: "Shows or hides the floating Spectators list." },
			{ name: "Window:SetSpectators(list)", desc: "Updates the displayed list of spectator names inside the Spectators overlay." },
			{ name: "Window:SetAccent(Color3)", desc: "Updates the primary accent color across all active UI elements live." },
			{ name: "Window:SaveConfig(name)", desc: "Serializes all registered control values (except IgnoreConfig = true) to JSON." },
			{ name: "Window:LoadConfig(name)", desc: "Loads a saved JSON config and invokes element callbacks." },
			{ name: "Window:DeleteConfig(name)", desc: "Deletes a saved config file from disk." },
			{ name: "Window:ListConfigs()", desc: "Returns a sorted list of saved config names." },
			{ name: "Window:SetAutoload(name) / LoadAutoload()", desc: "Sets or loads the default autoload config." },
			{ name: "Window:Unload()", desc: "Disconnects all signals, restores mouse state, and destroys the ScreenGui." },
		],
		windowApi: `local MainTab = Window:AddTab("Main")
local General = MainTab:AddLeftSection("General")
local Utilities = MainTab:AddRightSection("Utilities")

local Controls = General:AddList({
\t{ Type = "Toggle", Text = "Enabled", Default = true },
\t{ Type = "Button", Text = "Run", Callback = function() end },
})`,
		windowMethods: [
			{ name: "Window:AddTab(name)", desc: "Creates a tab button and a two-column scrollable page." },
			{ name: "Window:SetTitle(str) / SetSubtitle(str)", desc: "Updates the header title or right-aligned version subtitle." },
			{ name: "Window:SetVisible(bool) / Toggle()", desc: "Animates opening or closing the window and closes open popups." },
			{ name: "Window:SetToggleKey(Enum.KeyCode)", desc: "Changes the global key used to toggle menu visibility." },
			{ name: "Window:SetAutoUnlockMouse(bool)", desc: "Enables or disables automatic mouse unlock while the menu is visible." },
			{ name: "Window:OnToggle(fn) / Destroy()", desc: "Subscribes to visibility changes or unloads the UI." },
			{ name: "Tab:AddLeftSection(title) / AddRightSection(title)", desc: "Adds a cutout-header groupbox to the left or right column." },
			{ name: "Section:AddList(items) / AddItems(items)", desc: "Builds a list of controls declaratively from a table of { Type = ..., Text = ... } entries." },
		],
		elements: [
			{
				id: "toggle",
				group: "Inputs",
				title: "Toggle",
				method: "Section:AddToggle(opts)",
				summary: "Sharp 11x11 checkbox with optional inline :AddKeybind() and :AddColorPicker() attachments.",
				demoType: "toggle",
				code: `local Toggle = General:AddToggle({
\tText = "Feature Enabled",
\tDefault = false,
\tCallback = function(state)
\t\tprint("Toggle:", state)
\tend,
})

Toggle:AddKeybind({
\tName = "Feature Bind",
\tDefault = Enum.KeyCode.Q,
\tMode = "Toggle",
})

Toggle:AddColorPicker({
\tDefault = Color3.fromRGB(220, 42, 42),
})`,
				options: [
					{ name: "Text", type: "string", def: "\"Toggle\"", desc: "Label displayed next to the checkbox." },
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
				code: `local Btn = General:AddButton({
\tText = "Run Action",
\tCallback = function()
\t\tWindow:Notify({ Title = "Halcyon", Content = "Action executed.", Type = "Success" })
\tend,
})

Btn:AddButton({
\tText = "Reset",
\tCallback = function()
\t\tWindow.Toggles["Feature Enabled"]:Set(false)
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
				code: `local Slider = General:AddSlider({
\tText = "Speed Multiplier",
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
					{ name: "Increment", type: "number", def: "10^-Rounding", desc: "Snap and +/- step amount." },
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
				code: `local ModeList = General:AddDropdown({
\tText = "Target Mode",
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
				code: `local Bind = Utilities:AddKeybind({
\tText = "Quick Bind",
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
				code: `local Input = Utilities:AddTextBox({
\tText = "Custom Label",
\tPlaceholder = "Enter custom text...",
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
				code: `Utilities:AddColorPicker({
\tText = "Primary Color",
\tDefault = Color3.fromRGB(220, 42, 42),
\tCallback = function(color)
\t\tWindow:SetAccent(color)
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
				code: `Utilities:AddSeparator("Info")
local Status = Utilities:AddLabel("Status: Idle")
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
