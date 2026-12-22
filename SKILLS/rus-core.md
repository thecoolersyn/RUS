---
name: rus-core
description: Start here for ANY Lua UI request (Roblox Studio or Player, executor drawing, LOVE2D, ImGui, NUI, or another Lua host) - menus, HUDs, settings windows, sliders, toggles, UI libraries, recreating a reference. Covers priorities, workflow, the quality bar for a good UI, and the Definition of Done every other RUS skill ends with.
---

# RUS core: make a good Lua UI

A good UI is readable, predictable and easy to operate on the first try, on Roblox and on any other Lua host. Build that, nothing more.

## Priority (highest first)
1. The user's instruction. It beats the reference and every default here.
2. The user's reference (image, video, code, named library, link). Match it for everything the instruction did not set.
3. RUS defaults, only to fill gaps.

If instruction and reference conflict, follow the instruction and say so in one line. Add no features, tabs, effects, animations or text nobody asked for and the reference does not show.

## Quality bar
This is what "good" means when the user says "make a good UI". Check every item before finishing.

- Fit: every instruction item is done; every control changes something visible and fires its callback with the right value. No dead controls, no filler.
- Hierarchy: one primary action per view. Title > section label > control label > helper text, by size and weight (not color alone). Group related controls; align labels and values on consistent edges; use a 4 px spacing scale (4, 8, 12, 16, 24).
- Readability: body 14 px, nothing below 12 px (Roblox scales with the player's text size setting). Text contrast at least 4.5:1, large text and icons 3:1. Never center long text; truncate with an ellipsis or wrap, never clip mid-word.
- Targets: hit area at least 44 px on touch, 32 px with mouse; the whole label row toggles its toggle or checkbox. Visible hover, press, focus and disabled states.
- Safety: windows stay reachable on screen, popups are never clipped at edges, tall content scrolls while the title stays fixed, Escape closes the top layer, outside clicks close menus, touches on the right finger do not steal a drag.
- Calm: one accent color, one font family, one icon style, at most two elevation levels. No rainbow gradients, no glass everywhere, no animation without a reason.
- Feedback without color: selected, checked, on/off and invalid states also use position, a check, an icon, weight or text. Focus is a visible 2 px ring with 2 px offset.
- Accessibility: honor reduced motion, the player's text size and transparency preferences where the host has them (Roblox: see `rus-roblox.md`). Everything operable by keyboard and gamepad where the host supports them.
- Stability: one state per control; `Set` fires only on real change; callbacks are protected; loops and timers are cancelled; `Destroy` leaves no connections, tweens, timers, drawings or objects.
- Speed: idle UI does no per-frame work; long lists pool rows; no per-frame object or string garbage.

## Workflow
1. List the instruction's requirements as a numbered checklist. Keep it visible; you will report against it.
2. If a reference was given, analyze it with `rus-reference.md` and write down its tokens and measurements before coding.
3. Detect the host and Lua version (table below). If it truly cannot be inferred, ask once.
4. Choose tokens: reference values first; otherwise the default theme in `rus-design-visuals.md`.
5. Build in this order: host adapter and tokens -> window/screen skeleton -> layout -> components -> state/callbacks -> input and focus -> motion -> accessibility.
6. Verify against the Definition of Done. Run what you can; state exactly what you could not run.

## Host router
| Situation | Read next |
|---|---|
| Roblox Studio or Player (Instances, ScreenGui, LocalScript) | `rus-roblox.md` |
| Roblox, UI built from a Drawing library (executor/script host) | `rus-drawing-api.md` |
| LOVE2D, ImGui-style immediate mode, FiveM NUI, Neovim, terminal, other Lua host | `rus-other-lua.md` |
| A screenshot, video, existing script, library or link is given | `rus-reference.md` (before coding) |
| Behavior of a specific control | `rus-components.md` |
| Look: tokens, colors, type, corners, strokes, shadows | `rus-design-visuals.md` |
| State, events, validation, config, async, cleanup | `rus-callbacks-state.md` |
| Mouse, touch, keyboard, gamepad, focus, scaling, safe areas | `rus-input-layout.md` |
| Durations, easing, interruption, reduced motion | `rus-motion.md` |
| Idle cost, long lists, pooling, leaks, profiling | `rus-performance.md` |

Run only the skills the task needs, but always follow the Definition of Done below.

## One design, every host
Keep three layers apart, in this order:
1. Core logic: values, clamping, snapping, state, validation, config. No engine calls; it runs under Lua 5.1, LuaJIT, 5.2-5.5 and Luau.
2. Renderer: draw primitives for the host (Roblox Instances, LOVE shapes, Drawing objects, DOM in NUI).
3. Input: pointer, wheel, key, text and focus events, translated into UI-space coordinates.

The same tokens and the same component list drive every host; only the renderer and input layers change. Do not redesign per host.

## Portable core pattern
Reuse this shape instead of inventing state handling per control. It is Lua 5.1 compatible and has no engine calls. Renderers subscribe with `OnUpdate` (runs even on a silent `Set`); user callbacks subscribe with `OnChanged` (skipped on a silent `Set`).

```lua
local Core = {}

function Core.clamp(v, lo, hi)
	if v < lo then return lo elseif v > hi then return hi end
	return v
end

function Core.snap(v, min, max, step)
	if v >= max then return max end
	if step and step > 0 then
		v = min + math.floor((v - min) / step + 0.5) * step
		v = tonumber(string.format("%.10g", v))
	end
	return Core.clamp(v, min, max)
end

function Core.toAlpha(v, min, max)
	if max == min then return 0 end
	return Core.clamp((v - min) / (max - min), 0, 1)
end

function Core.fromAlpha(a, min, max, step)
	return Core.snap(min + (max - min) * Core.clamp(a, 0, 1), min, max, step)
end

-- State: fires only on real change. silent Set updates renderers, not user callbacks.
function Core.state(initial, onError, equals)
	local self, value, listeners, updaters, destroyed = {}, initial, {}, {}, false
	onError = onError or print
	equals = equals or function(a, b) return a == b end
	local function dispatch(list, ...)
		local snapshot = {}
		for i = 1, #list do snapshot[i] = list[i] end
		for i = 1, #snapshot do
			if destroyed then break end
			local ok, err = pcall(snapshot[i], ...)
			if not ok then pcall(onError, "RUS callback error: " .. tostring(err)) end
		end
	end
	function self:Get() return value end
	function self:Set(new, silent)
		if destroyed or equals(new, value) then return false end
		value = new
		dispatch(updaters, new, silent == true)
		if not silent then dispatch(listeners, new) end
		return true
	end
	local function subscribe(list, fn)
		if destroyed then return function() end end
		list[#list + 1] = fn
		return function()
			for i = #list, 1, -1 do
				if list[i] == fn then table.remove(list, i) end
			end
		end
	end
	function self:OnChanged(fn) return subscribe(listeners, fn) end
	function self:OnUpdate(fn) return subscribe(updaters, fn) end
	function self:Destroy()
		if destroyed then return end
		destroyed = true
		for i = #listeners, 1, -1 do listeners[i] = nil end
		for i = #updaters, 1, -1 do updaters[i] = nil end
		value = nil
	end
	return self
end

-- Cleanup bag: functions, connections (Disconnect), instances (Destroy), tweens (Cancel).
function Core.scope(onError)
	local items, closed = {}, false
	onError = onError or print
	local function cleanup(item)
		if type(item) == "function" then
			local ok, err = pcall(item)
			if not ok then pcall(onError, "RUS cleanup error: " .. tostring(err)) end
			return
		end
		for _, name in ipairs({ "Disconnect", "Destroy", "Cancel" }) do
			local ok, fn = pcall(function() return item[name] end)
			if ok and type(fn) == "function" then
				local called, err = pcall(fn, item)
				if not called then pcall(onError, "RUS cleanup error: " .. tostring(err)) end
				return
			end
		end
	end
	local self = {}
	function self:Add(item)
		if item == nil then return item end
		if closed then cleanup(item) else items[#items + 1] = item end
		return item
	end
	function self:Close()
		if closed then return end
		closed = true
		for i = #items, 1, -1 do
			local item = items[i]
			items[i] = nil
			cleanup(item)
		end
	end
	return self
end

return Core
```

## Lua compatibility
| Feature | Lua 5.1 / LuaJIT | Lua 5.2-5.5 / Luau | Rule |
|---|---|---|---|
| `goto`, `continue` | missing (5.1) / `continue` Luau only | 5.2+ goto; Luau continue | Avoid in shared core; use `while` and functions |
| `//`, bitwise operators | missing in 5.1 | 5.3+ / Luau | Use `math.floor(a / b)` and arithmetic flags |
| `table.unpack` | `unpack` | `table.unpack` | `local unpack = table.unpack or unpack` |
| `+=`, type annotations, if-expressions | Luau only | Luau | Keep out of portable modules |
| `task.*` | Roblox only | Roblox | Wrap in an adapter for other hosts |
| `#` on maps, mutating during `pairs` | undefined | undefined | `#` on sequences only; snapshot before removing |
| Strings | bytes, no `utf8` in 5.1 | 5.3+/Luau have `utf8` | Do not cut a multi-byte character in half when truncating |

## Definition of Done
Every RUS skill ends here. Report each line as done, not applicable, or not done with the reason.

1. Instruction: every checklist item is done, or listed as not done.
2. Reference: every difference from the reference is known and stated; the biggest visual gaps were fixed first; guesses are marked.
3. Controls: every control changes something visible AND fires its callback with the right value. No dead controls. Disabled controls are visibly disabled and do not fire.
4. Edge cases tested (in the host, or with a logic test + stated as not run in host): drag outside bounds and release, min and max, step snapping, rapid clicks, open popups near screen edges, close and reopen, text too long, 360 px and 1920 px wide, mouse and touch (and keyboard/gamepad where supported).
5. Accessibility: text contrast checked, states visible without color, focus ring visible, reduced motion honored, player text size / transparency preferences honored where the host provides them.
6. Cleanup: `Destroy` disconnects every connection and cancels tweens/timers/drawings; opening and closing 20 times returns counts to baseline.
7. Verification honesty: say what you ran and what you could not run (for example, "not run in Roblox Studio"). Never claim it looks identical without a side-by-side compare.
8. Report: files changed, how to run it, known gaps and assumptions.

## Closing
End every task with a short report against the Definition of Done: what works, what was verified and where, what was not, and what the user should check next.
