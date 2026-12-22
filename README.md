# RUS: Lua UI Skills

Teaches an AI to build a good-looking, usable Lua UI: on Roblox (Studio and Player) and on universal Lua hosts (LOVE2D, Drawing libraries, ImGui-style hosts, FiveM NUI, custom hosts).

Your instruction comes first, your reference second, these defaults last.

## Use
Give your AI the `SKILLS` folder and say:

> Read `SKILLS/rus-core.md` first. Instruction: ... Reference: (attach a screenshot or video).

The AI starts at `rus-core.md`, follows its router to the host file (`rus-roblox.md`, `rus-other-lua.md`, `rus-drawing-api.md`), and uses the other skills as needed. Every task ends against the Definition of Done in `rus-core.md`.

## Files
Everything lives in one folder. Nothing else is required.

| File | What it teaches |
|---|---|
| `SKILLS/rus-core.md` | Start here: priorities, the quality bar for a good UI, workflow, host router, portable state/scope pattern, Lua compatibility, Definition of Done. |
| `SKILLS/rus-reference.md` | Reading a screenshot, video, existing script or library into a measured spec; iterating with side-by-side screenshots. |
| `SKILLS/rus-design-visuals.md` | Default dark and light tokens with checked contrast, state colors, typography, spacing, corners, strokes, shadows, gradients, icons, and the mistakes that make an AI UI look cheap. |
| `SKILLS/rus-components.md` | Behavior specs for every control, the common control contract, composition rules, and build recipes for Roblox Instances and universal graphics. |
| `SKILLS/rus-callbacks-state.md` | State rules, silent Set, async jobs, cancellation tokens, debounce, validation, versioned config, server authority, cleanup. |
| `SKILLS/rus-input-layout.md` | Pointer capture, click vs drag, touch targets, keyboard and gamepad focus, hotkeys, Roblox safe areas and StyleQueries, UIScale, responsive layout and the test matrix. |
| `SKILLS/rus-motion.md` | Duration and easing tokens, interruption, drag tracking, reduced motion, and cheap animatable properties. |
| `SKILLS/rus-roblox.md` | Current Roblox: ScreenGui/ScreenInsets, styling with StyleSheet/StyleRule/StyleQuery tokens, UICorner/UIStroke/UIShadow/UIGradient, flex and UIFlexItem, CanvasGroup, UIDragDetector, FontFace, Input Action System, GuiService accessibility preferences, Studio testing, common mistakes. |
| `SKILLS/rus-drawing-api.md` | Executor/script hosts with `Drawing.new`: probing, retained object lists, hit testing, clipping, rounded shapes, text measurement, cleanup. |
| `SKILLS/rus-other-lua.md` | Universal host adapter, LOVE2D 11 API mapping and code, ImGui-style immediate mode, FiveM NUI, host probing, Lua compatibility. |
| `SKILLS/rus-performance.md` | Event-driven UI, pooling, cached text measurement, limited CanvasGroup/shadow cost, dirty drawing, leak checklist, measurement. |

## What "good" means here
- Every instruction item done; nothing extra; every control changes something visible and fires its callback with the right value.
- Readable: checked contrast, 14 px body, left-aligned text, no clipped text, 4 px spacing scale, one accent and one font.
- Operable: 44 px touch targets, visible hover/press/focus/disabled states, keyboard and gamepad focus, Escape and outside-click close menus, windows and popups stay on screen.
- Honest states: on/off, selected, checked and invalid use position, check marks, bars or weight, not color alone.
- Accessible: reduced motion, player text size and transparency preferences honored where the host provides them.
- Stable and fast: one source of truth, protected callbacks, cancelled loops and timers, destroyed connections and tweens, pooled long lists, idle UI that does nothing per frame.

## What was researched
- Roblox Creator Hub docs for UI containers and safe areas, styling (StyleSheet, StyleRule, StyleLink, StyleDerive, StyleQuery, selectors, tokens, transitions), appearance modifiers (UICorner, UIStroke, UIShadow, UIGradient, UIPadding), list and flex layouts, UIDragDetector, CanvasGroup, ScreenGui, GuiObject, GuiService, UserInputService, TextBox, TextTruncate, Font, Input Action System, accessibility guidelines, adaptive design guidelines and cross-platform development.
- LOVE2D 11 API (graphics, window, mouse, touch, keyboard, text input, screenshots).
- The existing RUS skills and the tested behavior of a reference implementation (state/scope, controls, input, cleanup) kept outside this repository.

## Status
The repository contains only markdown: `README.md` and the eleven files in `SKILLS/`. No Lua files or runtime library ship with it; code inside skills is short reference patterns to adapt to the project. Roblox examples are written against the current API but were not run in Roblox Studio here; LOVE2D examples were not run in LOVE. Verify in your host and report what was not run.

## Notes
- Lua compatibility targets Lua 5.1, LuaJIT, Lua 5.2-5.5 and Luau for portable code; Roblox-only APIs stay in `rus-roblox.md`.
- When the user gives no reference, use the default tokens in `rus-design-visuals.md`; they are contrast-checked.
- When instruction and reference conflict, the instruction wins and the difference is stated in one line.
