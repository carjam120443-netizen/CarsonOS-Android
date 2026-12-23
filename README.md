# CarsonOS-Android

An experimental desktop-oriented Android OS project targeting **x86_64**, using [Bliss OS](https://blissos.org/) as its upstream base.

## Current status

The project now has a **free GitHub-hosted packaging workflow**. It downloads the official Bliss OS 20.2 x86_64 ISO, verifies its SHA-256 checksum, and publishes a clearly identified base-image artifact.

**Important:** The current artifact is an unmodified Bliss OS ISO. It is not yet a custom CarsonOS build, and changing the filename does not change the operating system. CarsonOS-specific boot branding, configuration, and other customizations are the next development stage.

The upstream Bliss OS 20.2 image is a DesktopAlpha vanilla build. Treat it as experimental.

## Current base image

- Upstream: [Bliss OS](https://blissos.org/)
- Release: Bliss OS 20.2 x86_64 tablet vanilla DesktopAlpha
- Build identifier: `2026120418`
- Official project folder: [Bliss OS 20.2 releases](https://sourceforge.net/projects/blissos-dev/files/Official/BlissOS20/Vanilla/)
- Expected SHA-256: `b0f42cd2e3c2f01b300357b20da6a9320853e72e1d409f9e3abe7ee63d2f5041`

The workflow verifies the downloaded ISO against this fixed digest before packaging it. If the upstream file changes or verification fails, the workflow stops.

## Run the free packaging workflow

1. Open **Actions → Package CarsonOS-Android ISO**.
2. Select **Run workflow**.
3. Wait for the download and checksum verification to finish.
4. Open the completed run and download the artifact named `CarsonOS-Android-BlissOS20.2-base-...`.

The workflow uses a standard GitHub-hosted Ubuntu runner. No self-hosted runner or local Android source build is required.

Pushing a version tag such as `v0.1.0` also creates a GitHub Release containing the verified base ISO, checksum, and build metadata.

## Local packaging

On a Linux machine with Bash, curl, and sha256sum:

```bash
bash scripts/check.sh
bash scripts/package-prebuilt.sh
```

The ISO is placed in `dist/` with a checksum and `build-info.txt`.

## Previous full source-build path

The repository retains its pinned Android 17 source-build configuration for future development:

- Manifest: [BlissOS/platform_manifest](https://github.com/BlissOS/platform_manifest)
- Branch: `xylobium-x86`
- Pinned manifest commit: `4bdd15be9233dc48f06541c6b7d0ccd4d66dd383`
- Target: `bliss_x86_64_tablet-userdebug`
- Variant: `vanilla`

A full Android source build is a separate, resource-intensive path. The upstream baseline is approximately 64 GiB RAM and 400 GiB free disk, so it is not run by this free hosted packaging workflow.

## Repository layout

- `.github/workflows/ci.yml` — lightweight project checks.
- `.github/workflows/build-iso.yml` — free hosted ISO download, verification, and packaging.
- `build/` — development-container definition.
- `config/` — pinned upstream source-build settings.
- `scripts/package-prebuilt.sh` — verified prebuilt-image packaging.
- `scripts/build.sh`, `scripts/setup-host.sh`, `scripts/preflight.sh` — retained full source-build tools.

## Upstream licensing and attribution

The base image remains Bliss OS and retains its upstream licenses and notices. The upstream 20.2 release notes state that these builds are for personal and community use; review [Bliss OS licensing](https://blissos.org/licensing.html) before redistribution or commercial use. CarsonOS-specific work must preserve applicable upstream notices and comply with the licenses of every component.

No project license has been selected yet. Until one is added, the default copyright rules apply to original files in this repository.
