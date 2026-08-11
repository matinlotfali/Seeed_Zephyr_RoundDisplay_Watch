#!/usr/bin/env python3
import argparse
import subprocess
import sys
from pathlib import Path

# Define board-to-runner mapping
BOARD_RUNNERS = {
    "nrf52840dongle": "nrfutil",
    "native_sim": None
}

def main():
    # Argument parsing
    parser = argparse.ArgumentParser(description="Zephyr Build & Flash Script")
    parser.add_argument("board", help="Board name (nrf52840dongle)")
    parser.add_argument("--pristine", choices=["auto", "always", "never"], default="auto",
                        help="Pistine mode: auto, always, never (default: auto)")
    parser.add_argument("--app", default=".",
                        help="Path to the application directory (default: current directory)")
    parser.add_argument("--flash", choices=["true", "false"], default="true",
                        help="Enable or disable flashing (default: true)")
    parser.add_argument("--config", choices=["debug", "release"], default="debug",
                        help="Choose config file: debug or release (default: debug)")
    parser.add_argument("--board-root", default=None,
                        help="Path whose 'boards/' contains the custom board "
                             "(default: the --app path)")


    args = parser.parse_args()
    app_path = Path(args.app)
    build_dir = args.app + "/build"
    conf_file = f"proj_{args.config}.conf"

    # Determine BOARD_ROOT (where boards/ lives)
    board_root = args.board_root or str(app_path.resolve())


    # Determine the appropriate runner
    if args.board not in BOARD_RUNNERS.keys():
        print(f"Error: Unknown board '{args.board}'.")
        sys.exit(1)

    runner = BOARD_RUNNERS.get(args.board)

    # Build the application
    print(f"Building application in '{args.app}' for board '{args.board}' with pristine mode '{args.pristine}' in '{args.config}' build...")

    build_cmd = [
        "west", "build", "-b", args.board,
        "--pristine", args.pristine,
        "-s", args.app,
        "-d", build_dir,
        "--", f"-DCONF_FILE={conf_file}",
        f"-DBOARD_ROOT={board_root}"
    ]

    if subprocess.call(build_cmd) != 0:
        print("Build failed!")
        sys.exit(1)

    # Flash only if enabled
    if args.flash == "true":
        if runner is None:
            print("Flashing is not supported for this board!")
            sys.exit

        # Flash the firmware
        print(f"Erase flash partitions...")
        print(f"Flashing using runner '{runner}'...")
        flash_cmd = ["west", "flash", "--skip-rebuild", "--erase", "-d", build_dir, "--runner", runner]

        if subprocess.call(flash_cmd) != 0:
            print("Flashing failed!")
            sys.exit(1)

    print("Build successful!" + (" Flash successful!" if args.flash == "true" else " (Flashing skipped)"))

if __name__ == "__main__":
    main()
