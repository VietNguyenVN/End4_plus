# CONFIGURATIONS AND SCRIPTS FOR END4 DOTFILES

This repository contains my Hyprland configurations for End-4 dotfiles.
It includes personalized layout tweaks, keybindings, and various utility scripts.

https://github.com/user-attachments/assets/30a0c640-c588-4359-88b4-2a749bd410b3

## end4pC configurations

- `main` contains the laptop configuration for a single display.
- [`end4pC-PC`](https://github.com/VietNguyenVN/End4_plus/tree/end4pC-PC) contains the desktop configuration for multiple monitors.
- [`end4pC-quickshell-archived`](https://github.com/VietNguyenVN/End4_plus/tree/end4pC-quickshell-archived) preserves the previous Quickshell setup.

Install [end4pC](https://github.com/pctrade/end4pC) and its Hyprland dotfiles first. Back up your existing configuration, then copy the files in `.config/` and `.local/share/end4pC/` into the matching directories in your home folder. Check `.config/hypr/monitors.lua` against your display names before reloading Hyprland.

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
