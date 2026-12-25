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
			"https://cdn.jsdelivr.net/gh/czmenz/Valkyrie@main/Valkyrie%20Halcyon/main.lua",
		rawSampleUrl:
			"https://cdn.jsdelivr.net/gh/czmenz/Valkyrie@main/Samples/Halcyon.lua",
		sampleFilename: "Halcyon.lua",
		sampleCode: `local Halcyon = loadstring(game:HttpGet("https://cdn.jsdelivr.net/gh/czmenz/Valkyrie@main/Valkyrie%20Halcyon/main.lua"))()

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
		initCode: `local Halcyon = loadstring(game:HttpGet("https://cdn.jsdelivr.net/gh/czmenz/Valkyrie@main/Valkyrie%20Halcyon/main.lua"))()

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
	{
		id: "solace",
		name: "Valkyrie Solace",
		category: "modern",
		categoryLabel: "Modern / Sleek",
		version: "v1.0.0",
		styleTag: "macOS Settings / Light & Dark",
		tagline:
			"Clean macOS and iPadOS Settings UI framework with collapsible sidebar trees, nested subpages, top toolbar with back/forward history and live search, inset grouped cards, animated switches, steppers, radio groups, and Light/Dark mode.",
		previewImage: "assets/solace-preview.png",
		repoUrl: "https://github.com/czmenz/Valkyrie",
		rawMainUrl:
			"https://cdn.jsdelivr.net/gh/czmenz/Valkyrie@main/Valkyrie%20Solace/main.lua",
		rawSampleUrl:
			"https://cdn.jsdelivr.net/gh/czmenz/Valkyrie@main/Samples/Solace.lua",
		sampleFilename: "Solace.lua",
		sampleCode: `local Solace = loadstring(game:HttpGet("https://cdn.jsdelivr.net/gh/czmenz/Valkyrie@main/Valkyrie%20Solace/main.lua"))()

local Window = Solace:Init({
\tTitle = "Valkyrie Solace",
\tSubtitle = "v1.0",
\tThemeMode = "Light",
\tAccent = Color3.fromRGB(0, 122, 255),
\tSize = UDim2.fromOffset(760, 520),
\tToggleKey = Enum.KeyCode.Insert,
\tConfigFolder = "ValkyrieSolace",
\tAutoUnlockMouse = true,
\tWatermark = true,
})`,
		initCode: `local Solace = loadstring(game:HttpGet("https://cdn.jsdelivr.net/gh/czmenz/Valkyrie@main/Valkyrie%20Solace/main.lua"))()

local Window = Solace:Init({
\tTitle = "Valkyrie Solace",
\tSubtitle = "v1.0",
\tThemeMode = "Light",
\tAccent = Color3.fromRGB(0, 122, 255),
\tSize = UDim2.fromOffset(760, 520),
\tToggleKey = Enum.KeyCode.Insert,
\tConfigFolder = "ValkyrieSolace",
\tAutoUnlockMouse = true,
\tWatermark = true,
})`,
		localInitCode: "",
		initOptions: [
			{ name: "Title", type: "string", def: "\"Valkyrie Solace\"", desc: "Default title shown in the right toolbar." },
			{ name: "Subtitle", type: "string", def: "\"\"", desc: "Optional subtitle shown beneath the toolbar title." },
			{ name: "ThemeMode", type: "string", def: "\"Light\"", desc: "Initial appearance mode: \"Light\" or \"Dark\"." },
			{ name: "Accent", type: "Color3", def: "Color3.fromRGB(0, 122, 255)", desc: "Primary accent color applied to active sidebar pills, switches, and buttons." },
			{ name: "Size", type: "UDim2", def: "UDim2.fromOffset(760, 520)", desc: "Initial width and height of the window." },
			{ name: "ToggleKey", type: "Enum.KeyCode", def: "Enum.KeyCode.Insert", desc: "Keybind used to toggle the menu with animation." },
			{ name: "AutoUnlockMouse", type: "boolean", def: "true", desc: "Frees the cursor and blocks clicks into the game while open." },
			{ name: "Watermark", type: "boolean", def: "false", desc: "Shows or hides the floating pill watermark on startup." },
			{ name: "KeybindList", type: "boolean", def: "false", desc: "Shows or hides the floating Keybinds card on startup." },
			{ name: "Spectators", type: "boolean", def: "false", desc: "Shows or hides the floating Spectators card on startup." },
			{ name: "ConfigFolder", type: "string", def: "\"ValkyrieSolace\"", desc: "Workspace folder used for saved JSON configs." },
		],
		libraryMethods: [
			{ name: "Solace:Loading(opts)", desc: "Displays a rounded macOS loading card with customizable step texts and progress bar." },
			{ name: "Window:Notify(opts)", desc: "Displays a rounded toast notification (Title, Content, Duration, Type)." },
			{ name: "Window:SetThemeMode(mode)", desc: "Switches live between \"Light\" and \"Dark\" macOS themes." },
			{ name: "Window:SetAccent(Color3)", desc: "Updates the primary accent color across all controls live." },
			{ name: "Window:SetWatermarkVisible(bool) / SetWatermarkText(str)", desc: "Controls the draggable pill watermark overlay." },
			{ name: "Window:SetKeybindListVisible(bool)", desc: "Shows or hides the floating Keybinds card." },
			{ name: "Window:SetSpectatorsVisible(bool) / SetSpectators(list)", desc: "Controls the floating Spectators card and its displayed names." },
			{ name: "Window:SaveConfig(name) / LoadConfig(name)", desc: "Saves or loads JSON configurations." },
			{ name: "Window:DeleteConfig(name) / ListConfigs()", desc: "Deletes or lists saved config files." },
			{ name: "Window:SetAutoload(name) / LoadAutoload()", desc: "Sets or loads the startup autoload config." },
			{ name: "Window:Unload()", desc: "Disconnects signals, restores mouse state, and destroys the ScreenGui." },
		],
		windowApi: `local General = Window:AddSidebarSection("General")
local Preview = General:AddTab("Preview", { Title = "Valkyrie Solace", Subtitle = "macOS Settings" })
local Sub = Preview:AddSubPage("Nested Page")

local Card = Preview:AddGroup("Controls")
Card:AddList({
\t{ Type = "Toggle", Text = "Enable Feature", Default = true },
\t{ Type = "Stepper", Text = "Multiplier", Default = 3.00, Increment = 0.25, Unit = "x" },
\t{ Type = "Radio", Text = "Mode", Values = { "Option 1", "Option 2" }, Default = "Option 1" },
})`,
		windowMethods: [
			{ name: "Window:AddSidebarSection(title)", desc: "Creates a collapsible section header inside the left sidebar." },
			{ name: "SidebarSection:AddTab(name, opts)", desc: "Adds a top-level sidebar page with document icon and active blue pill." },
			{ name: "Tab:AddSubPage(name, opts)", desc: "Adds an indented nested subpage beneath its parent sidebar item." },
			{ name: "Window:ToggleSidebar() / GoBack() / GoForward()", desc: "Collapses the sidebar or navigates through visited page history." },
			{ name: "Tab:AddGroup(title) / AddSection(title)", desc: "Creates an inset grouped white/dark rounded card with hairline dividers." },
			{ name: "Section:AddList(items) / AddItems(items)", desc: "Builds controls declaratively from a table of { Type = ..., Text = ... } entries." },
		],
		elements: [
			{
				id: "toggle",
				group: "Inputs",
				title: "Toggle Switch",
				method: "Section:AddToggle(opts)",
				summary: "Animated iOS pill switch with optional Subtitle, inline Keybind, and ColorPicker.",
				demoType: "toggle",
				code: `Card:AddToggle({
\tText = "Enable Feature",
\tSubtitle = "Optional description",
\tDefault = true,
\tCallback = function(state)
\t\tprint("Toggle:", state)
\tend,
})`,
				options: [
					{ name: "Text", type: "string", def: "\"Toggle\"", desc: "Primary row label." },
					{ name: "Subtitle", type: "string", def: "nil", desc: "Optional secondary muted line below Text." },
					{ name: "Default", type: "boolean", def: "false", desc: "Initial switch state." },
				],
			},
			{
				id: "stepper",
				group: "Inputs",
				title: "Stepper & Slider",
				method: "Section:AddStepper / AddSlider",
				summary: "Numeric stepper box (3.00 ^v Label) and smooth circular-knob iOS slider.",
				demoType: "slider",
				code: `Card:AddStepper({
\tText = "Multiplier",
\tSubtitle = "Step value with arrows",
\tMin = 0.5,
\tMax = 10.0,
\tDefault = 3.00,
\tIncrement = 0.25,
\tRounding = 2,
\tUnit = "x",
})`,
				options: [
					{ name: "Min / Max", type: "number", def: "0 / 100", desc: "Numeric range bounds." },
					{ name: "Increment", type: "number", def: "0.5", desc: "Step change on up/down click." },
					{ name: "Unit", type: "string", def: "\"\"", desc: "Label shown to the right of the stepper." },
				],
			},
			{
				id: "radio",
				group: "Selections",
				title: "Radio Group",
				method: "Section:AddRadio(opts)",
				summary: "Horizontal circular radio buttons (Option 1 / Option 2) inside a settings row.",
				demoType: "dropdown",
				code: `Card:AddRadio({
\tText = "Alignment",
\tValues = { "Option 1", "Option 2" },
\tDefault = "Option 1",
\tCallback = function(val)
\t\tprint("Selected:", val)
\tend,
})`,
				options: [
					{ name: "Values", type: "table", def: "{\"Option 1\", \"Option 2\"}", desc: "Array of radio choices." },
					{ name: "Default", type: "string", def: "Values[1]", desc: "Initially selected choice." },
				],
			},
			{
				id: "dropdown",
				group: "Selections",
				title: "Dropdown Picker",
				method: "Section:AddDropdown(opts)",
				summary: "macOS popup picker supporting single and multi-select lists.",
				demoType: "dropdown",
				code: `Card:AddDropdown({
\tText = "Single Picker",
\tValues = { "Option A", "Option B", "Option C" },
\tDefault = "Option A",
})`,
				options: [
					{ name: "Values", type: "table", def: "{}", desc: "Selectable options." },
					{ name: "Multi", type: "boolean", def: "false", desc: "Enables multi-select map." },
				],
			},
			{
				id: "textbox",
				group: "Inputs",
				title: "TextBox",
				method: "Section:AddTextBox(opts)",
				summary: "Right-aligned rounded macOS text field with focus accent ring.",
				demoType: "textbox",
				code: `Card:AddTextBox({
\tText = "Custom Text",
\tSubtitle = "Saved inside config JSON",
\tPlaceholder = "Enter text...",
})`,
				options: [
					{ name: "Placeholder", type: "string", def: "\"Enter text...\"", desc: "Hint shown when empty." },
					{ name: "Finished", type: "boolean", def: "false", desc: "Fires Callback only on FocusLost when true." },
				],
			},
			{
				id: "button",
				group: "Actions",
				title: "Button",
				method: "Section:AddButton(opts)",
				summary: "Rounded macOS pill button with Primary accent option and SubButton support.",
				demoType: "button",
				code: `local Btn = Card:AddButton({
\tText = "Notify",
\tRowText = "Actions",
\tPrimary = true,
\tCallback = function()
\t\tWindow:Notify({ Title = "Solace", Content = "Done!", Type = "Success" })
\tend,
})`,
				options: [
					{ name: "Text", type: "string", def: "\"Button\"", desc: "Button label." },
					{ name: "Primary", type: "boolean", def: "false", desc: "Renders solid Accent fill when true." },
				],
			},
			{
				id: "keybind",
				group: "Inputs",
				title: "Keybind",
				method: "Section:AddKeybind(opts)",
				summary: "Rounded keycap pill with Toggle, Hold, and Always modes on right-click.",
				demoType: "keybind",
				code: `Card:AddKeybind({
\tText = "Action Keybind",
\tDefault = Enum.KeyCode.F,
\tMode = "Hold",
})`,
				options: [
					{ name: "Default", type: "EnumItem", def: "nil", desc: "Initial KeyCode or UserInputType." },
					{ name: "Mode", type: "string", def: "\"Toggle\"", desc: "\"Toggle\" | \"Hold\" | \"Always\"." },
				],
			},
			{
				id: "colorpicker",
				group: "Selections",
				title: "ColorPicker",
				method: "Section:AddColorPicker(opts)",
				summary: "Rounded color swatch opening a floating HSV Saturation/Value and Hex picker.",
				demoType: "colorpicker",
				code: `Card:AddColorPicker({
\tText = "Accent Color",
\tDefault = Color3.fromRGB(0, 122, 255),
\tCallback = function(c)
\t\tWindow:SetAccent(c)
\tend,
})`,
				options: [
					{ name: "Default", type: "Color3", def: "System Blue", desc: "Initial swatch Color3 value." },
				],
			},
			{
				id: "info",
				group: "Layout & Info",
				title: "Info & Label",
				method: "Section:AddInfo / AddLabel",
				summary: "Settings row with right-aligned Label and clickable circular (i) info button.",
				demoType: "misc",
				code: `Card:AddInfo({
\tText = "Framework Status",
\tSubtitle = "Click info icon for details",
\tValue = "Ready",
\tInfoText = "All Solace UI components are active.",
})`,
				options: [
					{ name: "Value", type: "string", def: "\"\"", desc: "Right-aligned status text." },
					{ name: "InfoText", type: "string", def: "Subtitle", desc: "Notification text shown when (i) is clicked." },
				],
			},
		],
	},
	{
		id: "nebula",
		name: "Valkyrie Nebula",
		category: "modern",
		categoryLabel: "Modern / Sleek",
		version: "v1.0.0",
		styleTag: "Obsidian / Violet Sub-Tabs",
		tagline:
			"Dark obsidian Roblox UI framework with categorized Lucide sidebar, animated sub-tabs bar, master group toggles, centered icons, inline HSV ColorPicker & settings cog popups, footer status bar, loading screen, and JSON configs.",
		previewImage: "assets/nebula-preview.png",
		repoUrl: "https://github.com/czmenz/Valkyrie",
		rawMainUrl:
			"https://cdn.jsdelivr.net/gh/czmenz/Valkyrie@main/Valkyrie%20Nebula/main.lua",
		rawSampleUrl:
			"https://cdn.jsdelivr.net/gh/czmenz/Valkyrie@main/Samples/Nebula.lua",
		sampleFilename: "Nebula.lua",
		sampleCode: `local Nebula = loadstring(game:HttpGet("https://cdn.jsdelivr.net/gh/czmenz/Valkyrie@main/Valkyrie%20Nebula/main.lua"))()

local Window = Nebula:Init({
\tTitle = "Nebula",
\tFooterLeft = "Valkyrie Nebula for Roblox",
\tUsageTime = "32 days left",
\tUsername = "Nebula",
\tSize = UDim2.fromOffset(740, 540),
\tToggleKey = Enum.KeyCode.Insert,
\tConfigFolder = "ValkyrieNebula",
\tAccent = Color3.fromRGB(124, 92, 255),
\tAutoUnlockMouse = true,
\tWatermark = true,
})`,
		initCode: `local Nebula = loadstring(game:HttpGet("https://cdn.jsdelivr.net/gh/czmenz/Valkyrie@main/Valkyrie%20Nebula/main.lua"))()

local Window = Nebula:Init({
\tTitle = "Nebula",
\tFooterLeft = "Valkyrie Nebula for Roblox",
\tUsageTime = "32 days left",
\tUsername = "Nebula",
\tSize = UDim2.fromOffset(740, 540),
\tToggleKey = Enum.KeyCode.Insert,
\tConfigFolder = "ValkyrieNebula",
\tAccent = Color3.fromRGB(124, 92, 255),
\tAutoUnlockMouse = true,
\tWatermark = true,
})`,
		localInitCode: "",
		initOptions: [
			{ name: "Title", type: "string", def: "\"Nebula\"", desc: "Sidebar brand text shown with the signature violet underline." },
			{ name: "BrandHighlight", type: "number", def: "math.ceil(#Title * 0.55)", desc: "Length proportion highlighted by the accent underline bar." },
			{ name: "FooterLeft", type: "string", def: "\"Nebula for Roblox\"", desc: "Bottom-left status string inside the footer bar." },
			{ name: "UsageTime", type: "string", def: "\"32 days left\"", desc: "Bottom-right usage/subscription label (settable dynamically via Window:SetUsageTime)." },
			{ name: "Username", type: "string", def: "\"Nebula\"", desc: "Bottom-right accented username label (settable dynamically via Window:SetUsername)." },
			{ name: "Size", type: "UDim2", def: "UDim2.fromOffset(740, 540)", desc: "Initial width and height of the window." },
			{ name: "ToggleKey", type: "Enum.KeyCode", def: "Enum.KeyCode.Insert", desc: "Keybind used to open and close the menu with scale animation." },
			{ name: "Accent", type: "Color3", def: "Color3.fromRGB(124, 92, 255)", desc: "Primary violet accent applied to checkboxes, sliders, sub-tabs, and underlines." },
			{ name: "AutoUnlockMouse", type: "boolean", def: "true", desc: "Automatically frees the cursor and sinks clicks while open." },
			{ name: "Watermark / KeybindList / Spectators", type: "boolean", def: "false", desc: "Initial visibility state for floating Nebula overlays." },
			{ name: "ConfigFolder", type: "string", def: "\"ValkyrieNebula\"", desc: "Workspace folder used for saved JSON configs and autoload.txt." },
		],
		libraryMethods: [
			{ name: "Nebula:Loading(opts)", desc: "Displays a dark Nebula loading card with accent underline, step progress, and animations." },
			{ name: "Window:Notify(opts)", desc: "Displays an animated Nebula notification with Lucide type badge and progress countdown." },
			{ name: "Window:SetFooter(left, usage, user)", desc: "Updates bottom footer text, usage time, and username dynamically at runtime." },
			{ name: "Window:SetAccent(Color3)", desc: "Updates the primary accent color across all controls live." },
			{ name: "Window:SetWatermarkVisible(bool) / SetWatermarkText(str)", desc: "Controls the draggable Nebula watermark bar." },
			{ name: "Window:SetKeybindListVisible(bool)", desc: "Shows or hides the floating Keybinds card." },
			{ name: "Window:SetSpectatorsVisible(bool) / SetSpectators(list)", desc: "Controls the floating Spectators overlay." },
			{ name: "Window:SaveConfig(name) / LoadConfig(name)", desc: "Saves or loads JSON config profiles." },
			{ name: "Window:DeleteConfig(name) / ListConfigs()", desc: "Deletes or lists saved JSON profiles." },
			{ name: "Window:SetAutoload(name) / LoadAutoload()", desc: "Sets or loads the default startup config." },
			{ name: "Window:Unload()", desc: "Disconnects signals, restores mouse state, and destroys the ScreenGui." },
		],
		windowApi: `local Visuals = Window:AddCategory("Visuals")
local Players = Visuals:AddTab("Players", { Icon = "users" })
local Enemies = Players:AddSubTab("Enemies")

local General = Enemies:AddLeftSection("General", {
\tIcon = "user",
\tHasToggle = true,
\tToggle = { Default = true },
})`,
		windowMethods: [
			{ name: "Window:AddCategory(title)", desc: "Creates a sidebar category header group." },
			{ name: "Category:AddTab(name, opts)", desc: "Adds a sidebar tab with centered Lucide icon." },
			{ name: "Tab:AddSubTab(name)", desc: "Adds a top bar sub-tab with animated pill and underline." },
			{ name: "SubTab:AddLeftSection(title, opts) / AddRightSection(title, opts)", desc: "Adds a dark rounded card with Lucide icon badge and optional master pill toggle." },
			{ name: "Section:AddList(items) / AddItems(items)", desc: "Builds controls declaratively from { Type = ..., Text = ... } tables." },
		],
		elements: [
			{
				id: "toggle",
				group: "Inputs",
				title: "Toggle & Attachments",
				method: "Section:AddToggle(opts)",
				summary: "Rounded checkbox with centered checkmark, inline ColorPicker, Keybind, and gear Settings popup.",
				demoType: "toggle",
				code: `local Name = General:AddToggle({ Text = "Name", Default = true })
Name:AddColorPicker({ Name = "Name Color", Default = Color3.fromRGB(240, 240, 246) })
Name:AddSettings(function(sub)
\tsub:AddToggle({ Text = "DisplayName", Default = true })
end)`,
				options: [
					{ name: "Text", type: "string", def: "\"Toggle\"", desc: "Row title label." },
					{ name: "Style", type: "string", def: "\"Checkbox\"", desc: "\"Checkbox\" or \"Switch\"." },
					{ name: "Default", type: "boolean", def: "false", desc: "Initial toggle state." },
				],
			},
			{
				id: "slider",
				group: "Inputs",
				title: "Slider",
				method: "Section:AddSlider(opts)",
				summary: "Smooth violet progress track with live editable value badge.",
				demoType: "slider",
				code: `General:AddSlider({
\tText = "Max Distance",
\tMin = 100,
\tMax = 2500,
\tDefault = 1200,
\tSuffix = "m",
})`,
				options: [
					{ name: "Min / Max", type: "number", def: "0 / 100", desc: "Numeric range bounds." },
					{ name: "Rounding", type: "number", def: "0", desc: "Decimal precision." },
					{ name: "Suffix", type: "string", def: "\"\"", desc: "Unit suffix displayed after value." },
				],
			},
			{
				id: "dropdown",
				group: "Selections",
				title: "Dropdown",
				method: "Section:AddDropdown(opts)",
				summary: "Dark picker supporting single and multi-select values with check icons.",
				demoType: "dropdown",
				code: `General:AddDropdown({
\tText = "Flags",
\tValues = { "Scoped", "Flashed", "Reloading" },
\tMulti = true,
\tDefault = { "Scoped", "Flashed" },
})`,
				options: [
					{ name: "Values", type: "table", def: "{}", desc: "Selectable options." },
					{ name: "Multi", type: "boolean", def: "false", desc: "Enables multi-select map." },
				],
			},
			{
				id: "colorpicker",
				group: "Selections",
				title: "HSV ColorPicker",
				method: "Section:AddColorPicker / Toggle:AddColorPicker",
				summary: "Floating HSV Saturation/Value pad, Hue rainbow slider, Brightness bar, Hex and RGB readout.",
				demoType: "colorpicker",
				code: `General:AddColorPicker({
\tText = "Accent",
\tDefault = Color3.fromRGB(124, 92, 255),
})`,
				options: [
					{ name: "Default", type: "Color3", def: "Nebula Violet", desc: "Initial Color3 value." },
				],
			},
			{
				id: "button",
				group: "Actions",
				title: "Button",
				method: "Section:AddButton(opts)",
				summary: "Compact dark action button with Primary accent option and split SubButton.",
				demoType: "button",
				code: `General:AddButton({
\tText = "Save",
\tPrimary = true,
\tCallback = function() end,
}):AddButton({ Text = "Load", Callback = function() end })`,
				options: [
					{ name: "Text", type: "string", def: "\"Button\"", desc: "Button label." },
					{ name: "Primary", type: "boolean", def: "false", desc: "Uses solid Accent fill." },
				],
			},
			{
				id: "keybind",
				group: "Inputs",
				title: "Keybind",
				method: "Section:AddKeybind / Toggle:AddKeybind",
				summary: "Compact keycap badge with Toggle, Hold, and Always modes on right-click.",
				demoType: "keybind",
				code: `General:AddKeybind({
\tText = "Active Bind",
\tDefault = Enum.KeyCode.Q,
\tMode = "Hold",
})`,
				options: [
					{ name: "Default", type: "EnumItem", def: "nil", desc: "Initial KeyCode or MouseButton." },
					{ name: "Mode", type: "string", def: "\"Toggle\"", desc: "\"Toggle\" | \"Hold\" | \"Always\"." },
				],
			},
			{
				id: "textbox",
				group: "Inputs",
				title: "TextBox",
				method: "Section:AddTextBox(opts)",
				summary: "Dark text field with animated violet focus border.",
				demoType: "textbox",
				code: `General:AddTextBox({
\tText = "Config Name",
\tPlaceholder = "Enter name...",
})`,
				options: [
					{ name: "Placeholder", type: "string", def: "\"Enter text...\"", desc: "Hint shown when empty." },
				],
			},
		],
	},
	{
		id: "nocturne",
		name: "Valkyrie Nocturne",
		category: "modern",
		categoryLabel: "Modern / Sleek",
		version: "Alpha",
		styleTag: "Neverlose CS2 / Alpha Build",
		tagline:
			"Early development Neverlose CS2-styled Roblox UI framework (800x613) with configurable Badge, UserInfo & About overlay, Dark & Light palettes, Menu & Windows DPI scaling, multi-bind Keybinds & Hotkeys, Spectators, Watermark, and Presets (Share/Import, Autosave, Recently Deleted).",
		previewImage: "assets/nocturne-preview.png",
		repoUrl: "https://github.com/czmenz/Valkyrie",
		rawMainUrl:
			"https://cdn.jsdelivr.net/gh/czmenz/Valkyrie@main/Valkyrie%20Nocturne/main.lua",
		rawSampleUrl:
			"https://cdn.jsdelivr.net/gh/czmenz/Valkyrie@main/Samples/Nocturne.lua",
		sampleFilename: "Nocturne.lua",
		sampleCode: `local Nocturne = loadstring(game:HttpGet("https://cdn.jsdelivr.net/gh/czmenz/Valkyrie@main/Valkyrie%20Nocturne/main.lua"))()

local Window = Nocturne:Init({
\tTitle = "Nocturne",
\tSubtitle = "Valkyrie Nocturne",
\tUsername = "Nocturne",
\tUserSub = "Lifetime",
\tBadge = { Visible = true, Text = "NC", AboutText = "Valkyrie Nocturne" },
\tToggleKey = Enum.KeyCode.Insert,
\tConfigFolder = "ValkyrieNocturne",
\tAccent = Color3.fromRGB(79, 125, 255),
\tScale = 1,
\tWindowsScale = 1,
\tAutoUnlockMouse = true,
\tWatermark = true,
\tKeybindList = true,
\tSpectators = true,
})`,
		initCode: `local Nocturne = loadstring(game:HttpGet("https://cdn.jsdelivr.net/gh/czmenz/Valkyrie@main/Valkyrie%20Nocturne/main.lua"))()

local Window = Nocturne:Init({
\tTitle = "Nocturne",
\tSubtitle = "Valkyrie Nocturne",
\tUsername = "Nocturne",
\tUserSub = "Lifetime",
\tBadge = { Visible = true, Text = "NC", AboutText = "Valkyrie Nocturne" },
\tToggleKey = Enum.KeyCode.Insert,
\tConfigFolder = "ValkyrieNocturne",
\tAccent = Color3.fromRGB(79, 125, 255),
\tScale = 1,
\tWindowsScale = 1,
\tAutoUnlockMouse = true,
\tWatermark = true,
\tKeybindList = true,
\tSpectators = true,
})`,
		localInitCode: "",
		initOptions: [
			{ name: "Title", type: "string", def: "\"Nocturne\"", desc: "Top-left brand name." },
			{ name: "Subtitle", type: "string", def: "\"Valkyrie Nocturne\"", desc: "Muted sub-label directly below Title." },
			{ name: "Badge", type: "table", def: "{ Visible = true, Text = \"NC\" }", desc: "Configurable monogram badge (Visible, Text, AboutText, BgColor, TextColor, AccentColor)." },
			{ name: "Username / UserSub", type: "string", def: "\"Nocturne\" / \"Lifetime\"", desc: "Bottom-left profile labels paired with the player's Roblox avatar thumbnail." },
			{ name: "Size", type: "UDim2", def: "UDim2.fromOffset(800, 613)", desc: "Window dimensions matching the sidebar and dual-column layout." },
			{ name: "Scale / WindowsScale", type: "number", def: "1 / 1", desc: "Independent DPI scale multipliers for the main menu and HUD overlays." },
			{ name: "ToggleKey", type: "Enum.KeyCode", def: "Enum.KeyCode.Insert", desc: "Keybind used to toggle the menu with clip-wipe animation." },
			{ name: "ThemeMode", type: "string", def: "\"Dark\"", desc: "Supports both \"Dark\" (#05080F / #4F7DFF) and \"Light\" (#F5F5F5 / #03A8F5)." },
			{ name: "Accent", type: "Color3", def: "Color3.fromRGB(79, 125, 255)", desc: "Primary accent applied to switches, sliders, active icons, and overlays." },
			{ name: "AutoUnlockMouse", type: "boolean", def: "true", desc: "Unlocks cursor and sinks clicks while the menu is visible." },
			{ name: "ConfigFolder", type: "string", def: "\"ValkyrieNocturne\"", desc: "Workspace folder used for presets.json, v2 configs, and autoload.txt." },
		],
		libraryMethods: [
			{ name: "Nocturne:Loading(opts)", desc: "Displays the startup capsule toast with configurable badge tile and step counter." },
			{ name: "Window:Notify(opts)", desc: "Shows an accent-tinted capsule notification in the top-right." },
			{ name: "Window:SetBadge(opts) / GetBadge()", desc: "Live updates badge Visibility, Text, AboutText, and Bg/Text/Accent colors." },
			{ name: "Window:SetThemeMode(mode)", desc: "Transitions smoothly (0.2s cubic) between Dark and Light palettes." },
			{ name: "Window:SetScale(n) / SetWindowsScale(n)", desc: "Updates Menu or HUD overlay scale live." },
			{ name: "Window:SetProfile(user, sub, expUnix)", desc: "Updates username, subscription label, and expiration timestamp." },
			{ name: "Window:SetWatermarkVisible(bool) / SetWatermarkText(str)", desc: "Controls the draggable watermark pill overlay." },
			{ name: "Window:SetKeybindListVisible(bool)", desc: "Controls the floating Hotkeys overlay widget." },
			{ name: "Window:SetSpectatorsVisible(bool) / SetSpectators(entries)", desc: "Controls the floating Spectators list with player avatars." },
			{ name: "Window:SaveConfig(name) / LoadConfig(name)", desc: "Saves or loads presets in PresetStore and JSON config files." },
			{ name: "Window:ExportPreset(name, oneTime) / ImportPreset(code)", desc: "Generates or imports MSCFG1 Base64 share codes." },
			{ name: "Window:Unload()", desc: "Disconnects signals, restores mouse state, and destroys the ScreenGui." },
		],
		windowApi: `local Aimbot = Window:AddCategory("AIMBOT")
local Rage = Aimbot:AddTab("Rage", { Icon = "crosshair" })
local Main = Rage:AddLeftSection("MAIN")

local Enabled = Main:AddToggle({ Text = "Enabled", Default = true })
Enabled:AddSettings(function(sub)
\tsub:AddToggle({ Text = "Resolver", Default = true })
end)`,
		windowMethods: [
			{ name: "Window:AddCategory(title)", desc: "Creates an uppercase sidebar category group." },
			{ name: "Category:AddTab(name, opts)", desc: "Adds a 32px translucent sidebar tab button with Lucide icon." },
			{ name: "Tab:AddLeftSection(title) / AddRightSection(title)", desc: "Adds a rounded 15px glass card with uppercase header label." },
			{ name: "Section:AddSubMenu(text, fn)", desc: "Adds a submenu row (e.g., Pitch >) opening a floating sub-panel." },
			{ name: "Section:AddList(items) / AddItems(items)", desc: "Declaratively creates controls from { Type = ..., Text = ... } entries." },
		],
		elements: [
			{
				id: "toggle",
				group: "Inputs",
				title: "Pill Switch & (...) Settings",
				method: "Section:AddToggle(opts)",
				summary: "32x20 pill switch with optional inline :AddSettings(), :AddColorPicker(), and :AddKeybind().",
				demoType: "toggle",
				code: `local T = Main:AddToggle({ Text = "Enabled", Default = true })
T:AddSettings(function(sub)
\tsub:AddToggle({ Text = "Resolver", Default = true })
end)`,
				options: [
					{ name: "Text", type: "string", def: "\"Toggle\"", desc: "Row label." },
					{ name: "Default", type: "boolean", def: "false", desc: "Initial switch state." },
				],
			},
			{
				id: "slider",
				group: "Inputs",
				title: "Slider",
				method: "Section:AddSlider(opts)",
				summary: "Single-row horizontal slider track with circular white thumb and editable value box.",
				demoType: "slider",
				code: `Main:AddSlider({ Text = "Field of View", Min = 0, Max = 180, Rounding = 1, Default = 180.0, Suffix = "deg" })`,
				options: [
					{ name: "Min / Max", type: "number", def: "0 / 100", desc: "Range limits." },
					{ name: "Rounding", type: "number", def: "0", desc: "Decimal places." },
				],
			},
			{
				id: "dropdown",
				group: "Selections",
				title: "Dropdown",
				method: "Section:AddDropdown(opts)",
				summary: "Translucent 134x24 selector pill supporting single and multi-select values.",
				demoType: "dropdown",
				code: `Main:AddDropdown({ Text = "Hitboxes", Values = { "Head", "Chest", "Stomach" }, Multi = true, Default = { "Head", "Chest" } })`,
				options: [
					{ name: "Values", type: "table", def: "{}", desc: "Option items." },
					{ name: "Multi", type: "boolean", def: "false", desc: "Multi-select toggle." },
				],
			},
			{
				id: "keybind",
				group: "Inputs",
				title: "Keybind",
				method: "Section:AddKeybind / Toggle:AddKeybind",
				summary: "Keycap pill synced live with the Hotkeys overlay widget.",
				demoType: "keybind",
				code: `Main:AddKeybind({ Text = "Force Shot", Default = Enum.KeyCode.F, Mode = "Always" })`,
				options: [
					{ name: "Mode", type: "string", def: "\"Toggle\"", desc: "\"Toggle\" | \"Hold\" | \"Always\"." },
				],
			},
			{
				id: "colorpicker",
				group: "Selections",
				title: "HSV ColorPicker",
				method: "Section:AddColorPicker / Toggle:AddColorPicker",
				summary: "Inline swatch opening a floating HSV, Hue, Alpha, and Hex picker.",
				demoType: "colorpicker",
				code: `Main:AddColorPicker({ Text = "Tint", Default = Color3.fromRGB(79, 125, 255) })`,
				options: [
					{ name: "Default", type: "Color3", def: "Neverlose Blue", desc: "Initial swatch Color3." },
				],
			},
			{
				id: "button",
				group: "Actions",
				title: "Button",
				method: "Section:AddButton(opts)",
				summary: "Translucent action button with Primary accent mode and split AddButton support.",
				demoType: "button",
				code: `Main:AddButton({ Text = "Save", Primary = true, Callback = function() end })`,
				options: [
					{ name: "Primary", type: "boolean", def: "false", desc: "Uses solid Accent fill." },
				],
			},
			{
				id: "textbox",
				group: "Inputs",
				title: "TextBox",
				method: "Section:AddTextBox(opts)",
				summary: "Compact 134x24 text field with smooth accent focus stroke.",
				demoType: "textbox",
				code: `Main:AddTextBox({ Text = "Profile", Placeholder = "Enter name..." })`,
				options: [
					{ name: "Placeholder", type: "string", def: "\"Enter text...\"", desc: "Hint shown when empty." },
				],
			},
		],
	},
];
