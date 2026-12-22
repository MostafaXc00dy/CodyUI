local Creator = require("../modules/Creator")
local New = Creator.New
local Tween = Creator.Tween

local cloneref = (cloneref or clonereference or function(instance)
	return instance
end)

local UserInputService = cloneref(game:GetService("UserInputService"))
local RunService = cloneref(game:GetService("RunService"))
local Players = cloneref(game:GetService("Players"))

local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()

local CreateButton = require("../components/ui/Button").New
local CreateInput = require("../components/ui/Input").New
local CreateToggle = require("../components/ui/Toggle").New

local Element = {
	UICorner = 9,
}

local ActiveSlider = nil

function Element:Colorpicker(Config, Window, CodyUI, OnApply)
	local Colorpicker = {
		__type = "Colorpicker",
		Title = Config.Title,
		Desc = Config.Desc,
		Default = Config.Value or Config.Default,
		Callback = Config.Callback,
		Transparency = Config.Transparency,
		UIElements = Config.UIElements,
		ManualColor = Config.BaseColor,

		TextPadding = 10,
	}

	local Connections = {}
	local IsTransparency = Colorpicker.Transparency ~= nil
	local previousColor = Config.BaseColor
	local previousTransparency = Config.Transparency
	local previousRainbow = Config.Rainbow
	local previousRainbowSpeed = Config.RainbowSpeed or 1

	function Colorpicker:Destroy()
		for _, connection in next, Connections do
			connection:Disconnect()
		end
		Connections = {}
		Config.IsShowed = false
		if Colorpicker.ColorpickerFrame.UIElements.FullScreen then
			Colorpicker.ColorpickerFrame.UIElements.FullScreen:Destroy()
		end
	end

	function Colorpicker:SetHSVFromRGB(Color)
		local H, S, V = Color3.toHSV(Color)
		Colorpicker.Hue = H
		Colorpicker.Sat = S
		Colorpicker.Vib = V
	end

	Colorpicker:SetHSVFromRGB(Colorpicker.Default)

	local ColorpickerModule = require("../components/window/Dialog")
	local ColorpickerFrame = ColorpickerModule.Create(nil, "Dialog", Window, CodyUI, Window.UIElements.Main.Main)

	Colorpicker.ColorpickerFrame = ColorpickerFrame

	ColorpickerFrame.UIElements.Main.Size = UDim2.new(1, 0, 0, 0)

	--ColorpickerFrame:Close()

	local Hue, Sat, Vib = Colorpicker.Hue, Colorpicker.Sat, Colorpicker.Vib

	Colorpicker.UIElements.Title = New("TextLabel", {
		Text = Colorpicker.Title,
		TextSize = 20,
		FontFace = Font.new(Creator.Font, Enum.FontWeight.SemiBold),
		TextXAlignment = "Left",
		Size = UDim2.new(0, 0, 0, 0),
		AutomaticSize = "Y",
		ThemeTag = {
			TextColor3 = "Text",
		},
		BackgroundTransparency = 1,
		Parent = ColorpickerFrame.UIElements.Main,
	}, {
		New("UIPadding", {
			PaddingTop = UDim.new(0, Colorpicker.TextPadding / 2),
			PaddingLeft = UDim.new(0, Colorpicker.TextPadding / 2),
			PaddingRight = UDim.new(0, Colorpicker.TextPadding / 2),
			PaddingBottom = UDim.new(0, Colorpicker.TextPadding / 2),
		}),
	})

	-- Colorpicker.UIElements.Title:GetPropertyChangedSignal("TextBounds"):Connect(function()
	--     Colorpicker.UIElements.Title.Size = UDim2.new(1,0,0,Colorpicker.UIElements.Title.TextBounds.Y)
	-- end)

	local HueDragHolder = New("Frame", {
		Size = UDim2.new(1, 0, 1, 0),
		Position = UDim2.new(0, 0, 0, 0),
		BackgroundTransparency = 1,
	})

	local SatCursor = New("Frame", {
		Size = UDim2.new(0, 14, 0, 14),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0, 0),
		Parent = HueDragHolder,
		BackgroundColor3 = Colorpicker.Default,
	}, {
		New("UIStroke", {
			Thickness = 2,
			Transparency = 0.1,
			ThemeTag = {
				Color = "Text",
			},
		}),
		New("UICorner", {
			CornerRadius = UDim.new(1, 0),
		}),
	})

	Colorpicker.UIElements.SatVibMap = New("ImageLabel", {
		Size = UDim2.fromOffset(160, 182 - 24),
		Position = UDim2.fromOffset(0, 40 + Colorpicker.TextPadding),
		Image = "rbxassetid://4155801252",
		BackgroundColor3 = Color3.fromHSV(Hue, 1, 1),
		BackgroundTransparency = 0,
		Parent = ColorpickerFrame.UIElements.Main,
	}, {
		New("UICorner", {
			CornerRadius = UDim.new(0, 8),
		}),
		Creator.NewRoundFrame(8, "SquircleOutline", {
			ThemeTag = {
				ImageColor3 = "Outline",
			},
			Size = UDim2.new(1, 0, 1, 0),
			ImageTransparency = 0.85,
			ZIndex = 99999,
		}, {
			New("UIGradient", {
				Rotation = 45,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0.0, Color3.fromRGB(255, 255, 255)),
					ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 255, 255)),
					ColorSequenceKeypoint.new(1.0, Color3.fromRGB(255, 255, 255)),
				}),
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0.0, 0.1),
					NumberSequenceKeypoint.new(0.5, 1),
					NumberSequenceKeypoint.new(1.0, 0.1),
				}),
			}),
		}),

		SatCursor,
	})

	Colorpicker.UIElements.Inputs = New("Frame", {
		AutomaticSize = "XY",
		Size = UDim2.new(0, 0, 0, 0),
		Position = UDim2.fromOffset(
			IsTransparency and 160 + 10 + 10 + 10 + 10 + 10 + 10 + 20 or 160 + 10 + 10 + 10 + 20,
			40 + Colorpicker.TextPadding
		),
		BackgroundTransparency = 1,
		Parent = ColorpickerFrame.UIElements.Main,
	}, {
		New("UIListLayout", {
			Padding = UDim.new(0, 4),
			FillDirection = "Vertical",
		}),
	})

	--	Colorpicker.UIElements.Inputs.UIListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
	--         Colorpicker.UIElements.Inputs.Size = UDim2.new(0,Colorpicker.UIElements.Inputs.UIListLayout.AbsoluteContentSize.X,0,Colorpicker.UIElements.Inputs.UIListLayout.AbsoluteContentSize.Y)
	--     end)

	local function CreatePreviewBox(PositionX, Color, Transparency)
		local Fill = New("Frame", {
			BackgroundColor3 = Color,
			BackgroundTransparency = Transparency or 0,
			Size = UDim2.fromScale(1, 1),
			ZIndex = 2,
		}, {
			New("UICorner", {
				CornerRadius = UDim.new(0, 8),
			}),
		})

		New("Frame", {
			Position = UDim2.fromOffset(PositionX, 40 + 182 - 24 + 10 + Colorpicker.TextPadding),
			Size = UDim2.fromOffset(75, 24),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			Parent = ColorpickerFrame.UIElements.Main,
		}, {
			New("UICorner", {
				CornerRadius = UDim.new(0, 8),
			}),
			New("ImageLabel", {
				Image = "http://www.roblox.com/asset/?id=14204231522",
				ImageTransparency = 0.45,
				ScaleType = Enum.ScaleType.Tile,
				TileSize = UDim2.fromOffset(40, 40),
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 1),
				ZIndex = 1,
			}, {
				New("UICorner", {
					CornerRadius = UDim.new(0, 8),
				}),
			}),
			Fill,
		})

		return Fill
	end

	local OldColorFrame = CreatePreviewBox(75 + 10, Colorpicker.Default, Colorpicker.Transparency)
	local NewDisplayFrame = CreatePreviewBox(0, Colorpicker.Default, 0)

	local SequenceTable = {}

	for Color = 0, 1, 0.1 do
		table.insert(SequenceTable, ColorSequenceKeypoint.new(Color, Color3.fromHSV(Color, 1, 1)))
	end

	local HueSliderGradient = New("UIGradient", {
		Color = ColorSequence.new(SequenceTable),
		Rotation = 90,
	})

	local HueDrag = New("Frame", {
		Size = UDim2.new(0, 14, 0, 14),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0, 0),
		Parent = HueDragHolder,
		--Image = "rbxassetid://18747052224",
		--ScaleType = "Crop",
		BackgroundColor3 = Colorpicker.Default,
	}, {
		New("UIStroke", {
			Thickness = 2,
			Transparency = 0.1,
			ThemeTag = {
				Color = "Text",
			},
		}),
		New("UICorner", {
			CornerRadius = UDim.new(1, 0),
		}),
	})

	local HueSlider = New("Frame", {
		Size = UDim2.fromOffset(6, 182 + 10),
		Position = UDim2.fromOffset(160 + 10 + 10, 40 + Colorpicker.TextPadding),
		Parent = ColorpickerFrame.UIElements.Main,
	}, {
		New("UICorner", {
			CornerRadius = UDim.new(1, 0),
		}),
		HueSliderGradient,
		HueDragHolder,
	})

	local function CreateNewInput(Title, Value)
		local InputFrame = CreateInput(Title, nil, Colorpicker.UIElements.Inputs, nil, nil, nil, nil, nil, true)

		New("TextLabel", {
			BackgroundTransparency = 1,
			TextTransparency = 0.4,
			TextSize = 17,
			FontFace = Font.new(Creator.Font, Enum.FontWeight.Regular),
			AutomaticSize = "XY",
			ThemeTag = {
				TextColor3 = "Placeholder",
			},
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -12, 0.5, 0),
			Parent = InputFrame.Frame,
			Text = Title,
		})

		New("UIScale", {
			Parent = InputFrame,
			Scale = 0.85,
		})

		InputFrame.Frame.Frame.TextBox.Text = Value
		InputFrame.Size = UDim2.new(0, 30 * 5, 0, 42)

		return InputFrame
	end

	local function ToRGB(color)
		return {
			R = math.floor(color.R * 255),
			G = math.floor(color.G * 255),
			B = math.floor(color.B * 255),
		}
	end

	local HexInput = CreateNewInput("Hex", "#" .. Colorpicker.Default:ToHex())

	local RedInput = CreateNewInput("Red", ToRGB(Colorpicker.Default)["R"])
	local GreenInput = CreateNewInput("Green", ToRGB(Colorpicker.Default)["G"])
	local BlueInput = CreateNewInput("Blue", ToRGB(Colorpicker.Default)["B"])
	local AlphaInput
	if IsTransparency then
		AlphaInput = CreateNewInput("Alpha", ((1 - Colorpicker.Transparency) * 100) .. "%")
	end

	local RainbowRow = New("TextButton", {
		Name = "Rainbow",
		Text = "",
		BackgroundTransparency = 1,
		Size = UDim2.new(0, 120, 0, 30),
		Position = UDim2.fromOffset(IsTransparency and 230 or 214, 40 + Colorpicker.TextPadding + (IsTransparency and 5 or 4) * 40),
		Parent = ColorpickerFrame.UIElements.Main,
	}, {
		New("TextLabel", {
			Name = "Label",
			Text = "Rainbow",
			FontFace = Font.new(Creator.Font, Enum.FontWeight.Medium),
			TextSize = 16,
			TextXAlignment = "Left",
			BackgroundTransparency = 1,
			Size = UDim2.new(1, -48, 1, 0),
			ThemeTag = { TextColor3 = "Text" },
		}),
	})
	local RainbowControl, RainbowToggle = CreateToggle(Config.Rainbow, nil, 23, RainbowRow, nil, false, { Window = Window })
	RainbowControl.AnchorPoint = Vector2.new(1, 0.5)
	RainbowControl.Position = UDim2.new(1, 0, 0.5, 0)
	RainbowToggle:Set(Config.Rainbow, false, true)
	function Colorpicker:UpdateRainbow(enabled)
		RainbowToggle:Set(enabled, false, true)
	end
	local function ToggleRainbow()
		Config:SetRainbow(not Config.Rainbow)
		RainbowToggle:Set(Config.Rainbow, false)
	end
	Creator.AddSignal(RainbowRow.MouseButton1Click, ToggleRainbow)
	Creator.AddSignal(RainbowControl.ToggleFrame.Hitbox.MouseButton1Click, ToggleRainbow)

	local RainbowSpeedMin, RainbowSpeedMax, RainbowSpeedStep = 0.1, 5, 0.1

	local function ClampRainbowSpeed(value)
		value = tonumber(value) or 1
		value = math.clamp(value, RainbowSpeedMin, RainbowSpeedMax)
		return math.floor(value / RainbowSpeedStep + 0.5) * RainbowSpeedStep
	end

	local function FormatRainbowSpeed(value)
		return string.format("%.1f", value)
	end

	local RainbowSpeedRowY = 40 + Colorpicker.TextPadding + (IsTransparency and 5 or 4) * 40 + 34

	local SpeedRow = New("Frame", {
		Name = "RainbowSpeed",
		Size = UDim2.fromOffset(120, 26),
		Position = UDim2.fromOffset(IsTransparency and 230 or 214, RainbowSpeedRowY),
		BackgroundTransparency = 1,
		Parent = ColorpickerFrame.UIElements.Main,
	})

	New("TextLabel", {
		Name = "Label",
		Text = "Speed",
		FontFace = Font.new(Creator.Font, Enum.FontWeight.Medium),
		TextSize = 14,
		TextXAlignment = "Left",
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(40, 26),
		Position = UDim2.fromOffset(0, 0),
		ThemeTag = { TextColor3 = "Text" },
		Parent = SpeedRow,
	})

	local SpeedHit = New("Frame", {
		Name = "Hit",
		Size = UDim2.fromOffset(50, 26),
		Position = UDim2.fromOffset(44, 0),
		BackgroundTransparency = 1,
		Active = true,
		Parent = SpeedRow,
	})

	local SpeedFill
	Creator.NewRoundFrame(99, "Squircle", {
		ImageTransparency = 0.9,
		ThemeTag = { ImageColor3 = "Text" },
		Size = UDim2.new(1, -13, 0, 4),
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 6.5, 0.5, 0),
		Parent = SpeedHit,
	}, {
		Creator.NewRoundFrame(99, "Squircle", {
			Name = "Frame",
			Size = UDim2.new(0, 0, 1, 0),
			ImageTransparency = 0.1,
			ThemeTag = { ImageColor3 = "Slider" },
		}, {
			Creator.NewRoundFrame(99, "Squircle", {
				Name = "Thumb",
				Size = UDim2.fromOffset(13, 13),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(1, 0, 0.5, 0),
				ThemeTag = { ImageColor3 = "SliderThumb" },
			}),
		}),
	})
	SpeedFill = SpeedHit:GetChildren()[1]:GetChildren()[1]

	local SpeedValue = New("TextBox", {
		Name = "Value",
		Size = UDim2.fromOffset(24, 26),
		Position = UDim2.fromOffset(96, 0),
		Text = FormatRainbowSpeed(ClampRainbowSpeed(Config.RainbowSpeed or 1)),
		TextSize = 14,
		FontFace = Font.new(Creator.Font, Enum.FontWeight.Medium),
		TextXAlignment = "Right",
		TextTransparency = 0.4,
		BackgroundTransparency = 1,
		ClearTextOnFocus = false,
		ThemeTag = { TextColor3 = "Text" },
		Parent = SpeedRow,
	})

	local function SetRainbowSpeedUI(value)
		value = ClampRainbowSpeed(value)
		local delta = (value - RainbowSpeedMin) / (RainbowSpeedMax - RainbowSpeedMin)
		Tween(SpeedFill, 0.05, { Size = UDim2.new(delta, 0, 1, 0) }):Play()
		SpeedValue.Text = FormatRainbowSpeed(value)
		return value
	end

	SetRainbowSpeedUI(Config.RainbowSpeed or 1)
	Config.RainbowSpeed = ClampRainbowSpeed(Config.RainbowSpeed or 1)
	Colorpicker.RainbowSpeed = Config.RainbowSpeed

	function Colorpicker:UpdateRainbowSpeed(speed)
		Config.RainbowSpeed = ClampRainbowSpeed(speed)
		Colorpicker.RainbowSpeed = Config.RainbowSpeed
		SetRainbowSpeedUI(Colorpicker.RainbowSpeed)
	end

	local SpeedInputId = CodyUI.GenerateGUID()
	local speedMoveConnection, speedReleaseConnection

	local function StopRainbowSpeedDrag()
		if speedMoveConnection then
			speedMoveConnection:Disconnect()
			speedMoveConnection = nil
		end
		if speedReleaseConnection then
			speedReleaseConnection:Disconnect()
			speedReleaseConnection = nil
		end
		if CodyUI.CurrentInput == SpeedInputId then
			CodyUI.CurrentInput = nil
		end
	end

	table.insert(
		Connections,
		Creator.AddSignal(SpeedHit.InputBegan, function(input)
			if
				input.UserInputType ~= Enum.UserInputType.MouseButton1
				and input.UserInputType ~= Enum.UserInputType.Touch
			then
				return
			end
			if CodyUI.CurrentInput and CodyUI.CurrentInput ~= SpeedInputId then
				return
			end
			CodyUI.CurrentInput = SpeedInputId

			local isTouch = input.UserInputType == Enum.UserInputType.Touch
			local function GetPointerX()
				return isTouch and input.Position.X or UserInputService:GetMouseLocation().X
			end
			local function UpdateFromPointer()
				local delta = math.clamp(
					(GetPointerX() - SpeedHit.AbsolutePosition.X) / SpeedHit.AbsoluteSize.X,
					0,
					1
				)
				local value = ClampRainbowSpeed(RainbowSpeedMin + delta * (RainbowSpeedMax - RainbowSpeedMin))
				if value ~= Config.RainbowSpeed then
					Config.RainbowSpeed = value
					Colorpicker.RainbowSpeed = value
					Tween(SpeedFill, 0.05, { Size = UDim2.new(delta, 0, 1, 0) }):Play()
					SpeedValue.Text = FormatRainbowSpeed(value)
				end
			end

			StopRainbowSpeedDrag()
			CodyUI.CurrentInput = SpeedInputId
			UpdateFromPointer()

			speedMoveConnection = RunService.RenderStepped:Connect(UpdateFromPointer)
			speedReleaseConnection = UserInputService.InputEnded:Connect(function(endInput)
				if
					endInput.UserInputType == Enum.UserInputType.MouseButton1
					or endInput.UserInputType == Enum.UserInputType.Touch
				then
					StopRainbowSpeedDrag()
				end
			end)
		end)
	)

	table.insert(
		Connections,
		Creator.AddSignal(SpeedValue.FocusLost, function(enterPressed)
			if enterPressed then
				local value = tonumber(SpeedValue.Text)
				if value then
					Config.RainbowSpeed = ClampRainbowSpeed(value)
					Colorpicker.RainbowSpeed = Config.RainbowSpeed
				end
			end
			SetRainbowSpeedUI(Config.RainbowSpeed)
		end)
	)

	local ButtonsY = math.max(296, RainbowSpeedRowY + 26 + 16)

	local ButtonsContent = New("Frame", {
		Size = UDim2.new(0, 0, 0, 40),
		AutomaticSize = "Y",
		Position = UDim2.new(0, 0, 0, ButtonsY),
		BackgroundTransparency = 1,
		Parent = ColorpickerFrame.UIElements.Main,
		LayoutOrder = 4,
	}, {
		New("UIListLayout", {
			Padding = UDim.new(0, 6),
			FillDirection = "Horizontal",
			HorizontalAlignment = "Right",
		}),
		-- New("UIPadding", {
		--         PaddingTop = UDim.new(0, Colorpicker.TextPadding/2),
		--         PaddingLeft = UDim.new(0, Colorpicker.TextPadding/2),
		--         PaddingRight = UDim.new(0, Colorpicker.TextPadding/2),
		--         PaddingBottom = UDim.new(0, Colorpicker.TextPadding/2),
		--     })
	})

	Creator.AddSignal(ColorpickerFrame.UIElements.Main:GetPropertyChangedSignal("AbsoluteSize"), function()
		Colorpicker.UIElements.Title.Size = UDim2.new(
			0,
			ColorpickerFrame.UIElements.Main.AbsoluteSize.X / Config.UIScale - (ColorpickerFrame.UIPadding * 2),
			0,
			0
		)
		ButtonsContent.Size = UDim2.new(
			0,
			ColorpickerFrame.UIElements.Main.AbsoluteSize.X / Config.UIScale - ColorpickerFrame.UIPadding * 2,
			0,
			40
		)
	end)

	local Buttons = {
		{
			Title = "Cancel",
			Variant = "Secondary",
			Callback = function()
				StopRainbowSpeedDrag()
				Config:SetRainbow(false)
				Config.RainbowSpeed = ClampRainbowSpeed(previousRainbowSpeed)
				Config:Update(previousColor, previousTransparency)
				Config:SetRainbow(previousRainbow)
				Config.IsShowed = false
				for _, Conn in next, Connections do
					Conn:Disconnect()
				end
				Connections = {}
				Config:RefreshRainbow()
			end,
		},
		{
			Title = "Apply",
			--Icon = "chevron-right",
			Variant = "Primary",
			Callback = function()
				StopRainbowSpeedDrag()
				Config.IsShowed = false
				for _, Conn in next, Connections do
					Conn:Disconnect()
				end
				Connections = {}

				OnApply(Colorpicker.ManualColor, Colorpicker.Transparency)
				Config:RefreshRainbow()
			end,
		},
	}

	for _, Button in next, Buttons do
		local ButtonFrame = CreateButton(
			Button.Title,
			Button.Icon,
			Button.Callback,
			Button.Variant,
			ButtonsContent,
			ColorpickerFrame,
			true
		)
		ButtonFrame.Size = UDim2.new(0.5, -3, 0, 40)
		ButtonFrame.AutomaticSize = "None"
	end

	local TransparencySlider, TransparencyDrag, TransparencyColor
	if IsTransparency then
		local TransparencyDragHolder = New("Frame", {
			Size = UDim2.new(1, 0, 1, 0),
			Position = UDim2.fromOffset(0, 0),
			BackgroundTransparency = 1,
		})

		TransparencyDrag = New("ImageLabel", {
			Size = UDim2.new(0, 14, 0, 14),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0, 0),
			ThemeTag = {
				BackgroundColor3 = "Text",
			},
			Parent = TransparencyDragHolder,
		}, {
			New("UIStroke", {
				Thickness = 2,
				Transparency = 0.1,
				ThemeTag = {
					Color = "Text",
				},
			}),
			New("UICorner", {
				CornerRadius = UDim.new(1, 0),
			}),
		})

		TransparencyColor = New("Frame", {
			Size = UDim2.fromScale(1, 1),
		}, {
			New("UIGradient", {
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(1, 1),
				}),
				Rotation = 270,
			}),
			New("UICorner", {
				CornerRadius = UDim.new(0, 6),
			}),
		})

		TransparencySlider = New("Frame", {
			Size = UDim2.fromOffset(6, 182 + 10),
			Position = UDim2.fromOffset(160 + 10 + 10 + 10 + 10 + 10, 40 + Colorpicker.TextPadding),
			Parent = ColorpickerFrame.UIElements.Main,
			BackgroundTransparency = 1,
		}, {
			New("UICorner", {
				CornerRadius = UDim.new(1, 0),
			}),
			New("ImageLabel", {
				Image = "rbxassetid://14204231522",
				ImageTransparency = 0.45,
				ScaleType = Enum.ScaleType.Tile,
				TileSize = UDim2.fromOffset(40, 40),
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 1),
			}, {
				New("UICorner", {
					CornerRadius = UDim.new(1, 0),
				}),
			}),
			TransparencyColor,
			TransparencyDragHolder,
		})
	end

	function Colorpicker:Round(Number, Factor)
		if Factor == 0 then
			return math.floor(Number)
		end
		Number = tostring(Number)
		return Number:find("%.") and tonumber(Number:sub(1, Number:find("%.") + Factor)) or Number
	end

	function Colorpicker:Update(color, transparency, fromRainbow)
		if color then
			Hue, Sat, Vib = Color3.toHSV(color)
			Colorpicker.Hue, Colorpicker.Sat, Colorpicker.Vib = Hue, Sat, Vib
		else
			Hue, Sat, Vib = Colorpicker.Hue, Colorpicker.Sat, Colorpicker.Vib
		end
		if not fromRainbow then
			Colorpicker.ManualColor = Color3.fromHSV(Hue, Sat, Vib)
		end

		Colorpicker.UIElements.SatVibMap.BackgroundColor3 = Color3.fromHSV(Hue, 1, 1)
		SatCursor.Position = UDim2.new(Sat, 0, 1 - Vib, 0)
		SatCursor.BackgroundColor3 = Color3.fromHSV(Hue, Sat, Vib)
		NewDisplayFrame.BackgroundColor3 = Color3.fromHSV(Hue, Sat, Vib)
		HueDrag.BackgroundColor3 = Color3.fromHSV(Hue, 1, 1)
		HueDrag.Position = UDim2.new(0.5, 0, Hue, 0)

		HexInput.Frame.Frame.TextBox.Text = "#" .. Color3.fromHSV(Hue, Sat, Vib):ToHex()
		RedInput.Frame.Frame.TextBox.Text = ToRGB(Color3.fromHSV(Hue, Sat, Vib))["R"]
		GreenInput.Frame.Frame.TextBox.Text = ToRGB(Color3.fromHSV(Hue, Sat, Vib))["G"]
		BlueInput.Frame.Frame.TextBox.Text = ToRGB(Color3.fromHSV(Hue, Sat, Vib))["B"]

		if transparency or IsTransparency then
			NewDisplayFrame.BackgroundTransparency = Colorpicker.Transparency or transparency
			TransparencyColor.BackgroundColor3 = Color3.fromHSV(Hue, Sat, Vib)
			TransparencyDrag.BackgroundColor3 = Color3.fromHSV(Hue, Sat, Vib)
			TransparencyDrag.BackgroundTransparency = Colorpicker.Transparency or transparency
			TransparencyDrag.Position = UDim2.new(0.5, 0, 1 - Colorpicker.Transparency or transparency, 0)
			AlphaInput.Frame.Frame.TextBox.Text = Colorpicker:Round(
				(1 - Colorpicker.Transparency or transparency) * 100,
				0
			) .. "%"
		end
	end

	Colorpicker:Update(Colorpicker.Default, Colorpicker.Transparency)

	local function GetRGB()
		local Value = Color3.fromHSV(Colorpicker.Hue, Colorpicker.Sat, Colorpicker.Vib)
		return { R = math.floor(Value.r * 255), G = math.floor(Value.g * 255), B = math.floor(Value.b * 255) }
	end

	-- oh no!

	local function clamp(val, min, max)
		return math.clamp(tonumber(val) or 0, min, max)
	end

	table.insert(
		Connections,
		Creator.AddSignal(HexInput.Frame.Frame.TextBox.FocusLost, function(Enter)
			if Enter then
				local hex = HexInput.Frame.Frame.TextBox.Text:gsub("#", "")
				local Success, Result = pcall(Color3.fromHex, hex)
				if Success and typeof(Result) == "Color3" then
					Colorpicker.Hue, Colorpicker.Sat, Colorpicker.Vib = Color3.toHSV(Result)
					Colorpicker:Update()
					Colorpicker.Default = Result
				end
			end
		end)
	)

	local function updateColorFromInput(inputBox, component)
		Creator.AddSignal(inputBox.Frame.Frame.TextBox.FocusLost, function(Enter)
			if Enter then
				local textBox = inputBox.Frame.Frame.TextBox
				local current = GetRGB()
				local clamped = clamp(textBox.Text, 0, 255)
				textBox.Text = tostring(clamped)

				current[component] = clamped
				local Result = Color3.fromRGB(current.R, current.G, current.B)
				Colorpicker.Hue, Colorpicker.Sat, Colorpicker.Vib = Color3.toHSV(Result)
				Colorpicker:Update()
			end
		end)
	end

	updateColorFromInput(RedInput, "R")
	updateColorFromInput(GreenInput, "G")
	updateColorFromInput(BlueInput, "B")

	if IsTransparency then
		Creator.AddSignal(AlphaInput.Frame.Frame.TextBox.FocusLost, function(Enter)
			if Enter then
				local textBox = AlphaInput.Frame.Frame.TextBox
				local clamped = clamp(textBox.Text, 0, 100)
				textBox.Text = tostring(clamped)

				Colorpicker.Transparency = 1 - clamped * 0.01
				Colorpicker:Update(nil, Colorpicker.Transparency)
			end
		end)
	end

	-- fu

	local function UpdateSatVib(SatVibMap, Colorpicker)
		local MinX = SatVibMap.AbsolutePosition.X
		local MaxX = MinX + SatVibMap.AbsoluteSize.X
		local MinY = SatVibMap.AbsolutePosition.Y
		local MaxY = MinY + SatVibMap.AbsoluteSize.Y

		local MouseX = math.clamp(Mouse.X, MinX, MaxX)
		local MouseY = math.clamp(Mouse.Y, MinY, MaxY)

		Colorpicker.Sat = (MouseX - MinX) / (MaxX - MinX)
		Colorpicker.Vib = 1 - ((MouseY - MinY) / (MaxY - MinY))

		Colorpicker:Update()
	end

	local function UpdateHue(HueSlider, Colorpicker)
		local MinY = HueSlider.AbsolutePosition.Y
		local MaxY = MinY + HueSlider.AbsoluteSize.Y

		local MouseY = math.clamp(Mouse.Y, MinY, MaxY)

		Colorpicker.Hue = (MouseY - MinY) / (MaxY - MinY)

		Colorpicker:Update()
	end

	local function UpdateTransparency(TransparencySlider, Colorpicker)
		local MinY = TransparencySlider.AbsolutePosition.Y
		local MaxY = MinY + TransparencySlider.AbsoluteSize.Y

		local MouseY = math.clamp(Mouse.Y, MinY, MaxY)

		Colorpicker.Transparency = 1 - ((MouseY - MinY) / (MaxY - MinY))

		Colorpicker:Update()
	end

	local CurInput = CodyUI.GenerateGUID()

	table.insert(
		Connections,
		UserInputService.InputChanged:Connect(function(input)
			if
				input.UserInputType ~= Enum.UserInputType.MouseMovement
				and input.UserInputType ~= Enum.UserInputType.Touch
			then
				return
			end

			if ActiveSlider == "SatVib" then
				UpdateSatVib(Colorpicker.UIElements.SatVibMap, Colorpicker)
			elseif ActiveSlider == "Hue" then
				UpdateHue(HueSlider, Colorpicker)
			elseif ActiveSlider == "Transparency" then
				UpdateTransparency(TransparencySlider, Colorpicker)
			end
		end)
	)

	table.insert(
		Connections,
		Colorpicker.UIElements.SatVibMap.InputBegan:Connect(function(input)
			if
				input.UserInputType ~= Enum.UserInputType.MouseButton1
				and input.UserInputType ~= Enum.UserInputType.Touch
			then
				return
			end

			if CodyUI.CurrentInput and CodyUI.CurrentInput ~= CurInput then
				return
			end
			CodyUI.CurrentInput = CurInput

			if ActiveSlider and ActiveSlider ~= "SatVib" then
				return
			end

			ActiveSlider = "SatVib"

			UpdateSatVib(Colorpicker.UIElements.SatVibMap, Colorpicker)
		end)
	)

	table.insert(
		Connections,
		HueSlider.InputBegan:Connect(function(input)
			if
				input.UserInputType ~= Enum.UserInputType.MouseButton1
				and input.UserInputType ~= Enum.UserInputType.Touch
			then
				return
			end

			if CodyUI.CurrentInput and CodyUI.CurrentInput ~= CurInput then
				return
			end
			CodyUI.CurrentInput = CurInput

			if ActiveSlider and ActiveSlider ~= "Hue" then
				return
			end

			ActiveSlider = "Hue"

			UpdateHue(HueSlider, Colorpicker)
		end)
	)

	if TransparencySlider then
		table.insert(
			Connections,
			TransparencySlider.InputBegan:Connect(function(input)
				if
					input.UserInputType ~= Enum.UserInputType.MouseButton1
					and input.UserInputType ~= Enum.UserInputType.Touch
				then
					return
				end

				if CodyUI.CurrentInput and CodyUI.CurrentInput ~= CurInput then
					return
				end
				CodyUI.CurrentInput = CurInput

				if ActiveSlider and ActiveSlider ~= "Transparency" then
					return
				end

				ActiveSlider = "Transparency"

				UpdateTransparency(TransparencySlider, Colorpicker)
			end)
		)
	end

	table.insert(
		Connections,
		UserInputService.InputEnded:Connect(function(input)
			ActiveSlider = nil

			if CodyUI.CurrentInput and CodyUI.CurrentInput ~= CurInput then
				return
			end
			CodyUI.CurrentInput = nil
		end)
	)

	return Colorpicker
