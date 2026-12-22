local CodyUI = {
	Window = nil,
	Theme = nil,
	Creator = require("./modules/Creator"),
	LocalizationModule = require("./modules/Localization"),
	NotificationModule = require("./components/Notification"),
	Themes = nil,
	Transparent = false,

	TransparencyValue = 0.15,

	UIScale = 1,

	ConfigManager = nil,
	Version = "0.0.0",

	Services = require("./utils/services/Init"),

	OnThemeChangeFunction = nil,

	cloneref = nil,
	UIScaleObj = nil,

	CreateWindow = nil,

	CurrentInput = nil,
}

local cloneref = (cloneref or clonereference or function(instance)
	return instance
end)

CodyUI.cloneref = cloneref

local HttpService = cloneref(game:GetService("HttpService"))
local Players = cloneref(game:GetService("Players"))
local CoreGui = cloneref(game:GetService("CoreGui"))
local RunService = cloneref(game:GetService("RunService"))
local UserInputService = cloneref(game:GetService("UserInputService"))

function CodyUI.GenerateGUID()
	return HttpService:GenerateGUID(false)
end

local CurInput = CodyUI.GenerateGUID()

UserInputService.InputBegan:Connect(function(Input, GameProcessed)
	--[[if GameProcessed then
		return
	end]]

	task.defer(function()
		if
			Input.UserInputType == Enum.UserInputType.MouseButton1
			or Input.UserInputType == Enum.UserInputType.Touch
		then
			if CodyUI.CurrentInput and CodyUI.CurrentInput ~= CurInput then
				return
			end

			CodyUI.CurrentInput = CurInput
			--print(CurInput)
			--CodyUI.InputStartedOnUI = false
		end
	end)
end)
UserInputService.InputEnded:Connect(function(Input, GameProcessed)
	if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
		if CodyUI.CurrentInput and CodyUI.CurrentInput ~= CurInput then
			return
		end

		CodyUI.CurrentInput = nil
	end
end)

local LocalPlayer = Players.LocalPlayer or nil

local Package = HttpService:JSONDecode(require("../build/package"))
if Package then
	CodyUI.Version = Package.version
end

local KeySystem = require("./components/KeySystem")

local Creator = CodyUI.Creator

local New = Creator.New

--local Tween = Creator.Tween
--local ServicesModule = CodyUI.Services

local Acrylic = require("./utils/Acrylic/Init")

local ProtectGui = protectgui or (syn and syn.protect_gui) or function() end

local GUIParent = gethui and gethui() or (CoreGui or LocalPlayer:WaitForChild("PlayerGui"))
local BaseDisplayOrder = 100000

local UIScaleObj = New("UIScale", {
	Scale = CodyUI.UIScale,
})

CodyUI.UIScaleObj = UIScaleObj

CodyUI.ScreenGui = New("ScreenGui", {
	Name = "CodyUI",
	Parent = GUIParent,
	IgnoreGuiInset = true,
	ScreenInsets = "None",
	DisplayOrder = BaseDisplayOrder,
}, {

	New("Folder", {
		Name = "Window",
	}),
	-- New("Folder", {
	--     Name = "Notifications"
	-- }),
	-- New("Folder", {
	--     Name = "Dropdowns"
	-- }),
	New("Folder", {
		Name = "KeySystem",
	}),
	New("Folder", {
		Name = "Popups",
	}),
	New("Folder", {
		Name = "ToolTips",
	}),
})

CodyUI.NotificationGui = New("ScreenGui", {
	Name = "CodyUI/Notifications",
	Parent = GUIParent,
	IgnoreGuiInset = true,
	DisplayOrder = BaseDisplayOrder + 1,
})
CodyUI.DropdownGui = New("ScreenGui", {
	Name = "CodyUI/Dropdowns",
	Parent = GUIParent,
	IgnoreGuiInset = true,
	DisplayOrder = BaseDisplayOrder + 2,
})
CodyUI.TooltipGui = New("ScreenGui", {
	Name = "CodyUI/Tooltips",
	Parent = GUIParent,
	IgnoreGuiInset = true,
	DisplayOrder = BaseDisplayOrder + 3,
})
ProtectGui(CodyUI.ScreenGui)
ProtectGui(CodyUI.NotificationGui)
ProtectGui(CodyUI.DropdownGui)
ProtectGui(CodyUI.TooltipGui)

