import json
import os
import random
import subprocess
from pathlib import Path


def main():
    home = Path.home()
    data = Path(os.environ.get("XDG_DATA_HOME") or home / ".local/share")
    state = Path(os.environ.get("XDG_STATE_HOME") or home / ".local/state")
    try:
        config = json.loads((data / "end4pC/config.json").read_text())
        folder = Path(config.get("wallpaperDir") or "~/Pictures/Wallpapers").expanduser().resolve()
        current_file = state / "end4pC/wallpaper.txt"
        lines = current_file.read_text().splitlines() if current_file.is_file() else []
        current = Path(lines[0]).expanduser().resolve() if lines and lines[0] else None
        active_folder = current.parent if current and current.is_relative_to(folder) else folder
        for directory in dict.fromkeys((active_folder, folder)):
            choices = [
                path for path in directory.iterdir()
                if not path.name.startswith(".")
                and path.suffix.lower() in {".jpg", ".jpeg", ".png", ".webp"}
                and "\n" not in path.name
                and path.is_file() and path.resolve() != current
            ]
            if choices:
                launcher = home / ".local/bin/end4pC"
                # end4pC forwards only its first argument to the running shell.
                return subprocess.run([str(launcher), f"applytheme {random.choice(choices)}"]).returncode
    except (OSError, ValueError) as error:
        raise SystemExit(f"Wallpaper shuffle: {error}") from error
    raise SystemExit("Wallpaper shuffle: no other images in the wallpaper folder")


if __name__ == "__main__":
    raise SystemExit(main())
