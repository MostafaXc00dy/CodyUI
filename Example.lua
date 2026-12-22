local CodyUI = loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/MostafaXc00dy/CodyUI/main/dist/main.lua"
))()

local Window = CodyUI:CreateWindow({ Title = "CodyUI" })
local Tab = Window:Tab({ Title = "Controls" })
Tab:Toggle({ Title = "Enabled", Value = false })
