---
name: rus-roblox
description: Roblox Studio and Player UI with current APIs - ScreenGui and safe areas, LocalScript placement, universal styling (StyleSheet/StyleRule/StyleLink/StyleDerive/StyleQuery tokens and themes), UICorner/UIStroke/UIShadow/UIGradient, UIListLayout flex and UIFlexItem, CanvasGroup, UIDragDetector, FontFace, Input Action System, GuiService accessibility preferences, device emulator testing, and the instance recipes for every control.
---

# Roblox

## Structure
- UI runs on the client only. Put one bootstrap `LocalScript` in `StarterPlayerScripts` (or a `Script` with `RunContext = Client`) that requires one UI module from `ReplicatedStorage`; never build UI from the server.
- Create `ScreenGui` under the local player's `PlayerGui` at runtime, or place it in `StarterGui` when it is static. Persistent menus: `ResetOnSpawn = false` (it resets if placed under a `Folder` in `StarterGui`). Use `ScreenGui.Enabled` to show and hide whole interfaces instead of destroying them.
- One window per `ScreenGui` layer. Overlays (modal, tooltip, notification, dragged popup) live in a layer with a higher `DisplayOrder` or later sibling order than the base window.

```lua
local player = game:GetService("Players").LocalPlayer
local gui = Instance.new("ScreenGui")
gui.Name = "Settings"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
gui.DisplayOrder = 10
gui.Parent = player:WaitForChild("PlayerGui")
```

## ScreenGui properties that decide whether UI works on devices
| Property | Use |
|---|---|
| `ScreenInsets` | `CoreUISafeInsets` (default) for interactive UI: keeps content clear of the top bar and cutouts. `DeviceSafeInsets` for full-screen backdrops that may extend under the top bar. `TopbarSafeInsets` / `None` only for special layouts; confirm the resulting rect with `GuiService:GetInsetArea(Enum.ScreenInsets.*)` before relying on it. |
| `SafeAreaCompatibility` | `None` normally; `FullscreenExtension` only when you deliberately extend into notches/cutout areas. |
| `ClipToDeviceSafeArea` | Clips content to the device safe area; use with full-screen backgrounds you do not want in cutouts. |
| `IgnoreGuiInset` | Legacy. Prefer `ScreenInsets`; if kept, add the top bar height manually. |
| `ResetOnSpawn` | `false` for menus and settings that must survive respawn. |
| `DisplayOrder` | Layering between ScreenGuis (modal/overlay above base). |
| `ZIndexBehavior` | `Sibling` (children by `ZIndex`, then sibling order). Do not mix modes in one UI. |

Query insets and screen class from code: `GuiService:GetInsetArea(Enum.ScreenInsets.CoreUISafeInsets)`, `GuiService.TopbarInset`, `GuiService.ViewportDisplaySize` (`Small` / `Medium` / `Large`). Keep interactive controls out of the bottom corners where touch movement and jump buttons sit, and out of the top bar area. `GuiService.TouchControlsEnabled = false` only if you replace the default touch controls.

## Styling with tokens (current styling system)
Roblox now has CSS-like styling: `StyleSheet` holds tokens as attributes and rules; `StyleDerive` derives a theme sheet from a token sheet; `StyleLink` applies one sheet to a `ScreenGui` tree; `StyleRule` applies properties to matching instances; `StyleQuery` and built-in queries handle size, input type and reduced motion. Only one `StyleSheet` (via `StyleLink`) can apply to a tree.

