---
name: rus-other-lua
description: Universal Lua UI outside Roblox Studio Instances - LOVE2D, ImGui-style immediate mode, FiveM NUI, Neovim, terminal and custom Lua hosts. Defines the host adapter (render, input, time, safe area), LOVE2D 11 API mapping and code, immediate-mode rules, NUI boundaries, host probing and Lua version compatibility.
---

# Other Lua hosts (universal)

The look, components and state rules are the same on every host. Only the adapter changes: screen size and safe area, rect/text/clip drawing, pointer/wheel/key/text/focus input, and time.

## Host adapter contract
Write one adapter per host with these functions; the UI code calls only the adapter and the portable core from `rus-core.md`.

| Layer | Function | Contract |
|---|---|---|
| Screen | `screen()` | Returns width, height in host pixels. |
| Safe area | `safeArea()` | Returns x, y, w, h of the usable rectangle (fall back to the full screen). |
| Scale | `scale()` | Returns one scale factor (clamped 0.75-1.5) and origin; pointer coordinates are converted back to UI space with `(x - ox) / s, (y - oy) / s`. |
| Time | `now()`, `dt()` | Seconds; `dt` comes from the host's update loop. |
| Draw | `rect(x, y, w, h, radius, color, alpha)` | Filled rounded rect if supported; square otherwise. |
| Draw | `text(str, x, y, w, size, color, align, wrap)` | Draws and optionally wraps; alignment left/center/right. |
| Measure | `measure(str, size, w)` | Returns width, height; optional if the host lays text out itself. Cache results. |
| Clip | `clip(x, y, w, h)`, `unclip()` | Scissor/intersection; if unsupported, hide rows yourself. |
| Input | `onPointer(fn)`, `onWheel(fn)`, `onKey(fn)`, `onText(fn)`, `onFocus(fn)` | Registers callbacks; each returns a disconnect handle. Pointer callbacks get `(id, x, y, phase, pointerType)` in UI space. |
| Lifecycle | `stop()` | Disconnects every adapter hook and releases resources. |

Keep one `toUI(x, y)` conversion and pass UI-space coordinates to controls only. Never mix host pixels and design units.

## LOVE2D (11.x)
| Need | LOVE API |
|---|---|
| Set mode / DPI | `love.window.setMode(w, h, { resizable = true, highdpi = true, vsync = 1 })` (the highdpi flag needs LOVE 11.3+); multiply font pixel sizes by the DPI scale (for example `love.graphics.getDPIScale()`); handle `love.resize(w, h)` by relayouting. |
| Screen | `love.graphics.getDimensions()`; safe area: `love.window.getSafeArea()` if present. |
| Draw rect | `love.graphics.rectangle("fill", x, y, w, h, rx, ry)` (rx/ry round corners); outline with `"line"` and `love.graphics.setLineWidth(1)`. |
| Clip | `love.graphics.setScissor(x, y, w, h)`; `love.graphics.intersectScissor(x, y, w, h)`; clear with `love.graphics.setScissor()`. |
| Transform | `love.graphics.push()`; `love.graphics.translate(ox, oy)`; `love.graphics.scale(s)`; `love.graphics.pop()`. |
| Color | `love.graphics.setColor(r, g, b, a)` in 0-1; reset to white after custom drawing. |
| Text | `love.graphics.newFont(size)` (cache per size; reload when scale changes), `love.graphics.setFont`, `love.graphics.print(text, x, y)`, `love.graphics.printf(text, x, y, limit, align)` for wrapping; measure with `font:getWidth(str)` / `getHeight()`. |
| Images / canvas | `love.graphics.newImage("ui.png")`, `image:setFilter("linear", "linear")`, `love.graphics.newQuad` for 9-slice, `love.graphics.newCanvas` for static backgrounds; release on teardown. |
| Mouse | `love.mouse.getPosition()`; `love.mousepressed(x, y, button, istouch, presses)`; `love.mousereleased`; `love.mousemoved(x, y, dx, dy, istouch)`; `love.wheelmoved(dx, dy)`. |
| Touch | `love.touchpressed(id, x, y, dx, dy, pressure)`, `love.touchmoved`, `love.touchreleased(id, x, y, ...)`; use the touch id for capture; ignore mouse events with `istouch = true` when handling touch events to avoid double input. |
| Keyboard / text | `love.keypressed(key, scancode, isrepeat)`, `love.keyboard.isDown`, `love.textinput(t)`; call `love.keyboard.setTextInput(true)` while a text field is focused (current LOVE versions also accept x, y, w, h to position the IME); call `love.keyboard.setTextInput(false)` when it blurs. |
| Screenshot | `love.graphics.captureScreenshot("shot.png")` for reference comparison. |
| Clipboard | `love.system.setClipboardText(text)` to copy hex/values. |
| Quit | `love.event.quit()`. |

