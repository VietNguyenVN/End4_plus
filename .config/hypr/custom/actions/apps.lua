-- App actions return callbacks for key registration.
local pointer = require("custom.actions.pointer")
local pending_overlay

local function toggle_special_app(opts)
	local workspace = opts.workspace
	local special_name = workspace:gsub("^special:", "")
	local class_fragment = opts.class:lower()

	local function matches(win)
		return win.class and win.class:lower():find(class_fragment, 1, true)
	end

	local function is_visible()
		local active_special = hl.get_active_special_workspace()
		return active_special and active_special.name == workspace
	end

	local function show_and_focus(win)
		if not win.workspace or win.workspace.name ~= workspace then
			hl.dispatch(hl.dsp.window.move({ window = win, workspace = workspace, follow = false }))
		end
		if not is_visible() then
			hl.dispatch(hl.dsp.workspace.toggle_special(special_name))
		end
		if is_visible() then
			hl.dispatch(hl.dsp.focus({ window = win }))
			pointer.center_after_navigation()
		end
	end

	hl.on("window.open", function(win)
		local request = pending_overlay
		if not request or request.workspace ~= workspace or not matches(win) then return end
		pending_overlay = nil
		show_and_focus(win)
	end)

	return function()
		local was_pending = pending_overlay and pending_overlay.workspace == workspace
		pending_overlay = nil
		if is_visible() then
			hl.dispatch(hl.dsp.workspace.toggle_special(special_name))
			return
		end
		if was_pending then return end

		for _, win in ipairs(hl.get_windows()) do
			if matches(win) then
				show_and_focus(win)
				return
			end
		end

		local request = { workspace = workspace }
		pending_overlay = request
		hl.timer(function()
			if pending_overlay == request then pending_overlay = nil end
		end, { timeout = 15000, type = "oneshot" })
		hl.exec_cmd(opts.command, { workspace = workspace })
	end
end

-- Spawn a fullscreen terminal app in a special workspace, toggling on repeat.
local function toggle_special_term(ws_full, title, command)
	return function()
		local ws_name = ws_full:gsub("^special:", "")

		local active_special = hl.get_active_special_workspace()
		if active_special and active_special.name == ws_full then
			hl.dispatch(hl.dsp.workspace.toggle_special(ws_name))
			return
		end

		local found = false
		for _, win in ipairs(hl.get_windows()) do
			if win.title == title then
				found = true
				break
			end
		end

		if not found then
			hl.exec_cmd(command, { workspace = ws_full })
		end

		hl.dispatch(hl.dsp.workspace.toggle_special(ws_name))
	end
end

-- Focus an existing matching app/window, switching to its workspace, or launch if none exists
local function focus_or_launch(classes, command)
	return function()
		for _, win in ipairs(hl.get_windows()) do
			local class = (win.class or ""):lower()
			if classes[class] then
				hl.dispatch(hl.dsp.focus({ window = win }))
				return
			end
		end

		hl.exec_cmd(command)
	end
end

-- Same thing, but separating zen-browser normal vs private sessions
local function focus_or_launch_zen(private)
	return function()
		for _, win in ipairs(hl.get_windows()) do
			local class = (win.class or ""):lower()
			local title = (win.title or ""):lower()
			local is_zen = class == "zen" or class == "zen-browser"
			local is_private = title:find("private browsing", 1, true) ~= nil

			if is_zen and is_private == private then
				hl.dispatch(hl.dsp.focus({ window = win }))
				return
			end
		end

		hl.exec_cmd(private and "zen-browser --private-window" or "zen-browser --new-window")
	end
end

-- Hyprland may reap the child before pipe:close(), so read pgrep's status
-- through stdout. Exit 1 means no match; other nonzero values mean failure.
local function toggle_fcitx5()
	local process = assert(io.popen('pgrep -x fcitx5 >/dev/null; printf "%s" "$?"', "r"))
	local status = tonumber(process:read("*a"))
	process:close()
	if status == 0 then
		hl.exec_cmd("pkill -x fcitx5")
	elseif status == 1 then
		hl.exec_cmd("fcitx5 -d")
	else
		hl.notification.create({ text = "Could not check fcitx5 process", duration = 3000, icon = "info" })
	end
end

return {
	toggle_fcitx5 = toggle_fcitx5,
	toggle_special_app = toggle_special_app,
	toggle_special_term = toggle_special_term,
	focus_or_launch = focus_or_launch,
	focus_or_launch_zen = focus_or_launch_zen,
}
