# Verified upstream build configuration

The selected base is the current documented Bliss OS Android 17 source line.

| Setting | Pinned value |
| --- | --- |
| Manifest | [BlissOS/platform_manifest](https://github.com/BlissOS/platform_manifest) |
| Branch | `xylobium-x86` |
| Manifest commit | `4bdd15be9233dc48f06541c6b7d0ccd4d66dd383` |
| Android release | 17 |
| x86_64 target | `bliss_x86_64_tablet-userdebug` |
| Build variant | `vanilla` |

The values are stored in [upstream.env](./upstream.env). The manifest branch was
checked against the pinned commit on 2026-12-23. The preflight script rejects
silent branch movement; update the pin only after reviewing the new manifest
and confirming the lunch target again.

## Host requirements

The selected upstream manifest documents a 64-bit Linux host, at least 64 GiB
RAM, and about 400 GiB free disk (500 GiB+ SSD is a more practical minimum).
It warns that 16–32 GiB VMs are likely to run out of memory during Soong
analysis. Standard GitHub-hosted runners are therefore not configured to
compile the full OS.

## Commands

Check only that the pinned upstream branch still resolves to the expected
commit (suitable for CI):

```bash
bash scripts/preflight.sh --metadata-only
```

Check upstream metadata and local build-host capacity:

```bash
bash scripts/preflight.sh
```

The full preflight creates the configured workspace directory if needed. It
does not download the Android source tree or start a build.

## Current boundary

This milestone verifies and records the upstream source selection. It does
**not** implement a full Bliss build, CarsonOS customizations, ISO creation,
boot testing, or release publishing. Those require a provisioned build host
and a separately validated image pipeline.