```lua
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local sheet = Instance.new("StyleSheet")
sheet.Name = "Tokens"
sheet.Parent = ReplicatedStorage
sheet:SetAttribute("Bg", Color3.fromHex("0F1115"))
sheet:SetAttribute("Surface", Color3.fromHex("191C23"))
sheet:SetAttribute("Hover", Color3.fromHex("222631"))
sheet:SetAttribute("Text", Color3.fromHex("F2F4F8"))
sheet:SetAttribute("Accent", Color3.fromHex("4666E8"))
sheet:SetAttribute("OnAccent", Color3.fromHex("FFFFFF"))
sheet:SetAttribute("Radius", UDim.new(0, 8))
sheet:SetAttribute("HoverMotion", TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out))

local design = Instance.new("StyleSheet")
design.Name = "Design"
local derive = Instance.new("StyleDerive")
derive.StyleSheet = sheet
derive.Parent = design
local link = Instance.new("StyleLink")
link.StyleSheet = design
link.Parent = gui

local button = Instance.new("StyleRule")
button.Selector = ".Button" -- CollectionService tag selector
button.Parent = design
button:SetProperties({
	BackgroundColor3 = "$Surface",
	TextColor3 = "$Text",
	BorderSizePixel = 0,
})
button:SetPropertyTransition("BackgroundColor3", "$HoverMotion")

local hover = Instance.new("StyleRule")
hover.Selector = ":Hover" -- state selector (also :Press, :NonInteractable)
hover.Parent = button -- nested: merged with ".Button"
hover:SetProperty("BackgroundColor3", "$Hover")
```
- Selectors: class (`TextButton`), tag (`.Button` with `CollectionService:AddTag`), name (`#MenuFrame`), child (`>`), descendant (`>>`), list (`,`), state (`:Hover`, `:Press`, `:NonInteractable`), pseudo-instances (`Frame.Tag::UICorner`, `::UIListLayout`, `::UIStroke`), queries with `@`.
- Style queries: `@ViewportDisplaySizeSmall/Medium/Large`, `@PreferredInputTouch`, `@PreferredInputKeyboardAndMouse`, `@PreferredInputGamepad`, `@ReducedMotionEnabledTrue/False`, and custom ones: a `StyleQuery` named `Wide` with `SetConditions({ MinSize = Vector2.new(400, 0), MaxSize = ... })` selected as `::StyleQuery #Wide`; rules then use `@Wide ...`.
- Tokens are referenced with `$Name` from a `StyleRule` property or transition. Swap sizes, paddings and motion durations through queries instead of device checks in code.
- If the project is a small script and styling objects are overkill, use one theme table in Luau with the same semantic token names. Never scatter colors or radii through the code.
- In Studio, properties driven by styling show a warning marker; a value overridden on one instance is bold. Do not override styled properties per instance unless that instance is intentionally special.

## Building blocks (current)
| Need | Use | Notes |
|---|---|---|
| Rounded corners | `UICorner` (`CornerRadius`, per-corner radii) | `CornerRadius = UDim.new(0, 8)`; scale radius above 0.5 makes a pill. |
| Borders | `UIStroke` (`ApplyStrokeMode = Border`, `Color`, `Thickness`, `Transparency`, `BorderStrokePosition`, `BorderOffset`, `LineJoinMode`) | On text it outlines glyphs (Contextual) or the bounds (Border). Do not tween `Thickness` on text. |
| Shadows | `UIShadow` (`Offset` UDim2, `BlurRadius` UDim, `Spread` UDim2, `Transparency`, `Color`, `ShowBehindParent`, `Mode` Shape/Text, `ZIndex`) | Follows `UICorner` and `Rotation`; no textures or Path2D; do not put one on every row. |
| Gradients | `UIGradient` (Linear/Radial/Elliptical/Conical, `Offset`, `Rotation`, `Scale`, `TileMode` Clamp/Repeat/Mirror) | Subtle; a stroke can have its own gradient child. |
| Padding | `UIPadding` | On a TextLabel/TextButton it pads the text too. |
| Lists / flex | `UIListLayout` (`FillDirection`, `Padding`, `Wraps`, `HorizontalFlex` / `VerticalFlex`, `ItemLineAlignment`) + `UIFlexItem` (`FlexMode`, `GrowRatio`, `ShrinkRatio`) on a single item | Flex has a small cost on resize/dynamic changes; `UIGridLayout` is better when cells must align both ways. |
| Grid / table / pages | `UIGridLayout`, `UITableLayout`, `UIPageLayout` | Prefer visibility toggling for tabs that keep page state. |
| Group clipping / fades | `CanvasGroup` (`GroupTransparency`, `GroupColor3`) | The way to clip children to rounded corners; it costs an off-screen texture, so use sparingly and do not stack them. |
| Scaling and limits | `UIScale` (clamp 0.75-1.5), `UISizeConstraint`, `UITextSizeConstraint`, `UIAspectRatioConstraint` | `TextScaled` ignores the player's text size setting; prefer fixed sizes + constraints. |
| Scrolling | `ScrollingFrame` (`AutomaticCanvasSize = Y`, `CanvasSize`, `ScrollBarThickness`, `ScrollingDirection`) | For long lists set `CanvasSize` yourself and pool rows; `AutomaticCanvasSize` recalculates layout, which is fine for a settings list. |
| Fonts | `FontFace = Font.fromEnum(Enum.Font.BuilderSansMedium)` (or `Font.fromName("BuilderSans", Enum.FontWeight.Bold)`, `Font.new`, `Font.fromId`) | BuilderSans is the default family; the legacy `Font` property/assignment is old. Use regular/medium for labels and controls, bold for titles. |
| Text fit | `TextTruncate = Enum.TextTruncate.AtEnd`, `TextWrapped = true` + `AutomaticSize`, `MaxVisibleGraphemes` for typewriter reveal | `TextService:GetTextBoundsAsync` is async (yield) and honors the text size setting; cache results, call from a spawned task. |
| Rich text | `RichText = true` | Escape `<`, `>`, `&` in user-provided text; never let user text inject tags. |
| Buttons | `GuiButton.Activated` (mouse/tap/gamepad A), `SecondaryActivated` (right click / long press) | `AutoButtonColor = false` and draw your own hover/press from tokens. Do not rely on `MouseButton1Click` for cross-platform. |
| Drag | `UIDragDetector` or pointer capture (`UserInputService.InputChanged/InputEnded`) | See below. |
| Hotkeys | Input Action System (`InputContext`, `InputAction`, `InputBinding`, `InputActionLabel`) or one shared `UserInputService.InputBegan` | See below. |
| Gamepad/keyboard selection | `Selectable`, `SelectionOrder`, `NextSelectionUp/Down/Left/Right`, `GuiService.SelectedObject`, `SelectionImageObject` | Every interactive row is selectable with a visible focus style. |

