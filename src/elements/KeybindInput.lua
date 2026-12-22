local Creator = require("../modules/Creator")
local UserInputService = game:GetService("UserInputService")

local KeybindInput = {}
local Aliases = {
	LMB = "MouseButton1",
	RMB = "MouseButton2",
	MMB = "MouseButton3",
	MouseLeft = "MouseButton1",
	MouseRight = "MouseButton2",
	MouseLeftButton = "MouseButton1",
	MouseRightButton = "MouseButton2",
	MouseMiddle = "MouseButton3",
}
local DisplayNames = {
	MouseButton1 = "LMB",
	MouseButton2 = "RMB",
	MouseButton3 = "MMB",
}

function KeybindInput.Normalize(value)
	if typeof(value) == "EnumItem" then
		if value.EnumType == Enum.KeyCode and value ~= Enum.KeyCode.Unknown then
			return value.Name
		elseif value.EnumType == Enum.UserInputType and value.Name:match("^MouseButton%d+$") then
			return value.Name
		end
	elseif type(value) == "string" then
		value = Aliases[value] or value
		if value ~= "Unknown" then
			if value:match("^MouseButton%d+$") then
				local ok, item = pcall(function()
					return Enum.UserInputType[value]
				end)
				if ok and item then
					return value
				end
			else
				local ok, item = pcall(function()
					return Enum.KeyCode[value]
				end)
				if ok and item then
					return value
				end
			end
		end
	end
	return nil
end

function KeybindInput.Display(value)
	return DisplayNames[value] or value
end

function KeybindInput.FromInput(input)
	if input.UserInputType == Enum.UserInputType.Keyboard then
		return KeybindInput.Normalize(input.KeyCode)
	end
	return KeybindInput.Normalize(input.UserInputType)
end

function KeybindInput.Attach(button, options)
	local picking = false
	local held = {}
	local ignoreClickThrough = 0
	local clickTarget = options.ClickTarget or button
	local blocked = { Escape = true }
	for _, value in next, options.Blacklist or {} do
		local key = KeybindInput.Normalize(value)
		if key then
			blocked[key] = true
		end
	end

	local function isInsideCapture(input)
		local position = input.Position
		local origin = clickTarget.AbsolutePosition
		local size = clickTarget.AbsoluteSize
		return position.X >= origin.X and position.X <= origin.X + size.X
			and position.Y >= origin.Y and position.Y <= origin.Y + size.Y
	end

	local function setPicking(value)
		picking = value
		if options.OnPicking then options.OnPicking(value) end
		button.Frame.Frame.TextLabel.Text = value and "..." or KeybindInput.Display(options.Get())
	end

	local clickConnection = Creator.AddSignal(clickTarget.MouseButton1Click, function()
		if os.clock() < ignoreClickThrough then
			return
		end
		if options.Enabled() and options.CanChange ~= false then
			setPicking(true)
		end
	end)

	local inputConnection = Creator.AddSignal(UserInputService.InputBegan, function(input)
		local key = KeybindInput.FromInput(input)
		if picking then
			if key == "Escape" then
				setPicking(false)
			elseif key and not blocked[key] then
				if key == "MouseButton1" then
					if isInsideCapture(input) then
						return
					end
					ignoreClickThrough = os.clock() + 0.2
				end
				options.Set(key)
				held[key] = true
				setPicking(false)
			end
			return
		end
		if not options.Enabled() or UserInputService:GetFocusedTextBox() or not key then
			return
		end
		if key == options.Get() and not held[key] then
			if key == "MouseButton1" and isInsideCapture(input) then
				return
			end
			held[key] = true
			options.Activate(key)
		end
	end)
	local releaseConnection = Creator.AddSignal(UserInputService.InputEnded, function(input)
		local key = KeybindInput.FromInput(input)
		if key then
			held[key] = nil
		end
	end)

	return function()
		clickConnection:Disconnect()
		inputConnection:Disconnect()
		releaseConnection:Disconnect()
	end
end

return KeybindInput
