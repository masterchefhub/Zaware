--[[
	Example menu for MacUI.
	Put this LocalScript in StarterPlayer > StarterPlayerScripts,
	and the MacUI ModuleScript in ReplicatedStorage.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MacUI = require(ReplicatedStorage:WaitForChild("MacUI"))

---------------------------------------------------------------------
local Window = MacUI:CreateWindow({
	Title = "My Game",
	Size = UDim2.fromOffset(580, 400),
	ToggleKey = Enum.KeyCode.RightShift,
	OnClose = function()
		print("Window closed")
	end,
})

-- Tab 1 -------------------------------------------------------------
local general = Window:AddTab("General")

general:AddSection("Buttons")

local testButton = general:AddButton({
	Text = "Test Button",
	Callback = function()
		Window:Notify({ Title = "Test", Text = "You clicked the test button!" })
	end,
})

-- This button changes what the Test Button does
general:AddButton({
	Text = "Change the Test Button's function",
	Callback = function()
		testButton:SetText("Test Button (new function)")
		testButton:SetCallback(function()
			print("The new function ran!")
			Window:Notify({ Title = "New function", Text = "The test button now runs different code." })
		end)
		Window:Notify({ Title = "Changed", Text = "Click the Test Button again to see the new function." })
	end,
})

general:AddSection("Controls")

general:AddToggle({
	Text = "Show notifications on toggle",
	Default = true,
	Callback = function(on)
		print("Toggle is now", on)
	end,
})

general:AddSlider({
	Text = "Field of View",
	Min = 50,
	Max = 120,
	Default = 70,
	Increment = 1,
	Callback = function(value)
		workspace.CurrentCamera.FieldOfView = value
	end,
})

general:AddSlider({
	Text = "Volume",
	Min = 0,
	Max = 1,
	Default = 0.5,
	Increment = 0.05,
	Callback = function(value)
		print("Volume:", value)
	end,
})

-- Tab 2 -------------------------------------------------------------
local settings = Window:AddTab("Settings")

settings:AddSection("Preferences")

settings:AddDropdown({
	Text = "Graphics",
	Options = { "Low", "Medium", "High", "Ultra" },
	Default = "Medium",
	Callback = function(choice)
		Window:Notify({ Title = "Graphics", Text = "Set to " .. choice })
	end,
})

settings:AddInput({
	Text = "Nickname",
	Placeholder = "Enter a name",
	Callback = function(text, enterPressed)
		if enterPressed and text ~= "" then
			Window:Notify({ Title = "Hello!", Text = "Nice to meet you, " .. text })
		end
	end,
})

settings:AddKeybind({
	Text = "Say hi",
	Default = Enum.KeyCode.H,
	Callback = function()
		Window:Notify({ Title = "Keybind", Text = "You pressed the Say hi key." })
	end,
})

-- Tab 3 -------------------------------------------------------------
local about = Window:AddTab("About")

about:AddSection("Info")
about:AddLabel("This menu is made with MacUI. Drag the title bar to move it, use the colored dots to close, minimize or go full screen, and press Right Shift to hide or show it.")
about:AddButton({
	Text = "Show a notification",
	Callback = function()
		Window:Notify({ Title = "MacUI", Text = "Notifications slide in from the bottom right.", Duration = 5 })
	end,
})
