---
name: rus-core
description: Start here for ANY Lua UI request (Roblox, executor drawing, LOVE, or other Lua hosts): menus, HUDs, sliders, toggles, UI libraries, recreating a reference.
---

# RUS core
## Priority (highest first)
1. The user's instruction. It beats the reference and every default here.
2. The user's reference (image, video, code, named library, link). Match it for everything the instruction did not set.
3. RUS defaults, only to fill gaps.

If instruction and reference conflict, follow the instruction and say so in one line. Add no features, tabs, effects or animations nobody asked for and the reference does not show.

## Workflow
1. List the instruction's requirements as a checklist.
2. Analyze the reference (rus-reference).
3. Identify the host and Lua version. If it cannot be inferred, ask once.
4. Build theme tokens, then layout, then components, then callbacks, then motion.
5. Verify and report.

## Router
rus-reference, rus-design-visuals, rus-components, rus-callbacks-state, rus-input-layout, rus-motion, rus-roblox, rus-drawing-api, rus-other-lua, rus-performance.

## Definition of Done
- Every instruction item is done or listed as not done.
- Each reference difference is stated.
- Every control changes something visible AND fires its callback with the right value. No dead controls.
- Tested: drag outside bounds and release, min and max, rapid clicks, open popups near edges, close and reopen, mouse and touch.
- Destroy leaves no connections, drawings or objects.
- Say what you could not run. Never claim it looks identical without comparing.
