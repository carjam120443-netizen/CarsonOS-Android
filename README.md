# CarsonOS-Android

An experimental desktop-oriented Android OS project targeting **x86_64**, based on [Bliss OS](https://blissos.org/).

## Project goals

- Build a bootable Android-on-PC ISO for x86_64 systems.
- Use a reproducible, pinned Bliss OS source manifest.
- Keep lightweight checks on standard GitHub-hosted runners.
- Run the resource-intensive Android build on a dedicated self-hosted Linux runner.
- Publish verified ISO files as workflow artifacts and GitHub Releases.

## Current build configuration

The project currently targets the Bliss OS Android 17 source line:

- Manifest: [BlissOS/platform_manifest](https://github.com/BlissOS/platform_manifest)
- Branch: `xylobium-x86`
- Pinned manifest commit: `4bdd15be9233dc48f06541c6b7d0ccd4d66dd383`
- Target: `bliss_x86_64_tablet-userdebug`
- Variant: `vanilla`

The first successful ISO is a CarsonOS-Android downstream build of the pinned Bliss OS base. It does not yet contain a custom CarsonOS launcher, boot animation, or full visual rebrand; those are separate customization work.

## Build-host requirements

The pinned upstream manifest documents a 64-bit Linux host with approximately **64 GiB RAM and 400 GiB free disk**. A fast SSD and multiple CPU cores are strongly recommended. A 16 GiB laptop/desktop or ordinary GitHub-hosted runner is not suitable for the full build.

Upstream build instructions: [Bliss OS — Obtain source and build](https://blissos.github.io/Documentation/development/obtain-source-and-build/).

## Configure a self-hosted GitHub Actions runner

1. Prepare a dedicated Ubuntu 24.04 or newer x86_64 machine with the resources above.
2. Add a GitHub Actions self-hosted runner to this repository.
3. Add the custom runner label **`carsonos-android-build`** (keep the default `self-hosted`, `linux`, and `x64` labels too).
4. Ensure the runner account can use `sudo` for apt package installation and has a persistent home directory.
5. Do not run untrusted pull-request workflows on this machine.

The ISO workflow will remain queued until a runner with all required labels is online. It does not silently fall back to a smaller hosted runner.

## Run a build

From GitHub, open **Actions → Build CarsonOS-Android ISO → Run workflow**. The workflow installs host dependencies, syncs the pinned Bliss source, selects the configured lunch target, runs the upstream build, and searches the output tree for a real ISO.

To publish a GitHub Release, push a version tag such as `v0.1.0`. The same self-hosted ISO workflow will build the image and attach the ISO, checksum, and build metadata to that release.

You can also run locally on a suitably provisioned Linux build host:

```bash
bash scripts/setup-host.sh
bash scripts/check.sh
bash scripts/build.sh
```

Optional environment variables:

- `BUILD_ROOT`: persistent directory for the Android source checkout and build output (default: `$HOME/carsonos-android-build`).
- `SOURCE_DIR`: source checkout directory (default: `$BUILD_ROOT/source`).
- `BUILD_JOBS`: parallel build jobs (default: detected CPU thread count). The workflow uses 8 to avoid overcommitting the host.

The ISO is copied to `dist/` with a SHA-256 checksum and build metadata. If upstream fails or no ISO is produced, the workflow fails; it never creates a fake image.

## Development checks

Run the lightweight checks:

```bash
bash scripts/check.sh
bash scripts/preflight.sh --metadata-only
```

These checks do not download or compile the full Android source tree.

## Repository layout

- `.github/workflows/ci.yml` — lightweight checks.
- `.github/workflows/build-iso.yml` — self-hosted full ISO build and release.
- `build/` — lightweight development-container definition.
- `config/` — pinned upstream manifest and build settings.
- `scripts/` — host setup, preflight, validation, and build pipeline.

## Upstream

- [Bliss OS](https://blissos.org/)
- [Bliss OS build instructions](https://blissos.github.io/Documentation/development/obtain-source-and-build/)
- [Pinned manifest revision](https://github.com/BlissOS/platform_manifest/tree/4bdd15be9233dc48f06541c6b7d0ccd4d66dd383)

## Licensing

No project license has been selected yet. Until one is added, the default copyright rules apply to original files in this repository. Bliss OS and Android components retain their respective upstream licenses.
