# Docker Images for MIR02C_S32K344

This directory contains the Dockerfiles for building the project's CI and development container images. Images are built and published automatically via GitHub Actions and are scoped to this repository.

## Images

There are two images with a dependency chain:

```
Dockerfile.ci  →  zephyr-ci  (used by CI pipelines)
      ↓
Dockerfile.dev →  zephyr-dev (used for local development / devcontainer)
```

### `zephyr-ci` (Dockerfile.ci)

The CI image. Used by the GitHub Actions build and test workflows. Based on the [Zephyr Project's upstream ci-base image](https://github.com/zephyrproject-rtos/docker-image).

**Contains:**
- Zephyr SDK (minimal) with `arm-zephyr-eabi` toolchain
- LLVM/Clang
- Zephyr Python dependencies (build, test, extras)

**Published to:** `ghcr.io/mistywest/MIR02C_S32K344/zephyr-ci:amd64`

### `zephyr-dev` (Dockerfile.dev)

The local development image. Extends `zephyr-ci` with hardware flashing tools and additional dev utilities. Intended for use as a VS Code devcontainer.

**Adds on top of `zephyr-ci`:**
- JLink tools (SEGGER)
- nRF Command Line Tools (`nrfjprog`, `mergehex`)
- `nrfutil`
- STM32 SVD files (via `cmsis-svd-stm32`)
- Dev utilities: `vim`, `nano`, `screen`, `cppcheck`, `clang-format`, `tree`, `usbutils`, etc.

**Published to:** `ghcr.io/mistywest/MIR02C_S32K344/zephyr-dev:amd64`

## Accessing Images from GHCR

The `zephyr-dev` image is pulled automatically when you open the devcontainer in VS Code. On first use, the `.devcontainer/ghcr-login.sh` script will prompt you to authenticate with GitHub Container Registry.

You need a **GitHub Personal Access Token (classic)** with the `read:packages` scope:

1. Go to **https://github.com/settings/tokens**
2. Click **Generate new token (classic)**
3. Set a note (e.g. `ghcr read access`) and an expiration
4. Check the **`read:packages`** scope (no other scopes required)
5. Click **Generate token** and copy it immediately

When prompted by `docker login ghcr.io`, enter:
- **Username:** your GitHub username
- **Password:** the token you just copied

This is a one-time setup — Docker caches the credentials for future pulls.

## Automated Builds (GitHub Actions)

Images are rebuilt automatically by `.github/workflows/docker.yml` when any `Dockerfile*` in this directory changes.

| Event | Behaviour |
|---|---|
| PR to `main` or `develop` with Dockerfile changes | Builds images, does **not** push |
| Merge to `main` or `develop` with Dockerfile changes | Builds **and pushes** new images to GHCR |
| Manual trigger (`workflow_dispatch`) | Builds and pushes unconditionally |

The `build-dev` job depends on `build-ci` completing first, so the images are always published in the correct order.

## Making Changes

### Updating a version (e.g. Zephyr SDK, JLink, nRF tools)

Key version args are defined at the top of each Dockerfile:

| Variable | Dockerfile | Description |
|---|---|---|
| `CI_BASE_VERSION` | `Dockerfile.ci` | Upstream Zephyr ci-base image tag |
| `ZSDK_VERSION` | `Dockerfile.ci` | Zephyr SDK version (also set in `docker.yml`) |
| `TOOLCHAIN` | `Dockerfile.ci` | Toolchain variant (default: `arm-zephyr-eabi`) |
| `JLINK_VERSION` | `Dockerfile.dev` | SEGGER JLink version number |
| `NORDIC_COMMAND_LINE_TOOLS_VERSION` | `Dockerfile.dev` | nRF Command Line Tools version |

> **Note:** `ZSDK_VERSION` is set in two places — the `ARG` default in `Dockerfile.ci` and the `build-args` in `.github/workflows/docker.yml`. Keep them in sync when upgrading.

### Adding apt packages

Dev tools are installed near the top of `Dockerfile.dev`:

```dockerfile
RUN apt update && \
    apt -y install screen git gh curl vim bash-completion tree usbutils wget sed nano cppcheck clang-format
```

Add packages to this line. If the package is needed in CI (e.g. for Twister tests), add it to `Dockerfile.ci` instead so both images inherit it.

### Adding Python packages

Python dependencies are installed from Zephyr's upstream requirements files. Extra packages are appended in the `pip3 install` block at the bottom of each Dockerfile. Add one-off packages there:

```dockerfile
RUN pip3 install --no-cache-dir \
    ...
    your-new-package
```

### After making changes

1. Open a PR targeting `develop` — the workflow will build the images to validate your changes (no push)
2. Merge the PR — images are built and pushed to GHCR
3. Subsequent CI runs (`build.yml`) will automatically use the updated `zephyr-ci` image

## Updating the Dev Container in VS Code

When a new `zephyr-dev` image has been published (e.g. after a Dockerfile change is merged), you need to pull the updated image and rebuild your local devcontainer.

1. Open the Command Palette: `Ctrl+Shift+P` (or `Cmd+Shift+P` on macOS)
2. Run **Dev Containers: Rebuild Container**

This pulls the latest `zephyr-dev` image from GHCR and relaunches the container. Use this any time the image has been updated upstream.

If you want to force a full rebuild without using any cached layers:

1. `Ctrl+Shift+P` → **Dev Containers: Rebuild Container Without Cache**

> If VS Code does not prompt you automatically when the image changes, always use **Rebuild Container** (not just **Reopen in Container**) to ensure you are running the latest image.

## Building Locally

To build the CI image locally:

```bash
docker build -f docker/Dockerfile.ci \
  --build-arg ZSDK_VERSION=0.17.0 \
  --build-arg arch=amd64 \
  -t zephyr-ci:local \
  ./docker
```

To build the dev image (requires the CI image):

```bash
docker build -f docker/Dockerfile.dev \
  --build-arg BASE_IMAGE=zephyr-ci:local \
  --build-arg arch=amd64 \
  -t zephyr-dev:local \
  ./docker
```

> Build context must be `./docker` (the directory containing the Dockerfiles), not the repo root.
