local layout = require("custom.actions.layout")

local M = {}

local opaque_rule = hl.window_rule({
	name = "visual-effects-opaque",
	match = { class = ".*" },
	opacity = "1 override 1 override 1 override",
	force_rgbx = true,
})
opaque_rule:set_enabled(false)

function M.toggle_visual_effects()
	local enabled = not hl.get_config("decoration.blur.enabled")
	opaque_rule:set_enabled(not enabled)
	hl.config({
		decoration = {
			blur = { enabled = enabled },
			dim_inactive = enabled,
		},
	})
	hl.notification.create({
		text = enabled and "Visual effects: ON" or "Visual effects: OFF",
		duration = 2000,
		icon = "info",
	})
end

function M.toggle_monitor_focus()
	local monitor = hl.get_active_monitor()
	if monitor and (monitor.name == "DP-2" or monitor.name == "HDMI-A-1") then
		local target = monitor.name == "DP-2" and "HDMI-A-1" or "DP-2"
		hl.dispatch(hl.dsp.focus({ monitor = target }))
	end
end

function M.send_to_workspace(number)
	return function()
		local active = hl.get_active_workspace()
		if not active or active.id < 1 then return end
		local target = math.floor((active.id - 1) / 10) * 10 + number
		hl.dispatch(hl.dsp.window.move({ workspace = target, follow = false }))
	end
end

-- These chords have a different action depending on the active layout.
function M.layout_actions(commands)
	local bindings = {}
	for _, command in ipairs(commands) do
		bindings[#bindings + 1] = layout.bind(command[1], command[2])
	end
	return function()
		for _, binding in ipairs(bindings) do
			binding()
		end
	end
end

function M.toggle_scrolling_overview()
	local plugin = hl.plugin and hl.plugin.scrolloverview
	if plugin and type(plugin.overview) == "function" then
		plugin.overview("toggle")
	end
end

return M
