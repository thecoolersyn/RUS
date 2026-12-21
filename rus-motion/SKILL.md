---
name: rus-motion
description: UI animation: hover, open and close, sliding toggles, easing, ripple, page transitions.
---

# Motion
- 0.1 to 0.2 s for hover and press, 0.2 to 0.35 s for panels. Ease out on enter, ease in on exit.
- Interrupt from the current value. No queued animations.
- No lag on drag: the slider handle follows the pointer directly.
- Frame-rate independent: a = 1 - exp(-speed * dt).
- Ripples and glows only if asked for or in the reference. Offer reduced motion for large movement.

Finish with the Definition of Done in `../rus-core/SKILL.md`.
