local CodyUI = loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/MostafaXc00dy/CodyUI/main/dist/main.lua"
))()

local Window = CodyUI:CreateWindow({ Title = "CodyUI" })
local Tab = Window:Tab({ Title = "Controls" })
Tab:Toggle({
    Title = "Example",
    Value = false,
    Colorpicker = { Default = Color3.fromRGB(80, 150, 220) },
    Keybind = { Default = "X" },
})
