-- Let GTK Wayland windows use Hyprland's shared blur when they send no blur region.
hl.env("GDK_WAYLAND_DISABLE", "ext_background_effect_manager_v1")

for _, item in ipairs({
	{ "QT_IM_MODULE", "fcitx" },
	{ "XMODIFIERS", "@im=fcitx" },
	{ "SDL_IM_MODULE", "fcitx" },
	{ "GLFW_IM_MODULE", "ibus" },
	{ "INPUT_METHOD", "fcitx" },
	{ "EDITOR", "nvim" },
}) do
	hl.env(item[1], item[2])
end

-- hl.config({ ecosystem = { enforce_permissions = true }})

hl.permission({ binary = "fcitx5-lotus-server", type = "keyboard", mode = "allow" })
