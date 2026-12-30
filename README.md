# CONFIGURATIONS AND SCRIPTS FOR END4 DOTFILES

My Hyprland dotfiles for the end4pC C++ shell, with a custom layout, keybindings, and utility scripts. This branch is for my multi-monitor desktop.

## Desktop showcase

https://github.com/user-attachments/assets/49c4bd63-1e22-40dd-95e0-bc4c3e90a520

## end4pC configurations

- `end4pC-PC` contains the desktop configuration for multiple monitors.
- [`main`](https://github.com/VietNguyenVN/End4_plus/tree/main) contains the laptop configuration for a single display.
- [`end4pC-quickshell-archived`](https://github.com/VietNguyenVN/End4_plus/tree/end4pC-quickshell-archived) preserves the previous Quickshell setup.

### Desktop setup

1. Install [end4pC](https://github.com/pctrade/end4pC) and its Hyprland dotfiles. This branch depends on that base and expects the shell at `~/.config/end4pC`.
2. Back up your dotfiles, then overlay the files under `.config/` onto `~/.config/`. Keep the other files from the end4pC installer.
3. To restore the shell and app preferences, copy the contents of `.local/share/end4pC/` into the shell's data directory. Copy the files under `.local/state/end4pC/` into the shell's state directory to restore the saved wallpaper assignments.

The monitor rules are for my DP-2 and HDMI-A-1 outputs. Adjust them for your hardware before reloading Hyprland.

## Scroll overview

Recorded on the laptop configuration.

https://github.com/user-attachments/assets/30a0c640-c588-4359-88b4-2a749bd410b3

## Meet zscroll — my own Hyprland layout

**Two windows per row, scrolling vertically.** `zscroll` is my custom Lua layout in this setup. Windows follow a Z order: left to right, then down
to the next pair. Each window takes half the width and the full height of the
available work area; focusing another row brings that pair into view.

https://github.com/user-attachments/assets/31f266a7-7e0e-410a-9970-a2afcb36addf

- Navigate between rows with the keyboard or mouse wheel, or click the neighboring
  row peeking through the outer gaps.
- Swap windows directionally; closing or floating a window automatically repacks
  the remaining pairs. An odd final window stays on the left.
- Each workspace remembers its row position, and window groups occupy one slot.

## Features

These configurations extend the original setup with:

- My own `zscroll` layout, alongside scrolling, monocle, dwindle, and master
- Custom window rules
- Personalized keybindings
- (Some) scripts for automation
- Extended .config directory (e.g. nvim)

[NOTE]

This is an EXTREMELY PERSONAL configuration, so expect opinionated choices.

Feel free to adapt anything to your own workflow.

This setup is based on the End-4 Hyprland dotfiles: <https://github.com/end-4/dots-hyprland>
