---
name: rus-components
description: Behavior specs for every UI control - button, toggle, checkbox, slider, range slider, dropdown, multi-select, textbox, keybind, color picker, tabs, window, notification, modal, tooltip, long list, progress - plus the common control contract and build recipes for Roblox Instances and universal graphics hosts. Use when building or reviewing any interactive control.
---

# Components

Build only the controls the user asked for or the reference shows. Every control below must behave as specified wherever it is built; restyle to the reference.

## Common contract
Every stateful control exposes:

| Method | Contract |
|---|---|
| `Get()` | Current value. Never read the visual back. |
| `Set(value, silent)` | Returns whether the value changed. Fires only on real change. `silent = true` updates visuals and skips user callbacks (for loading and syncing). |
| `OnChanged(fn)` | User callback on real, non-silent change. Returns an unsubscribe function. Errors are caught and reported, never break the UI or other listeners. |
| `SetEnabled(bool)` | Disabled controls look disabled, cannot be clicked or focused and never fire. |
| `Destroy()` | Idempotent. Disconnects every connection, cancels tweens/timers, removes the row and its children. |

Renderer subscriptions use `OnUpdate` (runs for silent Set too). Callbacks are spawned so a slow callback cannot freeze rendering (`task.spawn` in Roblox).

Shared layout rules: rows are 40 px with mouse and 44 px with touch; horizontal padding 12; label on the left (truncated with an ellipsis), value or control on the right; the whole row is the hit target for label-plus-switch controls; hover, press, focus and disabled states exist for every control; gaps follow the 8 px spacing token.

## Controls
| Control | Must do | Input and edge cases |
|---|---|---|
| Button | Hover, pressed, disabled, optional busy. Fires on release inside the button only, once per press. Optional primary/danger style. Label truncates. | Keyboard Enter/Space and gamepad A when focused. Disabled ignores clicks. Busy ignores repeats. Callback may error without freezing the button. |
| Toggle | Whole row clickable. State shown by knob position AND color. `Set` updates visuals. No drag. | Space/Enter toggles when focused. Disabled blocks. Default is boolean. |
| Checkbox | Same as toggle with a 20 px box and a visible check mark. Use for multi-select lists; toggle for settings. | Whole row toggles. Check mark (not fill color alone) shows on. |
| Slider | Click anywhere on the track jumps. Drag captures the pointer, continues outside the row and clamps to min/max. Snap to `step`. Live callback while dragging; `released` once on let go. Formatted value text. 18 px visible knob; hit area at least 44 px high on touch. | Left/Right step, Home/End min/max when selected. Disabled blocks. Scrolling pauses during a drag and resumes on release (also on close). |
| Range slider | Two handles that can never cross; optional `minGap`. Clicking picks the nearest handle. Fill spans between the handles. Live callback gets `(lo, hi)`; `released` on let go. State holds `{ lo, hi }`. | Clamp both ends and enforce the gap on every move. Test crossing attempts in both directions. |
| Dropdown | Closed: label, current value, chevron. Open: panel below the row (inline or overlay) that is never clipped; selected item gets a check or bar plus accent text. Closes on pick, outside press, Escape, window close, minimize, or disable. Long lists scroll with max height about 224 px. Search box appears above 10 items. | Up/Down move the highlight, Enter picks, Escape closes. Clicking the head toggles. Disabled blocks. Clicking inside the panel must not close it. |
| Multi-select | Checkbox list that stays open while items toggle. Header summary ("None", "A", "A +2"). Callback receives a copied table; mutating it never changes state. Values are returned in option order without duplicates. | Closes on outside press, Escape, window close/minimize, disable. Empty default is allowed. |
| Textbox | Commit on Enter and on blur. Escape reverts to the last value. Placeholder. Optional `numeric`, `min`, `max`, `maxLength`. Invalid input restores the last valid value. Focus ring. | Do not fire on every keystroke unless asked. Not editable when disabled. Does not steal window hotkeys while focused. |
| Keybind | Click enters listening ("Press a key" in accent text); next key binds; Escape cancels; clicking elsewhere cancels. Never fires the bound action while listening or binding. Display the platform-aware key name, not a hardcoded letter. | Ignore keys while a Textbox has focus, while the Roblox menu is open, and when input is already processed. Optional conflict handling: swap or warn. Disabled cannot listen or fire. |
| Color picker | Saturation-value square plus hue bar, hex input that validates, and a preview swatch. Dragging updates live; release commits. No color-only feedback. | Use an image or gradient for the SV square, not hundreds of frames. Escape reverts hex editing. Keyboard arrows adjust when focused. |
| Tabs | One active tab. Active state uses an indicator (underline or pill) plus weight, not color alone. Each page keeps its own state and scroll position when switching. Overflow tabs scroll horizontally. | Left/Right move tabs, Home/End first/last, focus ring visible. Content never jumps when switching; keep page heights independent. |
| Window | Drag by the title bar only. At least 48 px of the title bar stays on screen and it clamps when the viewport resizes. Minimize collapses to the title bar. Close hides/removes. Optional hotkey toggles, ignoring typing and the Roblox menu. Clicking raises it above other windows. Title fixed; body scrolls. | Close and minimize buttons 32-44 px hit area. Escape closes the top layer first (listening keybind, focused textbox, open popup, then modal/close only if asked). Window has min width about 280-320 px and max about 480 px. |
| Notification | Stack of at most 3-4 toasts (newest visible). Auto-dismiss after about 4 s; optional persistent toasts. Dismiss button. Kind color plus text or icon. No keyboard focus stolen. | Dismiss cancels the timer. Destroy cancels all timers. Do not use for confirmations or errors the user must act on. |
| Modal | Full-screen scrim blocks input to everything behind it. Centered panel with title and actions. Escape closes. Clicking the scrim closes only when non-destructive. Focus moves into the modal and returns to the opener on close. One modal at a time. | Body scrolls when tall; max width about 480 px. Never nest modals. Disabled primary action shows why (message or tooltip). |
| Tooltip | Appears after 0.4 s hover, offset about 8 px from the cursor, flips at screen edges, never under the cursor. Hides on press, Escape, blur and scroll. None on touch. | Only for unlabeled icons or truncated text. Never put essential information only in a tooltip. |
| Long list | Pool only visible rows plus a small overscan. Fixed row height when virtualizing. Scrollbar visible. Empty state text. Row hover/selected states. | One shared input handler, not one per row. Keyboard navigation when focused. Recompute canvas height on add/remove/filter. |
| Progress | Fill width from value 0..1, value clamped. Label and percentage text. No bouncing or overshoot. Indeterminate only when asked. | `Set` above 1 or below 0 clamps the visual. No callback required. |

