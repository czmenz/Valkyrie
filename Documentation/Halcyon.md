# Valkyrie Halcyon — Documentation

Modular Roblox UI Framework inspired by the classic *informant.wtf* aesthetic: sharp 1px double borders, cutout section headers, crimson accent lines, floating popups, live theme accent switching, overlays, notifications, and JSON config management.

- **Repository:** https://github.com/czmenz/Valkyrie
- **Sample Template:** [Samples/Halcyon.lua](../Samples/Halcyon.lua)

---

## 1. Loading the Framework

### Online (GitHub `HttpGet`)

```lua
local Halcyon = loadstring(game:HttpGet("https://raw.githubusercontent.com/czmenz/Valkyrie/main/Valkyrie%20Halcyon/main.lua"))()
local Library = Halcyon.Init({
	ConfigFolder = "ValkyrieHalcyon",
})
```

### Local (`loadfile` in Potassium / Workspace)

```lua
local Halcyon = assert(loadfile("Frameworks/Valkyrie Halcyon/main.lua"))()
local Library = Halcyon.Init({
	Local = true,
	Root = "Frameworks/Valkyrie Halcyon/",
	ConfigFolder = "ValkyrieHalcyon",
})
```

### `Halcyon.Init(options)`

| Option | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `BaseUrl` | `string` | GitHub raw `main` URL | Forces remote loading of submodules from this base URL. |
| `Root` | `string` | `"Frameworks/Valkyrie Halcyon/"` | Local folder path used when loading via `loadfile`. |
| `Local` | `boolean` | `false` | When `true`, prefers local `loadfile` even if `BaseUrl` is set. |
| `ConfigFolder` | `string` | `"ValkyrieHalcyon"` | Folder name in executor workspace where JSON configs & `autoload.txt` are stored. |
| `Theme` | `table` | `Theme.Defaults` | Optional color overrides (e.g. `{ Accent = Color3.fromRGB(220, 42, 42) }`). |

---

## 2. Library API

| Method / Property | Description |
| :--- | :--- |
| `Library:CreateWindow(opts)` | Creates the main UI window, notification stack, and overlays. |
| `Library:Notify(opts)` | Displays a toast notification (`Title`, `Content`, `Duration`, `Type`: `"Info" \| "Success" \| "Warning" \| "Danger"`). |
| `Library:SetWatermarkVisible(bool)` | Shows or hides the top-left watermark bar. |
| `Library:SetWatermarkText(str)` | Updates the watermark text and auto-resizes the bar. |
| `Library:SetKeybindListVisible(bool)` | Shows or hides the floating active keybinds list. |
| `Library:SetAccent(Color3)` | Live-updates the accent color across the entire UI. |
| `Library:SaveConfig(name)` | Saves all registered flags (except `IgnoreConfig = true`) to JSON. |
| `Library:LoadConfig(name)` | Loads a saved JSON config and applies values + callbacks. |
| `Library:DeleteConfig(name)` | Deletes a saved config file. |
| `Library:ListConfigs()` | Returns a sorted array of saved config names. |
| `Library:SetAutoload(name)` | Marks a config to load automatically via `LoadAutoload()`. |
| `Library:LoadAutoload()` | Loads the autoload config if configured. |
| `Library:Unload()` | Cleanly disconnects all events and destroys the `ScreenGui`. |
| `Library.Toggles[flag]` | Direct access table for registered Toggle elements. |
| `Library.Options[flag]` | Direct access table for Sliders, Dropdowns, Keybinds, TextBoxes, and ColorPickers. |

---

## 3. Window & Tabs

### `Library:CreateWindow(opts)`

```lua
local Window = Library:CreateWindow({
	Title = "Valkyrie Halcyon",
	Subtitle = "v1.0",
	Size = UDim2.fromOffset(540, 590),
	ToggleKey = Enum.KeyCode.RightShift,
	Visible = true,
})
```

**Window Methods:**
- `Window:AddTab(name)` → returns `Tab`
- `Window:SetTitle(text)` / `Window:SetSubtitle(text)`
- `Window:SetVisible(bool)` / `Window:Toggle()`
- `Window:SetToggleKey(Enum.KeyCode)`
- `Window:OnToggle(fn)`
- `Window:Destroy()`

### `Window:AddTab(name)` & Sections

Each tab contains two scrollable columns (`Left` and `Right`).

```lua
local MainTab = Window:AddTab("Main")

local LeftSec = MainTab:AddLeftSection("General")
local RightSec = MainTab:AddRightSection("Utilities")
-- Or alternate automatically:
local AutoSec = MainTab:AddSection("Extra") -- "Left" | "Right" | "Auto"
```

---

## 4. UI Elements Reference

### Toggle (`Section:AddToggle`)

Supports inline `:AddKeybind()` and `:AddColorPicker()` attachments on the same row.

