# 🚀 Zephyr Project Template

![Zephyr](https://img.shields.io/badge/Zephyr-RTOS-blue?style=for-the-badge)
![C](https://img.shields.io/badge/C-00599C?style=for-the-badge&logo=c&logoColor=white)
![Nordic](https://img.shields.io/badge/Nordic-Semi-00A9E0?style=for-the-badge)
![STM32](https://img.shields.io/badge/STM32-03234B?style=for-the-badge&logo=stmicroelectronics&logoColor=white)
![NXP](https://img.shields.io/badge/NXP-Semiconductors-006C93?style=for-the-badge)

---

## 📋 Table of Contents

- [Overview](#-overview)
- [Getting Started](#-getting-started)
- [Supported Hardware](#-supported-hardware)
- [Architecture](#-architecture)
- [Development](#-development)
- [Building](#-building)
- [Testing](#-testing)
- [Development Enviornment](#-development-enviornment)

---

## 🎯 Overview

> **Stop reinventing the wheel. Start shipping products faster.**

This Zephyr Project Template is MistyWest's battle-tested foundation for embedded firmware development. It provides a modular, scalable architecture that eliminates the need to start every project from scratch.

### 1. ✨ Key Features

- 🔧 **Pre-configured hardware platforms** - Ready-to-use configurations for Nordic, STM32, NXP
- 📦 **Modular architecture** - Plug-and-play modules with Zbus communication
- 🧪 **Built-in testing** - Unit tests and CI/CD integration out of the box
- 🐚 **Interactive shell** - Debug and test modules in real-time
- 🔄 **Code reuse** - Leverage previous work to fund new development
- 📝 **Production ready** - Debug/Release configs, DTS bindings, proper error handling

---

## 🚀 Getting Started

The Zephyr Project Template is intended as a starting point for developing new Zephyr projects. To use it, click the **Use this template** button on GitHub and select **Create a new repository**. Name the new project according to the existing project format @ MistyWest, something like **internal_project_name_chipset** works, for example **MIR02B_S32k344**.

![Github Use This Template](doc/assets/githubUseThisTemplate.png)

Clone this repository by selecting all the branches.  In the new repository, you can remove all the branches that do not apply and only keep the branch that is closest to your starting hardware.

### 1. Renaming the Project Template Files

Once the new repository is configured, the first step is to rename the project files and text to match the new project name.  To do this, run the `rename_project.sh` script found under **`tools/`**.

Here we are renaming the new project to **mw01a_os_core**

```bash
./rename_project.sh mw01a_os_core
```

This script updates files, filenames and paths to reflect the new project name.  Once the new project is renamed, open a pull request to update all the remote files with the changes.  This step should be completed before pulling in any other repositories or modules to prevent the script from inadvertently modifying files that are not intended to be modified.

### 2. Initializing the New Project

To initialize the project after renaming, run the `west_setup.sh` script located at the top level of the repository:

```bash
./west_setup.sh
```

This `main` branch project repository will import the `template` module as an example.

---

## 🔌 Supported Hardware

| Platform | Branch | Wireless | Status |
|:---------|:-------|:---------|:------:|
| **Nordic nRF52840** | `nordic/dongle/nrf52840` | BLE 5.0 | ✅ |
| **Nordic nRF5340** | `nordic/devkit/nrf5340` | BLE 5.3/WiFi | ✅ |
| **Nordic nRF54L15** | `nordic/devkit/nrf54l15` | BLE 6.0/WiFi | ✅ |
| **Nordic nRF9151** | `nordic/devkit/nrf9151` | LTE-M/NB-IoT | ✅ |
| **STM32 H563ZI** | `stm/devkit/nucleo_h563zi` | - | ✅ |
| **NXP CANHUBK344** | `nxp/devkit/canhubk344` | CAN FD | ✅ |


> 💡 Each supported hardware branch comes pre-configured with build, flash, and debug capabilities. A template module is also imported via the `west.yaml` file to demonstrate how to add new modules.  This template module is fully functional, includes unit tests and a shell interface, and serves as a reference design for implementing new modules.

---

## 🏭 Architecture

The project is a workspace containing a collection of modules each performing a specific task. These modules can be found under **`project/src/modules`**.

Each module is its own self-contained C project that executes in its own thread, with module-specific headers and source files that are private to that module.  Communication between modules is handled through the Zephyr Zbus publish/subscribe interface rather than exposed headers or APIs. This maintains isolation between modules and enables multiple developers to work on the same project without interference.

### 1. Static Module Configuration

The following diagram outlines how the configuration file configures modules through the overlay and custom DTS bindings at compile time.

<img src="doc/assets/configArchitecture.svg" width="700">

### 2. Dynamic Module Configuration & Control

The following diagram outlines how the **Application** layer configures and controls the modules through Zbus at runtime.

<img src="doc/assets/zbusArchitecture.svg" width="700">

> **Key Design Principle:** Modules communicate exclusively through Zbus pub/sub, ensuring complete isolation and enabling parallel development.

### 3. 📦 Project Structure

The following is a tree format of the Project Template repository:

```bash
📦 project_name/
├── 📱 app/                     # Application layer
│   ├── 🔧 boards/              # Hardware configurations
│   ├── 💻 src/                 # Source code
│   │   ├── 🔗 common/          # Shared utilities
│   │   ├── 📦 modules/         # Feature modules
│   │   └── main.c              # Entry point
│   ├── proj_debug.conf         # Debug configuration
│   └── proj_release.conf       # Release configuration
├── ⚡ west.yml                 # Module management
└── 🔷 zephyr/                  # Zephyr integration
```

This project template contains all the necessary Zephyr RTOS support to build a Zephyr Project.  In its current form, it contains only a single main.c source file, which compiles successfully. The project provides both `debug` and `release` configurations, with `debug` as the default. To maintain this setup, the `proj_debug.conf` and `proj_release.conf` file formats must be preserved.

### 4. 🧩 Module Structure

Each module is a self-contained unit with:

```
📋 template/
├── 📚 doc/             # Documentation
├── ⚙️ drvr/            # Core driver implementation
├── 🔌 dts/             # Device tree bindings
├── 🖥️ host/            # Host-side testing scripts
├── 🐚 shell/           # Interactive CLI commands
├── 🧪 test/            # Unit tests
├── 🔷 zephyr/          # Zephyr integration
├── mainTemplate.c      # Module entry point
├── Kconfig             # Configuration options
├── README.md           # Module documentation
├── CMakeLists.txt      # Build configuration
└── 🔄 rename_module.sh # Quick setup script
```

### 5. 🌳 Zephyr DTS

Each module has a DTS directory to store custom configurations for that module.  This allows the module to be fully
configured through the Device Tree Overlay at compile time.

### 6. 🐚 Zephyr Shell

To interact with a module through the Zephyr Shell, open a serial console connection to your devkit and press **Tab** to view available commands.

```bash
uart:~$
  clear     device    devmem    help      history   kernel    log
  rem       resize    retval    rtc       shell     template
```

Looking at the `template` options, we can interact with the `template` module to test it

```bash
uart:~$ template
template - Template Commands
Subcommands:
  get_val  : Get Val
  set_val  : Set Val
  test     : Test Template

template test
Test Template:Pass

uart:~$ template get_val
val:0
uart:~$ template set_val 666
uart:~$ template get_val
val:666
```

Each module includes a `module/template/shell/src/shell.c` file that exposes its functionality to the Zephyr Shell for live automated testing and debugging.  The shell source file also serves as a template for how the application code can interact with this module via the Zephyr Zbus. Therefore, the shell module should only communicate with the module's **`drvr/`** using Zbus and not by including headers from **`drvr/inc/`**.

### 7. 🧪 Zephyr Unit Test

Each module includes a `module/template/test/src/test.c` file containing unit tests for both the module API (exposed through its header files) and the module’s Zbus interface.  These tests can be run locally to validate module functionality, and are also integrated into the GitHub workflow for automated testing via the CI/CD pipeline, where the tests are run on GitHub servers after every push to the remote repository.

### 8. 🔑 Setting Up SSH Keys for GitHub Workflows

In order for GitHub workflows in this project to check out modules from other GitHub private repositories, this repository must store SSH private keys as **Repository Secrets**.  The corresponding public SSH key must be stored in the module repository as a **Deploy Key**.

#### 8a. ✨ Generate an SSH Key

Run the following command to generate an SSH key pair to share between the two repositories:

```bash
ssh-keygen -t ed25519 -C "git@github.com/MistyWest/zephyr_module_template" -f ./module_template_key
```

This will generate two files: `module_template_key` (private key) and `module_template_key.pub` (public key).

#### 8b. 🔐 Add the Public Key as a Deploy Key

Copy the contents of `module_template_key.pub` to the `zephyr_module_template` repository under:

**Settings** >> **Deploy Keys** >> **Add deploy key**

Name it **GitHub Workflow Key** and save.

#### 8c. 🤫 Add the Private Key as a Repository Secret

Copy the contents of `module_template_key` to the `zephyr_project_template` repository under:

**Settings** >> **Secrets and variables** >> **Actions** >> **New repository secret**.

Name it **ZEPHYR_MODULE_TEMPLATE_REPO_SSH_KEY** and save.

#### 8d. 🔄 Update the GitHub Workflow

After adding the SSH keys, open the `build.yml` file located at `.github/workflows/build.yml` and update the **ssh-private-key** sections with the new repository secret. **There are two sections to update: one for the build and one for unit tests.**

```bash
  ssh-private-key: |
    ${{ secrets.ZEPHYR_MODULE_TEMPLATE_SSH_KEY }}
```

---

## 💻 Development

The project workspace is now configured to import pre-configured `zephyr_modules` or to develop new modules starting with the `zephyr_module_template`. To verify your project setup, you can import the already-developed `template` module.

Add the following lines to your `west.yml` file to import the module:

```bash
  # Import Module Template repository
    - name: zephyr_module_template
      remote: MistyWest
      revision: main
      path: proj_name_1234/app/src/modules/template
```

Then run the following command to fetch and update the module:

```bash
west update
```

This will pull in the **`zephyr_module_template`** repository into your workspace under `app/src/modules`. providing a starting point for development of a new module.

This will also by default clone the `template` repository in a detached HEAD state under `app/src/modules/template`:

```bash
user@582b15de08eb:~/workspace/tint_ctrl/app/src/modules/template$ git status
HEAD detached at refs/heads/manifest-rev
Changes not staged for commit:
  (use "git add <file>..." to update what will be committed)
  (use "git restore <file>..." to discard changes in working directory)
        modified:   drvr/src/template.c

no changes added to commit (use "git add" and/or "git commit -a")
```
To reconnect the module to GitHub and work on your feature branch:

```bash
git fetch MistyWest
git checkout feature_branch
```
Then you can commit/push/pull changes as needed.

### 1. 📜 Coding Standards

Most of the code formatting is automatically handled by the `clang_format` file located at the project root.

Zephyr RTOS uses **snake_case** formatting for all files, functions, types and variable names. To differentiate Application code from Zephyr RTOS code, Application code uses **lowerCamelCase** formatting for files, functions, types, and variables.

This approach makes it easier to wrap Zephyr RTOS functions using the same names while clearly distinguishing between Zephyr RTOS functions (snake_case) and application functions (camelCase).

#### 1a. Structs and Enums
For **structs** and **enums**, the C++ style of capitalizing the first letter (**UpperCamelCase**) is used.

**Struct example:**

```c
typedef struct {
    uint32_t val;
} ZbusMsg;

ZbusMsg zbusMsg;
```

**Enum example:**

```c
typedef enum
{
    ENUM_VAL_00 = 0;
    ENUM_VAL_01;
    ENUM_VAL_02;
    ENUM_VAL_03;
    ENUM_VAL_COUNT
} EnumVal;
```

---

## 🔨 Building

To build the project (for Nucleo HZ563 Dev Kit):

```bash
Ctrl + Shift + p >> Tasks:Run Build Task >> Build >> nucleo_hz563zi >> auto >> debug
```

To flash the project (to Nucleo HZ563 Dev Kit):

```bash
Ctrl + Shift + p >> Tasks:Run Build Task >> Build and Fash >> nucleo_hz563zi >> auto >> debug
```

---

## 🧪 Testing

To build and run unit tests:

```bash
Ctrl + Shift + p >> Tasks:Run Task >> Run All Zephyr Unit Tests
```

Zephyr automatically detects, builds and runs all unit tests located within each module. This functionality is enabled by including a `modules/template/zephyr/module.yaml` file in each module.

---

## 🌍 Development Environment

The project uses **VS Code** as the development IDE and runs within a Linux-based Docker container that is already pre-configured for building Zephyr-based applications. This allows any new developers to the project to easily obtain the correctly configured development environment.  Linux is the recommended base OS, but Windows with WSL may also work.


### 1. General Requirements
- Install [Docker Engine](https://docs.docker.com/engine/install/ubuntu/) and ensure it is running.
- Install the [Dev Containers extension](https://marketplace.visualstudio.com/items?itemName=ms-vscode-remote.remote-containers) in VS Code.
- Ensure Docker can run without root privileges.

⚠️ If your dev kit USB port does not appear under /dev/tty*, it may be because Docker Desktop was installed instead of Docker Engine. Uninstall Docker Desktop and reinstall Docker Engine.

### 2. Linux Requirements
- No additional setup is needed.

### 3. Windows Requirements
- Install **WSL** following [this guide](https://learn.microsoft.com/en-us/windows/wsl/install).
- Enable the **WSL2 backend** for Docker as described [here](https://learn.microsoft.com/en-us/windows/wsl/tutorials/wsl-containers).
- Configure WSL memory allocation per [these instructions](https://www.aleksandrhovhannisyan.com/blog/limiting-memory-usage-in-wsl-2/).
- **Ensure the repository is cloned inside the WSL filesystem**, e.g., `/home/username/`.
- To allow hardware access within the dev container without root privileges:
  1. Copy the `.devcontainer/rules/*` files to `/etc/udev/rules.d/`.
  2. Run the following after a system reboot or WSL restart:
     ```sh
     sudo service udev restart
     sudo udevadm control --reload
     sudo udevadm trigger
     ```
- Follow [this guide](https://learn.microsoft.com/en-us/windows/wsl/connect-usb) to connect USB devices to WSL.
  - When using `usbipd attach`, add `--auto-attach` to persist connections across power cycles.

---
