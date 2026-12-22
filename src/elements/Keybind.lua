local Creator = require("../modules/Creator")
local New = Creator.New
local KeybindInput = require("./KeybindInput")

local Element = {
	UICorner = 6,
	UIPadding = 8,
}

local CreateLabel = require("../components/ui/Label").New

function Element:New(Config)
	local Keybind = {
		__type = "Keybind",
		Title = Config.Title or "Keybind",
		Desc = Config.Desc or nil,
		Locked = Config.Locked or false,
		LockedTitle = Config.LockedTitle,
		Value = KeybindInput.Normalize(Config.Value) or (type(Config.Value) == "string" and Config.Value) or "F",
		Callback = Config.Callback or function() end,
		CanChange = Config.CanChange ~= false,
		Blacklist = Config.Blacklist or {},
		Picking = false,
		UIElements = {},
	}

	local CanCallback = true

	Keybind.KeybindFrame = require("../components/window/Element")({
		Title = Keybind.Title,
		Desc = Keybind.Desc,
		Parent = Config.Parent,
		TextOffset = 85,
		Hover = Keybind.CanChange,
		Tab = Config.Tab,
		Index = Config.Index,
		Window = Config.Window,
		ElementTable = Keybind,
		ParentConfig = Config,
		Tags = Config.Tags,
	})

	Keybind.UIElements.Keybind = CreateLabel(
		KeybindInput.Display(Keybind.Value),
		nil,
		Keybind.KeybindFrame.UIElements.Main,
		nil,
		Config.Window.NewElements and 12 or 10
	)

	Keybind.UIElements.Keybind.Size =
		UDim2.new(0, 12 + 12 + Keybind.UIElements.Keybind.Frame.Frame.TextLabel.TextBounds.X, 0, 42)
	Keybind.UIElements.Keybind.AnchorPoint = Vector2.new(1, 0.5)
	Keybind.UIElements.Keybind.Position = UDim2.new(1, 0, 0.5, 0)
	Keybind.UIElements.Keybind.Interactable = false

	New("UIScale", {
		Parent = Keybind.UIElements.Keybind,
		Scale = 0.85,
	})

	Creator.AddSignal(
		Keybind.UIElements.Keybind.Frame.Frame.TextLabel:GetPropertyChangedSignal("TextBounds"),
		function()
			Keybind.UIElements.Keybind.Size =
				UDim2.new(0, 12 + 12 + Keybind.UIElements.Keybind.Frame.Frame.TextLabel.TextBounds.X, 0, 42)
		end
	)

	function Keybind:Lock()
		Keybind.Locked = true
		CanCallback = false
		return Keybind.KeybindFrame:Lock(Keybind.LockedTitle)
	end
	function Keybind:Unlock()
		Keybind.Locked = false
		CanCallback = true
		return Keybind.KeybindFrame:Unlock()
	end

	function Keybind:Set(v)
		local normalizedValue = KeybindInput.Normalize(v) or (type(v) == "string" and v)
		if not normalizedValue or normalizedValue == "Escape" then return false end
		Keybind.Value = normalizedValue
		Keybind.UIElements.Keybind.Frame.Frame.TextLabel.Text = KeybindInput.Display(normalizedValue)
		return true
	end

	if Keybind.Locked then
		Keybind:Lock()
	end

	local disconnectKeybind = KeybindInput.Attach(Keybind.UIElements.Keybind, {
		ClickTarget = Keybind.KeybindFrame.UIElements.Main,
		Get = function() return Keybind.Value end,
		Set = function(key) Keybind:Set(key) end,
		Enabled = function() return CanCallback end,
		CanChange = Keybind.CanChange,
		Blacklist = Keybind.Blacklist,
		OnPicking = function(value) Keybind.Picking = value end,
		Activate = function(key) Creator.SafeCallback(Keybind.Callback, key) end,
	})
	local destroyFrame = Keybind.KeybindFrame.Destroy
	function Keybind.KeybindFrame:Destroy()
		disconnectKeybind()
		destroyFrame(self)
	end

	return Keybind.__type, Keybind
end

return Element
