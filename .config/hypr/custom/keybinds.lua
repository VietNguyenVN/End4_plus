-- Shortcuts live in keybinds.tsv. These rules keep the fullscreen app
-- behavior independent of the keys assigned in Tools > Keybinds.
for _, class in ipairs({ "neo", "unimatrix", "vis", "fetch" }) do
	hl.window_rule({ match = { class = class }, fullscreen = true })
end
