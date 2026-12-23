# CarsonOS-Android

An experimental desktop-oriented Android OS project targeting **x86_64**, based on [Bliss OS](https://blissos.org/).

## Project goals

- Explore a desktop Android experience on x86_64 PCs and virtual machines.
- Use an Ubuntu-based, reproducible build environment.
- Automate checks and future image builds with GitHub Actions.
- Publish tested artifacts through GitHub Releases when image production is implemented.

## Current status

**Early project scaffold — no bootable CarsonOS image is produced yet.**

The first milestone is to establish a reproducible build environment and verify the upstream Bliss OS source/build process. A full Android-based OS build is resource-intensive; ordinary GitHub-hosted runners may not have enough RAM or disk space for a complete source build. The workflow in this repository currently performs scaffold checks only.

## Repository layout

- `.github/workflows/` — CI workflow.
- `build/` — Ubuntu build-container definition.
- `scripts/` — project build and validation scripts.
- `config/` — project configuration notes.

## Development

Run the local scaffold checks:

```bash
bash scripts/check.sh
```

Build the Ubuntu development container:

```bash
docker build -f build/Dockerfile -t carsonos-android-builder .
```

The container is a starting point, not a complete Android build environment. Upstream source revisions, build targets, proprietary components, and the final image customization process still need to be pinned and documented before producing release images.

## Upstream

- [Bliss OS](https://blissos.org/)
- [Bliss OS source organization](https://github.com/BlissRoms)

## License

No project license has been selected yet. Until one is added, the default copyright rules apply to original files in this repository. Bliss OS and Android components retain their respective upstream licenses.
