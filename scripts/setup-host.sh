#!/usr/bin/env bash
set -euo pipefail

if [[ "$(uname -s)" != "Linux" || "$(getconf LONG_BIT)" != "64" ]]; then
  echo "This setup script requires 64-bit Linux." >&2
  exit 1
fi
if ! command -v sudo >/dev/null 2>&1; then
  echo "sudo is required to install host packages." >&2
  exit 1
fi

sudo dpkg --add-architecture i386
sudo apt-get update
sudo apt-get install -y --no-install-recommends \
  bc bison build-essential ccache curl flex g++-multilib gcc-multilib \
  gettext git git-lfs git-core gnupg gperf lib32ncurses-dev lib32z1-dev \
  libc6-dev-i386 libgl1-mesa-dev libncurses6 libncurses6:i386 libssl-dev \
  libxml2-utils lunzip meson ninja-build openjdk-21-jdk python3-mako \
  rsync squashfs-tools syslinux syslinux-utils unzip x11proto-core-dev \
  xorriso xmlstarlet xsltproc zip zlib1g-dev zstd libelf-dev nasm \
  glslang-tools

mkdir -p "$HOME/bin"
if [[ ! -x "$HOME/bin/repo" ]]; then
  curl -fsSL https://storage.googleapis.com/git-repo-downloads/repo -o "$HOME/bin/repo"
  chmod 0755 "$HOME/bin/repo"
fi
export PATH="$HOME/bin:$HOME/.cargo/bin:$PATH"
if [[ -n "${GITHUB_PATH:-}" ]]; then
  printf '%s\n' "$HOME/bin" "$HOME/.cargo/bin" >> "$GITHUB_PATH"
fi

if ! command -v rustup >/dev/null 2>&1; then
  curl --proto '=https' --tlsv1.2 -fsSL https://sh.rustup.rs | sh -s -- -y --profile minimal
  # shellcheck source=/dev/null
  source "$HOME/.cargo/env"
fi
rustup toolchain install stable
rustup default stable
rustup target add x86_64-linux-android i686-linux-android
command -v cargo-ndk >/dev/null 2>&1 || cargo install cargo-ndk
command -v bindgen >/dev/null 2>&1 || cargo install --version 0.69.1 bindgen-cli
command -v cbindgen >/dev/null 2>&1 || cargo install cbindgen

echo "Host dependencies installed."
java -version
rustc --version
repo version
