---
name: rus-reference
description: Use whenever the user gives a screenshot, mockup, video, existing script, named library or link to copy the look or behavior of a UI. Covers extracting layout, spacing, color, type, shape, states and motion before coding, measuring instead of guessing, and iterating with side-by-side screenshots.
---

# Following a reference

Extract a written spec before coding. Never code a screenshot from memory.

## Step 1: inventory the reference
Fill this worksheet. Mark guesses with `?`.

| Field | Record | How |
|---|---|---|
| Canvas | Window width x height, aspect ratio, device context (phone? desktop? TV?), UI scale if known | Measure the window edges in the image; note if the screenshot is Retina/2x (measure in reference pixels, convert to design pixels). |
| Layout | Regions top to bottom, nesting, order of controls, what scrolls and what is fixed | Draw boxes over the image; list every region with x, y, w, h. |
| Spacing | Window padding, side padding, gap between rows, inner row padding, heights of rows and controls | Estimate against a known element (row height, cap height of text); round to the 4 px scale. |
| Color | Background, surface layers, hover/selected, text, muted text, accent, stroke, shadow, overlays | Sample only from flat areas (not anti-aliased edges); record hex; note gradients and transparency. |
| Shape | Corner radius per element, which corners are square, stroke width, shadow offset/softness, gradients | Measure the pixel radius; compare with a known circle. |
| Type | Family (closest available on the host), sizes per level, weights, line height, alignment, truncation | Measure cap height and line distance; list each text level separately. |
| Icons | Family, stroke weight, size, tint | Note whether icons are line/filled/solid; pick one matching set. |
| States | Hover, pressed, on, off, open, closed, disabled, selected, error | Stills: infer only standard behavior and say so. Video: record each visible state. |
| Motion | What moves, duration, easing direction, reduced-motion variant | Video only: step frame by frame; duration = frames / fps; note trigger and what stays still. |
| Content | Text strings, labels, values, language, placeholder text | Copy exact visible strings; do not invent unseen text. |

A still image shows no behavior. Use standard behavior (`rus-components.md`) and say so in one line. If the reference cannot be opened, say so and ask for a screenshot; do not invent its contents. If only part of the UI is shown, implement only that part; do not extrapolate unseen screens.

## Step 2: measure, don't guess
- Pixel ruler: measure positions and sizes in the image's own pixels first; convert to design pixels if the screenshot is 2x.
- Spacing: measure gaps and padding directly; when auto-layout hides exact values, choose the nearest value on the 4 px scale and mark it `?`.
- Color: sample multiple flat-area points per token and pick the median; check contrast yourself (4.5:1 body, 3:1 large/icons/focus). Do not trust how it looks on your display profile.
- Fonts: Roblox has BuilderSans (default), Gotham, SourceSans, Roboto, RobotoMono, Code and more; map the reference family to the closest one available on the host with `FontFace`/`Font.fromEnum`. Do not bundle a proprietary font you cannot ship; if the exact font is not identifiable, pick the closest and say so.
- Icons: identify the family if it is a known open set; otherwise use one consistent set from the host/assets and say which. Do not trace bitmaps pixel by pixel; ask for the asset if exactness matters.
- Radius and strokes: measure the corner radius and stroke thickness; a 1 px stroke at 2x screenshot is 0.5 design px — keep strokes at 1 px unless the reference clearly shows thicker.
- Motion (video): frame-step; duration = frames / fps; note easing by the motion shape (fast start = ease-out, slow start = ease-in). If the video is 30 fps, one frame is about 33 ms, so durations are approximate — mark them.
- Existing code as reference: read it for tokens and behavior, but do not copy bugs, memory leaks or deprecated APIs (`Draggable`, `TweenPosition`, `MouseButton1Click`-only flows, scattered raw colors). List every intentional deviation.
- Named library or link: reproduce its structure and tokens, not its code. Check its license if you copy assets.
- If the instruction and the reference conflict, the instruction wins; state the deviation in one line.

## Step 3: build from the spec
- Put the extracted values into tokens first (colors, sizes, radii, spacing, durations), then layout, then components, then states, then motion.
- Build the structure and hierarchy before decorative detail: if the layout is wrong, no color matching saves it.
- Keep the spec table in the report so the user can see which values were measured and which were guessed.
- Do not add features, tabs, effects or copy the reference does not show.

## Step 4: compare and iterate
1. Take a screenshot of your UI at the same viewport, UI scale and orientation as the reference (Roblox: Studio device emulator or in-game screenshot; LOVE2D: `love.graphics.captureScreenshot`; other hosts: host screenshot).
2. Put the two side by side, or overlay the reference at 50% opacity. List the differences in order of visual weight: layout/hierarchy -> spacing -> contrast/color -> type (size, weight, wrapping) -> radius, stroke, shadow -> icons -> motion.
3. Fix the top three differences, re-shoot, repeat. Stop after two or three rounds or when the remaining gaps are minor; time-box this.
4. Leave the remaining differences stated in the report; do not claim "identical" without the compare.

## Why matches fail when they look close
- Screenshot scaled 2x (Retina) or downscaled by the browser; measuring in the wrong pixel space.
- Different UI scale or window size than the reference; the design shifts proportionally.
- Display color profile (P3 vs sRGB) changing saturated colors; sample and compare in sRGB.
- Font substitution changing line breaks, text width and row heights; measure with the font you will actually ship.
- Roblox top bar, chat, leaderboard and safe-area insets shifting content; the reference may have been cropped without them.
- Anti-aliased edges sampled as colors; pick flat-area colors.
- Auto-layout gaps (layout padding) ignored; rows end up 4-8 px off, which reads as "cheap".

Finish with the Definition of Done in `rus-core.md`; include the spec table, the measured vs. guessed values, and the remaining differences.
