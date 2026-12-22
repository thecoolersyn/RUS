---
name: rus-input-layout
description: Mouse, touch, keyboard and gamepad input, pointer capture, dragging, focus and focus rings, hotkeys, safe areas, scaling, DPI and responsive layout for Roblox (ScreenInsets, StyleQuery, UIScale, GuiService selection) and universal Lua hosts. Use when controls feel broken, unreachable, mis-scaled or unusable on phones, gamepads or wide screens.
---

# Input and layout

## Input model
- Unify pointer, wheel, key, text and focus events behind one input layer. Each pointer has an id and type (mouse/touch).
- Pointer capture: on press, remember the exact pointer that started the drag. Move and release route to that control even outside its bounds. Release ends capture, as do focus loss, window close, minimize and the Roblox menu opening.
- One active drag per window. A second finger must not steal a slider; a different control starts only after the first releases.
- Hit testing is topmost first. Modals and popups sink input behind them; disabled controls and invisible objects are not hit; scrolled-out content is not hit.
- Click vs drag: allow about 6 px of slop. Buttons fire on release inside the button and only if the press started there. Sliders jump immediately on press (click-to-jump) and then follow.
- No stuck hover: clear hover when the pointer leaves; on touch there is no hover state at all (show pressed briefly instead).
- Touch targets: at least 44 x 44 px; row height 44 with touch, 40 with mouse. Keep controls away from notches and from the screen's bottom corners where mobile movement/jump controls live.
- Wheel scrolls only the scroll container under the pointer; dragging a slider pauses scrolling of the list until release.

## Keyboard, gamepad and focus
- Exactly one focused control. Tab/Shift+Tab moves in visual order; arrows move inside groups (tabs, lists, radio-like rows); Enter/Space activates; Escape closes the top layer; Home/End jump to first/last in sliders and lists.
- Focus is visible: 2 px ring from the `focus` token with a 2 px offset. Focus must not depend on hover. Pointer presses may set focus to the pressed control.
- Roblox gamepad/keyboard selection: set `Selectable = true` on every interactive row, use `SelectionOrder` (or `NextSelectionUp/Down/Left/Right`) for a logical grid, drive `GuiService.SelectedObject`, and supply a `SelectionImageObject` or custom highlight on `SelectionGained`/`SelectionLost`. When a window or modal opens, focus its first control or the primary action; when it closes, return focus to the opener.
- Hotkeys: ignore while a TextBox has focus, while `GuiService.MenuIsOpen`, and when the input is marked processed. Prefer the Roblox Input Action System (`InputContext`, `InputAction`, `InputBinding`) for gameplay actions and one shared `UserInputService.InputBegan` handler per window for UI shortcuts. See `rus-roblox.md`.
- Hint text must match the device: use `InputActionLabel` or `InputAction.PreferredBinding` in Roblox; `UserInputService:GetStringForKeyCode()` / `GetImageForKeyCode()` for manual hints. Never hardcode "Press E" for every platform. Touch shows a button, not a key name.
- Text input: never hijack Tab/Enter away from focused textboxes, support IME and mobile keyboards, commit on Enter/blur, Escape reverts, and release focus when the textbox is destroyed or hidden.

## Layout and responsive rules
- Use layout containers or a row cursor: Roblox `UIListLayout`, `UIGridLayout`, `UITableLayout`, `UIPadding`, `UIFlexItem` and `AutomaticSize`; universal hosts a stack with measured rows. Hand-placed coordinates are only for overlays (tooltip, popup, window position).
- Row content pattern: label left with `TextTruncate = AtEnd`, value/control right; the value column keeps a fixed width so rows align.
- Windows and panels: min width 280-320 px, max width 480 px for settings; padding 12; gap 8; body scrolls, header/footer stay fixed; window stays reachable with at least 48 px of its title bar on screen; clamp again whenever the viewport resizes.
- Text never clips: truncate with ellipsis or wrap with `AutomaticSize`; never center long paragraphs; never put the only copy of a value in a tooltip.
- Scale once, not element by element. Design at a reference size (for example 1280 x 720), scale the whole UI surface, and convert pointer coordinates back to design space.

