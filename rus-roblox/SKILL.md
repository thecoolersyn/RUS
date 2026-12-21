---
name: rus-roblox
description: Roblox Instance UI: ScreenGui, UICorner, UIStroke, layouts, TweenService, LocalScript placement.
---

# Roblox
- LocalScript; parent ScreenGui to PlayerGui. ResetOnSpawn false for persistent menus.
- UICorner, UIStroke (ApplyStrokeMode Border for boxes on text objects), UIGradient, UIPadding, UIListLayout, UIScale, constraints.
- ClipsDescendants does not clip to rounded corners; use CanvasGroup when that matters.
- Activated for clicks; UserInputService for drags.
```lua
local RS = game:GetService("ReplicatedStorage")
local Core = require(RS:WaitForChild("RUSCore"))
local UI = require(RS:WaitForChild("RUSRoblox"))(Core)
local win = UI.Window(game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui"), "Settings")
win:Toggle("Music", true, function(on) print(on) end)
win:Slider("Volume", { min = 0, max = 100, default = 50, callback = print })
```

Finish with the Definition of Done in `../rus-core/SKILL.md`.
