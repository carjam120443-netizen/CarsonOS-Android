# CarsonOS-Android

An experimental desktop-oriented Android OS project targeting **x86_64**, based on [Bliss OS](https://blissos.org/).

## Project goals

- Explore a desktop Android experience on x86_64 PCs and virtual machines.
- Use a reproducible, Ubuntu-based build environment.
- Keep upstream source selection explicit and reviewable.
- Automate metadata checks with GitHub Actions.
- Publish tested artifacts through GitHub Releases only after image production and validation exist.

## Current status

**Upstream source selection is pinned; no bootable CarsonOS image is produced yet.**

The project currently targets the Bliss OS Android 17 source line:
- Manifest: [BlissOS/platform_manifest](https://github.com/BlissOS/platform_manifest)
- Branch: `xylobium-x86`
- Pinned manifest commit: `4bdd15be9233dc48f06541c6b7d0ccd4d66dd383`
- Target: `bliss_x86_64_tablet-userdebug`
- Variant: `vanilla`

See [the verified build configuration](config/README.md) for the source and host requirements.

## Build-host reality

Upstream documents approximately **64 GiB RAM and 400 GiB free disk** for a full build. Standard GitHub-hosted runners are not suitable for compiling this entire Android source tree. CI therefore checks that the upstream branch still matches the pin; it does not sync or compile Android.

## Repository layout

- `.github/workflows/` — CI workflow.
- `build/` — Ubuntu development-container definition.
- `config/` — pinned upstream manifest and build settings.
- `scripts/` — scaffold checks, preflight, and future build entry point.

## Development

Run repository checks:

```bash
bash scripts/check.sh
```

Verify the upstream pin:

```bash
bash scripts/preflight.sh --metadata-only
```

Check whether the local Linux host meets upstream's documented resource baseline:

```bash
bash scripts/preflight.sh
```

Build the lightweight development container:

```bash
docker build -f build/Dockerfile -t carsonos-android-builder .
```

The container is not a complete Android source-build environment.

## Upstream

- [Bliss OS](https://blissos.org/)
- [Bliss OS build instructions](https://blissos.github.io/Documentation/development/obtain-source-and-build/)
- [Pinned manifest revision](https://github.com/BlissOS/platform_manifest/tree/4bdd15be9233dc48f06541c6b7d0ccd4d66dd383)

## License

No project license has been selected yet. Until one is added, the default copyright rules apply to original files in this repository. Bliss OS and Android components retain their respective upstream licenses.