`Interactable = false` disables a GuiObject (its `GuiState` becomes `NonInteractable` and style `:NonInteractable` can dim it); it also stops `Activated` and input. Frames and other non-button objects need `Active = true` (or a `TextButton`) to receive `InputBegan`; use a button row when the whole row is clickable. `InputSink` (`None`, `Activate`, `All`) and `GuiState` (`Idle`, `Hover`, `Press`, `NonInteractable`) are the newer input-sinking and state properties; prefer `Interactable` for disabling controls.

## Dragging, sliders and windows
- Prefer `UIDragDetector` for any direct manipulation: put it under the dragged `GuiObject`, set `DragStyle` (`TranslateLine` for sliders, `TranslatePlane` for windows, `Rotate` for dials, `Scriptable` for custom motion), `ResponseStyle` (`Offset`, `Scale`, `CustomOffset`, `CustomScale`), `BoundingUI` (limit inside a container), `DragAxis`, `MinDragTranslation` / `MaxDragTranslation`, and `AddConstraintFunction(priority, fn)` for snapping. Events: `DragStart`, `DragContinue`, `DragEnd`; read `DragUDim2` / `DragRotation`.
- UIDragDetector works in Studio edit and play mode, except while the Select/Move/Scale/Rotate tools or some plugins are active. Verify drags in play mode.
- Slider recipe: a `UIDragDetector` with `DragStyle = TranslateLine`, `ResponseStyle = CustomScale` (so you keep the value snapped and update the fill/knob yourself), `DragAxis = Vector2.new(1, 0)`, or the classic pointer-capture handler: on `hit.InputBegan` store the exact input; move and end on `UserInputService.InputChanged/InputEnded`; end on the matching `UserInputType`/input; restore scrolling on release. Click-to-jump and keyboard steps still need code.
- Window recipe: drag only from the title bar; keep at least 48 px of the title bar on screen and clamp again when `workspace.CurrentCamera.ViewportSize` changes; raise `DisplayOrder` / sibling order on press; the body is a `ScrollingFrame` and the header/footer are outside it.
- When pointer capture is used, one active drag per window; a second finger must not steal the drag; release capture on window close/minimize and when `GuiService.MenuIsOpen`.

## Input Action System for bindings and hints
- Create a `Folder` named `Inputs` in `ReplicatedStorage` with `InputContext` instances (for example `PlayContext`, `MenuContext`). An `InputContext` holds related `InputAction`s; `Enabled` toggles them, `Priority` decides which wins, `Sink = true` consumes its bound keys so lower-priority contexts never see them.
- An `InputAction` is an intent (`Sprint`, `Reload`) with `Type` (`Bool`, `Direction1D`, `Direction2D`, `Direction3D`, `ViewportPosition`). Add child `InputBinding`s with `KeyCode` (keyboard/mouse/gamepad) and `UIButton` (a touch button on a ScreenGui). Events: `Pressed`, `Released` (Bool), `StateChanged` (all types). Give every action keyboard, gamepad and touch bindings.
- `PreferredBinding` reports the binding that matches the player's current device; `InputActionLabel` (set its `InputAction` and style its text/image tokens) displays the correct key name or image for keyboard, gamepad or touch automatically. Use it instead of hardcoding "Press E"; for manual hints use `UserInputService:GetStringForKeyCode()` / `GetImageForKeyCode()`.
- UI hotkeys inside your own window can use the same Input Action System or one shared `UserInputService.InputBegan` handler. Always ignore keys while `UserInputService:GetFocusedTextBox() ~= nil`, while `GuiService.MenuIsOpen`, and when `processed` is true. Escape goes to keybind listening first, then the focused TextBox, then the open popup, then the modal.
- `ContextActionService` is the older binding API; prefer the Input Action System for new work.

