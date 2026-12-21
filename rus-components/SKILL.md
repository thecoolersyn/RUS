---
name: rus-components
description: Behavior specs for every control: button, toggle, checkbox, slider, range slider, dropdown, multi-select, textbox, keybind, color picker, tabs, window, notification, modal, tooltip, list, progress.
---

# Components
| Control | Must do |
|---|---|
| Button | hover, pressed, disabled; fire on release inside |
| Toggle / checkbox | whole row clickable; Set() updates visuals |
| Slider | click-to-jump, drag beyond bounds clamps, step, hit area 20 px+, live and released callbacks, value text |
| Range slider | two handles that cannot cross |
| Dropdown | close on pick, outside click and Escape; scroll long lists; stays on screen; search over 10 items |
| Multi-select | returns a copied table |
| Textbox | commit on enter/blur, validate numbers, restore invalid input |
| Keybind | listening state, Escape cancels, ignore while typing |
| Color picker | SV square + hue bar, hex input, preview |
| Tabs | keep each page's state and scroll |
| Window | drag by title bar, stays reachable on screen, minimize, close, hotkey |
| Notification | stack, timeout, dismiss |
| Modal | blocks input behind, Escape closes |
| Tooltip | delay 0.4 s, never under the cursor, none on touch |
| Long list | pool visible rows only |
Every stateful control exposes Get, Set(value, silent), OnChanged, Destroy.
`rus-core/scripts/RUSRoblox.lua` implements button, toggle, slider, dropdown, textbox, keybind and window drag. It is a base: build the rest to this table, and restyle to the reference.

Finish with the Definition of Done in `../rus-core/SKILL.md`.