## Roblox specifics
- `ScreenGui.ScreenInsets` controls safe areas: `CoreUISafeInsets` (default) keeps interactive UI clear of the Roblox top bar and screen cutouts; `DeviceSafeInsets` for full-screen backdrops under the top bar; `TopbarSafeInsets` for UI that starts under the top bar; `None` only for edge-to-edge visuals you control. `IgnoreGuiInset` is legacy; prefer `ScreenInsets`.
- `ScreenGui.SafeAreaCompatibility = FullscreenExtension` only when you deliberately draw into the cutout areas; `ClipToDeviceSafeArea` clips content to the device safe area. Do not reach into notches with interactive controls.
- Query the insets with `GuiService:GetInsetArea(Enum.ScreenInsets.*)`, `GuiService.TopbarInset`, and the size class with `GuiService.ViewportDisplaySize` (`Small`, `Medium`, `Large`).
- Style queries (current styling system) let tokens adapt without device checks: `@ViewportDisplaySizeSmall` (up to ~600 px), `@ViewportDisplaySizeMedium` (~601-1200), `@ViewportDisplaySizeLarge` (~1201+), `@PreferredInputTouch`, `@PreferredInputKeyboardAndMouse`, `@PreferredInputGamepad`, `@ReducedMotionEnabledTrue/False`. Custom queries: a `StyleQuery` named `Wide` with `SetConditions({ MinSize = Vector2.new(400, 0) })` selected as `::StyleQuery #Wide`, then rules with `@Wide ...`.
- `UIScale` scales a container; clamp its scale (0.75-1.5) and pair with `UISizeConstraint`, `UITextSizeConstraint` and `UIAspectRatioConstraint` so text does not become unreadable on a TV or tiny on a phone. Do not mix scale factors between nested panels.
- Mobile: keep frequently used buttons near the bottom corners within thumb reach; do not place controls under the default jump button or thumbstick. Reserve the top bar area (Roblox menu, chat, leaderboard) and test with a notched-device emulation.
- Touch controls: `GuiService.TouchControlsEnabled = false` only if you replace the default movement/jump controls. `GuiObject.TouchPan`, `TouchPinch`, `TouchRotate`, `TouchSwipe` exist for gestures; use them only when the reference does.

```lua
local gui = Instance.new("ScreenGui")
gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
gui.SafeAreaCompatibility = Enum.SafeAreaCompatibility.None
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = player.PlayerGui

local scale = Instance.new("UIScale")
scale.Scale = math.clamp(math.min(workspace.CurrentCamera.ViewportSize.X / 1280,
	workspace.CurrentCamera.ViewportSize.Y / 720), 0.75, 1.5)
scale.Parent = root
```

## Universal hosts
- Compute one scale from the viewport and let the host handle DPI: `scale = clamp(min(w / 1280, h / 720), 0.75, 1.5)`; in LOVE2D apply `love.graphics.push(); translate(ox, oy); scale(s); ... pop()` in `love.draw` and convert pointer coordinates with `(x - ox) / s, (y - oy) / s`. Keep the safe rectangle from the host (`love.window.getSafeArea`) and clamp the design area inside it.
- LOVE2D: `love.graphics.getDPIScale()` for font pixel size (load fonts at `size * scale * dpi`, cache them, clear on resize), `love.resize(w, h)` to relayout, `love.wheelmoved`, `love.mousepressed/mousereleased/mousemoved`, and `love.touchpressed/touchmoved/touchreleased` for multi-touch ids. Ignore duplicate mouse events for touches when touch is active (`istouch` flag).
- Immediate-mode hosts (ImGui): one stable ID per widget, no layout with raw screen coordinates, scale from the display framebuffer, and handle keyboard focus with the host's widget activation flags.
- Unknown host: ask for or read the host API. Never invent function names; probe with `pcall`.

## Test matrix
360 x 640 portrait, 640 x 360 landscape, 768 x 1024 tablet, 1280 x 720 desktop, 1920 x 1080, a notched-phone emulation, and a 4K/TV size (Roblox device emulator); touch only, mouse + keyboard, gamepad only; 100% and 150% UI scale; very long labels and empty lists; popups opened at the right and bottom edges; a window dragged fully to each corner, then the viewport resized.

Finish with the Definition of Done in `rus-core.md`.
