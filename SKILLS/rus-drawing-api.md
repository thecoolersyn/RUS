---
name: rus-drawing-api
description: UI made with a Drawing library (Square, Text, Line, Circle, Triangle, Image, Quad, Polygon in executor/script hosts) where no GUI system exists. Covers probing the host API, retained object lists, hit testing, clipping, rounded shapes, text measurement, input capture, z-order, cleanup and performance. Use when the host exposes Drawing.new instead of Roblox Instances or LOVE.
---

# Drawing API

Availability, constructors and property names differ between hosts (executor Drawing libraries vary). Probe first; never assume an API.

## Probe before coding
```lua
if not Drawing then return end -- the host has no Drawing library; tell the user
local ok, square = pcall(Drawing.new, "Square")
if not ok then return end
-- Probe each class and property you plan to use; some hosts lack Image, Quad or Rotation.
local probe = pcall(function()
	square.Visible = true
	square.Transparency = 0.5
end)
local opacityIsTransparency = probe and square.Transparency == 0.5 -- inspect visually or via docs
```
- Read the host's documentation if available; otherwise check names with `pcall`. Common classes: `Square`, `Text`, `Line`, `Circle`, `Triangle`; some hosts add `Image`, `Quad`, `Polygon`.
- Check whether `Transparency` means 1 = visible in that host. Test with one object before building the whole theme.
- Check the property set for rounded corners (some Squares have `CornerRadius`), text measurement (`TextBounds`), `ZIndex`, `Visible`, `Remove()`. Note what is missing; plan around it.

## Architecture
- Retained list of objects (one list per layer: base, popup, tooltip). Build once, update properties in place; do not recreate objects every frame.
- Keep this order: background, container, rows, content, then overlays; within a layer creation order is paint order unless the host has z-index. Hovered or dragged elements can be moved to the end of their layer.
- Draw only when something changes (or every frame if the host has no event loop, but still avoid re-allocating).
- You own everything the GUI system would give you: hit testing, layout, clipping, z-order, focus, cursor, keyboard navigation (if asked).

## Hit testing and input
- Keep a hit list of {x, y, w, h, action, layer}. Test in reverse paint order, topmost layer first; stop at the first hit. Overlays (menus, tooltips) block the elements below.
- Ignore hits for hidden or scrolled-out elements. Disabled elements are still hit so they can swallow the click (no click-through to the background).
- Pointer capture: on press store the pointer id/type; send moves and the final release to that element even outside its bounds; one active drag. Release ends the drag and fires `released` once.
- Buttons fire on release inside. Sliders jump on press, follow pointer x, clamp and snap. Dropdowns close on outside press and Escape. Escape resolves the top layer first.
- Scrolling: wheel/touch drag scrolls the list; hide rows whose rect leaves the scroll viewport; clamp the scroll offset to max(0, contentHeight - viewportHeight).
- Keyboard (if the host supports it): maintain a focused element index, visible focus ring, Enter/Space activate, arrows move, Escape closes; ignore while typing.

## Shapes
- Rounded rectangle with only Square and Circle: one square for the top and bottom edges, one for the middle, four circles at the corners using the same opaque color. Overlap is invisible only when the color is opaque; with transparency the overlap shows. Choose one:
  - keep panels opaque;
  - accept square corners;
  - if the host has `Image`/`Quad`, use a white rounded-rect 9-slice image and tint it (opaque or transparent).
- Never stack translucent rounded shapes to fake a shape; the seams show.
- Shadows: 2-3 offset translucent rounded copies behind the panel, or one darker rectangle; nothing blurred unless the host draws images.
- Knobs: `Circle`. Dividers: `Line` or a 1 px `Square`. Check icons: two short rotated `Line`s or `Square`s; only if the host supports rotation.
- Icons: `Image` if the host has it; otherwise use `Text` glyphs support checked by the host. Never rely on Unicode symbols the host font lacks.

## Text
- Set font (name/size), text, color, position. Measure with the `Text` object's bounds (`TextBounds` or equivalent) after setting Text/font; cache measurements by text + font key.
- Most Drawing libraries do not wrap or clip text: wrap by words yourself using measured widths; hide the text if it leaves the scroll viewport; truncate with "..." if it exceeds its box.
- Alignment: compute x from measured width for right/center; do not rely on a property that may not exist.
- Do not create or re-measure text per frame; update only when the string changes.
- Long text: wrap to 2 lines and truncate the rest; never overflow the panel.

## Theme, scale and layout
- Use the tokens from `rus-design-visuals.md`; store them once in a table; convert `Color3` to the host's RGB (0-255 or 0-1) once at startup.
- Layout with a row cursor: y, then each row at y with its height, gap added; right column at x + width - controlWidth. No hand-placed coordinates per control.
- Viewport: obtain the screen size from the host (for example `workspace.CurrentCamera.ViewportSize` or the host's screen-size function); keep at least 16 px margin; center or clamp windows inside it; keep 48 px of a window's title bar visible.
- Scale: if the host allows scaled sizes, cap the design factor (0.75-1.5); otherwise design at one size and accept it; do not scatter magic numbers.

## Lifecycle and cleanup
- On script start: if an old UI from this script exists (global guard), destroy it first. Build the UI. On script end/unload (host event or flag): remove every object.
- Keep every object in one list and `Remove()` all of them in reverse on destroy; nil references; disconnect any input/event hooks. Do not leave orphaned squares behind.
- Wrap host calls in `pcall` where a missing property could throw, especially during probing and optional effects.
- Multiple executions must not stack duplicated UI: reuse or destroy the previous instance.

## Skeleton
```lua
local UI = { objects = {}, hits = {} }

local function add(class, props)
	local ok, object = pcall(Drawing.new, class)
	if not ok or not object then return nil end
	for key, value in pairs(props) do pcall(function() object[key] = value end) end
	UI.objects[#UI.objects + 1] = object
	return object
end

local function set(object, props)
	for key, value in pairs(props) do
		if object[key] ~= value then pcall(function() object[key] = value end) end
	end
end

function UI.destroy()
	for i = #UI.objects, 1, -1 do
		pcall(function() UI.objects[i]:Remove() end)
		UI.objects[i] = nil
	end
	UI.hits = {}
end
```

## Performance
- Update only when a value changes (`if object[key] ~= value then ... end`).
- No per-frame creation, no new tables in input handlers on hot paths (drag), no per-frame text measurement.
- Keep the object count low: hundreds of shapes are visible; thousands are slow on some hosts. A long list should build only visible rows (pooling = move/reuse the same squares and texts, hide the rest).
- One render/update loop at most; if the host has no loop, only touch objects from input events.
- Remove overlays (tooltip, open dropdown) objects when hidden or at least set `Visible = false`.

Finish with the Definition of Done in `rus-core.md`; add: every object was Removed, probing failures are listed, and transparency behavior of the host was verified with one test object.