```lua
local Toggle = LeftSec:AddToggle({
	Text = "Feature Enabled",
	Flag = "Main_Enabled",
	Default = false,
	Callback = function(state)
		print("Enabled:", state)
	end,
})

Toggle:AddKeybind({
	Name = "Feature Bind",
	Flag = "Main_EnabledBind",
	Default = Enum.KeyCode.Q,
	Mode = "Toggle", -- "Toggle" | "Hold" | "Always"
})

Toggle:AddColorPicker({
	Flag = "Main_HighlightColor",
	Default = Color3.fromRGB(220, 42, 42),
})

-- Methods:
Toggle:Set(true)
local current = Toggle:Get()
Toggle:OnChanged(function(val) end)
Toggle:SetText("New Label")
```

### Button (`Section:AddButton`)

Supports optional split sub-button on the right half via `:AddButton()`.

```lua
local Btn = LeftSec:AddButton({
	Text = "Run Action",
	Callback = function()
		Library:Notify({ Title = "Info", Content = "Executed!", Type = "Success" })
	end,
})

Btn:AddButton({
	Text = "Reset",
	Callback = function()
		Toggle:Set(false)
	end,
})
```

### Slider (`Section:AddSlider`)

Includes clickable `+` and `-` steppers in the header.

```lua
local Slider = LeftSec:AddSlider({
	Text = "Multiplier",
	Flag = "Main_Mult",
	Min = 0.1,
	Max = 5.0,
	Default = 1.0,
	Increment = 0.1,
	Rounding = 1,
	Suffix = "x",
	Callback = function(val) end,
})

Slider:Set(2.5)
local v = Slider:Get()
```

### Dropdown / List (`Section:AddDropdown` / `Section:AddList`)

Supports both single-select and `Multi = true`.

```lua
local ModeList = LeftSec:AddDropdown({
	Text = "Target Mode",
	Flag = "Main_Mode",
	Values = { "Closest", "Lowest HP", "Crosshair" },
	Default = "Closest",
	Callback = function(selected) end,
})

local MultiList = LeftSec:AddDropdown({
	Text = "Channels",
	Flag = "Main_Channels",
	Values = { "Primary", "Secondary", "Debug" },
	Multi = true,
	Default = { "Primary" },
	Callback = function(map)
		-- map["Primary"] == true
	end,
})

ModeList:Refresh({ "Option A", "Option B" }, "Option A")
```

### Keybind (`Section:AddKeybind`)

Left-click to bind keyboard or mouse buttons (`Esc` / `Backspace` clears to `None`). Right-click opens the mode selector (`Toggle`, `Hold`, `Always`).

```lua
local Bind = RightSec:AddKeybind({
	Text = "Quick Bind",
	Flag = "Util_QuickBind",
	Default = Enum.KeyCode.F,
	Mode = "Hold",
	Callback = function(active) end,
})

local isHeld = Bind:GetState()
```

### TextBox (`Section:AddTextBox` / `Section:AddInput`)

```lua
local Input = RightSec:AddTextBox({
	Text = "Custom Label",
	Flag = "Util_Label",
	Placeholder = "Enter text...",
	Default = "",
	Numeric = false,
	Finished = true, -- true = fire callback only on FocusLost
	Callback = function(text) end,
})
```

### ColorPicker (`Section:AddColorPicker`)

Opens a floating HSV Saturation/Value box, Hue rainbow slider, and `#RRGGBB` Hex editor.

```lua
local Picker = RightSec:AddColorPicker({
	Text = "Theme Accent",
	Flag = "Settings_Accent",
	Default = Color3.fromRGB(220, 42, 42),
	Callback = function(color)
		Library:SetAccent(color)
	end,
})
```

### Separator & Label (`Section:AddSeparator`, `Section:AddLabel`)

```lua
RightSec:AddSeparator("Status") -- or AddSeparator() for a plain line
local Status = RightSec:AddLabel("Status: Idle")
Status:SetText("Status: Running")
Status:SetColor(Color3.fromRGB(70, 200, 110))
```

---

## 5. Minimal Complete Example

```lua
local Halcyon = loadstring(game:HttpGet("https://raw.githubusercontent.com/czmenz/Valkyrie/main/Valkyrie%20Halcyon/main.lua"))()
local Library = Halcyon.Init({ ConfigFolder = "ValkyrieHalcyon" })

local Window = Library:CreateWindow({
	Title = "Valkyrie Halcyon",
	Subtitle = "v1.0",
	ToggleKey = Enum.KeyCode.RightShift,
})

local Main = Window:AddTab("Main")
local Section = Main:AddLeftSection("Controls")

Section:AddToggle({
	Text = "Enabled",
	Flag = "Enabled",
	Default = true,
	Callback = function(v)
		print("Enabled:", v)
	end,
})

Section:AddSlider({
	Text = "Speed",
	Flag = "Speed",
	Min = 1,
	Max = 10,
	Default = 2,
	Increment = 0.5,
	Rounding = 1,
})

Section:AddButton({
	Text = "Notify",
	Callback = function()
		Library:Notify({
			Title = "Valkyrie Halcyon",
			Content = "Hello from Halcyon!",
			Type = "Info",
		})
	end,
})
```

