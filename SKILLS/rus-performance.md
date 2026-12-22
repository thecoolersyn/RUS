---
name: rus-performance
description: Keep Lua UI fast and leak-free - event-driven updates, no per-frame garbage, pooled long lists, cached text measurement, limited CanvasGroup/UIShadow cost in Roblox, batching and dirty drawing in LOVE2D and immediate-mode hosts, connection and timer cleanup, and how to measure before and after.
---

# Performance

Measure first, change one thing, measure again. State the numbers (idle script time, object/connection counts, frame time, draw calls) instead of guessing.

## Rules that apply everywhere
- Event driven: do work when state changes or input arrives, not every frame. Idle UI must do nothing per frame (no loop, no timer, no renderer work).
- No object creation in draw/update paths: create once, pool and reuse. No new tables or `string.format` in hot loops; cache formatted values.
- One shared input connection per window (keyboard, pointer move/end), not one per row or control. Store every connection in a scope and disconnect on destroy.
- Cancel what you start: tweens (`Cancel`), timers (`task.cancel`), drags, loops (generation token), and remove what you created (rows, drawings, canvases, images). Check open/close 20 times: counts return to baseline.
- Long lists pool rows: only visible rows plus a small overscan exist; row height stays fixed when virtualizing; canvas height is computed, not measured from thousands of children.
- Cache expensive text measurement by string + font + size. In Roblox `TextService:GetTextBoundsAsync` yields, so call it from a spawned task, never every frame; `GetTextSize`/`GetTextBoundsAsync` follow the player's text size setting.
- Lazy: build popups and tooltips when first opened, hide instead of destroy when reopened often, destroy when the window closes.

## Roblox
- Use `TweenService` for animation (time-based, runs natively); `RunService.RenderStepped`/`Heartbeat` only while a custom animation is active and disconnect when it finishes. Never leave a `while true do ... task.wait() end` loop for a UI that is idle.
- Instance creation: build once at window creation; update properties on existing rows. Set properties before parenting, then parent once.
- Layout cost: changing `Size` or `Position` of children in a `UIListLayout`/`UIGridLayout` re-runs the layout. Do not animate sizes of rows; prefer `Position`/`Transparency`/`Rotation`. Batch several property changes in the same frame instead of spreading them.
- Effects cost: each `CanvasGroup` is an extra off-screen texture with blur/clip work; use it for rounded-corner clipping or a group fade, not on every row, and never stack many large groups. `UIShadow`, `UIStroke` and `UIGradient` add per-object draw work: elevation on floating layers only, hairline strokes, no shadows on every list row. Do not tween `UIStroke.Thickness` on text (re-rasterizes glyphs each frame).
- ScrollingFrame: `AutomaticCanvasSize` recalculates on every child change; for long lists set `CanvasSize` yourself. Set `ScrollBarThickness` to 3-4. Don't nest ScrollingFrames.
- Connections: signals from a destroyed Instance disconnect automatically, but your connections to services (`UserInputService`, `GuiService`, `RunService`, `TweenService`) and your closures do not. Keep them in the window scope; on `Destroy` close the scope, nil big tables of rows, and drop global references to the window.
- Events instead of loops: `GetPropertyChangedSignal`, `Activated`, `FocusLost`, `SelectionGained` instead of polling state each frame.
- Caching: keep direct references to instances you update (`valueLabel`, `fill`, `knob`) instead of `FindFirstChild` in loops; `Instance:GetAttribute` and `FindFirstChild` are not free.
- Measure: Studio MicroProfiler (look at script time, Render, layout), the Statistics panel (FPS, memory), the Output window for warnings. Compare idle vs. active (hover, drag, open/close) and open/close 20 times.

## LOVE2D and other immediate hosts
- `love.draw` runs every frame: keep it cheap. Batch static layers into a `Canvas` or `SpriteBatch`; avoid creating tables, strings, fonts or images inside draw. Cache fonts per size; reload only on scale change.
- Minimize state changes inside draw: color switches, font switches, scissor changes and canvas switches break batching. Group draws by texture/font; check `love.graphics.getStats()` (draw calls, canvas switches, texture memory) before and after.
- Clip with `love.graphics.setScissor`/`intersectScissor` and reset after; stencils and shaders only if the reference needs them.
- `love.update(dt)`: only step values that are still moving (`approach`, then snap and stop within 0.001); no unconditional work when nothing is animating.
- Resize: clear cached fonts/canvases and rebuild once; do not rebuild every frame.
- Teardown: release canvases, images, fonts, sprite batches and adapter hooks on unload; clear module-level caches.
- Immediate-mode hosts: no allocations in the draw path, stable IDs, skip invisible windows, cache formatted strings, avoid layout recalculation when data has not changed.
- Measure: `love.timer.getFPS()`, `love.graphics.getStats()`, frame time in milliseconds, process memory; test idle, hover, drag, long lists and resize.

## Leak checklist
- [ ] Window `Destroy` closes all scopes: connections, tweens, timers, notifications, popups, rows, drawings, canvases.
- [ ] No global/module table still points at a destroyed window or its controls.
- [ ] Loops stopped (generation tokens incremented; `while` conditions checked).
- [ ] `released` and async callbacks do nothing after destroy.
- [ ] Calling `Destroy` twice is safe.
- [ ] Opening and closing the window 20 times returns counts to baseline.
- [ ] Long list of 1,000+ items keeps a constant instance/object count (pooled rows).
- [ ] Idle UI shows zero script time in the MicroProfiler; no timers ticking.
- [ ] Effects are limited to floating layers; no CanvasGroup/UIShadow on every row.
- [ ] Text measurements cached; no `GetTextBoundsAsync` per frame.

Finish with the Definition of Done in `rus-core.md`; include the measured before/after numbers and what could not be profiled.
