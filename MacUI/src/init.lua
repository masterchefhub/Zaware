--[[
	MacUI - a macOS-style UI library for Roblox
	https://github.com/masterchefhub/Zaware/tree/main/MacUI

	Usage (from a LocalScript):
		local MacUI = require(game.ReplicatedStorage.MacUI)
		local Window = MacUI:CreateWindow({ Title = "My Game" })
		local Tab = Window:AddTab("Main")
		Tab:AddButton({ Text = "Hello", Callback = function() print("hi") end })

	MIT License - see LICENSE
]]
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

---------------------------------------------------------------------
-- THEME (change these colors to restyle everything)
---------------------------------------------------------------------
local Theme = {
	Window = Color3.fromRGB(30, 30, 32),
	Sidebar = Color3.fromRGB(38, 38, 41),
	TitleBar = Color3.fromRGB(44, 44, 47),
	Element = Color3.fromRGB(46, 46, 50),
	ElementHover = Color3.fromRGB(58, 58, 63),
	Stroke = Color3.fromRGB(68, 68, 74),
	Text = Color3.fromRGB(240, 240, 245),
	SubText = Color3.fromRGB(155, 155, 165),
	Accent = Color3.fromRGB(10, 132, 255),
	Red = Color3.fromRGB(255, 95, 87),
	Yellow = Color3.fromRGB(254, 188, 46),
	Green = Color3.fromRGB(40, 200, 64),
	Font = Enum.Font.Gotham,
	FontMedium = Enum.Font.GothamMedium,
	FontBold = Enum.Font.GothamBold,
}

---------------------------------------------------------------------
-- HELPERS
---------------------------------------------------------------------
local function create(className, props)
	local inst = Instance.new(className)
	local parent = props.Parent
	props.Parent = nil
	for key, value in pairs(props) do
		inst[key] = value
	end
	inst.Parent = parent
	return inst
end

local function addCorner(parent, radius)
	return create("UICorner", { CornerRadius = UDim.new(0, radius or 6), Parent = parent })
end

local function addStroke(parent, color)
	return create("UIStroke", {
		Color = color or Theme.Stroke,
		Thickness = 1,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Parent = parent,
	})
end

local function addPadding(parent, top, right, bottom, left)
	return create("UIPadding", {
		PaddingTop = UDim.new(0, top),
		PaddingRight = UDim.new(0, right),
		PaddingBottom = UDim.new(0, bottom),
		PaddingLeft = UDim.new(0, left),
		Parent = parent,
	})
end

