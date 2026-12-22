---
name: rus-callbacks-state
description: Callbacks, events, state binding, validation, config save/load, async jobs, cancellation, debouncing and cleanup for Lua UI - avoiding loops, double firing and leaks on Roblox and other Lua hosts. Use whenever a UI control changes anything or saves anything.
---

# Callbacks and state

## State rules
- One source of truth per control (`Core.state` in `rus-core.md`). Visuals render from it; never read a label's or a frame's property back as the value.
- `Set(value)` fires only on a real change (pass an `equals` for table values such as range pairs or lists).
- `Set(value, true)` is silent: renderers update, user callbacks do not fire. Use it when loading config, syncing from a server, or applying a preset so saving and networking do not bounce back.
- Renderers subscribe with `OnUpdate`; user callbacks subscribe with `OnChanged`. Listeners are snapshotted before dispatch, so one callback removing another does not skip the rest.
- Every listener runs inside `pcall`. A failing callback is reported (warn/log) and never freezes the UI or stops other listeners.
- Loading pattern: create states with defaults, render, then `state:Set(saved, true)`. Saving listens with `OnChanged`, never with `OnUpdate`.
- Two-way bindings are a loop waiting to happen. If a control must mirror an external value, set it silently; never write a callback that echoes the value back.

## Cleanup
- Put every connection, tween, timer, popup, notification and row in a `Core.scope` (or the host's equivalent). `Close` runs in reverse order and keeps going after errors.
- `Destroy` is idempotent: set a `destroyed` flag first, close control scopes, cancel the window's tweens and timers, close the input scope, then destroy the GUI/objects.
- Async callbacks check the destroyed flag after every wait or yield before touching UI.
- Rows destroyed while active: cancel the pointer drag, restore scrolling, and never fire `released` after destroy.
- Opening and closing 20 times must return connection count, timer count and object count to baseline.

## Callbacks and async work
- Run user callbacks through `task.spawn` (Roblox) or the host's scheduler so rendering never yields inside a listener.
- Buttons that start async work (save, load, request) ignore repeat presses while busy or carry a generation token; re-enable in all paths.
- Toggles that start a loop: keep a generation/token, stop the old loop before starting a new one, and check the token after every wait:

```lua
local generation = 0
local function runLoop()
	generation = generation + 1
	local mine = generation
	while state:Get() and generation == mine and not destroyed do
		task.wait(0.5)
		if destroyed or generation ~= mine then break end
		-- work
	end
end
```
- A toggle that turns off increments `generation` (cancels the loop) even if the loop is currently sleeping.
- Debounce text/search input (about 0.2-0.3 s); never debounce button activation. Keep the timer handle and cancel it in the scope.
- Guard reentrancy: if `Set` inside a callback triggers the same handler, check whether the value actually changed before doing work.
- Yields inside a callback are allowed only after `task.spawn`; in other hosts never block the event handler.

## Input and hotkeys
- One shared key handler per window. Ignore hotkeys when a TextBox has focus (`UserInputService:GetFocusedTextBox() ~= nil`), when the Roblox menu is open (`GuiService.MenuIsOpen`), and when the input is already processed.
- Escape resolves one layer at a time: cancel keybind listening -> cancel focused textbox edit -> close open popup -> close modal -> (only if asked) close the window.
- Clicking outside an open popup closes it; clicking the popup head toggles it; clicking inside the panel keeps it open.
- Callbacks receive the new value, not the old one. Range sliders receive `(lo, hi)`; multi-select receives a copied table.

## Config save and load
- Use a schema table `key = default`; one integer `version`; validate every loaded value's type and clamp numbers to their range.
- Ignore unknown keys, fill missing keys from defaults, never load code from a config file (no `loadstring` of file contents).
- On corrupt or unreadable data: keep a backup, fall back to defaults, report one line. Never crash or reset silently without telling the user.
- Save a table of values (not serialized UI), versioned. Debounce saves (about 0.3 s). Write atomically where the host allows (temp file then rename).
- Migrate old versions explicitly (`if version < 2 then ... end`) rather than guessing by keys.
- Clamp values on load AND on set: a config file is untrusted input.

```lua
local schema = {
	volume = { default = 50, min = 0, max = 100 },
	music = { default = true },
}
local function validate(schema, data)
	local out = {}
	for key, def in pairs(schema) do
		local value = data and data[key]
		if type(value) ~= type(def.default) then value = def.default end
		if type(def.default) == "number" then
			if def.min and value < def.min then value = def.min end
			if def.max and value > def.max then value = def.max end
		end
		out[key] = value
	end
	return out
end
```

## Server authority (Roblox)
- The client sends intent; the server validates range, ownership, cooldown and rate limit before applying anything.
- Never trust client values for currency, stats, purchased items or anything another player can see.
- Show an optimistic value only if the request asks for it; roll back and notify on rejection.
- UI state changes from a server response are applied with a silent `Set` unless the change should run a user callback.

## Checklist before finishing
- [ ] `Set` with the same value does not fire.
- [ ] Silent `Set` updates visuals and does not fire user callbacks.
- [ ] A throwing callback does not break the UI or other listeners.
- [ ] Toggling off stops the loop; Destroy stops every loop, timer and tween.
- [ ] Rapid double click starts one job; a destroyed control ignores late responses.
- [ ] Corrupt config falls back to defaults; out-of-range numbers clamp.
- [ ] Hotkeys ignore typing, menu open and processed input.
- [ ] Server validates every request the UI makes.

Finish with the Definition of Done in `rus-core.md`.
