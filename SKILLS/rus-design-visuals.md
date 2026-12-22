---
name: rus-design-visuals
description: UI look that reads as professionally made: theme tokens, default dark and light palettes with checked contrast, color and state hierarchy, spacing, corners, strokes, shadows, gradients, iconography, typography, and the visual mistakes that make an AI UI look cheap. Use for any styling, theming, or "make it look good" request on Roblox or any Lua host.
---

# Visuals

Use the reference's values when one was given (`rus-reference.md`). Use these tokens when the user gave no reference or no colors.

## Default tokens
Semantic names only. One value per token, changed in one place. These values were contrast-checked: body text is at least 4.5:1 on `bg` and `surface`; white text on `accent` and `dangerFill` is at least 4.8:1; `accentText` is for accent-colored text/icons on surfaces.

| Token | Dark | Light | Use |
|---|---|---|---|
| `bg` | `#0F1115` | `#F4F5F7` | Window/page background, inset panels |
| `surface` | `#191C23` | `#FFFFFF` | Rows, cards, inputs' container |
| `surfaceHover` | `#222631` | `#EDF0F5` | Row hover |
| `surfaceActive` | `#2A2F3C` | `#E2E6EE` | Row pressed |
| `text` | `#F2F4F8` | `#15181E` | Labels, values, body |
| `muted` | `#A3ACBD` | `#5A6372` | Helper text, captions, icons at rest |
| `disabled` | `#78818F` | `#8A93A3` | Disabled text (also lower opacity) |
| `accent` | `#4666E8` | `#2F52CC` | Primary fill, slider fill, selected indicator |
| `accentHover` | `#3F5FD8` | `#3D60DB` | Primary hover |
| `accentPressed` | `#3452C8` | `#2744B0` | Primary pressed |
| `accentText` | `#9DB0FF` | `#2F52CC` | Accent-colored text/icons on surfaces |
| `onAccent` | `#FFFFFF` | `#FFFFFF` | Text on accent/danger fills |
| `stroke` | `#2E3442` | `#D7DCE5` | Hairline dividers, card outline |
| `strokeStrong` | `#5A6580` | `#7C889E` | Input and checkbox boundaries |
| `focus` | `#A9BBFF` | `#1F3FAF` | 2 px focus ring |
| `selected` | `#2C3557` | `#E4E9F7` | Selected row background |
| `danger` | `#FF7B7B` | `#C43C3C` | Error text/icons |
| `dangerFill` | `#C43C3C` | `#C93B3B` | Destructive button fill |
| `success` | `#3DD68C` | `#1F7A4D` | Success text/icons |
| `warning` | `#F5B544` | `#8A5A00` | Warning text/icons |

Shape and spacing tokens: radius `6` inner, `8` controls and rows, `12` window, pill = height / 2; spacing `4, 8, 12, 16, 24`; window padding `12`; gap between rows `8`; row height `40` with mouse, `44` with touch; title bar `44`.

Dark theme uses lighter surfaces for elevation, not heavy shadows. Light theme uses a hairline stroke or a soft shadow, never both at full strength. Accent fill text uses `onAccent`; do not use `accent` as normal-size text on a dark surface (use `accentText`).

## Color rules
- Define tokens once. No raw color anywhere else in the code.
- One accent color for primary action, selection and focus. Semantic colors only for their meaning. Never five accents.
- Layer order: `bg` < `surface` < raised (`surface` plus shadow/stroke). More than three visible layers means the design is too deep; use spacing and type instead.
- States: hover moves `surface` to `surfaceHover`; press to `surfaceActive`; selected adds accent tint plus an indicator (bar, check, underline); disabled drops text to `disabled` and opacity to about 50%; focus draws a 2 px `focus` ring with a 2 px offset.
- Contrast: 4.5:1 for normal text, 3:1 for 18 px bold / 24 px text, icons, control boundaries and the focus ring. Check both themes by computing luminance, not by eye.
- Gradients: same hue, two stops, low contrast, never behind body text, never on text unless the reference shows it.
- Transparency: keep panels opaque enough for text; in Roblox multiply panel `BackgroundTransparency` by `GuiService.PreferredTransparency` (see `rus-roblox.md`).

