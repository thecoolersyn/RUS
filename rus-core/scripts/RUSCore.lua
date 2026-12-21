-- RUSCore: portable UI logic. Lua 5.1, LuaJIT, 5.4 and Luau. No engine calls.
local Core = {}

function Core.clamp(v, lo, hi)
	if v < lo then return lo elseif v > hi then return hi end
	return v
end

function Core.snap(v, min, max, step)
	if v >= max then return max end
	if step and step > 0 then
		v = min + math.floor((v - min) / step + 0.5) * step
		v = tonumber(string.format("%.10g", v))
	end
	return Core.clamp(v, min, max)
end

function Core.toAlpha(v, min, max)
	if max == min then return 0 end
	return Core.clamp((v - min) / (max - min), 0, 1)
end

function Core.fromAlpha(a, min, max, step)
	return Core.snap(min + (max - min) * Core.clamp(a, 0, 1), min, max, step)
end

-- Value holder. Fires only on real change; one failing callback never breaks the rest.
function Core.state(initial, onError)
	local self, value, listeners = {}, initial, {}
	onError = onError or print
	function self:Get() return value end
	function self:Set(new, silent)
		if new == value then return false end
		value = new
		if not silent then
			local snapshot = {}
			for i = 1, #listeners do snapshot[i] = listeners[i] end
			for i = 1, #snapshot do
				local ok, err = pcall(snapshot[i], new)
				if not ok then onError("RUS callback error: " .. tostring(err)) end
			end
		end
		return true
	end
	function self:OnChanged(fn)
		listeners[#listeners + 1] = fn
		return function()
			for i = #listeners, 1, -1 do
				if listeners[i] == fn then table.remove(listeners, i) end
			end
		end
	end
	return self
end

return Core
