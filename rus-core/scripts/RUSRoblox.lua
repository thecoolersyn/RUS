-- RUSRoblox: Window, Button, Toggle, Slider, Dropdown, Textbox, Keybind.
-- Usage: local UI = require(RUSRoblox)(require(RUSCore))
return function(Core)
	local UIS = game:GetService("UserInputService")
	local Tween = game:GetService("TweenService")

	local UI = {}
	UI.Theme = {
		bg = Color3.fromRGB(20, 21, 26), surface = Color3.fromRGB(32, 34, 42),
		text = Color3.fromRGB(235, 236, 240), accent = Color3.fromRGB(96, 130, 255),
		stroke = Color3.fromRGB(56, 59, 72), radius = 8, font = Enum.Font.GothamMedium,
	}

	local function new(class, props, parent)
		local o = Instance.new(class)
		for k, v in pairs(props) do o[k] = v end
		o.Parent = parent
		return o
	end
	local function corner(o, r) new("UICorner", { CornerRadius = UDim.new(0, r or UI.Theme.radius) }, o) end
	local function stroke(o)
		new("UIStroke", { Color = UI.Theme.stroke, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, o)
	end
	local function tween(o, goal) Tween:Create(o, TweenInfo.new(0.15, Enum.EasingStyle.Quad), goal):Play() end
	local function isPress(i)
		return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch
	end

	function UI.Window(parent, title)
		local T = UI.Theme
		local conns = {}
		local function connect(signal, fn)
			local c = signal:Connect(fn)
			conns[#conns + 1] = c
			return c
		end
		-- One drag at a time, tracked by the exact input so two fingers cannot fight.
		local active
		connect(UIS.InputChanged, function(i)
			if not active then return end
			local mouse = active.input.UserInputType == Enum.UserInputType.MouseButton1
				and i.UserInputType == Enum.UserInputType.MouseMovement
			if mouse or i == active.input then active.move(i.Position) end
		end)
		connect(UIS.InputEnded, function(i)
			if active and (i == active.input or i.UserInputType == active.input.UserInputType
				and i.UserInputType == Enum.UserInputType.MouseButton1) then
				local done = active.done
				active = nil
				if done then done() end
			end
		end)

		local gui = new("ScreenGui", { Name = "RUS", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, parent)
		local root = new("Frame", { Size = UDim2.fromOffset(320, 380), Position = UDim2.new(0.5, -160, 0.5, -190), BackgroundColor3 = T.bg, BorderSizePixel = 0 }, gui)
		corner(root, 12); stroke(root)
		local bar = new("TextLabel", { Size = UDim2.new(1, 0, 0, 40), BackgroundTransparency = 1, Text = title, TextColor3 = T.text, Font = T.font, TextSize = 16, Active = true }, root)
		local list = new("ScrollingFrame", { Position = UDim2.fromOffset(8, 40), Size = UDim2.new(1, -16, 1, -48), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y }, root)
		new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, list)
		new("UIPadding", { PaddingLeft = UDim.new(0, 2), PaddingRight = UDim.new(0, 6), PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 2) }, list)

		connect(bar.InputBegan, function(i)
			if not isPress(i) or active then return end
			local start, from = i.Position, root.Position
			active = { input = i, move = function(p)
				local d = p - start
				root.Position = UDim2.new(from.X.Scale, from.X.Offset + d.X, from.Y.Scale, from.Y.Offset + d.Y)
			end }
		end)

		local Window = { Gui = gui }
		local order = 0
		local function row(class, height, props)
			order = order + 1
			props.Size = UDim2.new(1, 0, 0, height)
			props.LayoutOrder = order
			props.BackgroundColor3 = T.surface
			props.BorderSizePixel = 0
			if class ~= "Frame" then
				props.TextColor3, props.Font, props.TextSize = T.text, T.font, 14
			end
			if class == "TextButton" then props.AutoButtonColor = false end
			local o = new(class, props, list)
			corner(o); stroke(o)
			return o
		end
		local function control(state, callback, render)
			state:OnChanged(render)
			if callback then state:OnChanged(function(v) task.spawn(callback, v) end) end
			render(state:Get())
			return state
		end

		function Window:Button(text, callback)
			local b = row("TextButton", 36, { Text = text })
			connect(b.Activated, function() if callback then task.spawn(callback) end end)
			return b
		end

		function Window:Toggle(text, default, callback)
			local state = Core.state(default == true, warn)
			local b = row("TextButton", 36, { Text = text })
			local pill = new("Frame", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(34, 18), BorderSizePixel = 0 }, b)
			corner(pill, 9)
			local knob = new("Frame", { Size = UDim2.fromOffset(14, 14), BackgroundColor3 = T.text, BorderSizePixel = 0 }, pill)
			corner(knob, 7)
			connect(b.Activated, function() state:Set(not state:Get()) end)
			return control(state, callback, function(v)
				tween(pill, { BackgroundColor3 = v and T.accent or T.stroke })
				tween(knob, { Position = UDim2.fromOffset(v and 18 or 2, 2) })
			end)
		end

		-- opts: min, max, step, default, callback (live), released (once, on let go)
		function Window:Slider(text, opts)
			local min, max, step = opts.min or 0, opts.max or 100, opts.step or 1
			local state = Core.state(Core.snap(opts.default or min, min, max, step), warn)
			local f = row("Frame", 48, {})
			local label = new("TextLabel", { Position = UDim2.fromOffset(10, 4), Size = UDim2.new(1, -20, 0, 20), BackgroundTransparency = 1, TextColor3 = T.text, Font = T.font, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left }, f)
			local hit = new("TextButton", { Position = UDim2.fromOffset(10, 24), Size = UDim2.new(1, -20, 0, 20), BackgroundTransparency = 1, Text = "" }, f)
			local track = new("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.new(1, 0, 0, 6), BackgroundColor3 = T.stroke, BorderSizePixel = 0 }, hit)
			corner(track, 3)
			local fill = new("Frame", { BackgroundColor3 = T.accent, BorderSizePixel = 0 }, track)
			corner(fill, 3)
			local function move(p)
				local a = (p.X - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1)
				state:Set(Core.fromAlpha(a, min, max, step))
			end
			connect(hit.InputBegan, function(i)
				if not isPress(i) or active then return end
				list.ScrollingEnabled = false
				active = { input = i, move = move, done = function()
					list.ScrollingEnabled = true
					if opts.released then task.spawn(opts.released, state:Get()) end
				end }
				move(i.Position)
			end)
			return control(state, opts.callback, function(v)
				label.Text = text .. ": " .. tostring(v)
				fill.Size = UDim2.fromScale(Core.toAlpha(v, min, max), 1)
			end)
		end

		-- Expands inline, so it is never clipped or hidden behind other rows.
		function Window:Dropdown(text, options, default, callback)
			local state = Core.state(default or options[1], warn)
			local head = row("TextButton", 36, {})
			local panel = row("Frame", 0, { Visible = false, AutomaticSize = Enum.AutomaticSize.Y })
			new("UIListLayout", {}, panel)
			for _, option in ipairs(options) do
				local b = new("TextButton", { Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1, Text = tostring(option), TextColor3 = T.text, Font = T.font, TextSize = 13 }, panel)
				connect(b.Activated, function() panel.Visible = false; state:Set(option) end)
			end
			connect(head.Activated, function() panel.Visible = not panel.Visible end)
			return control(state, callback, function(v) head.Text = text .. ": " .. tostring(v) end)
		end

		function Window:Textbox(placeholder, callback)
			local state = Core.state("", warn)
			local box = row("TextBox", 36, { Text = "", PlaceholderText = placeholder, ClearTextOnFocus = false })
			connect(box.FocusLost, function() state:Set(box.Text) end)
			return control(state, callback, function(v) box.Text = v end)
		end

		-- callback fires when the bound key is pressed; Escape cancels rebinding.
		function Window:Keybind(text, default, callback)
			local state = Core.state(default, warn)
			local listening = false
			local b = row("TextButton", 36, {})
			local function render(v) b.Text = text .. ": " .. (listening and "..." or v.Name) end
			connect(b.Activated, function() listening = true; render(state:Get()) end)
			connect(UIS.InputBegan, function(i, processed)
				if i.UserInputType ~= Enum.UserInputType.Keyboard then return end
				if listening then
					listening = false
					if i.KeyCode ~= Enum.KeyCode.Escape then state:Set(i.KeyCode) end
					render(state:Get())
				elseif not processed and i.KeyCode == state:Get() and callback then
					task.spawn(callback)
				end
			end)
			return control(state, nil, render)
		end

		function Window:Destroy()
			active = nil
			for _, c in ipairs(conns) do c:Disconnect() end
			gui:Destroy()
		end

		return Window
	end

	return UI
end
