---
name: rus-other-lua
description: UI outside Roblox: LOVE2D, immediate-mode GUIs, FiveM, game mods, Neovim, terminal or any custom Lua host.
---

# Other Lua hosts
Separate three layers: core logic (RUSCore), renderer (rect, text, clip), input (pointer, key, text).
- LOVE2D: love.draw renders; love.mousepressed/moved/released, keypressed, textinput for input; rectangle accepts rx, ry; setScissor clips.
- Immediate mode (ImGui style): widget returns the new value each frame; use stable IDs.
- HTML-based hosts (e.g. FiveM NUI): UI is HTML/CSS/JS, Lua passes messages.
- Unknown host: ask for or read its API docs. Do not invent functions.
- Check the Lua version: no `continue` or `+=` in standard Lua.

Finish with the Definition of Done in `../rus-core/SKILL.md`.