local function tween(inst, props, duration)
	local t = TweenService:Create(
		inst,
		TweenInfo.new(duration or 0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
		props
	)
	t:Play()
	return t
end

local function isClick(input)
	return input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch
end

local function isMove(input)
	return input.UserInputType == Enum.UserInputType.MouseMovement
		or input.UserInputType == Enum.UserInputType.Touch
end

-- Makes an element's background light up when the mouse is over it
local function addHover(target, button)
	button.MouseEnter:Connect(function()
		tween(target, { BackgroundColor3 = Theme.ElementHover }, 0.15)
	end)
	button.MouseLeave:Connect(function()
		tween(target, { BackgroundColor3 = Theme.Element }, 0.15)
	end)
end

-- Left-side title text used by most elements
local function elementTitle(parent, text, height)
	return create("TextLabel", {
		Text = text,
		Font = Theme.Font,
		TextSize = 13,
		TextColor3 = Theme.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(12, 0),
		Size = UDim2.new(1, -130, 0, height or 38),
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = parent,
	})
end

-- A transparent button covering an area, used to catch clicks
local function clickArea(parent, size, position)
	return create("TextButton", {
		Text = "",
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		Size = size or UDim2.fromScale(1, 1),
		Position = position or UDim2.new(),
		ZIndex = 2,
		Parent = parent,
	})
end

---------------------------------------------------------------------
-- LIBRARY
---------------------------------------------------------------------
local MacUI = {}

function MacUI:CreateWindow(options)
	options = options or {}
	local title = options.Title or "Window"
	local windowSize = options.Size or UDim2.fromOffset(580, 400)
	local toggleKey = options.ToggleKey or Enum.KeyCode.RightShift

	local Window = {}
	local connections = {}

	local function track(conn)
		table.insert(connections, conn)
		return conn
	end

	local screenGui = create("ScreenGui", {
		Name = "MacUI_" .. title,
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Parent = playerGui,
	})

	-- Main window --------------------------------------------------
	local main = create("Frame", {
		Name = "Window",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = windowSize,
		BackgroundColor3 = Theme.Window,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Parent = screenGui,
	})
	addCorner(main, 10)
	addStroke(main)

	-- Title bar ----------------------------------------------------
	local titleBar = create("Frame", {
		Name = "TitleBar",
		Size = UDim2.new(1, 0, 0, 36),
		BackgroundColor3 = Theme.TitleBar,
		BorderSizePixel = 0,
		Parent = main,
	})
	addCorner(titleBar, 10)
	-- square off the bottom corners of the title bar
	create("Frame", {
		Size = UDim2.new(1, 0, 0, 10),
		Position = UDim2.new(0, 0, 1, -10),
		BackgroundColor3 = Theme.TitleBar,
		BorderSizePixel = 0,
		Parent = titleBar,
	})
	-- divider line
	create("Frame", {
		Size = UDim2.new(1, 0, 0, 1),
		Position = UDim2.new(0, 0, 1, 0),
		BackgroundColor3 = Theme.Stroke,
		BorderSizePixel = 0,
		Parent = titleBar,
	})
	local titleLabel = create("TextLabel", {
		Text = title,
		Font = Theme.FontMedium,
		TextSize = 13,
		TextColor3 = Theme.Text,
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Parent = titleBar,
	})

	-- Traffic lights (close / minimize / full screen) ---------------
	local lights = create("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(14, 0),
		Size = UDim2.fromOffset(64, 36),
		ZIndex = 3,
		Parent = titleBar,
	})
	create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 8),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = lights,
	})

	local icons = {}
	local function trafficLight(color, symbol, order)
		local btn = create("TextButton", {
			Text = "",
			AutoButtonColor = false,
			Size = UDim2.fromOffset(12, 12),
			BackgroundColor3 = color,
			BorderSizePixel = 0,
			LayoutOrder = order,
			ZIndex = 3,
			Parent = lights,
		})
		addCorner(btn, 6)
		local icon = create("TextLabel", {
			Text = symbol,
			Font = Theme.FontBold,
			TextSize = 10,
			TextColor3 = Color3.fromRGB(60, 20, 10),
			TextTransparency = 1,
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			ZIndex = 4,
			Parent = btn,
		})
		table.insert(icons, icon)
		return btn
	end

	local closeBtn = trafficLight(Theme.Red, "x", 1)
	local minBtn = trafficLight(Theme.Yellow, "-", 2)
	local fullBtn = trafficLight(Theme.Green, "+", 3)

	-- Like macOS: symbols appear when you hover over the dots
	lights.MouseEnter:Connect(function()
		for _, icon in ipairs(icons) do
			icon.TextTransparency = 0.2
		end
	end)
	lights.MouseLeave:Connect(function()
		for _, icon in ipairs(icons) do
			icon.TextTransparency = 1
		end
	end)

	-- Body: sidebar + content --------------------------------------
	local body = create("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(0, 37),
		Size = UDim2.new(1, 0, 1, -37),
		Parent = main,
	})

	local sidebar = create("Frame", {
		Size = UDim2.new(0, 160, 1, 0),
		BackgroundColor3 = Theme.Sidebar,
		BorderSizePixel = 0,
		Parent = body,
	})
	addCorner(sidebar, 10)
	-- square off every corner except bottom-left
	create("Frame", {
		Size = UDim2.new(1, 0, 0, 10),
		BackgroundColor3 = Theme.Sidebar,
		BorderSizePixel = 0,
		Parent = sidebar,
	})
	create("Frame", {
		Size = UDim2.new(0, 10, 1, 0),
		Position = UDim2.new(1, -10, 0, 0),
		BackgroundColor3 = Theme.Sidebar,
		BorderSizePixel = 0,
		Parent = sidebar,
	})
	create("Frame", {
		Size = UDim2.new(0, 1, 1, 0),
		Position = UDim2.new(1, 0, 0, 0),
		BackgroundColor3 = Theme.Stroke,
		BorderSizePixel = 0,
		Parent = sidebar,
	})

	local tabList = create("ScrollingFrame", {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 0,
		ZIndex = 2,
		Parent = sidebar,
	})
	addPadding(tabList, 10, 8, 10, 8)
	create("UIListLayout", {
		Padding = UDim.new(0, 4),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = tabList,
	})

	local content = create("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(161, 0),
		Size = UDim2.new(1, -161, 1, 0),
		Parent = body,
	})

	-- Notifications (bottom-right of the screen) --------------------
	local notifyHolder = create("Frame", {
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -16, 1, -16),
		Size = UDim2.new(0, 290, 1, -32),
		Parent = screenGui,
	})
	create("UIListLayout", {
		Padding = UDim.new(0, 8),
		VerticalAlignment = Enum.VerticalAlignment.Bottom,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = notifyHolder,
	})

	function Window:Notify(opts)
		opts = opts or {}
		local wrapper = create("Frame", {
			BackgroundTransparency = 1,
			ClipsDescendants = true,
			Size = UDim2.new(1, 0, 0, 70),
			Parent = notifyHolder,
		})
		local card = create("Frame", {
			Position = UDim2.new(1, 20, 0, 1),
			Size = UDim2.new(1, -2, 1, -2),
			BackgroundColor3 = Theme.TitleBar,
			BorderSizePixel = 0,
			Parent = wrapper,
		})
		addCorner(card, 10)
		addStroke(card)
		addPadding(card, 10, 12, 10, 12)
		create("TextLabel", {
			Text = opts.Title or "Notification",
			Font = Theme.FontBold,
			TextSize = 13,
			TextColor3 = Theme.Text,
			TextXAlignment = Enum.TextXAlignment.Left,
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 16),
			Parent = card,
		})
		create("TextLabel", {
			Text = opts.Text or "",
			Font = Theme.Font,
			TextSize = 12,
			TextColor3 = Theme.SubText,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			TextWrapped = true,
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(0, 20),
			Size = UDim2.new(1, 0, 1, -20),
			Parent = card,
		})

		tween(card, { Position = UDim2.fromOffset(1, 1) }, 0.35)
		task.delay(opts.Duration or 4, function()
			if not wrapper.Parent then
				return
			end
			tween(card, { Position = UDim2.new(1, 20, 0, 1) }, 0.3).Completed:Wait()
			wrapper:Destroy()
		end)
	end

	-- Dragging the window by its title bar --------------------------
	local dragging, dragStart, startPos = false, nil, nil
	local fullscreen, minimized = false, false
	local savedPos = main.Position

	titleBar.InputBegan:Connect(function(input)
		if isClick(input) and not fullscreen then
			dragging = true
			dragStart = input.Position
			startPos = main.Position
		end
	end)
	track(UserInputService.InputChanged:Connect(function(input)
		if dragging and isMove(input) then
			local delta = input.Position - dragStart
			main.Position = UDim2.new(
				startPos.X.Scale,
				startPos.X.Offset + delta.X,
				startPos.Y.Scale,
				startPos.Y.Offset + delta.Y
			)
		end
	end))
	track(UserInputService.InputEnded:Connect(function(input)
		if isClick(input) then
			dragging = false
		end
	end))

	-- Window buttons -----------------------------------------------
	local function fullSize()
		if fullscreen then
			return UDim2.new(1, -24, 1, -24)
		end
		return windowSize
	end

	minBtn.MouseButton1Click:Connect(function()
		minimized = not minimized
		local target = fullSize()
		if minimized then
			target = UDim2.new(target.X.Scale, target.X.Offset, 0, 36)
		end
		tween(main, { Size = target }, 0.3)
	end)

	fullBtn.MouseButton1Click:Connect(function()
		minimized = false
		fullscreen = not fullscreen
		if fullscreen then
			savedPos = main.Position
			tween(main, { Size = fullSize(), Position = UDim2.fromScale(0.5, 0.5) }, 0.3)
		else
			tween(main, { Size = fullSize(), Position = savedPos }, 0.3)
		end
	end)

	function Window:Destroy()
		for _, conn in ipairs(connections) do
			conn:Disconnect()
		end
		screenGui:Destroy()
	end

	closeBtn.MouseButton1Click:Connect(function()
		local t = tween(main, { Size = UDim2.fromOffset(0, 0) }, 0.25)
		t.Completed:Wait()
		if options.OnClose then
			task.spawn(options.OnClose)
		end
		Window:Destroy()
	end)

	-- Hide / show with a key
	track(UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if not gameProcessed and input.KeyCode == toggleKey then
			main.Visible = not main.Visible
		end
	end))

	function Window:SetTitle(text)
		titleLabel.Text = text
	end

	-----------------------------------------------------------------
	-- TABS
	-----------------------------------------------------------------
	local tabButtons = {}
	local tabCount = 0
	local activeTab = nil

	function Window:AddTab(name)
		tabCount += 1

		local tabButton = create("TextButton", {
			Text = name,
			Font = Theme.FontMedium,
			TextSize = 13,
			TextColor3 = Theme.SubText,
			TextXAlignment = Enum.TextXAlignment.Left,
			AutoButtonColor = false,
			BackgroundColor3 = Theme.Accent,
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 28),
			LayoutOrder = tabCount,
			ZIndex = 2,
			Parent = tabList,
		})
		addCorner(tabButton, 6)
		addPadding(tabButton, 0, 8, 0, 10)

		local page = create("ScrollingFrame", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.fromScale(1, 1),
			CanvasSize = UDim2.new(),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			ScrollBarThickness = 3,
			ScrollBarImageColor3 = Theme.Stroke,
			Visible = false,
			Parent = content,
		})
		addPadding(page, 12, 14, 12, 12)
		create("UIListLayout", {
			Padding = UDim.new(0, 8),
			SortOrder = Enum.SortOrder.LayoutOrder,
			Parent = page,
		})

		local Tab = {}
		local order = 0

		local function selectTab()
			if activeTab then
				activeTab.page.Visible = false
				tween(activeTab.button, { BackgroundTransparency = 1, TextColor3 = Theme.SubText }, 0.15)
			end
			activeTab = { page = page, button = tabButton }
			page.Visible = true
			tween(tabButton, { BackgroundTransparency = 0, TextColor3 = Color3.new(1, 1, 1) }, 0.15)
		end
		tabButton.MouseButton1Click:Connect(selectTab)
		table.insert(tabButtons, tabButton)
		if not activeTab then
			selectTab()
		end

		function Tab:Select()
			selectTab()
		end

		-- every element is a rounded "card" in the page
		local function card(height)
			order += 1
			local frame = create("Frame", {
				Size = UDim2.new(1, 0, 0, height or 38),
				BackgroundColor3 = Theme.Element,
				BorderSizePixel = 0,
				LayoutOrder = order,
				Parent = page,
			})
			addCorner(frame, 8)
			addStroke(frame)
			return frame
		end

		---------------------------------------------------------------
		-- SECTION (a small grey heading)
		---------------------------------------------------------------
		function Tab:AddSection(text)
			order += 1
			local label = create("TextLabel", {
				Text = string.upper(text),
				Font = Theme.FontBold,
				TextSize = 11,
				TextColor3 = Theme.SubText,
				TextXAlignment = Enum.TextXAlignment.Left,
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 0, 20),
				LayoutOrder = order,
				Parent = page,
			})
			addPadding(label, 6, 0, 0, 4)
			return {
				Set = function(_, newText)
					label.Text = string.upper(newText)
				end,
			}
		end

		---------------------------------------------------------------
		-- LABEL / PARAGRAPH
		---------------------------------------------------------------
		function Tab:AddLabel(text)
			local frame = card(0)
			frame.AutomaticSize = Enum.AutomaticSize.Y
			local label = create("TextLabel", {
				Text = text,
				Font = Theme.Font,
				TextSize = 13,
				TextColor3 = Theme.SubText,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextWrapped = true,
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 0, 0),
				Parent = frame,
			})
			addPadding(label, 10, 12, 10, 12)
			return {
				Set = function(_, newText)
					label.Text = newText
				end,
			}
		end

		---------------------------------------------------------------
		-- BUTTON
		---------------------------------------------------------------
		function Tab:AddButton(opts)
			local callback = opts.Callback or function() end
			local frame = card(38)
			local label = elementTitle(frame, opts.Text or "Button")
			label.Size = UDim2.new(1, -40, 0, 38)
			create("TextLabel", {
				Text = ">",
				Font = Theme.FontBold,
				TextSize = 13,
				TextColor3 = Theme.SubText,
				BackgroundTransparency = 1,
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -12, 0.5, 0),
				Size = UDim2.fromOffset(16, 16),
				Parent = frame,
			})
			local hit = clickArea(frame)
			addHover(frame, hit)

			hit.MouseButton1Click:Connect(function()
				frame.BackgroundColor3 = Theme.Accent
				tween(frame, { BackgroundColor3 = Theme.ElementHover }, 0.35)
				task.spawn(callback)
			end)

			local Button = {}
			-- swap the function the button runs
			function Button:SetCallback(fn)
				callback = fn
			end
			function Button:SetText(text)
				label.Text = text
			end
			function Button:Fire()
				task.spawn(callback)
			end
			return Button
		end

		---------------------------------------------------------------
		-- TOGGLE (macOS switch)
		---------------------------------------------------------------
		function Tab:AddToggle(opts)
			local state = opts.Default == true
			local callback = opts.Callback or function() end
			local frame = card(38)
			elementTitle(frame, opts.Text or "Toggle")

			local trackFrame = create("Frame", {
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -12, 0.5, 0),
				Size = UDim2.fromOffset(40, 22),
				BackgroundColor3 = Theme.Stroke,
				BorderSizePixel = 0,
				Parent = frame,
			})
			addCorner(trackFrame, 11)
			local knob = create("Frame", {
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 2, 0.5, 0),
				Size = UDim2.fromOffset(18, 18),
				BackgroundColor3 = Color3.new(1, 1, 1),
				BorderSizePixel = 0,
				Parent = trackFrame,
			})
			addCorner(knob, 9)

			local function render(duration)
				tween(trackFrame, { BackgroundColor3 = state and Theme.Accent or Theme.Stroke }, duration)
				tween(knob, {
					Position = state and UDim2.new(1, -20, 0.5, 0) or UDim2.new(0, 2, 0.5, 0),
				}, duration)
			end
			render(0)

			local hit = clickArea(frame)
			addHover(frame, hit)

			local Toggle = {}
			function Toggle:Set(value)
				state = value == true
				render(0.2)
				task.spawn(callback, state)
			end
			function Toggle:Get()
				return state
			end
			function Toggle:SetCallback(fn)
				callback = fn
			end

			hit.MouseButton1Click:Connect(function()
				Toggle:Set(not state)
			end)
			return Toggle
		end

		---------------------------------------------------------------
		-- SLIDER
		---------------------------------------------------------------
		function Tab:AddSlider(opts)
			local min = opts.Min or 0
			local max = opts.Max or 100
			local increment = opts.Increment or 1
			local callback = opts.Callback or function() end
			local decimals = 0
			local decimalPart = tostring(increment):match("%.(%d+)")
			if decimalPart then
				decimals = #decimalPart
			end

			local frame = card(54)
			elementTitle(frame, opts.Text or "Slider", 30)
			local valueLabel = create("TextLabel", {
				Font = Theme.FontMedium,
				TextSize = 13,
				TextColor3 = Theme.SubText,
				TextXAlignment = Enum.TextXAlignment.Right,
				BackgroundTransparency = 1,
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, -12, 0, 0),
				Size = UDim2.new(0, 100, 0, 30),
				Parent = frame,
			})

			local bar = create("Frame", {
				Position = UDim2.new(0, 12, 0, 36),
				Size = UDim2.new(1, -24, 0, 6),
				BackgroundColor3 = Theme.Stroke,
				BorderSizePixel = 0,
				Parent = frame,
			})
			addCorner(bar, 3)
			local fill = create("Frame", {
				Size = UDim2.fromScale(0, 1),
				BackgroundColor3 = Theme.Accent,
				BorderSizePixel = 0,
				Parent = bar,
			})
			addCorner(fill, 3)
			local knob = create("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0, 0.5),
				Size = UDim2.fromOffset(14, 14),
				BackgroundColor3 = Color3.new(1, 1, 1),
				BorderSizePixel = 0,
				Parent = bar,
			})
			addCorner(knob, 7)
			local hit = clickArea(bar, UDim2.new(1, 0, 0, 22), UDim2.new(0, 0, 0.5, -11))

			local value = nil
			local Slider = {}

			function Slider:Set(newValue, silent)
				newValue = math.clamp(newValue, min, max)
				newValue = math.floor((newValue - min) / increment + 0.5) * increment + min
				newValue = math.clamp(newValue, min, max)
				local factor = 10 ^ decimals
				newValue = math.floor(newValue * factor + 0.5) / factor

				local changed = newValue ~= value
				value = newValue
				local percent = (max == min) and 0 or (value - min) / (max - min)
				fill.Size = UDim2.fromScale(percent, 1)
				knob.Position = UDim2.fromScale(percent, 0.5)
				valueLabel.Text = string.format("%." .. decimals .. "f", value)
				if changed and not silent then
					task.spawn(callback, value)
				end
			end
			function Slider:Get()
				return value
			end
			function Slider:SetCallback(fn)
				callback = fn
			end

			Slider:Set(opts.Default or min, true)

			local sliding = false
			local function updateFromX(x)
				local percent = math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
				Slider:Set(min + (max - min) * percent)
			end
			hit.InputBegan:Connect(function(input)
				if isClick(input) then
					sliding = true
					tween(knob, { Size = UDim2.fromOffset(18, 18) }, 0.1)
					updateFromX(input.Position.X)
				end
			end)
			track(UserInputService.InputChanged:Connect(function(input)
				if sliding and isMove(input) then
					updateFromX(input.Position.X)
				end
			end))
			track(UserInputService.InputEnded:Connect(function(input)
				if sliding and isClick(input) then
					sliding = false
					tween(knob, { Size = UDim2.fromOffset(14, 14) }, 0.1)
				end
			end))

			return Slider
		end

		---------------------------------------------------------------
		-- DROPDOWN
		---------------------------------------------------------------
		function Tab:AddDropdown(opts)
			local choices = opts.Options or {}
			local selected = opts.Default
			local callback = opts.Callback or function() end
			local open = false

			local frame = card(38)
			frame.ClipsDescendants = true
			elementTitle(frame, opts.Text or "Dropdown")
			local valueLabel = create("TextLabel", {
				Font = Theme.FontMedium,
				TextSize = 13,
				TextColor3 = Theme.SubText,
				TextXAlignment = Enum.TextXAlignment.Right,
				BackgroundTransparency = 1,
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, -12, 0, 0),
				Size = UDim2.new(0, 120, 0, 38),
				TextTruncate = Enum.TextTruncate.AtEnd,
				Parent = frame,
			})
			local header = clickArea(frame, UDim2.new(1, 0, 0, 38))
			addHover(frame, header)

			local list = create("Frame", {
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(8, 40),
				Size = UDim2.new(1, -16, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				Parent = frame,
			})
			create("UIListLayout", {
				Padding = UDim.new(0, 4),
				SortOrder = Enum.SortOrder.LayoutOrder,
				Parent = list,
			})

			local Dropdown = {}

			local function updateHeader()
				local arrow = open and "  ^" or "  v"
				valueLabel.Text = (selected ~= nil and tostring(selected) or "Select") .. arrow
			end

			local function setOpen(state)
				open = state
				local height = open and (46 + #choices * 30) or 38
				tween(frame, { Size = UDim2.new(1, 0, 0, height) }, 0.25)
				updateHeader()
			end

			local function rebuild()
				for _, child in ipairs(list:GetChildren()) do
					if child:IsA("TextButton") then
						child:Destroy()
					end
				end
				for i, choice in ipairs(choices) do
					local isSelected = choice == selected
					local item = create("TextButton", {
						Text = tostring(choice),
						Font = Theme.Font,
						TextSize = 13,
						TextColor3 = isSelected and Color3.new(1, 1, 1) or Theme.Text,
						TextXAlignment = Enum.TextXAlignment.Left,
						AutoButtonColor = false,
						BackgroundColor3 = isSelected and Theme.Accent or Theme.Window,
						BorderSizePixel = 0,
						Size = UDim2.new(1, 0, 0, 26),
						LayoutOrder = i,
						Parent = list,
					})
					addCorner(item, 6)
					addPadding(item, 0, 8, 0, 10)
					item.MouseButton1Click:Connect(function()
						Dropdown:Set(choice)
						setOpen(false)
					end)
				end
			end

			function Dropdown:Set(choice, silent)
				selected = choice
				rebuild()
				updateHeader()
				if not silent then
					task.spawn(callback, choice)
				end
			end
			function Dropdown:Get()
				return selected
			end
			function Dropdown:SetOptions(newChoices)
				choices = newChoices
				rebuild()
				if open then
					setOpen(true)
				end
			end
			function Dropdown:SetCallback(fn)
				callback = fn
			end

			header.MouseButton1Click:Connect(function()
				setOpen(not open)
			end)

			rebuild()
			updateHeader()
			return Dropdown
		end

		---------------------------------------------------------------
		-- TEXT INPUT
		---------------------------------------------------------------
		function Tab:AddInput(opts)
			local callback = opts.Callback or function() end
			local frame = card(38)
			elementTitle(frame, opts.Text or "Input")

			local box = create("TextBox", {
				Text = opts.Default or "",
				PlaceholderText = opts.Placeholder or "Type here...",
				PlaceholderColor3 = Theme.SubText,
				Font = Theme.Font,
				TextSize = 13,
				TextColor3 = Theme.Text,
				TextXAlignment = Enum.TextXAlignment.Left,
				ClearTextOnFocus = false,
				TextTruncate = Enum.TextTruncate.AtEnd,
				BackgroundColor3 = Theme.Window,
				BorderSizePixel = 0,
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -8, 0.5, 0),
				Size = UDim2.new(0.45, 0, 0, 26),
				Parent = frame,
			})
			addCorner(box, 6)
			addPadding(box, 0, 8, 0, 8)
			local boxStroke = addStroke(box)

			box.Focused:Connect(function()
				tween(boxStroke, { Color = Theme.Accent }, 0.15)
			end)
			box.FocusLost:Connect(function(enterPressed)
				tween(boxStroke, { Color = Theme.Stroke }, 0.15)
				task.spawn(callback, box.Text, enterPressed)
			end)

			return {
				Set = function(_, text)
					box.Text = text
				end,
				Get = function()
					return box.Text
				end,
				SetCallback = function(_, fn)
					callback = fn
				end,
			}
		end

		---------------------------------------------------------------
		-- KEYBIND
		---------------------------------------------------------------
		function Tab:AddKeybind(opts)
			local key = opts.Default
			local callback = opts.Callback or function() end
			local listening = false

			local frame = card(38)
			elementTitle(frame, opts.Text or "Keybind")
			local keyButton = create("TextButton", {
				Font = Theme.FontMedium,
				TextSize = 12,
				TextColor3 = Theme.Text,
				AutoButtonColor = false,
				BackgroundColor3 = Theme.Window,
				BorderSizePixel = 0,
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -8, 0.5, 0),
				Size = UDim2.fromOffset(90, 26),
				Parent = frame,
			})
			addCorner(keyButton, 6)
			local keyStroke = addStroke(keyButton)

			local function render()
				if listening then
					keyButton.Text = "Press a key..."
					keyStroke.Color = Theme.Accent
				else
					keyButton.Text = key and key.Name or "None"
					keyStroke.Color = Theme.Stroke
				end
			end
			render()

			keyButton.MouseButton1Click:Connect(function()
				listening = true
				render()
			end)

			track(UserInputService.InputBegan:Connect(function(input, gameProcessed)
				if listening then
					if input.UserInputType == Enum.UserInputType.Keyboard then
						-- Backspace clears the keybind
						if input.KeyCode == Enum.KeyCode.Backspace then
							key = nil
						else
							key = input.KeyCode
						end
						listening = false
						render()
					end
					return
				end
				if not gameProcessed and key and input.KeyCode == key then
					task.spawn(callback)
				end
			end))

			return {
				Set = function(_, newKey)
					key = newKey
					render()
				end,
				Get = function()
					return key
				end,
				SetCallback = function(_, fn)
					callback = fn
				end,
			}
		end

		return Tab
	end

	return Window
end


return MacUI
