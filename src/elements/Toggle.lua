local Creator = require("../modules/Creator")
local New = Creator.New

local CreateToggle = require("../components/ui/Toggle").New
local CreateCheckbox = require("../components/ui/Checkbox").New
local CreateLabel = require("../components/ui/Label").New
local KeybindInput = require("./KeybindInput")

local Element = {}

function Element:New(Config)
	local colorConfig = Config.Colorpicker
	if colorConfig ~= nil and typeof(colorConfig) ~= "table" then
		error("Toggle.Colorpicker must be a table")
	end
	local keyConfig = Config.Keybind
	if keyConfig ~= nil and typeof(keyConfig) ~= "table" then
		error("Toggle.Keybind must be a table")
	end
	local toggleWidth = (Config.Type or "Toggle") == "Checkbox" and 26 or (Config.Window.NewElements and 52 or 24 * 1.7)
	local colorGap = 8
	local colorWidth = 26
	local colorHeight = 26
	local keyGap = 8
	local keyWidth = 56
	local controlsWidth = toggleWidth
	if keyConfig then
		controlsWidth = controlsWidth + keyWidth + keyGap
	end
	if colorConfig then
		controlsWidth = controlsWidth + colorWidth + colorGap
	end
	local Toggle = {
		__type = "Toggle",
		Title = Config.Title or "Toggle",
		Desc = Config.Desc or nil,
		Locked = Config.Locked or false,
		LockedTitle = Config.LockedTitle,
		Value = Config.Value,
		Icon = Config.Icon or nil,
		IconSize = Config.IconSize or 23, -- from 26 to 0
		Type = Config.Type or "Toggle",
		Callback = Config.Callback or function() end,
		UIElements = {},
	}
	Toggle.ToggleFrame = require("../components/window/Element")({
		Title = Toggle.Title,
		Desc = Toggle.Desc,
		-- Image = Config.Image,
		-- ImageSize = Config.ImageSize,
		-- Thumbnail = Config.Thumbnail,
		-- ThumbnailSize = Config.ThumbnailSize,
		Window = Config.Window,
		Parent = Config.Parent,
		TextOffset = (colorConfig or keyConfig) and (controlsWidth + 8) or (24 + 24 + 4),
		Hover = false,
		Tab = Config.Tab,
		Index = Config.Index,
		ElementTable = Toggle,
		ParentConfig = Config,
		Tags = Config.Tags,
	})

	local CanCallback = true

	if Toggle.Value == nil then
		Toggle.Value = false
	end

	function Toggle:Lock()
		Toggle.Locked = true
		CanCallback = false
		return Toggle.ToggleFrame:Lock(Toggle.LockedTitle)
	end
	function Toggle:Unlock()
		Toggle.Locked = false
		CanCallback = true
		return Toggle.ToggleFrame:Unlock()
	end

	if Toggle.Locked then
		Toggle:Lock()
	end

	local Toggled = Toggle.Value

	local ToggleFrame, ToggleFunc
	if Toggle.Type == "Toggle" then
		ToggleFrame, ToggleFunc = CreateToggle(
			Toggled,
			Toggle.Icon,
			Toggle.IconSize,
			Toggle.ToggleFrame.UIElements.Main,
			Toggle.Callback,
			Config.Window.NewElements,
			Config
		)
	elseif Toggle.Type == "Checkbox" then
		ToggleFrame, ToggleFunc = CreateCheckbox(
			Toggled,
			Toggle.Icon,
			Toggle.IconSize,
			Toggle.ToggleFrame.UIElements.Main,
			Toggle.Callback,
			Config
		)
	else
		error("Unknown Toggle Type: " .. tostring(Toggle.Type))
	end

	ToggleFrame.AnchorPoint = Vector2.new(1, Config.Window.NewElements and 0 or 0.5)
	ToggleFrame.Position = UDim2.new(1, 0, Config.Window.NewElements and 0 or 0.5, 0)

	if colorConfig then
		local colorHolder = New("Frame", {
			Size = UDim2.fromOffset(colorWidth, colorHeight),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			AnchorPoint = Vector2.new(1, Config.Window.NewElements and 0 or 0.5),
			Position = UDim2.new(1, -toggleWidth - colorGap - (keyConfig and (keyWidth + keyGap) or 0), Config.Window.NewElements and 0 or 0.5, 0),
			Parent = Toggle.ToggleFrame.UIElements.Main,
		})
		local pickerOptions = {}
		for key, value in next, colorConfig do
			pickerOptions[key] = value
		end
		pickerOptions.Title = pickerOptions.Title or Toggle.Title
		pickerOptions.ControlParent = colorHolder
		pickerOptions.Window = Config.Window
		pickerOptions.CodyUI = Config.CodyUI
		pickerOptions.UIScale = Config.UIScale
		pickerOptions.RainbowActive = Toggle.Value
		local _, picker = require("./Colorpicker"):New(pickerOptions)
		Toggle.Colorpicker = picker
		Toggle.UIElements.Colorpicker = picker.UIElements.Colorpicker
		Toggle.UIElements.ColorpickerHolder = colorHolder

		function Toggle:SetColor(color, transparency)
			picker:Set(color, transparency)
		end

		function Toggle:GetColor()
			return picker.BaseColor, picker.Transparency
		end
	end

	function Toggle:Set(v, isCallback, isAnim)
		if CanCallback then
			ToggleFunc:Set(v, isCallback, isAnim or false)
			Toggled = v
			Toggle.Value = v
			if Toggle.Colorpicker then
				Toggle.Colorpicker:SetRainbowActive(v)
			end
		end
	end

	Toggle:Set(Toggled, false, Config.Window.NewElements)

	local disconnectKeybind
	if keyConfig then
		local binding = {
			Value = KeybindInput.Normalize(keyConfig.Default or keyConfig.Value) or "F",
			CanChange = keyConfig.CanChange ~= false,
			Blacklist = keyConfig.Blacklist or {},
			Picking = false,
		}

		local keyHolder = New("Frame", {
			Size = UDim2.fromOffset(keyWidth, 26),
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(1, Config.Window.NewElements and 0 or 0.5),
			Position = UDim2.new(1, -toggleWidth - keyGap, Config.Window.NewElements and 0 or 0.5, 0),
			Parent = Toggle.ToggleFrame.UIElements.Main,
		})
		local keyButton = CreateLabel(KeybindInput.Display(binding.Value), nil, keyHolder, nil, 6)
		keyButton.Size = UDim2.fromScale(1, 1)
		keyButton.Frame.Frame.TextLabel.TextXAlignment = "Center"
		keyButton.Frame.Frame.TextLabel.TextSize = 14
		keyButton.Frame.Frame.UIPadding.PaddingLeft = UDim.new(0, 4)
		keyButton.Frame.Frame.UIPadding.PaddingRight = UDim.new(0, 4)
		Toggle.UIElements.Keybind = keyButton
		Toggle.Keybind = binding

		function binding:Get()
			return binding.Value
		end
		function binding:Set(value)
			local key = KeybindInput.Normalize(value)
			if not key or key == "Escape" then
				return false
			end
			binding.Value = key
			binding.Picking = false
			keyButton.Frame.Frame.TextLabel.Text = KeybindInput.Display(key)
			return true
		end
		function Toggle:SetKeybind(value)
			return binding:Set(value)
		end
		function Toggle:GetKeybind()
			return binding:Get()
		end

		disconnectKeybind = KeybindInput.Attach(keyButton, {
			Get = function() return binding.Value end,
			Set = function(key) binding:Set(key) end,
			Enabled = function() return CanCallback end,
			CanChange = binding.CanChange,
			Blacklist = binding.Blacklist,
			OnPicking = function(value) binding.Picking = value end,
			Activate = function() Toggle:Set(not Toggle.Value) end,
		})
	end

	if Toggle.Colorpicker or disconnectKeybind then
		local destroyFrame = Toggle.ToggleFrame.Destroy
		function Toggle.ToggleFrame:Destroy()
			if disconnectKeybind then
				disconnectKeybind()
				disconnectKeybind = nil
			end
			if Toggle.Colorpicker then
				Toggle.Colorpicker:DestroyRainbow()
			end
			destroyFrame(self)
		end
	end

	local CurInput = Config.CodyUI.GenerateGUID()

	if Config.Window.NewElements and ToggleFunc.Animate then
		if Toggle.Type == "Toggle" then
			Creator.AddSignal(ToggleFrame.ToggleFrame.Hitbox.InputBegan, function(Input)
				if
					not Config.Window.IsToggleDragging
					and (
						Input.UserInputType == Enum.UserInputType.MouseButton1
						or Input.UserInputType == Enum.UserInputType.Touch
					)
				then
					if Config.CodyUI.CurrentInput and Config.CodyUI.CurrentInput ~= CurInput then
						return
					end

					Config.CodyUI.CurrentInput = CurInput
					ToggleFunc:Animate(Input, Toggle)
				end
			end)
		end
		-- Creator.AddSignal(Toggle.ToggleFrame.UIElements.Main.InputEnded, function(input)
		--     if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		--         ToggleFunc:Animate(input, true, Toggle)
		--     end
		-- end)
	else
		if Toggle.Type == "Toggle" then
			Creator.AddSignal(ToggleFrame.ToggleFrame.Hitbox.MouseButton1Click, function()
				Toggle:Set(not Toggle.Value, nil, Config.Window.NewElements)
			end)
		elseif Toggle.Type == "Checkbox" then
			Creator.AddSignal(ToggleFrame.MouseButton1Click, function()
				Toggle:Set(not Toggle.Value, nil, Config.Window.NewElements)
			end)
		end
	end

	return Toggle.__type, Toggle
end

return Element
