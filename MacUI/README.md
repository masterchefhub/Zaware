# MacUI

A macOS-style UI library for Roblox games. It gives you draggable windows with close, minimize and full-screen buttons, sidebar tabs, and ready-made controls.

## Features

- Window with traffic-light buttons (close, minimize, full screen)
- Draggable title bar, plus a key to hide or show the window (Right Shift by default)
- Sidebar tabs
- Button, Toggle, Slider, Dropdown, Text Input, Keybind, Section and Label elements
- Notifications that slide in at the bottom right
- `SetCallback` on every control, so you can change what it does while the game runs
- One `Theme` table to restyle everything

## Installation

### Option 1: Copy and paste
1. In Roblox Studio, add a **ModuleScript** to **ReplicatedStorage** and name it `MacUI`.
2. Paste the contents of [`src/init.lua`](src/init.lua) into it.
3. Add a **LocalScript** to **StarterPlayer > StarterPlayerScripts** and paste [`examples/Example.client.lua`](examples/Example.client.lua) into it.
4. Press Play.

### Option 2: Rojo
This repo includes a `default.project.json`. Run `rojo serve` and connect from the Rojo plugin in Studio.

## Quick start

```lua
local MacUI = require(game.ReplicatedStorage:WaitForChild("MacUI"))

local Window = MacUI:CreateWindow({
	Title = "My Game",
	Size = UDim2.fromOffset(580, 400),
	ToggleKey = Enum.KeyCode.RightShift,
})

local Main = Window:AddTab("Main")

Main:AddSection("Stuff")

local button = Main:AddButton({
	Text = "Test Button",
	Callback = function()
		Window:Notify({ Title = "Hi", Text = "You clicked it!" })
	end,
})

-- change what the button does later:
button:SetCallback(function()
	print("New function!")
end)
```

## API

### `MacUI:CreateWindow(options)`
| Option | Type | Default |
|---|---|---|
| `Title` | string | `"Window"` |
| `Size` | UDim2 | `UDim2.fromOffset(580, 400)` |
| `ToggleKey` | Enum.KeyCode | `RightShift` |
| `OnClose` | function | none |

**Window methods:** `AddTab(name)`, `Notify({ Title, Text, Duration })`, `SetTitle(text)`, `Destroy()`

### Tab elements

| Method | Options | Returns object with |
|---|---|---|
| `AddSection(text)` | | `Set` |
| `AddLabel(text)` | | `Set` |
| `AddButton(opts)` | `Text`, `Callback` | `SetCallback`, `SetText`, `Fire` |
| `AddToggle(opts)` | `Text`, `Default`, `Callback(on)` | `Set`, `Get`, `SetCallback` |
| `AddSlider(opts)` | `Text`, `Min`, `Max`, `Default`, `Increment`, `Callback(value)` | `Set`, `Get`, `SetCallback` |
| `AddDropdown(opts)` | `Text`, `Options`, `Default`, `Callback(choice)` | `Set`, `Get`, `SetOptions`, `SetCallback` |
| `AddInput(opts)` | `Text`, `Placeholder`, `Default`, `Callback(text, enterPressed)` | `Set`, `Get`, `SetCallback` |
| `AddKeybind(opts)` | `Text`, `Default`, `Callback` | `Set`, `Get`, `SetCallback` |

`Tab:Select()` switches to that tab.

## Theming
Edit the `Theme` table at the top of `src/init.lua` to change colors and fonts.

## License
MIT
