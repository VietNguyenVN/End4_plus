-- Personal startup commands are managed by end4pC Tools > Autostart.
-- Keep this file so the standard Hyprland loader can require it.

-- Share the GTK blur setting with D-Bus and systemd launched apps.
hl.on("hyprland.start", function ()
	hl.exec_cmd("dbus-update-activation-environment --systemd GDK_WAYLAND_DISABLE")
end)
