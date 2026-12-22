---
name: rus-motion
description: UI animation that feels fast and calm - durations, easing, interrupted transitions, drag tracking, reduced motion, and performance-friendly property choices for Roblox TweenService and universal Lua hosts. Use for hover, press, open/close, toggles, page transitions and anything that moves.
---

# Motion

## Motion tokens
| Change | Duration | Easing |
|---|---|---|
| Press down | 70-100 ms | ease-out, linear |
| Release / hover | 100-150 ms | ease-out (Quad) |
| Toggle knob, checkbox, focus ring | 120-180 ms | ease-out (Quad) |
| Dropdown / popup open | 160-220 ms | ease-out (Cubic) |
| Popup close | 120-160 ms | ease-in (Quad) |
| Window open | 180-240 ms | ease-out; opacity + 0.98 -> 1 scale |
| Window close | 120-160 ms | ease-in |
| Modal open / scrim | 180-220 ms / 120-160 ms | ease-out / linear |
| Toast in / out | 180 ms / 120 ms | ease-out / ease-in |
| Page or tab transition | 200-280 ms | ease-in-out (Cubic) |
| Progress / spinner | continuous | linear |
| Reduced motion | 0 ms, or opacity fade up to 120 ms | linear |

Durations are totals, not per item. Enter eases out (fast start, soft landing); exit eases in (soft start, quick finish); moving between two positions uses ease-in-out; linear only for progress and loops.

## Rules
- Animate only what the instruction or reference shows, plus standard feedback: hover, press, open, close, toggle. No ambient motion, floating, pulsing or shine unless asked for or shown.
- Interrupt from the current value. The latest input wins; nothing is queued. In Roblox, `tween:Cancel()` leaves the property at its current value, so start the next tween from there. Never wait for a tween to finish before accepting the next click.
- One tween per property. Cancel the previous handle before creating a new one; never start two tweens on the same property.
- Dragging is never animated: a slider knob, dragged window or scrolled list follows the pointer 1:1. No tween while dragging; only on release, if at all.
- Prefer cheap properties: `Position`, `AnchorPoint`/offsets, `Rotation`, `BackgroundTransparency`, `TextTransparency`, `GroupTransparency`, `ImageTransparency`. Avoid animating `Size` of children in a layout (every frame relayouts the parent), and never tween `UIStroke.Thickness` on text objects (every frame re-rasterizes glyphs and can flicker).
- Roblox: use `TweenService` for property changes (it is time-based and runs natively). Use `RunService.RenderStepped` only while a custom animation is active and disconnect when it ends; no idle per-frame loop. Do not create tweens inside a render loop.
- Frame-rate independent smoothing in universal hosts: `a = 1 - exp(-speed * dt)`, `value = value + (target - value) * a`; multiply speeds/timings by `dt`, never by frames.
- Press feedback: background step down plus optionally a 1 px offset or 0.98 `UIScale` for 80 ms, then back on release. No `Back`, `Bounce` or `Elastic` easing unless the reference shows one.
- No ripple, glow or particle unless asked for or in the reference. No stagger animation on lists unless the reference shows it; if it does, cap at about 20 items and 20-30 ms between items.
- Motion must not hide state: reduced-motion users still see the toggle knob jump, the check appear, the panel open.
- Theme switches, resizes and device rotation are instant (or at most a 120 ms crossfade); do not animate layout during a resize.

## Reduced motion
- Roblox: `GuiService.ReducedMotionEnabled` is the player's Settings toggle. Set tween time to 0, or use opacity-only fades (via `CanvasGroup.GroupTransparency` or `BackgroundTransparency`/`TextTransparency`). Disable large movement, parallax and page slides; keep the result immediately usable.
- Roblox also maps reduced motion in style queries: `@ReducedMotionEnabledTrue` can swap a transition token such as `$MotionControl` to `TweenInfo.new(0)`.
- Other hosts: expose a `reducedMotion` boolean in the host adapter/settings and honor it in one `animate()` helper; never scatter `if reducedMotion then` checks through controls.
- Test: turn reduced motion on and run every component; nothing may stay half-open, half-faded or misplaced.

## Code (Roblox)
```lua
local TweenService = game:GetService("TweenService")
local GuiService = game:GetService("GuiService")

local MOTION = {
	press = 0.08, hover = 0.1, control = 0.16, popupIn = 0.2, popupOut = 0.14,
	window = 0.22, page = 0.26,
}

-- One tween per instance and property: cancel the old one, start from the current value.
local active = setmetatable({}, { __mode = "k" })
local function animate(instance, goal, duration, style, direction)
	local tweens = active[instance]
	if not tweens then
		tweens = {}
		active[instance] = tweens
	end
	local time = duration or MOTION.control
	if GuiService.ReducedMotionEnabled then time = 0 end
	for property, value in pairs(goal) do
		local previous = tweens[property]
		if previous then previous:Cancel() end
		local tween = TweenService:Create(instance, TweenInfo.new(
			time,
			style or Enum.EasingStyle.Quad,
			direction or Enum.EasingDirection.Out
		), { [property] = value })
		tweens[property] = tween
		tween:Play()
	end
end

local function fade(instance, visible)
	-- Reduced motion: fade instead of moving.
	if GuiService.ReducedMotionEnabled then
		animate(instance, { BackgroundTransparency = visible and 0 or 1 }, 0.12, Enum.EasingStyle.Linear)
	else
		animate(instance, { Position = visible and UDim2.fromScale(0, 0) or UDim2.fromScale(0, -1) }, MOTION.window, Enum.EasingStyle.Cubic)
	end
end
```

## Code (universal)
```lua
local function approach(current, target, speed, dt)
	local alpha = 1 - math.exp(-(speed or 16) * dt)
	return current + (target - current) * alpha
end
-- In the host's update(dt): only step values that are still moving; stop when
-- math.abs(target - current) < 0.001 so idle UI does no work.
```

## Verify
Trigger rapid hover in and out, click during open/close, toggle during a drag, drag a slider outside its bounds and release, open a popup while another closes, turn on reduced motion, and force low FPS (Roblox: test on mobile or limit FPS). No tween may stick, no element may be left half-faded, and idle UI must show no script time in the MicroProfiler.

Finish with the Definition of Done in `rus-core.md`.
