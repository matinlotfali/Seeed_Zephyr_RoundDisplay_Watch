# Zephyr nRF52840 Dongle Project Template

This is a Zephyr Project Template and can be used as a starting point for developing any new nRF52840 Dongle Zephyr Project.  To use as a template hit the **Use this template** button on github and then **Create a new repository** name the new Zephyr Project in line with the existing Projects, zephyr_project_name.

![Github Use This Template](doc/assets/nRF52840_Dongle.png)

Configure the new repository with the same configurations and branch protection rules as the zephyr_project_template repo.

## Module Template Format

The following is a tree format of the Project Template repo:

```bash

tree zephyr_project_template/

zephyr_project_template/
├── proj_name_1234
│   ├── app
│   │   ├── boards
│   │   │   ├── nrf52840dongle.conf
│   │   │   └── nrf52840dongle.overlay
│   │   ├── CMakeLists.txt
│   │   ├── Kconfig
│   │   ├── proj_debug.conf
│   │   ├── proj_release.conf
│   │   ├── sample.yaml
│   │   ├── src
│   │   │   ├── common
│   │   │   │   ├── CMakeLists.txt
│   │   │   │   ├── inc
│   │   │   │   │   ├── error.h
│   │   │   │   │   └── zbusCommon.h
│   │   │   │   └── zbusCommon.c
│   │   │   ├── main.c
│   │   │   └── modules
│   │   └── VERSION
│   ├── CMakeLists.txt
│   ├── Kconfig
│   ├── west.yml
│   └── zephyr
│       └── module.yml
├── README.md
├── scripts
│   ├── build_and_flash.py
│   └── run_twister.py
├── tools
│   ├── find_and_display.sh
│   ├── find_and_replace.sh
│   └── rename_project.sh
└── west_setup.sh
```

This project template contains all the Zephyr RTOS support to build a Zephyr Project.  In its current format in contains only a single **main.c** source file and it compiles successfully.  The project is configured with both *debug* and *release* configurations, the build defaults to *debug*

## Renaming the Template Files