## Typography
- One family. In Roblox use `FontFace = Font.fromEnum(Enum.Font.BuilderSansMedium)` (regular for labels, medium for controls, bold for titles); do not use the legacy `Font` property or `Enum.Font` assignments.
- Scale: 12 caption/meta, 14 body and control labels, 16 window title, 20 large heading. Line height 1.2-1.4. Avoid text under 12 px.
- Left-align labels and body; right-align numeric values; center only single-line buttons and empty states.
- Long text: truncate with an ellipsis (`TextTruncate = Enum.TextTruncate.AtEnd`) or wrap (`TextWrapped = true` with `AutomaticSize`). Never let text clip mid-glyph. In Roblox prefer fixed sizes plus `UITextSizeConstraint` over `TextScaled`, because `TextScaled` ignores the player's text size preference.

## Shape, strokes, elevation
- Radius is a system, not a mood: 12 window, 8 control, 6 inner item, pill = height / 2. Nested radius = outer radius - padding; never let an inner radius exceed that.
- A flat edge on a rounded panel: overlay a square strip or draw it separately; do not fake it with oversize corners.
- Strokes: 1 px `stroke` for cards and dividers; 1 px `strokeStrong` for input boundaries; 2 px `focus` for the focus ring. Selection must not rely on stroke color alone.
- Shadows (Roblox `UIShadow`, current API): elevation 1: `Offset (0, 2)`, `BlurRadius 8`, `Transparency 0.7`, `Spread 0`; elevation 2: `Offset (0, 6)`, `BlurRadius 16`, `Transparency 0.55`; set `ShowBehindParent = false` on transparent parents. Shadows follow `UICorner` and `Rotation`. No shadow on every row; only floating layers: window, dropdown overlay, modal, toast.
- Gradients: Roblox `UIGradient` (Linear, Radial, Elliptical, Conical; `TileMode` Clamp/Repeat/Mirror). Subtle accent fills only.
- Keep one elevation idea per surface: `surface` + `stroke` OR `surface` + `shadow`, not both loud.

## Icons
- One icon family and one stroke weight across the UI. Sizes: 16 inline, 20 in controls, 24 navigation.
- Tint with `ImageColor3` from the tokens so states recolor with text. Do not mix emoji, line icons and filled icons.
- Do not stretch icons: `ScaleType = Enum.ScaleType.Fit` for icons, `Sliced` with a 9-slice for panels. Every icon without a visible text label needs a tooltip or an accessible label.

## States matrix (must be visible without color)
| State | Visual change |
|---|---|
| Default | Resting tokens |
| Hover | Surface step up or down one token; 100 ms |
| Pressed | Second step, optional 1 px offset; 80 ms |
| Focused | 2 px `focus` ring, 2 px offset; never removed for mouse users only |
| Selected / checked | Fill + check/bar/underline + accent text |
| Disabled | 50% opacity, `disabled` text, no hover, `Interactable = false` |
| Busy | Spinner or progress text, input ignored |
| Invalid | Message or icon plus text, not red alone |

## Things that make a UI look cheap
Rainbow or purple-pink gradients everywhere; glass blur on every panel; mixed corner radii; heavy shadows; emoji as icons; centered paragraphs; 10 px text; low-contrast gray body text; five accent colors; animation on everything; placeholder images; cramped 4 px padding inside cards; inconsistent row heights.

## Roblox example
```lua
local row = Instance.new("TextButton")
row.AutoButtonColor = false
row.Text = ""
row.BackgroundColor3 = T.surface
row.BorderSizePixel = 0
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 8)
corner.Parent = row
local stroke = Instance.new("UIStroke")
stroke.Color = T.stroke
stroke.Thickness = 1
stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
stroke.Parent = row
local shadow = Instance.new("UIShadow")
shadow.Offset = UDim2.fromOffset(0, 2)
shadow.BlurRadius = UDim.new(0, 8)
shadow.Transparency = 0.7
shadow.Spread = UDim2.fromOffset(0, 0)
shadow.ShowBehindParent = false
shadow.Parent = row
```

Other hosts: use the same tokens. If the host cannot blur, approximate elevation with two faint offset copies of the rounded rect or a 9-slice shadow image. If it cannot round rectangles (some Drawing libraries), use opaque square corners or an opaque rounded-rect image rather than overlapping transparent shapes.

Finish with the Definition of Done in `rus-core.md`.
