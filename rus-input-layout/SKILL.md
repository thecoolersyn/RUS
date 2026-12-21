---
name: rus-input-layout
description: Mouse, touch, keyboard, gamepad, dragging, focus, scaling and responsive layout.
---

# Input
- Track the specific pointer that started a drag; end it on global release, not on the element.
- Only the topmost element gets a click. Scrolling stops while a slider drags.
- Ignore hotkeys while a textbox has focus.
- Keyboard/gamepad: visible focus, logical order.
# Layout
- Use layout objects or a row cursor, not hand-placed coordinates.
- Scale from a design size, clamp scale (0.75 to 1.5), respect safe areas.
- Long labels truncate or wrap. Test 360 px wide and 1920 px wide.

Finish with the Definition of Done in `../rus-core/SKILL.md`.
