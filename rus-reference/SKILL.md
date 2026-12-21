---
name: rus-reference
description: Use whenever the user gives a screenshot, mockup, video, existing script or library name to copy the look or behavior of a UI.
---

# Following a reference
Extract before coding:
1. Structure: window size and ratio, regions, nesting, order of controls.
2. Spacing: padding, gaps, row heights (estimate in pixels from the image).
3. Color: background, surface, text, muted, accent, stroke. Note gradients and transparency.
4. Shape: corner radius per element, which corners are square, stroke thickness, shadows.
5. Type: family, weights, sizes, alignment.
6. States: hover, pressed, on, off, open, disabled.
7. Motion: what moves, duration, easing (video only).
Mark values you guessed. A still image shows no behavior: use normal behavior and say so.
If a reference cannot be opened, say so and ask for a screenshot. Do not invent its contents.
Compare a screenshot of your result side by side when possible and fix the biggest differences first.

Finish with the Definition of Done in `../rus-core/SKILL.md`.