Once the new repository is configured the first thing to do is rename the project files and text to match the new project name.  To do this first clone the repo to your local machine and run **rename_project.sh** script found under **tools/**.

Here we are renaming the new project to **mw01a_os_core**

```bash
./rename_project.sh mw01a_os_core
```

Now that new project is renamed you need to Open a Pull Request and update all the remote files with the changes.

## Initializing the New Project

To initialize the project after renaming you need to run the top level **west_setup.sh**

```bash
./west_setup.sh
```


## Developing within the new Project Workspace

The project workspace is now configured for importing pre configured zephyr_modules or for developing new modules starting with the zephyr_module_template.  To test your project setup you can import 2 modules that have already been developed.  To do this you need to uncomment the following lines in your **west.yml** file.

```bash
  # Import RTC Repo
    - name: zephyr_module_rtc
      remote: MistyWest
      revision: main
      path: proj_name_1234/app/src/modules/rtc

  # Import Module Template Repo
    - name: zephyr_module_template
      remote: MistyWest
      revision: main
      path: proj_name_1234/app/src/modules/template
```

And then run:

```bash
west update
```

This will pull in the **zephyr_module_rtc**, **zephyr_module_module**, and **zephyr_module_template** repos under *app/src/modules*.  The first one is a driver for the Real Time Clock and the other is a template that can be used as the starting point for development of a new module.


## Development Environment

The project uses Vscode as the development IDE and we develop within a Linux based Docker Container that is already pre-configured for building Zephyr based applications.  This allows every one new to the project easily obtain the correctly configured development environment.  It is reccommended to use Linux as your base machine OS but using Windows and WSL may also work


### General Requirements
- Install [Docker Engine](https://docs.docker.com/engine/install/ubuntu/) and ensure it is running.
- Install the [Dev Containers extension](https://marketplace.visualstudio.com/items?itemName=ms-vscode-remote.remote-containers) in VS Code.
- Ensure Docker can run without root privileges.

If you cannot see your dev kit USB port show up under /dev/tty* this may be because you installed Docker Desktop and not Docker Engine.  You need to uninstall Docker Desktop and go again.

### Linux Requirements
- No additional setup is needed.

### Windows Requirements
- Install **WSL** following [this guide](https://learn.microsoft.com/en-us/windows/wsl/install).
- Enable the **WSL2 backend** for Docker as described [here](https://learn.microsoft.com/en-us/windows/wsl/tutorials/wsl-containers).
- Configure WSL memory allocation per [these instructions](https://www.aleksandrhovhannisyan.com/blog/limiting-memory-usage-in-wsl-2/).
- **Ensure the repo is cloned inside the WSL filesystem**, e.g., `/home/username/`.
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

## Project Architecture

The project is a workspace that houses a collection of modules, each performing a specific task, these modules can be found under:

```bash
project/src/modules
```

Each module is its own self contained c project that executes in its own thread containing module specific c based headers and source files that are only available to that module.  Communication between modules is not via exposed headers/api but using Zephyr Zbus Publish/Subscribe interface.  This maintains isolation between modules and facilitates multiple developers working on the same project without stepping on each others toes.


## Zephyr Shell

To interact with a module using the Zephyr Shell open a serial console connection to your devkit and hit tab

```bash
uart:~$
  clear     device    devmem    help      history   kernel    log
  rem       resize    retval    rtc       shell     template
```

Looking at the template option we can interact with the template module to test it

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

Each module has a *module/template/shell/src/shell.c* file that exposes the module functionality to the Zephyr Shell for live automated testing and debugging the module.  The shell source file serves as a template for how another module can interact with this module via the Zephyr Zbus, therefore the shell module should only interact with the module **drvr/** using Zbus and not using the **drvr/inc/** header files

## Zephyr Unit Test

Each module has a *module/template/test/src/test.c* file that contains Unit Tests to test both the module API that is exposed through the module header files and also the Zbus interface to the module.  These tests can be run locally to test and validate module functionality, they are also integrated into the Guthub workflow to automate testing using the CI/CD pipeline, where the test are run on Github servers after every push to the remote repo.

In order for Github workflows for this project to be able to be able to checkout modules from other Github Private repos this repo needs to store SSH private keys as Repository Secrets.  The public SSH key needs to be stored in the module repo as a Deploy Key

To generate an SSH Key to share between the 2 repos run the following:

```bash
ssh-keygen -t ed25519 -C "git@github.com/MistyWest/zephyr_module_template" -f ./module_template_key
```

This will generate module_template_key & module_template_key.pub


### Deploy Keys

Copy the contents of the **module_template_key.pub** public key to the zephyr_module_template repo under Settings >> Deploy Keys >> Add deploy key and name it **GitHub Workflow Key** then save.

### Repository Secrets

Copy the contents of the **module_template_key** private key to the zephyr_project_template repo under Settings >> Secrets and variables >> Actions >> New repository secret and name it ZEPHYR_MODULE_TEMPLATE_REPO_SSH_KEY then save.

### Github Workflow

Once your SSH keys are added to the Github Repos, navigate to the **build.yml** file located under **.github/workflows/build.yml** and update the **ssh-private-key** sections with the new Repsoitory Secret Key Name

```bash
  ssh-private-key: |
    ${{ secrets.ZEPHYR_MODULE_RTC_SSH_KEY }}
    ${{ secrets.ZEPHYR_MODULE_BUTTON_SSH_KEY }}
    ${{ secrets.ZEPHYR_MODULE_TEMPLATE_SSH_KEY }}
```

## Building the Project

To build the project (for nRF52840 Dongle):

```bash
Ctrl + Shift + p >> Tasks:Run Build Task >> Build >> nrf52840dongle >> auto >> debug
```

To flash the project (to nRF52840 Dongle):

The nRF52840 Dongle, unlike other Nordic development kits, does not have a debugger on board. Therefore, the procedure for flashing firmware is different.

First build the project. Then follow the steps outlined [here](https://academy.nordicsemi.com/flash-instructions-for-nrf52840-dongle/).

If step 4 of the procedure results in a ``` WARNING: JLinkARM DLL not found. Devices that require J-Link will not be recognized correctly, and J-Link operations will not be available ```, use the following older-style command and replace ``` /dev/ttyACM0 ``` with the actual path (check with ``` ls /dev/ttyACM* ```):

```bash
nrfutil dfu usb-serial -pkg app.zip -p /dev/ttyACM0
```

## Executing Unit Tests

To build and run unit tests

```bash
Ctrl + Shift + p >> Tasks:Run Task >> Run All Zephyr Unit Tests
```

Zephyr automatically picks up, build & runs all unit tests that are located within each module

## Coding Format

Most of the code formatting is handled by the clang_format file found in the project level repo so it is handled automatically.  Zephyr RTOS uses **snake_case_formatting** for all file, function, type and variable names.  In order to differentiate between Application code and Zephyr RTOS code the decision was made to use **lowerCamelCaseFormatting** for all file, function, type and variable names.  This should make it easier to deal with Zephyr RTOS function wrapping where we can use the same function name wrappers but the format is camelCase over snake_case.  It also makes it easy to see what is a Zephyr RTOS function and what is an Application function.

The format for **struct**, **enum**  will take the C++ style of capitalizing the first letter using UpperCamelCase

For struct this looks like:

```c
typedef struct {
    uint32_t val;
} ZbusMsg;

ZbusMsg zbusMsg;
```

For enum this looks like:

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