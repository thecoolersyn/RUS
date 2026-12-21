# RUS: Roblox UI Skills

Teaches an AI to build Lua UI. Your instruction comes first, your reference second, defaults last.

## Use
Give your AI the RUS folder and say: "Read `rus-core/SKILL.md` first. Instruction: ... Reference: (attach screenshot)."

## Scripts (in rus-core/scripts)
- `RUSCore.lua`: portable logic (values, steps, callbacks)
- `RUSRoblox.lua`: window, button, toggle, slider, dropdown, textbox, keybind

For Roblox, create ModuleScripts `RUSCore` and `RUSRoblox` in ReplicatedStorage. See `rus-roblox/SKILL.md` for an example.

Color picker, tabs and other controls are specified in `rus-components` for the AI to build; they are not in the library.

## Skills
- rus-callbacks-state
- rus-components
- rus-core
- rus-design-visuals
- rus-drawing-api
- rus-input-layout
- rus-motion
- rus-other-lua
- rus-performance
- rus-reference
- rus-roblox

## Status
The scripts compile and the core logic has basic tests. The Roblox library has not been run in Studio, and the Drawing and LOVE guidance has not been run in those hosts.