LOVE has no built-in reduced-motion flag: expose a setting in the UI (or read a config) and pass it to the motion helper. LOVE has no font family fallback: ship the TTF you use (or load a system font only when present) and cover the characters your UI shows.

```lua
local UI = { scale = 1, ox = 0, oy = 0, fonts = {} }
local DESIGN_W, DESIGN_H = 1280, 720

local function layout()
	local w, h = love.graphics.getDimensions()
	UI.scale = math.max(0.75, math.min(1.5, math.min(w / DESIGN_W, h / DESIGN_H)))
	UI.ox = (w - DESIGN_W * UI.scale) / 2
	UI.oy = (h - DESIGN_H * UI.scale) / 2
end

function love.load()
	love.graphics.setDefaultFilter("linear", "linear")
	love.window.setMode(1280, 720, { resizable = true, highdpi = true })
	layout()
end

function love.resize() layout() end

local function toUI(x, y)
	return (x - UI.ox) / UI.scale, (y - UI.oy) / UI.scale
end

function love.draw()
	love.graphics.push()
	love.graphics.translate(UI.ox, UI.oy)
	love.graphics.scale(UI.scale)
	-- draw the UI in 1280x720 design units; clip scroll areas with setScissor in UI units
	love.graphics.pop()
end

function love.mousepressed(x, y, button, istouch)
	if istouch then return end -- touchpressed handles touches
	local ux, uy = toUI(x, y)
	-- pointer down at (ux, uy), button 1
end

function love.touchpressed(id, x, y)
	local ux, uy = toUI(x, y)
	-- pointer down for this touch id
end

function love.wheelmoved(dx, dy)
	-- scroll the hovered list by -dy * row height
end
```

## Immediate-mode hosts (Dear ImGui and Lua bindings)
- A widget returns the new value each frame; state lives outside the draw call (your state table or the host's ID-keyed storage). Never keep state inside widget calls.
- Stable IDs: derive them from a stable path or label hash, never from object addresses or call order inside conditionals; missing IDs cause state to jump between widgets.
- Draw once per frame from state; no allocations in the draw path where avoidable (reuse strings, cache formatted values).
- Use the host's scale/DPI and font settings; set the window font once at the right size instead of scaling text.
- Text input: use the host's input widget's changed flag; commit on Enter/deactivation; never read keys manually while the host text field is active.
- Follow the host's theme tokens or apply the RUS tokens via the host style API; do not mix both.

## FiveM NUI (and other HTML-based hosts)
- Build the interface in HTML/CSS/JS; Lua sends messages with `SendNUIMessage({ type = "...", payload = ... })` and receives `RegisterNUICallback("name", function(data, cb) cb({ ok = true }) end)`.
- Call `SetNuiFocus(true, true)` only while a cursor is needed; release it (`SetNuiFocus(false, false)`) when closing; handle Escape in the page and send a close callback.
- Keep the NUI page local and small; sanitize every string that comes from Lua before inserting it into the DOM (no `innerHTML` with user text). No business-critical validation in the page; the Lua/game side validates.
- No polling loops; use events and debounced updates for values that change often.

## Other hosts (Neovim, terminal, custom mods)
- Neovim: use floating windows (`nvim_open_win`) for panels, extmarks for inline highlights/text, and `vim.api` keymaps scoped to the buffer; never block the UI thread.
- Terminal: plain text, width/height from the host, ANSI colors only when supported; redraw on resize; no per-frame flicker (buffer the frame and write once).
- Mods and embedded Lua: read the host's API docs first; probe missing functions with `pcall`; never call blocking functions in draw/update callbacks.

## Host detection
Probe in this order and stop at the first match: `game and Instance` (Roblox, see `rus-roblox.md` or `rus-drawing-api.md` for Drawing-only hosts), `love and love.graphics` (LOVE2D), `SendNUIMessage` (FiveM NUI), `vim` (Neovim), `Drawing and Drawing.new` (drawing library), otherwise ask for the host API. For an unknown host, write down the minimal adapter functions you need and ask for or read their docs; do not invent function names.

## Lua version compatibility
See the compatibility table in `rus-core.md`. In shared/universal modules avoid `goto`, `continue`, floor division, bitwise operators, `+=`, type annotations and if-expressions; use `local unpack = table.unpack or unpack`; treat strings as bytes unless the host provides UTF-8 helpers (do not cut a multi-byte character when truncating). Use the adapter for time and scheduling instead of Roblox `task` or blocking loops.

Finish with the Definition of Done in `rus-core.md`; add: the host's API was probed (list what was missing), pointer coordinates were converted through the adapter, and the adapter was stopped on destroy.