end

function Element:New(Config)
	local Colorpicker = {
		__type = "Colorpicker",
		Title = Config.Title or "Colorpicker",
		Desc = Config.Desc or nil,
		Locked = Config.Locked or false,
		LockedTitle = Config.LockedTitle,
		Default = Config.Default or Color3.new(1, 1, 1),
		BaseColor = Config.Default or Color3.new(1, 1, 1),
		Callback = Config.Callback or function() end,
		--Window = Config.Window,
		UIScale = Config.UIScale,
		Transparency = Config.Transparency,
		UIElements = {},

		IsShowed = false,
		Rainbow = false,
		RainbowActive = Config.RainbowActive ~= false,
		RainbowSpeed = math.clamp(tonumber(Config.RainbowSpeed) or 1, 0.1, 5),
	}

	local CanCallback = true
	local rainbowConnection
	local lastRainbowUpdate = 0
	local activeDialog
	local rainbowColor
	local rainbowHue = 0
	local swatchConnection
	local swatch
	local function showColor(color)
		if swatch then
			if Config.ControlParent then
				swatch.BackgroundColor3 = color
			else
				swatch.ImageColor3 = color
			end
		end
	end

	local function stopRainbowLoop()
		if rainbowConnection then
			rainbowConnection:Disconnect()
			rainbowConnection = nil
		end
	end

	local function refreshRainbow()
		local wasRunning = rainbowConnection ~= nil
		stopRainbowLoop()
		local function IsRainbowRunning()
			return Colorpicker.Rainbow and (Colorpicker.RainbowActive or (activeDialog ~= nil and Colorpicker.IsShowed))
		end

		if IsRainbowRunning() then
			lastRainbowUpdate = 0
			rainbowConnection = Creator.AddSignal(RunService.Heartbeat, function(dt)
				local now = os.clock()
				rainbowHue = (rainbowHue + dt * 0.15 * (Colorpicker.RainbowSpeed or 1)) % 1
				rainbowColor = Color3.fromHSV(rainbowHue, 1, 1)
				showColor(rainbowColor)
				if now - lastRainbowUpdate >= 1 / 30 then
					lastRainbowUpdate = now
					if activeDialog and Colorpicker.IsShowed then
						activeDialog:Update(rainbowColor, Colorpicker.Transparency, true)
					end
					Creator.SafeCallback(Colorpicker.Callback, rainbowColor, Colorpicker.Transparency)
				end
			end)
		else
			showColor(Colorpicker.BaseColor)
			if wasRunning then
				Creator.SafeCallback(Colorpicker.Callback, Colorpicker.BaseColor, Colorpicker.Transparency)
			end
		end
	end

	function Colorpicker:RefreshRainbow()
		refreshRainbow()
	end

	function Colorpicker:SetRainbowActive(active)
		active = active ~= false
		if Colorpicker.RainbowActive ~= active then
			Colorpicker.RainbowActive = active
			refreshRainbow()
		end
	end

	function Colorpicker:SetRainbowSpeed(speed)
		speed = math.clamp(tonumber(speed) or 1, 0.1, 5)
		Colorpicker.RainbowSpeed = speed
		if activeDialog and Colorpicker.IsShowed and activeDialog.UpdateRainbowSpeed then
			activeDialog:UpdateRainbowSpeed(speed)
		end
	end

	function Colorpicker:SetRainbow(enabled)
		enabled = enabled == true
		if Colorpicker.Rainbow == enabled then
			return
		end
		Colorpicker.Rainbow = enabled
		if activeDialog and Colorpicker.IsShowed then
			activeDialog:UpdateRainbow(enabled)
		end
		refreshRainbow()
	end

	if not Config.ControlParent then
		Colorpicker.ColorpickerFrame = require("../components/window/Element")({
			Title = Colorpicker.Title,
			Desc = Colorpicker.Desc,
			Parent = Config.Parent,
			TextOffset = 40,
			Hover = false,
			Tab = Config.Tab,
			Index = Config.Index,
			Window = Config.Window,
			ElementTable = Colorpicker,
			ParentConfig = Config,
			Tags = Config.Tags,
		})
	end

	Colorpicker.UIElements.Colorpicker = Config.ControlParent and New("TextButton", {
		BackgroundColor3 = Colorpicker.BaseColor,
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		Active = true,
		Parent = Config.ControlParent,
		Size = UDim2.fromScale(1, 1),
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		ZIndex = 2,
	}, {
		New("UICorner", { CornerRadius = UDim.new(0, 8) }),
	}) or Creator.NewRoundFrame(Element.UICorner, "Squircle", {
		ImageTransparency = 0,
		Active = true,
		ImageColor3 = Colorpicker.BaseColor,
		Parent = Config.ControlParent or Colorpicker.ColorpickerFrame.UIElements.Main,
		Size = UDim2.new(0, 26, 0, 26),
		AnchorPoint = Vector2.new(1, Config.ControlParent and 0.5 or 0),
		Position = UDim2.new(1, 0, Config.ControlParent and 0.5 or 0, 0),
		ZIndex = 2,
	}, {
		Creator.NewRoundFrame(Element.UICorner, "SquircleGlass", {
			Size = UDim2.new(1, 0, 1, 0),
			ThemeTag = {
				ImageColor3 = "Outline",
			},
			ImageTransparency = 0.55,
		}),
	}, true)
	swatch = Colorpicker.UIElements.Colorpicker

	function Colorpicker:Lock()
		Colorpicker.Locked = true
		CanCallback = false
		if Colorpicker.ColorpickerFrame then
			return Colorpicker.ColorpickerFrame:Lock(Colorpicker.LockedTitle)
		end
	end
	function Colorpicker:Unlock()
		Colorpicker.Locked = false
		CanCallback = true
		if Colorpicker.ColorpickerFrame then
			return Colorpicker.ColorpickerFrame:Unlock()
		end
	end

	if Colorpicker.Locked then
		Colorpicker:Lock()
	end

	function Colorpicker:Update(Color, Transparency)
		if not Config.ControlParent then
			swatch.ImageTransparency = Transparency or 0
		end
		if not (Colorpicker.Rainbow and Colorpicker.RainbowActive) then
			showColor(Color)
		end
		Colorpicker.BaseColor = Color
		Colorpicker.Default = Color
		if Transparency ~= nil then
			Colorpicker.Transparency = Transparency
		end
	end

	function Colorpicker:Set(c, t)
		return Colorpicker:Update(c, t)
	end

	function Colorpicker:DestroyDialog()
		if activeDialog then
			activeDialog:Destroy()
			activeDialog = nil
		end
	end

	function Colorpicker:DestroyRainbow()
		stopRainbowLoop()
		Colorpicker.Rainbow = false
		if swatchConnection then
			swatchConnection:Disconnect()
			swatchConnection = nil
		end
		Colorpicker:DestroyDialog()
	end

	swatchConnection = Creator.AddSignal(swatch.MouseButton1Click, function()
		if CanCallback and not Colorpicker.IsShowed then
			Colorpicker.IsShowed = true

			activeDialog = Element:Colorpicker(Colorpicker, Config.Window, Config.CodyUI, function(color, transparency)
				Colorpicker:Update(color, transparency)
				if not (Colorpicker.Rainbow and Colorpicker.RainbowActive) then
					Creator.SafeCallback(Colorpicker.Callback, color, transparency)
				end
			end)
			activeDialog.ColorpickerFrame:Open()
			Colorpicker:RefreshRainbow()
		end
	end)

	if Colorpicker.ColorpickerFrame then
		local destroyFrame = Colorpicker.ColorpickerFrame.Destroy
		function Colorpicker.ColorpickerFrame:Destroy()
			Colorpicker:DestroyRainbow()
			destroyFrame(self)
		end
	end

	return Colorpicker.__type, Colorpicker
end

return Element