## Accessibility preferences (Roblox Settings)
- Contrast: body text 4.5:1, large text/icons 3:1; states must use more than color (check, bar, position, weight).
- Reduced motion: `GuiService.ReducedMotionEnabled`. Set tween time to 0 or fade only; test with it on (`rus-motion.md`).
- Preferred transparency: `GuiService.PreferredTransparency` is 1 for the default and 0 for fully opaque. Multiply `BackgroundTransparency` of surfaces by it (and listen to `GetPropertyChangedSignal("PreferredTransparency")`):

```lua
local GuiService = game:GetService("GuiService")
local surfaces = { panel, row } -- every surface with BackgroundTransparency
for _, object in ipairs(surfaces) do
	object:SetAttribute("BaseTransparency", object.BackgroundTransparency)
end
local function applyTransparency()
	for _, object in ipairs(surfaces) do
		local base = object:GetAttribute("BaseTransparency") or 0
		object.BackgroundTransparency = base * GuiService.PreferredTransparency
	end
end
GuiService:GetPropertyChangedSignal("PreferredTransparency"):Connect(applyTransparency)
applyTransparency()
```
- Preferred text size: `GuiService.PreferredTextSize` changes how text renders. `UITextSizeConstraint` clamps text between min and max regardless of the setting; `TextScaled` does NOT follow the setting; `AutomaticSize` and `TextWrapped` expand with it; `TextService:GetTextSize` / `GetTextBoundsAsync` honor it. Prefer fixed sizes plus constraints and wrapped/auto-sized labels over `TextScaled`.
- Gamepad: `GuiService.GuiNavigationEnabled = true`, `Selectable` on every control, a focus style (`SelectionImageObject` or `SelectionGained`/`SelectionLost`), initial focus when a window opens, focus restored when it closes.
- Sound is not the only feedback: pair sounds with visual state.
- Test in Studio: device emulator (small phone, notched device, tablet, TV), controller emulator, and Roblox Settings -> Reduce Motion / Text Size / Background Transparency.

## Studio verification
- Play (F5) in Studio. Use the Device Emulator for 360 x 640 portrait, 640 x 360 landscape, 768 x 1024, 1280 x 720, 1920 x 1080, and a TV/4K class; rotate; toggle the notched-device emulation.
- Use the Controller Emulator for gamepad focus and activation; use the client screenshot from the emulator for reference comparison.
- Check the Output window for errors and warnings; use MicroProfiler/Statistics for idle script cost (`rus-performance.md`).
- There is no reliable automated UI test in Studio from a script alone: if you cannot run Studio, say so; do not claim a control was tested. Logic can be verified with a small Luau test/mock outside Studio (state, clamping, config), but layout, input and visuals need Studio.

## Common mistakes
- UI created on the server, or a ScreenGui not parented to `PlayerGui`.
- `ResetOnSpawn = true` (default) wiping menu state on respawn.
- `ClipsDescendants` assumed to clip to `UICorner` rounded corners (it does not; use `CanvasGroup`).
- Relying on `MouseButton1Click`/`MouseButton1Down` (misses keyboard and gamepad activation) instead of `Activated`, or on `Draggable`/`TweenPosition`/`TweenSize` (deprecated; use `UIDragDetector`/`TweenService`).
- `Active = true` on whole panels swallowing clicks, or forgetting it on a Frame that must receive pointer input.
- Scattered raw colors, mixed fonts, legacy `Enum.Font` assignments, `TextScaled` as the layout strategy.
- One `UserInputService` connection per row or per control; `FindFirstChild` inside loops; rows created per scroll frame.
- Forgetting that the Roblox top bar, chat and leaderboard occupy the top of the screen and the movement controls occupy the bottom corners.

Finish with the Definition of Done in `rus-core.md`.
