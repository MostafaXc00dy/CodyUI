# CodyUI

CodyUI is a general-purpose Roblox UI library based on [WindUI](https://github.com/Footagesus/WindUI). It provides windows, tabs, themes, common controls, and config saving and loading.

## Install

```lua
local CodyUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/MostafaXc00dy/CodyUI/main/dist/main.lua"))()
```

## Example

```lua
local CodyUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/MostafaXc00dy/CodyUI/main/dist/main.lua"))()

local Window = CodyUI:CreateWindow({ Title = "Example" })
local Tab = Window:Tab({ Title = "Controls" })
Tab:Toggle({ Title = "Enabled", Value = false })
```

## CodyUI additions

- Toggles can include a Colorpicker and a Keybind.
- Keybinds support keyboard keys and mouse buttons.
- Colorpickers support Rainbow; configs keep the base color, Rainbow state and speed separate.
- Configs save and restore toggle colorpicker and keybind settings.

## Credits and license

CodyUI is developed and maintained by c00dy. It is based on WindUI by [Footagesus](https://github.com/Footagesus/WindUI); the original project and its copyrights are retained.

MIT License. See [LICENSE](LICENSE).