## Composition
- Settings screen order: title -> optional one-line description -> sections (small uppercase muted header) -> rows -> destructive action last, visually separate, never next to the primary action.
- One primary action per view. Secondary actions use the surface style. Destructive actions use the danger style and ask for confirmation only when the action loses data.
- Empty states: one short sentence; add an action only if the user asked for one.
- Keep footer actions visible if a window has one; do not put them inside the scrolling body.

## Roblox build recipes
| Component | Instances |
|---|---|
| Button | `TextButton` + `UICorner` + `UIStroke` + `UIPadding`; `AutoButtonColor = false`; `Activated`; hover/press with `MouseEnter`/`MouseLeave` and `InputBegan`/`InputEnded`; `Interactable = false` when disabled. |
| Toggle | `TextButton` row + pill `Frame` (`UICorner` radius = height/2) + knob `Frame`; move knob by offset and change fill color; `Activated` toggles. |
| Checkbox | `TextButton` row + 20 px `Frame` box + check made of two rotated bars (or a check `ImageLabel`); `UICorner` + `UIStroke` on the box. |
| Slider | `Frame` row + full-row `TextButton` hit + track `Frame` + fill `Frame` + 18 px knob `Frame`; `UserInputService.InputChanged/InputEnded` for captured drag, or `UIDragDetector` (`TranslateLine`, `CustomScale`) for the drag with click-to-jump added in code. |
| Dropdown / Multi-select | Wrapper `Frame` (`AutomaticSize = Y`) + `TextButton` head + `ScrollingFrame` panel (`Visible` toggled, max 224 px) + `TextButton` items. If any ancestor clips, parent the open panel to a top-layer `Frame` with a higher `DisplayOrder` or a higher sibling order instead. |
| Tabs | Fixed tab bar (`UIListLayout` horizontal, or `HorizontalFlex = Fill` on the list) + one `ScrollingFrame` per page with `Visible` toggled; keep `CanvasPosition` per page. `UIPageLayout` only if the design shows sliding pages. |
| Modal | Full-screen scrim `TextButton` (`AutoButtonColor = false`, active) + centered panel; raise its `ScreenGui.DisplayOrder` or place it later among siblings. |
| Tooltip | Top-layer `Frame` with a `TextLabel`; position clamped to the viewport; `MouseEnter`/`MouseLeave` timers with cancellation. |
| Notification | ScreenGui-level stack `Frame` (anchor top-right, `UIListLayout`, `AutomaticSize = Y`) + toast `Frame` with `UIShadow`; one dismiss button per toast. |
| Long list | `ScrollingFrame` with manual `CanvasSize`, fixed row height, pooled row frames updated in place, one shared input connection. |

## Universal host recipes (drawing / immediate mode)
| Component | Primitives |
|---|---|
| Button | Rounded rect + measured text; track pointer down on the rect and fire on up inside it. |
| Toggle / Checkbox | Pill or box + knob/check drawn at an interpolated position; hit test the whole row. |
| Slider / Range slider | Track rect + fill rect + circle knob(s); capture the pointer id; clamp and snap from pointer x; keyboard events when focused. |
| Dropdown | Head rect + panel rect clipped to the viewport (manual scissor); rows are rects + text; scroll offset clamped to content minus visible height. |
| Textbox | Rect + text + caret blink from time; host key/text events; filter or validate on commit; caret moves on Left/Right/Home/End when the host supports it. |
| Tooltip | Small rounded rect + text placed near the pointer and flipped at edges; no tooltip while pointer is down. |

Finish with the Definition of Done in `rus-core.md`.