Creator.Init(CodyUI)

function CodyUI:SetParent(parent)
	if CodyUI.ScreenGui then
		CodyUI.ScreenGui.Parent = parent
	end
	if CodyUI.NotificationGui then
		CodyUI.NotificationGui.Parent = parent
	end
	if CodyUI.DropdownGui then
		CodyUI.DropdownGui.Parent = parent
	end
	if CodyUI.TooltipGui then
		CodyUI.TooltipGui.Parent = parent
	end
end
math.clamp(CodyUI.TransparencyValue, 0, 1)

local Holder = CodyUI.NotificationModule.Init(CodyUI.NotificationGui)

function CodyUI:Notify(Config)
	Config.Holder = Holder.Frame
	Config.Window = CodyUI.Window
	--Config.CodyUI = CodyUI
	return CodyUI.NotificationModule.New(Config)
end

function CodyUI:SetNotificationLower(Val)
	Holder.SetLower(Val)
end

function CodyUI:SetFont(FontId)
	Creator.UpdateFont(FontId)
end

function CodyUI:OnThemeChange(func)
	CodyUI.OnThemeChangeFunction = func
end

function CodyUI:AddTheme(LTheme)
	CodyUI.Themes[LTheme.Name] = LTheme
	return LTheme
end

function CodyUI:SetTheme(Value)
	if CodyUI.Themes[Value] then
		CodyUI.Theme = CodyUI.Themes[Value]
		Creator.SetTheme(CodyUI.Themes[Value])

		if CodyUI.OnThemeChangeFunction then
			CodyUI.OnThemeChangeFunction(Value)
		end

		return CodyUI.Themes[Value]
	end
	return nil
end

function CodyUI:GetThemes()
	return CodyUI.Themes
end
function CodyUI:GetCurrentTheme()
	return CodyUI.Theme.Name
end
function CodyUI:GetTransparency()
	return CodyUI.Transparent or false
end
function CodyUI:GetWindowSize()
	return CodyUI.Window.UIElements.Main.Size
end
function CodyUI:Localization(LocalizationConfig)
	return CodyUI.LocalizationModule:New(LocalizationConfig, Creator)
end

function CodyUI:SetLanguage(Value)
	if Creator.Localization then
		return Creator.SetLanguage(Value)
	end
	return false
end

function CodyUI:ToggleAcrylic(Value)
	if CodyUI.Window and CodyUI.Window.AcrylicPaint and CodyUI.Window.AcrylicPaint.Model then
		CodyUI.Window.Acrylic = Value
		CodyUI.Window.AcrylicPaint.Model.Transparency = Value and 0.98 or 1
		if Value then
			Acrylic.Enable()
		else
			Acrylic.Disable()
		end
	end
end

function CodyUI:Gradient(stops, props)
	local colorSequence = {}
	local transparencySequence = {}

	for posStr, stop in next, stops do
		local position = tonumber(posStr)
		if position then
			position = math.clamp(position / 100, 0, 1)

			local color = stop.Color
			if typeof(color) == "string" and string.sub(color, 1, 1) == "#" then
				color = Color3.fromHex(color)
			end

			local transparency = stop.Transparency or 0

			table.insert(colorSequence, ColorSequenceKeypoint.new(position, color))
			table.insert(transparencySequence, NumberSequenceKeypoint.new(position, transparency))
		end
	end

	table.sort(colorSequence, function(a, b)
		return a.Time < b.Time
	end)
	table.sort(transparencySequence, function(a, b)
		return a.Time < b.Time
	end)

	if #colorSequence < 2 then
		table.insert(colorSequence, ColorSequenceKeypoint.new(1, colorSequence[1].Value))
		table.insert(transparencySequence, NumberSequenceKeypoint.new(1, transparencySequence[1].Value))
	end

	local gradientData = {
		Color = ColorSequence.new(colorSequence),
		Transparency = NumberSequence.new(transparencySequence),
	}

	if props then
		for k, v in pairs(props) do
			gradientData[k] = v
		end
	end

	return gradientData
