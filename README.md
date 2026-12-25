<div align="center">

# Valkyrie

**Modular Roblox UI Frameworks**

[![Documentation](https://img.shields.io/badge/Documentation-Live_Website-0A84FF?style=for-the-badge)](https://czmenz.github.io/Valkyrie/)
[![Sample](https://img.shields.io/badge/Sample-Halcyon.lua-30D158?style=for-the-badge)](Samples/Halcyon.lua)
[![GitHub](https://img.shields.io/badge/GitHub-czmenz%2FValkyrie-1C1C1E?style=for-the-badge)](https://github.com/czmenz/Valkyrie)

<br />

### Valkyrie Halcyon

<img src="Assets/ValkyrieHalcyon.png" alt="Valkyrie Halcyon Preview" width="460" />

<br />

[Open Documentation Website](https://czmenz.github.io/Valkyrie/) &nbsp;|&nbsp; [View Sample (`Samples/Halcyon.lua`)](Samples/Halcyon.lua) &nbsp;|&nbsp; [Main Loader (`Valkyrie Halcyon/main.lua`)](https://raw.githubusercontent.com/czmenz/Valkyrie/main/Valkyrie%20Halcyon/main.lua)

</div>

---

<h2 align="center">Load Framework</h2>

<p align="center">
  <strong>Direct Raw URL:</strong><br />
  <code>https://raw.githubusercontent.com/czmenz/Valkyrie/main/Valkyrie%20Halcyon/main.lua</code>
</p>

```lua
local Halcyon = loadstring(game:HttpGet("https://raw.githubusercontent.com/czmenz/Valkyrie/main/Valkyrie%20Halcyon/main.lua"))()

local Window = Halcyon:Init({
	Title = "Valkyrie Halcyon",
	Subtitle = "v1.0",
	Size = UDim2.fromOffset(540, 590),
	ToggleKey = Enum.KeyCode.Insert,
	ConfigFolder = "ValkyrieHalcyon",
	Accent = Color3.fromRGB(220, 42, 42),
	AutoUnlockMouse = true,
	Watermark = true,
})
```

<h2 align="center">Run Sample Template</h2>

<p align="center">
  <strong>Sample Raw URL:</strong><br />
  <code>https://raw.githubusercontent.com/czmenz/Valkyrie/main/Samples/Halcyon.lua</code>
</p>

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/czmenz/Valkyrie/main/Samples/Halcyon.lua"))()
```
