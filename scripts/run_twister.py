#!/usr/bin/env python3

import os
import subprocess
import sys

APP_BASEDIR = "/home/user/workspace/proj_name_1234"
TEST_DIR = f"{APP_BASEDIR}/app/src/modules"
DEFAULT_TWISTER_CMD = ["west", "twister", "--clobber-output", "--enable-lsan", "--enable-asan", "--enable-ubsan", "-p", "native_sim", "--outdir", f"{APP_BASEDIR}/twister-out"]

def list_tests():
    """Finds test suite directories inside `tests/`, where a testcase.yaml file exists."""
    if not os.path.exists(TEST_DIR):
        print(f"Error: Tests directory '{TEST_DIR}' not found.")
        sys.exit(1)

    test_dirs = []
    for root, dirs, _ in os.walk(TEST_DIR):
        for d in dirs:
            test_path = os.path.join(root, d)
            if "testcase.yaml" in os.listdir(test_path):  # Only add if testcase.yaml exists
                relative_path = os.path.relpath(test_path, TEST_DIR)
                test_dirs.append(relative_path)

    if not test_dirs:
        print("No valid test suites found (no testcase.yaml files). Running full tests directory.")
        return None  # Returning None means "run full tests/ folder"

    return test_dirs


def prompt_user_choice(choices, prompt_text):
    """Prompts the user to select one or more options from a list, or defaults to all."""
    print(prompt_text)
    for i, choice in enumerate(choices, start=1):
        print(f"{i}) {choice}")

    selection = input("Enter number(s) (comma-separated) or press Enter to run all tests: ").strip()

    if not selection:
        return None  # If no input, return None to indicate "run full tests/"

    try:
        selected_indexes = [int(idx) - 1 for idx in selection.split(",")]
        selected_items = [choices[i] for i in selected_indexes if 0 <= i < len(choices)]
        if not selected_items:
            raise ValueError("Invalid selection")
        return selected_items
    except ValueError:
        print("Invalid input. Please enter valid numbers separated by commas.")
        sys.exit(1)


def main():
    """Runs twister with user-configured options."""
    test_dirs = list_tests()

    # Step 1: Ask which tests to run
    selected_tests = prompt_user_choice(
        test_dirs, "Select test(s) to run:"
    )

    # Step 2: Ask about coverage
    enable_coverage = input("Enable coverage? (y/N): ").strip().lower() == 'y'
    coverage_flags = ["--coverage", "--coverage-basedir", f"{APP_BASEDIR}/app/src"] if enable_coverage else []

    # Step 3: Construct and run the twister command
    if selected_tests is None:
        # If the user pressed Enter, run the entire "tests/" folder
        twister_cmd = DEFAULT_TWISTER_CMD + ["-T", TEST_DIR] + coverage_flags
    else:
        # Run only selected test directories
        test_paths = [os.path.join(TEST_DIR, test) for test in selected_tests]
        twister_cmd = DEFAULT_TWISTER_CMD + ["-T"] + test_paths + coverage_flags

    print(f"Running: {' '.join(twister_cmd)}")

    try:
        subprocess.run(twister_cmd, check=True)
    except subprocess.CalledProcessError as e:
        print(f"Error: Twister failed with exit code {e.returncode}")
        sys.exit(1)


if __name__ == "__main__":
    main()