end

function CodyUI:Popup(PopupConfig)
	PopupConfig.CodyUI = CodyUI
	return require("./components/popup/Init").new(PopupConfig, CodyUI.ScreenGui.Popups)
end

CodyUI.Themes = require("./themes/Init")(CodyUI, Creator)

Creator.Themes = CodyUI.Themes

CodyUI:SetTheme("Dark")
CodyUI:SetLanguage(Creator.Language)

function CodyUI:CreateWindow(Config)
	local CreateWindow = require("./components/window/Init")

	if not RunService:IsStudio() and writefile then
		if not isfolder("CodyUI") then
			makefolder("CodyUI")
		end
		if Config.Folder then
			makefolder(Config.Folder)
		else
			makefolder(Config.Title)
		end
	end

	Config.CodyUI = CodyUI
	Config.Window = CodyUI.Window
	Config.Parent = CodyUI.ScreenGui.Window

	if CodyUI.Window then
		warn("You cannot create more than one window")
		return
	end

	local CanLoadWindow = true

	local Theme = CodyUI.Themes[Config.Theme or "Dark"]

	--CodyUI.Theme = Theme
	Creator.SetTheme(Theme)

	local hwid = gethwid or function()
		return Players.LocalPlayer.UserId
	end

	local Filename = hwid()

	if Config.KeySystem then
		CanLoadWindow = false

		local function loadKeysystem()
			KeySystem.new(Config, Filename, function(c)
				CanLoadWindow = c
			end)
		end

		local keyPath = (Config.Folder or "Temp") .. "/" .. Filename .. ".key"

		if Config.KeySystem.KeyValidator then
			if Config.KeySystem.SaveKey and isfile(keyPath) then
				local savedKey = readfile(keyPath)
				local isValid = Config.KeySystem.KeyValidator(savedKey)

				if isValid then
					CanLoadWindow = true
				else
					loadKeysystem()
				end
			else
				loadKeysystem()
			end
		elseif not Config.KeySystem.API then
			if Config.KeySystem.SaveKey and isfile(keyPath) then
				local savedKey = readfile(keyPath)
				local isKey = (type(Config.KeySystem.Key) == "table") and table.find(Config.KeySystem.Key, savedKey)
					or tostring(Config.KeySystem.Key) == tostring(savedKey)

				if isKey then
					CanLoadWindow = true
				else
					loadKeysystem()
				end
			else
				loadKeysystem()
			end
		else
			if isfile(keyPath) then
				local fileKey = readfile(keyPath)
				local isSuccess = false

				for _, i in next, Config.KeySystem.API do
					local serviceData = CodyUI.Services[i.Type]
					if serviceData then
						local args = {}
						for _, argName in next, serviceData.Args do
							table.insert(args, i[argName])
						end

						local service = serviceData.New(table.unpack(args))
						local success = service.Verify(fileKey)
						if success then
							isSuccess = true
							break
						end
					end
				end

				CanLoadWindow = isSuccess
				if not isSuccess then
					loadKeysystem()
				end
			else
				loadKeysystem()
			end
		end

		repeat
			task.wait()
		until CanLoadWindow
	end

	local Window = CreateWindow(Config)

	CodyUI.Transparent = Config.Transparent
	CodyUI.Window = Window

	if Config.Acrylic then
		Acrylic.init()
	end

	-- function Window:ToggleTransparency(Value)
	--     CodyUI.Transparent = Value
	--     CodyUI.Window.Transparent = Value

	--     Window.UIElements.Main.Background.BackgroundTransparency = Value and CodyUI.TransparencyValue or 0
	--     Window.UIElements.Main.Background.ImageLabel.ImageTransparency = Value and CodyUI.TransparencyValue or 0
	--     Window.UIElements.Main.Gradient.UIGradient.Transparency = NumberSequence.new{
	--         NumberSequenceKeypoint.new(0, 1),
	--         NumberSequenceKeypoint.new(1, Value and 0.85 or 0.7),
	--     }
	-- end

	return Window
end

return CodyUI
